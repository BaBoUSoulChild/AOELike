"""La hutte de la sorcière (#78), avec ses états de dégâts.

    python3 -B tools/pixel-art/make_witch_hut.py [--sheet APERCU.png]

Écrit dans assets/shared/buildings/ :
- witch_hut.png : une hutte ronde de clayonnage sous un toit de chaume
  pointu, une porte basse, et devant, un chaudron fumant sur son feu, un
  bâton à crâne et des herbes qui sèchent ;
- witch_hut_damaged.png : le chaume troué, des pieux arrachés ;
- witch_hut_burning.png : le chaume et les murs noircis (le jeu ajoute les
  flammes) ;
- witch_hut_ruin.png : un cercle de pieux brisés, un tas de chaume, le
  chaudron renversé.

Dessiné à la bonne taille (#125) : emprise de 2 × 2 tuiles de 128 × 64
pixels, 30 pixels par mètre en hauteur, affiché à l'échelle 1. Toile
300 × 300, centre de l'emprise en ANCHOR. Première version, à retoucher
dans l'atelier ; relancer ce script écrase les retouches. Affiche aussi la
zone de clic à recopier dans scenes/entities/witch_hut.gd.
"""

import math
import pathlib
import random
import sys

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets/shared/buildings"

W, H = 300, 300
ANCHOR = (150, 200)
TW, TH = 64, 32
PX_PER_M = 30.0

OUTLINE = (34, 24, 16, 255)
DIRT = (122, 98, 66, 255)
DIRT_DARK = (94, 74, 50, 255)
WATTLE = (128, 92, 56, 255)
WATTLE_DARK = (92, 64, 38, 255)
WATTLE_LIGHT = (160, 120, 76, 255)
STAKE = (84, 58, 34, 255)
THATCH = (186, 156, 84, 255)
THATCH_DARK = (146, 116, 56, 255)
THATCH_LIGHT = (214, 186, 112, 255)
DOOR = (44, 30, 22, 255)
IRON = (40, 40, 46, 255)
IRON_LIGHT = (86, 86, 96, 255)
BREW = (96, 196, 88, 255)
BREW_LIGHT = (170, 236, 140, 255)
FIRE = (236, 132, 40, 255)
FIRE_LIGHT = (252, 214, 96, 255)
BONE = (226, 218, 196, 255)
HERB = (88, 120, 58, 255)
CHAR = (40, 32, 26, 255)
CHAR_LIGHT = (70, 58, 48, 255)

# la hutte : centre (en tuiles), rayon (tuiles), hauteur des murs et du toit (m)
HUT_C = (-0.2, -0.2)
HUT_R = 0.52
WALL_H = 1.5
ROOF_R = 0.66
ROOF_H = 2.1
CAULDRON = (0.7, 0.2)


def p(u, v, z=0.0):
    return (ANCHOR[0] + (u - v) * TW, ANCHOR[1] + (u + v) * TH - z * PX_PER_M)


def poly(d, pts, fill, outline=OUTLINE):
    d.polygon([tuple(map(round, q)) for q in pts], fill=fill, outline=outline)


def ring(c, r, z, a0=0.0, a1=2 * math.pi, n=48):
    """Points d'un cercle de rayon r (tuiles) autour de c, à la hauteur z,
    de l'angle a0 à a1 (angle de l'ellipse à l'écran : 0 à droite, pi/2
    devant)."""
    cx, cy = p(c[0], c[1], z)
    ax, ay = r * TW * math.sqrt(2), r * TH * math.sqrt(2)
    return [(cx + ax * math.cos(a0 + (a1 - a0) * i / n), cy + ay * math.sin(a0 + (a1 - a0) * i / n))
            for i in range(n + 1)]


def ground(d, rng):
    r = 0.95
    poly(d, [p(-r, -r), p(r, -r), p(r, r), p(-r, r)], DIRT, DIRT_DARK)
    for _ in range(140):
        x, y = p(rng.uniform(-0.9, 0.9), rng.uniform(-0.9, 0.9))
        d.rectangle([round(x), round(y), round(x) + 1, round(y)], fill=DIRT_DARK)


def walls(d, rng, holes=0, soot=False):
    front_bot = ring(HUT_C, HUT_R, 0.0, 0.0, math.pi)
    front_top = ring(HUT_C, HUT_R, WALL_H, 0.0, math.pi)
    base = CHAR if soot else WATTLE
    poly(d, front_bot + front_top[::-1], base)
    # le clayonnage : des bandes tressées, des pieux verticaux
    for k in range(1, 6):
        z = WALL_H * k / 6.0
        pts = ring(HUT_C, HUT_R, z, 0.05, math.pi - 0.05)
        d.line([tuple(map(round, q)) for q in pts], fill=CHAR_LIGHT if soot else WATTLE_DARK, width=1)
        if not soot:
            pts2 = ring(HUT_C, HUT_R, z + 0.12, 0.2, math.pi - 0.2)
            d.line([tuple(map(round, q)) for q in pts2], fill=WATTLE_LIGHT, width=1)
    for i in range(1, 12):
        a = math.pi * i / 12.0
        if holes and rng.random() < 0.25 * holes:
            continue
        b = ring(HUT_C, HUT_R, 0.0, a, a, 1)[0]
        t = ring(HUT_C, HUT_R, WALL_H + 0.15, a, a, 1)[0]
        d.line([tuple(map(round, b)), tuple(map(round, t))], fill=CHAR if soot else STAKE, width=2)
    # la porte basse, un peu à gauche
    a0, a1 = math.pi * 0.52, math.pi * 0.70
    db = ring(HUT_C, HUT_R, 0.0, a0, a1, 6)
    dt = ring(HUT_C, HUT_R, 1.05, a0, a1, 6)
    poly(d, db + dt[::-1], DOOR)
    # des herbes qui sèchent, accrochées sous l'avant-toit
    for a in (0.25, 0.38, 0.9, 1.0):
        x, y = ring(HUT_C, HUT_R + 0.02, WALL_H - 0.05, math.pi * a, math.pi * a, 1)[0]
        d.line([(round(x), round(y)), (round(x), round(y) + 9)], fill=HERB, width=2)
        d.point((round(x) - 1, round(y) + 9), fill=HERB)


def roof(d, rng, holes=0, soot=False):
    apex = p(HUT_C[0], HUT_C[1], WALL_H + ROOF_H)
    eave = ring(HUT_C, ROOF_R, WALL_H - 0.15, 0.0, math.pi)
    back = ring(HUT_C, ROOF_R, WALL_H - 0.15, math.pi, 2 * math.pi)
    base = CHAR if soot else THATCH
    poly(d, [apex] + eave, base)
    # le chaume : des traits depuis la pointe
    for i in range(0, 25):
        q = eave[i * 2]
        col = (CHAR_LIGHT if soot else (THATCH_DARK if i % 3 == 0 else THATCH_LIGHT))
        d.line([tuple(map(round, apex)), tuple(map(round, q))], fill=col, width=1)
    # le bord du chaume, épais et sombre
    d.line([tuple(map(round, q)) for q in eave], fill=CHAR if soot else THATCH_DARK, width=3)
    d.line([tuple(map(round, q)) for q in eave], fill=OUTLINE, width=1)
    # la pointe : un petit bouquet ficelé
    ax, ay = apex
    d.line([(round(ax), round(ay)), (round(ax) + 3, round(ay) - 9)], fill=STAKE, width=2)
    del back
    # des trous dans le chaume
    for _ in range(holes * 4):
        t = rng.uniform(0.3, 0.85)
        a = rng.uniform(0.15, 0.85) * math.pi
        e = ring(HUT_C, ROOF_R, WALL_H - 0.15, a, a, 1)[0]
        x = apex[0] + (e[0] - apex[0]) * t
        y = apex[1] + (e[1] - apex[1]) * t
        r = rng.randint(4, 7)
        d.ellipse([x - r, y - r * 0.7, x + r, y + r * 0.7], fill=DOOR, outline=THATCH_DARK)


def cauldron(d, rng, lit=True, tipped=False):
    cx, cy = p(*CAULDRON)
    if tipped:
        d.ellipse([cx - 14, cy - 12, cx + 12, cy + 6], fill=IRON, outline=OUTLINE)
        d.ellipse([cx + 4, cy - 10, cx + 16, cy + 2], fill=CHAR, outline=OUTLINE)
        d.ellipse([cx + 12, cy - 2, cx + 30, cy + 6], fill=(70, 120, 60, 255))
        return
    # le feu, sous le chaudron
    if lit:
        for dx, h, col in ((-8, 10, FIRE), (0, 14, FIRE), (8, 9, FIRE), (-3, 8, FIRE_LIGHT), (4, 7, FIRE_LIGHT)):
            d.polygon([(cx + dx - 4, cy + 2), (cx + dx + 4, cy + 2), (cx + dx, cy + 2 - h)], fill=col)
    # les bûches
    d.line([(cx - 14, cy + 4), (cx + 12, cy - 1)], fill=STAKE, width=3)
    d.line([(cx - 12, cy - 1), (cx + 14, cy + 4)], fill=STAKE, width=3)
    # le pot, ventru, puis son bord et le breuvage vert
    top = cy - 22
    d.ellipse([cx - 17, top - 2, cx + 17, top + 26], fill=IRON, outline=OUTLINE)
    d.arc([cx - 13, top + 2, cx + 9, top + 22], 120, 200, fill=IRON_LIGHT, width=2)
    d.ellipse([cx - 15, top - 6, cx + 15, top + 6], fill=IRON, outline=OUTLINE)
    d.ellipse([cx - 12, top - 4, cx + 12, top + 4], fill=BREW)
    for _ in range(4):
        bx = cx + rng.randint(-8, 8)
        by = top + rng.randint(-2, 1)
        d.ellipse([bx - 2, by - 1, bx + 2, by + 1], fill=BREW_LIGHT)
    if lit:
        # la fumée verdâtre qui monte
        for i, (dx, r) in enumerate(((-2, 5), (4, 6), (-3, 7), (3, 8))):
            y = top - 10 - i * 11
            d.ellipse([cx + dx - r, y - r, cx + dx + r, y + r], fill=(196, 214, 186, 150 - i * 30))


def skull_staff(d):
    x, y = p(0.75, -0.35)
    d.line([(round(x), round(y)), (round(x) + 2, round(y) - 46)], fill=STAKE, width=3)
    sx, sy = x + 2, y - 50
    d.ellipse([sx - 6, sy - 6, sx + 6, sy + 5], fill=BONE, outline=OUTLINE)
    d.rectangle([sx - 3, sy + 3, sx + 3, sy + 7], fill=BONE, outline=OUTLINE)
    d.point((round(sx) - 2, round(sy)), fill=OUTLINE)
    d.point((round(sx) + 2, round(sy)), fill=OUTLINE)


def back_walls(d, soot=False):
    """L'arrière de la hutte, vu par-dessus le toit : rien (le toit le cache)."""


def draw(state):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rng = random.Random(78)
    ground(d, rng)
    if state == "ruin":
        # un cercle de pieux brisés, un tas de chaume
        for i in range(16):
            a = 2 * math.pi * i / 16
            b = ring(HUT_C, HUT_R, 0.0, a, a, 1)[0]
            t = ring(HUT_C, HUT_R, rng.uniform(0.15, 0.5), a, a, 1)[0]
            d.line([tuple(map(round, b)), tuple(map(round, t))], fill=CHAR, width=3)
        cx, cy = p(*HUT_C)
        d.ellipse([cx - 52, cy - 20, cx + 52, cy + 18], fill=THATCH_DARK, outline=OUTLINE)
        for _ in range(40):
            x = cx + rng.uniform(-46, 46)
            y = cy + rng.uniform(-14, 12)
            d.line([(round(x), round(y)), (round(x) + rng.randint(-6, 6), round(y) + rng.randint(-3, 3))],
                   fill=CHAR if rng.random() < 0.5 else THATCH, width=1)
        cauldron(d, rng, lit=False, tipped=True)
        return img
    soot = state == "burning"
    holes = 2 if state in ("damaged", "burning") else 0
    walls(d, rng, holes=holes, soot=soot)
    roof(d, rng, holes=holes, soot=soot)
    skull_staff(d)
    cauldron(d, rng, lit=not soot)
    return img


def hull(img):
    """Enveloppe convexe des pixels opaques, en coordonnées locales (centre
    de l'emprise en 0, 0), pour la zone de clic."""
    pts = [(x, y) for y in range(img.height) for x in range(img.width) if img.getpixel((x, y))[3] > 40]
    pts = sorted(set(pts))

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    lower, upper = [], []
    for q in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], q) <= 0:
            lower.pop()
        lower.append(q)
    for q in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], q) <= 0:
            upper.pop()
        upper.append(q)
    h = lower[:-1] + upper[:-1]
    # simplifie : garde un point sur trois au plus 12
    step = max(1, len(h) // 12)
    return [(x - ANCHOR[0], y - ANCHOR[1]) for x, y in h[::step]]


def main():
    names = {"intact": "witch_hut.png", "damaged": "witch_hut_damaged.png",
             "burning": "witch_hut_burning.png", "ruin": "witch_hut_ruin.png"}
    imgs = {}
    for state, name in names.items():
        imgs[state] = draw(state)
        imgs[state].save(OUT / name)
    for state in ("intact", "ruin"):
        pts = ", ".join("Vector2(%.1f, %.1f)" % q for q in hull(imgs[state]))
        print("%s : [%s]" % (state, pts))
    if "--sheet" in sys.argv:
        out = pathlib.Path(sys.argv[sys.argv.index("--sheet") + 1])
        sheet = Image.new("RGBA", (W * 4, H), (90, 140, 70, 255))
        for i, state in enumerate(names):
            sheet.alpha_composite(imgs[state], (i * W, 0))
        sheet.save(out)


if __name__ == "__main__":
    main()
