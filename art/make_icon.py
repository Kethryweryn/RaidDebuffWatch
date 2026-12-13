# Draws the Raid Debuff Watch logo (CurseForge) and the addon icon.
# Needs Pillow:  pip install pillow
# Usage:  python make_icon.py <out_dir> [preview.png]
#   writes <out_dir>/logo-512.png and <out_dir>/icon-64.png,
#   plus a preview of the logo on CurseForge's dark background.
# The in-game icon.tga (addon folder root) is icon-64.png saved as an
# uncompressed 32-bit TGA, e.g. with Pillow:
#   Image.open("icon-64.png").convert("RGBA").save("icon.tga", compression=None)
import os, sys, math
from PIL import Image, ImageDraw, ImageFilter, ImageChops
if len(sys.argv) < 2:
    sys.exit("usage: python make_icon.py <out_dir> [preview.png]")
out = sys.argv[1]
preview = sys.argv[2] if len(sys.argv) > 2 else os.path.join(out, "preview.png")
os.makedirs(out, exist_ok=True)
S = 4; N = 512; W = N * S
def P(x, y): return (x * S, y * S)

def mask_poly(pts):
    m = Image.new("L", (W, W), 0); ImageDraw.Draw(m).polygon(pts, fill=255); return m
def vgrad(top, bottom, y0=0, y1=N):
    g = Image.new("RGBA", (W, W)); d = ImageDraw.Draw(g)
    for y in range(W):
        t = min(1, max(0, (y / S - y0) / (y1 - y0)))
        d.line([(0, y), (W, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bottom)) + (255,))
    return g
def fill(img, m, src): img.paste(src, (0, 0), m)
def shift(m, dx, dy): return ImageChops.offset(m, dx * S, dy * S)
def bevel(img, m, light=(255, 255, 255, 110), dark=(0, 0, 0, 120), off=5, blur=4):
    # highlight from top-left, shade from bottom-right, kept inside m
    hi = ImageChops.subtract(m, shift(m, off, off)).filter(ImageFilter.GaussianBlur(blur * S))
    sh = ImageChops.subtract(m, shift(m, -off, -off)).filter(ImageFilter.GaussianBlur(blur * S))
    hi = ImageChops.multiply(hi, m); sh = ImageChops.multiply(sh, m)
    img.paste(Image.new("RGBA", (W, W), light), (0, 0), hi.point(lambda v: v * light[3] // 255))
    img.paste(Image.new("RGBA", (W, W), dark), (0, 0), sh.point(lambda v: v * dark[3] // 255))

def shield(cx, top, w, h):
    hw = w / 2; pts = []
    # top edge: dips gently between the two shoulders
    for i in range(21):
        t = i / 20; x = cx - hw + w * t
        pts.append((x, top + 16 * abs(math.sin(math.pi * t))))
    side = h * 0.38
    pts.append((cx + hw, top + side))
    for i in range(1, 41):
        a = i / 40 * math.pi / 2
        pts.append((cx + hw * math.cos(a), top + side + (h - side) * math.sin(a)))
    for i in range(39, -1, -1):
        a = i / 40 * math.pi / 2
        pts.append((cx - hw * math.cos(a), top + side + (h - side) * math.sin(a)))
    return [P(x, y) for x, y in pts]

img = Image.new("RGBA", (W, W), (0, 0, 0, 0))
cx = 250
outline = shield(cx, 40, 344, 420)
rim = shield(cx, 50, 320, 398)
field = shield(cx, 78, 262, 336)
m_out, m_rim, m_field = mask_poly(outline), mask_poly(rim), mask_poly(field)

# drop shadow
sh = shift(m_out, 6, 12).filter(ImageFilter.GaussianBlur(10 * S))
img.paste(Image.new("RGBA", (W, W), (0, 0, 0, 255)), (0, 0), sh.point(lambda v: v * 170 // 255))
# dark outline
fill(img, m_out, Image.new("RGBA", (W, W), (24, 16, 10, 255)))
# gold rim
fill(img, m_rim, vgrad((255, 226, 120), (150, 88, 20), 50, 450))
bevel(img, m_rim, (255, 250, 210, 170), (60, 30, 0, 150), 6, 3)
# inner dark line, then steel field
fill(img, mask_poly(shield(cx, 72, 274, 350)), Image.new("RGBA", (W, W), (30, 22, 16, 255)))
fill(img, m_field, vgrad((176, 188, 204), (62, 70, 86), 78, 414))
bevel(img, m_field, (255, 255, 255, 120), (0, 0, 0, 140), 8, 6)
# rivets on the rim
d = ImageDraw.Draw(img)
for (x, y) in [(110, 70), (390, 70), (cx, 76 - 10), (92, 200), (408, 200), (150, 360), (350, 360)]:
    r = 9
    d.ellipse([P(x - r - 2, y - r - 2), P(x + r + 2, y + r + 2)], fill=(40, 24, 8, 255))
    d.ellipse([P(x - r, y - r), P(x + r, y + r)], fill=(214, 170, 80, 255))
    d.ellipse([P(x - r * 0.5 - 2, y - r * 0.6 - 2), P(x + r * 0.1, y - r * 0.05)], fill=(255, 245, 200, 255))

# glowing crack across the steel
crack = [(236, 84), (270, 150), (226, 214), (282, 282), (240, 352), (252, 404)]
c_pts = [P(x, y) for x, y in crack]
glow = Image.new("RGBA", (W, W), (0, 0, 0, 0)); gd = ImageDraw.Draw(glow)
gd.line(c_pts, fill=(255, 80, 20, 255), width=34 * S, joint="curve")
glow = glow.filter(ImageFilter.GaussianBlur(12 * S))
glow.putalpha(ImageChops.multiply(glow.getchannel("A"), m_field))
img.alpha_composite(glow)
cr = Image.new("RGBA", (W, W), (0, 0, 0, 0)); cd = ImageDraw.Draw(cr)
cd.line(c_pts, fill=(20, 6, 4, 255), width=20 * S, joint="curve")
cd.line(c_pts, fill=(255, 140, 40, 255), width=9 * S, joint="curve")
cd.line(c_pts, fill=(255, 235, 170, 255), width=3 * S, joint="curve")
cr.putalpha(ImageChops.multiply(cr.getchannel("A"), m_field))
img.alpha_composite(cr)

# gloss on the upper-left of the steel
gl = Image.new("L", (W, W), 0)
ImageDraw.Draw(gl).ellipse([P(60, -60), P(330, 230)], fill=255)
gl = ImageChops.multiply(gl.filter(ImageFilter.GaussianBlur(20 * S)), m_field)
img.paste(Image.new("RGBA", (W, W), (255, 255, 255, 255)), (0, 0), gl.point(lambda v: v * 55 // 255))

# badge bottom-right: red disc with a white down arrow (armor going down)
bx, by, br = 384, 392, 84
bd = Image.new("L", (W, W), 0); ImageDraw.Draw(bd).ellipse([P(bx - br, by - br), P(bx + br, by + br)], fill=255)
sh = shift(bd, 4, 8).filter(ImageFilter.GaussianBlur(8 * S))
img.paste(Image.new("RGBA", (W, W), (0, 0, 0, 255)), (0, 0), sh.point(lambda v: v * 170 // 255))
fill(img, bd, Image.new("RGBA", (W, W), (24, 8, 6, 255)))
inner = Image.new("L", (W, W), 0); ImageDraw.Draw(inner).ellipse([P(bx - br + 9, by - br + 9), P(bx + br - 9, by + br - 9)], fill=255)
fill(img, inner, vgrad((236, 60, 40), (120, 10, 10), by - br, by + br))
bevel(img, inner, (255, 200, 180, 150), (40, 0, 0, 150), 6, 4)
am = Image.new("L", (W, W), 0); ad = ImageDraw.Draw(am)
for dy in (-26, 14):
    ad.line([P(bx - 40, by + dy - 14), P(bx, by + dy + 22), P(bx + 40, by + dy - 14)], fill=255, width=20 * S, joint="curve")
    for x, y in ((bx - 40, by + dy - 14), (bx + 40, by + dy - 14), (bx, by + dy + 22)):
        ad.ellipse([P(x - 10, y - 10), P(x + 10, y + 10)], fill=255)
fill(img, shift(am, 0, 4).filter(ImageFilter.GaussianBlur(2 * S)), Image.new("RGBA", (W, W), (60, 0, 0, 255)))
fill(img, am, vgrad((255, 255, 255), (230, 214, 200), by - 50, by + 52))
gl = Image.new("L", (W, W), 0)
ImageDraw.Draw(gl).ellipse([P(bx - 70, by - 90), P(bx + 40, by - 10)], fill=255)
gl = ImageChops.multiply(gl.filter(ImageFilter.GaussianBlur(10 * S)), inner)
img.paste(Image.new("RGBA", (W, W), (255, 255, 255, 255)), (0, 0), gl.point(lambda v: v * 70 // 255))

img = img.resize((N, N), Image.LANCZOS)
img.save(os.path.join(out, "logo-512.png"))
img.resize((64, 64), Image.LANCZOS).save(os.path.join(out, "icon-64.png"))
# preview on CurseForge's dark card colour
prev = Image.new("RGBA", (N, N), (36, 36, 36, 255)); prev.alpha_composite(img)
prev.save(preview)
