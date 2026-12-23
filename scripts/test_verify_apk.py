from __future__ import annotations

import sys
import tempfile
import unittest
import zipfile
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from verify_apk import ApkVerificationError, inspect_apk_archive, inspect_permissions


class VerifyApkTests(unittest.TestCase):
    def make_apk(self, root: Path, entries: dict[str, bytes]) -> Path:
        apk = root / "test.apk"
        with zipfile.ZipFile(apk, "w", compression=zipfile.ZIP_DEFLATED) as archive:
            for name, data in entries.items():
                archive.writestr(name, data)
        return apk

    def test_allows_legitimate_androidx_jni_library(self):
        with tempfile.TemporaryDirectory() as temp:
            apk = self.make_apk(Path(temp), {
                "classes.dex": b"dex-placeholder",
                "lib/arm64-v8a/libandroidx.graphics.path.so": b"jni-placeholder",
            })
            self.assertEqual(
                inspect_apk_archive(apk),
                ["lib/arm64-v8a/libandroidx.graphics.path.so"],
            )

    def test_rejects_proot_library(self):
        with tempfile.TemporaryDirectory() as temp:
            apk = self.make_apk(Path(temp), {
                "classes.dex": b"dex-placeholder",
                "lib/arm64-v8a/libproot.so": b"not-allowed",
            })
            with self.assertRaisesRegex(ApkVerificationError, "libproot.so"):
                inspect_apk_archive(apk)

    def test_rejects_rootfs_payload(self):
        with tempfile.TemporaryDirectory() as temp:
            apk = self.make_apk(Path(temp), {
                "classes.dex": b"dex-placeholder",
                "assets/engine/rootfs/bin/sh": b"not-allowed",
            })
            with self.assertRaisesRegex(ApkVerificationError, "rootfs"):
                inspect_apk_archive(apk)

    def test_rejects_apk_without_dex(self):
        with tempfile.TemporaryDirectory() as temp:
            apk = self.make_apk(Path(temp), {"resources.arsc": b"resource-placeholder"})
            with self.assertRaisesRegex(ApkVerificationError, "classes.dex"):
                inspect_apk_archive(apk)

    @patch("verify_apk.subprocess.run")
    def test_rejects_internet_permission(self, mocked_run):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            apk = self.make_apk(root, {"classes.dex": b"dex-placeholder"})
            aapt = root / "aapt"
            aapt.write_bytes(b"mock executable")
            mocked_run.return_value = SimpleNamespace(
                returncode=0,
                stdout="uses-permission: name='android.permission.INTERNET'\n",
                stderr="",
            )
            with self.assertRaisesRegex(ApkVerificationError, "INTERNET"):
                inspect_permissions(apk, aapt)

    @patch("verify_apk.subprocess.run")
    def test_accepts_apk_without_internet_permission(self, mocked_run):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            apk = self.make_apk(root, {"classes.dex": b"dex-placeholder"})
            aapt = root / "aapt"
            aapt.write_bytes(b"mock executable")
            mocked_run.return_value = SimpleNamespace(
                returncode=0,
                stdout="package: dev.flashforge.app\n",
                stderr="",
            )
            inspect_permissions(apk, aapt)


if __name__ == "__main__":
    unittest.main(verbosity=2)
