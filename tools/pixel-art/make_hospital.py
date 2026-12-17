"""L'hôpital (#119), avec ses états de dégâts.

    python3 -B tools/pixel-art/make_hospital.py [--sheet APERCU.png]

Écrit dans assets/shared/buildings/ :
- hospital.png : une longue salle à colombages (murs blancs, poutres
  sombres), un toit d'ardoise à deux pentes, une porte en arc sous une
  enseigne (croix verte sur fond blanc), un jardin de simples devant, un
  banc ;
- hospital_damaged.png : ardoises arrachées, enduit fissuré ;
- hospital_burning.png : suie et trous plus grands (le jeu ajoute les
  flammes) ;
- hospital_ruin.png : pans de murs bas, poutres calcinées et débris.

Dessiné à la bonne taille (#125) : emprise de 4 × 4 tuiles de 128 × 64
pixels, 30 pixels par mètre en hauteur, affiché à l'échelle 1. Toile
560 × 460, centre de l'emprise en ANCHOR. Première version, à retoucher
dans l'atelier (tools/pixel-editor) ; relancer ce script écrase les
retouches. Affiche aussi la zone de clic à recopier dans
scenes/entities/hospital.gd.
"""

import pathlib
import random
import sys

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets/shared/buildings"

W, H = 560, 460
ANCHOR = (280, 320)
TW, TH = 64, 32      # demi-tuile
PX_PER_M = 30.0

OUTLINE = (34, 24, 16, 255)
DIRT = (140, 112, 76, 255)
DIRT_DARK = (112, 88, 60, 255)
GRAVEL = (170, 160, 144, 255)
PLASTER = (232, 224, 204, 255)
PLASTER_SHADE = (198, 188, 166, 255)
TIMBER = (86, 56, 34, 255)
TIMBER_DARK = (62, 40, 24, 255)
SLATE = (84, 92, 108, 255)
SLATE_LIGHT = (108, 118, 136, 255)
SLATE_DARK = (62, 68, 82, 255)
STONE = (150, 146, 138, 255)
STONE_DARK = (112, 108, 100, 255)
DOOR = (104, 66, 36, 255)
DOOR_DARK = (70, 44, 24, 255)
IRON = (60, 62, 66, 255)
WINDOW = (52, 46, 40, 255)
SHUTTER = (78, 110, 84, 255)
GREEN = (62, 138, 70, 255)
GREEN_DARK = (40, 96, 50, 255)
LEAF = (88, 156, 74, 255)
FLOWER = (196, 170, 214, 255)
WHITE = (244, 240, 230, 255)
CHAR = (40, 30, 24, 255)

# la salle : de U0 à U1 en long, de V0 à V1 en large ; faîte au milieu
U0, U1, V0, V1 = -1.55, 1.25, -1.45, -0.05
VM = (V0 + V1) / 2.0
WALL = 3.2       # hauteur des murs (m)
RIDGE = 6.0      # hauteur du faîte (m)
OVER = 0.12      # débord du toit (tuiles)


def p(u, v, z=0.0):
    """Un point de l'emprise (u, v en tuiles depuis son centre, z en mètres)."""
    return (ANCHOR[0] + (u - v) * TW, ANCHOR[1] + (u + v) * TH - z * PX_PER_M)


def poly(d, pts, fill, outline=OUTLINE):
    d.polygon([tuple(map(round, q)) for q in pts], fill=fill, outline=outline)


def line(d, a, b, fill, width=2):
    d.line([tuple(map(round, a)), tuple(map(round, b))], fill=fill, width=width)


def box(d, u, v, du, dv, z0, z1, top, left, right):
    poly(d, [p(u, v + dv, z0), p(u + du, v + dv, z0), p(u + du, v + dv, z1), p(u, v + dv, z1)], left)
    poly(d, [p(u + du, v, z0), p(u + du, v + dv, z0), p(u + du, v + dv, z1), p(u + du, v, z1)], right)
    poly(d, [p(u, v, z1), p(u + du, v, z1), p(u + du, v + dv, z1), p(u, v + dv, z1)], top)


def ground(d, rng):
    """Le sol de la cour : terre battue, une allée de gravier vers la porte."""
    r = 1.9
    poly(d, [p(-r, -r), p(r, -r), p(r, r), p(-r, r)], DIRT, DIRT_DARK)
    for _ in range(420):
        u, v = rng.uniform(-1.85, 1.85), rng.uniform(-1.85, 1.85)
        x, y = p(u, v)
        d.rectangle([round(x), round(y), round(x) + 1, round(y)], fill=DIRT_DARK if rng.random() < 0.5 else GRAVEL)
    # l'allée, de la porte au bord avant
    uc = (U0 + U1) / 2.0
    poly(d, [p(uc - 0.22, V1), p(uc + 0.22, V1), p(uc + 0.22, 1.9), p(uc - 0.22, 1.9)], GRAVEL, STONE_DARK)


def plinth(d):
    """Le soubassement de pierre sous les murs."""
    box(d, U0, V0, U1 - U0, V1 - V0, 0.0, 0.45, STONE, STONE, STONE_DARK)


def walls(d, rng, cracks=0, soot=False):
    """Les murs à colombages : face avant gauche (v = V1) et pignon droit (u = U1)."""
    # face avant (le long de u)
    poly(d, [p(U0, V1, 0.45), p(U1, V1, 0.45), p(U1, V1, WALL), p(U0, V1, WALL)], PLASTER)
    # pignon (le long de v), à l'ombre, jusqu'au faîte
    poly(d, [p(U1, V0, 0.45), p(U1, V1, 0.45), p(U1, V1, WALL), p(U1, VM, RIDGE), p(U1, V0, WALL)], PLASTER_SHADE)
    # poteaux de la face avant
    n = 7
    for i in range(n + 1):
        u = U0 + (U1 - U0) * i / n
        line(d, p(u, V1, 0.45), p(u, V1, WALL), TIMBER, 4)
    # sablière, lisse du milieu
    line(d, p(U0, V1, WALL), p(U1, V1, WALL), TIMBER_DARK, 4)
    line(d, p(U0, V1, 1.7), p(U1, V1, 1.7), TIMBER, 3)
    # croix de Saint-André entre certains poteaux
    for i in (0, 6):
        ua = U0 + (U1 - U0) * i / n
        ub = U0 + (U1 - U0) * (i + 1) / n
        line(d, p(ua, V1, 1.7), p(ub, V1, WALL), TIMBER, 3)
        line(d, p(ub, V1, 1.7), p(ua, V1, WALL), TIMBER, 3)
    # poteaux et poutres du pignon
    for k in range(4):
        v = V0 + (V1 - V0) * k / 3
        top = WALL + (RIDGE - WALL) * (1.0 - abs(v - VM) / (VM - V0))
        line(d, p(U1, v, 0.45), p(U1, v, top), TIMBER_DARK, 4)
    line(d, p(U1, V0, WALL), p(U1, V1, WALL), TIMBER_DARK, 4)
    line(d, p(U1, V0, 1.7), p(U1, V1, 1.7), TIMBER_DARK, 3)
    # fenêtres à volets verts
    for i in (1, 2, 4, 5):
        ua = U0 + (U1 - U0) * (i + 0.28) / n
        ub = U0 + (U1 - U0) * (i + 0.72) / n
        poly(d, [p(ua, V1, 2.0), p(ub, V1, 2.0), p(ub, V1, 2.8), p(ua, V1, 2.8)], WINDOW)
        poly(d, [p(ua - 0.07, V1, 2.0), p(ua, V1, 2.0), p(ua, V1, 2.8), p(ua - 0.07, V1, 2.8)], SHUTTER)
        poly(d, [p(ub, V1, 2.0), p(ub + 0.07, V1, 2.0), p(ub + 0.07, V1, 2.8), p(ub, V1, 2.8)], SHUTTER)
    # une lucarne ronde dans le pignon
    cx, cy = p(U1, VM, 4.6)
    d.ellipse([cx - 9, cy - 9, cx + 9, cy + 9], fill=WINDOW, outline=TIMBER_DARK, width=2)
    # la porte en arc, au milieu de la face avant
    uc = (U0 + U1) / 2.0
    ua, ub = uc - 0.2, uc + 0.2
    poly(d, [p(ua, V1, 0.0), p(ub, V1, 0.0), p(ub, V1, 2.1), p(uc, V1, 2.5), p(ua, V1, 2.1)], DOOR)
    line(d, p(uc, V1, 0.0), p(uc, V1, 2.5), DOOR_DARK, 2)
    for z in (0.6, 1.6):
        line(d, p(ua, V1, z), p(ub, V1, z), IRON, 2)
    # l'enseigne : croix verte sur fond blanc, pendue à côté de la porte
    line(d, p(ub + 0.05, V1, 2.45), p(ub + 0.05, V1 + 0.25, 2.45), IRON, 2)
    sx, sy = p(ub + 0.05, V1 + 0.25, 1.95)
    d.rectangle([sx - 15, sy - 15, sx + 15, sy + 15], fill=WHITE, outline=OUTLINE)
    d.rectangle([sx - 4, sy - 11, sx + 4, sy + 11], fill=GREEN)
    d.rectangle([sx - 11, sy - 4, sx + 11, sy + 4], fill=GREEN)
    # fissures de l'enduit
    for _ in range(cracks):
        u = rng.uniform(U0 + 0.2, U1 - 0.2)
        z = rng.uniform(0.8, 2.8)
        a = p(u, V1, z)
        pts = [a]
        for _ in range(4):
            a = (a[0] + rng.uniform(-6, 6), a[1] + rng.uniform(3, 8))
            pts.append(a)
        d.line([tuple(map(round, q)) for q in pts], fill=TIMBER_DARK, width=1)
    if soot:
        px = d._image.load()
        for _ in range(9):
            cx, cy = p(rng.uniform(U0, U1), V1, rng.uniform(1.5, 3.0))
            for y in range(round(cy - 22), round(cy + 22)):
                for x in range(round(cx - 30), round(cx + 30)):
                    e = ((x - cx) / 30) ** 2 + ((y - cy) / 22) ** 2
                    # suie en dégradé, plus sombre au centre, pointillée au bord
                    if 0 <= x < W and 0 <= y < H and e <= 1.0 and rng.random() > e * 0.8:
                        r, g, b, a2 = px[x, y]
                        if a2:
                            k = 0.55 + 0.4 * e
                            px[x, y] = (int(r * k), int(g * k), int(b * k), a2)


def roof(d, rng, holes=()):
    """Le toit d'ardoise à deux pentes, faîte le long de u. On voit la pente
    avant (vers v = V1) ; la pente arrière dépasse à peine derrière le faîte."""
    a0, a1 = U0 - OVER, U1 + OVER
    # pente arrière (pour la silhouette)
    poly(d, [p(a0, VM, RIDGE), p(a1, VM, RIDGE), p(a1, V0 - OVER, WALL - 0.2), p(a0, V0 - OVER, WALL - 0.2)], SLATE_DARK)
    # pente avant, en rangs d'ardoises
    rows = 8
    for r in range(rows):
        t0, t1 = r / rows, (r + 1) / rows
        va, vb = VM + (V1 + OVER - VM) * t0, VM + (V1 + OVER - VM) * t1
        za, zb = RIDGE + (WALL - 0.2 - RIDGE) * t0, RIDGE + (WALL - 0.2 - RIDGE) * t1
        c = SLATE if r % 2 == 0 else SLATE_LIGHT
        poly(d, [p(a0, va, za), p(a1, va, za), p(a1, vb, zb), p(a0, vb, zb)], c, SLATE_DARK)
        # joints verticaux, en quinconce
        cols = 14
        for k in range(cols + 1):
            u = a0 + (a1 - a0) * (k + (0.5 if r % 2 else 0.0)) / cols
            if u < a1:
                line(d, p(u, va, za), p(u, vb, zb), SLATE_DARK, 1)
        for (hr, hk) in holes:
            if hr == r:
                ua = a0 + (a1 - a0) * hk / cols
                ub = a0 + (a1 - a0) * (hk + 2) / cols
                poly(d, [p(ua, va, za), p(ub, va, za), p(ub, vb, zb), p(ua, vb, zb)], TIMBER_DARK, CHAR)
                # les lattes sous les ardoises
                line(d, p(ua, (va + vb) / 2, (za + zb) / 2), p(ub, (va + vb) / 2, (za + zb) / 2), TIMBER, 2)
    # rive du pignon droit
    line(d, p(a1, VM, RIDGE), p(a1, V1 + OVER, WALL - 0.2), SLATE_DARK, 4)
    line(d, p(a1, VM, RIDGE), p(a1, V0 - OVER, WALL - 0.2), SLATE_DARK, 4)
    # faîtage
    line(d, p(a0, VM, RIDGE), p(a1, VM, RIDGE), SLATE_DARK, 5)
    # une cheminée de pierre
    box(d, -0.9, VM - 0.25, 0.22, 0.22, RIDGE - 1.0, RIDGE + 0.9, STONE, STONE, STONE_DARK)


def garden(d, rng):
    """Le jardin de simples, devant à droite : trois planches de plantes, et
    un banc près de la porte."""
    for (u, v) in [(0.35, 0.45), (0.95, 0.45), (0.35, 1.05), (0.95, 1.05)]:
        box(d, u, v, 0.45, 0.4, 0.0, 0.18, DIRT_DARK, TIMBER, TIMBER_DARK)
        for _ in range(14):
            x, y = p(rng.uniform(u + 0.05, u + 0.4), rng.uniform(v + 0.05, v + 0.35), 0.25)
            c = rng.choice([GREEN, GREEN_DARK, LEAF, LEAF, FLOWER])
            d.ellipse([round(x) - 3, round(y) - 3, round(x) + 3, round(y) + 2], fill=c)
    # le banc, à gauche de l'allée
    box(d, -1.2, 0.25, 0.7, 0.14, 0.38, 0.48, TIMBER, TIMBER, TIMBER_DARK)
    for u in (-1.15, -0.6):
        box(d, u, 0.27, 0.05, 0.1, 0.0, 0.38, TIMBER_DARK, TIMBER_DARK, TIMBER_DARK)
    # un seau et du linge qui sèche, à gauche
    box(d, -1.6, 0.8, 0.12, 0.12, 0.0, 0.35, IRON, STONE_DARK, IRON)
    line(d, p(-1.75, 1.2, 0.0), p(-1.75, 1.2, 1.6), TIMBER_DARK, 3)
    line(d, p(-0.95, 1.2, 0.0), p(-0.95, 1.2, 1.6), TIMBER_DARK, 3)
    line(d, p(-1.75, 1.2, 1.55), p(-0.95, 1.2, 1.55), CHAR, 1)
    for u in (-1.6, -1.35, -1.1):
        poly(d, [p(u, 1.2, 1.55), p(u + 0.18, 1.2, 1.55), p(u + 0.18, 1.2, 1.0), p(u, 1.2, 1.05)], WHITE)


def hospital(holes=(), cracks=0, soot=False, seed=119):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rng = random.Random(seed)
    ground(d, rng)
    plinth(d)
    walls(d, rng, cracks, soot)
    roof(d, rng, holes)
    garden(d, rng)
    return img


def ruin():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rng = random.Random(1190)
    ground(d, rng)
    plinth(d)
    # pans de murs bas, noircis
    poly(d, [p(U0, V1, 0.45), p(U0 + 1.0, V1, 0.45), p(U0 + 1.0, V1, 1.4), p(U0 + 0.5, V1, 2.0), p(U0, V1, 1.6)],
         (120, 112, 100, 255))
    poly(d, [p(U1, V0, 0.45), p(U1, V1, 0.45), p(U1, V1, 1.0), p(U1, V0 + 0.4, 2.2), p(U1, V0, 1.8)],
         (100, 94, 84, 255))
    for (u, v, h) in [(U0, V1, 2.4), (U0 + 1.2, V1, 1.1), (U1, V1, 1.6), (U1, V0, 2.0)]:
        box(d, u - 0.04, v - 0.04, 0.08, 0.08, 0, h, CHAR, CHAR, (60, 46, 34, 255))
    for _ in range(26):
        u, v = rng.uniform(U0, U1), rng.uniform(V0, V1 + 0.6)
        a = p(u, v, 0.5)
        b = (a[0] + rng.uniform(-30, 30), a[1] + rng.uniform(-8, 8))
        d.line([tuple(map(round, a)), tuple(map(round, b))], fill=CHAR, width=4)
    for _ in range(30):
        x, y = p(rng.uniform(U0, U1 + 0.4), rng.uniform(V0, V1 + 0.6), 0.45)
        d.rectangle([round(x) - 4, round(y) - 2, round(x) + 4, round(y) + 2], fill=SLATE_DARK, outline=OUTLINE)
    garden(d, rng)
    return img


def darken(img, k):
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a:
                px[x, y] = (int(r * k), int(g * k), int(b * k), a)
    return img


def hull(images):
    """Enveloppe convexe des pixels opaques, en coordonnées du nœud
    (centre de l'emprise à l'origine)."""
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
        "hospital": hospital(),
        "hospital_damaged": hospital(holes=((2, 3), (4, 9), (6, 5)), cracks=6),
        "hospital_burning": darken(hospital(holes=((1, 2), (2, 7), (3, 11), (4, 4), (5, 9), (6, 1)),
                                            cracks=10, soot=True), 0.8),
        "hospital_ruin": ruin(),
    }
    for name, img in out.items():
        img.save(OUT / (name + ".png"))
    standing = hull([out["hospital"], out["hospital_damaged"], out["hospital_burning"]])
    fallen = hull([out["hospital_ruin"]])
    print("HIT_SPRITE", [f"Vector2({x:.1f}, {y:.1f})" for (x, y) in standing])
    print("HIT_RUIN", [f"Vector2({x:.1f}, {y:.1f})" for (x, y) in fallen])
    if "--sheet" in sys.argv:
        sheet = Image.new("RGBA", (W * 4, H), (70, 120, 60, 255))
        for i, name in enumerate(out):
            sheet.alpha_composite(out[name], (i * W, 0))
        sheet.save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
