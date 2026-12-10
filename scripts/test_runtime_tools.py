from __future__ import annotations
import unittest
from fetch_termux_native import PINNED, validate_dynamic_metadata, parse_packages_sha256
from check_native_runtime import (
    parse_load_alignments,
    validate_dynamic_metadata as validate_native_dynamic_metadata,
    validate_interpreter,
)
from native_elf_policy import ANDROID_SYSTEM_LIBS, BUNDLED_LIBS, NATIVE_FILES, unresolved_dependencies


class TermuxLockTests(unittest.TestCase):
    def test_native_dependency_allowlist_is_shared_and_fail_closed(self):
        self.assertEqual(frozenset({"libtalloc.so", "libandroid-shmem.so"}), BUNDLED_LIBS)
        self.assertEqual(4, len(NATIVE_FILES))
        self.assertNotIn("libc++_shared.so", ANDROID_SYSTEM_LIBS)
        self.assertFalse(ANDROID_SYSTEM_LIBS.intersection(BUNDLED_LIBS))
        self.assertEqual([], unresolved_dependencies(["libc.so", "libtalloc.so"]))
        self.assertEqual(["libc++_shared.so"], unresolved_dependencies(["libc++_shared.so"]))
        self.assertEqual(["libmissing.so"], unresolved_dependencies(["libmissing.so"]))

    def test_package_index_sha_is_bound_to_package_version_arch_and_filename(self):
        digest = "a" * 64
        record = (
            "Package: proot\nVersion: 5.1.107.104\nArchitecture: arm\n"
            "Filename: pool/main/p/proot/proot_5.1.107.104_arm.deb\nSHA256: " + digest + "\n"
        )
        self.assertEqual(digest, parse_packages_sha256(record, "arm", "proot", "5.1.107.104", "pool/main/p/proot/proot_5.1.107.104_arm.deb"))
        with self.assertRaises(RuntimeError):
            parse_packages_sha256(record, "aarch64", "proot", "5.1.107.104", "pool/main/p/proot/proot_5.1.107.104_arm.deb")

    def test_pinned_package_paths_cover_all_supported_architectures(self):
        for package, lock in PINNED.items():
            self.assertIn("{arch}", lock["filename"], package)
            for arch in ("arm", "aarch64", "i686", "x86_64"):
                filename = lock["filename"].format(arch=arch)
                self.assertTrue(filename.endswith(f"_{arch}.deb"), filename)
                # Package digests are read from the matching architecture's HTTPS Packages index.
                self.assertIn("version", lock)


class LoaderMetadataTests(unittest.TestCase):
    def test_static_loader_is_accepted_without_dynamic_section(self):
        text = "There is no dynamic section in this file."
        self.assertEqual([], validate_dynamic_metadata("libproot-loader.so", text))
        validate_native_dynamic_metadata("libproot-loader.so", text)

    def test_static_loader_with_dt_needed_is_rejected(self):
        text = "Dynamic section at offset 0x100 contains 1 entry:\n 0x00000001 (NEEDED) Shared library: [libc.so]"
        with self.assertRaises(RuntimeError):
            validate_dynamic_metadata("libproot-loader.so", text)
        with self.assertRaises(ValueError):
            validate_native_dynamic_metadata("libproot-loader.so", text)

    def test_dynamic_runtime_requires_origin_runpath(self):
        text = "Dynamic section:\n 0x0000001d (RUNPATH) Library runpath: [$ORIGIN]\n 0x00000001 (NEEDED) Shared library: [libtalloc.so]"
        self.assertEqual(["libtalloc.so"], validate_dynamic_metadata("libproot.so", text))
        validate_native_dynamic_metadata("libproot.so", text)
        with self.assertRaises(RuntimeError):
            validate_dynamic_metadata("libproot.so", "Dynamic section: no RUNPATH")
        with self.assertRaises(RuntimeError):
            validate_dynamic_metadata("libproot.so", "Dynamic section:\n 0x0000000f (RPATH) Library rpath: [$ORIGIN]")
        with self.assertRaises(ValueError):
            validate_native_dynamic_metadata("libproot.so", "Dynamic section:\n 0x0000000f (RPATH) Library rpath: [$ORIGIN]")


class InterpreterTests(unittest.TestCase):
    def test_proot_uses_android_64_bit_linker(self):
        headers = "[Requesting program interpreter: /system/bin/linker64]"
        validate_interpreter("libproot.so", headers, "aarch64")

    def test_proot_uses_android_32_bit_linker(self):
        headers = "[Requesting program interpreter: /system/bin/linker]"
        validate_interpreter("libproot.so", headers, "arm")
        with self.assertRaises(ValueError):
            validate_interpreter("libproot.so", "[Requesting program interpreter: /system/bin/linker64]", "arm")

    def test_static_loader_must_not_have_interpreter(self):
        validate_interpreter("libproot-loader.so", "There is no program interpreter", "arm")
        with self.assertRaises(ValueError):
            validate_interpreter("libproot-loader.so", "[Requesting program interpreter: /system/bin/linker64]", "arm")

    def test_shared_library_must_not_have_interpreter(self):
        with self.assertRaises(ValueError):
            validate_interpreter("libtalloc.so", "[Requesting program interpreter: /system/bin/linker64]", "arm")


class ElfAlignmentTests(unittest.TestCase):
    def test_extracts_all_load_segment_alignments(self):
        text = """
  LOAD           0x000000 0x0000000000000000 0x0000000000000000 0x003810 0x003810 R   0x4000
  LOAD           0x004000 0x0000000000004000 0x0000000000004000 0x016cf9 0x016cf9 R E 0x4000
  NOTE           0x000238 0x0000000000000238 0x0000000000000238 0x000024 0x000024 R   0x8
"""
        self.assertEqual([0x4000, 0x4000], parse_load_alignments(text))

    def test_detects_legacy_four_kib_load_alignment(self):
        text = "  LOAD           0x004000 0x00004000 0x00004000 0x010000 0x010000 R E 0x1000"
        self.assertEqual([0x1000], parse_load_alignments(text))


if __name__ == "__main__":
    unittest.main()
