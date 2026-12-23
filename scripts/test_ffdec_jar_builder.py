from __future__ import annotations

import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from merge_ffdec_jars import merge_jars, should_skip


class MergeFfdecJarTests(unittest.TestCase):
    def make_jar(self, path: Path, entries: dict[str, bytes]) -> Path:
        path.parent.mkdir(parents=True, exist_ok=True)
        with zipfile.ZipFile(path, "w") as archive:
            for name, data in entries.items():
                archive.writestr(name, data)
        return path

    def test_merge_keeps_first_priority_class_and_combines_services(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            high = self.make_jar(root / "000-awt-stubs.jar", {
                "java/awt/Color.class": b"stub-color",
                "META-INF/services/example.Service": b"# high\nexample.High\n",
            })
            lib = self.make_jar(root / "ffdec_lib.jar", {
                "com/jpexs/decompiler/flash/SWF.class": b"swf",
                "com/jpexs/decompiler/flash/abc/ScriptPack.class": b"script-pack",
                "com/jpexs/decompiler/flash/abc/avm2/parser/script/AbcIndexing.class": b"abc-index",
                "com/jpexs/decompiler/flash/abc/types/ConvertData.class": b"convert-data",
                "com/jpexs/decompiler/flash/exporters/settings/ScriptExportSettings.class": b"settings",
                "com/jpexs/decompiler/flash/exporters/modes/ScriptExportMode.class": b"mode",
                "com/jpexs/decompiler/flash/helpers/HighlightedTextWriter.class": b"writer",
                "com/jpexs/decompiler/flash/importers/AS3ScriptImporter.class": b"importer",
                "java/awt/Color.class": b"different-color",
                "META-INF/services/example.Service": b"example.High\nexample.Low\n",
                "META-INF/TEST.SF": b"signature",
                "META-INF/LICENSE": b"license from ffdec_lib",
                "META-INF/versions/9/example.class": b"multi-release",
                "module-info.class": b"module",
                "kotlin/Metadata.class": b"kotlin",
            })
            output = root / "out/ffdec-all.jar"
            stats = merge_jars([lib, high], output, "26.6.0")
            with zipfile.ZipFile(output) as merged:
                self.assertEqual(merged.read("java/awt/Color.class"), b"stub-color")
                self.assertEqual(
                    merged.read("META-INF/services/example.Service"),
                    b"# high\nexample.High\nexample.Low\n",
                )
                names = set(merged.namelist())
                self.assertNotIn("com/jpexs/decompiler/flash/exporters/ScriptExporter.class", names)
                self.assertIn("com/jpexs/decompiler/flash/abc/ScriptPack.class", names)
                self.assertNotIn("META-INF/TEST.SF", names)
                self.assertIn("META-INF/third-party/ffdec_lib/LICENSE", names)
                self.assertEqual(merged.read("META-INF/third-party/ffdec_lib/LICENSE"), b"license from ffdec_lib")
                self.assertNotIn("META-INF/versions/9/example.class", names)
                self.assertNotIn("module-info.class", names)
                self.assertNotIn("kotlin/Metadata.class", names)
                self.assertIn(b"version=26.6.0", merged.read("META-INF/flashforge-ffdec.properties"))
                self.assertIsNone(merged.testzip())
            self.assertEqual(stats["duplicate_classes"], 1)
            self.assertEqual(stats["conflicting_classes"], 1)

    def test_merge_rejects_missing_required_classes(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            jar = self.make_jar(root / "input.jar", {"example/Only.class": b"x"})
            with self.assertRaisesRegex(ValueError, "missing required FFDec classes"):
                merge_jars([jar], root / "out.jar", "26.6.0")

    def test_skip_filter_preserves_services_and_rejects_unsafe_paths(self):
        self.assertFalse(should_skip("META-INF/services/example.Provider"))
        self.assertTrue(should_skip("META-INF/versions/9/example.class"))
        self.assertTrue(should_skip("META-INF/TEST.RSA"))
        with self.assertRaises(ValueError):
            should_skip("../outside.class")


if __name__ == "__main__":
    unittest.main(verbosity=2)
