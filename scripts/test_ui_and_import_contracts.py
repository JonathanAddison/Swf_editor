import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
MAIN = ROOT / "app/src/main/java/dev/flashforge/app/MainActivity.kt"
ENGINE = ROOT / "app/src/main/java/dev/flashforge/app/LocalFfdecEngine.kt"
MODELS = ROOT / "app/src/main/java/dev/flashforge/app/Models.kt"
OPS = ROOT / "app/src/main/java/dev/flashforge/app/As3TextOps.kt"
COMPAT = ROOT / "tools/ffdec-android-patcher/src/dev/flashforge/compat/AndroidClassCompat.java"
PATCHER = ROOT / "tools/ffdec-android-patcher/src/dev/flashforge/patcher/PatchFfdecJar.java"
WORKFLOW = ROOT / ".github/workflows/android.yml"


class WorkspaceUiContractsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.main = MAIN.read_text(encoding="utf-8")
        cls.models = MODELS.read_text(encoding="utf-8")

    def test_search_editor_inputs_are_compact_and_options_are_collapsible(self):
        self.assertIn("height: androidx.compose.ui.unit.Dp = 30.dp", self.main)
        self.assertIn("height = 29.dp", self.main)
        self.assertIn("showTools && filesCount > 0", self.main)
        self.assertIn("showReplaceTools", self.main)
        self.assertNotIn("OutlinedTextField(", self.main)
        self.assertNotIn("Checkbox(", self.main)
        self.assertIn('Text("Aa case"', self.main)

    def test_editor_returns_to_the_tab_that_opened_the_file(self):
        self.assertIn("editorReturnTabName", self.main)
        self.assertIn("editorReturnTabName = activeTabName.takeIf", self.main)
        self.assertIn("onReturn = { activeTabName = editorReturnTabName }", self.main)
        self.assertIn("returnLabel = if (editorReturnTabName == WorkspaceTab.SEARCH.name)", self.main)
        self.assertIn('CompactToolbarButton("← $returnLabel", onClick = onReturn)', self.main)
        self.assertIn('returnLabel = if (editorReturnTabName == WorkspaceTab.SEARCH.name)', self.main)

    def test_restore_does_not_swallow_compose_cancellation(self):
        restore = self.main[self.main.index("suspend fun restoreSavedProject()"):self.main.index("LaunchedEffect(Unit)")]
        self.assertIn("catch (cancelled: CancellationException)", restore)
        self.assertIn("throw cancelled", restore)

    def test_project_tree_expansion_is_persisted_per_project(self):
        self.assertIn('expanded_tree_paths_$projectId', self.main)
        self.assertIn('putStringSet("expanded_tree_paths_$projectId"', self.main)
        self.assertIn("stateSaver = StringSetSaver", self.main)
        self.assertIn("LaunchedEffect(projectId, expandedTreePaths, expandedSearchPaths)", self.main)
        self.assertIn("val treeListState = rememberLazyListState()", self.main)
        self.assertIn("visibleTreeRows(listOf(treeRoot), expandedPaths)", self.main)
        self.assertIn("LaunchedEffect(treeRoot, expandedPaths)", self.main)
        self.assertIn("withContext(Dispatchers.Default)", self.main)

    def test_search_results_are_hierarchical_and_openable(self):
        self.assertIn("buildSearchTree(hits)", self.main)
        self.assertIn("visibleSearchTreeRows(resultTree, expandedPaths)", self.main)
        self.assertIn("hit?.let { onOpen(it.path) }", self.main)
        self.assertIn('Text(if (expanded) "▾" else "›"', self.main)
        self.assertIn("hit?.let { onOpen(it.path) }", self.main)
        self.assertIn(".clickable { onOpen(hit.path) }", self.main)
        self.assertIn(".clickable { onOpen(hit.path) }", self.main)
        self.assertIn("expandedSearchPaths = searchDirectoryPaths(result.results)", self.main)
        self.assertIn("fun visibleSearchTreeRows", self.models)

    def test_tree_and_search_expansion_survive_tab_switches(self):
        self.assertIn("val searchListState = rememberLazyListState()", self.main)
        self.assertIn('expanded_search_paths_$projectId', self.main)
        self.assertIn('putStringSet("expanded_search_paths_$projectId"', self.main)

    def test_editor_uses_as3_syntax_transformation_and_legend(self):
        self.assertIn("visualTransformation = if (applySyntaxHighlighting && syntaxReady) syntaxTransformation else VisualTransformation.None", self.main)
        self.assertIn("syntaxTransformation.prepare(content)", self.main)
        self.assertIn("delay(180)", self.main)
        self.assertIn("MAX_SYNTAX_HIGHLIGHT_CHARS = 96 * 1024", self.main)
        self.assertIn("val existing = cachedResult", self.main)
        self.assertIn("private fun createHighlightedText(source: String): TransformedText", self.main)
        self.assertIn('Text("AS3", color = Cyan', self.main)
        self.assertIn('"package", "import", "class", "interface"', self.main)
        self.assertIn('Color(0xFFC8F28B)', self.main)
        self.assertIn("startsMetadataAnnotation(start)", self.main)

    def test_search_preview_is_visible_and_tappable_for_file_hits(self):
        self.assertIn("val preview = hit?.previews?.firstOrNull()", self.main)
        self.assertIn(".clickable { onOpen(hit.path) }", self.main)


class FfdecImportContractsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.engine = ENGINE.read_text(encoding="utf-8")
        cls.ops = OPS.read_text(encoding="utf-8")
        cls.compat = COMPAT.read_text(encoding="utf-8")
        cls.patcher = PATCHER.read_text(encoding="utf-8")
        cls.workflow = WORKFLOW.read_text(encoding="utf-8")
        cls.main = MAIN.read_text(encoding="utf-8")

    def test_import_uses_exact_scripts_folder_and_changed_packs(self):
        self.assertIn('File(root, "scripts").canonicalFile', self.engine)
        self.assertIn("importScripts(swf, packs, exportRoot, changedPaths)", self.engine)
        self.assertIn("selected += pack", self.engine)
        self.assertIn("matchedFiles=${wanted.size}", self.engine)

    def test_import_listener_errors_are_fatal(self):
        self.assertIn("ScriptImporterProgressListener", self.engine)
        self.assertIn("scriptImported", self.engine)
        self.assertIn("scriptImportError", self.engine)
        self.assertIn("listenerErrors=$failed", self.engine)
        self.assertIn("severeLogs=${severeLogCount.get()}", self.engine)
        self.assertIn("severeLogCount.get() != 0", self.engine)
        self.assertIn("failed != 0", self.engine)

    def test_rebuilt_scripts_are_semantically_verified(self):
        self.assertIn("verifyImportedScripts(rebuiltSwf, rebuiltPacks, project, changedPaths)", self.engine)
        self.assertIn("As3TextOps.semanticFingerprint(originalEdited)", self.engine)
        self.assertIn("As3TextOps.semanticFingerprint(rebuiltSource)", self.engine)
        self.assertIn("fun semanticFingerprint(source: String)", self.ops)

    def test_replacer_factory_prefers_embedded_ffdec(self):
        factory = self.engine[self.engine.index("private fun createAs3Replacer()"):self.engine.index("private fun markSwfModified")]
        self.assertIn('it.name == "createFFDec"', factory)
        self.assertIn('it.name == "createByConfig"', factory)
        self.assertIn("getPlayerSWC", factory)
        self.assertIn('invokeNoArgs(value, "isAvailable")', factory)

    def test_playerglobal_is_validated_configured_and_installed_offline(self):
        self.assertIn("validatePlayerGlobalSwc", self.engine)
        self.assertIn('zip.getEntry("library.swf")', self.engine)
        self.assertIn('zip.getEntry("catalog.xml")', self.engine)
        self.assertIn('"playerLibLocation"', self.engine)
        self.assertIn("installPlayerGlobal(uri)", self.main)
        self.assertIn("playerGlobalReady", self.main)

    def test_importer_diagnostics_include_ffdec_package_logs(self):
        self.assertIn('Logger.getLogger("com.jpexs")', self.engine)
        self.assertIn("record.thrown.printStackTrace", self.engine)
        self.assertIn("FFDEC_IMPORT_LOG", self.engine)

    def test_android_protection_domain_bridge_is_restrictive(self):
        self.assertIn("AndroidClassCompat", self.compat)
        self.assertIn("owner.getProtectionDomain()", self.compat)
        self.assertIn("original.getCodeSource() != null", self.compat)
        self.assertIn("safePermissions.setReadOnly()", self.compat)
        self.assertIn("INVOKESTATIC", self.patcher)
        self.assertIn("visitInvokeDynamicInsn", self.patcher)
        self.assertIn("patchConstant", self.patcher)
        self.assertIn("Class::getProtectionDomain", self.workflow)
        self.assertIn("readMethodReference", self.workflow)
        self.assertIn('test "${rewritten_count:-0}" -ge 2', self.workflow)
        self.assertIn("ScriptImporterProgressListener.class", self.workflow)
        self.assertIn("No Class.getProtectionDomain() call sites were found", self.patcher)

    def test_workflow_patches_ffdec_and_tests_the_bridge(self):
        self.assertIn("Patch FFDec ProtectionDomain lookup for Android ART", self.workflow)
        self.assertIn("dev.flashforge.patcher.PatchFfdecJar", self.workflow)
        self.assertIn("test_ui_and_import_contracts", self.workflow)


class PerformanceRegressionContractsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.main = MAIN.read_text(encoding="utf-8")
        cls.engine = ENGINE.read_text(encoding="utf-8")
        cls.ops = OPS.read_text(encoding="utf-8")

    def test_editor_text_isolated_from_root_workspace_composition(self):
        self.assertIn("val editorTextState = remember { EditorTextState() }", self.main)
        self.assertIn("textState = editorTextState", self.main)
        self.assertIn("private fun DraftAutosaver(", self.main)
        self.assertNotIn("LaunchedEffect(projectId, selectedPath, editorText, dirty)", self.main)

    def test_search_and_find_inputs_do_not_invalidate_workspace_root(self):
        self.assertIn("val editorFindQueryState = rememberSaveable(saver = EditorTextState.Saver) { EditorTextState() }", self.main)
        self.assertIn("val searchQueryState = rememberSaveable(saver = EditorTextState.Saver) { EditorTextState() }", self.main)
        self.assertIn("val resultFilterState = rememberSaveable(saver = EditorTextState.Saver) { EditorTextState() }", self.main)
        self.assertIn("queryState = searchQueryState", self.main)
        self.assertNotIn("var searchQuery by rememberSaveable", self.main)
        self.assertNotIn("var editorFindQuery by rememberSaveable", self.main)

    def test_editor_find_and_line_count_scans_are_debounced_off_main(self):
        self.assertIn("delay(120)", self.main)
        self.assertIn("withContext(Dispatchers.Default)", self.main)
        self.assertIn("As3TextOps.findMatchStarts(content, findQuery, editorCaseSensitive)", self.main)
        self.assertIn("countSourceLines(content)", self.main)

    def test_editor_uses_primitive_match_offsets_and_allocation_free_replace(self):
        self.assertIn("As3TextOps.findMatchStarts(content, findQuery, editorCaseSensitive)", self.main)
        self.assertIn("As3TextOps.replaceAllFromOffsets(content, matchStarts, findQuery.length, replacement)", self.main)
        self.assertIn("fun findMatchStarts(", self.ops)
        self.assertIn("fun replaceAllFromOffsets(", self.ops)

    def test_large_editor_files_disable_expensive_syntax_highlighting(self):
        self.assertIn("MAX_SYNTAX_HIGHLIGHT_CHARS = 96 * 1024", self.main)
        self.assertIn("content.length <= MAX_SYNTAX_HIGHLIGHT_CHARS", self.main)
        self.assertIn("cachedResult: TransformedText? = null", self.main)
        self.assertIn("syntaxTransformation.prepare(content)", self.main)
        self.assertIn("delay(180)", self.main)
        self.assertIn("withContext(Dispatchers.Default)", self.main)
        self.assertIn("visualTransformation = if (applySyntaxHighlighting && syntaxReady)", self.main)

    def test_large_tree_projection_runs_off_main(self):
        tree_panel = self.main[self.main.index("private fun TreePanel("):self.main.index("private fun ProjectTreeRow(")]
        search_panel = self.main[self.main.index("private fun SearchPanel("):self.main.index("private fun SearchTreeItem(")]
        self.assertIn("LaunchedEffect(treeRoot, expandedPaths)", tree_panel)
        self.assertIn("visibleTreeRows(listOf(treeRoot), expandedPaths)", tree_panel)
        self.assertIn("withContext(Dispatchers.Default)", tree_panel)
        self.assertIn("buildSearchTree(hits)", search_panel)
        self.assertIn("visibleSearchTreeRows(resultTree, expandedPaths)", search_panel)
        self.assertIn("withContext(Dispatchers.Default)", search_panel)

    def test_search_does_not_split_full_files_into_line_lists(self):
        search = self.engine[self.engine.index("private fun searchPaths("):self.engine.index("/** Builds bounded preview context", self.engine.index("private fun searchPaths("))]
        self.assertNotIn("text.split('\\n')", search)
        self.assertIn("collectSearchPreviews(text, query, caseSensitive)", search)
        self.assertIn("As3TextOps.countMatchesInRange", self.engine)

    def test_export_progress_and_gc_are_throttled(self):
        self.assertIn("nowNs - lastProgressAtNs >= 250_000_000L", self.engine)
        self.assertIn("global - lastGcAtClass >= 8", self.engine)

    def test_script_hashing_reuses_buffer_and_avoids_formatter_allocations(self):
        self.assertIn("ThreadLocal.withInitial { ByteArray(64 * 1024) }", self.engine)
        hash_body = self.engine[self.engine.index("private fun sha256(file: File)"):self.engine.index("private fun isSafeClassSegment(")]
        self.assertIn("val buffer = hashBuffer.get()", hash_body)
        self.assertIn("digits[value ushr 4]", hash_body)
        self.assertNotIn('"%02x".format', hash_body)

    def test_ffdec_reflection_metadata_and_argument_mapping_are_cached(self):
        self.assertIn("private val methodCache = ConcurrentHashMap<ReflectionKey, List<Method>>()", self.engine)
        self.assertIn("private val fieldCache = ConcurrentHashMap<ReflectionKey, Field>()", self.engine)
        self.assertIn("cachedPublicMethods(owner, methodName)", self.engine)
        self.assertIn("private fun mapArguments(", self.engine)
        mapping = self.engine[self.engine.index("private fun mapArguments("):self.engine.index("private fun instantiateWithDefaults(")]
        self.assertNotIn("candidates.indices.filter", mapping)
        self.assertNotIn("sortedWith", mapping)

    def test_match_count_and_replace_all_do_not_allocate_match_lists(self):
        count_body = self.ops[self.ops.index("fun countMatchesInRange("):self.ops.index("fun replaceOne(")]
        replace_body = self.ops[self.ops.index("fun replaceAllCounted("):self.ops.index("\n}", self.ops.index("fun replaceAllCounted("))]
        self.assertNotIn("findMatches(", count_body)
        self.assertNotIn("findMatches(", replace_body)



if __name__ == "__main__":
    unittest.main(verbosity=2)
