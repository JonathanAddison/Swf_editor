package dev.flashforge.app

import android.content.Context
import android.net.Uri
import android.os.StatFs
import android.system.Os
import org.apache.commons.compress.archivers.tar.TarArchiveInputStream
import org.apache.commons.compress.compressors.gzip.GzipCompressorInputStream
import java.io.BufferedInputStream
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.IOException
import java.security.DigestInputStream
import java.security.MessageDigest
import java.util.UUID
import java.util.concurrent.TimeUnit
import java.util.concurrent.locks.ReentrantLock
import kotlin.concurrent.withLock

/**
 * Fully local FFDec host. The Android APK contains an ABI-matched PRoot launcher and
 * an ABI-matched Debian/OpenJDK/FFDec rootfs asset. No network service or Termux installation is used.
 * PRoot is a compatibility layer, not a security boundary: the guest has the same Android
 * app UID and can access only paths already available to this app.
 */
class LocalFfdecEngine(private val context: Context) {
    private val filesRoot = File(context.filesDir, "flashforge")
    private val engineRoot = File(filesRoot, "engine")
    private val rootfs = File(engineRoot, "rootfs")
    private val projectsRoot = File(filesRoot, "projects")
    private val cacheRoot = File(context.cacheDir, "ffdec-runtime")
    private val lock = ReentrantLock()

    data class ProjectInfo(val id: String, val name: String, val scriptFiles: Int, val tree: TreeNode)
    data class ReplaceResult(val replacements: Int, val changedFiles: Int)

    fun ensureReady(): String = lock.withLock {
        checkNativeRuntime()
        filesRoot.mkdirs()
        engineRoot.mkdirs()
        projectsRoot.mkdirs()
        cacheRoot.mkdirs()
        val manifest = context.assets.open("engine/manifest.json").bufferedReader().use { org.json.JSONObject(it.readText()) }
        val runtimeVersion = manifest.getString("runtime_version")
        val expectedSha = manifest.getString("rootfs_sha256")
        val expectedUncompressedBytes = manifest.optLong("rootfs_uncompressed_bytes", -1L)
        if (expectedUncompressedBytes <= 0L) {
            throw EngineException("The bundled runtime manifest is missing its uncompressed size")
        }
        val readyMarker = File(rootfs, ".flashforge-runtime")
        val expectedMarker = "$runtimeVersion\n$expectedSha"
        if (!readyMarker.isFile || readyMarker.readText().trim() != expectedMarker || !File(rootfs, "opt/ffdec/ffdec.jar").isFile) {
            installRootfs(expectedSha, runtimeVersion, expectedUncompressedBytes)
        }
        val versionCheck = runFfdec(listOf("-help"), timeoutSeconds = 90)
        if (versionCheck.exitCode != 0) {
            throw EngineException("FFDec runtime check failed: ${versionCheck.output.takeLast(1800)}")
        }
        "FFDec ${manifest.optString("ffdec_version", "bundled")} · local Linux runtime · offline"
    }

    fun openProject(uri: Uri, displayName: String): ProjectInfo = lock.withLock {
        requireEngineReady()
        val safeName = displayName.substringAfterLast('/').ifBlank { "input.swf" }
        if (!safeName.endsWith(".swf", ignoreCase = true)) throw EngineException("Select an SWF file")
        val id = UUID.randomUUID().toString()
        val project = projectDir(id)
        val exportDir = File(project, "export")
        project.mkdirs()
        exportDir.mkdirs()
        val source = File(project, "source.swf")
        try {
            context.contentResolver.openInputStream(uri)?.use { input ->
                FileOutputStream(source).use { output ->
                    val buffer = ByteArray(64 * 1024)
                    var total = 0L
                    while (true) {
                        val count = input.read(buffer)
                        if (count < 0) break
                        total += count
                        if (total > MAX_SWF_BYTES) throw EngineException("SWF exceeds the ${MAX_SWF_BYTES / (1024 * 1024)} MiB limit")
                        output.write(buffer, 0, count)
                    }
                    output.fd.sync()
                    if (total < 8) throw EngineException("The selected file is too small to be a valid SWF")
                }
            } ?: throw EngineException("Android could not read the selected document")
            validateSwf(source)
            val guestSource = guestPath(source)
            val guestExport = guestPath(exportDir)
            val result = runFfdec(listOf("-onerror", "abort", "-export", "script", guestExport, guestSource), timeoutSeconds = 900)
            if (result.exitCode != 0) throw EngineException(formatFfdecError("SWF decompilation failed", result))
            val scripts = File(exportDir, "scripts")
            if (!scripts.isDirectory) throw EngineException("FFDec finished but did not produce an export/scripts folder. ${result.output.takeLast(1200)}")
            val info = ProjectInfo(id, safeName, countAsFiles(scripts), treeNode(scripts, exportDir))
            touchProject(project)
            cleanupProjectsLocked(id)
            info
        } catch (t: Throwable) {
            project.deleteRecursively()
            throw t
        }
    }

    /** Rebuilds the lightweight project model from app-private files after activity/process recreation. */
    fun restoreProject(projectId: String, displayName: String): ProjectInfo? = lock.withLock {
        requireEngineReady()
        val project = projectDir(projectId)
        val source = File(project, "source.swf")
        val scripts = File(project, "export/scripts")
        if (!project.isDirectory || !source.isFile || source.length() !in 8..MAX_SWF_BYTES || !scripts.isDirectory) {
            return@withLock null
        }
        try { validateSwf(source) } catch (_: Exception) { return@withLock null }
        val safeName = displayName.substringAfterLast('/').ifBlank { "restored.swf" }
        touchProject(project)
        cleanupProjectsLocked(projectId)
        ProjectInfo(projectId, safeName, countAsFiles(scripts), treeNode(scripts, File(project, "export")))
    }

    /** Saves an editor draft separately from the exported source; it is not imported into a SWF until Save is pressed. */
    fun saveDraft(projectId: String, relativePath: String, content: String) = lock.withLock {
        val project = projectDir(projectId)
        val source = safeScriptFile(project, relativePath) // Validate the same AS3 path policy as normal reads/writes.
        val bytes = content.toByteArray(Charsets.UTF_8)
        if (bytes.size > MAX_AS_FILE_BYTES) throw EngineException("AS3 draft exceeds the 3 MiB editor limit")
        if (content == source.readText(Charsets.UTF_8)) {
            runCatching { draftFile(project, relativePath).delete() }
            touchProject(project)
            return@withLock
        }
        val directory = draftDirectory(project)
        directory.mkdirs()
        val target = draftFile(project, relativePath)
        val temp = File(directory, ".${target.name}.${UUID.randomUUID()}.tmp")
        try {
            FileOutputStream(temp).use { output -> output.write(bytes); output.fd.sync() }
            atomicMove(temp, target)
            touchProject(project)
        } finally { temp.delete() }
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

    fun loadTree(projectId: String): TreeNode {
        val export = File(projectDir(projectId), "export")
        val scripts = File(export, "scripts")
        if (!scripts.isDirectory) throw EngineException("The project's AS3 export folder is missing")
        return treeNode(scripts, export)
    }

    fun readFile(projectId: String, relativePath: String): String {
        val file = safeScriptFile(projectDir(projectId), relativePath)
        if (file.length() > MAX_AS_FILE_BYTES) throw EngineException("AS3 file is larger than 3 MiB; open it outside the text editor")
        return file.readText(Charsets.UTF_8)
    }

    fun saveFile(projectId: String, relativePath: String, content: String) = lock.withLock {
        val project = projectDir(projectId)
        val file = safeScriptFile(project, relativePath)
        val bytes = content.toByteArray(Charsets.UTF_8)
        if (bytes.size > MAX_AS_FILE_BYTES) throw EngineException("AS3 source exceeds the 3 MiB editor limit")
        val temp = File(file.parentFile, ".${file.name}.${UUID.randomUUID()}.tmp")
        try {
            FileOutputStream(temp).use { output -> output.write(bytes); output.fd.sync() }
            atomicMove(temp, file)
            runCatching { draftFile(project, relativePath).delete() }
            touchProject(project)
        } finally { temp.delete() }
    }

    fun search(projectId: String, query: String, caseSensitive: Boolean): SearchResponse {
        require(!query.isEmpty()) { "Search text cannot be empty" }
        return searchPaths(projectDir(projectId), allScriptPaths(projectDir(projectId)), query, caseSensitive)
    }

    fun searchWithinResults(projectId: String, query: String, paths: List<String>, caseSensitive: Boolean): SearchResponse {
        require(query.isNotEmpty()) { "Filter text cannot be empty" }
        return searchPaths(projectDir(projectId), paths.distinct(), query, caseSensitive)
    }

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
        var replacements = 0
        var transactionCommitted = false
        try {
            for (path in paths.distinct()) {
                val source = safeScriptFile(project, path)
                if (source.length() > MAX_AS_FILE_BYTES) throw EngineException("${source.name} is larger than 3 MiB")
                val original = source.readText(Charsets.UTF_8)
                val result = As3TextOps.replaceAllCounted(original, query, replacement, caseSensitive)
                if (result.second == 0) continue
                val stage = File(source.parentFile, ".${source.name}.${UUID.randomUUID()}.stage")
                val backup = File(source.parentFile, ".${source.name}.${UUID.randomUUID()}.backup")
                FileOutputStream(stage).use { out -> out.write(result.first.toByteArray(Charsets.UTF_8)); out.fd.sync() }
                staged += StagedFile(source, stage, backup)
                replacements += result.second
            }
            var committed = 0
            try {
                for (item in staged) {
                    atomicMove(item.target, item.backup)
                    try {
                        atomicMove(item.stage, item.target)
                        committed++
                    } catch (t: Throwable) {
                        atomicMove(item.backup, item.target)
                        throw t
                    }
                }
            } catch (commitError: Throwable) {
                staged.take(committed).asReversed().forEach { item ->
                    runCatching { item.target.delete(); atomicMove(item.backup, item.target) }
                }
                throw EngineException("Replace All was rolled back because a file could not be committed: ${commitError.message}")
            }
            transactionCommitted = true
            // Any saved editor draft for these result files is now stale relative to the
            // committed Replace All output. Remove it so reopening cannot resurrect old text.
            paths.distinct().forEach { path -> runCatching { draftFile(project, path).delete() } }
            touchProject(project)
            ReplaceResult(replacements, staged.size)
        } finally {
            staged.forEach {
                it.stage.delete()
                if (transactionCommitted || !it.backup.exists()) it.backup.delete()
            }
        }
    }

    fun buildSwf(projectId: String): File = lock.withLock {
        requireEngineReady()
        val project = projectDir(projectId)
        val source = File(project, "source.swf")
        val export = File(project, "export")
        if (!source.isFile || !File(export, "scripts").isDirectory) throw EngineException("Project is incomplete; reopen the source SWF")
        val output = File(project, "rebuilt-${UUID.randomUUID()}.swf")
        val result = runFfdec(
            listOf("-onerror", "abort", "-importScript", guestPath(source), guestPath(output), guestPath(export)),
            timeoutSeconds = 1200,
        )
        if (result.exitCode != 0) {
            output.delete()
            throw EngineException(formatFfdecError("FFDec could not rebuild this SWF", result))
        }
        if (!output.isFile || output.length() < 8) {
            output.delete()
            throw EngineException("FFDec did not produce a valid output file")
        }
        validateSwf(output)
        touchProject(project)
        output
    }

    private data class StagedFile(val target: File, val stage: File, val backup: File)
    private data class ProcessResult(val exitCode: Int, val output: String)

    private fun installRootfs(expectedSha: String, runtimeVersion: String, expectedUncompressedBytes: Long) {
        val compressedBytes = try {
            context.assets.openFd("engine/rootfs.tar.gz").use { it.length }
        } catch (e: Exception) {
            throw EngineException("The bundled rootfs must be stored uncompressed inside the APK assets: ${e.message}")
        }
        // During first-run installation both the compressed archive in cacheDir and the
        // extracted staging tree in filesDir coexist. Keep additional headroom for metadata,
        // temporary X11 files and the previous runtime during upgrades.
        // During a runtime upgrade the currently working tree is retained until
        // the replacement has been verified and activated, so include its actual
        // on-disk file size in the capacity calculation as well.
        val previousRuntimeBytes = if (rootfs.isDirectory) {
            rootfs.walkTopDown().filter { it.isFile && !it.isSymbolicLink() }.sumOf { it.length() }
        } else 0L
        val requiredBytes = compressedBytes + expectedUncompressedBytes + previousRuntimeBytes + INSTALL_HEADROOM_BYTES
        val free = StatFs(context.filesDir.absolutePath).availableBytes
        if (free < requiredBytes) {
            val requiredMiB = (requiredBytes + MIB - 1) / MIB
            val freeMiB = free / MIB
            throw EngineException("Installing the offline FFDec runtime needs about $requiredMiB MiB free; this device currently has $freeMiB MiB available")
        }
        val archive = File(cacheRoot, "rootfs-${UUID.randomUUID()}.tar.gz")
        val staging = File(engineRoot, "rootfs-installing-${UUID.randomUUID()}")
        try {
            val digest = MessageDigest.getInstance("SHA-256")
            context.assets.open("engine/rootfs.tar.gz").use { input ->
                DigestInputStream(BufferedInputStream(input), digest).use { hashed ->
                    FileOutputStream(archive).use { out ->
                        val buffer = ByteArray(128 * 1024)
                        while (true) {
                            val n = hashed.read(buffer)
                            if (n < 0) break
                            out.write(buffer, 0, n)
                        }
                        out.fd.sync()
                    }
                }
            }
            val actualSha = digest.digest().joinToString("") { "%02x".format(it) }
            if (!actualSha.equals(expectedSha, ignoreCase = true)) throw EngineException("Bundled runtime checksum does not match its manifest")
            extractTarGz(archive, staging, expectedUncompressedBytes)
            val required = listOf(
                File(staging, "opt/ffdec/ffdec.jar"),
                File(staging, "opt/java/openjdk/bin/java"),
                File(staging, "usr/bin/xvfb-run"),
            )
            required.forEach { if (!it.exists()) throw EngineException("The bundled Linux runtime is incomplete: ${it.path}") }
            File(staging, ".flashforge-runtime").writeText("$runtimeVersion\n$expectedSha")
            // Commit the freshly verified rootfs without discarding the previous working
            // runtime until the new directory has been activated successfully.
            val previous = File(engineRoot, "rootfs-previous-${UUID.randomUUID()}")
            val hadPrevious = rootfs.exists()
            if (hadPrevious && !rootfs.renameTo(previous)) {
                throw EngineException("Could not move the previous FFDec runtime aside")
            }
            try {
                if (!staging.renameTo(rootfs)) throw EngineException("Could not activate the extracted FFDec runtime")
            } catch (commitError: Throwable) {
                if (hadPrevious && previous.exists() && !previous.renameTo(rootfs)) {
                    throw EngineException("Runtime update failed and the previous runtime could not be restored: ${commitError.message}")
                }
                throw commitError
            }
            previous.deleteRecursively()
        } finally {
            archive.delete()
            staging.deleteRecursively()
        }
    }

    private fun extractTarGz(archive: File, destination: File, expectedUncompressedBytes: Long) {
        destination.mkdirs()
        val rootCanonical = destination.canonicalFile
        val dirsToChmod = mutableListOf<Pair<File, Int>>()
        var extractedFileBytes = 0L
        GzipCompressorInputStream(BufferedInputStream(FileInputStream(archive))).use { gzip ->
            TarArchiveInputStream(gzip).use { tar ->
                while (true) {
                    val entry = tar.nextTarEntry ?: break
                    val raw = entry.name.removePrefix("./")
                    if (raw.isBlank() || raw == ".") continue
                    val normalized = java.nio.file.Paths.get(raw).normalize()
                    if (normalized.isAbsolute() || normalized.startsWith("..") || raw.contains('\\') || raw.contains('\u0000')) {
                        throw EngineException("Unsafe path found in the bundled runtime archive")
                    }
                    val output = File(destination, normalized.toString()).absoluteFile
                    if (!output.canonicalFile.toPath().startsWith(rootCanonical.toPath()) && !entry.isSymbolicLink) {
                        throw EngineException("Runtime archive entry escaped its extraction directory")
                    }
                    when {
                        entry.isDirectory -> {
                            output.mkdirs()
                            dirsToChmod.add(output to (entry.mode.toInt() and 0x1ff))
                        }
                        entry.isSymbolicLink -> {
                            output.parentFile?.mkdirs()
                            val rawTarget = java.nio.file.Paths.get(entry.linkName)
                            // Tar stores absolute symlinks relative to the guest root. Convert
                            // them to a host-relative path so extraction never touches / on Android.
                            val targetInsideRoot = if (rawTarget.isAbsolute()) {
                                File(destination, rawTarget.toString().removePrefix("/"))
                            } else {
                                File(output.parentFile, entry.linkName)
                            }.canonicalFile
                            if (!targetInsideRoot.toPath().startsWith(rootCanonical.toPath())) {
                                throw EngineException("Runtime archive symlink escaped its extraction directory")
                            }
                            val storedTarget = if (rawTarget.isAbsolute()) {
                                output.parentFile.toPath().relativize(targetInsideRoot.toPath()).toString()
                            } else {
                                entry.linkName
                            }
                            if (output.exists() || output.isSymbolicLink()) output.delete()
                            Os.symlink(storedTarget, output.absolutePath)
                        }
                        entry.isLink -> {
                            val rawTarget = java.nio.file.Paths.get(entry.linkName.removePrefix("./"))
                            val targetInsideRoot = if (rawTarget.isAbsolute()) {
                                File(destination, rawTarget.toString().removePrefix("/"))
                            } else {
                                File(destination, rawTarget.toString())
                            }.canonicalFile
                            if (!targetInsideRoot.toPath().startsWith(rootCanonical.toPath())) throw EngineException("Unsafe hard link in runtime archive")
                            output.parentFile?.mkdirs()
                            java.nio.file.Files.createLink(output.toPath(), targetInsideRoot.toPath())
                        }
                        entry.isFile -> {
                            extractedFileBytes += entry.size
                            if (extractedFileBytes > expectedUncompressedBytes + TAR_SIZE_TOLERANCE_BYTES) {
                                throw EngineException("Runtime archive expanded beyond the size declared in its manifest")
                            }
                            output.parentFile?.mkdirs()
                            FileOutputStream(output).use { out ->
                                val buffer = ByteArray(128 * 1024)
                                while (true) {
                                    val n = tar.read(buffer)
                                    if (n < 0) break
                                    out.write(buffer, 0, n)
                                }
                            }
                            Os.chmod(output.absolutePath, entry.mode.toInt() and 0x1ff)
                        }
                    }
                }
            }
        }
        dirsToChmod.asReversed().forEach { (dir, mode) -> if (dir.exists() && !dir.isSymbolicLink()) Os.chmod(dir.absolutePath, mode) }
        File(destination, "tmp").mkdirs()
        Os.chmod(File(destination, "tmp").absolutePath, 0x1ff)
    }

    private fun runFfdec(args: List<String>, timeoutSeconds: Long): ProcessResult {
        val proot = File(context.applicationInfo.nativeLibraryDir, "libproot.so")
        val loader = File(context.applicationInfo.nativeLibraryDir, "libproot-loader.so")
        if (!proot.isFile || !loader.isFile) throw EngineException("The Android PRoot runtime is missing for this device ABI. Install the matching FlashForge APK (armeabi-v7a, arm64-v8a, or x86_64).")
        val command = mutableListOf(
            proot.absolutePath,
            "--link2symlink",
            "--sysvipc",
            "--kill-on-exit",
            "-0",
            "-r", rootfs.absolutePath,
            "-w", "/workspace",
            "-b", "/dev:/dev",
            "-b", "/proc:/proc",
            "-b", "${cacheRoot.absolutePath}:/tmp",
            "-b", "${projectsRoot.absolutePath}:/workspace",
            "/usr/bin/xvfb-run", "-a", "-s", "-screen 0 1280x900x24",
            "/opt/java/openjdk/bin/java",
            "-Xms64m", "-Xmx${heapLimitMb()}m",
            "-Djava.awt.headless=false",
            "-Duser.home=/root",
            "-Djava.io.tmpdir=/tmp",
            "-jar", "/opt/ffdec/ffdec.jar", "-cli",
        )
        command += args
        val processBuilder = ProcessBuilder(command).redirectErrorStream(true)
        val env = processBuilder.environment()
        // Android injects host variables into app processes. Use a minimal host
        // environment; native dependencies resolve via DT_RUNPATH=$ORIGIN and no
        // Bionic LD_LIBRARY_PATH/LD_PRELOAD is passed into the glibc guest.
        env.clear()
        env["PROOT_LOADER"] = loader.absolutePath
        env["PROOT_TMP_DIR"] = File(cacheRoot, "proot-tmp").apply { mkdirs() }.absolutePath
        // These two Android runtime paths are part of Termux's minimal PRoot
        // host environment; they are not dynamic-library search paths and do
        // not expose Android Bionic libraries to the Debian/glibc guest.
        env["ANDROID_ROOT"] = "/system"
        env["ANDROID_DATA"] = "/data"
        env["HOME"] = "/root"
        env["TMPDIR"] = "/tmp"
        env["PATH"] = "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
        env["LANG"] = "C.UTF-8"
        env["LC_ALL"] = "C.UTF-8"
        env["TZ"] = "UTC"
        val process = try { processBuilder.start() } catch (e: IOException) {
            throw EngineException("Could not launch the local PRoot runtime: ${e.message}")
        }
        val output = StringBuilder()
        val drain = Thread {
            process.inputStream.bufferedReader().useLines { lines ->
                lines.forEach { line ->
                    synchronized(output) {
                        output.append(line).append('\n')
                        if (output.length > MAX_LOG_CHARS) output.delete(0, output.length - MAX_LOG_CHARS)
                    }
                }
            }
        }.apply { isDaemon = true; start() }
        val finished = try {
            process.waitFor(timeoutSeconds, TimeUnit.SECONDS)
        } catch (interrupted: InterruptedException) {
            process.destroy()
            if (!process.waitFor(2, TimeUnit.SECONDS)) process.destroyForcibly()
            Thread.currentThread().interrupt()
            throw EngineException("FFDec process was interrupted and has been stopped")
        }
        if (!finished) {
            process.destroy()
            if (!process.waitFor(3, TimeUnit.SECONDS)) process.destroyForcibly()
            drain.join(1000)
            throw EngineException("FFDec timed out after $timeoutSeconds seconds")
        }
        drain.join(1500)
        val text = synchronized(output) { output.toString() }
        return ProcessResult(process.exitValue(), text)
    }

    private fun checkNativeRuntime() {
        val dir = File(context.applicationInfo.nativeLibraryDir)
        val proot = File(dir, "libproot.so")
        val loader = File(dir, "libproot-loader.so")
        val dependencies = listOf(File(dir, "libtalloc.so"), File(dir, "libandroid-shmem.so"))
        if (!proot.isFile || !loader.isFile || dependencies.any { !it.isFile }) {
            throw EngineException("This APK is missing part of the PRoot native runtime for this CPU architecture. Reinstall the matching armeabi-v7a, arm64-v8a, or x86_64 build.")
        }
    }

    private fun requireEngineReady() {
        if (!rootfs.resolve("opt/ffdec/ffdec.jar").isFile) throw EngineException("Local FFDec is not initialized. Open Engine Status and run the runtime check.")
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
        val digest = MessageDigest.getInstance("SHA-256")
            .digest(relativePath.toByteArray(Charsets.UTF_8))
            .joinToString("") { "%02x".format(it) }
        return File(draftDirectory(project), "$digest.draft")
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
            } finally { temp.delete() }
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
                // A process can die while Android's CreateDocument picker is open.
                // Retain recent exports briefly, then remove abandoned rebuild outputs.
                project.listFiles().orEmpty()
                    .filter { it.isFile && !it.isSymbolicLink() && it.name.startsWith("rebuilt-") &&
                        it.extension.equals("swf", true) && now - it.lastModified() > ORPHAN_OUTPUT_AGE_MILLIS }
                    .forEach { it.delete() }
            }
        }
    }

    private fun projectDir(id: String): File {
        if (!PROJECT_ID.matches(id)) throw EngineException("Invalid project identifier")
        val base = projectsRoot.canonicalFile
        val candidate = File(base, id).canonicalFile
        if (!candidate.toPath().startsWith(base.toPath())) throw EngineException("Invalid project directory")
        return candidate
    }

    private fun safeScriptFile(project: File, relative: String): File {
        if (relative.isBlank() || relative.startsWith('/') || relative.contains('\\') || relative.contains('\u0000')) throw EngineException("Invalid ActionScript path")
        val parts = relative.split('/')
        if (parts.any { it.isBlank() || it == "." || it == ".." } || parts.firstOrNull() != "scripts" || !relative.endsWith(".as", ignoreCase = true)) {
            throw EngineException("Only AS3 source files inside export/scripts can be edited")
        }
        val exportRoot = File(project, "export").canonicalFile
        val scripts = File(exportRoot, "scripts").canonicalFile
        var cursor = exportRoot
        for (part in parts) {
            cursor = File(cursor, part)
            if (cursor.isSymbolicLink()) throw EngineException("Symbolic links are not editable as ActionScript source")
        }
        val file = cursor.canonicalFile
        if (!file.toPath().startsWith(scripts.toPath()) || !file.isFile) throw EngineException("ActionScript file not found")
        return file
    }

    private fun allScriptPaths(project: File): List<String> {
        val scripts = File(project, "export/scripts")
        if (!scripts.isDirectory) throw EngineException("AS3 source directory not found")
        return scripts.walkTopDown().maxDepth(32).filter { it.isFile && !it.isSymbolicLink() && it.extension.equals("as", true) && it.length() <= MAX_AS_FILE_BYTES }
            .map { it.relativeTo(File(project, "export")).invariantSeparatorsPath }.toList()
    }

    private fun searchPaths(project: File, paths: List<String>, query: String, caseSensitive: Boolean): SearchResponse {
        val results = mutableListOf<SearchHit>()
        var total = 0
        for (path in paths) {
            val file = try { safeScriptFile(project, path) } catch (_: Exception) { continue }
            if (file.length() > MAX_AS_FILE_BYTES) continue
            val text = file.readText(Charsets.UTF_8)
            val count = As3TextOps.countMatches(text, query, caseSensitive)
            if (count == 0) continue
            total += count
            val previews = mutableListOf<CodePreview>()
            val lines = text.split('\n')
            lines.forEachIndexed { index, line ->
                if (As3TextOps.countMatches(line, query, caseSensitive) > 0 && previews.size < MAX_PREVIEWS_PER_FILE) {
                    val firstContextLine = (index - 1).coerceAtLeast(0)
                    val lastContextLine = (index + 1).coerceAtMost(lines.lastIndex)
                    val snippet = (firstContextLine..lastContextLine).joinToString("\n") { contextIndex ->
                        val marker = if (contextIndex == index) "›" else " "
                        "$marker ${contextIndex + 1}: ${previewLine(lines[contextIndex], query, caseSensitive)}"
                    }
                    previews += CodePreview(index + 1, snippet)
                }
            }
            results += SearchHit(path, file.name, count, previews)
        }
        return SearchResponse(results.size, total, results)
    }

    private fun treeNode(path: File, exportRoot: File, depth: Int = 0): TreeNode {
        if (depth > 32) throw EngineException("AS3 folder nesting is too deep")
        val relative = path.relativeTo(exportRoot).invariantSeparatorsPath
        if (!path.isDirectory) return TreeNode(path.name, relative, false, path.length())
        val children = path.listFiles().orEmpty().filter { !it.isSymbolicLink() && (it.isDirectory || it.extension.equals("as", true)) }
            .sortedWith(compareBy<File>({ !it.isDirectory }, { it.name.lowercase() }))
            .map { treeNode(it, exportRoot, depth + 1) }
        return TreeNode(path.name, relative, true, 0, children)
    }

    private fun countAsFiles(dir: File): Int = dir.walkTopDown().count { it.isFile && !it.isSymbolicLink() && it.extension.equals("as", true) }

    private fun validateSwf(file: File) {
        FileInputStream(file).use { input ->
            val header = ByteArray(3)
            if (input.read(header) != 3) throw EngineException("Truncated SWF file")
            val valid = listOf("FWS", "CWS", "ZWS").any { signature -> header.contentEquals(signature.toByteArray(Charsets.US_ASCII)) }
            if (!valid) throw EngineException("The selected file is not a valid FWS/CWS/ZWS SWF")
        }
    }

    private fun guestPath(file: File): String = "/workspace/${file.relativeTo(projectsRoot).invariantSeparatorsPath}"

    private fun atomicMove(source: File, target: File) {
        try {
            java.nio.file.Files.move(source.toPath(), target.toPath(), java.nio.file.StandardCopyOption.ATOMIC_MOVE, java.nio.file.StandardCopyOption.REPLACE_EXISTING)
        } catch (_: java.nio.file.AtomicMoveNotSupportedException) {
            java.nio.file.Files.move(source.toPath(), target.toPath(), java.nio.file.StandardCopyOption.REPLACE_EXISTING)
        }
    }

    private fun previewLine(line: String, query: String, caseSensitive: Boolean): String {
        val index = line.indexOf(query, ignoreCase = !caseSensitive)
        if (index < 0) return line.take(220)
        val start = (index - 88).coerceAtLeast(0)
        val end = (index + query.length + 112).coerceAtMost(line.length)
        return (if (start > 0) "…" else "") + line.substring(start, end) + (if (end < line.length) "…" else "")
    }

    private fun formatFfdecError(title: String, result: ProcessResult): String = "$title (exit ${result.exitCode}): ${result.output.takeLast(2600)}"

    private fun heapLimitMb(): Int {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as android.app.ActivityManager
        val is32BitProcess = android.os.Process.is64Bit().not()
        val proposed = activityManager.memoryClass * 2 / 3
        // A 32-bit ART process and 32-bit guest JVM have a tighter address-space
        // ceiling; keep FFDec below it instead of inheriting the 64-bit 1.5 GiB cap.
        return if (is32BitProcess) proposed.coerceIn(96, 512) else proposed.coerceIn(128, 1536)
    }

    companion object {
        const val MAX_SWF_BYTES = 100L * 1024 * 1024
        const val MAX_AS_FILE_BYTES = 3L * 1024 * 1024
        private const val MAX_REPLACE_FILES = 5000
        private const val MAX_PREVIEWS_PER_FILE = 6
        private const val MAX_RETAINED_PROJECTS = 3
        private const val MAX_PROJECT_AGE_MILLIS = 14L * 24L * 60L * 60L * 1000L
        private const val ORPHAN_OUTPUT_AGE_MILLIS = 24L * 60L * 60L * 1000L
        private const val DRAFT_DIRECTORY = ".flashforge-drafts"
        private const val LAST_USED_MARKER = ".flashforge-last-used"
        private const val MAX_LOG_CHARS = 24_000
        private const val MIB = 1024L * 1024L
        private const val INSTALL_HEADROOM_BYTES = 160L * MIB
        private const val TAR_SIZE_TOLERANCE_BYTES = 32L * MIB
        private val PROJECT_ID = Regex("^[0-9a-fA-F-]{36}$")
    }

    class EngineException(message: String) : IllegalStateException(message)
}

private fun File.isSymbolicLink(): Boolean = java.nio.file.Files.isSymbolicLink(this.toPath())
