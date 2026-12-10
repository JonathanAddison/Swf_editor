#!/usr/bin/env python3
"""Merge the pinned FFDec distribution JARs into one deterministic Android input JAR."""
from __future__ import annotations

import argparse
import hashlib
import os
import sys
import zipfile
from collections import defaultdict
from pathlib import Path
from typing import Iterable

SIGNATURE_SUFFIXES = (".SF", ".RSA", ".DSA", ".EC")
FORBIDDEN_PREFIXES = ("kotlin/", "org/jetbrains/", "META-INF/versions/")
REQUIRED_CLASSES = (
    # FFDec 26.6.0 exposes per-script export through ScriptPack; there is no
    # required ScriptExporter facade in this direct-library integration.
    "com/jpexs/decompiler/flash/SWF.class",
    "com/jpexs/decompiler/flash/abc/ScriptPack.class",
    "com/jpexs/decompiler/flash/abc/avm2/parser/script/AbcIndexing.class",
    "com/jpexs/decompiler/flash/abc/types/ConvertData.class",
    "com/jpexs/decompiler/flash/exporters/settings/ScriptExportSettings.class",
    "com/jpexs/decompiler/flash/exporters/modes/ScriptExportMode.class",
    "com/jpexs/decompiler/flash/helpers/HighlightedTextWriter.class",
)
IMPORTER_CLASSES = (
    "com/jpexs/decompiler/flash/importers/AS3ScriptImporter.class",
    "com/jpexs/decompiler/flash/importers/as3/AS3ScriptImporter.class",
)


def jar_priority(path: Path) -> tuple[int, str, str]:
    name = path.name.lower()
    if name.startswith("000-awt-stubs"):
        rank = 0
    elif name == "ffdec_lib.jar":
        rank = 1
    elif "fix" in name:
        rank = 2
    else:
        rank = 3
    # Include the full path as a deterministic tie-breaker when separate
    # dependency directories contain JARs with the same basename.
    return (rank, name, path.as_posix().lower())



def re_license_notice(name: str) -> bool:
    leaf = name.rsplit("/", 1)[-1].upper()
    return leaf.startswith(("LICENSE", "NOTICE", "COPYING", "COPYRIGHT", "DISCLAIMER", "THIRD-PARTY"))


def should_skip(name: str) -> bool:
    normalized = name.replace("\\", "/")
    if not normalized or normalized.endswith("/"):
        return True
    if normalized.startswith(FORBIDDEN_PREFIXES):
        return True
    if normalized == "module-info.class" or normalized.endswith("/module-info.class"):
        return True
    if normalized == "META-INF/MANIFEST.MF":
        return True
    if normalized.startswith("META-INF/"):
        upper = normalized.upper()
        if upper.endswith(SIGNATURE_SUFFIXES) or upper.endswith(".SF"):
            return True
        if normalized.startswith("META-INF/versions/"):
            return True
        # Keep service provider descriptors only. The Android package does not need
        # signatures, Maven metadata, or multi-release desktop resources.
        if not normalized.startswith("META-INF/services/") and not re_license_notice(normalized):
            return True
    if normalized.startswith("/") or ".." in normalized.split("/"):
        raise ValueError(f"Unsafe ZIP entry path: {name!r}")
    return False


def _service_lines(data: bytes, entry_name: str) -> list[str]:
    try:
        text = data.decode("utf-8-sig")
    except UnicodeDecodeError as exc:
        raise ValueError(f"Service descriptor is not UTF-8: {entry_name}") from exc
    result: list[str] = []
    seen: set[str] = set()
    for raw in text.splitlines():
        line = raw.strip()
        if not line or line in seen:
            continue
        seen.add(line)
        result.append(line)
    return result


def merge_jars(jar_paths: Iterable[Path], output: Path, version: str) -> dict[str, int | str]:
    jars = sorted((Path(p) for p in jar_paths), key=jar_priority)
    if not jars:
        raise ValueError("No input JAR files were found")
    for jar in jars:
        if not jar.is_file() or not zipfile.is_zipfile(jar):
            raise ValueError(f"Not a valid JAR/ZIP file: {jar}")

    entries: dict[str, bytes] = {}
    services: dict[str, list[str]] = defaultdict(list)
    service_seen: dict[str, set[str]] = defaultdict(set)
    duplicate_entries = 0
    duplicate_classes = 0
    conflicting_classes = 0
    input_classes = 0

    for jar_path in jars:
        with zipfile.ZipFile(jar_path, "r") as source:
            for info in source.infolist():
                name = info.filename.replace("\\", "/")
                if should_skip(name):
                    continue
                data = source.read(info)
                if name.startswith("META-INF/services/"):
                    for line in _service_lines(data, name):
                        if line not in service_seen[name]:
                            service_seen[name].add(line)
                            services[name].append(line)
                    continue
                if name.startswith("META-INF/") and re_license_notice(name):
                    # Do not silently drop separate upstream license/notice files when
                    # several component JARs all contain META-INF/LICENSE or NOTICE.
                    rel = name.removeprefix("META-INF/")
                    name = f"META-INF/third-party/{jar_path.stem}/{rel}"

                if name.endswith(".class"):
                    input_classes += 1
                if name in entries:
                    duplicate_entries += 1
                    if name.endswith(".class"):
                        duplicate_classes += 1
                        if hashlib.sha256(entries[name]).digest() != hashlib.sha256(data).digest():
                            conflicting_classes += 1
                    continue
                entries[name] = data

    for name, lines in services.items():
        entries[name] = ("\n".join(lines) + "\n").encode("utf-8")

    missing = [name for name in REQUIRED_CLASSES if name not in entries]
    if missing:
        raise ValueError("Merged JAR is missing required FFDec classes: " + ", ".join(missing))
    if not any(name in entries for name in IMPORTER_CLASSES):
        raise ValueError("Merged JAR does not contain a supported AS3ScriptImporter class")

    metadata = (
        "name=FlashForge embedded FFDec\n"
        f"version={version}\n"
        "backend=android-art\n"
    ).encode("utf-8")
    entries["META-INF/flashforge-ffdec.properties"] = metadata

    output.parent.mkdir(parents=True, exist_ok=True)
    temp = output.with_name(output.name + ".tmp")
    try:
        with zipfile.ZipFile(temp, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as target:
            for name in sorted(entries):
                info = zipfile.ZipInfo(name, date_time=(2020, 1, 1, 0, 0, 0))
                info.compress_type = zipfile.ZIP_DEFLATED
                info.create_system = 3
                info.external_attr = (0o100644 & 0xFFFF) << 16
                target.writestr(info, entries[name])
        if not zipfile.is_zipfile(temp):
            raise ValueError("Merged output did not form a valid ZIP/JAR")
        with zipfile.ZipFile(temp, "r") as check:
            bad = check.testzip()
            if bad:
                raise ValueError(f"Merged JAR CRC test failed at {bad}")
        os.replace(temp, output)
    finally:
        try:
            temp.unlink()
        except FileNotFoundError:
            pass

    return {
        "input_jars": len(jars),
        "entries": len(entries),
        "input_classes": input_classes,
        "duplicate_entries": duplicate_entries,
        "duplicate_classes": duplicate_classes,
        "conflicting_classes": conflicting_classes,
        "service_descriptors": len(services),
        "size_bytes": output.stat().st_size,
        "output": str(output),
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input-dir", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--version", required=True)
    args = parser.parse_args()

    jars = sorted(args.input_dir.rglob("*.jar"), key=jar_priority)
    stats = merge_jars(jars, args.output, args.version)
    print("FFDec JAR merge summary:")
    for key, value in stats.items():
        print(f"  {key}: {value}")
    if int(stats["conflicting_classes"]) > 0:
        print("WARNING: at least one duplicate class had different bytecode; first-priority copy retained.", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
