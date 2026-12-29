#!/usr/bin/env python3
"""Validate the bundled Android templates without an Android SDK.

Checks, per template:
  - required Gradle/README files exist,
  - every XML file is well formed,
  - Xposed entry lists name classes that exist in the Kotlin sources,
  - module.prop has numeric min/target API values,
  - no absolute host paths leaked into template files,
  - the GitHub Actions workflows exist and match the canonical copies.

Usage: validate-templates.py [templates-dir]
Exit: 0 all templates valid, 1 problems found.
"""

from __future__ import annotations

import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

REQUIRED = ("README.md", "settings.gradle.kts", "build.gradle.kts", "app/build.gradle.kts")
ENTRY_LISTS = (
    "app/src/main/resources/META-INF/xposed/java_init.list",
    "app/src/main/assets/xposed_init",
)
PROP = "app/src/main/resources/META-INF/xposed/module.prop"
TEXT_SUFFIXES = {".kt", ".kts", ".xml", ".md", ".prop", ".list", ".toml", ".properties", ".pro"}


def kotlin_classes(root: Path) -> set[str]:
    """Return fully qualified names of Kotlin classes/objects in the template."""
    found: set[str] = set()
    for path in root.rglob("*.kt"):
        text = path.read_text(encoding="utf-8", errors="replace")
        package = re.search(r"^package\s+([\w.]+)", text, re.MULTILINE)
        for match in re.finditer(r"^(?:public\s+|internal\s+|private\s+)?(?:abstract\s+|open\s+|data\s+|sealed\s+)?(?:class|object)\s+(\w+)", text, re.MULTILINE):
            name = match.group(1)
            found.add(f"{package.group(1)}.{name}" if package else name)
    return found


def validate(template: Path) -> list[str]:
    """Return a list of problems for one template."""
    problems: list[str] = []
    for name in REQUIRED:
        if not (template / name).is_file():
            problems.append(f"missing {name}")

    for path in template.rglob("*.xml"):
        try:
            ET.parse(path)
        except ET.ParseError as exc:
            problems.append(f"invalid XML {path.relative_to(template)}: {exc}")

    classes = kotlin_classes(template)
    for entry in ENTRY_LISTS:
        path = template / entry
        if not path.is_file():
            continue
        for line in path.read_text(encoding="utf-8").splitlines():
            name = line.strip()
            if not name or name.startswith("#"):
                continue
            if name not in classes:
                problems.append(f"{entry}: {name} not found in Kotlin sources")

    prop = template / PROP
    modern_entry = (template / ENTRY_LISTS[0]).is_file()
    legacy_entry = (template / ENTRY_LISTS[1]).is_file()
    if modern_entry:
        if prop.is_file():
            values = {}
            for line in prop.read_text(encoding="utf-8").splitlines():
                if "=" in line and not line.strip().startswith("#"):
                    key, value = line.split("=", 1)
                    values[key.strip()] = value.strip()
            for key in ("minApiVersion", "targetApiVersion"):
                if not values.get(key, "").isdigit():
                    problems.append(f"{PROP}: {key} missing or non-numeric")
        else:
            problems.append(f"missing {PROP} for a modern entry")
    elif legacy_entry:
        manifest = (template / "app/src/main/AndroidManifest.xml").read_text(encoding="utf-8")
        if "xposedmodule" not in manifest:
            problems.append("legacy entry without xposedmodule meta-data")

    for path in template.rglob("*"):
        if path.is_file() and path.suffix in TEXT_SUFFIXES:
            text = path.read_text(encoding="utf-8", errors="replace")
            for match in re.finditer(r"(?<![\w.])/(?:root|home|Users|tmp)/\S+", text):
                problems.append(f"absolute path {match.group(0)} in {path.relative_to(template)}")

    for workflow_name in ("android.yml", "android-release.yml"):
        workflow = template / ".github/workflows" / workflow_name
        canonical = template.parent.parent / "workflows" / workflow_name
        if not workflow.is_file():
            problems.append(f"missing .github/workflows/{workflow_name}")
        elif canonical.is_file() and workflow.read_bytes() != canonical.read_bytes():
            problems.append(
                f".github/workflows/{workflow_name} differs from assets/workflows/{workflow_name}"
            )
    return problems


def main(argv: list[str]) -> int:
    """Validate every template under the given directory."""
    root = Path(argv[1]) if len(argv) > 1 else Path(__file__).resolve().parents[1] / "assets" / "templates"
    if not root.is_dir():
        print(f"error: not a directory: {root}", file=sys.stderr)
        return 2
    failed = 0
    templates = sorted(p for p in root.iterdir() if p.is_dir())
    for template in templates:
        problems = validate(template)
        if problems:
            failed += 1
            print(f"FAIL {template.name}")
            for problem in problems:
                print(f"  - {problem}")
        else:
            print(f"PASS {template.name}")
    print(f"\n{len(templates) - failed}/{len(templates)} templates valid")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
