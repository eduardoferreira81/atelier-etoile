"""Render catalog looks for visual review using the Godot compositor's geometry.

Requires Pillow. This CPU preview approximates shader colors and alpha. It does
not replace inspection in Godot or on Android.
"""
import argparse
import colorsys
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
DATA = json.loads((ROOT / "content/game.json").read_text())
CATALOG = {item["id"]: item for item in DATA["CATALOG"]}
LAYER_DIR = ROOT / "art/layers"
RESAMPLE = Image.Resampling.LANCZOS
ANCHORS = {3: (0.426, 0.006, 0.16, 0.069), 10: (0.426, 0.006, 0.16, 0.069),
           12: (0.79, 0.315, 0.20, 0.17), 5: (0.79, 0.315, 0.20, 0.17)}


def expand_look(items):
    look = [slot["empty"] for slot in DATA["STYLE_SLOTS"]]
    for id in items:
        look[CATALOG[id]["cat"]] = id
    return look


def cover(image, size):
    w, h = size
    scale = max(w / image.width, h / image.height)
    image = image.resize((round(image.width * scale), round(image.height * scale)), RESAMPLE)
    x, y = (image.width-w)//2, (image.height-h)//2
    return image.crop((x, y, x+w, y+h))


def shade(image, item):
    # Match the shader's alpha threshold and vertical slice.
    alpha = image.getchannel("A")
    table = []
    for value in range(256):
        t = max(0, min(1, (value/255-0.58)/0.30))
        table.append(round(value * t*t*(3-2*t)))
    alpha = alpha.point(table)
    low, high = item.get("slice", (0, 1))
    if low > 0 or high < 1:
        draw = ImageDraw.Draw(alpha)
        if low > 0: draw.rectangle((0, 0, alpha.width, round(low*alpha.height)-1), fill=0)
        if high < 1: draw.rectangle((0, round(high*alpha.height), alpha.width, alpha.height), fill=0)
    hue = float(item.get("hue", 0))
    if hue:
        hsv = image.convert("RGB").convert("HSV")
        h, s, v = hsv.split()
        h = h.point([(i+round(hue*255)) % 256 for i in range(256)])
        image = Image.merge("HSV", (h, s, v)).convert("RGBA")
    image.putalpha(alpha)
    return image


def render(look, size=(360, 520)):
    w, h = size
    background = CATALOG[look[4]]
    canvas = cover(Image.open(LAYER_DIR/background["file"]).convert("RGBA"), size)
    fh = round(h*0.985)
    fw = round(fh*2/3)
    origin = ((w-fw)//2, (h-fh)//2)
    base = Image.open(LAYER_DIR/"base.png").convert("RGBA").resize((fw, fh), RESAMPLE)
    canvas.alpha_composite(base, origin)
    slots = sorted((c for c in range(len(look)) if c not in (4, 9)),
                   key=lambda c: DATA["STYLE_SLOTS"][c]["layer"])
    for c in slots:
        item = CATALOG[look[c]]
        if not item.get("file"): continue
        image = shade(Image.open(LAYER_DIR/item["file"]).convert("RGBA"), item)
        anchor = item.get("anchor", ANCHORS.get(c))
        if anchor:
            x, y, aw, ah = anchor
            box = (max(1, round(fw*aw)), max(1, round(fh*ah)))
            if c in (3, 5, 10, 12) or item.get("fit") == "contain":
                scale = min(box[0]/image.width, box[1]/image.height)
                image = image.resize((max(1, round(image.width*scale)), max(1, round(image.height*scale))), RESAMPLE)
                pos = (origin[0]+round(fw*x)+(box[0]-image.width)//2,
                       origin[1]+round(fh*y)+(box[1]-image.height)//2)
            else:
                image = image.resize(box, RESAMPLE)
                pos = (origin[0]+round(fw*x), origin[1]+round(fh*y))
        else:
            image = image.resize((fw, fh), RESAMPLE)
            pos = origin
        canvas.alpha_composite(image, pos)
    return canvas.convert("RGB")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--columns", type=int, default=3)
    parser.add_argument("--set", type=int, action="append", dest="sets")
    parser.add_argument("--look", nargs="+", help="Render a single composition from item IDs")
    args = parser.parse_args()
    if args.look:
        if args.sets: parser.error("--look and --set cannot be combined")
        unknown = [id for id in args.look if id not in CATALOG]
        if unknown: parser.error("Unknown item IDs: " + ", ".join(unknown))
        args.output.parent.mkdir(parents=True, exist_ok=True)
        render(expand_look(args.look), (480, 720)).save(args.output)
        return
    if args.columns < 1: parser.error("columns must be positive")
    sets = [DATA["SETS"][i] for i in args.sets] if args.sets else DATA["SETS"]
    cell_w, cell_h = 360, 558
    sheet = Image.new("RGB", (cell_w*args.columns, cell_h*((len(sets)+args.columns-1)//args.columns)), "#241a30")
    draw = ImageDraw.Draw(sheet)
    for n, entry in enumerate(sets):
        x, y = n%args.columns*cell_w, n//args.columns*cell_h
        sheet.paste(render(expand_look(entry["items"])), (x, y))
        draw.text((x+12, y+530), entry["name"], fill="#ffe1a0")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(args.output)


if __name__ == "__main__":
    main()
