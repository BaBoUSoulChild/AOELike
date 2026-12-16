"""Les camps de récolte (#135) : le camp de bûcheron et le camp de mineur,
avec leurs états de dégâts.

    python3 tools/pixel-art/make_camps.py [--sheet APERCU.png]

Écrit dans assets/shared/buildings/ :
- lumber_camp.png : un appentis de planches sur quatre poteaux, un chevalet
  de sciage dessous, une pile de rondins devant, un billot et sa hache ;
- mining_camp.png : le même appentis, des caisses d'outils dessous, une
  brouette d'or, un tas de blocs de pierre, des pics appuyés ;
- *_damaged.png : planches du toit arrachées ; *_burning.png : suie et
  trous plus grands (le jeu ajoute les flammes) ; *_ruin.png : poteaux
  calcinés et débris.

Dessinés à la bonne taille (#125) : emprise de 3 × 3 tuiles de 128 × 64
pixels, 30 pixels par mètre en hauteur, affichés à l'échelle 1. Toile
420 × 340, centre de l'emprise en ANCHOR. Premières versions, à retoucher
dans l'atelier (tools/pixel-editor) ; relancer ce script écrase les
retouches.
"""

import math
import pathlib
import random
import sys

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets/shared/buildings"

W, H = 420, 340
ANCHOR = (210, 230)
TW, TH = 64, 32      # demi-tuile
PX_PER_M = 30.0
M_PER_TILE = 3.0

OUTLINE = (34, 24, 16, 255)
DIRT = (132, 104, 70, 255)
DIRT_DARK = (108, 84, 56, 255)
SAWDUST = (206, 178, 120, 255)
GRAVEL = (128, 124, 118, 255)
POST = (96, 62, 34, 255)
POST_SHADE = (70, 44, 24, 255)
PLANK = (150, 104, 58, 255)
PLANK_LIGHT = (176, 128, 74, 255)
PLANK_DARK = (112, 76, 42, 255)
BARK = (92, 64, 40, 255)
BARK_DARK = (66, 46, 28, 255)
WOOD_END = (214, 176, 116, 255)
RING = (176, 136, 82, 255)
IRON = (120, 124, 130, 255)
IRON_DARK = (72, 76, 82, 255)
GOLD = (236, 196, 60, 255)
GOLD_DARK = (176, 132, 30, 255)
STONE = (164, 160, 152, 255)
STONE_LIGHT = (196, 192, 184, 255)
STONE_DARK = (116, 112, 106, 255)
CHAR = (40, 30, 24, 255)


def p(u, v, z=0.0):
    """Un point de l'emprise (u, v en tuiles depuis son centre, z en mètres)
    sur la toile."""
    return (ANCHOR[0] + (u - v) * TW, ANCHOR[1] + (u + v) * TH - z * PX_PER_M)


def poly(d, pts, fill, outline=OUTLINE):
    d.polygon([tuple(map(round, q)) for q in pts], fill=fill, outline=outline)


def box(d, u, v, du, dv, z0, z1, top, left, right):
    """Un pavé : base (u, v) - (u + du, v + dv), de z0 à z1 mètres. On voit
    le dessus, la face avant gauche (v + dv) et la face avant droite (u + du)."""
    poly(d, [p(u, v + dv, z0), p(u + du, v + dv, z0), p(u + du, v + dv, z1), p(u, v + dv, z1)], left)
    poly(d, [p(u + du, v, z0), p(u + du, v + dv, z0), p(u + du, v + dv, z1), p(u + du, v, z1)], right)
    poly(d, [p(u, v, z1), p(u + du, v, z1), p(u + du, v + dv, z1), p(u, v + dv, z1)], top)


def ground(d, rng, speck):
    """Le sol battu du camp, un peu en retrait du bord de l'emprise."""
    r = 1.42
    pts = [p(-r, -r), p(r, -r), p(r, r), p(-r, r)]
    poly(d, pts, DIRT, DIRT_DARK)
    for _ in range(260):
        u, v = rng.uniform(-1.35, 1.35), rng.uniform(-1.35, 1.35)
        x, y = p(u, v)
        c = speck if rng.random() < 0.6 else DIRT_DARK
        d.rectangle([round(x), round(y), round(x) + 1, round(y)], fill=c)


def shed(d, rng, holes=0, soot=False):
    """L'appentis : quatre poteaux au fond du camp, un toit de planches qui
    penche vers l'avant (2,6 m au fond, 2 m devant)."""
    u0, u1, v0, v1 = -1.3, 0.5, -1.3, -0.2
    back, front = 2.7, 2.0
    for (u, v) in [(u0, v0), (u1, v0)]:
        box(d, u, v, 0.08, 0.08, 0, back, POST, POST_SHADE, POST)
    for (u, v) in [(u0, v1), (u1, v1)]:
        box(d, u, v, 0.08, 0.08, 0, front, POST, POST_SHADE, POST)
    # le toit, en planches le long de la pente (de v0 à v1)
    n = 9
    for i in range(n):
        ua = u0 - 0.1 + (u1 - u0 + 0.28) * i / n
        ub = u0 - 0.1 + (u1 - u0 + 0.28) * (i + 1) / n
        if i in holes:
            continue
        c = PLANK_LIGHT if i % 3 == 0 else (PLANK if i % 3 == 1 else PLANK_DARK)
        poly(d, [p(ua, v0 - 0.1, back + 0.05), p(ub, v0 - 0.1, back + 0.05),
                 p(ub, v1 + 0.2, front - 0.1), p(ua, v1 + 0.2, front - 0.1)], c)
    # tranche du toit, côté droit
    poly(d, [p(u1 + 0.18, v0 - 0.1, back + 0.05), p(u1 + 0.18, v1 + 0.2, front - 0.1),
             p(u1 + 0.18, v1 + 0.2, front - 0.22), p(u1 + 0.18, v0 - 0.1, back - 0.07)], PLANK_DARK)
    if soot:
        # la suie noircit le toit (sans déborder sur le vide)
        sx, sy = p((u0 + u1) / 2, (v0 + v1) / 2, 2.4)
        px = d._image.load()
        for y in range(round(sy - 26), round(sy + 26)):
            for x in range(round(sx - 64), round(sx + 64)):
                if ((x - sx) / 64) ** 2 + ((y - sy) / 26) ** 2 <= 1.0:
                    r, g, b, a = px[x, y]
                    if a:
                        px[x, y] = (r // 2, g // 2, b // 2, a)


def log(d, u, v, length, radius, along_u=False):
    """Un rondin couché, vu de côté, avec son bout clair."""
    rz = radius
    if along_u:
        a, b = p(u, v, rz), p(u + length, v, rz)
    else:
        a, b = p(u, v, rz), p(u, v + length, rz)
    rpx = rz * PX_PER_M
    # le flanc
    dx, dy = b[0] - a[0], b[1] - a[1]
    nx, ny = 0, rpx
    poly(d, [(a[0] - nx, a[1] - ny), (b[0] - nx, b[1] - ny), (b[0] + nx, b[1] + ny), (a[0] + nx, a[1] + ny)], BARK)
    d.line([(a[0], a[1] - ny * 0.3), (b[0], b[1] - ny * 0.3)], fill=BARK_DARK)
    # le bout, côté vu (l'extrémité la plus basse à l'écran)
    e = b if b[1] >= a[1] else a
    w = rpx * 0.75
    d.ellipse([e[0] - w, e[1] - rpx, e[0] + w, e[1] + rpx], fill=WOOD_END, outline=OUTLINE)
    d.ellipse([e[0] - w * 0.45, e[1] - rpx * 0.5, e[0] + w * 0.45, e[1] + rpx * 0.5], outline=RING)


def log_pile(d, u, v):
    """Une pile de rondins de 3 m, en trois rangs."""
    r = 0.22
    rows = [(0, 5), (1, 4), (2, 3)]
    for level, count in rows:
        for i in range(count):
            uu = u + (i + level * 0.5) * (2 * r / M_PER_TILE) * 1.05
            z = level * r * 1.7
            a = p(uu, v, z + r)
            # rangs du haut décalés à l'écran par la hauteur
            log_at(d, uu, v, 1.0, r, z)


def log_at(d, u, v, length, r, z):
    a = p(u, v, z + r)
    b = p(u, v + length, z + r)
    rpx = r * PX_PER_M
    poly(d, [(a[0], a[1] - rpx), (b[0], b[1] - rpx), (b[0], b[1] + rpx), (a[0], a[1] + rpx)], BARK)
    d.line([(a[0], a[1] - rpx * 0.35), (b[0], b[1] - rpx * 0.35)], fill=BARK_DARK)
    w = rpx * 0.8
    d.ellipse([b[0] - w, b[1] - rpx, b[0] + w, b[1] + rpx], fill=WOOD_END, outline=OUTLINE)
    d.ellipse([b[0] - w * 0.45, b[1] - rpx * 0.5, b[0] + w * 0.45, b[1] + rpx * 0.5], outline=RING)


def sawhorse(d, u, v):
    for du in (0.0, 0.5):
        a, b = p(u + du, v - 0.12, 0), p(u + du, v + 0.12, 0)
        t = p(u + du, v, 0.9)
        d.line([a, t], fill=POST_SHADE, width=3)
        d.line([b, t], fill=POST, width=3)
    log_at(d, u - 0.1, v - 0.02, 0.05, 0.14, 0.82)
    d.line([p(u - 0.1, v, 1.0), p(u + 0.7, v, 1.0)], fill=BARK, width=7)
    d.line([p(u - 0.1, v, 1.08), p(u + 0.7, v, 1.08)], fill=BARK_DARK, width=1)


def chopping_block(d, u, v):
    box(d, u, v, 0.14, 0.14, 0, 0.55, WOOD_END, BARK, BARK_DARK)
    top = p(u + 0.07, v + 0.07, 0.55)
    d.line([top, (top[0] + 14, top[1] - 22)], fill=POST, width=3)
    d.polygon([(top[0] + 10, top[1] - 26), (top[0] + 22, top[1] - 22), (top[0] + 18, top[1] - 14)], fill=IRON, outline=OUTLINE)


def crate(d, u, v, s=0.22, h=0.6):
    box(d, u, v, s, s, 0, h, PLANK_LIGHT, PLANK, PLANK_DARK)
    a, b = p(u, v + s, h * 0.5), p(u + s, v + s, h * 0.5)
    d.line([a, b], fill=PLANK_DARK)


def wheelbarrow(d, u, v, load):
    # caisse
    box(d, u, v, 0.32, 0.2, 0.25, 0.6, PLANK_DARK, PLANK, PLANK_DARK)
    # roue devant
    c = p(u + 0.4, v + 0.1, 0.18)
    d.ellipse([c[0] - 9, c[1] - 9, c[0] + 9, c[1] + 9], fill=POST_SHADE, outline=OUTLINE)
    d.ellipse([c[0] - 3, c[1] - 3, c[0] + 3, c[1] + 3], fill=IRON)
    # brancards
    d.line([p(u, v + 0.02, 0.5), p(u - 0.25, v + 0.02, 0.55)], fill=POST, width=3)
    d.line([p(u, v + 0.18, 0.5), p(u - 0.25, v + 0.18, 0.55)], fill=POST, width=3)
    # le chargement
    top = p(u + 0.16, v + 0.1, 0.62)
    rng = random.Random(5)
    for _ in range(16):
        x = top[0] + rng.uniform(-20, 20)
        y = top[1] + rng.uniform(-8, 4)
        r = rng.uniform(2.5, 4.5)
        d.ellipse([x - r, y - r, x + r, y + r], fill=load[rng.randrange(len(load))], outline=OUTLINE)


def stone_pile(d, u, v):
    blocks = [(0, 0, 0), (0.22, 0, 0), (0, 0.22, 0), (0.22, 0.22, 0), (0.1, 0.1, 0.42)]
    for (du, dv, z) in blocks:
        box(d, u + du, v + dv, 0.2, 0.2, z, z + 0.42, STONE_LIGHT, STONE, STONE_DARK)


def pickaxe(d, base, lean):
    x, y = base
    tx, ty = x + lean, y - 44
    d.line([(x, y), (tx, ty)], fill=POST, width=3)
    d.line([(tx - 10, ty + 3), (tx + 10, ty - 3)], fill=IRON_DARK, width=3)


def lumber(holes=(), soot=False):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rng = random.Random(135)
    ground(d, rng, SAWDUST)
    shed(d, rng, holes, soot)
    sawhorse(d, -0.9, -0.75)
    log_pile(d, -0.9, 0.2)
    chopping_block(d, 0.75, 0.55)
    # copeaux autour du billot
    for _ in range(40):
        x, y = p(0.82 + rng.uniform(-0.3, 0.3), 0.62 + rng.uniform(-0.3, 0.3))
        d.point((round(x), round(y)), fill=WOOD_END)
    return img


def mining(holes=(), soot=False):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rng = random.Random(136)
    ground(d, rng, GRAVEL)
    # sous l'appentis, avant son toit
    crate(d, -1.1, -1.0)
    crate(d, -0.8, -1.0, 0.2, 0.45)
    crate(d, -0.2, -0.8, 0.24, 0.5)
    shed(d, rng, holes, soot)
    pickaxe(d, p(0.45, -0.25), 8)
    pickaxe(d, p(0.45, -0.15), 14)
    stone_pile(d, -1.0, 0.45)
    wheelbarrow(d, 0.55, 0.45, [GOLD, GOLD, GOLD_DARK, STONE])
    return img


def ruin(kind):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rng = random.Random(137)
    ground(d, rng, CHAR)
    for (u, v, h) in [(-1.3, -1.3, 1.2), (0.5, -1.3, 0.7), (-1.3, -0.2, 0.5)]:
        box(d, u, v, 0.08, 0.08, 0, h, CHAR, CHAR, (60, 46, 34, 255))
    for _ in range(14):
        u, v = rng.uniform(-1.2, 1.0), rng.uniform(-1.2, 1.0)
        a = p(u, v, 0.05)
        b = (a[0] + rng.uniform(-24, 24), a[1] + rng.uniform(-6, 6))
        d.line([a, b], fill=CHAR, width=4)
    if kind == "lumber":
        log_at(d, -0.6, 0.3, 0.8, 0.2, 0.0)
    else:
        stone_pile(d, -1.0, 0.45)
    return img


def darken(img, k):
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a:
                px[x, y] = (int(r * k), int(g * k), int(b * k), a)
    return img


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    out = {}
    for name, make in [("lumber_camp", lumber), ("mining_camp", mining)]:
        kind = "lumber" if name == "lumber_camp" else "mining"
        out[name] = make()
        out[name + "_damaged"] = make(holes=(2, 6))
        out[name + "_burning"] = darken(make(holes=(1, 2, 5, 6, 7), soot=True), 0.8)
        out[name + "_ruin"] = ruin(kind)
    for name, img in out.items():
        img.save(OUT / (name + ".png"))
    if "--sheet" in sys.argv:
        sheet = Image.new("RGBA", (W * 4, H * 2), (70, 120, 60, 255))
        for i, name in enumerate(out):
            sheet.alpha_composite(out[name], ((i % 4) * W, (i // 4) * H))
        sheet.save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
