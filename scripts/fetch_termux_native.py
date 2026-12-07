#!/usr/bin/env python3
"""Fetch pinned Android-native PRoot dependencies and verify against Termux package metadata."""
from __future__ import annotations
import argparse
import gzip
import hashlib
import os
import re
import shutil
import subprocess
import tempfile
import urllib.request
from pathlib import Path

BASE = "https://packages-cf.termux.dev/apt/termux-main"
PINNED = {
    # Package versions and immutable pool filenames are pinned here. SHA-256 is
    # matched against the architecture-specific Packages index before extraction.
    "proot": {
        "version": "5.1.107.104",
        "filename": "pool/main/p/proot/proot_5.1.107.104_{arch}.deb",
        "sha256": {},
    },
    "libtalloc": {
        "version": "2.5.0",
        "filename": "pool/main/libt/libtalloc/libtalloc_2.5.0_{arch}.deb",
        "sha256": {
        },
    },
    "libandroid-shmem": {
        "version": "0.7",
        "filename": "pool/main/liba/libandroid-shmem/libandroid-shmem_0.7_{arch}.deb",
        "sha256": {
        },
    },
}


def fetch(url: str, destination: Path) -> None:
    request = urllib.request.Request(url, headers={"User-Agent": "FlashForge-runtime-builder/1.4.3"})
    with urllib.request.urlopen(request, timeout=90) as response, destination.open("wb") as out:
        shutil.copyfileobj(response, out, length=1024 * 1024)


def package_index_sha256(termux_arch: str, package: str, version: str, filename: str) -> str:
    """Read the exact package digest from Termux's architecture-specific Packages index.

    The .deb is downloaded over HTTPS and its digest is checked before extraction.
    Package name/version/architecture/filename are pinned; SHA-256 is taken from the
    architecture-specific repository index. HTTPS authenticates the endpoint, while
    this does not replace a separate OpenPGP verification of the repository Release file.
    """
    index_url = f"{BASE}/dists/stable/main/binary-{termux_arch}/Packages.gz"
    request = urllib.request.Request(index_url, headers={"User-Agent": "FlashForge-runtime-builder/1.4.3"})
    with urllib.request.urlopen(request, timeout=90) as response:
        raw = gzip.decompress(response.read()).decode("utf-8", "replace")
    return parse_packages_sha256(raw, termux_arch, package, version, filename)


def parse_packages_sha256(raw: str, termux_arch: str, package: str, version: str, filename: str) -> str:
    for paragraph in re.split(r"\n\s*\n", raw):
        fields = {}
        for line in paragraph.splitlines():
            if line and not line[0].isspace() and ": " in line:
                key, value = line.split(": ", 1)
                fields[key] = value
        if (fields.get("Package") == package and fields.get("Version") == version
                and fields.get("Architecture") == termux_arch
                and fields.get("Filename") == filename):
            digest = fields.get("SHA256", "").lower()
            if not re.fullmatch(r"[0-9a-f]{64}", digest):
                raise RuntimeError(f"Invalid SHA256 metadata for {package} {version} {termux_arch}")
            return digest
    raise RuntimeError(f"Pinned package not found in Termux Packages index: {package}={version} ({termux_arch})")


def first_file(root: Path, predicate) -> Path:
    for path in root.rglob("*"):
        if path.is_file() and not path.is_symlink() and predicate(path):
            return path
    raise RuntimeError(f"Required native file not found under extracted package: {root}")


def validate_dynamic_metadata(name: str, dynamic: str) -> list[str]:
    """Validate the expected linker model and return DT_NEEDED names."""
    needed = re.findall(r"Shared library: \[(.*?)\]", dynamic)
    if name == "libproot-loader.so":
        if needed or "There is no dynamic section" not in dynamic:
            raise RuntimeError(f"Expected a fully static PRoot loader, got dynamic metadata: {dynamic}")
        return []
    runpath = re.search(r"\(RUNPATH\).*?\[(.*?)\]", dynamic)
    if not runpath or runpath.group(1) != "$ORIGIN":
        raise RuntimeError(f"{name} must use DT_RUNPATH=$ORIGIN for self-contained native linking")
    return needed


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--termux-arch", required=True, choices=["arm", "aarch64", "i686", "x86_64"])
    parser.add_argument("--jni-dir", required=True, type=Path)
    args = parser.parse_args()
    args.jni_dir.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="flashforge-termux-") as temp_name:
        temp = Path(temp_name)
        extracted: dict[str, Path] = {}
        for package, lock in PINNED.items():
            version = lock["version"]
            filename = lock["filename"].format(arch=args.termux_arch)
            expected_sha = lock.get("sha256", {}).get(args.termux_arch)
            if not expected_sha:
                expected_sha = package_index_sha256(args.termux_arch, package, version, filename)
            deb = temp / f"{package}.deb"
            fetch(f"{BASE}/{filename}", deb)
            digest = hashlib.sha256(deb.read_bytes()).hexdigest()
            if digest.lower() != expected_sha.lower():
                raise RuntimeError(f"SHA-256 mismatch for {package}={version}: {digest}")
            # Reject a repository/index architecture mismatch before unpacking.
            package_arch = subprocess.check_output(["dpkg-deb", "-f", str(deb), "Architecture"], text=True).strip()
            if package_arch != args.termux_arch:
                raise RuntimeError(f"Wrong Termux package architecture for {package}: {package_arch}; expected {args.termux_arch}")
            target = temp / f"{package}-root"
            target.mkdir()
            subprocess.run(["dpkg-deb", "-x", str(deb), str(target)], check=True)
            extracted[package] = target

        proot = first_file(extracted["proot"], lambda p: p.name == "proot" and "bin" in p.parts)
        loader = first_file(extracted["proot"], lambda p: p.name == "loader" and "libexec" in p.parts)
        talloc = first_file(extracted["libtalloc"], lambda p: p.name.startswith("libtalloc.so") and ".so" in p.name)
        shmem = first_file(extracted["libandroid-shmem"], lambda p: p.name == "libandroid-shmem.so")

        shutil.copy2(proot, args.jni_dir / "libproot.so")
        shutil.copy2(loader, args.jni_dir / "libproot-loader.so")
        shutil.copy2(talloc, args.jni_dir / "libtalloc.so")
        shutil.copy2(shmem, args.jni_dir / "libandroid-shmem.so")
        os.chmod(args.jni_dir / "libproot.so", 0o755)
        os.chmod(args.jni_dir / "libproot-loader.so", 0o755)

        # Audit every ELF object, not only the PRoot launcher. A missing direct
        # dependency in the loader or one of its support libraries would otherwise
        # survive APK packaging and fail only when the app tries to start the runtime.
        bundled = {"libproot.so", "libproot-loader.so", "libtalloc.so", "libandroid-shmem.so"}
        android_system = {
            "libc.so", "libm.so", "libdl.so", "liblog.so", "libandroid.so",
            "libz.so", "libstdc++.so", "libgcc.so", "libunwind.so",
        }
        for native_file in sorted(args.jni_dir.glob("*.so")):
            dynamic = subprocess.check_output(["readelf", "-d", str(native_file)], text=True, stderr=subprocess.STDOUT)
            if native_file.name == "libproot-loader.so":
                # PRoot's companion loader is intentionally a freestanding static
                # ELF stub (no PT_INTERP / DT_NEEDED / .dynamic). patchelf cannot
                # add RUNPATH to it and it must not depend on Android Bionic.
                validate_dynamic_metadata(native_file.name, dynamic)
                program_headers = subprocess.check_output(["readelf", "-lW", str(native_file)], text=True)
                if re.search(r"^\s*INTERP\b", program_headers, re.M):
                    raise RuntimeError("The static PRoot loader unexpectedly declares PT_INTERP")
                print(f"ELF loader OK: {native_file.name}: static, no PT_INTERP, no DT_NEEDED")
                continue

            # The Termux packages are relocated from $PREFIX/lib to Android's
            # extracted nativeLibraryDir. Make each dynamically linked object resolve
            # its bundled dependencies relative to its own directory, avoiding a host
            # LD_LIBRARY_PATH that would otherwise leak into the glibc guest.
            subprocess.run(["patchelf", "--set-rpath", "$ORIGIN", str(native_file)], check=True)
            dynamic = subprocess.check_output(["readelf", "-d", str(native_file)], text=True)
            try:
                needed = validate_dynamic_metadata(native_file.name, dynamic)
            except RuntimeError as exc:
                raise RuntimeError(f"Could not validate {native_file.name}: {exc}") from exc
            talloc_sonames = [name for name in needed if name.startswith("libtalloc.so.")]
            for soname in talloc_sonames:
                subprocess.run(
                    ["patchelf", "--replace-needed", soname, "libtalloc.so", str(native_file)],
                    check=True,
                )
            if talloc_sonames:
                dynamic = subprocess.check_output(["readelf", "-d", str(native_file)], text=True)
                needed = re.findall(r"Shared library: \[(.*?)\]", dynamic)
            if any(name.startswith("libtalloc.so.") for name in needed):
                raise RuntimeError(f"Unresolved libtalloc SONAME in {native_file.name}: {needed}")
            unresolved = sorted(set(needed) - android_system - bundled)
            if unresolved:
                raise RuntimeError(f"{native_file.name} has unbundled dynamic dependencies: {unresolved}")
            print(f"ELF dependencies OK: {native_file.name}: {', '.join(needed) if needed else '(none)'}")
        print(f"Prepared Termux PRoot {PINNED['proot']['version']} for {args.termux_arch} in {args.jni_dir}")
        print("Runtime files:", ", ".join(sorted(p.name for p in args.jni_dir.glob("*.so"))))


if __name__ == "__main__":
    main()
