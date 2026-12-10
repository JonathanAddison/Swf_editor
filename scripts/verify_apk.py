#!/usr/bin/env python3
"""Verify a FlashForge APK without rejecting legitimate Android JNI libraries."""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
import zipfile
from pathlib import Path

# These paths/names identify the Linux/PRoot runtime that this app must not ship.
# Do not reject every lib/<abi>/*.so entry: AndroidX and other Android libraries
# may legitimately package ABI-specific JNI libraries in an otherwise universal APK.
FORBIDDEN_PATTERNS = (
    re.compile(r"(^|/)assets/engine/rootfs(?:/|$)", re.IGNORECASE),
    re.compile(r"(^|/)libproot(?:-loader)?(?:\.so)?$", re.IGNORECASE),
    re.compile(r"(^|/)libtalloc(?:\.so)?$", re.IGNORECASE),
    re.compile(r"(^|/)libandroid-shmem(?:\.so)?$", re.IGNORECASE),
)
ABI_NATIVE_LIBRARY = re.compile(r"^lib/[^/]+/[^/]+\.so$", re.IGNORECASE)


class ApkVerificationError(RuntimeError):
    """Raised when an APK violates a FlashForge packaging requirement."""


def inspect_apk_archive(apk_path: Path) -> list[str]:
    """Check ZIP integrity and forbidden runtime entries; return ABI JNI libraries."""
    if not apk_path.is_file():
        raise ApkVerificationError(f"APK does not exist: {apk_path}")

    try:
        with zipfile.ZipFile(apk_path, "r") as archive:
            corrupt_entry = archive.testzip()
            if corrupt_entry is not None:
                raise ApkVerificationError(
                    f"APK ZIP integrity check failed at entry: {corrupt_entry}"
                )
            entries = [name.replace("\\", "/") for name in archive.namelist()]
    except (OSError, zipfile.BadZipFile) as exc:
        raise ApkVerificationError(f"Cannot read APK as a valid ZIP: {exc}") from exc

    forbidden = [
        entry
        for entry in entries
        if any(pattern.search(entry) for pattern in FORBIDDEN_PATTERNS)
    ]
    if forbidden:
        raise ApkVerificationError(
            "Forbidden Linux/PRoot runtime entries found:\n  " + "\n  ".join(forbidden)
        )

    if "classes.dex" not in entries:
        raise ApkVerificationError("APK does not contain the primary classes.dex file")

    # These are standard Android JNI locations. Their presence is not itself an
    # error; the specific forbidden libraries above are checked independently.
    return sorted({entry for entry in entries if ABI_NATIVE_LIBRARY.fullmatch(entry)})


def inspect_permissions(apk_path: Path, aapt_path: Path) -> None:
    """Ensure the offline APK does not request INTERNET permission."""
    if not aapt_path.is_file():
        raise ApkVerificationError(f"aapt executable not found: {aapt_path}")

    try:
        result = subprocess.run(
            [str(aapt_path), "dump", "permissions", str(apk_path)],
            check=False,
            capture_output=True,
            text=True,
        )
    except OSError as exc:
        raise ApkVerificationError(f"Could not execute aapt: {exc}") from exc
    if result.returncode != 0:
        detail = (result.stderr or result.stdout).strip()
        raise ApkVerificationError(
            f"aapt could not inspect APK permissions (exit {result.returncode}): {detail}"
        )
    if "android.permission.INTERNET" in result.stdout:
        raise ApkVerificationError(
            "The offline FlashForge APK unexpectedly requests INTERNET permission."
        )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path, help="APK file to verify")
    parser.add_argument("--aapt", required=True, type=Path, help="Android build-tools aapt executable")
    args = parser.parse_args()

    try:
        native_libraries = inspect_apk_archive(args.apk)
        inspect_permissions(args.apk, args.aapt)
    except ApkVerificationError as exc:
        print(f"APK verification failed: {exc}", file=sys.stderr)
        return 1

    print(f"Verified APK: {args.apk}")
    if native_libraries:
        print("Android ABI-specific JNI libraries (allowed):")
        for entry in native_libraries:
            print(f"  {entry}")
    else:
        print("No ABI-specific JNI libraries found.")
    print("No prohibited PRoot/rootfs payload or INTERNET permission found.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
