"""Source-level guards for the 1.5.5 performance work.

Each assertion protects a specific cause of the "app hangs / lags" reports, so a later edit cannot
quietly bring it back. They are intentionally structural (the Android runtime is not available in CI
unit tests); the behaviour itself was checked with differential and runtime harnesses.
"""
import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
APP = ROOT / "app/src/main/java/dev/flashforge/app"
LOGGER = APP / "DiagnosticLogger.kt"
ENGINE = APP / "LocalFfdecEngine.kt"
MAIN = APP / "MainActivity.kt"
LEXER = APP / "As3Lexer.kt"
SYNTAX = APP / "As3Syntax.kt"
OPS = APP / "As3TextOps.kt"
MANIFEST = ROOT / "app/src/main/AndroidManifest.xml"
WORKFLOW = ROOT / ".github/workflows/android.yml"


def strip_comments(source: str) -> str:
    """Drop // and /* */ comments so that documenting the old behaviour in a comment is allowed."""
    source = re.sub(r"/\*.*?\*/", "", source, flags=re.S)
    lines = []
    for line in source.splitlines():
        in_string = False
        cut = len(line)
        for index, char in enumerate(line):
            if char == '"' and (index == 0 or line[index - 1] != "\\"):
                in_string = not in_string
            elif not in_string and line.startswith("//", index):
                cut = index
                break
        lines.append(line[:cut])
    return "\n".join(lines)


def function_body(source: str, signature: str) -> str:
    """Text of a block-bodied Kotlin function: from its signature to the closing brace at the same indentation."""
    start = source.index(signature)
    line_start = source.rfind("\n", 0, start) + 1
    indent = re.match(r" *", source[line_start:]).group(0)
    closing = re.compile("\n" + re.escape(indent) + r"\}").search(source, start)
    if closing is None:
        raise AssertionError("no closing brace found for " + signature)
    return source[start:closing.end()]


class ShortMessages(unittest.TestCase):
    """Assertions that do not dump a whole source file into the failure message."""

    def has(self, needle: str, haystack: str, label: str = ""):
        if needle not in haystack:
            self.fail(f"missing {needle!r}" + (f" in {label}" if label else ""))

    def lacks(self, needle: str, haystack: str, label: str = ""):
        if needle in haystack:
            self.fail(f"unexpected {needle!r}" + (f" in {label}" if label else ""))


class DiagnosticLoggerContracts(ShortMessages):
    @classmethod
    def setUpClass(cls):
        cls.logger = strip_comments(LOGGER.read_text(encoding="utf-8"))

    def test_callers_never_fsync_or_touch_the_disk(self):
        # The old logger called fd.sync() for every line, under a global lock, on the UI thread.
        self.assertEqual(self.logger.count(".sync()"), 1, "only the crash path may fsync")
        self.has(".sync()", function_body(self.logger, "private fun writeFatal("), "writeFatal")
        self.lacks("mirrorSynchronously", self.logger)

    def test_all_file_io_runs_on_one_daemon_writer_thread(self):
        self.has('"FlashForge-Diagnostics"', self.logger)
        self.has("isDaemon = true", self.logger)
        self.has("LinkedBlockingQueue<Entry>()", self.logger)
        enqueue = function_body(self.logger, "private fun enqueueLine(")
        self.lacks("FileOutputStream", enqueue, "enqueueLine")
        self.lacks("ContentResolver", enqueue, "enqueueLine")

    def test_initialize_is_cheap_on_the_calling_thread(self):
        initialize = function_body(self.logger, "fun initialize(context: Context)")
        for forbidden in ("MediaStore", "contentResolver", "getHistoricalProcessExitReasons", "FileOutputStream", ".sync()"):
            self.lacks(forbidden, initialize, "initialize")
        self.has("enqueueTask { runInitLocked(", initialize, "initialize")

    def test_queue_is_bounded_and_the_public_mirror_is_batched(self):
        for needle in ("MAX_QUEUED_CHARS", "LOG_DROPPED", "MIRROR_INTERVAL_MS", "mirrorBuffer"):
            self.has(needle, self.logger)

    def test_date_format_is_not_rebuilt_per_line(self):
        # One shared formatter owned by the writer (plus a one-off file-name stamp); formatting a
        # line must never construct a SimpleDateFormat, which is expensive on Android.
        self.has("private val timeFormat = SimpleDateFormat(", self.logger)
        self.lacks("SimpleDateFormat(", function_body(self.logger, "private fun emitLocked("), "emitLocked")


class EditorContracts(ShortMessages):
    @classmethod
    def setUpClass(cls):
        cls.main = strip_comments(MAIN.read_text(encoding="utf-8"))
        cls.lexer = strip_comments(LEXER.read_text(encoding="utf-8"))
        cls.syntax = strip_comments(SYNTAX.read_text(encoding="utf-8"))

    def test_typing_does_not_recompose_the_workspace(self):
        root = function_body(self.main, "private fun FlashForgeApp()")
        self.lacks("var editorText", root, "FlashForgeApp")
        self.lacks("savedEditorText", root, "FlashForgeApp")
        self.has("private class EditorBuffer", self.main)
        self.has("draftSignal.collectLatest", root, "FlashForgeApp")
        self.has("val textChanged = value.text != editorValue.text", self.main)

    def test_no_per_recomposition_line_splitting_or_main_thread_search(self):
        self.lacks(".lines()", self.main)
        editor = function_body(self.main, "private fun EditorPanel(")
        self.lacks("As3TextOps.findMatches", editor, "EditorPanel")
        self.has("withContext(Dispatchers.Default) { computeFindState(", editor, "EditorPanel")
        self.has("MAX_EDITOR_MATCHES", self.main)

    def test_large_files_are_never_laid_out_as_one_text_field(self):
        for needle in ("EDITABLE_MAX_CHARS", "LargeFileViewer(", "items(count = starts.size)"):
            self.has(needle, self.main)
        self.has("SYNTAX_HIGHLIGHT_MAX_CHARS", self.syntax)

    def test_highlighter_is_cached_and_allocation_light(self):
        self.has("cachedSource", self.syntax)
        self.has("addStyle(", self.syntax)
        self.lacks("pushStyle", self.syntax)
        self.lacks("SpanStyle(color", self.syntax.split("private companion object")[0], "per-token SpanStyle")
        self.has("fun interface TokenSink", self.lexer)

    def test_progress_is_sampled_not_posted_per_class(self):
        self.lacks("Handler(", self.main)
        self.lacks("Looper", self.main)
        self.has("PROGRESS_UI_INTERVAL_MS", self.main)
        self.has("currentStage.set(stage)", self.main)

    def test_reverted_edits_do_not_leave_a_stale_draft(self):
        self.has("editorBuffer.draftOnDisk", self.main)


class EngineContracts(ShortMessages):
    @classmethod
    def setUpClass(cls):
        cls.engine = strip_comments(ENGINE.read_text(encoding="utf-8"))
        cls.ops = strip_comments(OPS.read_text(encoding="utf-8"))
        cls.main = strip_comments(MAIN.read_text(encoding="utf-8"))

    def test_single_engine_instance_per_process(self):
        self.has("fun shared(context: Context): LocalFfdecEngine", self.engine)
        self.has("LocalFfdecEngine.shared(context)", self.main)

    def test_export_does_not_force_gc_at_the_old_soft_limit(self):
        export = function_body(self.engine, "private fun exportScripts(")
        self.lacks("usedBefore >= softLimit", export, "exportScripts")
        self.has("usedBefore >= hardLimit && global - lastGcAtClass >= gcSpacing", export, "exportScripts")
        # the fallback gate still sees the live heap, not just garbage
        self.has("fallbackGcBudget", export, "exportScripts")
        self.has("if (!classOom && usedNow <", export, "exportScripts")

    def test_reflection_lookups_are_cached(self):
        self.has("methodPlans.getOrPut", self.engine)
        invoke = function_body(self.engine, "private fun invokeCompatible(")
        self.has("compatibleMethods(owner, methodName, candidates)", invoke, "invokeCompatible")
        self.lacks("owner.methods", invoke, "invokeCompatible")
        self.has("noArgMethods", self.engine)
        self.has("publicFields", self.engine)

    def test_drafts_and_usage_markers_are_not_fsynced(self):
        self.lacks(".sync()", function_body(self.engine, "fun saveDraft("), "saveDraft")
        self.lacks(".sync()", function_body(self.engine, "private fun touchProject("), "touchProject")
        self.has(".sync()", function_body(self.engine, "fun saveFile("), "saveFile (explicit saves stay durable)")

    def test_search_is_single_pass_and_tree_stats_each_entry_once(self):
        search = function_body(self.engine, "private fun searchPaths(")
        self.has("As3TextOps.searchText(", search, "searchPaths")
        self.lacks("split(", search, "searchPaths")
        self.lacks("countMatches", search, "searchPaths")
        self.has("scriptRoots(project)", search, "searchPaths")
        self.lacks("compareBy", function_body(self.engine, "private fun treeNode("), "treeNode")
        self.has("fun searchText(", self.ops)


class PackagingContracts(ShortMessages):
    def test_activity_survives_rotation_without_restarting_long_operations(self):
        manifest = MANIFEST.read_text(encoding="utf-8")
        match = re.search(r'android:configChanges="([^"]+)"', manifest)
        self.assertIsNotNone(match)
        for flag in ("orientation", "screenSize", "keyboardHidden", "uiMode", "fontScale"):
            self.has(flag, match.group(1), "configChanges")

    def test_ci_publishes_an_installable_release_apk(self):
        workflow = WORKFLOW.read_text(encoding="utf-8")
        self.has("apksigner", workflow)
        self.has("FlashForge-release-direct-ffdec-signed", workflow)
        self.has("apksigner\" verify", workflow)
        self.has("scripts.test_performance_contracts", workflow)


if __name__ == "__main__":
    unittest.main(verbosity=2)
