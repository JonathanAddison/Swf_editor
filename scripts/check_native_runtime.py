#!/usr/bin/env python3
"""Fail closed when bundled Android ELF files do not match ABI/page-size expectations."""
from __future__ import annotations
import argparse
import re
import subprocess
from pathlib import Path

EXPECTED_MACHINE = {
    "arm": "ARM",
    "aarch64": "AArch64",
    "i686": "Intel 80386",
    "x86_64": "Advanced Micro Devices X86-64",
}
EXPECTED_CLASS = {"arm": "ELF32", "i686": "ELF32", "aarch64": "ELF64", "x86_64": "ELF64"}
NATIVE_FILES = (
    "libproot.so",
    "libproot-loader.so",
    "libtalloc.so",
    "libandroid-shmem.so",
)
ANDROID_SYSTEM_LIBS = {
    "libc.so", "libm.so", "libdl.so", "liblog.so", "libandroid.so",
    "libz.so", "libstdc++.so", "libgcc.so", "libunwind.so", "libc++_shared.so",
}
BUNDLED_LIBS = {"libtalloc.so", "libandroid-shmem.so"}


def output(*args: str) -> str:
    return subprocess.check_output(args, text=True, stderr=subprocess.STDOUT)


def parse_load_alignments(program_headers: str) -> list[int]:
    return [int(value, 16) for value in re.findall(r"^\s*LOAD\s+.*?\s(0x[0-9a-fA-F]+)\s*$", program_headers, re.M)]


def validate_dynamic_metadata(name: str, dynamic: str) -> list[str]:
    needed = re.findall(r"Shared library: \[(.*?)\]", dynamic)
    if name == "libproot-loader.so":
        if needed or "There is no dynamic section" not in dynamic:
            raise ValueError("static PRoot loader must have no dynamic section or DT_NEEDED entries")
        return []
    runpath = re.search(r"\(RUNPATH\).*?\[(.*?)\]", dynamic)
    if not runpath or runpath.group(1) != "$ORIGIN":
        raise ValueError("dynamic runtime object must use DT_RUNPATH=$ORIGIN")
    return needed


def validate_interpreter(name: str, program_headers: str, arch: str) -> None:
    match = re.search(r"Requesting program interpreter:\s*([^\]\s]+)", program_headers)
    if name == "libproot-loader.so":
        if match:
            raise ValueError("static PRoot loader must not declare PT_INTERP")
    elif name == "libproot.so":
        expected = "/system/bin/linker" if arch == "arm" else "/system/bin/linker64"
        if not match or match.group(1) != expected:
            raise ValueError(f"PRoot host executable must use Android linker {expected}")
    elif match:
        raise ValueError(f"shared library {name} must not declare PT_INTERP")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--jni-dir", required=True, type=Path)
    parser.add_argument("--arch", required=True, choices=sorted(EXPECTED_MACHINE))
    args = parser.parse_args()
    expected = EXPECTED_MACHINE[args.arch]
    for name in NATIVE_FILES:
        path = args.jni_dir / name
        if not path.is_file() or path.stat().st_size < 4096:
            raise SystemExit(f"Missing or suspiciously small native runtime file: {path}")
        header = output("readelf", "-h", str(path))
        machine = re.search(r"Machine:\s*(.+)", header)
        elf_class = re.search(r"Class:\s*(ELF[0-9]+)", header)
        if not machine or machine.group(1).strip() != expected:
            raise SystemExit(f"Wrong ELF machine for {name}: {machine.group(1) if machine else 'unknown'}; expected {expected}")
        if not elf_class or elf_class.group(1) != EXPECTED_CLASS[args.arch]:
            raise SystemExit(f"Wrong ELF class for {name}: {elf_class.group(1) if elf_class else 'unknown'}; expected {EXPECTED_CLASS[args.arch]}")
        dynamic = output("readelf", "-d", str(path))
        try:
            needed = validate_dynamic_metadata(name, dynamic)
        except ValueError as exc:
            raise SystemExit(f"Invalid dynamic metadata for {name}: {exc}") from exc
        unresolved = sorted(set(needed) - ANDROID_SYSTEM_LIBS - BUNDLED_LIBS)
        if unresolved:
            raise SystemExit(f"{name} has unbundled dynamic dependencies: {unresolved}")
        program_headers = output("readelf", "-lW", str(path))
        try:
            validate_interpreter(name, program_headers, args.arch)
        except ValueError as exc:
            raise SystemExit(f"Invalid ELF interpreter for {name}: {exc}") from exc
        alignments = parse_load_alignments(program_headers)
        if not alignments:
            raise SystemExit(f"No PT_LOAD segment alignment found for {name}")
        smallest = min(alignments)
        required_alignment = 0x1000 if args.arch in {"arm", "i686"} else 0x4000
        if smallest < required_alignment:
            raise SystemExit(f"{name} ELF alignment is too small (minimum PT_LOAD alignment: 0x{smallest:x}; required: 0x{required_alignment:x})")
        link_model = "static loader" if name == "libproot-loader.so" else "RUNPATH=$ORIGIN"
        print(f"OK {name}: {elf_class.group(1)}, {machine.group(1).strip()}, {link_model}, min PT_LOAD align=0x{smallest:x}")


if __name__ == "__main__":
    main()
