package dev.flashforge.app

import android.content.Context
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.os.Build
import android.content.pm.PackageManager
import java.io.File
import androidx.activity.ComponentActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Code
import androidx.compose.material.icons.filled.Folder
import androidx.compose.material.icons.filled.FolderOpen
import androidx.compose.material.icons.filled.InsertDriveFile
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.UploadFile
import androidx.compose.material.icons.filled.Save
import androidx.compose.material.icons.filled.Tune
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.delay
import kotlinx.coroutines.withContext
import kotlinx.coroutines.CancellationException
import java.util.concurrent.atomic.AtomicReference

private val Ink = Color(0xFF080D1B)
private val Panel = Color(0xFF111A2C)
private val Panel2 = Color(0xFF17243A)
private val Violet = Color(0xFF8B7CFF)
private val Cyan = Color(0xFF55D6E8)
private val Mint = Color(0xFF79E0B2)
private val Muted = Color(0xFF9EACC3)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        DiagnosticLogger.initialize(applicationContext)
        DiagnosticLogger.info("ACTIVITY_CREATE", "savedInstanceState=${savedInstanceState != null}")
        if (Build.VERSION.SDK_INT in Build.VERSION_CODES.O..Build.VERSION_CODES.P &&
            checkSelfPermission(android.Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(android.Manifest.permission.WRITE_EXTERNAL_STORAGE), LEGACY_DOWNLOADS_PERMISSION_REQUEST)
        } else {
            DiagnosticLogger.enableLegacyDownloads(applicationContext)
        }
        setContent { FlashForgeApp() }
    }

    override fun onResume() {
        super.onResume()
        DiagnosticLogger.info("ACTIVITY_RESUME", "FlashForge entered foreground")
    }

    @Deprecated("Deprecated in Android; retained for API 26-28 Downloads compatibility")
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == LEGACY_DOWNLOADS_PERMISSION_REQUEST) {
            if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
                DiagnosticLogger.enableLegacyDownloads(applicationContext)
            } else {
                DiagnosticLogger.warn("LEGACY_DOWNLOADS_PERMISSION_DENIED", "Crash-safe diagnostics remain in app-private storage")
            }
        }
    }

    private companion object {
        const val LEGACY_DOWNLOADS_PERMISSION_REQUEST = 4731
    }
}

private enum class WorkspaceTab(val label: String) { TREE("Tree"), SEARCH("Search"), EDITOR("Editor"), BUILD("Build") }

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun FlashForgeApp() {
    val context = LocalContext.current
    val localEngine = remember(context) { LocalFfdecEngine(context) }
    val scope = rememberCoroutineScope()
    val preferences = remember(context) {
        context.getSharedPreferences("flashforge_workspace", android.content.Context.MODE_PRIVATE)
    }

    var engineReady by remember { mutableStateOf(false) }
    var showSettings by remember { mutableStateOf(false) }
    var projectId by remember { mutableStateOf("") }
    var projectName by remember { mutableStateOf("") }
    var rootNode by remember { mutableStateOf<TreeNode?>(null) }
    var activeTabName by rememberSaveable { mutableStateOf(WorkspaceTab.TREE.name) }
    var busy by remember { mutableStateOf(false) }
    var status by remember { mutableStateOf("Preparing embedded FFDec classes…") }
    var error by remember { mutableStateOf("") }
    var selectedPath by rememberSaveable { mutableStateOf("") }
    var editorText by remember { mutableStateOf("") }
    var savedEditorText by remember { mutableStateOf("") }
    var editorFindQuery by rememberSaveable { mutableStateOf("") }
    var dirty by remember { mutableStateOf(false) }
    var searchQuery by rememberSaveable { mutableStateOf("") }
    var resultFilter by rememberSaveable { mutableStateOf("") }
    var appliedResultFilter by remember { mutableStateOf("") }
    var replacement by rememberSaveable { mutableStateOf("") }
    var caseSensitive by rememberSaveable { mutableStateOf(false) }
    var searchResults by remember { mutableStateOf(emptyList<SearchHit>()) }
    var executedSearchQuery by remember { mutableStateOf("") }
    var executedSearchCaseSensitive by remember { mutableStateOf(false) }
    var visibleSearchResults by remember { mutableStateOf(emptyList<SearchHit>()) }
    var searchFilesCount by remember { mutableStateOf(0) }
    var searchMatchesCount by remember { mutableStateOf(0) }
    var pendingSwfPath by rememberSaveable { mutableStateOf("") }

    fun reportFailure(t: Throwable) {
        DiagnosticLogger.exception("UI_ACTION_FAILED", t, "projectId=${projectId.take(36)} status=$status")
        error = t.message ?: t.javaClass.simpleName.ifBlank { "Unknown error" }
        status = "Action failed · diagnostic report saved"
    }

    fun managedBuildOutput(path: String): File? = runCatching {
        if (path.isBlank()) return@runCatching null
        val candidate = File(path)
        val projectsRoot = File(context.filesDir, "flashforge/projects").canonicalFile
        val canonical = candidate.canonicalFile
        if (candidate.isFile && candidate.name.startsWith("rebuilt-") &&
            candidate.extension.equals("swf", true) && canonical.toPath().startsWith(projectsRoot.toPath())) {
            candidate
        } else null
    }.getOrNull()

    suspend fun restoreSavedProject() {
        try {
            val savedId = preferences.getString("active_project_id", "") ?: ""
            val savedName = preferences.getString("active_project_name", "") ?: ""
            if (savedId.isBlank()) {
                projectId = ""
                projectName = ""
                rootNode = null
                selectedPath = ""
                activeTabName = WorkspaceTab.TREE.name
                return
            }
            val restored = if (Regex("^[0-9a-fA-F-]{36}$").matches(savedId)) {
                withContext(Dispatchers.IO) { localEngine.restoreProject(savedId, savedName) }
            } else null
            if (restored == null) {
                preferences.edit().remove("active_project_id").remove("active_project_name").apply()
                projectId = ""
                projectName = ""
                rootNode = null
                selectedPath = ""
                editorText = ""
                savedEditorText = ""
                dirty = false
                activeTabName = WorkspaceTab.TREE.name
                return
            }
            projectId = restored.id
            projectName = restored.name
            rootNode = restored.tree
            if (selectedPath.isNotBlank()) {
                try {
                    val sourceText = withContext(Dispatchers.IO) { localEngine.readFile(restored.id, selectedPath) }
                    val draftText = withContext(Dispatchers.IO) { localEngine.readDraft(restored.id, selectedPath) }
                    editorText = draftText ?: sourceText
                    savedEditorText = sourceText
                    dirty = editorText != savedEditorText
                    if (dirty) activeTabName = WorkspaceTab.EDITOR.name
                } catch (_: Throwable) {
                    selectedPath = ""
                    editorText = ""
                    savedEditorText = ""
                    dirty = false
                    activeTabName = WorkspaceTab.TREE.name
                }
            } else if (activeTabName == WorkspaceTab.EDITOR.name) {
                activeTabName = WorkspaceTab.TREE.name
            }
            if (activeTabName == WorkspaceTab.SEARCH.name) activeTabName = WorkspaceTab.TREE.name
            status = "Restored ${restored.scriptFiles} ActionScript files · ${restored.name}"
        } catch (restoreError: Throwable) {
            reportFailure(restoreError)
            projectId = ""
            projectName = ""
            rootNode = null
        }
    }

    LaunchedEffect(Unit) {
        busy = true
        status = "Verifying embedded FFDec Java classes…"
        DiagnosticLogger.info("ENGINE_INIT_BEGIN", "Starting FFDec class and API verification")
        try {
            status = withContext(Dispatchers.IO) { localEngine.ensureReady() }
            engineReady = true
            DiagnosticLogger.info("ENGINE_INIT_SUCCESS", status)
            restoreSavedProject()
        } catch (t: Throwable) {
            reportFailure(t)
            engineReady = false
            projectId = ""
            projectName = ""
            rootNode = null
        } finally {
            busy = false
        }
    }

    LaunchedEffect(projectId, selectedPath, editorText, dirty) {
        if (dirty && projectId.isNotBlank() && selectedPath.isNotBlank()) {
            delay(650)
            runCatching {
                withContext(Dispatchers.IO) { localEngine.saveDraft(projectId, selectedPath, editorText) }
            }.onFailure { draftError ->
                error = "Could not preserve the editor draft: ${draftError.message ?: "storage error"}"
            }
        }
    }

    val openSwf = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri: Uri? ->
        if (uri != null && !engineReady) {
            error = "The embedded FFDec engine is still initializing or failed its verification. Open Engine Status first."
            DiagnosticLogger.warn("SWF_PICKER_REJECTED", "Engine was not ready when a document was returned")
        } else if (uri != null && busy) {
            error = "Wait for the current operation to finish before opening another SWF."
            DiagnosticLogger.warn("SWF_PICKER_REJECTED", "Another operation was already active")
        } else if (uri != null && dirty) {
            error = "Save the open AS3 file before opening another SWF project."
            DiagnosticLogger.warn("SWF_PICKER_REJECTED", "Editor contains unsaved changes")
        } else if (uri != null) {
            scope.launch {
                busy = true
                error = ""
                status = "Opening SWF with the embedded FFDec engine…"
                val startedAt = SystemClock.elapsedRealtime()
                val currentStage = AtomicReference(status)
                val mainHandler = Handler(Looper.getMainLooper())
                var outcome = "failed"
                DiagnosticLogger.beginOperation("open-swf")
                DiagnosticLogger.info(
                    "SWF_OPEN_REQUEST",
                    "authority=${uri.authority ?: "unknown"} scheme=${uri.scheme ?: "unknown"} name lookup pending",
                )
                val watchdog = scope.launch {
                    while (true) {
                        delay(20_000)
                        val elapsedSeconds = (SystemClock.elapsedRealtime() - startedAt) / 1_000L
                        val stage = currentStage.get()
                        val runtime = Runtime.getRuntime()
                        val usedHeap = runtime.totalMemory() - runtime.freeMemory()
                        DiagnosticLogger.warn(
                            "SWF_OPEN_STILL_RUNNING",
                            "elapsedSeconds=$elapsedSeconds stage=$stage usedHeapBytes=$usedHeap maxHeapBytes=${runtime.maxMemory()} thread=${Thread.currentThread().name}",
                        )
                        status = "$stage · ${elapsedSeconds}s"
                    }
                }
                try {
                    val name = withContext(Dispatchers.IO) { displayName(context, uri) }
                    currentStage.set("Preparing $name")
                    DiagnosticLogger.info("SWF_OPEN_DOCUMENT", "displayName=$name")
                    check(engineReady) { "The embedded FFDec engine is not ready yet" }
                    val result = withContext(Dispatchers.IO) {
                        localEngine.openProject(uri, name) { stage ->
                            currentStage.set(stage)
                            mainHandler.post { if (busy) status = stage }
                        }
                    }
                    projectId = result.id
                    projectName = result.name
                    preferences.edit()
                        .putString("active_project_id", result.id)
                        .putString("active_project_name", result.name)
                        .apply()
                    rootNode = result.tree
                    selectedPath = ""
                    editorText = ""
                    savedEditorText = ""
                    dirty = false
                    searchResults = emptyList()
                    visibleSearchResults = emptyList()
                    executedSearchQuery = ""
                    executedSearchCaseSensitive = false
                    searchFilesCount = 0
                    searchMatchesCount = 0
                    searchQuery = ""
                    resultFilter = ""
                    appliedResultFilter = ""
                    editorFindQuery = ""
                    activeTabName = WorkspaceTab.TREE.name
                    status = "${result.scriptFiles} ActionScript files indexed · on-device"
                    outcome = "success"
                } catch (cancelled: CancellationException) {
                    DiagnosticLogger.warn("SWF_OPEN_CANCELLED", "Coroutine was cancelled after ${(SystemClock.elapsedRealtime() - startedAt) / 1_000L}s; FFDec work may have been interrupted")
                    throw cancelled
                } catch (t: Throwable) {
                    reportFailure(t)
                } finally {
                    watchdog.cancel()
                    DiagnosticLogger.endOperation("open-swf", "$outcome elapsedMs=${SystemClock.elapsedRealtime() - startedAt}")
                    busy = false
                }
            }
        }
    }

    val saveSwf = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/x-shockwave-flash")) { uri: Uri? ->
        val builtFile = managedBuildOutput(pendingSwfPath)
        if (uri != null && builtFile != null) {
            scope.launch {
                try {
                    withContext(Dispatchers.IO) {
                        check(managedBuildOutput(builtFile.absolutePath) != null) {
                            "The temporary SWF output path is invalid"
                        }
                        val output = context.contentResolver.openOutputStream(uri)
                            ?: throw IllegalStateException("Android could not create the output document")
                        output.buffered().use { stream ->
                            builtFile.inputStream().buffered().use { input ->
                                input.copyTo(stream, 64 * 1024)
                            }
                        }
                    }
                    status = "Rebuilt SWF saved successfully"
                } catch (t: Throwable) { reportFailure(t) }
                finally {
                    builtFile.delete()
                    pendingSwfPath = ""
                }
            }
        } else {
            builtFile?.delete()
            pendingSwfPath = ""
            if (uri != null) error = "The temporary SWF output could not be verified; rebuild the project and try again."
        }
    }

    fun openSource(path: String) {
        if (busy) return
        if (dirty) {
            error = "Save or discard the current editor changes before opening another file."
            return
        }
        scope.launch {
            busy = true
            try {
                val loadedText = withContext(Dispatchers.IO) { localEngine.readFile(projectId, path) }
                val draftText = withContext(Dispatchers.IO) { localEngine.readDraft(projectId, path) }
                editorText = draftText ?: loadedText
                savedEditorText = loadedText
                selectedPath = path
                dirty = editorText != savedEditorText
                activeTabName = WorkspaceTab.EDITOR.name
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun saveCurrentFile() {
        if (busy || projectId.isBlank() || selectedPath.isBlank() || !dirty) return
        // Capture an immutable snapshot. If the user edits again while the request is in
        // flight, do not mark those newer edits as saved when this older snapshot returns.
        val projectSnapshot = projectId
        val pathSnapshot = selectedPath
        val contentSnapshot = editorText
        scope.launch {
            busy = true
            try {
                withContext(Dispatchers.IO) {
                    localEngine.saveFile(projectSnapshot, pathSnapshot, contentSnapshot)
                }
                if (projectId == projectSnapshot && selectedPath == pathSnapshot) {
                    savedEditorText = contentSnapshot
                    dirty = editorText != savedEditorText
                }
                status = if (dirty) {
                    "Saved earlier version · newer edits remain unsaved"
                } else {
                    "Saved ${pathSnapshot.substringAfterLast('/')}"
                }
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun runSearch() {
        if (busy) return
        if (dirty) {
            error = "Save the open AS3 file before searching the whole project."
            return
        }
        if (searchQuery.isBlank() || projectId.isBlank()) return
        val querySnapshot = searchQuery
        val caseSnapshot = caseSensitive
        scope.launch {
            busy = true
            try {
                val result = withContext(Dispatchers.IO) { localEngine.search(projectId, querySnapshot, caseSnapshot) }
                searchResults = result.results
                executedSearchQuery = querySnapshot
                executedSearchCaseSensitive = caseSnapshot
                visibleSearchResults = result.results
                searchFilesCount = result.files
                searchMatchesCount = result.totalMatches
                resultFilter = ""
                appliedResultFilter = ""
                status = "${result.totalMatches} matches across ${result.files} files"
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun filterSearchResults() {
        if (busy) return
        if (searchQuery != executedSearchQuery || caseSensitive != executedSearchCaseSensitive) {
            error = "Run the main Search again because its query or case setting has changed."
            return
        }
        if (projectId.isBlank() || searchResults.isEmpty()) return
        if (resultFilter.isBlank()) {
            visibleSearchResults = searchResults
            appliedResultFilter = ""
            return
        }
        val paths = searchResults.map { it.path }
        val filterSnapshot = resultFilter
        val caseSnapshot = caseSensitive
        scope.launch {
            busy = true
            try {
                val narrowed = withContext(Dispatchers.IO) {
                    localEngine.searchWithinResults(projectId, filterSnapshot, paths, caseSnapshot)
                }
                visibleSearchResults = narrowed.results
                appliedResultFilter = filterSnapshot
                status = "${narrowed.totalMatches} filter matches across ${narrowed.files} original result files"
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun replaceSearchResults() {
        if (busy) return
        if (searchQuery != executedSearchQuery || caseSensitive != executedSearchCaseSensitive) {
            error = "Run the main Search again before replacing; the search query or case setting changed."
            return
        }
        if (resultFilter != appliedResultFilter) {
            error = "Apply the current Search within results filter before Replace All."
            return
        }
        if (dirty) {
            error = "Save the open AS3 file before running Replace All."
            return
        }
        val visiblePaths = visibleSearchResults.map { it.path }
        val appliedQuery = executedSearchQuery
        val appliedCaseSensitive = executedSearchCaseSensitive
        val replacementSnapshot = replacement
        if (visiblePaths.isEmpty() || appliedQuery.isBlank()) return
        scope.launch {
            busy = true
            try {
                val result = withContext(Dispatchers.IO) {
                    localEngine.replaceInResults(projectId, appliedQuery, replacementSnapshot, visiblePaths, appliedCaseSensitive)
                }
                status = "Replaced ${result.replacements} occurrence(s) in ${result.changedFiles} file(s)"
                val refreshed = withContext(Dispatchers.IO) { localEngine.loadTree(projectId) }
                rootNode = refreshed
                if (selectedPath in visiblePaths && selectedPath.isNotBlank()) {
                    val refreshedEditor = withContext(Dispatchers.IO) {
                        localEngine.readFile(projectId, selectedPath)
                    }
                    editorText = refreshedEditor
                    savedEditorText = refreshedEditor
                    dirty = false
                }
                resultFilter = ""
                appliedResultFilter = ""
                val refreshedSearch = withContext(Dispatchers.IO) {
                    localEngine.search(projectId, appliedQuery, appliedCaseSensitive)
                }
                searchResults = refreshedSearch.results
                visibleSearchResults = refreshedSearch.results
                searchFilesCount = refreshedSearch.files
                searchMatchesCount = refreshedSearch.totalMatches
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun buildProject() {
        if (busy) return
        if (dirty) {
            error = "Save the open AS3 file before rebuilding the SWF."
            return
        }
        scope.launch {
            busy = true
            status = "Rebuilding SWF with local FFDec…"
            try {
                managedBuildOutput(pendingSwfPath)?.delete()
                pendingSwfPath = ""
                val outputFile = withContext(Dispatchers.IO) { localEngine.buildSwf(projectId) }
                try {
                    val byteCount = outputFile.length()
                    val signature = withContext(Dispatchers.IO) {
                        outputFile.inputStream().use { input ->
                            ByteArray(3).also { header ->
                                if (input.read(header) != 3) throw IllegalStateException("Truncated SWF output")
                            }
                        }
                    }
                    if (!signature.contentEquals(byteArrayOf('F'.code.toByte(), 'W'.code.toByte(), 'S'.code.toByte())) &&
                        !signature.contentEquals(byteArrayOf('C'.code.toByte(), 'W'.code.toByte(), 'S'.code.toByte())) &&
                        !signature.contentEquals(byteArrayOf('Z'.code.toByte(), 'W'.code.toByte(), 'S'.code.toByte()))
                    ) throw IllegalStateException("The engine returned an invalid SWF file")
                    pendingSwfPath = outputFile.absolutePath
                    status = "Build complete · ${byteCount / 1024} KB ready to export"
                    saveSwf.launch("${projectName.substringBeforeLast('.', projectName)}_rebuilt.swf")
                } catch (t: Throwable) {
                    outputFile.delete()
                    throw t
                }
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    MaterialTheme(
        colorScheme = darkColorScheme(
            primary = Violet,
            secondary = Cyan,
            tertiary = Mint,
            background = Ink,
            surface = Panel,
            onPrimary = Color.White,
            onBackground = Color(0xFFF3F6FF),
            onSurface = Color(0xFFF3F6FF),
        )
    ) {
        Scaffold(
            containerColor = Ink,
            bottomBar = {
                NavigationBar(containerColor = Panel, tonalElevation = 0.dp) {
                    WorkspaceTab.entries.forEach { tab ->
                        val icon = when (tab) {
                            WorkspaceTab.TREE -> Icons.Filled.FolderOpen
                            WorkspaceTab.SEARCH -> Icons.Filled.Search
                            WorkspaceTab.EDITOR -> Icons.Filled.Code
                            WorkspaceTab.BUILD -> Icons.Filled.Build
                        }
                        NavigationBarItem(
                            selected = activeTabName == tab.name,
                            onClick = { activeTabName = tab.name },
                            icon = { Icon(icon, contentDescription = tab.label) },
                            label = { Text(tab.label) },
                        )
                    }
                }
            },
        ) { padding ->
            Column(
                Modifier.fillMaxSize().padding(padding).padding(horizontal = 16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                Row(
                    Modifier.fillMaxWidth().padding(top = 14.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Box(
                        Modifier.size(42.dp).clip(RoundedCornerShape(14.dp))
                            .background(Brush.linearGradient(listOf(Violet, Cyan))),
                        contentAlignment = Alignment.Center,
                    ) { Icon(Icons.Filled.Code, null, tint = Ink, modifier = Modifier.size(25.dp)) }
                    Spacer(Modifier.width(10.dp))
                    Column(Modifier.weight(1f)) {
                        Text("FLASHFORGE", fontWeight = FontWeight.Black, letterSpacing = 2.sp, fontSize = 18.sp)
                        Text("AS3 WORKBENCH  /  EMBEDDED OFFLINE ENGINE", color = Muted, fontSize = 9.sp, letterSpacing = 1.0.sp)
                    }
                    Surface(shape = CircleShape, color = if (engineReady) Color(0xFF173D3A) else Panel2) {
                        Row(Modifier.padding(horizontal = 10.dp, vertical = 7.dp), verticalAlignment = Alignment.CenterVertically) {
                            Box(Modifier.size(7.dp).clip(CircleShape).background(if (engineReady) Mint else Muted))
                            Spacer(Modifier.width(6.dp))
                            Text(if (engineReady) "LOCAL READY" else "INITIALIZING", fontSize = 9.sp, color = Muted, fontWeight = FontWeight.Bold)
                        }
                    }
                    IconButton(onClick = { showSettings = true }) { Icon(Icons.Filled.Settings, "Embedded FFDec engine status", tint = Muted) }
                }

                ProjectBanner(
                    projectName = projectName,
                    status = status,
                    hasProject = projectId.isNotBlank(),
                    onOpen = { if (engineReady) openSwf.launch(arrayOf("*/*")) else showSettings = true },
                    busy = busy,
                )

                AnimatedVisibility(visible = error.isNotBlank()) {
                    Surface(color = Color(0xFF3B1C2A), shape = RoundedCornerShape(14.dp)) {
                        Row(Modifier.fillMaxWidth().padding(12.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text(error, Modifier.weight(1f), color = Color(0xFFFFB7C5), fontSize = 12.sp)
                            TextButton(onClick = { error = "" }) { Text("Dismiss") }
                        }
                    }
                }

                if (projectId.isBlank()) {
                    WelcomePanel(
                        onOpen = { if (engineReady) openSwf.launch(arrayOf("*/*")) else showSettings = true },
                        onSettings = { showSettings = true },
                    )
                } else {
                    when (WorkspaceTab.entries.firstOrNull { it.name == activeTabName } ?: WorkspaceTab.TREE) {
                        WorkspaceTab.TREE -> TreePanel(rootNode, selectedPath, ::openSource)
                        WorkspaceTab.SEARCH -> SearchPanel(
                            query = searchQuery,
                            onQuery = { searchQuery = it },
                            resultFilter = resultFilter,
                            appliedResultFilter = appliedResultFilter,
                            onResultFilter = { resultFilter = it },
                            onFilterResults = ::filterSearchResults,
                            replacement = replacement,
                            onReplacement = { replacement = it },
                            caseSensitive = caseSensitive,
                            onCaseSensitive = { caseSensitive = it },
                            hits = visibleSearchResults,
                            filesCount = searchFilesCount,
                            matchesCount = searchMatchesCount,
                            onSearch = ::runSearch,
                            onReplace = ::replaceSearchResults,
                            onOpen = ::openSource,
                        )
                        WorkspaceTab.EDITOR -> EditorPanel(
                            path = selectedPath,
                            content = editorText,
                            dirty = dirty,
                            findQuery = editorFindQuery,
                            onFindQuery = { editorFindQuery = it },
                            onContent = { editorText = it; dirty = it != savedEditorText },
                            onSave = ::saveCurrentFile,
                        )
                        WorkspaceTab.BUILD -> BuildPanel(
                            projectName = projectName,
                            dirty = dirty,
                            busy = busy,
                            onBuild = ::buildProject,
                            onTree = { activeTabName = WorkspaceTab.TREE.name },
                        )
                    }
                }
            }
            if (busy) {
                Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.18f)), contentAlignment = Alignment.Center) {
                    Surface(color = Panel2, shape = RoundedCornerShape(20.dp), shadowElevation = 14.dp) {
                        Row(
                            Modifier.padding(horizontal = 20.dp, vertical = 16.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            CircularProgressIndicator(Modifier.size(22.dp), strokeWidth = 2.dp, color = Cyan)
                            Spacer(Modifier.width(12.dp))
                            Column(Modifier.width(245.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                                Text("Processing…", fontWeight = FontWeight.SemiBold)
                                Text(status, color = Muted, fontSize = 10.sp, maxLines = 2)
                                Text("Diagnostics are being saved", color = Cyan, fontSize = 9.sp)
                            }
                        }
                    }
                }
            }
        }

        if (showSettings) {
            AlertDialog(
                onDismissRequest = { showSettings = false },
                containerColor = Panel,
                title = { Text("Embedded FFDec Engine", fontWeight = FontWeight.Bold) },
                text = {
                    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Text("All SWF parsing, AS3 export, editing and rebuild operations run locally inside this app. No VPS, browser login, root access or separate Termux installation is required.", color = Muted, fontSize = 12.sp)
                        Text("Engine stack", color = Cyan, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                        Text("• JPEXS FFDec 26.6.0 Java libraries\n• Direct execution on Android ART\n• One architecture-independent APK\n• App-private SWF and AS3 project storage", color = Color(0xFFD2DEEF), fontSize = 11.sp, lineHeight = 17.sp)
                        Text(if (engineReady) "Engine check: successful" else "Engine check: not ready", color = if (engineReady) Mint else Color(0xFFFFC07A), fontSize = 11.sp, fontWeight = FontWeight.Bold)
                        Text("FFDec runs as Java code inside this Android app. No Debian rootfs, PRoot, separate JVM, or first-launch runtime extraction is used.", color = Muted, fontSize = 10.sp)
                        Text("Diagnostics and crash reports", color = Cyan, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                        Text(DiagnosticLogger.locationLabel(), color = Color(0xFFD2DEEF), fontSize = 11.sp)
                        Text("SWF loading records separate copy, validation, parsing, AS3 indexing and export stages. Long-running stages are logged every 20 seconds. Reports do not include SWF contents.", color = Muted, fontSize = 10.sp, lineHeight = 15.sp)
                    }
                },
                confirmButton = {
                    Button(enabled = !busy, onClick = {
                        showSettings = false
                        scope.launch {
                            busy = true
                            try {
                                status = withContext(Dispatchers.IO) { localEngine.ensureReady() }
                                engineReady = true
                                restoreSavedProject()
                                error = ""
                            } catch (t: Throwable) { reportFailure(t); engineReady = false }
                            finally { busy = false }
                        }
                    }) { Text("Verify embedded FFDec engine") }
                },
                dismissButton = { TextButton(onClick = { showSettings = false }) { Text("Cancel") } },
            )
        }
    }
}

@Composable
private fun ProjectBanner(projectName: String, status: String, hasProject: Boolean, onOpen: () -> Unit, busy: Boolean) {
    Card(
        colors = CardDefaults.cardColors(containerColor = Panel),
        shape = RoundedCornerShape(18.dp),
        border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF24334D)),
    ) {
        Row(Modifier.fillMaxWidth().padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Text(if (hasProject) projectName else "No SWF loaded", fontWeight = FontWeight.Bold, fontSize = 14.sp, maxLines = 1)
                Spacer(Modifier.height(3.dp))
                Text(status, color = Muted, fontSize = 10.sp, maxLines = 2)
            }
            Spacer(Modifier.width(8.dp))
            Button(
                onClick = onOpen,
                enabled = !busy,
                shape = RoundedCornerShape(12.dp),
                colors = ButtonDefaults.buttonColors(containerColor = Violet, contentColor = Color.White),
                contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 13.dp, vertical = 10.dp),
            ) {
                Icon(Icons.Filled.UploadFile, null, modifier = Modifier.size(17.dp))
                Spacer(Modifier.width(6.dp))
                Text("Open SWF", fontSize = 12.sp)
            }
        }
    }
}

@Composable
private fun WelcomePanel(onOpen: () -> Unit, onSettings: () -> Unit) {
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        Spacer(Modifier.height(10.dp))
        Box(
            Modifier.fillMaxWidth().height(190.dp).clip(RoundedCornerShape(26.dp))
                .background(Brush.linearGradient(listOf(Color(0xFF312D68), Color(0xFF143B54), Color(0xFF14233B)))),
            contentAlignment = Alignment.Center,
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(9.dp)) {
                Icon(Icons.Filled.Code, null, tint = Cyan, modifier = Modifier.size(48.dp))
                Text("Your SWF, decoded.", fontSize = 23.sp, fontWeight = FontWeight.Black)
                Text("A focused workspace for ActionScript 3", color = Color(0xFFC1D3E8), fontSize = 12.sp)
                Button(onClick = onOpen, shape = RoundedCornerShape(14.dp)) { Text("Select an SWF file") }
            }
        }
        Text("WORKSPACE TOOLKIT", color = Muted, letterSpacing = 1.8.sp, fontSize = 10.sp, fontWeight = FontWeight.Bold)
        FeatureCard(Icons.Filled.Folder, "Project tree", "Browse exported packages, folders and AS3 classes.", Cyan)
        FeatureCard(Icons.Filled.Search, "Deep code search", "Preview matching lines, filter results and replace across selected results.", Violet)
        FeatureCard(Icons.Filled.Build, "FFDec rebuild", "Re-import edited scripts and export a rebuilt SWF.", Mint)
        OutlinedButton(onClick = onSettings, modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(14.dp)) {
            Icon(Icons.Filled.Tune, null, modifier = Modifier.size(17.dp)); Spacer(Modifier.width(8.dp)); Text("Embedded FFDec engine status")
        }
    }
}

@Composable
private fun FeatureCard(icon: androidx.compose.ui.graphics.vector.ImageVector, title: String, description: String, accent: Color) {
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(Panel).padding(14.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(Modifier.size(40.dp).clip(RoundedCornerShape(12.dp)).background(accent.copy(alpha = 0.14f)), contentAlignment = Alignment.Center) {
            Icon(icon, null, tint = accent)
        }
        Spacer(Modifier.width(12.dp))
        Column {
            Text(title, fontWeight = FontWeight.Bold, fontSize = 13.sp)
            Text(description, color = Muted, fontSize = 11.sp, lineHeight = 16.sp)
        }
    }
}

@Composable
private fun TreePanel(root: TreeNode?, selectedPath: String, onOpen: (String) -> Unit) {
    Column(Modifier.fillMaxSize()) {
        SectionHeading("PROJECT EXPLORER", "AS3 source tree")
        if (root == null) {
            EmptyState("The project tree is not available")
        } else {
            Surface(Modifier.fillMaxSize(), color = Panel, shape = RoundedCornerShape(18.dp), border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF24334D))) {
                Column(Modifier.verticalScroll(rememberScrollState()).padding(10.dp)) {
                    TreeNodeRow(root, 0, selectedPath, onOpen)
                }
            }
        }
    }
}

@Composable
private fun TreeNodeRow(node: TreeNode, depth: Int, selectedPath: String, onOpen: (String) -> Unit) {
    var expanded by remember(node.path) { mutableStateOf(depth == 0) }
    Column {
        Row(
            Modifier.fillMaxWidth()
                .clip(RoundedCornerShape(10.dp))
                .background(if (selectedPath == node.path) Color(0xFF27375A) else Color.Transparent)
                .clickable { if (node.isDirectory) expanded = !expanded else onOpen(node.path) }
                .padding(start = (8 + depth * 16).dp, end = 8.dp, top = 10.dp, bottom = 10.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                if (node.isDirectory) { if (expanded) Icons.Filled.FolderOpen else Icons.Filled.Folder } else Icons.Filled.InsertDriveFile,
                null,
                tint = if (node.isDirectory) Cyan else if (selectedPath == node.path) Violet else Muted,
                modifier = Modifier.size(18.dp),
            )
            Spacer(Modifier.width(9.dp))
            Text(node.name, modifier = Modifier.weight(1f), fontSize = 12.sp, color = if (selectedPath == node.path) Color.White else Color(0xFFD7E0F0), maxLines = 1)
            if (!node.isDirectory) Text("${node.size / 1024} KB", color = Muted, fontSize = 9.sp)
            else Text("${node.children.size}", color = Muted, fontSize = 10.sp)
        }
        if (node.isDirectory && expanded) node.children.forEach { TreeNodeRow(it, depth + 1, selectedPath, onOpen) }
    }
}

@Composable
private fun SearchPanel(
    query: String,
    onQuery: (String) -> Unit,
    resultFilter: String,
    appliedResultFilter: String,
    onResultFilter: (String) -> Unit,
    onFilterResults: () -> Unit,
    replacement: String,
    onReplacement: (String) -> Unit,
    caseSensitive: Boolean,
    onCaseSensitive: (Boolean) -> Unit,
    hits: List<SearchHit>,
    filesCount: Int,
    matchesCount: Int,
    onSearch: () -> Unit,
    onReplace: () -> Unit,
    onOpen: (String) -> Unit,
) {
    val visible = hits
    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(10.dp)) {
        SectionHeading("CODE INTELLIGENCE", "Search across ActionScript")
        Row(verticalAlignment = Alignment.CenterVertically) {
            OutlinedTextField(
                value = query, onValueChange = onQuery, modifier = Modifier.weight(1f),
                label = { Text("Find in all .as files") }, singleLine = true,
                leadingIcon = { Icon(Icons.Filled.Search, null, tint = Cyan) },
            )
            Spacer(Modifier.width(8.dp))
            Button(onClick = onSearch, enabled = query.isNotBlank(), shape = RoundedCornerShape(12.dp)) { Text("Search") }
        }
        Row(verticalAlignment = Alignment.CenterVertically) {
            Checkbox(checked = caseSensitive, onCheckedChange = onCaseSensitive)
            Text("Case sensitive", color = Muted, fontSize = 11.sp)
            Spacer(Modifier.weight(1f))
            if (filesCount > 0) Text("$matchesCount original hits · $filesCount files", color = Cyan, fontSize = 10.sp, fontWeight = FontWeight.Bold)
        }
        AnimatedVisibility(visible = filesCount > 0) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    OutlinedTextField(
                        value = resultFilter, onValueChange = onResultFilter,
                        modifier = Modifier.weight(1f), singleLine = true,
                        label = { Text("Search inside matched files") },
                        leadingIcon = { Icon(Icons.Filled.Tune, null, tint = Violet) },
                    )
                    Spacer(Modifier.width(8.dp))
                    OutlinedButton(onClick = onFilterResults, enabled = resultFilter != appliedResultFilter || hits.isNotEmpty()) {
                        Text("Filter")
                    }
                }
                Text("REPLACE IN VISIBLE RESULTS", color = Muted, fontSize = 9.sp, letterSpacing = 1.2.sp, fontWeight = FontWeight.Bold)
                Row(verticalAlignment = Alignment.CenterVertically) {
                    OutlinedTextField(value = replacement, onValueChange = onReplacement, modifier = Modifier.weight(1f), singleLine = true, label = { Text("Replace with") })
                    Spacer(Modifier.width(8.dp))
                    Button(onClick = onReplace, enabled = visible.isNotEmpty(), shape = RoundedCornerShape(12.dp), colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF9A5574))) {
                        Text("Replace all", fontSize = 11.sp)
                    }
                }
                Text("${visible.size} narrowed file(s) · Replace All uses the executed main search term in these files", color = Muted, fontSize = 10.sp)
            }
        }
        if (filesCount == 0) {
            EmptyState("Search results will appear here", "Try a class name, method, string or API identifier.")
        } else if (visible.isEmpty()) {
            EmptyState("No result matches this filter", "Clear the secondary filter or change its query, then press Filter again.")
        } else {
            Column(Modifier.weight(1f).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(9.dp)) {
                visible.forEach { hit ->
                    SearchResultCard(hit, onOpen)
                }
            }
        }
    }
}

@Composable
private fun SearchResultCard(hit: SearchHit, onOpen: (String) -> Unit) {
    Card(colors = CardDefaults.cardColors(containerColor = Panel), shape = RoundedCornerShape(16.dp), border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF293752))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Filled.Code, null, tint = Cyan, modifier = Modifier.size(17.dp))
                Spacer(Modifier.width(7.dp))
                Column(Modifier.weight(1f)) {
                    Text(hit.name, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                    Text(hit.path, color = Muted, fontSize = 9.sp)
                }
                Surface(color = Color(0xFF26365A), shape = CircleShape) {
                    Text("${hit.count} matches", Modifier.padding(horizontal = 8.dp, vertical = 5.dp), color = Cyan, fontSize = 9.sp, fontWeight = FontWeight.Bold)
                }
            }
            hit.previews.forEach { preview ->
                Row(Modifier.fillMaxWidth().clip(RoundedCornerShape(9.dp)).background(Color(0xFF091222)).padding(8.dp)) {
                    Text("${preview.line}", color = Violet, fontSize = 9.sp, fontFamily = FontFamily.Monospace)
                    Spacer(Modifier.width(10.dp))
                    Text(preview.text, color = Color(0xFFD2DEEF), fontSize = 10.sp, lineHeight = 15.sp, fontFamily = FontFamily.Monospace)
                }
            }
            TextButton(onClick = { onOpen(hit.path) }, modifier = Modifier.align(Alignment.End)) { Text("Open in editor →", fontSize = 11.sp) }
        }
    }
}

@Composable
private fun EditorPanel(
    path: String,
    content: String,
    dirty: Boolean,
    findQuery: String,
    onFindQuery: (String) -> Unit,
    onContent: (String) -> Unit,
    onSave: () -> Unit,
) {
    var editorValue by remember(path) { mutableStateOf(TextFieldValue(content)) }
    var replacement by remember(path) { mutableStateOf("") }
    var editorCaseSensitive by remember(path) { mutableStateOf(false) }
    var activeMatchIndex by remember(path) { mutableStateOf(0) }

    // Keep the local selection-aware TextFieldValue in sync with changes made outside
    // this editor (for example, global Replace All refreshing the open source file).
    LaunchedEffect(path, content) {
        if (editorValue.text != content) {
            editorValue = TextFieldValue(content)
            activeMatchIndex = 0
        }
    }

    val matches = remember(content, findQuery, editorCaseSensitive) {
        As3TextOps.findMatches(content, findQuery, editorCaseSensitive)
            .map { TextRange(it.start, it.end) }
    }
    val safeMatchIndex = if (matches.isEmpty()) 0 else activeMatchIndex.coerceIn(0, matches.lastIndex)
    val currentMatch = matches.getOrNull(safeMatchIndex)

    fun selectMatch(index: Int) {
        if (matches.isEmpty()) return
        val normalized = ((index % matches.size) + matches.size) % matches.size
        activeMatchIndex = normalized
        val range = matches[normalized]
        editorValue = editorValue.copy(selection = range)
    }

    fun replaceCurrent() {
        val range = currentMatch ?: return
        val updated = As3TextOps.replaceOne(
            content,
            As3TextMatch(range.start, range.end),
            replacement,
        )
        editorValue = TextFieldValue(
            updated,
            selection = TextRange((range.start + replacement.length).coerceAtMost(updated.length)),
        )
        onContent(updated)
        activeMatchIndex = safeMatchIndex.coerceAtMost((matches.size - 2).coerceAtLeast(0))
    }

    fun replaceAllInFile() {
        if (matches.isEmpty()) return
        val updated = As3TextOps.replaceAll(
            content,
            matches.map { As3TextMatch(it.start, it.end) },
            replacement,
        )
        editorValue = TextFieldValue(updated)
        activeMatchIndex = 0
        onContent(updated)
    }

    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(9.dp)) {
        SectionHeading(
            "SOURCE EDITOR",
            "${path.substringAfterLast('/').ifBlank { "No file selected" }}${if (dirty) "  •  unsaved" else ""}",
        )
        if (path.isBlank()) {
            EmptyState("Choose a class from the Tree or Search tab")
        } else {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(path, Modifier.weight(1f), color = Muted, fontSize = 10.sp, maxLines = 1)
                Button(onClick = onSave, enabled = dirty, shape = RoundedCornerShape(11.dp)) {
                    Icon(Icons.Filled.Save, null, modifier = Modifier.size(16.dp))
                    Spacer(Modifier.width(5.dp))
                    Text("Save", fontSize = 11.sp)
                }
            }

            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(7.dp)) {
                OutlinedTextField(
                    value = findQuery,
                    onValueChange = { onFindQuery(it); activeMatchIndex = 0 },
                    modifier = Modifier.weight(1f),
                    singleLine = true,
                    label = { Text("Find in this file") },
                    leadingIcon = { Icon(Icons.Filled.Search, null, tint = Cyan) },
                )
                FilterChip(
                    selected = editorCaseSensitive,
                    onClick = { editorCaseSensitive = !editorCaseSensitive; activeMatchIndex = 0 },
                    label = { Text("Aa", fontSize = 10.sp) },
                )
                Surface(color = Color(0xFF17243A), shape = RoundedCornerShape(10.dp)) {
                    Text(
                        if (matches.isEmpty()) "0 / 0" else "${safeMatchIndex + 1} / ${matches.size}",
                        modifier = Modifier.padding(horizontal = 10.dp, vertical = 14.dp),
                        color = Mint,
                        fontFamily = FontFamily.Monospace,
                        fontSize = 11.sp,
                    )
                }
            }

            Row(verticalAlignment = Alignment.CenterVertically) {
                TextButton(onClick = { selectMatch(safeMatchIndex - 1) }, enabled = matches.isNotEmpty()) {
                    Text("Previous")
                }
                TextButton(onClick = { selectMatch(safeMatchIndex + 1) }, enabled = matches.isNotEmpty()) {
                    Text("Next")
                }
                Spacer(Modifier.weight(1f))
                Text(
                    if (currentMatch == null) "No match" else "Offset ${currentMatch.start}",
                    color = Muted,
                    fontSize = 10.sp,
                    fontFamily = FontFamily.Monospace,
                )
            }

            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(7.dp)) {
                OutlinedTextField(
                    value = replacement,
                    onValueChange = { replacement = it },
                    modifier = Modifier.weight(1f),
                    singleLine = true,
                    label = { Text("Replace with") },
                )
                OutlinedButton(
                    onClick = ::replaceCurrent,
                    enabled = currentMatch != null,
                    shape = RoundedCornerShape(10.dp),
                ) { Text("Replace") }
                Button(
                    onClick = ::replaceAllInFile,
                    enabled = matches.isNotEmpty(),
                    shape = RoundedCornerShape(10.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF7657A8)),
                ) { Text("All") }
            }

            Surface(
                Modifier.weight(1f).fillMaxWidth(),
                color = Color(0xFF070F1D),
                shape = RoundedCornerShape(16.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF2D3A54)),
            ) {
                BasicTextField(
                    value = editorValue,
                    onValueChange = { value ->
                        editorValue = value
                        onContent(value.text)
                    },
                    modifier = Modifier.fillMaxSize().padding(14.dp),
                    textStyle = TextStyle(
                        color = Color(0xFFD8E4F6),
                        fontFamily = FontFamily.Monospace,
                        fontSize = 12.sp,
                        lineHeight = 18.sp,
                    ),
                    cursorBrush = Brush.verticalGradient(listOf(Cyan, Violet)),
                    decorationBox = { inner ->
                        Box {
                            if (editorValue.text.isEmpty()) {
                                Text(
                                    "// Select an AS3 source file…",
                                    color = Muted,
                                    fontFamily = FontFamily.Monospace,
                                    fontSize = 12.sp,
                                )
                            }
                            inner()
                        }
                    },
                )
            }
            Text(
                "UTF-8 · AS3 source · Find next/previous selects the match · Replace acts only in this file · Save before rebuilding",
                color = Muted,
                fontSize = 9.sp,
            )
        }
    }
}

@Composable
private fun BuildPanel(projectName: String, dirty: Boolean, busy: Boolean, onBuild: () -> Unit, onTree: () -> Unit) {
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        SectionHeading("COMPILE PIPELINE", "Rebuild your modified SWF")
        Box(
            Modifier.fillMaxWidth().height(170.dp).clip(RoundedCornerShape(24.dp))
                .background(Brush.linearGradient(listOf(Color(0xFF24316C), Color(0xFF14515C)))),
            contentAlignment = Alignment.Center,
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Icon(Icons.Filled.Build, null, tint = Mint, modifier = Modifier.size(42.dp))
                Text("FFDec · Import Scripts", fontSize = 20.sp, fontWeight = FontWeight.Black)
                Text("Compile AS3 back into a fresh SWF", color = Color(0xFFC8D7E8), fontSize = 11.sp)
            }
        }
        Surface(color = Panel, shape = RoundedCornerShape(18.dp), border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF293752))) {
            Column(Modifier.padding(15.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                MetaRow("SOURCE PROJECT", projectName)
                HorizontalDivider(color = Color(0xFF293752))
                MetaRow("IMPORT MODE", "FFDec AS3ScriptImporter")
                HorizontalDivider(color = Color(0xFF293752))
                MetaRow("OUTPUT", "flashforge_rebuilt.swf")
                HorizontalDivider(color = Color(0xFF293752))
                MetaRow("EDITOR STATUS", if (dirty) "Unsaved changes" else "Ready")
            }
        }
        if (projectName.isBlank()) {
            Surface(color = Panel, shape = RoundedCornerShape(12.dp)) {
                Text("Open an SWF project before starting a build.", Modifier.padding(12.dp), color = Muted, fontSize = 11.sp)
            }
        } else if (dirty) {
            Surface(color = Color(0xFF4A3420), shape = RoundedCornerShape(12.dp)) {
                Text("Save your open AS3 source before building.", Modifier.padding(12.dp), color = Color(0xFFFFD59A), fontSize = 11.sp)
            }
        }
        Button(
            onClick = onBuild,
            enabled = !busy && !dirty && projectName.isNotBlank(),
            modifier = Modifier.fillMaxWidth().height(54.dp),
            shape = RoundedCornerShape(16.dp),
            colors = ButtonDefaults.buttonColors(containerColor = Mint, contentColor = Ink),
        ) {
            Icon(Icons.Filled.CheckCircle, null); Spacer(Modifier.width(9.dp)); Text("REBUILD & EXPORT SWF", fontWeight = FontWeight.Black, letterSpacing = 0.8.sp)
        }
        OutlinedButton(onClick = onTree, modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(14.dp)) { Text("Back to project tree") }
        Text("The original upload is preserved. Every build starts from that original SWF and imports the latest exported AS3 files.", color = Muted, fontSize = 10.sp, lineHeight = 15.sp)
    }
}

@Composable
private fun MetaRow(label: String, value: String) {
    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        Text(label, Modifier.weight(1f), color = Muted, fontSize = 9.sp, letterSpacing = 0.8.sp)
        Text(value, color = Color(0xFFE5EDFA), fontSize = 11.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
    }
}

@Composable
private fun SectionHeading(eyebrow: String, title: String) {
    Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
        Text(eyebrow, color = Cyan, fontSize = 9.sp, letterSpacing = 1.5.sp, fontWeight = FontWeight.Bold)
        Text(title, fontSize = 17.sp, fontWeight = FontWeight.Bold, maxLines = 1)
    }
}

@Composable
private fun EmptyState(title: String, detail: String = "") {
    Column(
        Modifier.fillMaxWidth().padding(vertical = 34.dp, horizontal = 18.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        Icon(Icons.Filled.FolderOpen, null, tint = Color(0xFF51617E), modifier = Modifier.size(30.dp))
        Text(title, fontWeight = FontWeight.SemiBold, fontSize = 13.sp, color = Color(0xFFD7E0F0))
        if (detail.isNotBlank()) Text(detail, color = Muted, fontSize = 10.sp)
    }
}

private fun displayName(context: Context, uri: Uri): String {
    val projection = arrayOf(android.provider.OpenableColumns.DISPLAY_NAME)
    context.contentResolver.query(uri, projection, null, null, null)?.use { cursor ->
        if (cursor.moveToFirst()) {
            val index = cursor.getColumnIndex(android.provider.OpenableColumns.DISPLAY_NAME)
            if (index >= 0) return cursor.getString(index)
        }
    }
    return uri.lastPathSegment?.substringAfterLast('/') ?: "upload.swf"
}
