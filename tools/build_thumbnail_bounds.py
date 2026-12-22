"""Calculate visible thumbnail regions for Godot's wardrobe cards."""
import argparse
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "art/thumbnail_bounds.json"


def calculate():
    result = {}
    for path in sorted((ROOT / "art/thumbs").glob("*.png")):
        with Image.open(path) as image:
            alpha = image.convert("RGBA").getchannel("A")
            bounds = alpha.point(lambda a: 255 if a >= 225 else 0).getbbox()
            if not bounds:
                continue
            x, y, right, bottom = bounds
            padding = max(2, round(max(right-x, bottom-y)*0.04))
            x, y = max(0, x-padding), max(0, y-padding)
            right, bottom = min(image.width, right+padding), min(image.height, bottom+padding)
            result[path.name] = [x, y, right-x, bottom-y]
    return json.dumps(result, ensure_ascii=False, indent=2) + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    content = calculate()
    if args.check:
        if not OUT.exists() or OUT.read_text() != content:
            raise SystemExit("Run python3 tools/build_thumbnail_bounds.py")
    else:
        OUT.write_text(content)
