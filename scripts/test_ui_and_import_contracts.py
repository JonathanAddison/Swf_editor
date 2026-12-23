import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
MAIN = ROOT / "app/src/main/java/dev/flashforge/app/MainActivity.kt"
ENGINE = ROOT / "app/src/main/java/dev/flashforge/app/LocalFfdecEngine.kt"
MODELS = ROOT / "app/src/main/java/dev/flashforge/app/Models.kt"
OPS = ROOT / "app/src/main/java/dev/flashforge/app/As3TextOps.kt"
LEXER = ROOT / "app/src/main/java/dev/flashforge/app/As3Lexer.kt"
SYNTAX = ROOT / "app/src/main/java/dev/flashforge/app/As3Syntax.kt"
COMPAT = ROOT / "tools/ffdec-android-patcher/src/dev/flashforge/compat/AndroidClassCompat.java"
PATCHER = ROOT / "tools/ffdec-android-patcher/src/dev/flashforge/patcher/PatchFfdecJar.java"
WORKFLOW = ROOT / ".github/workflows/android.yml"


class WorkspaceUiContractsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.main = MAIN.read_text(encoding="utf-8")
        cls.models = MODELS.read_text(encoding="utf-8")
        cls.lexer = LEXER.read_text(encoding="utf-8")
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
        # The transformation is still applied through remember{}, but only for files small enough
        # for Compose text layout to stay responsive (see As3Syntax.SYNTAX_HIGHLIGHT_MAX_CHARS).
        self.assertIn("remember { As3SyntaxVisualTransformation() }", self.main)
        self.assertIn("visualTransformation = if (highlightActive) syntaxTransformation else VisualTransformation.None", self.main)
        self.assertIn('Text("AS3", color = Cyan', self.main)
        self.assertIn('Color(0xFFC8F28B)', self.main)  # legend dot
        self.assertIn('"package", "import", "class", "interface"', self.lexer)
        self.assertIn("startsMetadataAnnotation(start)", self.lexer)
        self.assertIn('Color(0xFFC8F28B)', self.syntax)
        self.assertIn("OffsetMapping.Identity", self.syntax)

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


if __name__ == "__main__":
    unittest.main(verbosity=2)
