from PIL import Image, ImageDraw, ImageFont
import os
import sys
W, H = 1920, 1080
src = open(f"/usr/lib/modules/{os.uname().release}/vmlinuz", "rb").read()
img = Image.new("RGB", (W, H), (0, 0, 0))
d = ImageDraw.Draw(img)
f = ImageFont.truetype("IBMPlexMono-Regular.ttf", 13)
lh = 20
x0, y0 = 40, 52
off = 0x200
row = 0
y = y0
while y < H - 30:
    chunk = src[off + row * 16: off + row * 16 + 16]
    hexs = " ".join(f"{b:02x}" for b in chunk)
    asc = "".join(chr(b) if 32 <= b < 127 else "." for b in chunk)
    line = f"{off + row*16:08x}  {hexs[:23]}  {hexs[24:]}  |{asc}|"
    d.text((x0, y), line, font=f, fill=(22, 22, 22))
    d.text((x0 + 960, y), f"{off + (row+52)*16:08x}  " + " ".join(f"{b:02x}" for b in src[off+(row+52)*16:off+(row+52)*16+16]), font=f, fill=(22, 22, 22))
    row += 1
    y += lh
hl = 31
y = y0 + hl * lh
chunk = src[off + hl*16: off + hl*16 + 16]
hexs = " ".join(f"{b:02x}" for b in chunk)
asc = "".join(chr(b) if 32 <= b < 127 else "." for b in chunk)
line = f"{off + hl*16:08x}  {hexs[:23]}  {hexs[24:]}  |{asc}|"
d.rectangle((x0 - 6, y - 2, x0 + d.textlength(line, font=f) + 6, y + lh - 4), fill=(255, 46, 62))
d.text((x0, y), line, font=f, fill=(0, 0, 0))
img.save(sys.argv[1])
