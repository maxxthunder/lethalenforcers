"""Lossless WebP copies of docs/images/*.png, written beside each, for the codes page and stories to load.
The PNGs stay for the docs and README. Only missing or older copies are made, and a copy whose PNG is gone is removed.

    python tools/webp.py
"""
from pathlib import Path
from PIL import Image

IMG = Path(__file__).resolve().parent.parent / "docs" / "images"

for webp in IMG.glob("*.webp"):
    if not webp.with_suffix(".png").exists():
        webp.unlink()
made = 0
pngs = sorted(IMG.glob("*.png"))
for png in pngs:
    webp = png.with_suffix(".webp")
    if not webp.exists() or webp.stat().st_mtime < png.stat().st_mtime:
        with Image.open(png) as im:
            im.save(webp, "WEBP", lossless=True, quality=100, method=6)
        made += 1
print("webp: %d made, %d up to date" % (made, len(pngs) - made))
