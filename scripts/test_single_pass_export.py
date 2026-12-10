import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
ENGINE = ROOT / "app/src/main/java/dev/flashforge/app/LocalFfdecEngine.kt"


class SinglePassExportArchitectureTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = ENGINE.read_text(encoding="utf-8")

    def test_open_path_creates_one_export_session(self):
        self.assertIn("val exportSession = createExportSession(source)", self.source)
        self.assertIn("exportScripts(exportDir, exportSession, onProgress)", self.source)

    def test_export_loop_does_not_reparse_swf(self):
        start = self.source.index("private fun exportScripts(")
        end = self.source.index("private fun createScriptExportSettings", start)
        body = self.source[start:end]
        self.assertNotIn("loadSwf(", body)
        self.assertNotIn("createExportSession(", body)
        self.assertIn('strategy=single-model-sequential', body)

    def test_export_reuses_single_abc_index(self):
        start = self.source.index("private fun exportScripts(")
        end = self.source.index("private fun createScriptExportSettings", start)
        body = self.source[start:end]
        self.assertIn("session.abcIndex", body)
        self.assertNotIn('invokeNoArgs(swf, "getLocalAbcIndex")', body)

    def test_fallback_is_disabled_after_oom(self):
        self.assertIn("if (!classOom && usedNow <", self.source)


if __name__ == "__main__":
    unittest.main(verbosity=2)
