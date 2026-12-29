"""Unit tests for compat-check.py (stdlib unittest, no device needed)."""

from __future__ import annotations

import importlib.util
import tempfile
import unittest
import zipfile
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "compat-check.py"
SPEC = importlib.util.spec_from_file_location("compat_check", SCRIPT)
assert SPEC and SPEC.loader
compat = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(compat)


def write_fixture(root: Path, files: dict[str, str]) -> Path:
    """Write a directory fixture with the given relative files."""
    for name, text in files.items():
        target = root / name
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text, encoding="utf-8")
    return root


class ClassifyTest(unittest.TestCase):
    """Routing rules for the supported entrypoint combinations."""

    def test_modern_single_entry_is_hot_reloadable(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = write_fixture(Path(tmp), {
                "META-INF/xposed/module.prop": "minApiVersion=101\ntargetApiVersion=102\n",
                "META-INF/xposed/java_init.list": "com.example.Main\n",
                "META-INF/xposed/scope.list": "com.example.target\n",
            })
            result = compat.classify(compat._load_entries(root))
        self.assertEqual(result["pipeline"], "modern")
        self.assertTrue(result["hot_reload"])
        self.assertEqual(result["frameworks"]["npatch"], "modern")
        self.assertEqual(result["frameworks"]["lspatch"], "modern-unverified")
        self.assertEqual(result["scope"], ["com.example.target"])

    def test_legacy_without_prop(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = write_fixture(Path(tmp), {
                "assets/xposed_init": "com.example.Legacy\n",
            })
            result = compat.classify(compat._load_entries(root))
        self.assertEqual(result["pipeline"], "legacy")
        self.assertIsNone(result["min_api"])
        self.assertFalse(result["hot_reload"])
        self.assertEqual(result["frameworks"]["lspatch"], "legacy")
        self.assertEqual(result["frameworks"]["classic_xposed"], "legacy")
        self.assertTrue(any("no module.prop" in n for n in result["notes"]))

    def test_dual_entry_routes_modern_and_keeps_hot_reload(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = write_fixture(Path(tmp), {
                "META-INF/xposed/module.prop": "minApiVersion=93\ntargetApiVersion=102\n",
                "META-INF/xposed/java_init.list": "com.example.Modern\n",
                "assets/xposed_init": "com.example.Legacy\n",
            })
            result = compat.classify(compat._load_entries(root))
        self.assertEqual(result["pipeline"], "modern")
        # The modern pipeline loads only the one modern Java entry, so Vector
        # still considers it hot-reloadable; the legacy entry is not loaded.
        self.assertTrue(result["hot_reload"])
        self.assertTrue(any("dual entry" in n for n in result["notes"]))
        self.assertEqual(result["frameworks"]["lspatch"], "legacy")

    def test_modern_entry_outside_api_window_is_unsupported(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = write_fixture(Path(tmp), {
                "META-INF/xposed/module.prop": "minApiVersion=95\ntargetApiVersion=100\n",
                "META-INF/xposed/java_init.list": "com.example.Main\n",
            })
            result = compat.classify(compat._load_entries(root))
        self.assertEqual(result["pipeline"], "unsupported")
        self.assertEqual(result["frameworks"]["npatch"], "unsupported")

    def test_legacy_entry_with_too_high_min_is_unsupported(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = write_fixture(Path(tmp), {
                "META-INF/xposed/module.prop": "minApiVersion=95\ntargetApiVersion=95\n",
                "assets/xposed_init": "com.example.Legacy\n",
            })
            result = compat.classify(compat._load_entries(root))
        self.assertEqual(result["pipeline"], "unsupported")
        self.assertTrue(any("minApiVersion > 94" in n for n in result["notes"]))

    def test_native_entry_blocks_hot_reload(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = write_fixture(Path(tmp), {
                "META-INF/xposed/module.prop": "minApiVersion=101\ntargetApiVersion=102\n",
                "META-INF/xposed/java_init.list": "com.example.Main\n",
                "META-INF/xposed/native_init.list": "libexample.so\n",
            })
            result = compat.classify(compat._load_entries(root))
        self.assertEqual(result["pipeline"], "modern")
        self.assertFalse(result["hot_reload"])

    def test_leading_int_version_parsing(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = write_fixture(Path(tmp), {
                "META-INF/xposed/module.prop": "minApiVersion=101.0\ntargetApiVersion=102.3\n",
                "META-INF/xposed/java_init.list": "com.example.Main\n",
            })
            result = compat.classify(compat._load_entries(root))
        self.assertEqual(result["min_api"], 101)
        self.assertEqual(result["target_api"], 102)

    def test_zip_apk_input(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            apk = Path(tmp) / "module.apk"
            with zipfile.ZipFile(apk, "w") as archive:
                archive.writestr("META-INF/xposed/module.prop", "minApiVersion=101\ntargetApiVersion=102\n")
                archive.writestr("META-INF/xposed/java_init.list", "com.example.Main\n")
            result = compat.classify(compat._load_entries(apk))
        self.assertEqual(result["pipeline"], "modern")
        self.assertTrue(result["hot_reload"])


    def test_legacy_entry_with_high_target_is_unsupported(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = write_fixture(Path(tmp), {
                "META-INF/xposed/module.prop": "minApiVersion=93\ntargetApiVersion=102\n",
                "assets/xposed_init": "com.example.Legacy\n",
            })
            result = compat.classify(compat._load_entries(root))
        self.assertEqual(result["pipeline"], "unsupported")
        self.assertTrue(any("without a modern entry" in n for n in result["notes"]))


if __name__ == "__main__":
    unittest.main()
