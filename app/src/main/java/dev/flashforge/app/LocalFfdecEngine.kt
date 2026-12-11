package dev.flashforge.app

import android.content.Context
import android.net.Uri
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.InputStream
import java.io.IOException
import java.io.OutputStream
import java.io.StringWriter
import java.io.PrintWriter
import java.lang.reflect.Constructor
import java.lang.reflect.InvocationTargetException
import java.lang.reflect.Method
import java.lang.reflect.Modifier
import java.lang.reflect.Proxy
import java.security.MessageDigest
import java.util.Properties
import java.util.logging.Logger
import java.util.logging.LogRecord
import java.util.logging.Level
import java.util.logging.Handler
import java.util.Collections
import java.util.UUID
import java.util.zip.ZipFile
import java.util.concurrent.locks.ReentrantLock
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.ConcurrentHashMap
import java.lang.reflect.Field
import kotlin.concurrent.withLock

/**
 * Direct Android backend for the FFDec library merged into app/libs/ffdec-all.jar.
 *
 * There is deliberately no Linux rootfs, PRoot process, external JVM, native runtime,
 * or network dependency here. SWF open/export keeps one FFDec model alive for a single
 * sequential export pass; rebuilds construct their own model from the immutable source.swf.
 * The Compose UI and the project/draft model remain
 * owned by FlashForge.
 *
 * FFDec's public Java API has moved between releases. The bridge therefore resolves
 * methods by parameter types, never by blindly selecting the first overload. The build
 * workflow pins FFDec 26.6.0 and emits javap diagnostics for the importer API.
 */
class LocalFfdecEngine(private val context: Context) {
    private val filesRoot = File(context.filesDir, "flashforge")
    private val projectsRoot = File(filesRoot, "projects")
    private val lock = ReentrantLock(true)
    // Reuse a modest per-thread buffer while hashing the hundreds of exported AS3 files.
    private val hashBuffer = ThreadLocal.withInitial { ByteArray(64 * 1024) }
    private data class ReflectionKey(val owner: Class<*>, val memberName: String)
    private data class CompatibleMethod(
        val method: Method,
        val arguments: Array<Any?>,
        val missingArguments: Int,
        val signature: String,
    )
    // ScriptPack reflection is on the hot path for every class in a large SWF. Cache metadata
    // rather than asking ART to enumerate methods/fields for each class.
    private val methodCache = ConcurrentHashMap<ReflectionKey, List<Method>>()
    private val fieldCache = ConcurrentHashMap<ReflectionKey, Field>()

    @Volatile
    private var ready = false

    data class ProjectInfo(val id: String, val name: String, val scriptFiles: Int, val tree: TreeNode)
    data class ReplaceResult(val replacements: Int, val changedFiles: Int)

    /** One parsed FFDec model shared by every sequential class export. */
    private data class ClassEntry(
        val fullName: String,
        val simpleName: String,
        val packageName: String,
        val pack: Any,
    )

    /**
     * Keeps exactly one SWF/ABC graph alive for the complete export. Re-parsing for each
     * batch is intentionally avoided: FFDec/ART retain parser and finalizer state and repeated
     * full parses cause severe GC pressure on low-memory Android devices.
     */
    private data class ExportSession(
        val packageCount: Int,
        val abcIndex: Any,
        val classes: List<ClassEntry>,
    )

    private data class InvocationResult(
        val invoked: Boolean,
        val value: Any? = null,
        val signature: String = "",
        val failure: String = "",
    )

    private data class StagedFile(val target: File, val stage: File, val backup: File)

    /** Verify that the embedded FFDec classes and the APIs needed by FlashForge are present. */
    fun ensureReady(): String = lock.withLock {
        try {
            Class.forName(ANDROID_CLASS_COMPAT_CLASS)
            val playerGlobalStatus = configurePlayerGlobal()
            val swfClass = Class.forName(SWF_CLASS)
            swfClass.getConstructor(InputStream::class.java, Boolean::class.javaPrimitiveType)
            Class.forName(SCRIPT_PACK_CLASS)
            Class.forName(ABC_INDEXING_CLASS)
            Class.forName(CONVERT_DATA_CLASS)
            Class.forName(HIGHLIGHTED_TEXT_WRITER_CLASS)
            val settingsClass = Class.forName(SCRIPT_EXPORT_SETTINGS_CLASS)
            val mode = scriptExportMode()
            createScriptExportSettings(settingsClass, mode)
            val importer = IMPORTER_CLASSES.firstOrNull { classExists(it) }
            check(importer != null) {
                "FFDec AS3 importer class is missing. The merged ffdec-all.jar is incomplete."
            }
            // Viewing and exporting do not require PlayerGlobal. It is checked only
            // when the user actually requests an AS3 rebuild.
            ready = true
            val cleanupNote = cleanupLegacyLinuxRuntime()
            "FFDec $FFDEC_VERSION · embedded Java backend · Android ART · no rootfs · $playerGlobalStatus$cleanupNote"
        } catch (failure: Throwable) {
            ready = false
            throw EngineException("Embedded FFDec initialization failed: ${rootCause(failure).message ?: rootCause(failure).javaClass.simpleName}")
        }
    }

    /** Current local compiler-library status without exposing the private file path. */
    fun playerGlobalStatus(): String = lock.withLock {
        val file = playerGlobalFile()
        if (!file.isFile) {
            "PlayerGlobal.swc is not installed · SWF viewing/search work; AS3 rebuild requires this library"
        } else {
            try {
                validatePlayerGlobalSwc(file)
                setPlayerGlobalConfiguration(file)
                "PlayerGlobal installed · ${file.length() / 1024} KB · offline AS3 rebuild enabled"
            } catch (failure: Throwable) {
                "PlayerGlobal is invalid · ${rootCause(failure).message ?: "replace the SWC in Engine Settings"}"
            }
        }
    }

    /** Import a user-provided Adobe PlayerGlobal SWC into app-private storage. */
    fun installPlayerGlobal(uri: Uri): String = lock.withLock {
        val target = playerGlobalFile()
        val directory = target.parentFile ?: throw EngineException("Invalid PlayerGlobal storage directory")
        if (!directory.exists() && !directory.mkdirs()) {
            throw EngineException("Could not create the private FFDec flashlib directory")
        }
        val staged = File(directory, ".playerglobal-${UUID.randomUUID()}.tmp")
        try {
            val input = context.contentResolver.openInputStream(uri)
                ?: throw EngineException("Android could not open the selected PlayerGlobal SWC")
            var copied = 0L
            input.use { source ->
                FileOutputStream(staged).use { output ->
                    val buffer = ByteArray(64 * 1024)
                    while (true) {
                        val read = source.read(buffer)
                        if (read < 0) break
                        copied += read
                        if (copied > MAX_PLAYERGLOBAL_BYTES) {
                            throw EngineException("PlayerGlobal SWC exceeds the ${MAX_PLAYERGLOBAL_BYTES / MIB} MiB safety limit")
                        }
                        output.write(buffer, 0, read)
                    }
                    output.fd.sync()
                }
            }
            validatePlayerGlobalSwc(staged)
            atomicMove(staged, target)
            setPlayerGlobalConfiguration(target)
            DiagnosticLogger.info("PLAYERGLOBAL_INSTALLED", "bytes=${target.length()} filename=${target.name}")
            "PlayerGlobal installed · ${target.length() / 1024} KB · offline AS3 rebuild enabled"
        } finally {
            staged.delete()
        }
    }

    private fun playerGlobalFile(): File = File(File(filesRoot, "flashlib"), "playerglobal.swc")

    private fun validatePlayerGlobalSwc(file: File) {
        if (!file.isFile || file.length() < 128L || file.length() > MAX_PLAYERGLOBAL_BYTES) {
            throw EngineException("The selected file is not a valid PlayerGlobal SWC")
        }
        val valid = try {
            ZipFile(file).use { zip -> zip.getEntry("library.swf") != null && zip.getEntry("catalog.xml") != null }
        } catch (_: Throwable) {
            false
        }
        if (!valid) throw EngineException("Invalid PlayerGlobal SWC: expected library.swf and catalog.xml in the archive")
    }

    /**
     * Configure FFDec's own ConfigurationItem so FFDecAs3ScriptReplacer.isAvailable()
     * and ActionScript3Parser use the same validated, app-private SWC.
     */
    private fun setPlayerGlobalConfiguration(file: File) {
        val configuration = Class.forName(CONFIGURATION_CLASS)
        val field = configuration.getField("playerLibLocation")
        val item = field.get(null) ?: throw EngineException("FFDec PlayerGlobal configuration item is unavailable")
        val setter = item.javaClass.methods.firstOrNull {
            it.name == "set" && it.parameterCount == 1 && it.parameterTypes[0] == String::class.java
        } ?: throw EngineException("FFDec PlayerGlobal configuration setter is unavailable")
        setter.isAccessible = true
        setter.invoke(item, file.canonicalPath)
        val resolved = configuration.getMethod("getPlayerSWC").invoke(null) as? File
        if (resolved?.canonicalFile != file.canonicalFile) {
            throw EngineException("FFDec did not accept the installed PlayerGlobal SWC configuration")
        }
    }

    private fun configurePlayerGlobal(): String {
        val target = playerGlobalFile()
        if (!target.isFile) {
            val bundledAssetNames = listOf(
                "ffdec/flashlib/playerglobal32_0.swc",
                "ffdec/playerglobal32_0.swc",
            )
            for (assetName in bundledAssetNames) {
                val asset = runCatching { context.assets.open(assetName) }.getOrNull() ?: continue
                val directory = target.parentFile!!
                if (!directory.exists() && !directory.mkdirs()) break
                val staged = File(directory, ".playerglobal-bundled-${UUID.randomUUID()}.tmp")
                try {
                    asset.use { input ->
                        FileOutputStream(staged).use { output ->
                            input.copyTo(output, 64 * 1024)
                            output.fd.sync()
                        }
                    }
                    validatePlayerGlobalSwc(staged)
                    atomicMove(staged, target)
                    break
                } finally {
                    staged.delete()
                }
            }
        }
        if (!target.isFile) {
            DiagnosticLogger.warn("PLAYERGLOBAL_MISSING", "PlayerGlobal.swc is not installed; AS3 rebuild is disabled until the user imports a licensed SWC")
            return "PlayerGlobal missing · install PlayerGlobal.swc in Engine Settings to rebuild AS3"
        }
        return try {
            validatePlayerGlobalSwc(target)
            setPlayerGlobalConfiguration(target)
            "PlayerGlobal ready · ${target.length() / 1024} KB"
        } catch (failure: Throwable) {
            val reason = rootCause(failure).message ?: rootCause(failure).javaClass.simpleName
            DiagnosticLogger.warn("PLAYERGLOBAL_INVALID", reason)
            "PlayerGlobal invalid · replace the SWC in Engine Settings ($reason)"
        }
    }

    fun openProject(
        uri: Uri,
        displayName: String,
        onProgress: (String) -> Unit = {},
    ): ProjectInfo = lock.withLock {
        val operationStarted = System.nanoTime()
        val safeName = displayName.substringAfterLast('/').ifBlank { "input.swf" }
        fun stage(name: String) {
            onProgress(name)
            DiagnosticLogger.info("SWF_OPEN_STAGE", name)
        }
        fun elapsedMs(): Long = (System.nanoTime() - operationStarted) / 1_000_000L

        var failureLogged = false
        try {
            requireEngineReady()
            if (!safeName.endsWith(".swf", ignoreCase = true)) throw EngineException("Select an SWF file")

            val id = UUID.randomUUID().toString()
            val project = projectDir(id)
            val exportDir = File(project, "export")
            if (!project.mkdirs() && !project.isDirectory) throw EngineException("Could not create the private SWF project folder")
            if (!exportDir.mkdirs() && !exportDir.isDirectory) throw EngineException("Could not create the SWF export folder")
            val source = File(project, "source.swf")

            try {
                stage("Copying selected SWF into secure app storage…")
                val input = context.contentResolver.openInputStream(uri)
                    ?: throw EngineException("Android could not read the selected document")
                var copied = 0L
                input.use { stream ->
                    FileOutputStream(source).use { output ->
                        val buffer = ByteArray(64 * 1024)
                        var lastReportedMb = 0L
                        while (true) {
                            val count = stream.read(buffer)
                            if (count < 0) break
                            copied += count
                            if (copied > MAX_SWF_BYTES) {
                                throw EngineException("SWF exceeds the ${MAX_SWF_BYTES / MIB} MiB limit")
                            }
                            output.write(buffer, 0, count)
                            val copiedMb = copied / MIB
                            if (copiedMb >= lastReportedMb + 8L) {
                                lastReportedMb = copiedMb
                                onProgress("Copying SWF… ${copiedMb} MiB")
                            }
                        }
                        output.fd.sync()
                    }
                }
                DiagnosticLogger.info("SWF_COPY_COMPLETE", "name=$safeName bytes=$copied elapsedMs=${elapsedMs()}")
                if (copied < 8L) throw EngineException("The selected file is too small to be a valid SWF")

                stage("Validating SWF header and compression…")
                validateSwf(source)
                val signature = FileInputStream(source).use { input -> ByteArray(3).also { input.read(it) }.toString(Charsets.US_ASCII) }
                DiagnosticLogger.info("SWF_VALIDATED", "signature=$signature bytes=${source.length()}")

                stage("Parsing SWF structure with FFDec…")
                val parseStarted = System.nanoTime()
                // Keep only lightweight names from this first pass. Retaining SWF/ABC/ScriptPack
                // instances while exporting is expensive on Android Go devices.
                val exportSession = createExportSession(source) { progress -> onProgress(progress) }
                DiagnosticLogger.info(
                    "SWF_PARSE_COMPLETE",
                    "elapsedMs=${(System.nanoTime() - parseStarted) / 1_000_000L} packages=${exportSession.packageCount} classes=${exportSession.classes.size}",
                )

                stage("Indexing ActionScript 3 packages…")
                val packageCount = exportSession.packageCount
                val plannedClassCount = exportSession.classes.size
                DiagnosticLogger.info("SWF_AS3_INDEX_COMPLETE", "packages=$packageCount classes=$plannedClassCount elapsedMs=${elapsedMs()}")
                if (packageCount == 0 || plannedClassCount == 0) {
                    throw EngineException("This SWF does not contain editable ActionScript 3 classes")
                }

                stage("Exporting ActionScript 3 classes…")
                val exportReport = exportScripts(exportDir, exportSession, onProgress)
                val scripts = File(exportDir, "scripts")
                val count = countAsFiles(scripts)
                DiagnosticLogger.info("SWF_EXPORT_COMPLETE", "packages=$packageCount plannedClasses=$plannedClassCount scriptFiles=$count elapsedMs=${elapsedMs()} report=${exportReport.takeLast(4_000)}")
                if (!scripts.isDirectory || count == 0) {
                    throw EngineException(
                        "FFDec loaded $packageCount AS3 packages but exported no .as files.\n${exportReport.takeLast(MAX_LOG_CHARS)}"
                    )
                }

                stage("Saving project index and original-script snapshot…")
                writeOriginalSnapshot(project, exportDir)
                val info = ProjectInfo(id, safeName, count, treeNode(scripts, exportDir))
                touchProject(project)
                cleanupProjectsLocked(id)
                DiagnosticLogger.info("SWF_OPEN_SUCCESS", "name=$safeName projectId=$id packages=$packageCount plannedClasses=$plannedClassCount scriptFiles=$count totalElapsedMs=${elapsedMs()}")
                val skippedMarker = Regex("failed classes: (\\d+)").find(exportReport)
                val skippedCount = skippedMarker?.groupValues?.getOrNull(1)?.toIntOrNull() ?: 0
                onProgress(
                    if (skippedCount > 0) "Loaded ${info.scriptFiles} ActionScript files · $skippedCount classes could not be exported (see diagnostics)"
                    else "Loaded ${info.scriptFiles} ActionScript files"
                )
                info
            } catch (failure: Throwable) {
                failureLogged = true
                val cause = rootCause(failure)
                DiagnosticLogger.exception("SWF_OPEN_FAILED", failure, "name=$safeName bytesCopied=${source.length()} elapsedMs=${elapsedMs()}")
                if (cause is OutOfMemoryError) {
                    // Preserve the copied original SWF for diagnosis/retry. Do not erase the
                    // only local copy when Android's small heap is exhausted.
                    DiagnosticLogger.warn("SWF_OPEN_OOM_SOURCE_PRESERVED", "source=${source.name} bytes=${source.length()} projectId=$id")
                } else {
                    project.deleteRecursively()
                }
                throw failure
            }
        } catch (failure: Throwable) {
            // Include failures that happen before the project directory is created.
            if (!failureLogged) DiagnosticLogger.exception("SWF_OPEN_ABORTED", failure, "name=$safeName elapsedMs=${elapsedMs()}")
            throw failure
        }
    }

    /** Rebuilds the lightweight project model from app-private files after process recreation. */
    fun restoreProject(projectId: String, displayName: String): ProjectInfo? = lock.withLock {
        requireEngineReady()
        val project = projectDir(projectId)
        val source = File(project, "source.swf")
        val exportRoot = File(project, "export")
        val scripts = File(exportRoot, "scripts")
        if (project.isSymbolicLink() || !project.isDirectory || source.isSymbolicLink() || !source.isFile ||
            source.length() !in 8..MAX_SWF_BYTES || File(project, "export").isSymbolicLink() ||
            scripts.isSymbolicLink() || !scripts.isDirectory) {
            return@withLock null
        }
        try {
            validateSwf(source)
        } catch (_: Exception) {
            return@withLock null
        }
        if (countAsFiles(scripts) == 0) return@withLock null
        // 1.4.3.x projects have no origin snapshot. Re-export the immutable original SWF
        // to derive a true baseline; hashing the current export would silently classify
        // old user edits as original and a later build would discard them.
        if (!originSnapshotFile(project).isFile) {
            migrateOriginalSnapshot(project, source)
        }
        val safeName = displayName.substringAfterLast('/').ifBlank { "restored.swf" }
        touchProject(project)
        cleanupProjectsLocked(projectId)
        ProjectInfo(projectId, safeName, countAsFiles(scripts), treeNode(scripts, exportRoot))
    }

    /** Save an editor draft separately. It is not imported until the user saves the AS3 file. */
    fun saveDraft(projectId: String, relativePath: String, content: String) = lock.withLock {
        val project = projectDir(projectId)
        val source = safeScriptFile(project, relativePath)
        val bytes = content.toByteArray(Charsets.UTF_8)
        if (bytes.size > MAX_AS_FILE_BYTES) throw EngineException("AS3 draft exceeds the 3 MiB editor limit")
        if (content == source.readText(Charsets.UTF_8)) {
            draftFile(project, relativePath).delete()
            touchProject(project)
            return@withLock
        }
        val directory = draftDirectory(project)
        directory.mkdirs()
        val target = draftFile(project, relativePath)
        val temp = File(directory, ".${target.name}.${UUID.randomUUID()}.tmp")
        try {
            FileOutputStream(temp).use { output ->
                output.write(bytes)
                output.fd.sync()
            }
            atomicMove(temp, target)
            touchProject(project)
        } finally {
            temp.delete()
        }
    }

    fun readDraft(projectId: String, relativePath: String): String? = lock.withLock {
        val project = projectDir(projectId)
        val source = safeScriptFile(project, relativePath)
        val draft = draftFile(project, relativePath)
        if (!draft.isFile || draft.isSymbolicLink()) return@withLock null
        if (draft.length() > MAX_AS_FILE_BYTES) {
            draft.delete()
            return@withLock null
        }
        val draftText = draft.readText(Charsets.UTF_8)
        if (draftText == source.readText(Charsets.UTF_8)) {
            draft.delete()
            return@withLock null
        }
        draftText
    }

    fun clearDraft(projectId: String, relativePath: String) = lock.withLock {
        val project = projectDir(projectId)
        safeScriptFile(project, relativePath)
        draftFile(project, relativePath).delete()
        touchProject(project)
    }

    fun loadTree(projectId: String): TreeNode = lock.withLock {
        val project = projectDir(projectId)
        val exportPath = File(project, "export")
        val scriptsPath = File(exportPath, "scripts")
        if (exportPath.isSymbolicLink() || scriptsPath.isSymbolicLink() || !scriptsPath.isDirectory) {
            throw EngineException("The project's AS3 export folder is missing or unsafe")
        }
        val exportRoot = exportPath.canonicalFile
        val scripts = scriptsPath.canonicalFile
        if (!exportRoot.toPath().startsWith(project.canonicalFile.toPath()) ||
            !scripts.toPath().startsWith(exportRoot.toPath())) {
            throw EngineException("The project's AS3 export folder escaped private project storage")
        }
        treeNode(scripts, exportRoot)
    }

    fun readFile(projectId: String, relativePath: String): String = lock.withLock {
        val file = safeScriptFile(projectDir(projectId), relativePath)
        if (file.length() > MAX_AS_FILE_BYTES) {
            throw EngineException("AS3 file is larger than 3 MiB; open it outside the text editor")
        }
        file.readText(Charsets.UTF_8)
    }

    fun saveFile(projectId: String, relativePath: String, content: String) = lock.withLock {
        val project = projectDir(projectId)
        val file = safeScriptFile(project, relativePath)
        val bytes = content.toByteArray(Charsets.UTF_8)
        if (bytes.size > MAX_AS_FILE_BYTES) throw EngineException("AS3 source exceeds the 3 MiB editor limit")
        val temp = File(file.parentFile, ".${file.name}.${UUID.randomUUID()}.tmp")
        try {
            FileOutputStream(temp).use { output ->
                output.write(bytes)
                output.fd.sync()
            }
            atomicMove(temp, file)
            draftFile(project, relativePath).delete()
            touchProject(project)
        } finally {
            temp.delete()
        }
    }

    fun search(projectId: String, query: String, caseSensitive: Boolean): SearchResponse = lock.withLock {
        require(query.isNotEmpty()) { "Search text cannot be empty" }
        val project = projectDir(projectId)
        searchPaths(project, allScriptPaths(project), query, caseSensitive)
    }

    fun searchWithinResults(
        projectId: String,
        query: String,
        paths: List<String>,
        caseSensitive: Boolean,
    ): SearchResponse = lock.withLock {
        require(query.isNotEmpty()) { "Filter text cannot be empty" }
        val project = projectDir(projectId)
        searchPaths(project, paths.distinct(), query, caseSensitive)
    }

    /**
     * Replace All stages every changed file before committing any target. A failed rollback
     * leaves its backup on disk and reports the exact recovery paths instead of hiding errors.
     */
    fun replaceInResults(
        projectId: String,
        query: String,
        replacement: String,
        paths: List<String>,
        caseSensitive: Boolean,
    ): ReplaceResult = lock.withLock {
        require(query.isNotEmpty()) { "Search text cannot be empty" }
        require(paths.size <= MAX_REPLACE_FILES) { "Too many files selected for one Replace All transaction" }

        val project = projectDir(projectId)
        val staged = mutableListOf<StagedFile>()
        val committed = mutableListOf<StagedFile>()
        var transactionCommitted = false
        var replacements = 0

        try {
            for (path in paths.distinct()) {
                val source = safeScriptFile(project, path)
                if (source.length() > MAX_AS_FILE_BYTES) throw EngineException("${source.name} is larger than 3 MiB")
                val original = source.readText(Charsets.UTF_8)
                val (changedText, count) = As3TextOps.replaceAllCounted(original, query, replacement, caseSensitive)
                if (count == 0) continue

                val stage = File(source.parentFile, ".${source.name}.${UUID.randomUUID()}.stage")
                val backup = File(source.parentFile, ".${source.name}.${UUID.randomUUID()}.backup")
                try {
                    FileOutputStream(stage).use { output ->
                        output.write(changedText.toByteArray(Charsets.UTF_8))
                        output.fd.sync()
                    }
                    staged += StagedFile(source, stage, backup)
                    replacements += count
                } catch (failure: Throwable) {
                    stage.delete()
                    throw failure
                }
            }

            for (item in staged) {
                atomicMove(item.target, item.backup)
                try {
                    atomicMove(item.stage, item.target)
                    committed += item
                } catch (commitFailure: Throwable) {
                    try {
                        if (item.backup.exists()) atomicMove(item.backup, item.target)
                    } catch (restoreFailure: Throwable) {
                        throw EngineException(
                            "Replace All failed and the current file could not be restored. Backup preserved at " +
                                "${item.backup.absolutePath}; restore error: ${restoreFailure.message}"
                        )
                    }
                    throw commitFailure
                }
            }

            transactionCommitted = true
            staged.forEach { item -> runCatching { draftFile(project, item.target.relativeTo(File(project, "export")).invariantSeparatorsPath).delete() } }
            touchProject(project)
            ReplaceResult(replacements, staged.size)
        } catch (failure: Throwable) {
            if (!transactionCommitted && committed.isNotEmpty()) {
                val rollbackFailures = mutableListOf<String>()
                for (item in committed.asReversed()) {
                    try {
                        if (item.target.exists() && !item.target.delete()) {
                            throw IOException("Could not remove the newly committed file")
                        }
                        if (item.backup.exists()) atomicMove(item.backup, item.target)
                    } catch (rollbackFailure: Throwable) {
                        rollbackFailures += "${item.target.absolutePath} (backup: ${item.backup.absolutePath}): ${rollbackFailure.message}"
                    }
                }
                if (rollbackFailures.isNotEmpty()) {
                    throw EngineException(
                        "Replace All failed and rollback was incomplete. Do not delete the preserved backup files:\n" +
                            rollbackFailures.joinToString("\n") + "\nOriginal error: ${failure.message}"
                    )
                }
            }
            throw failure
        } finally {
            staged.forEach { item ->
                item.stage.delete()
                if (transactionCommitted || !item.backup.exists()) item.backup.delete()
            }
        }
    }

    /**
     * Build always starts from source.swf, never from a previous rebuilt output. Only files
     * whose SHA-256 differs from the original export snapshot are passed through the importer.
     */
    fun buildSwf(projectId: String): File = lock.withLock {
        requireEngineReady()
        val project = projectDir(projectId)
        val source = File(project, "source.swf")
        val exportRoot = File(project, "export")
        val scriptsRoot = File(exportRoot, "scripts")
        if (!source.isFile || !scriptsRoot.isDirectory) {
            throw EngineException("Project is incomplete; reopen the source SWF")
        }
        validateSwf(source)

        val currentHashes = scriptHashes(exportRoot)
        if (currentHashes.isEmpty()) throw EngineException("The project contains no exported AS3 source files")
        val baseline = readOriginalSnapshot(project)
        val deleted = baseline.keys - currentHashes.keys
        if (deleted.isNotEmpty()) {
            throw EngineException(
                "Deleting AS3 class files is not supported by this importer. Restore these files first:\n" +
                    deleted.sorted().take(12).joinToString("\n")
            )
        }
        val changedPaths = currentHashes.keys.filter { path -> baseline[path] != currentHashes[path] }

        val output = File(project, "rebuilt-${UUID.randomUUID()}.swf")
        val temp = File(project, ".${output.name}.${UUID.randomUUID()}.tmp")
        try {
            if (changedPaths.isEmpty()) {
                copyAndSync(source, temp)
            } else {
                val swf = loadSwf(source)
                val packs = as3Packs(swf)
                if (packs.isEmpty()) throw EngineException("The original SWF no longer contains AS3 packages")

                val importReport = importScripts(swf, packs, exportRoot, changedPaths)
                // ImportScripts must report at least one changed script; a successful method
                // invocation with a zero count is not an applied import.
                check(Regex("returned=(\\d+)").find(importReport)?.groupValues?.getOrNull(1)?.toIntOrNull()?.let { it > 0 } == true) {
                    "FFDec importer did not confirm any imported scripts: $importReport"
                }
                // The FFDec importer marks script/ABC structures, but container modified flags
                // are propagated explicitly before writing.
                // The proven FFDec integration explicitly marks each owning ABC tag and
                // the SWF itself modified after AS3 import. Some importer paths update
                // code structures without propagating the modified flag to the container.
                val modifiedReport = markSwfModified(swf)
                DiagnosticLogger.info("SWF_MODIFIED_FLAGS", modifiedReport)
                writeSwf(swf, temp)
                validateSwf(temp)
                // Reparse the output once and re-export only changed ScriptPacks. Comparing
                // lexical tokens proves that FFDec actually compiled the edited source into
                // the generated ABC; a non-identical SWF hash alone is not sufficient.
                val rebuiltSwf = loadSwf(temp)
                val rebuiltPacks = as3Packs(rebuiltSwf)
                if (rebuiltPacks.isEmpty()) {
                    throw EngineException("The rebuilt SWF is readable, but its AS3 packages are missing")
                }
                verifyImportedScripts(rebuiltSwf, rebuiltPacks, project, changedPaths)
            }

            validateSwf(temp)
            atomicMove(temp, output)
            touchProject(project)
            output
        } catch (failure: Throwable) {
            temp.delete()
            output.delete()
            throw failure
        } finally {
            temp.delete()
        }
    }

    // -------------------------------------------------------------------------
    // FFDec direct-Java bridge
    // -------------------------------------------------------------------------

    private fun loadSwf(file: File): Any {
        validateSwf(file)
        val type = Class.forName(SWF_CLASS)
        val constructor = type.getConstructor(InputStream::class.java, Boolean::class.javaPrimitiveType)
        return FileInputStream(file).use { input ->
            try {
                constructor.newInstance(input, true)
            } catch (failure: Throwable) {
                val cause = rootCause(failure)
                if (cause is OutOfMemoryError) throw cause
                throw EngineException("FFDec could not parse ${file.name}: ${cause.message}")
            }
        }
    }

    private fun as3Packs(swf: Any): List<Any> {
        val value = invokeNoArgs(swf, "getAS3Packs")
            ?: throw EngineException("This FFDec build does not expose SWF.getAS3Packs()")
        val list = value as? List<*> ?: throw EngineException("FFDec returned an unexpected AS3 package collection")
        return list.filterNotNull()
    }

    /** Parse the source exactly once and retain its ScriptPack references for one export pass. */
    private fun createExportSession(
        source: File,
        onProgress: (String) -> Unit = {},
    ): ExportSession {
        val swf = loadSwf(source)
        val packs = as3Packs(swf)
        val classes = classEntries(packs, onProgress)
        val abcIndex = invokeNoArgs(swf, "getLocalAbcIndex")
            ?: invokeNoArgs(swf, "getAbcIndex")
            ?: throw EngineException("FFDec SWF did not provide an ABC index for script export")
        return ExportSession(packs.size, abcIndex, classes)
    }

    /** Optional FFDec reflection must never swallow OutOfMemoryError. */
    private inline fun <T> optionalCall(block: () -> T): T? {
        return try {
            block()
        } catch (failure: Throwable) {
            val cause = rootCause(failure)
            if (cause is OutOfMemoryError) throw cause
            null
        }
    }

    private fun classEntry(pack: Any): ClassEntry? {
        val classPath = optionalCall { invokeNoArgs(pack, "getClassPath") } ?: return null
        val simple = optionalCall { readPublicField(classPath, "className") as? String }
            ?.takeIf(::isSafeClassSegment) ?: return null
        val packageName = optionalCall { readPublicField(classPath, "packageStr")?.toString().orEmpty() }.orEmpty()
        if (packageName.isNotBlank() && packageName.split('.').any { !isSafeClassSegment(it) }) return null
        val full = if (packageName.isBlank()) simple else "$packageName.$simple"
        return ClassEntry(full, simple, packageName, pack)
    }

    private fun classEntries(
        packs: List<Any>,
        onProgress: (String) -> Unit = {},
    ): List<ClassEntry> {
        val result = ArrayList<ClassEntry>(packs.size)
        val seen = HashSet<String>(packs.size)
        for ((index, pack) in packs.withIndex()) {
            if (index == 0 || (index + 1) % 25 == 0 || index == packs.lastIndex) {
                val message = "Indexing AS3 class paths… ${index + 1}/${packs.size}"
                onProgress(message)
                if (index == 0 || (index + 1) % 100 == 0 || index == packs.lastIndex) {
                    DiagnosticLogger.info("SWF_CLASS_INDEX_PROGRESS", message)
                }
            }
            val entry = classEntry(pack) ?: continue
            if (seen.add(entry.fullName)) result += entry
        }
        result.sortBy { it.fullName }
        return result
    }

    /**
     * Sequential, single-model export.
     *
     * The old batch exporter reparsed the complete SWF 29 times for this 568-class project.
     * That caused steadily increasing ART/FFDec finalizer pressure and eventually stalled
     * the parser for minutes. This implementation parses once, exports directly to files,
     * and performs GC only when measured heap pressure crosses a threshold.
     */
    private fun exportScripts(
        exportRoot: File,
        session: ExportSession,
        onProgress: (String) -> Unit = {},
    ): String {
        exportRoot.deleteRecursively()
        if (!exportRoot.mkdirs() && !exportRoot.isDirectory) {
            throw EngineException("Could not create the AS3 export directory")
        }
        val scriptsRoot = File(exportRoot, "scripts")
        if (!scriptsRoot.mkdirs() && !scriptsRoot.isDirectory) {
            throw EngineException("Could not create the AS3 scripts export directory")
        }

        val runtime = Runtime.getRuntime()
        val maxHeap = runtime.maxMemory().coerceAtLeast(1L)
        val softLimit = (maxHeap * 0.72).toLong()
        val hardLimit = (maxHeap * 0.88).toLong()
        val exportStarted = System.nanoTime()
        var exported = 0
        var fallback = 0
        var failed = 0
        var oomCount = 0
        var gcCount = 0
        var lastGcAtClass = 0
        var lastProgressAtNs = 0L
        val details = StringBuilder()

        DiagnosticLogger.info(
            "SWF_EXPORT_PLAN",
            "strategy=single-model-sequential classes=${session.classes.size} packages=${session.packageCount} maxHeapBytes=$maxHeap softLimitBytes=$softLimit hardLimitBytes=$hardLimit",
        )

        val settings = createScriptExportSettings(Class.forName(SCRIPT_EXPORT_SETTINGS_CLASS), scriptExportMode())
        for ((index, entry) in session.classes.withIndex()) {
            val classStarted = System.nanoTime()
            val global = index + 1
            val usedBefore = runtime.totalMemory() - runtime.freeMemory()

            // Full GC is expensive on Android. Under soft pressure, wait for a wider class
            // interval; hard pressure still triggers an immediate reclaim attempt.
            val collectionDue = global - lastGcAtClass >= 8 || usedBefore >= hardLimit
            if (usedBefore >= softLimit && collectionDue) {
                val gcStarted = System.nanoTime()
                System.gc()
                gcCount++
                lastGcAtClass = global
                val usedAfterGc = runtime.totalMemory() - runtime.freeMemory()
                DiagnosticLogger.info(
                    "SWF_EXPORT_MEMORY_RECLAIM",
                    "class=$global/${session.classes.size} usedBeforeBytes=$usedBefore usedAfterBytes=$usedAfterGc maxHeapBytes=$maxHeap gcElapsedMs=${(System.nanoTime() - gcStarted) / 1_000_000L}",
                )
            }

            val message = "Exporting AS3 classes… $global/${session.classes.size} · ${entry.fullName}"
            val nowNs = System.nanoTime()
            // The UI progress bridge posts to the main looper. Publishing each class created
            // hundreds of redundant main-thread updates for large SWFs, so cap updates at ~4/s.
            if (global == 1 || global == session.classes.size ||
                nowNs - lastProgressAtNs >= 250_000_000L) {
                onProgress(message)
                lastProgressAtNs = nowNs
            }
            if (global == 1 || global % 10 == 0 || global == session.classes.size) {
                DiagnosticLogger.info("SWF_EXPORT_PROGRESS", "$message elapsedMs=${(System.nanoTime() - exportStarted) / 1_000_000L}")
            }

            // Resolve the deterministic destination before invoking FFDec so even an OOM
            // during path discovery can clean up a partial file without allocating again.
            var target: File? = classScriptFile(scriptsRoot, entry)
            var exportFailure = ""
            var classOom = false
            try {
                val fileResult = invokeCompatible(
                    entry.pack.javaClass,
                    entry.pack,
                    "getExportFile",
                    listOf(scriptsRoot.absolutePath, settings),
                )
                val rawTarget = fileResult.value as? File
                if (!fileResult.invoked || rawTarget == null) {
                    exportFailure = "ScriptPack path failed: ${fileResult.failure}"
                } else {
                    val safeTarget = requireExportTargetInside(scriptsRoot, rawTarget)
                    target = safeTarget
                    if (safeTarget.exists() && !safeTarget.delete()) {
                        throw EngineException("Could not replace a previous partial export: ${safeTarget.name}")
                    }
                    val exportResult = invokeCompatible(
                        entry.pack.javaClass,
                        entry.pack,
                        "export",
                        listOf(session.abcIndex, safeTarget, settings, false),
                    )
                    if (exportResult.invoked && safeTarget.isFile && safeTarget.length() > 0L) {
                        exported++
                    } else {
                        exportFailure = "ScriptPack export failed: ${exportResult.failure}"
                    }
                }
            } catch (failure: Throwable) {
                val cause = rootCause(failure)
                if (cause is OutOfMemoryError) {
                    classOom = true
                    oomCount++
                    val partial = target ?: classScriptFile(scriptsRoot, entry)
                    if (partial.isFile) partial.delete()
                    exportFailure = "OutOfMemoryError while exporting ${entry.fullName}"
                    System.gc()
                    gcCount++
                    lastGcAtClass = global
                    DiagnosticLogger.warn(
                        "SWF_EXPORT_CLASS_OOM",
                        "class=$global/${session.classes.size} name=${entry.fullName} usedHeapBytes=${runtime.totalMemory() - runtime.freeMemory()} maxHeapBytes=$maxHeap",
                    )
                } else {
                    exportFailure = "${cause.javaClass.simpleName}: ${cause.message}"
                    DiagnosticLogger.exception(
                        "SWF_EXPORT_CLASS_EXCEPTION",
                        cause,
                        "class=$global/${session.classes.size} name=${entry.fullName} maxHeapBytes=$maxHeap",
                    )
                }
            }

            if (exportFailure.isNotBlank() && !classOom) {
                DiagnosticLogger.warn(
                    "SWF_EXPORT_CLASS_FAILED",
                    "class=$global/${session.classes.size} name=${entry.fullName} reason=${exportFailure.take(700)}",
                )
            }

            val outputTarget = target ?: classScriptFile(scriptsRoot, entry)
            if (exportFailure.isNotBlank() && outputTarget.isFile) outputTarget.delete()
            if (!outputTarget.isFile || outputTarget.length() == 0L) {
                val usedNow = runtime.totalMemory() - runtime.freeMemory()
                // toSource() builds an in-memory String. Do not invoke it after OOM or when
                // less than 28% of the Java heap remains available.
                if (!classOom && usedNow < (maxHeap * 0.70).toLong()) {
                    try {
                        val recovered = sourceForClass(entry, session.abcIndex)
                        if (!recovered.isNullOrBlank() && !recovered.startsWith("// AS3 unavailable")) {
                            outputTarget.parentFile?.mkdirs()
                            atomicWriteText(outputTarget, recovered)
                            fallback++
                        } else {
                            failed++
                            if (exportFailure.isNotBlank()) details.append(entry.fullName).append(": ").append(exportFailure).append('\n')
                        }
                    } catch (failure: Throwable) {
                        if (rootCause(failure) is OutOfMemoryError) {
                            oomCount++
                            System.gc()
                            gcCount++
                            lastGcAtClass = global
                            DiagnosticLogger.warn("SWF_EXPORT_FALLBACK_OOM", "class=$global name=${entry.fullName}")
                        }
                        failed++
                        details.append(entry.fullName).append(" fallback failed: ")
                            .append(rootCause(failure).message ?: failure.javaClass.simpleName).append('\n')
                    }
                } else {
                    failed++
                    if (exportFailure.isNotBlank()) details.append(entry.fullName).append(": ").append(exportFailure).append('\n')
                }
            }

            val classElapsed = (System.nanoTime() - classStarted) / 1_000_000L
            val usedAfter = runtime.totalMemory() - runtime.freeMemory()
            if (global == 1 || global % 10 == 0 || global == session.classes.size || classOom) {
                DiagnosticLogger.info(
                    "SWF_EXPORT_CLASS_COMPLETE",
                    "class=$global/${session.classes.size} name=${entry.fullName} exported=$exported fallback=$fallback failed=$failed oom=$oomCount usedHeapBytes=$usedAfter maxHeapBytes=$maxHeap classElapsedMs=$classElapsed",
                )
            }

            // Protect against a permanently wedged heap. A few pathological classes may be
            // skipped, but the remaining project can still be indexed and edited.
            if (oomCount >= 4 && usedAfter >= hardLimit) {
                val remaining = session.classes.size - global
                failed += remaining
                details.append("Stopped after repeated memory exhaustion; skipped remaining ")
                    .append(remaining).append(" classes.\n")
                DiagnosticLogger.warn("SWF_EXPORT_EARLY_STOP", "atClass=$global remaining=$remaining usedHeapBytes=$usedAfter maxHeapBytes=$maxHeap")
                break
            }

            if (details.length > MAX_LOG_CHARS) details.delete(0, details.length - MAX_LOG_CHARS / 2)
        }

        val exportedCount = countAsFiles(scriptsRoot)
        val elapsedMs = (System.nanoTime() - exportStarted) / 1_000_000L
        DiagnosticLogger.info(
            "SWF_EXPORT_SUMMARY",
            "classes=${session.classes.size} exported=$exported fallback=$fallback failed=$failed oom=$oomCount gcCount=$gcCount scriptFiles=$exportedCount elapsedMs=$elapsedMs usedHeapBytes=${runtime.totalMemory() - runtime.freeMemory()} maxHeapBytes=$maxHeap",
        )
        details.append("FFDec ScriptPacks: ").append(session.classes.size)
            .append(" · ScriptPack exports: ").append(exported)
            .append(" · script files: ").append(exportedCount)
            .append(" · fallback files: ").append(fallback)
            .append(" · failed classes: ").append(failed)
            .append(" · strategy: single-model-sequential")
            .append(" · gcCount: ").append(gcCount)
            .append(" · elapsedMs: ").append(elapsedMs)

        if (exportedCount == 0 && fallback == 0 && oomCount > 0) {
            // Keep the copied SWF so the user can retry with a less expensive mode later.
            throw OutOfMemoryError("FFDec export exhausted the Android heap before producing any AS3 files")
        }
        return details.toString().takeLast(MAX_LOG_CHARS)
    }

    private fun createScriptExportSettings(type: Class<*>, mode: Any): Any {
        val constructor = type.declaredConstructors.firstOrNull { candidate ->
            val parameters = candidate.parameterTypes
            parameters.size == 5 &&
                parameters[0].isAssignableFrom(mode.javaClass) &&
                parameters.drop(1).all { it == Boolean::class.javaPrimitiveType || it == java.lang.Boolean::class.java }
        } ?: throw EngineException("FFDec ScriptExportSettings(mode, boolean, boolean, boolean, boolean) constructor is missing")

        return try {
            constructor.isAccessible = true
            constructor.newInstance(mode, false, false, false, false)
        } catch (failure: Throwable) {
            val cause = rootCause(failure)
            if (cause is OutOfMemoryError) throw cause
            throw EngineException("Could not create FFDec ScriptExportSettings: ${cause.message}")
        }
    }

    private fun requireExportTargetInside(scriptsRoot: File, target: File): File {
        val root = scriptsRoot.canonicalFile.toPath()
        val canonicalTarget = target.canonicalFile.toPath()
        if (!canonicalTarget.startsWith(root)) {
            throw EngineException("FFDec generated an AS3 export path outside the scripts directory")
        }
        return target
    }

    private fun classScriptFile(scriptsRoot: File, entry: ClassEntry): File {
        val packagePath = entry.packageName.replace('.', File.separatorChar)
        val candidate = if (packagePath.isBlank()) File(scriptsRoot, "${entry.simpleName}.as")
        else File(File(scriptsRoot, packagePath), "${entry.simpleName}.as")
        val root = scriptsRoot.canonicalFile.toPath()
        val canonical = candidate.canonicalFile.toPath()
        if (!canonical.startsWith(root)) throw EngineException("FFDec class path escaped the export directory")
        return candidate
    }

    private fun sourceForClass(entry: ClassEntry, abcIndex: Any): String? {
        val writer = createTextWriter() ?: return null
        val mode = scriptExportMode()
        val convertData = optionalCall {
            instantiateWithDefaults(Class.forName(CONVERT_DATA_CLASS))
        }

        val methods = entry.pack.javaClass.methods.filter { it.name == "toSource" }
            .sortedBy { it.parameterTypes.size }
        for (method in methods) {
            val args = arrayOfNulls<Any>(method.parameterTypes.size)
            for (i in method.parameterTypes.indices) {
                val parameter = method.parameterTypes[i]
                args[i] = when {
                    parameter.isInstance(abcIndex) -> abcIndex
                    parameter.isInstance(writer) -> writer
                    parameter.isInstance(mode) -> mode
                    convertData != null && parameter.isInstance(convertData) -> convertData
                    java.util.List::class.java.isAssignableFrom(parameter) -> ArrayList<Any>()
                    parameter.isPrimitive -> primitiveDefault(parameter)
                    else -> null
                }
            }
            try {
                method.isAccessible = true
                val result = method.invoke(entry.pack, *args)
                val text = (result as? String)?.takeIf { it.isNotBlank() } ?: writer.toString()
                if (text.isNotBlank()) return text
            } catch (failure: Throwable) {
                val cause = rootCause(failure)
                if (cause is OutOfMemoryError) throw cause
                // Try another overload. The exporter path remains the primary path.
            }
        }

        return null
    }

    private fun createTextWriter(): Any? {
        for (name in WRITER_CLASSES) {
            val type = optionalCall { Class.forName(name) } ?: continue
            val constructors = type.declaredConstructors.sortedWith(
                compareBy<Constructor<*>>({ it.parameterCount }, { it.toGenericString() })
            )
            for (constructor in constructors) {
                val args = arrayOfNulls<Any>(constructor.parameterCount)
                for (index in constructor.parameterTypes.indices) {
                    val parameter = constructor.parameterTypes[index]
                    args[index] = when {
                        parameter == StringBuilder::class.java -> StringBuilder()
                        parameter.isPrimitive && parameter.name == "int" -> 4
                        parameter.isPrimitive -> primitiveDefault(parameter)
                        else -> null
                    }
                }
                try {
                    constructor.isAccessible = true
                    val writer = constructor.newInstance(*args)
                    if (writer != null) return writer
                } catch (failure: Throwable) {
                    if (rootCause(failure) is OutOfMemoryError) throw rootCause(failure)
                    // Try another FFDec writer constructor.
                }
            }
        }
        return null
    }

    private fun scriptExportMode(): Any {
        val type = Class.forName(SCRIPT_EXPORT_MODE_CLASS)
        val constants = type.enumConstants ?: throw EngineException("FFDec ScriptExportMode is not an enum")
        return constants.firstOrNull { it.toString() == "AS" }
            ?: throw EngineException("FFDec ScriptExportMode.AS is unavailable")
    }

    /**
     * Import only ScriptPacks whose exported source hash changed. FFDec's official
     * importer accepts a scripts-directory root and a subset of ScriptPacks; this
     * avoids recompiling hundreds of untouched classes and makes per-file errors visible.
     */
    private fun importScripts(
        swf: Any,
        packs: List<Any>,
        exportRoot: File,
        changedPaths: List<String>,
    ): String {
        val replacer = createAs3Replacer()
            ?: throw EngineException("FFDec AS3 replacer could not be created")
        val root = exportRoot.canonicalFile
        val scriptsDir = File(root, "scripts").canonicalFile
        if (!scriptsDir.isDirectory || !scriptsDir.toPath().startsWith(root.toPath())) {
            throw EngineException("AS3 source directory is missing or unsafe: ${scriptsDir.absolutePath}")
        }
        if (changedPaths.isEmpty()) throw EngineException("There are no changed AS3 source files to import")

        val settings = createScriptExportSettings(
            Class.forName(SCRIPT_EXPORT_SETTINGS_CLASS),
            scriptExportMode(),
        )
        val wanted = changedPaths.map { it.replace('\\', '/') }.toSet()
        val selected = ArrayList<Any>(wanted.size)
        val matched = linkedSetOf<String>()
        val pathErrors = mutableListOf<String>()
        for (pack in packs) {
            val result = invokeCompatible(
                pack.javaClass, pack, "getExportFile", listOf(scriptsDir.absolutePath, settings),
            )
            val exportedFile = result.value as? File
            if (!result.invoked || exportedFile == null) {
                pathErrors += "${pack.javaClass.simpleName}: ${result.failure}"
                continue
            }
            val canonical = exportedFile.canonicalFile
            if (!canonical.toPath().startsWith(scriptsDir.toPath())) {
                throw EngineException("FFDec generated an unsafe import path: ${canonical.absolutePath}")
            }
            val relative = canonical.relativeTo(root).invariantSeparatorsPath
            if (relative in wanted) {
                if (!canonical.isFile) {
                    throw EngineException("Changed ActionScript file is missing on disk: $relative")
                }
                val simpleFlag = runCatching { readPublicField(pack, "isSimple") as? Boolean }.getOrNull()
                if (simpleFlag != true) {
                    throw EngineException(
                        "FFDec ScriptPack is not importable as a simple AS3 class: $relative (isSimple=$simpleFlag)",
                    )
                }
                selected += pack
                matched += relative
            }
        }

        val unmatched = wanted - matched
        if (unmatched.isNotEmpty()) {
            throw EngineException(
                "Could not map changed AS3 file(s) to FFDec ScriptPacks:\n" +
                    unmatched.sorted().take(20).joinToString("\n") +
                    if (pathErrors.isNotEmpty()) "\nPath lookup diagnostics:\n${pathErrors.takeLast(8).joinToString("\n")}" else "",
            )
        }
        if (selected.size != wanted.size) {
            throw EngineException("FFDec mapped ${selected.size} ScriptPacks for ${wanted.size} changed files")
        }

        val importerClass = IMPORTER_CLASSES.firstNotNullOfOrNull { name ->
            runCatching { Class.forName(name) }.getOrNull()
        } ?: throw EngineException("FFDec AS3ScriptImporter class is missing")
        val importer = instantiateWithDefaults(importerClass)
            ?: throw EngineException("Could not instantiate FFDec AS3ScriptImporter")
        val listenerClass = Class.forName("com.jpexs.decompiler.flash.importers.ScriptImporterProgressListener")
        require(listenerClass.isInterface) { "FFDec ScriptImporterProgressListener is not an interface" }

        val successCallbacks = AtomicInteger(0)
        val errorCallbacks = AtomicInteger(0)
        val listener = Proxy.newProxyInstance(
            listenerClass.classLoader ?: importerClass.classLoader,
            arrayOf(listenerClass),
        ) { proxy, method, arguments ->
            when (method.name) {
                "scriptImported" -> { successCallbacks.incrementAndGet(); null }
                "scriptImportError" -> { errorCallbacks.incrementAndGet(); null }
                "toString" -> "FlashForgeScriptImporterListener"
                "hashCode" -> System.identityHashCode(proxy)
                "equals" -> proxy === arguments?.firstOrNull()
                else -> primitiveDefault(method.returnType)
            }
        }

        val method = importerClass.methods.firstOrNull { candidate ->
            val types = candidate.parameterTypes
            candidate.name == "importScripts" && types.size == 5 &&
                types[0].isAssignableFrom(replacer.javaClass) &&
                types[1] == String::class.java &&
                java.util.List::class.java.isAssignableFrom(types[2]) &&
                types[3].isAssignableFrom(listenerClass) &&
                java.util.List::class.java.isAssignableFrom(types[4])
        } ?: throw EngineException(
            "FFDec 26.6.0 five-argument importScripts(replacer, scriptsFolder, packs, listener, dependencies) API is missing",
        )

        val importerMessages = Collections.synchronizedList(mutableListOf<String>())
        val severeLogCount = AtomicInteger(0)
        // FFDec logs parser/compiler failures from several child logger names. Attaching
        // to the package logger captures those messages while the import lock is held.
        val ffdecLogger = Logger.getLogger("com.jpexs")
        val diagnosticHandler = object : Handler() {
            override fun publish(record: LogRecord) {
                if (record.level.intValue() >= Level.WARNING.intValue()) {
                    if (record.level.intValue() >= Level.SEVERE.intValue()) severeLogCount.incrementAndGet()
                    val rawMessage = record.message ?: "FFDec importer warning"
                    val message = if (record.parameters.isNullOrEmpty()) rawMessage else runCatching {
                        java.text.MessageFormat.format(rawMessage, record.parameters)
                    }.getOrDefault(rawMessage)
                    val detail = if (record.thrown != null) {
                        val writer = StringWriter()
                        record.thrown.printStackTrace(PrintWriter(writer))
                        writer.toString().take(1600)
                    } else ""
                    val formatted = "${record.loggerName ?: "FFDec"} ${record.level}: $message" +
                        if (detail.isNotBlank()) "\n$detail" else ""
                    importerMessages += formatted.take(2200)
                    DiagnosticLogger.warn("FFDEC_IMPORT_LOG", formatted.take(1800))
                }
            }
            override fun flush() = Unit
            override fun close() = Unit
        }.apply { level = Level.ALL }
        ffdecLogger.addHandler(diagnosticHandler)
        val returned = try {
            method.isAccessible = true
            method.invoke(importer, replacer, scriptsDir.absolutePath, selected, listener, listOf(swf))
        } catch (failure: Throwable) {
            val cause = rootCause(failure)
            if (cause is OutOfMemoryError) throw cause
            val logged = importerMessages.takeLast(8).joinToString("\n")
            throw EngineException(
                "FFDec AS3 import invocation failed: ${cause.javaClass.simpleName}: ${cause.message}" +
                    if (logged.isNotBlank()) "\nFFDec diagnostics:\n$logged" else "",
            )
        } finally {
            ffdecLogger.removeHandler(diagnosticHandler)
            diagnosticHandler.close()
        }
        val scanned = (returned as? Number)?.toInt()
            ?: throw EngineException("FFDec importer returned a non-numeric count: ${returned?.javaClass?.name ?: "null"}")
        val imported = successCallbacks.get()
        val failed = errorCallbacks.get()
        DiagnosticLogger.info(
            "SWF_IMPORTER_RESULT",
            "matchedFiles=${wanted.size} packs=${selected.size} importerCount=$scanned listenerImported=$imported listenerErrors=$failed severeLogs=${severeLogCount.get()} ffdecMessages=${importerMessages.size} scriptsDir=${scriptsDir.absolutePath}",
        )
        if (scanned != wanted.size || imported != wanted.size || failed != 0 || severeLogCount.get() != 0) {
            val diagnosticText = importerMessages.takeLast(8).joinToString("\n---\n").take(4200)
            val playerGlobalName = runCatching {
                (Class.forName(CONFIGURATION_CLASS).getMethod("getPlayerSWC").invoke(null) as? File)?.name
            }.getOrNull() ?: "missing"
            throw EngineException(
                "FFDec did not compile every changed AS3 file. " +
                    "changed=${wanted.size}, importerCount=$scanned, completionCallbacks=$imported, listenerErrors=$failed, severeLogs=${severeLogCount.get()}. " +
                    "PlayerGlobal=$playerGlobalName. " +
                    if (diagnosticText.isNotBlank()) "\nFFDec diagnostics:\n$diagnosticText" else " No FFDec warning/error message was emitted.",
            )
        }
        return "AS3 importer: returned=$scanned matched=${wanted.size} imported=$imported errors=$failed severeLogs=${severeLogCount.get()} scriptsDir=${scriptsDir.absolutePath}"
    }

    /** Re-export the just-built ABC classes and compare token streams with edited sources. */
    private fun verifyImportedScripts(
        rebuiltSwf: Any,
        rebuiltPacks: List<Any>,
        project: File,
        changedPaths: List<String>,
    ) {
        val exportRoot = File(project, "export").canonicalFile
        val sourceRoot = File(exportRoot, "scripts").canonicalFile
        val verificationRoot = File(project, ".ffdec-verify-${UUID.randomUUID()}")
        val verificationScripts = File(verificationRoot, "scripts")
        if (!verificationScripts.mkdirs() && !verificationScripts.isDirectory) {
            throw EngineException("Could not create temporary FFDec verification folder")
        }
        try {
            val abcIndex = invokeNoArgs(rebuiltSwf, "getLocalAbcIndex")
                ?: invokeNoArgs(rebuiltSwf, "getAbcIndex")
                ?: throw EngineException("Rebuilt SWF does not expose an ABC index for import verification")
            val settings = createScriptExportSettings(
                Class.forName(SCRIPT_EXPORT_SETTINGS_CLASS),
                scriptExportMode(),
            )
            val wanted = changedPaths.map { it.replace('\\', '/') }.toSet()
            val verified = linkedSetOf<String>()
            for (pack in rebuiltPacks) {
                val pathResult = invokeCompatible(
                    pack.javaClass, pack, "getExportFile", listOf(verificationScripts.absolutePath, settings),
                )
                val target = pathResult.value as? File ?: continue
                val canonicalTarget = target.canonicalFile
                if (!canonicalTarget.toPath().startsWith(verificationScripts.toPath())) continue
                val relative = File(sourceRoot, canonicalTarget.relativeTo(verificationScripts).invariantSeparatorsPath)
                    .relativeTo(exportRoot).invariantSeparatorsPath
                if (relative !in wanted) continue

                canonicalTarget.parentFile?.let { if (!it.exists() && !it.mkdirs()) throw EngineException("Could not create verification package folder") }
                val exportResult = invokeCompatible(
                    pack.javaClass, pack, "export", listOf(abcIndex, canonicalTarget, settings, false),
                )
                if (!exportResult.invoked || !canonicalTarget.isFile || canonicalTarget.length() == 0L) {
                    throw EngineException("Could not verify imported class $relative: ${exportResult.failure}")
                }
                val originalEdited = safeScriptFile(project, relative).readText(Charsets.UTF_8)
                val rebuiltSource = canonicalTarget.readText(Charsets.UTF_8)
                if (As3TextOps.semanticFingerprint(originalEdited) != As3TextOps.semanticFingerprint(rebuiltSource)) {
                    throw EngineException(
                        "Rebuilt SWF did not preserve the edited ActionScript tokens for $relative. " +
                            "The importer output was rejected to avoid delivering an unchanged or incorrect SWF.",
                    )
                }
                verified += relative
            }
            val missing = wanted - verified
            if (missing.isNotEmpty()) {
                throw EngineException(
                    "Rebuilt SWF verification could not find these changed classes:\n" + missing.sorted().take(20).joinToString("\n"),
                )
            }
            DiagnosticLogger.info("SWF_IMPORT_VERIFIED", "verified=${verified.size} changed=${wanted.size} paths=${verified.sorted().joinToString(",")}")
        } finally {
            verificationRoot.deleteRecursively()
        }
    }

    private fun createAs3Replacer(): Any? {
        val configuration = Class.forName(CONFIGURATION_CLASS)
        val playerSwc = configuration.getMethod("getPlayerSWC").invoke(null) as? File
        if (playerSwc == null || !playerSwc.isFile) {
            throw EngineException("PlayerGlobal.swc is required for FFDec AS3 compilation. Install a licensed SWC from Engine Settings.")
        }
        validatePlayerGlobalSwc(playerSwc)
        for (className in REPLACER_FACTORY_CLASSES) {
            val factory = runCatching { Class.forName(className) }.getOrNull() ?: continue
            val preferred = factory.methods.firstOrNull {
                Modifier.isStatic(it.modifiers) && it.name == "createFFDec" && it.parameterCount == 0
            }
            if (preferred != null) {
                try {
                    preferred.isAccessible = true
                    val value = preferred.invoke(null)
                    if (value != null) {
                        val available = invokeNoArgs(value, "isAvailable") as? Boolean
                        if (available == true) return value
                        throw EngineException("PlayerGlobal.swc is required for FFDec AS3 compilation. Install it from Engine Settings.")
                    }
                } catch (failure: Throwable) {
                    val cause = rootCause(failure)
                    if (cause is OutOfMemoryError || cause is EngineException) throw cause
                    DiagnosticLogger.exception("SWF_REPLACER_FACTORY_FAILED", cause, "factory=$className method=createFFDec")
                }
            }
            val byConfig = factory.methods.firstOrNull {
                Modifier.isStatic(it.modifiers) && it.name == "createByConfig" &&
                    it.parameterCount == 1 && it.parameterTypes[0] == Boolean::class.javaPrimitiveType
            }
            if (byConfig != null) {
                try {
                    byConfig.isAccessible = true
                    val value = byConfig.invoke(null, false)
                    if (value != null) {
                        val available = invokeNoArgs(value, "isAvailable") as? Boolean
                        if (available == true) return value
                        throw EngineException("PlayerGlobal.swc is required for FFDec AS3 compilation. Install it from Engine Settings.")
                    }
                } catch (failure: Throwable) {
                    val cause = rootCause(failure)
                    if (cause is OutOfMemoryError || cause is EngineException) throw cause
                    DiagnosticLogger.exception("SWF_REPLACER_FACTORY_FAILED", cause, "factory=$className method=createByConfig(false)")
                }
            }
        }
        for (className in REPLACER_IMPLEMENTATION_CLASSES) {
            val type = runCatching { Class.forName(className) }.getOrNull() ?: continue
            val constructors = type.declaredConstructors.sortedBy { it.parameterCount }
            for (constructor in constructors) {
                val args = arrayOfNulls<Any>(constructor.parameterCount)
                for (index in constructor.parameterTypes.indices) {
                    val parameter = constructor.parameterTypes[index]
                    args[index] = when {
                        parameter == Boolean::class.javaPrimitiveType || parameter == java.lang.Boolean::class.java -> false
                        parameter.isPrimitive -> primitiveDefault(parameter)
                        else -> null
                    }
                }
                try {
                    constructor.isAccessible = true
                    val value = constructor.newInstance(*args)
                    val available = value.javaClass.methods.firstOrNull { it.name == "isAvailable" && it.parameterCount == 0 }
                    if (available == null || available.invoke(value) != false) return value
                } catch (failure: Throwable) {
                    val cause = rootCause(failure)
                    if (cause is OutOfMemoryError) throw cause
                }
            }
        }
        return null
    }

    private fun cachedPublicMethods(owner: Class<*>, methodName: String): List<Method> {
        val key = ReflectionKey(owner, methodName)
        return methodCache.computeIfAbsent(key) { lookup ->
            lookup.owner.methods.filter { it.name == lookup.memberName }
        }
    }

    private fun invokeCompatible(
        owner: Class<*>,
        receiver: Any?,
        methodName: String,
        candidates: List<Any?>,
    ): InvocationResult {
        // Resolve each overload once, including its argument mapping and signature. The old
        // comparator re-ran mapArguments repeatedly during sorting, allocating several lists
        // and BooleanArrays for the same method on every ScriptPack export.
        val methods = cachedPublicMethods(owner, methodName).mapNotNull { method ->
            val isStatic = Modifier.isStatic(method.modifiers)
            if (!isStatic && receiver == null) return@mapNotNull null
            val mapping = mapArguments(method, candidates) ?: return@mapNotNull null
            CompatibleMethod(method, mapping.first, mapping.second, method.toGenericString())
        }.sortedWith(
            compareBy<CompatibleMethod>({ it.missingArguments }, { -it.method.parameterCount }, { it.signature })
        )
        val failures = mutableListOf<String>()

        for (candidate in methods) {
            val method = candidate.method
            try {
                if (!method.isAccessible) method.isAccessible = true
                val value = method.invoke(
                    if (Modifier.isStatic(method.modifiers)) null else receiver,
                    *candidate.arguments,
                )
                if (value is Boolean && !value) {
                    failures += "${candidate.signature} returned false"
                    continue
                }
                return InvocationResult(true, value, candidate.signature)
            } catch (failure: Throwable) {
                val cause = rootCause(failure)
                if (cause is OutOfMemoryError) throw cause
                failures += "${candidate.signature}: ${cause.message ?: cause.javaClass.simpleName}"
            }
        }

        val summary = if (failures.isEmpty()) {
            "No compatible public method found: ${owner.name}.$methodName"
        } else failures.takeLast(8).joinToString("\n")
        return InvocationResult(false, failure = summary)
    }

    private fun mapArguments(method: Method, candidates: List<Any?>): Pair<Array<Any?>, Int>? {
        val used = BooleanArray(candidates.size)
        val args = arrayOfNulls<Any>(method.parameterCount)
        var missing = 0

        for (index in method.parameterTypes.indices) {
            val parameter = wrapPrimitive(method.parameterTypes[index])
            var selected = -1
            var bestScore = Int.MIN_VALUE
            for (candidateIndex in candidates.indices) {
                if (used[candidateIndex]) continue
                val value = candidates[candidateIndex] ?: continue
                val candidateType = value.javaClass
                if (!parameter.isAssignableFrom(candidateType)) continue
                val score = when {
                    parameter == candidateType -> 100
                    parameter == Any::class.java -> 0
                    else -> 50
                }
                // Strictly greater preserves the original stable preference for the first
                // candidate when two values have the same compatibility score.
                if (score > bestScore) {
                    selected = candidateIndex
                    bestScore = score
                }
            }

            if (selected >= 0) {
                used[selected] = true
                args[index] = candidates[selected]
            } else if (method.parameterTypes[index].isPrimitive) {
                args[index] = primitiveDefault(method.parameterTypes[index])
                missing++
            } else {
                // FFDec uses nullable progress/configuration callbacks in some overloads.
                args[index] = null
                missing++
            }
        }

        // Avoid overloads that would have to guess most of their required object arguments.
        if (missing > 1) return null
        return args to missing
    }

    private fun instantiateWithDefaults(type: Class<*>): Any? {
        val constructors = type.declaredConstructors.sortedWith(
            compareBy<Constructor<*>>({ it.parameterCount }, { it.toGenericString() })
        )
        for (constructor in constructors) {
            val args = arrayOfNulls<Any>(constructor.parameterCount)
            var supported = true
            for (index in constructor.parameterTypes.indices) {
                val parameter = constructor.parameterTypes[index]
                args[index] = when {
                    parameter == String::class.java -> ""
                    parameter.isPrimitive -> primitiveDefault(parameter)
                    parameter.isEnum -> parameter.enumConstants?.firstOrNull()
                    else -> null
                }
                if (parameter.isPrimitive && args[index] == null) supported = false
            }
            if (!supported) continue
            try {
                constructor.isAccessible = true
                return constructor.newInstance(*args)
            } catch (_: Throwable) {
                // A no-arg or another defaultable constructor may still work.
            }
        }
        return null
    }

    private fun primitiveDefault(type: Class<*>): Any? = when (type.name) {
        "boolean" -> false
        "int" -> 0
        "long" -> 0L
        "double" -> 0.0
        "float" -> 0f
        "short" -> 0.toShort()
        "byte" -> 0.toByte()
        "char" -> '\u0000'
        else -> null
    }

    private fun wrapPrimitive(type: Class<*>): Class<*> = when (type.name) {
        "boolean" -> java.lang.Boolean::class.java
        "int" -> java.lang.Integer::class.java
        "long" -> java.lang.Long::class.java
        "double" -> java.lang.Double::class.java
        "float" -> java.lang.Float::class.java
        "short" -> java.lang.Short::class.java
        "byte" -> java.lang.Byte::class.java
        "char" -> java.lang.Character::class.java
        else -> type
    }

    private fun invokeNoArgs(target: Any, methodName: String): Any? {
        val method = cachedPublicMethods(target.javaClass, methodName)
            .firstOrNull { it.parameterCount == 0 }
            ?: throw NoSuchMethodException("${target.javaClass.name}.$methodName()")
        if (!method.isAccessible) method.isAccessible = true
        return try {
            method.invoke(target)
        } catch (failure: Throwable) {
            throw rootCause(failure)
        }
    }

    private fun readPublicField(target: Any, fieldName: String): Any? {
        val key = ReflectionKey(target.javaClass, fieldName)
        val field = fieldCache.computeIfAbsent(key) { lookup -> lookup.owner.getField(lookup.memberName) }
        return field.get(target)
    }


    private fun markSwfModified(swf: Any): String {
        val report = mutableListOf<String>()
        var tagged = 0
        val abcTags = runCatching { invokeNoArgs(swf, "getAbcList") as? List<*> }.getOrNull().orEmpty()
        for (container in abcTags) {
            if (container == null) continue
            val abc = runCatching { invokeNoArgs(container, "getABC") }.getOrNull() ?: continue
            val parentTag = runCatching { readPublicField(abc, "parentTag") }.getOrNull() ?: continue
            val booleanCall = invokeCompatible(parentTag.javaClass, parentTag, "setModified", listOf(true))
            val noArgCall = if (booleanCall.invoked) booleanCall else invokeCompatible(
                parentTag.javaClass, parentTag, "setModified", emptyList(),
            )
            if (noArgCall.invoked) tagged++
        }

        val swfBoolean = invokeCompatible(swf.javaClass, swf, "setModified", listOf(true))
        val swfNoArg = if (swfBoolean.invoked) swfBoolean else invokeCompatible(
            swf.javaClass, swf, "setModified", emptyList(),
        )
        report += "Marked $tagged ABC parent tag(s) modified"
        report += if (swfNoArg.invoked) "Marked SWF modified" else "SWF modified flag not exposed; importer must persist its changes"
        return report.joinToString("; ")
    }

    private fun writeSwf(swf: Any, output: File) {
        FileOutputStream(output).use { stream ->
            val result = invokeCompatible(swf.javaClass, swf, "saveTo", listOf(stream))
            if (!result.invoked) {
                throw EngineException("FFDec could not save the rebuilt SWF:\n${result.failure}")
            }
            stream.fd.sync()
        }
    }

    private fun classExists(name: String): Boolean = runCatching { Class.forName(name); true }.getOrDefault(false)

    private fun rootCause(failure: Throwable): Throwable {
        var current = failure
        var depth = 0
        while (depth < 20) {
            val next = when (current) {
                is InvocationTargetException -> current.targetException
                else -> current.cause
            } ?: break
            if (next === current) break
            current = next
            depth++
        }
        return current
    }

    // -------------------------------------------------------------------------
    // FlashForge project storage, drafts, search and safe file operations
    // -------------------------------------------------------------------------

    private fun cleanupLegacyLinuxRuntime(): String {
        val legacyEngine = File(filesRoot, "engine")
        val legacyCache = File(context.cacheDir, "ffdec-runtime")
        var retained = false
        for (directory in listOf(legacyEngine, legacyCache)) {
            if (!directory.exists()) continue
            if (directory.isSymbolicLink()) {
                retained = true
                continue
            }
            if (!directory.deleteRecursively() || directory.exists()) retained = true
        }
        return if (retained) " · legacy runtime cleanup pending" else " · legacy rootfs removed"
    }

    private fun migrateOriginalSnapshot(project: File, source: File) {
        val migrationExport = File(project, ".ffdec-origin-migration-${UUID.randomUUID()}")
        try {
            val exportSession = createExportSession(source)
            if (exportSession.packageCount == 0 || exportSession.classes.isEmpty()) {
                throw EngineException("Original source has no AS3 packages")
            }
            val report = exportScripts(migrationExport, exportSession)
            if (countAsFiles(File(migrationExport, "scripts")) == 0) {
                throw EngineException("Original SWF re-export produced no AS3 files: ${report.takeLast(3000)}")
            }
            writeOriginalSnapshot(project, migrationExport)
        } catch (failure: Throwable) {
            // Do not strand projects created by 1.4.3.x if the new exporter cannot
            // reproduce their baseline exactly. An empty baseline marks every existing
            // AS3 file as changed, so the first Build imports the saved legacy sources
            // instead of silently copying source.swf and discarding the user's edits.
            writeEmptyOriginalSnapshot(project)
            atomicWriteText(
                File(project, ORIGIN_MIGRATION_WARNING_FILE),
                "Legacy baseline reconstruction failed: ${rootCause(failure).message ?: rootCause(failure).javaClass.simpleName}\n"
            )
        } finally {
            migrationExport.deleteRecursively()
        }
    }

    private fun writeEmptyOriginalSnapshot(project: File) {
        val properties = Properties()
        val target = originSnapshotFile(project)
        val temp = File(project, ".${ORIGIN_SNAPSHOT_FILE}.${UUID.randomUUID()}.tmp")
        try {
            FileOutputStream(temp).use { output ->
                properties.store(output, "Legacy project: import all available AS3 sources on first Build")
                output.fd.sync()
            }
            atomicMove(temp, target)
        } finally {
            temp.delete()
        }
    }

    private fun draftDirectory(project: File): File {
        val base = project.canonicalFile
        val directory = File(project, DRAFT_DIRECTORY)
        if (directory.isSymbolicLink()) throw EngineException("Unsafe editor draft directory")
        directory.mkdirs()
        val canonical = directory.canonicalFile
        if (!canonical.toPath().startsWith(base.toPath())) throw EngineException("Editor draft directory escaped the project")
        return canonical
    }

    private fun draftFile(project: File, relativePath: String): File {
        val digest = sha256(relativePath.toByteArray(Charsets.UTF_8))
        return File(draftDirectory(project), "$digest.draft")
    }

    private fun originSnapshotFile(project: File): File = File(project, ORIGIN_SNAPSHOT_FILE)

    private fun writeOriginalSnapshot(project: File, exportRoot: File) {
        val hashes = scriptHashes(exportRoot)
        if (hashes.isEmpty()) throw EngineException("Cannot record the original AS3 export because it contains no .as files")
        val properties = Properties()
        hashes.forEach { (path, hash) -> properties.setProperty(path, hash) }
        val target = originSnapshotFile(project)
        val temp = File(project, ".${ORIGIN_SNAPSHOT_FILE}.${UUID.randomUUID()}.tmp")
        try {
            FileOutputStream(temp).use { output ->
                properties.store(output, "FlashForge original FFDec AS3 export hashes")
                output.fd.sync()
            }
            atomicMove(temp, target)
        } finally {
            temp.delete()
        }
    }

    private fun readOriginalSnapshot(project: File): Map<String, String> {
        val file = originSnapshotFile(project)
        if (!file.isFile || file.isSymbolicLink()) {
            throw EngineException("The original AS3 snapshot is missing. Reopen this SWF project before rebuilding.")
        }
        val properties = Properties()
        FileInputStream(file).use(properties::load)
        val result = linkedMapOf<String, String>()
        for (key in properties.stringPropertyNames()) {
            val safePath = key.replace('\\', '/')
            if (safePath.startsWith('/') || safePath.split('/').any { it == ".." || it.isBlank() } ||
                !safePath.startsWith("scripts/") || !safePath.endsWith(".as", true)) {
                throw EngineException("The original AS3 snapshot contains an unsafe path")
            }
            val hash = properties.getProperty(key)
            if (!HASH_PATTERN.matches(hash)) throw EngineException("The original AS3 snapshot contains an invalid hash")
            result[safePath] = hash
        }
        return result
    }

    private fun scriptHashes(exportRoot: File): Map<String, String> {
        val scripts = File(exportRoot, "scripts")
        if (!scripts.isDirectory) return emptyMap()
        val result = linkedMapOf<String, String>()
        scripts.walkTopDown().maxDepth(MAX_TREE_DEPTH)
            .filter { it.isFile && !it.isSymbolicLink() && it.extension.equals("as", true) }
            .sortedBy { it.relativeTo(exportRoot).invariantSeparatorsPath }
            .forEach { file ->
                // Snapshotting is streaming and must include large generated AS3 files even
                // when the editor refuses to open them due to its 3 MiB text limit.
                val relative = file.relativeTo(exportRoot).invariantSeparatorsPath
                result[relative] = sha256(file)
            }
        return result
    }

    private fun touchProject(project: File) {
        runCatching {
            val marker = File(project, LAST_USED_MARKER)
            if (marker.isSymbolicLink()) return@runCatching
            val temp = File(project, ".$LAST_USED_MARKER.${UUID.randomUUID()}.tmp")
            try {
                FileOutputStream(temp).use { output ->
                    output.write(System.currentTimeMillis().toString().toByteArray(Charsets.US_ASCII))
                    output.fd.sync()
                }
                atomicMove(temp, marker)
            } finally {
                temp.delete()
            }
        }
    }

    /** Retain the active project and a small recent history; expire stale projects deterministically. */
    private fun cleanupProjectsLocked(activeProjectId: String) {
        val now = System.currentTimeMillis()
        val candidates = projectsRoot.listFiles().orEmpty().filter {
            it.isDirectory && !it.isSymbolicLink() && PROJECT_ID.matches(it.name)
        }
        fun lastUsed(project: File): Long {
            val marker = File(project, LAST_USED_MARKER)
            return marker.lastModified().takeIf { marker.isFile && !marker.isSymbolicLink() && it > 0L }
                ?: project.lastModified()
        }
        val ordered = candidates.sortedByDescending(::lastUsed)
        val keep = ordered.take(MAX_RETAINED_PROJECTS).map { it.name }.toMutableSet().apply { add(activeProjectId) }
        for (project in candidates) {
            val age = now - lastUsed(project)
            if (project.name != activeProjectId && (age > MAX_PROJECT_AGE_MILLIS || project.name !in keep)) {
                project.deleteRecursively()
            } else {
                project.listFiles().orEmpty()
                    .filter {
                        it.isFile && !it.isSymbolicLink() && it.name.startsWith("rebuilt-") &&
                            it.extension.equals("swf", true) && now - it.lastModified() > ORPHAN_OUTPUT_AGE_MILLIS
                    }
                    .forEach { it.delete() }
            }
        }
    }

    private fun projectDir(id: String): File {
        if (!PROJECT_ID.matches(id)) throw EngineException("Invalid project identifier")
        if (projectsRoot.isSymbolicLink()) throw EngineException("Unsafe FlashForge projects directory")
        val base = projectsRoot.canonicalFile
        val unresolved = File(base, id)
        if (unresolved.isSymbolicLink()) throw EngineException("Symbolic project directories are not supported")
        val candidate = unresolved.canonicalFile
        if (!candidate.toPath().startsWith(base.toPath())) throw EngineException("Invalid project directory")
        return candidate
    }

    private fun safeScriptFile(project: File, relative: String): File {
        if (relative.isBlank() || relative.startsWith('/') || relative.contains('\\') || relative.contains('\u0000')) {
            throw EngineException("Invalid ActionScript path")
        }
        val parts = relative.split('/')
        if (parts.any { it.isBlank() || it == "." || it == ".." } ||
            parts.firstOrNull() != "scripts" || !relative.endsWith(".as", ignoreCase = true)) {
            throw EngineException("Only AS3 source files inside export/scripts can be edited")
        }
        if (project.isSymbolicLink()) throw EngineException("Unsafe project directory")
        val projectRoot = project.canonicalFile
        val exportPath = File(projectRoot, "export")
        if (exportPath.isSymbolicLink()) throw EngineException("Symbolic export directories are not editable")
        val exportRoot = exportPath.canonicalFile
        if (!exportRoot.toPath().startsWith(projectRoot.toPath())) {
            throw EngineException("The AS3 export directory escaped the project")
        }
        val scriptsPath = File(exportRoot, "scripts")
        if (scriptsPath.isSymbolicLink()) throw EngineException("Symbolic AS3 directories are not editable")
        val scripts = scriptsPath.canonicalFile
        if (!scripts.toPath().startsWith(exportRoot.toPath())) {
            throw EngineException("The AS3 source directory escaped the export folder")
        }
        var cursor = exportRoot
        for (part in parts) {
            cursor = File(cursor, part)
            if (cursor.isSymbolicLink()) throw EngineException("Symbolic links are not editable as ActionScript source")
        }
        val file = cursor.canonicalFile
        if (!file.toPath().startsWith(scripts.toPath()) || !file.isFile) {
            throw EngineException("ActionScript file not found")
        }
        return file
    }

    private fun allScriptPaths(project: File): List<String> {
        val scripts = File(project, "export/scripts")
        if (!scripts.isDirectory) throw EngineException("AS3 source directory not found")
        return scripts.walkTopDown().maxDepth(MAX_TREE_DEPTH)
            .filter {
                it.isFile && !it.isSymbolicLink() && it.extension.equals("as", true) &&
                    it.length() <= MAX_AS_FILE_BYTES
            }
            .map { it.relativeTo(File(project, "export")).invariantSeparatorsPath }
            .toList()
    }

    private fun searchPaths(project: File, paths: List<String>, query: String, caseSensitive: Boolean): SearchResponse {
        val results = mutableListOf<SearchHit>()
        var total = 0
        for (path in paths) {
            val file = try {
                safeScriptFile(project, path)
            } catch (_: Exception) {
                continue
            }
            if (file.length() > MAX_AS_FILE_BYTES) continue
            val text = file.readText(Charsets.UTF_8)
            // Count once across the complete source (including matches spanning line breaks).
            // The old implementation also split the whole source into a List<String> and then
            // rescanned every line, even after it had already collected all preview slots.
            val count = As3TextOps.countMatches(text, query, caseSensitive)
            if (count == 0) continue
            total += count
            val previews = collectSearchPreviews(text, query, caseSensitive)
            results += SearchHit(path, file.name, count, previews)
        }
        return SearchResponse(results.size, total, results)
    }

    /** Builds bounded preview context without materializing text.split('\n'). */
    private fun collectSearchPreviews(
        text: String,
        query: String,
        caseSensitive: Boolean,
    ): List<CodePreview> {
        val previews = ArrayList<CodePreview>(MAX_PREVIEWS_PER_FILE)
        var lineStart = 0
        var lineNumber = 1
        var previousStart = -1
        var previousEnd = -1

        while (lineStart <= text.length && previews.size < MAX_PREVIEWS_PER_FILE) {
            val newline = text.indexOf('\n', startIndex = lineStart)
            val lineEnd = if (newline < 0) text.length else newline
            val lineMatches = As3TextOps.countMatchesInRange(
                text, query, caseSensitive, lineStart, lineEnd,
            )

            if (lineMatches > 0) {
                val snippet = StringBuilder()
                if (previousStart >= 0) {
                    snippet.append("  ").append(lineNumber - 1).append(": ")
                        .append(previewLine(text.substring(previousStart, previousEnd), query, caseSensitive))
                }
                if (snippet.isNotEmpty()) snippet.append('\n')
                snippet.append("› ").append(lineNumber).append(": ")
                    .append(previewLine(text.substring(lineStart, lineEnd), query, caseSensitive))

                if (newline >= 0 && newline + 1 <= text.length) {
                    val nextStart = newline + 1
                    val nextNewline = text.indexOf('\n', startIndex = nextStart)
                    val nextEnd = if (nextNewline < 0) text.length else nextNewline
                    if (nextStart <= text.length) {
                        snippet.append("\n  ").append(lineNumber + 1).append(": ")
                            .append(previewLine(text.substring(nextStart, nextEnd), query, caseSensitive))
                    }
                }
                previews += CodePreview(lineNumber, snippet.toString())
            }

            previousStart = lineStart
            previousEnd = lineEnd
            if (newline < 0) break
            lineStart = newline + 1
            lineNumber++
        }
        return previews
    }

    private fun treeNode(path: File, exportRoot: File, depth: Int = 0): TreeNode {
        if (depth > MAX_TREE_DEPTH) throw EngineException("AS3 folder nesting is too deep")
        val relative = path.relativeTo(exportRoot).invariantSeparatorsPath
        if (!path.isDirectory) return TreeNode(path.name, relative, false, path.length())
        val children = path.listFiles().orEmpty()
            .filter { !it.isSymbolicLink() && (it.isDirectory || it.extension.equals("as", true)) }
            .sortedWith(compareBy<File>({ !it.isDirectory }, { it.name.lowercase() }))
            .map { treeNode(it, exportRoot, depth + 1) }
        return TreeNode(path.name, relative, true, 0, children)
    }

    private fun countAsFiles(dir: File): Int = if (dir.isDirectory) {
        dir.walkTopDown().maxDepth(MAX_TREE_DEPTH)
            .count { it.isFile && !it.isSymbolicLink() && it.extension.equals("as", true) }
    } else 0

    private fun validateSwf(file: File) {
        FileInputStream(file).use { input ->
            val header = ByteArray(3)
            if (input.read(header) != 3) throw EngineException("Truncated SWF file")
            val valid = listOf("FWS", "CWS", "ZWS").any { signature ->
                header.contentEquals(signature.toByteArray(Charsets.US_ASCII))
            }
            if (!valid) throw EngineException("The selected file is not a valid FWS/CWS/ZWS SWF")
        }
    }

    private fun copyAndSync(source: File, target: File) {
        FileInputStream(source).use { input ->
            FileOutputStream(target).use { output ->
                input.copyTo(output, 128 * 1024)
                output.fd.sync()
            }
        }
    }

    private fun atomicWriteText(target: File, content: String) {
        val temp = File(target.parentFile, ".${target.name}.${UUID.randomUUID()}.tmp")
        try {
            FileOutputStream(temp).use { output ->
                output.write(content.toByteArray(Charsets.UTF_8))
                output.fd.sync()
            }
            atomicMove(temp, target)
        } finally {
            temp.delete()
        }
    }

    private fun atomicMove(source: File, target: File) {
        try {
            java.nio.file.Files.move(
                source.toPath(), target.toPath(),
                java.nio.file.StandardCopyOption.ATOMIC_MOVE,
                java.nio.file.StandardCopyOption.REPLACE_EXISTING,
            )
        } catch (_: java.nio.file.AtomicMoveNotSupportedException) {
            java.nio.file.Files.move(
                source.toPath(), target.toPath(), java.nio.file.StandardCopyOption.REPLACE_EXISTING,
            )
        }
    }

    private fun previewLine(line: String, query: String, caseSensitive: Boolean): String {
        val index = line.indexOf(query, ignoreCase = !caseSensitive)
        if (index < 0) return line.take(220)
        val start = (index - 88).coerceAtLeast(0)
        val end = (index + query.length + 112).coerceAtMost(line.length)
        return (if (start > 0) "…" else "") + line.substring(start, end) + (if (end < line.length) "…" else "")
    }

    private fun sha256(file: File): String = FileInputStream(file).use { input ->
        val digest = MessageDigest.getInstance("SHA-256")
        val buffer = hashBuffer.get()
        while (true) {
            val count = input.read(buffer)
            if (count < 0) break
            digest.update(buffer, 0, count)
        }
        digest.digest().toHex()
    }

    private fun sha256(bytes: ByteArray): String = MessageDigest.getInstance("SHA-256").digest(bytes).toHex()

    /** Avoid Formatter/String allocations for every byte of every script hash. */
    private fun ByteArray.toHex(): String {
        val digits = "0123456789abcdef"
        return buildString(size * 2) {
            for (byte in this@toHex) {
                val value = byte.toInt() and 0xff
                append(digits[value ushr 4])
                append(digits[value and 0x0f])
            }
        }
    }

    private fun isSafeClassSegment(value: String): Boolean =
        value.isNotBlank() && value != "." && value != ".." && value.none { it == '/' || it == '\\' || it == '\u0000' }

    private fun requireEngineReady() {
        if (!ready) throw EngineException("Embedded FFDec is not initialized. Open Engine Status and run the verification check.")
    }

    companion object {
        private const val MIB = 1024L * 1024L
        const val MAX_SWF_BYTES = 100L * MIB
        const val MAX_AS_FILE_BYTES = 3L * MIB
        private const val FFDEC_VERSION = "26.6.0"
        private const val ANDROID_CLASS_COMPAT_CLASS = "dev.flashforge.compat.AndroidClassCompat"
        private const val MAX_REPLACE_FILES = 5000
        private const val MAX_PREVIEWS_PER_FILE = 6
        private const val MAX_RETAINED_PROJECTS = 3
        private const val MAX_TREE_DEPTH = 32
        private const val MAX_LOG_CHARS = 24_000
        private const val MAX_PROJECT_AGE_MILLIS = 14L * 24L * 60L * 60L * 1000L
        private const val ORPHAN_OUTPUT_AGE_MILLIS = 24L * 60L * 60L * 1000L
        private const val DRAFT_DIRECTORY = ".flashforge-drafts"
        private const val LAST_USED_MARKER = ".flashforge-last-used"
        private const val ORIGIN_SNAPSHOT_FILE = ".flashforge-origin.properties"
        private const val ORIGIN_MIGRATION_WARNING_FILE = ".flashforge-origin-migration-warning"
        private const val SWF_CLASS = "com.jpexs.decompiler.flash.SWF"
        private const val CONFIGURATION_CLASS = "com.jpexs.decompiler.flash.configuration.Configuration"
        private const val MAX_PLAYERGLOBAL_BYTES = 64L * MIB
        private const val SCRIPT_PACK_CLASS = "com.jpexs.decompiler.flash.abc.ScriptPack"
        private const val ABC_INDEXING_CLASS = "com.jpexs.decompiler.flash.abc.avm2.parser.script.AbcIndexing"
        private const val SCRIPT_EXPORT_SETTINGS_CLASS = "com.jpexs.decompiler.flash.exporters.settings.ScriptExportSettings"
        private const val SCRIPT_EXPORT_MODE_CLASS = "com.jpexs.decompiler.flash.exporters.modes.ScriptExportMode"
        private const val CONVERT_DATA_CLASS = "com.jpexs.decompiler.flash.abc.types.ConvertData"
        private const val HIGHLIGHTED_TEXT_WRITER_CLASS = "com.jpexs.decompiler.flash.helpers.HighlightedTextWriter"
        private val WRITER_CLASSES = listOf(
            HIGHLIGHTED_TEXT_WRITER_CLASS,
            "com.jpexs.decompiler.flash.helpers.StringBuilderTextWriter",
        )
        private val IMPORTER_CLASSES = listOf(
            "com.jpexs.decompiler.flash.importers.AS3ScriptImporter",
            "com.jpexs.decompiler.flash.importers.as3.AS3ScriptImporter",
        )
        private val REPLACER_FACTORY_CLASSES = listOf(
            "com.jpexs.decompiler.flash.importers.As3ScriptReplacerFactory",
            "com.jpexs.decompiler.flash.importers.as3.As3ScriptReplacerFactory",
        )
        private val REPLACER_IMPLEMENTATION_CLASSES = listOf(
            "com.jpexs.decompiler.flash.importers.as3.FFDecAs3ScriptReplacer",
            "com.jpexs.decompiler.flash.importers.as3local.As3LocalScriptReplacer",
        )
        private val PROJECT_ID = Regex("^[0-9a-fA-F-]{36}$")
        private val HASH_PATTERN = Regex("^[0-9a-f]{64}$")

    }

    class EngineException(message: String) : IllegalStateException(message)
}

private fun File.isSymbolicLink(): Boolean = java.nio.file.Files.isSymbolicLink(this.toPath())
