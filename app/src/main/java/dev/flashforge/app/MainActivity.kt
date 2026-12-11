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
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.lazy.LazyListState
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
import androidx.compose.runtime.saveable.listSaver
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.input.TransformedText
import androidx.compose.ui.text.input.OffsetMapping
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
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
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

private val StringSetSaver = listSaver<Set<String>, String>(
    save = { it.toList() },
    restore = { it.toSet() },
)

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
    var playerGlobalInfo by remember { mutableStateOf("Checking PlayerGlobal compiler library…") }
    var projectId by remember { mutableStateOf("") }
    var projectName by remember { mutableStateOf("") }
    var rootNode by remember { mutableStateOf<TreeNode?>(null) }
    var expandedTreePaths by rememberSaveable(projectId, stateSaver = StringSetSaver) {
        mutableStateOf(
            if (projectId.isBlank()) emptySet()
            else preferences.getStringSet("expanded_tree_paths_$projectId", setOf("scripts"))?.toSet() ?: setOf("scripts")
        )
    }
    var expandedSearchPaths by rememberSaveable(projectId, stateSaver = StringSetSaver) {
        mutableStateOf(
            if (projectId.isBlank()) setOf("scripts")
            else preferences.getStringSet("expanded_search_paths_$projectId", setOf("scripts"))?.toSet() ?: setOf("scripts")
        )
    }
    var showSearchTools by rememberSaveable(projectId) { mutableStateOf(false) }
    val treeListState = rememberLazyListState()
    val searchListState = rememberLazyListState()
    var activeTabName by rememberSaveable { mutableStateOf(WorkspaceTab.TREE.name) }
    var busy by remember { mutableStateOf(false) }
    var status by remember { mutableStateOf("Preparing embedded FFDec classes…") }
    var error by remember { mutableStateOf("") }
    var selectedPath by rememberSaveable { mutableStateOf("") }
    var editorReturnTabName by rememberSaveable { mutableStateOf(WorkspaceTab.TREE.name) }
    // Keep high-frequency text mutations out of the parent workspace composition.
    val editorTextState = remember { EditorTextState() }
    var savedEditorText by remember { mutableStateOf("") }
    // Find query is also isolated from the root composition; typing in the Find box
    // should not invalidate the project navigation and other workspace panels.
    val editorFindQueryState = rememberSaveable(saver = EditorTextState.Saver) { EditorTextState() }
    var dirty by remember { mutableStateOf(false) }
    // High-frequency Search text is kept in stable holders so field typing does not
    // repeatedly recompose the entire workspace shell.
    val searchQueryState = rememberSaveable(saver = EditorTextState.Saver) { EditorTextState() }
    val resultFilterState = rememberSaveable(saver = EditorTextState.Saver) { EditorTextState() }
    val replacementState = rememberSaveable(saver = EditorTextState.Saver) { EditorTextState() }
    var appliedResultFilter by remember { mutableStateOf("") }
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
                editorTextState.update("")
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
                    editorTextState.update(draftText ?: sourceText)
                    savedEditorText = sourceText
                    dirty = editorTextState.text != savedEditorText
                    if (dirty) activeTabName = WorkspaceTab.EDITOR.name
                } catch (cancelled: CancellationException) {
                    throw cancelled
                } catch (_: Throwable) {
                    selectedPath = ""
                    editorTextState.update("")
                    savedEditorText = ""
                    dirty = false
                    activeTabName = WorkspaceTab.TREE.name
                }
            } else if (activeTabName == WorkspaceTab.EDITOR.name) {
                activeTabName = WorkspaceTab.TREE.name
            }
            if (activeTabName == WorkspaceTab.SEARCH.name) activeTabName = WorkspaceTab.TREE.name
            status = "Restored ${restored.scriptFiles} ActionScript files · ${restored.name}"
        } catch (cancelled: CancellationException) {
            throw cancelled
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
            playerGlobalInfo = withContext(Dispatchers.IO) { localEngine.playerGlobalStatus() }
            engineReady = true
            DiagnosticLogger.info("ENGINE_INIT_SUCCESS", status)
            restoreSavedProject()
        } catch (cancelled: CancellationException) {
            // A recreated Activity cancels its previous composition. That is not an
            // engine crash; the new composition performs its own readiness check.
            throw cancelled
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

    LaunchedEffect(projectId, expandedTreePaths, expandedSearchPaths) {
        if (projectId.isNotBlank()) {
            preferences.edit()
                .putStringSet("expanded_tree_paths_$projectId", HashSet(expandedTreePaths))
                .putStringSet("expanded_search_paths_$projectId", HashSet(expandedSearchPaths))
                .apply()
        }
    }

    DraftAutosaver(
        projectId = projectId,
        path = selectedPath,
        textState = editorTextState,
        dirty = dirty,
        onSave = { id, path, text ->
            withContext(Dispatchers.IO) { localEngine.saveDraft(id, path, text) }
        },
        onFailure = { draftError ->
            error = "Could not preserve the editor draft: ${draftError.message ?: "storage error"}"
        },
    )

    val playerGlobalPicker = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri: Uri? ->
        if (uri != null) {
            scope.launch {
                busy = true
                status = "Installing PlayerGlobal compiler library…"
                try {
                    playerGlobalInfo = withContext(Dispatchers.IO) { localEngine.installPlayerGlobal(uri) }
                    status = playerGlobalInfo
                    error = ""
                    DiagnosticLogger.info("PLAYERGLOBAL_READY", playerGlobalInfo)
                } catch (cancelled: CancellationException) {
                    throw cancelled
                } catch (failure: Throwable) {
                    reportFailure(failure)
                    playerGlobalInfo = "PlayerGlobal installation failed: ${failure.message ?: failure.javaClass.simpleName}"
                } finally {
                    busy = false
                }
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
                    editorTextState.update("")
                    savedEditorText = ""
                    dirty = false
                    searchResults = emptyList()
                    visibleSearchResults = emptyList()
                    executedSearchQuery = ""
                    executedSearchCaseSensitive = false
                    searchFilesCount = 0
                    searchMatchesCount = 0
                    searchQueryState.update("")
                    resultFilterState.update("")
                    appliedResultFilter = ""
                    editorFindQueryState.update("")
                    editorReturnTabName = WorkspaceTab.TREE.name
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
                } catch (cancelled: CancellationException) {
                    throw cancelled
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
                editorTextState.update(draftText ?: loadedText)
                savedEditorText = loadedText
                selectedPath = path
                dirty = editorTextState.text != savedEditorText
                editorReturnTabName = activeTabName.takeIf { it == WorkspaceTab.SEARCH.name } ?: WorkspaceTab.TREE.name
                activeTabName = WorkspaceTab.EDITOR.name
            } catch (cancelled: CancellationException) {
                throw cancelled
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
        val contentSnapshot = editorTextState.text
        scope.launch {
            busy = true
            try {
                withContext(Dispatchers.IO) {
                    localEngine.saveFile(projectSnapshot, pathSnapshot, contentSnapshot)
                }
                if (projectId == projectSnapshot && selectedPath == pathSnapshot) {
                    savedEditorText = contentSnapshot
                    dirty = editorTextState.text != savedEditorText
                }
                status = if (dirty) {
                    "Saved earlier version · newer edits remain unsaved"
                } else {
                    "Saved ${pathSnapshot.substringAfterLast('/')}"
                }
            } catch (cancelled: CancellationException) {
                throw cancelled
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
        if (searchQueryState.text.isBlank() || projectId.isBlank()) return
        val querySnapshot = searchQueryState.text
        val caseSnapshot = caseSensitive
        scope.launch {
            busy = true
            try {
                val result = withContext(Dispatchers.IO) { localEngine.search(projectId, querySnapshot, caseSnapshot) }
                searchResults = result.results
                executedSearchQuery = querySnapshot
                executedSearchCaseSensitive = caseSnapshot
                visibleSearchResults = result.results
                expandedSearchPaths = searchDirectoryPaths(result.results)
                preferences.edit().putStringSet("expanded_search_paths_$projectId", HashSet(expandedSearchPaths)).apply()
                searchFilesCount = result.files
                searchMatchesCount = result.totalMatches
                resultFilterState.update("")
                appliedResultFilter = ""
                status = "${result.totalMatches} matches across ${result.files} files"
            } catch (cancelled: CancellationException) {
                throw cancelled
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun filterSearchResults() {
        if (busy) return
        if (searchQueryState.text != executedSearchQuery || caseSensitive != executedSearchCaseSensitive) {
            error = "Run the main Search again because its query or case setting has changed."
            return
        }
        if (projectId.isBlank() || searchResults.isEmpty()) return
        if (resultFilterState.text.isBlank()) {
            visibleSearchResults = searchResults
            appliedResultFilter = ""
            return
        }
        val paths = searchResults.map { it.path }
        val filterSnapshot = resultFilterState.text
        val caseSnapshot = caseSensitive
        scope.launch {
            busy = true
            try {
                val narrowed = withContext(Dispatchers.IO) {
                    localEngine.searchWithinResults(projectId, filterSnapshot, paths, caseSnapshot)
                }
                visibleSearchResults = narrowed.results
                expandedSearchPaths = searchDirectoryPaths(narrowed.results) + expandedSearchPaths
                preferences.edit().putStringSet("expanded_search_paths_$projectId", HashSet(expandedSearchPaths)).apply()
                appliedResultFilter = filterSnapshot
                status = "${narrowed.totalMatches} filter matches across ${narrowed.files} original result files"
            } catch (cancelled: CancellationException) {
                throw cancelled
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun replaceSearchResults() {
        if (busy) return
        if (searchQueryState.text != executedSearchQuery || caseSensitive != executedSearchCaseSensitive) {
            error = "Run the main Search again before replacing; the search query or case setting changed."
            return
        }
        if (resultFilterState.text != appliedResultFilter) {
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
        val replacementSnapshot = replacementState.text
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
                    editorTextState.update(refreshedEditor)
                    savedEditorText = refreshedEditor
                    dirty = false
                }
                resultFilterState.update("")
                appliedResultFilter = ""
                val refreshedSearch = withContext(Dispatchers.IO) {
                    localEngine.search(projectId, appliedQuery, appliedCaseSensitive)
                }
                searchResults = refreshedSearch.results
                visibleSearchResults = refreshedSearch.results
                expandedSearchPaths = searchDirectoryPaths(refreshedSearch.results) + expandedSearchPaths
                preferences.edit().putStringSet("expanded_search_paths_$projectId", HashSet(expandedSearchPaths)).apply()
                searchFilesCount = refreshedSearch.files
                searchMatchesCount = refreshedSearch.totalMatches
            } catch (cancelled: CancellationException) {
                throw cancelled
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
            } catch (cancelled: CancellationException) {
                throw cancelled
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
                        WorkspaceTab.TREE -> TreePanel(
                            root = rootNode,
                            selectedPath = selectedPath,
                            expandedPaths = expandedTreePaths,
                            onToggle = { path ->
                                val next = expandedTreePaths.toMutableSet()
                                if (!next.add(path)) next.remove(path)
                                expandedTreePaths = next
                                if (projectId.isNotBlank()) {
                                    preferences.edit().putStringSet("expanded_tree_paths_$projectId", HashSet(next)).apply()
                                }
                            },
                            onOpen = ::openSource,
                            listState = treeListState,
                        )
                        WorkspaceTab.SEARCH -> SearchPanel(
                            queryState = searchQueryState,
                            resultFilterState = resultFilterState,
                            appliedResultFilter = appliedResultFilter,
                            onFilterResults = ::filterSearchResults,
                            replacementState = replacementState,
                            caseSensitive = caseSensitive,
                            onCaseSensitive = { caseSensitive = it },
                            hits = visibleSearchResults,
                            filesCount = searchFilesCount,
                            onSearch = ::runSearch,
                            onReplace = ::replaceSearchResults,
                            expandedPaths = expandedSearchPaths,
                            onTogglePath = { path ->
                                val next = expandedSearchPaths.toMutableSet()
                                if (!next.add(path)) next.remove(path)
                                expandedSearchPaths = next
                                if (projectId.isNotBlank()) {
                                    preferences.edit().putStringSet("expanded_search_paths_$projectId", HashSet(next)).apply()
                                }
                            },
                            showTools = showSearchTools,
                            onToggleTools = { showSearchTools = !showSearchTools },
                            onOpen = ::openSource,
                            listState = searchListState,
                        )
                        WorkspaceTab.EDITOR -> EditorPanel(
                            path = selectedPath,
                            textState = editorTextState,
                            dirty = dirty,
                            findQueryState = editorFindQueryState,
                            onContent = { editorTextState.update(it); dirty = it != savedEditorText },
                            onSave = ::saveCurrentFile,
                            returnLabel = if (editorReturnTabName == WorkspaceTab.SEARCH.name) "Search" else "Tree",
                            onReturn = { activeTabName = editorReturnTabName },
                        )
                        WorkspaceTab.BUILD -> BuildPanel(
                            projectName = projectName,
                            dirty = dirty,
                            busy = busy,
                            playerGlobalReady = playerGlobalInfo.contains("installed", ignoreCase = true) ||
                                playerGlobalInfo.contains("ready", ignoreCase = true),
                            playerGlobalInfo = playerGlobalInfo,
                            onSettings = { showSettings = true },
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
                        Text("AS3 compiler library", color = Cyan, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                        Text("$playerGlobalInfo\nFFDec needs Adobe PlayerGlobal.swc for AS3 recompilation. Select a licensed PlayerGlobal SWC; FlashForge validates it and stores it privately on-device.", color = Color(0xFFD2DEEF), fontSize = 10.sp, lineHeight = 15.sp)
                        OutlinedButton(
                            onClick = { playerGlobalPicker.launch(arrayOf("application/octet-stream", "application/zip", "*/*")) },
                            enabled = !busy,
                            modifier = Modifier.fillMaxWidth(),
                        ) { Text("Install PlayerGlobal.swc", fontSize = 11.sp) }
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
                                playerGlobalInfo = withContext(Dispatchers.IO) { localEngine.playerGlobalStatus() }
                                engineReady = true
                                restoreSavedProject()
                                error = ""
                            } catch (cancelled: CancellationException) {
                                throw cancelled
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
private fun TreePanel(
    root: TreeNode?,
    selectedPath: String,
    expandedPaths: Set<String>,
    onToggle: (String) -> Unit,
    onOpen: (String) -> Unit,
    listState: LazyListState,
) {
    Column(Modifier.fillMaxSize()) {
        SectionHeading("PROJECT EXPLORER", "AS3 source tree")
        if (root == null) {
            EmptyState("The project tree is not available")
        } else {
            val treeRoot = root
            var rows by remember(treeRoot) { mutableStateOf(emptyList<VisibleTreeRow>()) }
            // Flattening a large project tree is CPU work; keep it off the UI thread.
            LaunchedEffect(treeRoot, expandedPaths) {
                rows = withContext(Dispatchers.Default) {
                    visibleTreeRows(listOf(treeRoot), expandedPaths)
                }
            }
            Surface(
                Modifier.fillMaxSize(), color = Panel, shape = RoundedCornerShape(18.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF24334D)),
            ) {
                LazyColumn(
                    state = listState,
                    contentPadding = androidx.compose.foundation.layout.PaddingValues(6.dp),
                    verticalArrangement = Arrangement.spacedBy(1.dp),
                ) {
                    items(rows, key = { it.node.path }) { row ->
                        ProjectTreeRow(row, selectedPath, expandedPaths, onToggle, onOpen)
                    }
                }
            }
        }
    }
}

@Composable
private fun ProjectTreeRow(
    row: VisibleTreeRow,
    selectedPath: String,
    expandedPaths: Set<String>,
    onToggle: (String) -> Unit,
    onOpen: (String) -> Unit,
) {
    val node = row.node
    val expanded = node.path in expandedPaths
    Row(
        Modifier.fillMaxWidth()
            .clip(RoundedCornerShape(7.dp))
            .background(if (selectedPath == node.path) Color(0xFF27375A) else Color.Transparent)
            .clickable { if (node.isDirectory) onToggle(node.path) else onOpen(node.path) }
            .padding(start = (7 + row.depth * 15).dp, end = 8.dp, top = 5.dp, bottom = 5.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (node.isDirectory) {
            Text(if (expanded) "▾" else "›", color = Cyan, fontSize = 13.sp,
                modifier = Modifier.width(10.dp), fontWeight = FontWeight.Bold)
        } else {
            Spacer(Modifier.width(10.dp))
        }
        Icon(
            if (node.isDirectory) { if (expanded) Icons.Filled.FolderOpen else Icons.Filled.Folder } else Icons.Filled.InsertDriveFile,
            null, tint = if (node.isDirectory) Cyan else if (selectedPath == node.path) Violet else Muted,
            modifier = Modifier.size(16.dp),
        )
        Spacer(Modifier.width(7.dp))
        Text(
            node.name, modifier = Modifier.weight(1f), fontSize = 10.5.sp,
            color = if (selectedPath == node.path) Color.White else Color(0xFFD7E0F0), maxLines = 1,
        )
        if (!node.isDirectory) Text("${node.size / 1024} KB", color = Muted, fontSize = 8.sp)
        else Text("${node.children.size}", color = Muted, fontSize = 8.sp)
    }
}

@Composable
private fun SearchPanel(
    queryState: EditorTextState,
    resultFilterState: EditorTextState,
    appliedResultFilter: String,
    onFilterResults: () -> Unit,
    replacementState: EditorTextState,
    caseSensitive: Boolean,
    onCaseSensitive: (Boolean) -> Unit,
    hits: List<SearchHit>,
    filesCount: Int,
    expandedPaths: Set<String>,
    onTogglePath: (String) -> Unit,
    showTools: Boolean,
    onToggleTools: () -> Unit,
    onSearch: () -> Unit,
    onReplace: () -> Unit,
    onOpen: (String) -> Unit,
    listState: LazyListState,
) {
    val query = queryState.text
    val resultFilter = resultFilterState.text
    val replacement = replacementState.text
    var resultTree by remember { mutableStateOf(emptyList<SearchTreeNode>()) }
    var visibleRows by remember { mutableStateOf(emptyList<VisibleSearchTreeRow>()) }
    LaunchedEffect(hits) {
        resultTree = withContext(Dispatchers.Default) { buildSearchTree(hits) }
    }
    LaunchedEffect(resultTree, expandedPaths) {
        visibleRows = withContext(Dispatchers.Default) {
            visibleSearchTreeRows(resultTree, expandedPaths)
        }
    }
    val visibleMatchCount = remember(hits) { hits.sumOf { it.count } }
    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
        SectionHeading("CODE INTELLIGENCE", "Search across ActionScript")
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            CompactInput(
                value = query, onValueChange = queryState::update, placeholder = "Find in all .as files",
                modifier = Modifier.weight(1f), leadingIcon = Icons.Filled.Search, height = 29.dp,
            )
            Button(
                onClick = onSearch, enabled = query.isNotBlank(),
                modifier = Modifier.height(29.dp), shape = RoundedCornerShape(9.dp),
                contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 10.dp, vertical = 0.dp),
            ) { Text("Search", fontSize = 10.sp) }
        }
        Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.height(23.dp)) {
            CompactCaseToggle(caseSensitive, onClick = { onCaseSensitive(!caseSensitive) })
            Spacer(Modifier.weight(1f))
            if (filesCount > 0) Text("${hits.size} files · $visibleMatchCount matches", color = Cyan, fontSize = 9.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.width(6.dp))
            Box(
                Modifier.clip(RoundedCornerShape(7.dp)).background(Panel2)
                    .clickable(onClick = onToggleTools).padding(horizontal = 8.dp, vertical = 4.dp),
            ) { Text(if (showTools) "Hide tools" else "Filter / Replace", color = Violet, fontSize = 8.5.sp) }
        }
        AnimatedVisibility(visible = showTools && filesCount > 0) {
            Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    CompactInput(
                        value = resultFilter, onValueChange = resultFilterState::update,
                        modifier = Modifier.weight(1f), placeholder = "Filter matched files",
                        leadingIcon = Icons.Filled.Tune, height = 28.dp,
                    )
                    OutlinedButton(
                        onClick = onFilterResults, modifier = Modifier.height(28.dp),
                        contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 8.dp, vertical = 0.dp),
                        enabled = resultFilter != appliedResultFilter || hits.isNotEmpty(),
                    ) { Text("Filter", fontSize = 9.sp) }
                }
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    CompactInput(
                        value = replacement, onValueChange = replacementState::update,
                        modifier = Modifier.weight(1f), placeholder = "Replace term", height = 28.dp,
                    )
                    Button(
                        onClick = onReplace, enabled = hits.isNotEmpty(), modifier = Modifier.height(28.dp),
                        shape = RoundedCornerShape(8.dp),
                        contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 8.dp, vertical = 0.dp),
                        colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF9A5574)),
                    ) { Text("Replace all", fontSize = 9.sp) }
                }
            }
        }
        if (filesCount == 0) {
            Box(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
                EmptyState("Search results will appear here", "Try a class name, method, string or API identifier.")
            }
        } else if (hits.isEmpty()) {
            Box(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
                EmptyState("No result matches this filter", "Clear the secondary filter or change its query, then press Filter.")
            }
        } else {
            Surface(
                Modifier.weight(1f).fillMaxWidth(), color = Panel,
                shape = RoundedCornerShape(14.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF24334D)),
            ) {
                LazyColumn(
                    state = listState,
                    contentPadding = androidx.compose.foundation.layout.PaddingValues(6.dp),
                    verticalArrangement = Arrangement.spacedBy(2.dp),
                ) {
                    items(visibleRows, key = { it.node.path }) { row ->
                        SearchTreeItem(row, expandedPaths, onTogglePath, onOpen)
                    }
                }
            }
        }
    }
}

@Composable
private fun SearchTreeItem(
    row: VisibleSearchTreeRow,
    expandedPaths: Set<String>,
    onToggle: (String) -> Unit,
    onOpen: (String) -> Unit,
) {
    val node = row.node
    val hit = node.hit
    val expanded = node.path in expandedPaths
    Column(verticalArrangement = Arrangement.spacedBy(1.dp)) {
        Row(
            Modifier.fillMaxWidth()
                .clip(RoundedCornerShape(7.dp))
                .background(if (hit != null) Color(0xFF101D31) else Color.Transparent)
                .clickable { if (node.isDirectory) onToggle(node.path) else hit?.let { onOpen(it.path) } }
                .padding(start = (6 + row.depth * 14).dp, end = 7.dp, top = 5.dp, bottom = 5.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (node.isDirectory) {
                Text(if (expanded) "▾" else "›", color = Cyan, fontSize = 13.sp,
                    modifier = Modifier.width(10.dp), fontWeight = FontWeight.Bold)
            } else {
                Spacer(Modifier.width(10.dp))
            }
            Icon(
                if (node.isDirectory) { if (expanded) Icons.Filled.FolderOpen else Icons.Filled.Folder } else Icons.Filled.Code,
                null, tint = if (node.isDirectory) Cyan else Violet, modifier = Modifier.size(15.dp),
            )
            Spacer(Modifier.width(7.dp))
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(0.dp)) {
                Text(node.name, color = Color(0xFFE1E9F7), fontSize = 10.sp, maxLines = 1)
                if (hit != null) Text(node.path, color = Muted, fontSize = 7.5.sp, maxLines = 1)
            }
            if (hit != null) {
                Surface(color = Color(0xFF26365A), shape = CircleShape) {
                    Text("${hit.count}", Modifier.padding(horizontal = 6.dp, vertical = 2.dp), color = Cyan, fontSize = 8.sp, fontWeight = FontWeight.Bold)
                }
                Spacer(Modifier.width(5.dp))
                Text("Open", color = Mint, fontSize = 8.sp)
            } else Text("${node.children.size}", color = Muted, fontSize = 8.sp)
        }
        val preview = hit?.previews?.firstOrNull()
        if (hit != null && preview != null) {
            Row(
                Modifier.fillMaxWidth().padding(start = (27 + row.depth * 14).dp, end = 6.dp)
                    .clip(RoundedCornerShape(5.dp)).background(Color(0xFF091222))
                    .clickable { onOpen(hit.path) }.padding(horizontal = 6.dp, vertical = 4.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text("${preview.line}", color = Violet, fontSize = 7.5.sp, fontFamily = FontFamily.Monospace)
                Spacer(Modifier.width(6.dp))
                Text(preview.text.substringAfter(": ").replace('\n', ' '), color = Color(0xFFD2DEEF), fontSize = 8.sp,
                    lineHeight = 11.sp, maxLines = 1, fontFamily = FontFamily.Monospace)
            }
        }
    }
}

private const val MAX_SYNTAX_HIGHLIGHT_CHARS = 96 * 1024

/** Counts logical text lines in one allocation-free pass (including a trailing empty line). */
private fun countSourceLines(source: String): Int {
    var count = 1
    for (character in source) if (character == '\n') count++
    return count
}

/**
 * Debounced draft persistence is isolated from the parent workspace composition. It observes
 * editor text itself, so every keystroke invalidates this small sidecar rather than the whole UI.
 */
@Composable
private fun DraftAutosaver(
    projectId: String,
    path: String,
    textState: EditorTextState,
    dirty: Boolean,
    onSave: suspend (String, String, String) -> Unit,
    onFailure: (Throwable) -> Unit,
) {
    val text = textState.text
    LaunchedEffect(projectId, path, text, dirty) {
        if (dirty && projectId.isNotBlank() && path.isNotBlank()) {
            delay(650)
            try {
                onSave(projectId, path, text)
            } catch (cancelled: CancellationException) {
                throw cancelled
            } catch (failure: Throwable) {
                onFailure(failure)
            }
        }
    }
}

@Composable
private fun EditorPanel(
    path: String,
    textState: EditorTextState,
    dirty: Boolean,
    findQueryState: EditorTextState,
    onContent: (String) -> Unit,
    onSave: () -> Unit,
    returnLabel: String,
    onReturn: () -> Unit,
) {
    // This state read is intentionally local to EditorPanel: typing does not recompose
    // FlashForgeApp, the project banner, navigation, or the inactive workspace panels.
    val content = textState.text
    val findQuery = findQueryState.text
    var editorValue by remember(path) { mutableStateOf(TextFieldValue(content)) }
    var replacement by rememberSaveable(path) { mutableStateOf("") }
    var editorCaseSensitive by rememberSaveable(path) { mutableStateOf(false) }
    var showReplaceTools by rememberSaveable(path) { mutableStateOf(false) }
    var activeMatchIndex by remember(path) { mutableStateOf(0) }

    LaunchedEffect(path, content) {
        if (editorValue.text != content) {
            editorValue = TextFieldValue(content)
            activeMatchIndex = 0
        }
    }

    var matchStarts by remember(path) { mutableStateOf(IntArray(0)) }
    var lineCount by remember(path) { mutableStateOf(1) }

    // Searching and line counting are deliberately debounced and moved off Main.
    // A fast typing burst cancels intermediate scans instead of queueing one per key.
    LaunchedEffect(content, findQuery, editorCaseSensitive) {
        if (matchStarts.isNotEmpty()) matchStarts = IntArray(0)
        if (findQuery.isNotEmpty()) {
            delay(120)
            matchStarts = withContext(Dispatchers.Default) {
                As3TextOps.findMatchStarts(content, findQuery, editorCaseSensitive)
            }
        }
    }
    LaunchedEffect(content) {
        delay(120)
        lineCount = withContext(Dispatchers.Default) { countSourceLines(content) }
    }

    val safeMatchIndex = if (matchStarts.isEmpty()) 0 else activeMatchIndex.coerceIn(0, matchStarts.lastIndex)
    val currentMatchStart = matchStarts.getOrNull(safeMatchIndex)
    val syntaxTransformation = remember { As3SyntaxVisualTransformation() }
    val applySyntaxHighlighting = content.length <= MAX_SYNTAX_HIGHLIGHT_CHARS
    var syntaxReady by remember(path) { mutableStateOf(false) }

    // Lexing and Span construction can dominate keystroke latency. Switch to plain text
    // while the user is typing, then build one highlighted snapshot off the UI thread.
    LaunchedEffect(content, applySyntaxHighlighting) {
        syntaxReady = false
        if (applySyntaxHighlighting) {
            delay(180)
            val transformed = withContext(Dispatchers.Default) {
                syntaxTransformation.prepare(content)
            }
            if (textState.text == content) {
                syntaxTransformation.cache(content, transformed)
                syntaxReady = true
            }
        }
    }

    fun selectMatch(index: Int) {
        if (matchStarts.isEmpty()) return
        val normalized = ((index % matchStarts.size) + matchStarts.size) % matchStarts.size
        activeMatchIndex = normalized
        val start = matchStarts[normalized]
        editorValue = editorValue.copy(selection = TextRange(start, start + findQuery.length))
    }

    fun replaceCurrent() {
        val start = currentMatchStart ?: return
        val updated = As3TextOps.replaceOne(
            content, As3TextMatch(start, start + findQuery.length), replacement,
        )
        val cursor = (start + replacement.length).coerceAtMost(updated.length)
        editorValue = TextFieldValue(updated, selection = TextRange(cursor))
        onContent(updated)
        activeMatchIndex = 0
    }

    fun replaceAllInFile() {
        if (matchStarts.isEmpty()) return
        val updated = As3TextOps.replaceAllFromOffsets(content, matchStarts, findQuery.length, replacement)
        editorValue = TextFieldValue(updated)
        activeMatchIndex = 0
        onContent(updated)
    }

    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Row(
            Modifier.fillMaxWidth().height(30.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            Text(path.substringAfterLast('/').ifBlank { "No file selected" } + if (dirty) "  •" else "",
                Modifier.weight(1f), color = if (dirty) Color(0xFFFFC66D) else Color(0xFFE1E9F7),
                fontSize = 10.sp, maxLines = 1)
            CompactToolbarButton("← $returnLabel", onClick = onReturn)
            Button(onClick = onSave, enabled = dirty, modifier = Modifier.height(28.dp),
                shape = RoundedCornerShape(8.dp),
                contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 8.dp, vertical = 0.dp)) {
                Icon(Icons.Filled.Save, null, modifier = Modifier.size(14.dp))
                Spacer(Modifier.width(4.dp))
                Text("Save", fontSize = 9.sp)
            }
        }
        if (path.isBlank()) {
            EmptyState("Choose an AS3 class from Tree or Search")
        } else {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                CompactInput(
                    value = findQuery,
                    onValueChange = { findQueryState.update(it); activeMatchIndex = 0 },
                    modifier = Modifier.weight(1f), placeholder = "Find in code",
                    leadingIcon = Icons.Filled.Search, height = 28.dp,
                )
                CompactEditorArrow("‹", enabled = matchStarts.isNotEmpty()) { selectMatch(safeMatchIndex - 1) }
                CompactEditorArrow("›", enabled = matchStarts.isNotEmpty()) { selectMatch(safeMatchIndex + 1) }
                Text(if (matchStarts.isEmpty()) "0" else "${safeMatchIndex + 1}/${matchStarts.size}",
                    color = Mint, fontFamily = FontFamily.Monospace, fontSize = 8.sp)
                CompactToolbarButton(if (showReplaceTools) "Hide" else "Replace", onClick = { showReplaceTools = !showReplaceTools })
                CompactToolbarButton(if (editorCaseSensitive) "Aa*" else "Aa", onClick = { editorCaseSensitive = !editorCaseSensitive; activeMatchIndex = 0 })
            }
            AnimatedVisibility(visible = showReplaceTools) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                    CompactInput(value = replacement, onValueChange = { replacement = it },
                        modifier = Modifier.weight(1f), placeholder = "Replace with", height = 28.dp)
                    OutlinedButton(onClick = ::replaceCurrent, enabled = currentMatchStart != null,
                        modifier = Modifier.height(28.dp),
                        contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 7.dp, vertical = 0.dp)) {
                        Text("One", fontSize = 9.sp)
                    }
                    Button(onClick = ::replaceAllInFile, enabled = matchStarts.isNotEmpty(),
                        modifier = Modifier.height(28.dp), shape = RoundedCornerShape(8.dp),
                        contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 7.dp, vertical = 0.dp),
                        colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF7657A8))) {
                        Text("All", fontSize = 9.sp)
                    }
                }
            }
            Row(
                Modifier.fillMaxWidth().height(14.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                Text("AS3", color = Cyan, fontSize = 8.sp, fontWeight = FontWeight.Bold)
                if (syntaxReady) {
                    SyntaxLegendDot(Color(0xFFD7AEFF), "keyword")
                    SyntaxLegendDot(Color(0xFF75E6F3), "type")
                    SyntaxLegendDot(Color(0xFFC8F28B), "string")
                    SyntaxLegendDot(Color(0xFF86A2BC), "comment")
                } else {
                    Text(
                        if (applySyntaxHighlighting) "highlighting after pause" else "plain text mode",
                        color = Muted, fontSize = 8.sp,
                    )
                }
                Spacer(Modifier.weight(1f))
                Text(
                    when {
                        !applySyntaxHighlighting -> "$lineCount lines · highlight paused for large file"
                        syntaxReady -> "$lineCount lines · UTF-8"
                        else -> "$lineCount lines · preparing syntax"
                    },
                    color = Muted, fontSize = 8.sp, maxLines = 1,
                )
            }
            Surface(
                Modifier.weight(1f).fillMaxWidth(), color = Color(0xFF070F1D),
                shape = RoundedCornerShape(13.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF2D3A54)),
            ) {
                BasicTextField(
                    value = editorValue,
                    onValueChange = { value -> editorValue = value; onContent(value.text) },
                    modifier = Modifier.fillMaxSize().padding(horizontal = 10.dp, vertical = 8.dp),
                    textStyle = TextStyle(
                        color = Color(0xFFD8E4F6), fontFamily = FontFamily.Monospace,
                        fontSize = 11.sp, lineHeight = 16.sp,
                    ),
                    cursorBrush = Brush.verticalGradient(listOf(Cyan, Violet)),
                    visualTransformation = if (applySyntaxHighlighting && syntaxReady) syntaxTransformation else VisualTransformation.None,
                    decorationBox = { inner ->
                        Box {
                            if (editorValue.text.isEmpty()) Text(
                                "// Select an AS3 source file…", color = Muted,
                                fontFamily = FontFamily.Monospace, fontSize = 11.sp,
                            )
                            inner()
                        }
                    },
                )
            }
        }
    }
}


@Composable
private fun CompactCaseToggle(checked: Boolean, onClick: () -> Unit) {
    Box(
        Modifier.height(22.dp).clip(RoundedCornerShape(7.dp))
            .background(if (checked) Color(0xFF3B315F) else Panel2)
            .clickable(onClick = onClick)
            .padding(horizontal = 7.dp),
        contentAlignment = Alignment.Center,
    ) {
        Text("Aa case", color = if (checked) Color(0xFFD7AEFF) else Muted, fontSize = 8.sp,
            fontWeight = if (checked) FontWeight.Bold else FontWeight.Normal)
    }
}

@Composable
private fun CompactToolbarButton(label: String, onClick: () -> Unit) {
    Box(
        Modifier.height(27.dp).clip(RoundedCornerShape(7.dp))
            .background(Panel2).clickable(onClick = onClick)
            .padding(horizontal = 7.dp),
        contentAlignment = Alignment.Center,
    ) { Text(label, color = Cyan, fontSize = 8.sp, fontWeight = FontWeight.SemiBold) }
}

@Composable
private fun SyntaxLegendDot(color: Color, label: String) {
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(3.dp)) {
        Box(Modifier.size(5.dp).clip(CircleShape).background(color))
        Text(label, color = Muted, fontSize = 7.sp)
    }
}

@Composable
private fun CompactEditorArrow(label: String, enabled: Boolean, onClick: () -> Unit) {
    Box(
        Modifier.size(28.dp).clip(RoundedCornerShape(7.dp))
            .background(if (enabled) Panel2 else Panel)
            .clickable(enabled = enabled, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) { Text(label, color = if (enabled) Cyan else Muted, fontSize = 16.sp, fontWeight = FontWeight.Bold) }
}

@Composable
private fun CompactInput(
    value: String,
    onValueChange: (String) -> Unit,
    placeholder: String,
    modifier: Modifier = Modifier,
    leadingIcon: androidx.compose.ui.graphics.vector.ImageVector? = null,
    height: androidx.compose.ui.unit.Dp = 30.dp,
) {
    Row(
        modifier.height(height)
            .clip(RoundedCornerShape(10.dp))
            .background(Color(0xFF101A2C))
            .border(1.dp, Color(0xFF2D3A54), RoundedCornerShape(10.dp))
            .padding(horizontal = 7.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(5.dp),
    ) {
        if (leadingIcon != null) Icon(leadingIcon, null, tint = Cyan, modifier = Modifier.size(15.dp))
        Box(Modifier.weight(1f), contentAlignment = Alignment.CenterStart) {
            if (value.isEmpty()) Text(placeholder, color = Muted, fontSize = 10.sp, maxLines = 1)
            BasicTextField(
                value = value, onValueChange = onValueChange, singleLine = true,
                modifier = Modifier.fillMaxWidth(),
                textStyle = TextStyle(color = Color(0xFFE5ECF8), fontSize = 10.sp, fontFamily = FontFamily.Default),
                cursorBrush = Brush.verticalGradient(listOf(Cyan, Violet)),
            )
        }
    }
}

/** AS3-aware lexer for editor spans. It preserves a strict 1:1 offset mapping. */
private class As3SyntaxVisualTransformation : VisualTransformation {
    // Keep only one immutable highlighted snapshot. Preparation happens on Dispatchers.Default;
    // the UI thread only reads the already-built result.
    @Volatile private var cachedSource: String? = null
    @Volatile private var cachedResult: TransformedText? = null

    fun cache(source: String, result: TransformedText) {
        cachedResult = result
        cachedSource = source
    }

    fun prepare(source: String): TransformedText {
        if (source === cachedSource || source == cachedSource) {
            val existing = cachedResult
            if (existing != null) return existing
        }
        return createHighlightedText(source)
    }

    override fun filter(text: AnnotatedString): TransformedText {
        val source = text.text
        if (source === cachedSource || source == cachedSource) {
            val existing = cachedResult
            if (existing != null) return existing
        }
        return TransformedText(text, OffsetMapping.Identity)
    }

    private val keywords = setOf(
        "package", "import", "class", "interface", "extends", "implements", "function", "var", "const",
        "public", "private", "protected", "internal", "static", "override", "final", "dynamic", "native",
        "get", "set", "return", "if", "else", "switch", "case", "default", "for", "each", "while",
        "do", "break", "continue", "try", "catch", "finally", "throw", "new", "delete", "typeof", "is",
        "as", "in", "instanceof", "include", "use", "namespace", "with", "super", "this", "void",
        "arguments", "rest", "param", "prototype", "override", "CONFIG",
    )
    private val types = setOf(
        "String", "Boolean", "int", "uint", "Number", "Object", "Array", "Vector", "XML", "XMLList",
        "Date", "Class", "RegExp", "Function", "ByteArray", "Error", "Namespace", "QName", "Dictionary",
        "MovieClip", "Sprite", "DisplayObject", "Event", "MouseEvent", "KeyboardEvent",
    )
    private val constants = setOf("true", "false", "null", "undefined", "NaN", "Infinity")
    private val metadata = setOf(
        "Bindable", "Embed", "Event", "DefaultProperty", "ArrayElementType", "RemoteClass", "Transient",
        "Inspectable", "SkinPart", "PostConstruct", "PreDestroy", "Inject", "Resource", "SWF",
    )

    private fun createHighlightedText(source: String): TransformedText {
        val result = buildAnnotatedString {
            var i = 0
            var inMetadata = false
            var expectedIdentifier = ""

            fun appendStyled(end: Int, color: Color, bold: Boolean = false) {
                if (end <= i) return
                pushStyle(SpanStyle(color = color, fontWeight = if (bold) FontWeight.Bold else FontWeight.Normal))
                append(source.substring(i, end))
                pop()
                i = end
            }
            fun isIdentifierStart(c: Char) = c == '_' || c == '$' || c.isLetter()
            fun isIdentifierPart(c: Char) = isIdentifierStart(c) || c.isDigit()
            fun startsMetadataAnnotation(offset: Int): Boolean {
                var cursor = offset + 1
                while (cursor < source.length && source[cursor].isWhitespace()) cursor++
                if (cursor >= source.length || !isIdentifierStart(source[cursor])) return false
                val start = cursor++
                while (cursor < source.length && isIdentifierPart(source[cursor])) cursor++
                return source.substring(start, cursor) in metadata
            }

            while (i < source.length) {
                val start = i
                val c = source[i]
                if (c == '/' && source.getOrNull(i + 1) == '/') {
                    var end = i + 2
                    while (end < source.length && source[end] != '\n') end++
                    appendStyled(end, Color(0xFF86A2BC))
                } else if (c == '/' && source.getOrNull(i + 1) == '*') {
                    var end = i + 2
                    while (end + 1 < source.length && !(source[end] == '*' && source[end + 1] == '/')) end++
                    end = if (end + 1 < source.length) end + 2 else source.length
                    appendStyled(end, Color(0xFF86A2BC))
                } else if (c == '\'' || c == '"') {
                    val quote = c
                    var end = i + 1
                    var escaped = false
                    while (end < source.length) {
                        val current = source[end++]
                        if (escaped) escaped = false
                        else if (current == '\\') escaped = true
                        else if (current == quote) break
                    }
                    appendStyled(end, Color(0xFFC8F28B))
                } else if (c.isDigit()) {
                    var end = i + 1
                    while (end < source.length) {
                        val current = source[end]
                        if (current.isLetterOrDigit() || current == '.' || current == '_') end++ else break
                    }
                    appendStyled(end, Color(0xFFFFC66D))
                } else if (isIdentifierStart(c)) {
                    var end = i + 1
                    while (end < source.length && isIdentifierPart(source[end])) end++
                    val token = source.substring(i, end)
                    var lookahead = end
                    while (lookahead < source.length && source[lookahead].isWhitespace()) lookahead++
                    val next = source.getOrNull(lookahead)
                    val color = when {
                        inMetadata || token in metadata -> Color(0xFFFFD27A)
                        expectedIdentifier == "type" -> Color(0xFF75E6F3)
                        expectedIdentifier == "function" -> Color(0xFF8CCBFF)
                        token in keywords -> Color(0xFFD7AEFF)
                        token in types -> Color(0xFF75E6F3)
                        token in constants -> Color(0xFFFF9BC9)
                        next == '(' -> Color(0xFF8CCBFF)
                        else -> Color(0xFFDDE8F7)
                    }
                    appendStyled(end, color, token in keywords || expectedIdentifier.isNotBlank())
                    expectedIdentifier = when (token) {
                        "class", "interface", "extends", "implements", "new", "is", "as", "catch" -> "type"
                        "function" -> "function"
                        else -> ""
                    }
                } else {
                    append(source[start])
                    i++
                    when (c) {
                        '[' -> inMetadata = startsMetadataAnnotation(start)
                        ']' -> inMetadata = false
                        ':' -> expectedIdentifier = "type"
                        else -> if (!c.isWhitespace()) {
                            if (c != '<' && c != ',' && c != '.') expectedIdentifier = ""
                        }
                    }
                }
            }
        }
        return TransformedText(result, OffsetMapping.Identity)
    }
}

@Composable
private fun BuildPanel(
    projectName: String,
    dirty: Boolean,
    busy: Boolean,
    playerGlobalReady: Boolean,
    playerGlobalInfo: String,
    onSettings: () -> Unit,
    onBuild: () -> Unit,
    onTree: () -> Unit,
) {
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
        if (!playerGlobalReady) {
            Surface(color = Color(0xFF3D2D1D), shape = RoundedCornerShape(12.dp)) {
                Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(7.dp)) {
                    Text("AS3 compiler library required", color = Color(0xFFFFD59A), fontSize = 11.sp, fontWeight = FontWeight.Bold)
                    Text(playerGlobalInfo, color = Color(0xFFFFDAB0), fontSize = 9.sp, lineHeight = 13.sp)
                    OutlinedButton(onClick = onSettings, modifier = Modifier.height(30.dp),
                        contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 9.dp, vertical = 0.dp)) {
                        Text("Open Engine Settings", fontSize = 9.sp)
                    }
                }
            }
        }
        Button(
            onClick = onBuild,
            enabled = !busy && !dirty && projectName.isNotBlank() && playerGlobalReady,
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
