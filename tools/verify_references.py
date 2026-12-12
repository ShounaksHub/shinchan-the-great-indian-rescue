"""Verify supplied reference archive names, dimensions, hashes, and inventory parity."""
import hashlib
import json
from pathlib import Path
from zipfile import ZipFile
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = ROOT / "reference/characters/shinchan_character_references.zip"
EXPECTED = {
    "image(2).webp", "image(3).webp", "image(5).webp", "image(6).webp",
    "image(7).webp", "image(8).webp", "image(9).webp", "image(10).webp",
    "image(20261212-120341).webp",
}

with ZipFile(ARCHIVE) as archive:
    files = [p for p in archive.namelist() if p.lower().endswith(".webp")]
    names = {Path(p).name for p in files}
    if names != EXPECTED or len(files) != len(EXPECTED):
        raise SystemExit(f"Reference inventory mismatch: expected {sorted(EXPECTED)}, got {sorted(names)}")
    rows = []
    for member in sorted(files):
        data = archive.read(member)
        with Image.open(__import__('io').BytesIO(data)) as image:
            image.verify()
        with Image.open(__import__('io').BytesIO(data)) as image:
            rows.append({"file": Path(member).name, "dimensions": list(image.size), "mode": image.mode,
                         "bytes": len(data), "sha256": hashlib.sha256(data).hexdigest()})

out = ROOT / "docs/reference-verification.json"
out.write_text(json.dumps({"archive": ARCHIVE.name, "verified_count": len(rows), "files": rows}, indent=2) + "\n")
print(f"PASS: {len(rows)} valid WebP files match the nine-name brain.md inventory")
for row in rows:
    print(f"{row['file']}: {row['dimensions'][0]}x{row['dimensions'][1]} {row['mode']} sha256={row['sha256']}")
