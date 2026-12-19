"""L'abri (#60), avec ses états de dégâts.

    python3 -B tools/pixel-art/make_shelter.py [--sheet APERCU.png]

Nouveau style : l'abri vient désormais de make_shelter_v2.py ; ce script
n'écrit plus rien, --sheet montre l'ancien dessin.

Écrit dans assets/shared/buildings/ :
- shelter.png : une cave à demi enterrée, couverte d'un tertre de terre et
  d'herbe, une entrée en pierre sèche avec sa porte de planches, des
  marches, un conduit d'aération en rondins ;
- shelter_damaged.png : la terre du tertre arrachée par plaques ;
- shelter_burning.png : la porte et les rondins noircis (le jeu ajoute les
  flammes) ;
- shelter_ruin.png : le tertre effondré dans son trou, des pierres
  éparses.

Dessiné à la bonne taille (#125) : emprise de 3 × 3 tuiles de 128 × 64
pixels, 30 pixels par mètre en hauteur, affiché à l'échelle 1. Toile
420 × 340, centre de l'emprise en ANCHOR. Première version, à retoucher
dans l'atelier ; relancer ce script écrase les retouches. Affiche aussi la
zone de clic à recopier dans scenes/entities/shelter.gd.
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
TW, TH = 64, 32
PX_PER_M = 30.0

OUTLINE = (34, 24, 16, 255)
DIRT = (132, 104, 70, 255)
DIRT_DARK = (100, 78, 52, 255)
GRASS = (98, 150, 64, 255)
GRASS_LIGHT = (128, 176, 82, 255)
GRASS_DARK = (70, 116, 48, 255)
STONE = (156, 152, 142, 255)
STONE_LIGHT = (190, 186, 176, 255)
STONE_DARK = (108, 104, 96, 255)
WOOD = (118, 78, 42, 255)
WOOD_DARK = (80, 52, 28, 255)
HOLE = (30, 24, 20, 255)
CHAR = (40, 30, 24, 255)


def p(u, v, z=0.0):
    return (ANCHOR[0] + (u - v) * TW, ANCHOR[1] + (u + v) * TH - z * PX_PER_M)


def poly(d, pts, fill, outline=OUTLINE):
    d.polygon([tuple(map(round, q)) for q in pts], fill=fill, outline=outline)


def ground(d, rng):
    r = 1.45
    poly(d, [p(-r, -r), p(r, -r), p(r, r), p(-r, r)], DIRT, DIRT_DARK)
    for _ in range(240):
        x, y = p(rng.uniform(-1.4, 1.4), rng.uniform(-1.4, 1.4))
        d.rectangle([round(x), round(y), round(x) + 1, round(y)], fill=DIRT_DARK)


def mound_height(u, v, top=2.3, ru=1.25, rv=1.25):
    """Hauteur du tertre (m) en (u, v) : une demi-ellipse aplatie."""
    k = (u / ru) ** 2 + (v / rv) ** 2
    return top * math.sqrt(max(0.0, 1.0 - k)) if k < 1.0 else -1.0


def mound(d, rng, bare=0, soot=False):
    """Le tertre, dessiné en tranches de l'arrière vers l'avant ; de l'herbe
    dessus, la terre sur les flancs."""
    img = d._image
    px = img.load()
    # pour chaque pixel de la toile, on cherche le point du tertre le plus
    # en avant qui s'y projette (lancer de rayon simple, de l'avant vers l'arrière)
    patches = [(rng.uniform(-0.9, 0.9), rng.uniform(-0.9, 0.9), rng.uniform(0.25, 0.45)) for _ in range(bare)]
    for y in range(40, 260):
        for x in range(40, 380):
            # (x, y) = ANCHOR + ((u - v) * TW, (u + v) * TH - z * 30)
            a = (x - ANCHOR[0]) / TW  # u - v
            best = None
            # s = u + v, du plus en avant (grand) au plus en arrière
            s = 2.5
            while s > -2.5:
                u, v = (s + a) / 2.0, (s - a) / 2.0
                z = mound_height(u, v)
                if z >= 0.0:
                    sy = ANCHOR[1] + s * TH - z * PX_PER_M
                    if sy <= y:
                        best = (u, v, z)
                        break
                s -= 0.02
            if best is None:
                continue
            u, v, z = best
            # ombrage : la pente vers l'avant droit est éclairée
            dz_u = mound_height(u + 0.05, v) - z
            dz_v = mound_height(u, v + 0.05) - z
            light = -(dz_u * 0.6 + dz_v * 1.0)
            bare_here = any((u - bu) ** 2 + (v - bv) ** 2 < br ** 2 for (bu, bv, br) in patches)
            if bare_here:
                c = DIRT if light > -0.02 else DIRT_DARK
            elif z < 0.35:
                c = DIRT_DARK
            else:
                c = GRASS_LIGHT if light > 0.05 else (GRASS if light > -0.05 else GRASS_DARK)
                if rng.random() < 0.08:
                    c = GRASS_DARK
            if soot and z > 0.2:
                c = tuple(int(ch * 0.55) for ch in c[:3]) + (255,)
            px[x, y] = c


def entrance(d, soot=False):
    """L'entrée, sur la face avant gauche : un cadre de pierre sèche, la
    porte de planches, deux marches."""
    v = 1.05
    u0, u1 = -0.45, 0.25
    # le cadre de pierre
    poly(d, [p(u0 - 0.15, v, 0.0), p(u1 + 0.15, v, 0.0), p(u1 + 0.15, v, 1.9), p(u0 - 0.15, v, 1.9)], STONE)
    for z in (0.4, 0.8, 1.2, 1.6):
        d.line([tuple(map(round, p(u0 - 0.15, v, z))), tuple(map(round, p(u1 + 0.15, v, z)))], fill=STONE_DARK)
    # linteau
    poly(d, [p(u0 - 0.2, v + 0.02, 1.7), p(u1 + 0.2, v + 0.02, 1.7), p(u1 + 0.2, v + 0.02, 2.0),
             p(u0 - 0.2, v + 0.02, 2.0)], STONE_LIGHT)
    # la porte
    door = WOOD if not soot else CHAR
    poly(d, [p(u0, v + 0.01, 0.0), p(u1, v + 0.01, 0.0), p(u1, v + 0.01, 1.6), p(u0, v + 0.01, 1.6)], door)
    for k in range(1, 4):
        uk = u0 + (u1 - u0) * k / 4
        d.line([tuple(map(round, p(uk, v + 0.01, 0.0))), tuple(map(round, p(uk, v + 0.01, 1.6)))], fill=WOOD_DARK)
    # les marches
    for i, (vv, zz) in enumerate([(1.2, 0.0), (1.35, -0.0)]):
        poly(d, [p(u0, vv, 0.05), p(u1, vv, 0.05), p(u1, vv + 0.15, 0.05), p(u0, vv + 0.15, 0.05)],
             STONE_LIGHT if i == 0 else STONE)


def vent(d, soot=False):
    """Le conduit d'aération : un petit carré de rondins sur le tertre."""
    c = WOOD_DARK if not soot else CHAR
    for (du, dv) in [(0.0, 0.0), (0.18, 0.0), (0.0, 0.18), (0.18, 0.18)]:
        a = p(0.25 + du, -0.35 + dv, 2.1)
        b = p(0.25 + du, -0.35 + dv, 2.7)
        d.line([tuple(map(round, a)), tuple(map(round, b))], fill=c, width=4)
    poly(d, [p(0.22, -0.38, 2.7), p(0.46, -0.38, 2.7), p(0.46, -0.14, 2.7), p(0.22, -0.14, 2.7)], HOLE, c)


def stones(d, rng, n):
    for _ in range(n):
        x, y = p(rng.uniform(-1.3, 1.3), rng.uniform(-1.3, 1.3))
        r = rng.randint(3, 6)
        d.ellipse([round(x) - r, round(y) - r // 2 - 1, round(x) + r, round(y) + r // 2 + 1],
                  fill=rng.choice([STONE, STONE_DARK, STONE_LIGHT]), outline=OUTLINE)


def shelter(bare=0, soot=False, seed=60):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rng = random.Random(seed)
    ground(d, rng)
    mound(d, rng, bare, soot)
    vent(d, soot)
    entrance(d, soot)
    stones(d, rng, 5)
    return img


def ruin():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rng = random.Random(600)
    ground(d, rng)
    # le trou effondré
    pts = [p(1.0 * math.cos(a), 1.0 * math.sin(a)) for a in [i * math.tau / 24 for i in range(24)]]
    poly(d, pts, HOLE, DIRT_DARK)
    inner = [p(0.75 * math.cos(a), 0.75 * math.sin(a), -0.1) for a in [i * math.tau / 24 for i in range(24)]]
    poly(d, inner, DIRT_DARK, DIRT_DARK)
    # des mottes d'herbe et des poutres tombées
    for _ in range(10):
        x, y = p(rng.uniform(-0.8, 0.8), rng.uniform(-0.8, 0.8))
        d.ellipse([round(x) - 10, round(y) - 4, round(x) + 10, round(y) + 4], fill=GRASS_DARK, outline=OUTLINE)
    for _ in range(5):
        a = p(rng.uniform(-0.7, 0.7), rng.uniform(-0.7, 0.7), 0.1)
        b = (a[0] + rng.uniform(-40, 40), a[1] + rng.uniform(-10, 10))
        d.line([tuple(map(round, a)), tuple(map(round, b))], fill=CHAR, width=5)
    stones(d, rng, 14)
    return img


def hull(images):
    pts = set()
    for img in images:
        a = img.getchannel("A").load()
        for y in range(img.height):
            row = [x for x in range(img.width) if a[x, y] > 0]
            if row:
                pts.add((row[0], y))
                pts.add((row[-1] + 1, y))
    pts = sorted(pts)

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
    return [(x - ANCHOR[0], y - ANCHOR[1]) for (x, y) in lower[:-1] + upper[:-1]]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    out = {
        "shelter": shelter(),
        "shelter_damaged": shelter(bare=5),
        "shelter_burning": shelter(bare=7, soot=True),
        "shelter_ruin": ruin(),
    }
    # nouveau style : les dessins viennent de make_shelter_v2.py
    print("HIT_SPRITE", [f"Vector2({x:.1f}, {y:.1f})" for (x, y) in hull([out["shelter"], out["shelter_damaged"],
                                                                            out["shelter_burning"]])])
    print("HIT_RUIN", [f"Vector2({x:.1f}, {y:.1f})" for (x, y) in hull([out["shelter_ruin"]])])
    if "--sheet" in sys.argv:
        sheet = Image.new("RGBA", (W * 4, H), (70, 120, 60, 255))
        for i, name in enumerate(out):
            sheet.alpha_composite(out[name], (i * W, 0))
        sheet.save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
