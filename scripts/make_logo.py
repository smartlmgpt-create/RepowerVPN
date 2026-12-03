#!/usr/bin/env python3
"""Generate logo.png (512) and nf_splash.png (720x960) for PolyVPN v5."""
from PIL import Image, ImageDraw, ImageFont
import math, os

OUT = "/home/z/my-project/work/apk/assets"
os.makedirs(OUT, exist_ok=True)

# ---------- palette ----------
BG = (11, 15, 20, 255)          # #0b0f14
ACC1 = (56, 224, 175, 255)      # teal-green
ACC2 = (45, 156, 219, 255)      # blue

def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(4))

def hexagon(draw, cx, cy, r, fill, rot=0):
    pts = []
    for i in range(6):
        a = math.radians(60 * i + rot)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    draw.polygon(pts, fill=fill)

def ring_gradient(draw, cx, cy, r_outer, r_inner, steps=180):
    for i in range(steps):
        t = i / steps
        col = lerp(ACC2, ACC1, t)
        a = math.radians(360 * t)
        # draw arc segment as thick line
        x1 = cx + r_inner * math.cos(a); y1 = cy + r_inner * math.sin(a)
        x2 = cx + r_outer * math.cos(a); y2 = cy + r_outer * math.sin(a)
        draw.line([(x1, y1), (x2, y2)], fill=col, width=max(2, int((r_outer - r_inner) / 2)))

def make_logo(size=512):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = size
    cx = cy = s / 2
    # rounded-square dark base
    pad = int(s * 0.04)
    d.rounded_rectangle([pad, pad, s - pad, s - pad], radius=int(s * 0.22), fill=BG)
    # gradient hex ring
    ring_gradient(d, cx, cy, s * 0.40, s * 0.30, 240)
    # inner hexagon accents (poly = polygon motif)
    hexagon(d, cx, cy, s * 0.235, lerp(ACC1, ACC2, 0.25, ), rot=0)
    hexagon(d, cx, cy, s * 0.185, BG, rot=0)
    # stylized "P" inside hexagon
    fw = int(s * 0.26)
    try:
        f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", fw)
    except Exception:
        f = ImageFont.load_default()
    bbox = d.textbbox((0, 0), "P", font=f)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    d.text((cx - tw / 2 - bbox[0], cy - th / 2 - bbox[1]), "P", font=f, fill=(235, 245, 255, 255))
    return img

logo = make_logo(512)
logo.save(os.path.join(OUT, "logo.png"))

def make_splash(w=720, h=960):
    img = Image.new("RGBA", (w, h), BG)
    d = ImageDraw.Draw(img)
    # subtle gradient background
    for y in range(h):
        t = y / h
        d.line([(0, y), (w, y)], fill=(int(BG[0] + 10 * t), int(BG[1] + 16 * t), int(BG[2] + 22 * t), 255))
    # logo centered upper area
    ls = int(w * 0.36)
    lg = make_logo(ls)
    img.alpha_composite(lg, (int((w - ls) / 2), int(h * 0.30)))
    # app name
    try:
        fbig = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", int(w * 0.10))
    except Exception:
        fbig = ImageFont.load_default()
    bbox = d.textbbox((0, 0), "PolyVPN", font=fbig)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    d.text(((w - tw) / 2 - bbox[0], h * 0.585), "PolyVPN", font=fbig, fill=(235, 245, 255, 255))
    # version
    try:
        fsmall = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", int(w * 0.042))
    except Exception:
        fsmall = ImageFont.load_default()
    bbox = d.textbbox((0, 0), "VERSION 5.0", font=fsmall)
    tw = bbox[2] - bbox[0]
    d.text(((w - tw) / 2 - bbox[0], h * 0.655), "VERSION 5.0", font=fsmall, fill=(ACC1[0], ACC1[1], ACC1[2], 230))
    return img

splash = make_splash()
splash.save(os.path.join(OUT, "nf_splash.png"))
print("logo.png", logo.size, os.path.getsize(os.path.join(OUT, "logo.png")))
print("nf_splash.png", splash.size, os.path.getsize(os.path.join(OUT, "nf_splash.png")))
