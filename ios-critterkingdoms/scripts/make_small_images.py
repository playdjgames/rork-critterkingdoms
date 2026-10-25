#!/usr/bin/env python3
"""Create <name>_small imagesets (< 200 KB) for every imageset PNG > 400 KB.

Originals are left untouched. Transparent images stay PNG (palette-quantized
if needed); opaque images fall back to JPEG when PNG cannot get under budget.
Run: python3 ios-critterkingdoms/scripts/make_small_images.py
"""
import io
import json
import os
from PIL import Image

ASSETS = os.path.join(os.path.dirname(__file__), "..", "CritterKingdoms", "Assets.xcassets")
THRESHOLD = 400 * 1024
BUDGET = 200 * 1024


def has_alpha(img):
    return img.mode in ("RGBA", "LA") and img.getchannel("A").getextrema()[0] < 255


def encode(img, max_side):
    """Return (bytes, ext) for the smallest acceptable encoding at this size."""
    w, h = img.size
    scale = min(1.0, max_side / max(w, h))
    resized = img.resize((round(w * scale), round(h * scale)), Image.LANCZOS)
    alpha = has_alpha(img)

    buf = io.BytesIO()
    resized.save(buf, "PNG", optimize=True)
    if buf.tell() < BUDGET:
        return buf.getvalue(), "png"

    if alpha:
        q = resized.convert("RGBA").quantize(colors=256, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.FLOYDSTEINBERG)
        buf = io.BytesIO()
        q.save(buf, "PNG", optimize=True)
        return buf.getvalue(), "png"

    for quality in (88, 82, 75):
        buf = io.BytesIO()
        resized.convert("RGB").save(buf, "JPEG", quality=quality, optimize=True, progressive=True)
        if buf.tell() < BUDGET:
            break
    return buf.getvalue(), "jpg"


def main():
    for entry in sorted(os.listdir(ASSETS)):
        if not entry.endswith(".imageset") or entry.endswith("_small.imageset"):
            continue
        name = entry[: -len(".imageset")]
        src_dir = os.path.join(ASSETS, entry)
        pngs = [f for f in os.listdir(src_dir) if f.lower().endswith(".png")]
        if not pngs:
            continue
        src = os.path.join(src_dir, pngs[0])
        if os.path.getsize(src) <= THRESHOLD:
            continue

        img = Image.open(src)
        img.load()
        data, ext = None, "png"
        for max_side in (768, 640, 512, 384, 320):
            data, ext = encode(img, max_side)
            if len(data) < BUDGET:
                break
        if data is None or len(data) >= BUDGET:
            raise SystemExit(f"Could not get {name} under budget")

        small = f"{name}_small"
        out_dir = os.path.join(ASSETS, f"{small}.imageset")
        os.makedirs(out_dir, exist_ok=True)
        for old in os.listdir(out_dir):
            os.remove(os.path.join(out_dir, old))
        filename = f"{small}.{ext}"
        with open(os.path.join(out_dir, filename), "wb") as f:
            f.write(data)
        contents = {
            "images": [{"filename": filename, "idiom": "universal"}],
            "info": {"author": "xcode", "version": 1},
        }
        with open(os.path.join(out_dir, "Contents.json"), "w") as f:
            json.dump(contents, f, indent=2)
            f.write("\n")
        print(f"{small}: {os.path.getsize(src)//1024} KB -> {len(data)//1024} KB ({filename})")


if __name__ == "__main__":
    main()
