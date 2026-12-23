"""Extract foreground hands from the base figure with a soft wrist transition."""
import argparse
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
SPECS = [
    ("figure/hand_screen_left.png", (175, 540, 290, 665),
     [(175, 640), (184, 612), (204, 585), (242, 555), (282, 540),
      (290, 552), (270, 585), (249, 605), (227, 642), (212, 665), (197, 657)]),
    ("figure/hand_screen_right.png", (788, 540, 910, 665),
     [(788, 552), (799, 540), (831, 559), (872, 585), (900, 614),
      (910, 644), (893, 654), (870, 665), (850, 650), (828, 615), (802, 589)]),
]


def build():
    base = Image.open(ROOT / "art/layers/base.png").convert("RGBA")
    for name, box, polygon in SPECS:
        x0, y0, x1, y1 = box
        image = base.crop(box)
        mask = Image.new("L", image.size)
        ImageDraw.Draw(mask).polygon([(x-x0, y-y0) for x, y in polygon], fill=255)
        pixels = image.load()
        m = mask.load()
        left = "left" in name
        for y in range(image.height):
            for x in range(image.width):
                gx, gy = x+x0, y+y0
                distance = (gy-560)-(gx-255)*0.7 if left else (gy-565)+(gx-820)*0.7
                t = max(0.0, min(1.0, distance/24))
                fade = t*t*(3-2*t)
                r, g, b, a = pixels[x, y]
                pixels[x, y] = (r, g, b, round(a*m[x, y]/255*fade))
        yield ROOT / "art/layers" / name, image


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    for path, image in build():
        if args.check:
            assert path.exists() and Image.open(path).convert("RGBA").tobytes() == image.tobytes(), path
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            image.save(path, optimize=True)
    print("Foreground hand overlays verified" if args.check else "Foreground hand overlays built")


if __name__ == "__main__":
    main()
