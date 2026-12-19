"""Dessins du chantier (#53) : les fondations, puis l'échafaudage.

Un chantier d'une tuile passe par deux dessins avant le bâtiment terminé :
- site_foundation.png : la terre creusée, un muret de pierres sèches, les
  poutres de base posées dessus, des piquets aux coins, des planches et des
  pierres en tas ;
- site_scaffold.png : le soubassement monté, la charpente (poteaux, sablières,
  écharpes), un plancher d'échafaudage devant et une échelle.

Même échelle que le Town Center (0,6) : l'emprise d'une tuile (128 × 64 à
l'écran) fait 213 × 107 pixels de dessin. Le centre de l'emprise est au point
ANCHOR du dessin ; le jeu le place sur le centre de la tuile
(Building.SITE_OFFSET). Palette tirée de town_center.png.

    python3 -B tools/pixel-art/make_construction_site.py [--sheet chemin.png]

Nouveau style : le chantier vient désormais de make_construction_site_v2.py
(un dessin par taille d'emprise, échelle 1) ; ce script n'écrit plus rien,
--sheet montre l'ancien dessin.
"""

import pathlib
import random
import sys

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets/shared/buildings"

W, H = 220, 220
ANCHOR = (110, 160)
HW, HH = 106, 53  # demi-emprise d'une tuile, en pixels du dessin

# Palette du Town Center
OUTLINE = (30, 22, 16, 255)
STONE = (156, 149, 138, 255)
STONE_LIGHT = (201, 194, 180, 255)
STONE_DARK = (110, 106, 98, 255)
STONE_SHADE = (94, 90, 84, 255)
MORTAR = (60, 58, 52, 255)
WOOD = (106, 66, 34, 255)
WOOD_LIGHT = (138, 90, 43, 255)
WOOD_DARK = (74, 44, 22, 255)
PLANK = (168, 148, 110, 255)
PLANK_DARK = (122, 79, 38, 255)
EARTH = (118, 86, 54, 255)
EARTH_DARK = (92, 66, 40, 255)
EARTH_LIGHT = (140, 106, 68, 255)
ROPE = (212, 192, 154, 255)
SHADOW = (0, 0, 0, 60)


def P(a, b, z=0.0):
    """Point au sol (a, b dans [0, 1] le long des deux bords de l'emprise,
    depuis le coin du haut), relevé de z pixels."""
    top = (ANCHOR[0], ANCHOR[1] - HH)
    x = top[0] + a * HW - b * HW
    y = top[1] + a * HH + b * HH - z
    return (round(x), round(y))


def quad(d, pts, fill, outline=OUTLINE):
    d.polygon(pts, fill=fill, outline=outline)


def box(d, a0, b0, a1, b1, z0, z1, top, left, right, outline=OUTLINE):
    """Pavé posé sur l'emprise : faces visibles (dessus, face gauche-avant
    le long de b = b1, face droite-avant le long de a = a1)."""
    # face gauche : de (a0, b1) à (a1, b1)
    quad(d, [P(a0, b1, z0), P(a1, b1, z0), P(a1, b1, z1), P(a0, b1, z1)], left, outline)
    # face droite : de (a1, b0) à (a1, b1)
    quad(d, [P(a1, b0, z0), P(a1, b1, z0), P(a1, b1, z1), P(a1, b0, z1)], right, outline)
    quad(d, [P(a0, b0, z1), P(a1, b0, z1), P(a1, b1, z1), P(a0, b1, z1)], top, outline)


def beam_a(d, b, a0, a1, z, t=0.035, h=4, col=WOOD, side=WOOD_DARK):
    """Poutre couchée le long de l'axe a, à la position b."""
    box(d, a0, b - t, a1, b + t, z, z + h, col, side, side)


def beam_b(d, a, b0, b1, z, t=0.035, h=4, col=WOOD, side=WOOD_DARK):
    box(d, a - t, b0, a + t, b1, z, z + h, col, side, side)


def post(d, a, b, z0, z1, t=0.03, col=WOOD_LIGHT, side=WOOD_DARK):
    box(d, a - t, b - t, a + t, b + t, z0, z1, col, col, side)


def noise_fill(img, poly_mask, colors, rng, density=0.18):
    px = img.load()
    for (x, y) in poly_mask:
        if rng.random() < density:
            px[x, y] = rng.choice(colors)


def mask_points(pts):
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    mp = m.load()
    return [(x, y) for y in range(H) for x in range(W) if mp[x, y]]


def stones_on_face(img, rng, face, rows=2):
    """Joints de pierres sur une face (quadrilatère) : quelques traits."""
    d = ImageDraw.Draw(img)
    (x0, y0), (x1, y1), (x2, y2), (x3, y3) = face
    for r in range(1, rows):
        t = r / rows
        a = (x0 + (x3 - x0) * t, y0 + (y3 - y0) * t)
        b = (x1 + (x2 - x1) * t, y1 + (y2 - y1) * t)
        d.line([a, b], fill=MORTAR)
    # joints verticaux décalés
    n = 9
    for i in range(1, n):
        for r in range(rows):
            u = (i + (0.5 if r % 2 else 0.0) + rng.uniform(-0.15, 0.15)) / n
            if u >= 1.0:
                continue
            t0, t1 = r / rows, (r + 1) / rows
            pa = (x0 + (x1 - x0) * u, y0 + (y1 - y0) * u)
            pd = (x3 + (x2 - x3) * u, y3 + (y2 - y3) * u)
            p0 = (pa[0] + (pd[0] - pa[0]) * t0, pa[1] + (pd[1] - pa[1]) * t0)
            p1 = (pa[0] + (pd[0] - pa[0]) * t1, pa[1] + (pd[1] - pa[1]) * t1)
            d.line([p0, p1], fill=MORTAR)


def ground(img, rng):
    d = ImageDraw.Draw(img)
    pts = [P(0.04, 0.04), P(0.96, 0.04), P(0.96, 0.96), P(0.04, 0.96)]
    quad(d, pts, EARTH, EARTH_DARK)
    noise_fill(img, mask_points(pts), [EARTH_DARK, EARTH_LIGHT], rng, 0.22)


def footing(img, d, rng, z1):
    """Muret de pierres sèches tout autour, de hauteur z1 : les deux murets
    du fond d'abord, puis ceux de devant."""
    t = 0.07
    # fond : le long de b = 0 et de a = 0
    box(d, 0.0, 0.0, 1.0, t, 0, z1, STONE_LIGHT, STONE, STONE_DARK)
    box(d, 0.0, 0.0, t, 1.0, 0, z1, STONE_LIGHT, STONE, STONE_DARK)
    # devant : le long de a = 1 (à droite) puis de b = 1 (à gauche)
    box(d, 1.0 - t, 0.0, 1.0, 1.0, 0, z1, STONE_LIGHT, STONE, STONE_DARK)
    box(d, 0.0, 1.0 - t, 1.0, 1.0, 0, z1, STONE_LIGHT, STONE, STONE_DARK)
    rows = max(1, round(z1 / 6))
    stones_on_face(img, rng, [P(0.0, 1.0, z1), P(1.0, 1.0, z1), P(1.0, 1.0, 0), P(0.0, 1.0, 0)], rows)
    stones_on_face(img, rng, [P(1.0, 0.0, z1), P(1.0, 1.0, z1), P(1.0, 1.0, 0), P(1.0, 0.0, 0)], rows)


def plank_pile(d, a, b, z=0, n=4):
    for i in range(n):
        box(d, a, b + i * 0.0, a + 0.26, b + 0.07, z + i * 3, z + i * 3 + 3,
            PLANK, PLANK_DARK, PLANK_DARK)


def stone_pile(d, rng, a, b):
    for (da, db, s) in [(0, 0, 0.06), (0.07, 0.02, 0.05), (0.03, 0.07, 0.05), (0.04, 0.03, 0.045)]:
        z = 0 if s > 0.045 else 5
        box(d, a + da, b + db, a + da + s, b + db + s, z, z + 5, STONE_LIGHT, STONE, STONE_DARK)


def stake(d, a, b, h=14):
    post(d, a, b, 0, h, 0.018, WOOD_LIGHT, WOOD_DARK)


def foundation(rng):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    ground(img, rng)
    d = ImageDraw.Draw(img)
    # cordeau tendu entre les piquets des coins (au fond)
    d.line([P(0.0, 0.0, 10), P(1.0, 0.0, 10)], fill=ROPE)
    d.line([P(0.0, 0.0, 10), P(0.0, 1.0, 10)], fill=ROPE)
    stake(d, 0.0, 0.0)
    footing(img, d, rng, 7)
    # poutres de base sur le muret
    beam_a(d, 0.035, 0.0, 1.0, 7)
    beam_b(d, 0.035, 0.0, 1.0, 7)
    beam_b(d, 0.965, 0.0, 1.0, 7)
    beam_a(d, 0.965, 0.0, 1.0, 7)
    # planches et pierres en attente, sur la terre
    plank_pile(d, 0.28, 0.30, 0, 3)
    stone_pile(d, rng, 0.58, 0.55)
    stake(d, 1.0, 0.0)
    stake(d, 0.0, 1.0)
    d.line([P(1.0, 0.0, 10), P(1.0, 1.0, 10)], fill=ROPE)
    d.line([P(0.0, 1.0, 10), P(1.0, 1.0, 10)], fill=ROPE)
    stake(d, 1.0, 1.0)
    return img


def scaffold(rng):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # ombre portée vers la droite, comme le Town Center
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).polygon([P(1.0, 0.0), P(1.25, 0.15), P(1.25, 1.15), P(1.0, 1.0)], fill=SHADOW)
    img.alpha_composite(shadow)
    d = ImageDraw.Draw(img)
    ground(img, rng)
    d = ImageDraw.Draw(img)
    plinth = 16
    top = plinth + 4
    height = 72
    # soubassement plein : un pavé de pierre
    box(d, 0.0, 0.0, 1.0, 1.0, 0, plinth, STONE_LIGHT, STONE, STONE_DARK)
    stones_on_face(img, rng, [P(0.0, 1.0, plinth), P(1.0, 1.0, plinth), P(1.0, 1.0, 0), P(0.0, 1.0, 0)], 3)
    stones_on_face(img, rng, [P(1.0, 0.0, plinth), P(1.0, 1.0, plinth), P(1.0, 1.0, 0), P(1.0, 0.0, 0)], 3)
    d = ImageDraw.Draw(img)
    # plancher sur le soubassement
    quad(d, [P(0.03, 0.03, plinth), P(0.97, 0.03, plinth), P(0.97, 0.97, plinth), P(0.03, 0.97, plinth)], PLANK, PLANK_DARK)
    for i in range(1, 9):
        u = i / 9
        d.line([P(0.03 + 0.94 * u, 0.03, plinth), P(0.03 + 0.94 * u, 0.97, plinth)], fill=PLANK_DARK)
    # sablières basses
    beam_a(d, 0.04, 0.02, 0.98, plinth)
    beam_b(d, 0.04, 0.02, 0.98, plinth)
    # charpente du fond : poteaux, sablières hautes, écharpes
    for a in (0.04, 0.5):
        post(d, a, 0.04, top, top + height)
    for b in (0.5,):
        post(d, 0.04, b, top, top + height)
    beam_a(d, 0.04, 0.02, 0.98, top + height)
    beam_b(d, 0.04, 0.02, 0.98, top + height)
    d.line([P(0.04, 0.04, top + 4), P(0.5, 0.04, top + height - 4)], fill=WOOD_DARK, width=2)
    d.line([P(0.04, 0.04, top + 4), P(0.04, 0.5, top + height - 4)], fill=WOOD_DARK, width=2)
    # une partie des murs du fond déjà hourdée (torchis clair)
    quad(d, [P(0.08, 0.04, top), P(0.46, 0.04, top), P(0.46, 0.04, top + height * 0.55), P(0.08, 0.04, top + height * 0.4)],
         (212, 192, 154, 255), WOOD_DARK)
    # tas de planches sur le plancher
    plank_pile(d, 0.35, 0.40, plinth, 3)
    # charpente de devant
    for a in (0.96, 0.5):
        post(d, a, 0.96, top, top + height)
    post(d, 0.96, 0.5, top, top + height)
    post(d, 0.96, 0.04, top, top + height)
    post(d, 0.04, 0.96, top, top + height)
    beam_a(d, 0.96, 0.02, 0.98, top + height)
    beam_b(d, 0.96, 0.02, 0.98, top + height)
    beam_a(d, 0.96, 0.02, 0.98, top + height * 0.5, h=3)
    beam_b(d, 0.96, 0.02, 0.98, top + height * 0.5, h=3)
    d.line([P(0.5, 0.96, top + 4), P(0.96, 0.96, top + height - 4)], fill=WOOD_DARK, width=2)
    d.line([P(0.96, 0.5, top + 4), P(0.96, 0.96, top + height - 4)], fill=WOOD_DARK, width=2)
    # échafaudage devant, à gauche : perches, plancher, garde-corps
    out = 1.12
    for a in (0.15, 0.55, 0.92):
        post(d, a, out, 0, top + 34, 0.018, WOOD_LIGHT, WOOD_DARK)
    box(d, 0.12, 0.98, 0.95, out + 0.02, top + 24, top + 27, PLANK, PLANK_DARK, PLANK_DARK)
    beam_a(d, out, 0.12, 0.95, top + 34, 0.012, 2, WOOD_LIGHT, WOOD_DARK)
    # échelle appuyée contre l'échafaudage
    l0, l1 = P(0.70, 1.30, 0), P(0.70, out, top + 27)
    r0, r1 = P(0.80, 1.30, 0), P(0.80, out, top + 27)
    d.line([l0, l1], fill=WOOD_DARK, width=2)
    d.line([r0, r1], fill=WOOD_DARK, width=2)
    for i in range(1, 6):
        t = i / 6
        d.line([(l0[0] + (l1[0] - l0[0]) * t, l0[1] + (l1[1] - l0[1]) * t),
                (r0[0] + (r1[0] - r0[0]) * t, r0[1] + (r1[1] - r0[1]) * t)], fill=WOOD_LIGHT)
    return img


def main() -> None:
    rng = random.Random(53)
    OUT.mkdir(parents=True, exist_ok=True)
    a = foundation(rng)
    b = scaffold(rng)
    # nouveau style : les dessins viennent de make_construction_site_v2.py
    print("site_foundation.png, site_scaffold.png")
    if "--sheet" in sys.argv:
        path = sys.argv[sys.argv.index("--sheet") + 1]
        sheet = Image.new("RGBA", (W * 2 + 30, H + 20), (88, 120, 60, 255))
        sheet.alpha_composite(a, (10, 10))
        sheet.alpha_composite(b, (W + 20, 10))
        sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST).save(path)


if __name__ == "__main__":
    main()
