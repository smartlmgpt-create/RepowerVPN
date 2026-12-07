#!/usr/bin/env python3
"""Focused tests for data-only content-pack manifest generation."""

import hashlib
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GENERATOR = ROOT / "scripts" / "create_content_pack_manifest.py"
SAMPLE = ROOT / "updates" / "content-packs" / "content-pack-2.json"


class ContentPackManifestTests(unittest.TestCase):
    def run_generator(self, pack_path, version, output):
        return subprocess.run(
            [
                sys.executable,
                str(GENERATOR),
                "--pack-file", str(pack_path),
                "--version", str(version),
                "--min-version-code", "6",
                "--description-fa", "توضیح کوتاه",
                "--description-en", "Short description",
                "--description-ru", "Краткое описание",
                "--output", str(output),
            ],
            capture_output=True,
            text=True,
            check=False,
        )

    def test_manifest_binds_exact_data_pack(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            temp = Path(temp_dir)
            pack_path = temp / "content-pack-2.json"
            output = temp / "manifest.json"
            pack_path.write_bytes(SAMPLE.read_bytes())

            result = self.run_generator(pack_path, 2, output)

            self.assertEqual(result.returncode, 0, result.stderr)
            manifest = json.loads(output.read_text(encoding="utf-8"))
            self.assertEqual(manifest["size"], pack_path.stat().st_size)
            self.assertEqual(manifest["sha256"], hashlib.sha256(pack_path.read_bytes()).hexdigest())
            self.assertEqual(manifest["minVersionCode"], 6)

    def test_rejects_markup_in_translations(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            temp = Path(temp_dir)
            pack = json.loads(SAMPLE.read_text(encoding="utf-8"))
            pack["translations"]["en"]["متوجه شدم"] = "<img src=x>"
            pack_path = temp / "content-pack-2.json"
            output = temp / "manifest.json"
            pack_path.write_text(json.dumps(pack, ensure_ascii=False), encoding="utf-8")

            result = self.run_generator(pack_path, 2, output)

            self.assertNotEqual(result.returncode, 0)
            self.assertIn("safe plain text", result.stderr)
            self.assertFalse(output.exists())

    def test_rejects_executable_payload_fields(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            temp = Path(temp_dir)
            pack = json.loads(SAMPLE.read_text(encoding="utf-8"))
            pack["scripts"] = {"startup": "alert(1)"}
            pack_path = temp / "content-pack-2.json"
            output = temp / "manifest.json"
            pack_path.write_text(json.dumps(pack, ensure_ascii=False), encoding="utf-8")

            result = self.run_generator(pack_path, 2, output)

            self.assertNotEqual(result.returncode, 0)
            self.assertIn("data fields", result.stderr)
            self.assertFalse(output.exists())


if __name__ == "__main__":
    unittest.main()
