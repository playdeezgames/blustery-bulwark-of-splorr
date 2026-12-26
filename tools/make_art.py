"""Composes the OpenGame page art. Usage: python3 -I tools/make_art.py DUMP_DIR OUT_DIR (see make_art.sh)."""
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHOTS = [
    ("shot-1-fight.png", "fight.ppm"),
    ("shot-2-town.png", "town-street.ppm"),
    ("shot-3-magic.png", "magic-bolt.ppm"),
    ("shot-4-pack.png", "supplies-inv.ppm"),
    ("shot-5-giant.png", "giant-up.ppm"),
]
W, H = 384, 216  # the banner is drawn at the game's own size, then enlarged 5x
BG, WALL, TITLE, WHITE, DIM, GUST = (26, 28, 44), (148, 176, 194), (115, 239, 247), (244, 244, 244), (148, 176, 194), (65, 166, 246)


# Pillow 12.1.1 here cannot enlarge with resize (the vault's Gotchas, November 15, 2026).
def scale(im, k):
    return im.transform((im.width * k, im.height * k), Image.AFFINE, (1 / k, 0, 0, 0, 1 / k, 0), Image.NEAREST)


def banner():
    sheet = Image.open(os.path.join(ROOT, "tools/data/urizen_onebit_tileset__v2d0.png")).convert("RGB")
    font = Image.open(os.path.join(ROOT, "tools/data/dbyte_1x.png")).convert("RGBA")
    img = Image.new("RGB", (W, H), BG)

    def block(x, y, k, color):
        img.paste(color, (x, y, x + k, y + k))

    def tile(col, row, x, y, k, color):
        for ty in range(12):
            for tx in range(12):
                if max(sheet.getpixel((13 * col + 1 + tx, 13 * row + 1 + ty))) > 0:
                    block(x + tx * k, y + ty * k, k, color)

    def text(s, y, k, color):
        x0 = (W - len(s) * 6 * k) // 2
        for i, ch in enumerate(s.encode("cp437")):
            for gy in range(8):
                for gx in range(6):
                    if font.getpixel(((ch % 16) * 6 + gx, (ch // 16) * 8 + gy))[3] > 0:
                        block(x0 + (i * 6 + gx) * k, y + gy * k, k, color)

    for i in range(W // 12):
        tile(0, 2, i * 12, 0, 1, WALL)
        tile(0, 2, i * 12, H - 12, 1, WALL)
    text("BLUSTERY", 24, 5, TITLE)
    text("BULWARK", 68, 5, TITLE)
    text("of SPLORR!!", 113, 2, WHITE)
    px = (W - 36) // 2
    tile(104, 0, px, 138, 3, WHITE)
    for gx, gy in ((56, 142), (92, 158), (128, 140), (232, 156), (268, 138), (304, 154)):
        tile(80, 34, gx, gy, 1, GUST)
    text("Sixteen windy floors. One blowhard.", 186, 1, DIM)
    return scale(img, 5)


dumps, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
for name, src in SHOTS:
    scale(Image.open(os.path.join(dumps, src)), 5).save(os.path.join(out, name), optimize=True)
banner().save(os.path.join(out, "banner.png"), optimize=True)
