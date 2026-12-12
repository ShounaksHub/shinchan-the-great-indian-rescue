import json
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class ReferenceInventoryTests(unittest.TestCase):
    def test_archive_matches_all_nine_references(self):
        result = subprocess.run([sys.executable, str(ROOT / "tools/verify_references.py")],
                                cwd=ROOT, capture_output=True, text=True, check=True)
        self.assertIn("PASS: 9 valid WebP files", result.stdout)
        inventory = json.loads((ROOT / "docs/reference-verification.json").read_text())
        self.assertEqual(9, inventory["verified_count"])

    def test_priority_refs_are_registered(self):
        inventory = json.loads((ROOT / "docs/reference-verification.json").read_text())
        names = {row["file"] for row in inventory["files"]}
        self.assertTrue({"image(2).webp", "image(6).webp", "image(7).webp"}.issubset(names))

if __name__ == "__main__":
    unittest.main()
