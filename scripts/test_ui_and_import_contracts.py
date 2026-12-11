import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
MAIN = ROOT / "app/src/main/java/dev/flashforge/app/MainActivity.kt"
ENGINE = ROOT / "app/src/main/java/dev/flashforge/app/LocalFfdecEngine.kt"
MODELS = ROOT / "app/src/main/java/dev/flashforge/app/Models.kt"
OPS = ROOT / "app/src/main/java/dev/flashforge/app/As3TextOps.kt"
SYNTAX = ROOT / "app/src/main/java/dev/flashforge/app/As3Syntax.kt"
COMPAT = ROOT / "tools/ffdec-android-patcher/src/dev/flashforge/compat/AndroidClassCompat.java"
PATCHER = ROOT / "tools/ffdec-android-patcher/src/dev/flashforge/patcher/PatchFfdecJar.java"
WORKFLOW = ROOT / ".github/workflows/android.yml"


class WorkspaceUiContractsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.main = MAIN.read_text(encoding="utf-8")
        cls.models = MODELS.read_text(encoding="utf-8")
        cls.syntax = SYNTAX.read_text(encoding="utf-8")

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
        self.assertIn("visibleTreeRows(listOf(root), expandedPaths)", self.main)

    def test_search_results_are_hierarchical_and_openable(self):
        self.assertIn("buildSearchTree(hits)", self.main)
        self.assertIn("visibleSearchTreeRows(resultTree, expandedPaths)", self.main)
        self.assertIn("hit?.let { onOpen(it.path) }", self.main)
        self.assertIn('Text(if (expanded) "▾" else "›"', self.main)
        self.assertIn("onOpenLine(hit.path, preview.line)", self.main)
        self.assertIn("expandedSearchPaths = searchDirectoryPaths(result.results)", self.main)
        self.assertIn("fun visibleSearchTreeRows", self.models)

    def test_tree_and_search_expansion_survive_tab_switches(self):
        self.assertIn("val searchListState = rememberLazyListState()", self.main)
        self.assertIn('expanded_search_paths_$projectId', self.main)
        self.assertIn('putStringSet("expanded_search_paths_$projectId"', self.main)

    def test_editor_highlighting_is_background_and_cached(self):
        self.assertIn('"package", "import", "class", "interface"', self.syntax)
        self.assertIn("startsMetadataAnnotation(source, start)", self.syntax)
        self.assertIn("MAX_HIGHLIGHT_CHARS", self.syntax)
        self.assertIn("As3SyntaxLexer.analyze(text)", self.main)
        self.assertIn("Dispatchers.Default", self.main)
        self.assertIn("visualTransformation = syntaxTransformation", self.main)
        self.assertIn("cache by mutableStateOf", self.main)
        self.assertIn('Text("AS3", color = Cyan', self.main)
        self.assertIn("Color(0xFFC8F28B)", self.main)
        self.assertNotIn("content.lines().size", self.main)

    def test_search_preview_is_visible_and_tappable_for_file_hits(self):
        self.assertIn("hit.previews.forEach { preview ->", self.main)
        self.assertIn(".clickable { onOpenLine(hit.path, preview.line) }", self.main)
        self.assertIn("more match(es) in this file", self.main)


class SearchFilterSemanticsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.engine = ENGINE.read_text(encoding="utf-8")
        cls.ops = OPS.read_text(encoding="utf-8")
        cls.main = MAIN.read_text(encoding="utf-8")

    def test_filter_narrows_the_executed_query_line_by_line(self):
        self.assertIn("originalQuery: String", self.engine)
        self.assertIn("As3TextOps.filterResultLines(text, path, originalQuery, query, caseSensitive)", self.engine)
        self.assertIn("fun filterResultLines(", self.ops)
        self.assertIn("fun lineStarts(", self.ops)
        self.assertIn("fun countMatchesIn(", self.ops)
        self.assertIn("localEngine.searchWithinResults(projectId, filterSnapshot, paths, executedCaseSnapshot, executedQuerySnapshot)", self.main)

    def test_replace_all_honors_the_applied_filter(self):
        self.assertIn("filter: String? = null", self.engine)
        self.assertIn("As3TextOps.replaceAllFiltered(original, path, query, filter, replacement, caseSensitive)", self.engine)
        self.assertIn("fun replaceAllFiltered(", self.ops)
        self.assertIn("appliedResultFilter.ifBlank { null }", self.main)
        self.assertIn("check(replaced == kept.count)", self.ops)

    def test_search_is_single_pass_without_global_split(self):
        start = self.engine.index("private fun searchPaths(")
        end = self.engine.index("private fun buildPreviews(", start)
        body = self.engine[start:end]
        self.assertIn("As3TextOps.lineStarts(text)", body)
        self.assertIn("As3TextOps.countMatchesIn(", body)
        self.assertNotIn("text.split('\\n')", body)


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


if __name__ == "__main__":
    unittest.main(verbosity=2)
