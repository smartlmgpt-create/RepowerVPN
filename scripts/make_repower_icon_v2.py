#!/usr/bin/env python3
"""Material-2 launcher icons from the uploaded Repower logo.
Preserves the light-green outer ring: background is detected by flood-fill
from the corners (near-black), NOT by luminance threshold, so dark navy
text inside the disk stays opaque and the ring survives."""
from PIL import Image, ImageDraw, ImageFilter

SRC = '/home/z/my-project/upload/1796148808317.jpg'
APK = '/home/z/my-project/work/apk'
OUT = '/home/z/my-project/work/logo_circle_1024.png'

im = Image.open(SRC).convert('RGB')
side = min(im.size)
im = im.crop(((im.width-side)//2, (im.height-side)//2,
              (im.width+side)//2, (im.height+side)//2))
im = im.resize((1200, 1200), Image.LANCZOS)

# the logo is a perfect disk touching the image edges: fit a geometric circle
# from the extreme bright pixels, then mask alpha by that circle (kills every
# leftover black corner fragment deterministically).
g = im.convert('L')
gp = g.load()
w, h = g.size
xmin, xmax, ymin, ymax = w, 0, h, 0
for y in range(0, h, 2):
    for x in range(0, w, 2):
        if gp[x, y] > 40:
            if x < xmin: xmin = x
            if x > xmax: xmax = x
            if y < ymin: ymin = y
            if y > ymax: ymax = y
cx, cy = (xmin + xmax) / 2, (ymin + ymax) / 2
r = max(xmax - xmin, ymax - ymin) / 2
print('disk fit: center=(%.0f,%.0f) r=%.0f' % (cx, cy, r))

aa = Image.new('L', (w, h), 0)
ad = ImageDraw.Draw(aa)
ad.ellipse((cx-r+1, cy-r+1, cx+r-1, cy+r-1), fill=255)
aa = aa.filter(ImageFilter.GaussianBlur(1.0))

bb = aa.getbbox()
half = max(bb[2]-bb[0], bb[3]-bb[1]) / 2 * 1.012
scx, scy = (bb[0]+bb[2])/2, (bb[1]+bb[3])/2
box = (int(scx-half), int(scy-half), int(scx+half), int(scy+half))
logo = im.convert('RGBA')
logo.putalpha(aa)
logo = logo.crop(box).resize((1024, 1024), Image.LANCZOS)
logo.save(OUT)

DENS = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
for d, size in DENS.items():
    logo.resize((size, size), Image.LANCZOS).save(f'{APK}/res/mipmap-{d}/ic_launcher.png')
logo.resize((512, 512), Image.LANCZOS).save(f'{APK}/assets/logo.png')
print('icons written, bbox was:', bb)

# sample the ring color to verify it survived
probe = logo.resize((256, 256)).convert('RGB')
top = probe.getpixel((128, 4))
left = probe.getpixel((4, 128))
print('top edge px:', top, '| left edge px:', left)
