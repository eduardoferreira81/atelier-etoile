"""Verify cropped layers reconstruct the original visual pixels on black and white."""
from pathlib import Path
import hashlib, json
from PIL import Image

root = Path(__file__).resolve().parents[1]
checks = json.loads((root / "art/frame_checksums.json").read_text())
catalog = json.loads((root / "content/game.json").read_text())["CATALOG"]
frames = {item["file"]: item["frame"] for item in catalog if "frame" in item}
assert frames.keys() == checks.keys()
before = after = 0
for file, (x, y, w, h) in frames.items():
    sprite = Image.open(root / "art/layers" / file).convert("RGBA")
    assert sprite.size == (w, h), file
    canvas = Image.new("RGBA", (1024, 1536))
    canvas.paste(sprite, (x, y))
    digest = hashlib.sha256()
    for color in ("black", "white"):
        background = Image.new("RGBA", canvas.size, color)
        digest.update(Image.alpha_composite(background, canvas).convert("RGB").tobytes())
    assert digest.hexdigest() == checks[file], file
    before += 1024 * 1536 * 4
    after += w * h * 4
print(f"{len(frames)} frames verified, estimated RGBA saving {(before-after)/1024**2:.2f} MiB")
