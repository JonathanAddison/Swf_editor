package dev.flashforge.app

import android.content.Context
import android.net.Uri
import android.os.Bundle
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
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.weight
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Code
import androidx.compose.material.icons.filled.Cloud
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
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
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
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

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
        setContent { FlashForgeApp() }
    }
}

private enum class WorkspaceTab(val label: String) { TREE("Tree"), SEARCH("Search"), EDITOR("Editor"), BUILD("Build") }

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun FlashForgeApp() {
    val context = LocalContext.current
    val prefs = remember { context.getSharedPreferences("flashforge", Context.MODE_PRIVATE) }
    val scope = rememberCoroutineScope()

    var baseUrl by remember { mutableStateOf(prefs.getString("base_url", "") ?: "") }
    var apiKey by remember { mutableStateOf(prefs.getString("api_key", "") ?: "") }
    var showSettings by remember { mutableStateOf(false) }
    var projectId by remember { mutableStateOf("") }
    var projectName by remember { mutableStateOf("") }
    var rootNode by remember { mutableStateOf<TreeNode?>(null) }
    var activeTab by remember { mutableStateOf(WorkspaceTab.TREE) }
    var busy by remember { mutableStateOf(false) }
    var status by remember { mutableStateOf("Connect an FFDec engine to begin") }
    var error by remember { mutableStateOf("") }
    var selectedPath by remember { mutableStateOf("") }
    var editorText by remember { mutableStateOf("") }
    var dirty by remember { mutableStateOf(false) }
    var searchQuery by remember { mutableStateOf("") }
    var resultFilter by remember { mutableStateOf("") }
    var replacement by remember { mutableStateOf("") }
    var caseSensitive by remember { mutableStateOf(false) }
    var searchResults by remember { mutableStateOf(emptyList<SearchHit>()) }
    var searchFilesCount by remember { mutableStateOf(0) }
    var searchMatchesCount by remember { mutableStateOf(0) }
    var pendingSwf by remember { mutableStateOf<ByteArray?>(null) }

    fun client(): ApiClient {
        require(baseUrl.startsWith("https://")) { "Use a secure HTTPS engine URL" }
        require(apiKey.length >= 20) { "Set the engine API key in Settings" }
        return ApiClient(baseUrl, apiKey)
    }

    fun reportFailure(t: Throwable) {
        error = t.message ?: "Unknown error"
        status = "Action failed"
    }

    val openSwf = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri: Uri? ->
        if (uri != null) {
            scope.launch {
                busy = true
                error = ""
                status = "Uploading SWF and decompiling ActionScript…"
                try {
                    val bytes = withContext(Dispatchers.IO) {
                        context.contentResolver.openInputStream(uri)?.use { it.readBytes() }
                            ?: throw IllegalStateException("Unable to read selected file")
                    }
                    val name = displayName(context, uri)
                    val result = withContext(Dispatchers.IO) { client().uploadSwf(name, bytes) }
                    projectId = result.getString("project_id")
                    projectName = result.optString("name", name)
                    rootNode = withContext(Dispatchers.IO) { client().loadTree(projectId) }
                    selectedPath = ""
                    editorText = ""
                    dirty = false
                    searchResults = emptyList()
                    activeTab = WorkspaceTab.TREE
                    status = "${result.optInt("script_files")} ActionScript files indexed"
                } catch (t: Throwable) { reportFailure(t) }
                finally { busy = false }
            }
        }
    }

    val saveSwf = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/x-shockwave-flash")) { uri: Uri? ->
        val bytes = pendingSwf
        if (uri != null && bytes != null) {
            scope.launch {
                try {
                    withContext(Dispatchers.IO) {
                        context.contentResolver.openOutputStream(uri)?.use { it.write(bytes) }
                            ?: throw IllegalStateException("Unable to write output file")
                    }
                    status = "Rebuilt SWF saved successfully"
                } catch (t: Throwable) { reportFailure(t) }
            }
        }
        pendingSwf = null
    }

    fun openSource(path: String) {
        if (dirty) {
            error = "Save or discard the current editor changes before opening another file."
            return
        }
        scope.launch {
            busy = true
            try {
                editorText = withContext(Dispatchers.IO) { client().readFile(projectId, path) }
                selectedPath = path
                dirty = false
                activeTab = WorkspaceTab.EDITOR
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun saveCurrentFile() {
        if (projectId.isBlank() || selectedPath.isBlank()) return
        scope.launch {
            busy = true
            try {
                withContext(Dispatchers.IO) { client().saveFile(projectId, selectedPath, editorText) }
                dirty = false
                status = "Saved ${selectedPath.substringAfterLast('/')}"
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun runSearch() {
        if (searchQuery.isBlank() || projectId.isBlank()) return
        scope.launch {
            busy = true
            try {
                val result = withContext(Dispatchers.IO) { client().search(projectId, searchQuery, caseSensitive) }
                searchResults = result.results
                searchFilesCount = result.files
                searchMatchesCount = result.totalMatches
                resultFilter = ""
                status = "${result.totalMatches} matches across ${result.files} files"
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun replaceSearchResults() {
        if (dirty) {
            error = "Save the open AS3 file before running Replace All."
            return
        }
        val visiblePaths = searchResults.filter {
            resultFilter.isBlank() || it.path.contains(resultFilter, true) || it.previews.any { p -> p.text.contains(resultFilter, true) }
        }.map { it.path }
        if (visiblePaths.isEmpty() || searchQuery.isBlank()) return
        scope.launch {
            busy = true
            try {
                val result = withContext(Dispatchers.IO) {
                    client().replaceInResults(projectId, searchQuery, replacement, visiblePaths, caseSensitive)
                }
                status = "Replaced ${result.optInt("replacements")} occurrence(s) in ${result.optInt("changed_files")} file(s)"
                val refreshed = withContext(Dispatchers.IO) { client().loadTree(projectId) }
                rootNode = refreshed
                if (selectedPath in visiblePaths && selectedPath.isNotBlank()) {
                    editorText = withContext(Dispatchers.IO) { client().readFile(projectId, selectedPath) }
                }
                runSearch()
            } catch (t: Throwable) { reportFailure(t) }
            finally { busy = false }
        }
    }

    fun buildProject() {
        if (dirty) {
            error = "Save the open AS3 file before rebuilding the SWF."
            return
        }
        scope.launch {
            busy = true
            status = "FFDec is recompiling scripts into a new SWF…"
            try {
                pendingSwf = withContext(Dispatchers.IO) { client().buildSwf(projectId) }
                status = "Build complete · ${pendingSwf?.size?.div(1024)} KB ready to export"
                saveSwf.launch("${projectName.substringBeforeLast('.', projectName)}_rebuilt.swf")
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
                            selected = activeTab == tab,
                            onClick = { activeTab = tab },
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
                        Text("AS3 WORKBENCH  /  FFDEC ENGINE", color = Muted, fontSize = 9.sp, letterSpacing = 1.2.sp)
                    }
                    Surface(shape = CircleShape, color = if (baseUrl.startsWith("https://") && apiKey.length >= 20) Color(0xFF173D3A) else Panel2) {
                        Row(Modifier.padding(horizontal = 10.dp, vertical = 7.dp), verticalAlignment = Alignment.CenterVertically) {
                            Box(Modifier.size(7.dp).clip(CircleShape).background(if (baseUrl.startsWith("https://") && apiKey.length >= 20) Mint else Muted))
                            Spacer(Modifier.width(6.dp))
                            Text(if (baseUrl.startsWith("https://") && apiKey.length >= 20) "CONFIGURED" else "OFFLINE", fontSize = 9.sp, color = Muted, fontWeight = FontWeight.Bold)
                        }
                    }
                    IconButton(onClick = { showSettings = true }) { Icon(Icons.Filled.Settings, "Engine settings", tint = Muted) }
                }

                ProjectBanner(
                    projectName = projectName,
                    status = status,
                    hasProject = projectId.isNotBlank(),
                    onOpen = { openSwf.launch(arrayOf("*/*")) },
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
                        onOpen = { openSwf.launch(arrayOf("*/*")) },
                        onSettings = { showSettings = true },
                    )
                } else {
                    when (activeTab) {
                        WorkspaceTab.TREE -> TreePanel(rootNode, selectedPath, ::openSource)
                        WorkspaceTab.SEARCH -> SearchPanel(
                            query = searchQuery,
                            onQuery = { searchQuery = it },
                            resultFilter = resultFilter,
                            onResultFilter = { resultFilter = it },
                            replacement = replacement,
                            onReplacement = { replacement = it },
                            caseSensitive = caseSensitive,
                            onCaseSensitive = { caseSensitive = it },
                            hits = searchResults,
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
                            onContent = { editorText = it; dirty = true },
                            onSave = ::saveCurrentFile,
                        )
                        WorkspaceTab.BUILD -> BuildPanel(
                            projectName = projectName,
                            dirty = dirty,
                            busy = busy,
                            onBuild = ::buildProject,
                            onTree = { activeTab = WorkspaceTab.TREE },
                        )
                    }
                }
            }
            if (busy) {
                Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.18f)), contentAlignment = Alignment.Center) {
                    Surface(color = Panel2, shape = RoundedCornerShape(20.dp), shadowElevation = 14.dp) {
                        Row(Modifier.padding(horizontal = 22.dp, vertical = 16.dp), verticalAlignment = Alignment.CenterVertically) {
                            CircularProgressIndicator(Modifier.size(22.dp), strokeWidth = 2.dp, color = Cyan)
                            Spacer(Modifier.width(12.dp))
                            Text("Processing…", fontWeight = FontWeight.SemiBold)
                        }
                    }
                }
            }
        }

        if (showSettings) {
            AlertDialog(
                onDismissRequest = { showSettings = false },
                containerColor = Panel,
                title = { Text("FFDec Engine", fontWeight = FontWeight.Bold) },
                text = {
                    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        Text("The APK is the editor. FFDec runs on your private engine host.", color = Muted, fontSize = 12.sp)
                        OutlinedTextField(
                            value = baseUrl,
                            onValueChange = { baseUrl = it },
                            label = { Text("Engine HTTPS URL") },
                            placeholder = { Text("https://flashforge.example.com") },
                            singleLine = true,
                            modifier = Modifier.fillMaxWidth(),
                        )
                        OutlinedTextField(
                            value = apiKey,
                            onValueChange = { apiKey = it },
                            label = { Text("API key") },
                            visualTransformation = PasswordVisualTransformation(),
                            singleLine = true,
                            modifier = Modifier.fillMaxWidth(),
                        )
                    }
                },
                confirmButton = {
                    Button(onClick = {
                        prefs.edit().putString("base_url", baseUrl.trim()).putString("api_key", apiKey).apply()
                        showSettings = false
                        status = "Engine connection settings saved"
                    }) { Text("Save settings") }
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
            Icon(Icons.Filled.Tune, null, modifier = Modifier.size(17.dp)); Spacer(Modifier.width(8.dp)); Text("Configure FFDec engine")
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
    onResultFilter: (String) -> Unit,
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
    val visible = hits.filter {
        resultFilter.isBlank() || it.path.contains(resultFilter, true) || it.previews.any { p -> p.text.contains(resultFilter, true) }
    }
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
            if (hits.isNotEmpty()) Text("$matchesCount hits · $filesCount files", color = Cyan, fontSize = 10.sp, fontWeight = FontWeight.Bold)
        }
        AnimatedVisibility(visible = hits.isNotEmpty()) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(
                    value = resultFilter, onValueChange = onResultFilter,
                    modifier = Modifier.fillMaxWidth(), singleLine = true,
                    label = { Text("Search within results") },
                    leadingIcon = { Icon(Icons.Filled.Tune, null, tint = Violet) },
                )
                Text("REPLACE IN VISIBLE RESULTS", color = Muted, fontSize = 9.sp, letterSpacing = 1.2.sp, fontWeight = FontWeight.Bold)
                Row(verticalAlignment = Alignment.CenterVertically) {
                    OutlinedTextField(value = replacement, onValueChange = onReplacement, modifier = Modifier.weight(1f), singleLine = true, label = { Text("Replace with") })
                    Spacer(Modifier.width(8.dp))
                    Button(onClick = onReplace, enabled = visible.isNotEmpty(), shape = RoundedCornerShape(12.dp), colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF9A5574))) {
                        Text("Replace all", fontSize = 11.sp)
                    }
                }
                Text("${visible.size} result file(s) shown · replacement runs only in these files", color = Muted, fontSize = 10.sp)
            }
        }
        if (hits.isEmpty()) {
            EmptyState("Search results will appear here", "Try a class name, method, string or API identifier.")
        } else if (visible.isEmpty()) {
            EmptyState("No result matches this filter")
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
private fun EditorPanel(path: String, content: String, dirty: Boolean, onContent: (String) -> Unit, onSave: () -> Unit) {
    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(10.dp)) {
        SectionHeading("SOURCE EDITOR", "${path.substringAfterLast('/').ifBlank { "No file selected" }}${if (dirty) "  •  unsaved" else ""}")
        if (path.isBlank()) {
            EmptyState("Choose a class from the Tree or Search tab")
        } else {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(path, Modifier.weight(1f), color = Muted, fontSize = 10.sp, maxLines = 1)
                Button(onClick = onSave, enabled = dirty, shape = RoundedCornerShape(11.dp)) {
                    Icon(Icons.Filled.Save, null, modifier = Modifier.size(16.dp)); Spacer(Modifier.width(5.dp)); Text("Save", fontSize = 11.sp)
                }
            }
            Surface(Modifier.weight(1f).fillMaxWidth(), color = Color(0xFF070F1D), shape = RoundedCornerShape(16.dp), border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF2D3A54))) {
                BasicTextField(
                    value = content,
                    onValueChange = onContent,
                    modifier = Modifier.fillMaxSize().padding(14.dp),
                    textStyle = TextStyle(color = Color(0xFFD8E4F6), fontFamily = FontFamily.Monospace, fontSize = 12.sp, lineHeight = 18.sp),
                    cursorBrush = Brush.verticalGradient(listOf(Cyan, Violet)),
                    decorationBox = { inner ->
                        Box {
                            if (content.isEmpty()) Text("// Select an AS3 source file…", color = Muted, fontFamily = FontFamily.Monospace, fontSize = 12.sp)
                            inner()
                        }
                    },
                )
            }
            Text("UTF-8 · AS3 source · Save before rebuilding", color = Muted, fontSize = 9.sp)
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
                MetaRow("IMPORT MODE", "FFDec -importScript")
                HorizontalDivider(color = Color(0xFF293752))
                MetaRow("OUTPUT", "flashforge_rebuilt.swf")
                HorizontalDivider(color = Color(0xFF293752))
                MetaRow("EDITOR STATUS", if (dirty) "Unsaved changes" else "Ready")
            }
        }
        if (dirty) {
            Surface(color = Color(0xFF4A3420), shape = RoundedCornerShape(12.dp)) {
                Text("Save your open AS3 source before building.", Modifier.padding(12.dp), color = Color(0xFFFFD59A), fontSize = 11.sp)
            }
        }
        Button(
            onClick = onBuild,
            enabled = !busy && !dirty,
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
        Icon(Icons.Filled.Cloud, null, tint = Color(0xFF51617E), modifier = Modifier.size(30.dp))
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
