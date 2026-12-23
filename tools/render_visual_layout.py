"""Replay Godot-exported Control layouts with Pillow for CPU visual review.

This approximates Godot fonts, shader colors and custom drawing. It is not a
GPU screenshot. Input is produced by tools/export_visual_layout.gd.
"""
import argparse
import json
import textwrap
from functools import lru_cache
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from render_contact_sheet import shade

ROOT = Path(__file__).resolve().parents[1]
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
SLOTS = [
 [(-5,-13),(5,-13),(7,-4),(14,13),(-14,13),(-7,-4),(-5,-13)],
 [(-12,12),(-12,-3),(-8,-12),(0,-15),(8,-12),(12,-3),(12,12),(6,9),(5,-4),(-5,-4),(-6,9),(-12,12)],
 [(-13,-10),(-5,-10),(-3,0),(10,4),(14,9),(14,12),(-13,12),(-13,-10)],
 [(0,-14),(13,0),(0,14),(-13,0),(0,-14)],
 [(-14,-11),(14,-11),(14,11),(-14,11),(-14,-11),(-5,2),(1,-4),(12,9)],
 [(-12,8),(-8,-4),(0,-13),(8,-4),(12,8),(-12,8),(0,15)],
 [(-6,-13),(0,-9),(6,-13),(15,-5),(10,2),(7,0),(7,12),(-7,12),(-7,0),(-10,2),(-15,-5),(-6,-13)],
 [(-8,-13),(8,-13),(12,13),(3,13),(0,0),(-3,13),(-12,13),(-8,-13)],
 [(-6,-13),(-14,-6),(-12,5),(-8,5),(-8,13),(8,13),(8,5),(12,5),(14,-6),(6,-13),(0,-5),(-6,-13)],
 [(-14,-3),(-7,-9),(0,-5),(7,-9),(14,-3),(7,2),(0,0),(-7,2),(-14,-3),(0,8),(7,7)],
 [(-14,7),(-12,-7),(-5,0),(0,-12),(5,0),(12,-7),(14,7),(-14,7)],
 [(-11,-13),(-2,-13),(-4,5),(-1,10),(-3,13),(-12,13),(-11,-13)]
]


def bounds(rect):
    x,y,w,h = rect
    return round(x),round(y),round(x+w),round(y+h)


@lru_cache(maxsize=160)
def font(size):
    try: return ImageFont.truetype(FONT,max(1,round(size)))
    except OSError: return ImageFont.load_default(size=max(1,round(size)))


@lru_cache(maxsize=100)
def texture(path, mask, hue, low, high, makeup):
    im = Image.open(ROOT/path.removeprefix("res://")).convert("RGBA")
    if mask: im = shade(im, {"hue":hue,"slice":[low,high]})
    if makeup:
        lip,eye,strength = makeup
        overlay = Image.new("RGBA",im.size)
        d = ImageDraw.Draw(overlay)
        w,h = im.size
        for x,y,rx,ry,color,opacity in [(.541,.111,.013,.005,lip,strength),(.506,.085,.019,.006,eye,strength*.65),(.563,.078,.018,.006,eye,strength*.65)]:
            c = tuple(bytes.fromhex(color))+(round(255*opacity),)
            d.ellipse((int((x-rx)*w),int((y-ry)*h),int((x+rx)*w),int((y+ry)*h)),fill=c)
        im = Image.alpha_composite(im,overlay)
    return im


def fit(im, size, stretch):
    w,h=size
    if stretch == 0: return im.resize(size,Image.Resampling.LANCZOS),(0,0)
    if stretch == 6:  # KEEP_ASPECT_COVERED
        ratio=max(w/im.width,h/im.height)
    elif stretch in (4,5):
        ratio=min(w/im.width,h/im.height)
    else:
        return im.resize(size,Image.Resampling.LANCZOS),(0,0)
    im=im.resize((max(1,round(im.width*ratio)),max(1,round(im.height*ratio))),Image.Resampling.LANCZOS)
    if stretch==6:
        x,y=(im.width-w)//2,(im.height-h)//2
        return im.crop((x,y,x+w,y+h)),(0,0)
    return im,((w-im.width)//2,(h-im.height)//2) if stretch==5 else (0,0)


def paint(commands):
    canvas=Image.open(ROOT/"art/ui/chrome/background.png").convert("RGBA")
    for c in commands:
        x,y,x2,y2=bounds(c["rect"])
        w,h=x2-x,y2-y
        if w<1 or h<1 or w>5000 or h>5000: continue
        layer=Image.new("RGBA",(w,h))
        d=ImageDraw.Draw(layer)
        kind=c["type"]
        if kind=="texture":
            m=c.get("makeup")
            mk=(m["lip"],m["eye"],m["strength"]) if m else ()
            low,high=c.get("slice",[0,1])
            im=texture(c["path"],c.get("mask",False),c.get("hue",0),low,high,mk)
            if "region" in c: im=im.crop(bounds(c["region"]))
            im,offset=fit(im,(w,h),c["stretch"])
            layer.alpha_composite(im,offset)
        elif kind=="color": d.rectangle((0,0,w,h),fill="#"+c["color"])
        elif kind=="progress":
            radius=c.get("radius",2)
            d.rounded_rectangle((0,0,w-1,h-1),radius=radius,fill="#"+c.get("background","423052ff"))
            if c["value"]>0:
                d.rounded_rectangle((0,0,max(1,w*c["value"])-1,h-1),radius=radius,fill="#"+c.get("fill","c991b4ff"))
        elif kind=="slot":
            slot=c["slot"]
            pts=SLOTS[slot] if slot<len(SLOTS) else SLOTS[5]
            u=min(w,h)/32
            d.line([(w/2+a*u,h/2+b*u) for a,b in pts],fill="#ffe1c5",width=max(1,round(2*u)),joint="curve")
        elif kind in ("label","button","input","panel"):
            if kind in ("button","input","panel"):
                d.rounded_rectangle((0,0,w-1,h-1),radius=c.get("radius",3),fill="#"+c.get("bg","423052ff"),
                  outline="#"+c.get("border","ccccccff"),width=max(1,c.get("border_width",1)))
            text=c.get("text","")
            if text:
                f=font(c["font_size"])
                if c.get("wrap"):
                    lines=[]
                    for paragraph in text.splitlines():
                        line=""
                        for word in paragraph.split():
                            trial=(line+" "+word).strip()
                            if line and d.textlength(trial,font=f)>w:
                                lines.append(line);line=word
                            else: line=trial
                        lines.append(line)
                    text="\n".join(lines)
                box=d.multiline_textbbox((0,0),text,font=f,spacing=2)
                tw,th=box[2]-box[0],box[3]-box[1]
                align=c.get("align",1 if kind=="button" else 0)
                tx=(w-tw)/2 if align==1 else w-tw if align==2 else 10 if kind=="input" else 0
                ty=(h-th)/2-box[1] if c.get("valign",1)==1 else -box[1]
                d.multiline_text((tx,ty),text,font=f,fill="#"+c.get("color","ffe3edff"),spacing=2)
        cx,cy,cx2,cy2=bounds(c["clip"])
        left,top,right,bottom=max(x,cx,0),max(y,cy,0),min(x2,cx2,720),min(y2,cy2,1280)
        if right>left and bottom>top:
            canvas.alpha_composite(layer.crop((left-x,top-y,right-x,bottom-y)),(left,top))
    return canvas.convert("RGB")


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("layouts",type=Path)
    p.add_argument("output",type=Path)
    args=p.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    images=[]
    for path in sorted(args.layouts.glob("*.json")):
        im=paint(json.loads(path.read_text()))
        im.save(args.output/(path.stem+".webp"),quality=85)
        images.append((path.stem,im))
    if not images: raise SystemExit("No layouts found")
    sheet=Image.new("RGB",(3*360,((len(images)+2)//3)*660),"#241a30")
    d=ImageDraw.Draw(sheet)
    for n,(name,im) in enumerate(images):
        x,y=n%3*360,n//3*660
        sheet.paste(im.resize((360,640),Image.Resampling.LANCZOS),(x,y))
        d.text((x+8,y+641),name,font=font(15),fill="#ffe1a0")
    sheet.save(args.output/"painel.webp",quality=85)


if __name__=="__main__": main()
