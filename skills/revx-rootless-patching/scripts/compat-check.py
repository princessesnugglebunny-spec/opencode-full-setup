#!/usr/bin/env python3
"""Classify an Xposed module APK for modern/legacy framework compatibility.

Reads the entrypoint metadata an APK actually ships and applies the same
routing rules NPatch uses, then adds framework-specific notes for
LSPosed/Vector, LSPatch and classic Xposed.

Usage:
    compat-check.py <apk-or-dir> [--json]

Exit codes: 0 classified, 2 usage or unreadable input.
"""

from __future__ import annotations

import argparse
import json
import sys
import zipfile
from pathlib import Path
from typing import Iterable

FRAMEWORK_API_VERSION = 102
MODERN_TARGET_API_VERSION = 101
LEGACY_MAX_API_VERSION = 94

MODERN_PROP = "META-INF/xposed/module.prop"
MODERN_JAVA_INIT = "META-INF/xposed/java_init.list"
MODERN_NATIVE_INIT = "META-INF/xposed/native_init.list"
MODERN_SCOPE = "META-INF/xposed/scope.list"
LEGACY_JAVA_INIT = "assets/xposed_init"
LEGACY_NATIVE_INIT = "assets/native_init"


def _read_text(entries: dict[str, bytes], name: str) -> str:
    """Return one archive entry as UTF-8 text, or an empty string."""
    raw = entries.get(name)
    if raw is None:
        return ""
    return raw.decode("utf-8", errors="replace")


def _read_list(entries: dict[str, bytes], name: str) -> list[str]:
    """Return non-empty, non-comment lines from a list entry."""
    return [
        line.strip()
        for line in _read_text(entries, name).splitlines()
        if line.strip() and not line.strip().startswith("#")
    ]


def _parse_leading_int(value: str | None) -> int | None:
    """Parse leading digits like NPatch does ('102.0' -> 102)."""
    if value is None:
        return None
    text = value.strip()
    end = 0
    while end < len(text) and text[end].isdigit():
        end += 1
    return int(text[:end]) if end else None


def _read_properties(entries: dict[str, bytes]) -> dict[str, str]:
    """Parse module.prop without configparser's interpolation rules."""
    props: dict[str, str] = {}
    for line in _read_text(entries, MODERN_PROP).splitlines():
        line = line.strip()
        if not line or line.startswith("#") or line.startswith("!") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        props[key.strip()] = value.strip()
    return props


def _load_entries(source: Path) -> dict[str, bytes]:
    """Load the metadata entries from an APK or a directory fixture."""
    wanted = {
        MODERN_PROP,
        MODERN_JAVA_INIT,
        MODERN_NATIVE_INIT,
        MODERN_SCOPE,
        LEGACY_JAVA_INIT,
        LEGACY_NATIVE_INIT,
    }
    if source.is_dir():
        return {
            name: (source / name).read_bytes()
            for name in wanted
            if (source / name).is_file()
        }
    with zipfile.ZipFile(source) as archive:
        names = set(archive.namelist())
        return {name: archive.read(name) for name in wanted if name in names}


def classify(entries: dict[str, bytes]) -> dict[str, object]:
    """Classify one module from its metadata entries."""
    props = _read_properties(entries)
    modern_java = _read_list(entries, MODERN_JAVA_INIT)
    modern_native = _read_list(entries, MODERN_NATIVE_INIT)
    legacy_java = _read_list(entries, LEGACY_JAVA_INIT)
    legacy_native = _read_list(entries, LEGACY_NATIVE_INIT)
    scope = _read_list(entries, MODERN_SCOPE)

    has_modern = bool(modern_java or modern_native)
    has_legacy = bool(legacy_java or legacy_native)
    min_api = _parse_leading_int(props.get("minApiVersion"))
    target_api = _parse_leading_int(props.get("targetApiVersion"))
    if target_api is None:
        target_api = min_api

    if min_api is not None and target_api is not None:
        if min_api <= FRAMEWORK_API_VERSION and target_api >= MODERN_TARGET_API_VERSION:
            pipeline = "modern" if has_modern else "unsupported"
        elif min_api <= LEGACY_MAX_API_VERSION:
            pipeline = "legacy" if has_legacy else "unsupported"
        else:
            pipeline = "unsupported"
    elif has_modern and not has_legacy:
        pipeline = "modern"
    elif has_legacy:
        pipeline = "legacy"
    else:
        pipeline = "unsupported"

    hot_reload = (
        pipeline == "modern"
        and len(modern_java) == 1
        and not modern_native
        and (target_api or 0) >= 102
        and (min_api or 0) <= FRAMEWORK_API_VERSION
    )

    frameworks = {
        "npatch": pipeline if pipeline in {"modern", "legacy"} else "unsupported",
        "lsposed_vector": (
            "modern" if has_modern else "legacy" if has_legacy else "unsupported"
        ),
        "lspatch": (
            "legacy" if has_legacy else "modern-unverified" if has_modern else "unsupported"
        ),
        "classic_xposed": "legacy" if has_legacy else "unsupported",
    }

    notes: list[str] = []
    if has_modern and has_legacy:
        notes.append("dual entry: NPatch routes to modern when target >= 101; the legacy entry is ignored in that pipeline")
    if pipeline == "modern" and has_legacy:
        notes.append("legacy entry ignored by NPatch's modern pipeline")
    if pipeline == "unsupported" and has_modern and (target_api or 0) < 101:
        notes.append("modern entry present but targetApiVersion < 101")
    if pipeline == "unsupported" and has_legacy and (min_api or 0) > LEGACY_MAX_API_VERSION:
        notes.append("legacy entry present but minApiVersion > 94")
    if pipeline == "unsupported" and has_legacy and not has_modern and (target_api or 0) >= MODERN_TARGET_API_VERSION:
        notes.append("targetApiVersion >= 101 without a modern entry: NPatch/Vector route to modern and reject; set targetApiVersion <= 94 for a legacy-only module")
    if not props:
        notes.append("no module.prop: legacy-only metadata; min API unknown")
    if scope:
        notes.append(f"declared scope: {', '.join(scope)}")

    return {
        "source_kind": "modern+legacy" if has_modern and has_legacy else (
            "modern" if has_modern else "legacy" if has_legacy else "none"
        ),
        "min_api": min_api,
        "target_api": target_api,
        "pipeline": pipeline,
        "hot_reload": hot_reload,
        "entries": {
            "modern_java": modern_java,
            "modern_native": modern_native,
            "legacy_java": legacy_java,
            "legacy_native": legacy_native,
        },
        "scope": scope,
        "frameworks": frameworks,
        "notes": notes,
    }


def _print_human(result: dict[str, object], source: Path) -> None:
    """Print a compact human report."""
    print(f"module: {source}")
    print(f"entries: {result['source_kind']}  minApi={result['min_api']}  targetApi={result['target_api']}")
    print(f"NPatch pipeline: {result['pipeline']}  hot-reload: {result['hot_reload']}")
    entries = result["entries"]
    assert isinstance(entries, dict)
    for key, values in entries.items():
        if values:
            print(f"  {key}: {', '.join(values)}")
    print("frameworks:")
    frameworks = result["frameworks"]
    assert isinstance(frameworks, dict)
    for name, status in frameworks.items():
        print(f"  {name}: {status}")
    if result["notes"]:
        print("notes:")
        for note in result["notes"]:
            print(f"  - {note}")


def main(argv: Iterable[str] | None = None) -> int:
    """Parse arguments, classify the module and print the result."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("source", type=Path, help="module APK or directory fixture")
    parser.add_argument("--json", action="store_true", help="machine-readable output")
    args = parser.parse_args(list(argv) if argv is not None else None)

    if not args.source.exists():
        print(f"error: not found: {args.source}", file=sys.stderr)
        return 2
    try:
        entries = _load_entries(args.source)
    except (OSError, zipfile.BadZipFile) as exc:
        print(f"error: cannot read {args.source}: {exc}", file=sys.stderr)
        return 2

    result = classify(entries)
    if args.json:
        print(json.dumps(result, indent=2, sort_keys=True))
    else:
        _print_human(result, args.source)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
