"""Le chantier au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_construction_site_v2.py [--sheet APERCU.png]

Un chantier passe par deux dessins avant le bâtiment terminé :
- les fondations : la terre retournée de l'emprise, un muret de pierres
  rondes autour, les sablières de bois posées dessus, des piquets aux
  coins, un tas de planches et un tas de pierres ;
- l'échafaudage : le soubassement monté, la charpente (poteaux, sablières,
  écharpes en diagonale), un plancher d'échafaudage devant sur ses
  perches, une échelle, et les tas de matériaux.

Un dessin par taille d'emprise de resources/batiments.cfg (1, 2, 3, 4, 5 et
8 tuiles), chacun dessiné à sa taille d'affichage et montré à l'échelle 1
(docs/12-direction-artistique.md) : avant, un seul dessin d'une tuile était
agrandi à l'emprise (× 1,8 pour une maison, × 4,8 pour une ferme), avec des
pixels de tailles inégales. Pour une taille d'emprise sans dessin, le jeu
agrandit celui d'une tuile d'un facteur entier (Building.site_scale).

Écrit dans assets/ (rangement : resources/dessins.cfg) : site_foundation.png et
site_scaffold.png (une tuile, les noms d'avant), puis site_foundation_N.png
et site_scaffold_N.png pour N = 2, 3, 4, 5, 8. Affiche les constantes à
recopier dans scenes/entities/building.gd (décalages et zones de clic).
"""

import art_paths
import pathlib
import random
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
from twinbee import COL  # noqa: E402
from make_house_v2 import rubble, sheet_rows  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

SIZES = (1, 2, 3, 4, 5, 8)
POST = 0.13        # demi-côté d'un poteau (m)
WALL_LOW = 0.45    # muret des fondations
WALL_HIGH = 0.85   # soubassement de l'échafaudage


def frame_height(n):
    return min(2.6 + 0.4 * n, 4.4)


def geometry(n):
    """Toile et ancrage pour une emprise de n tuiles."""
    half = n * 1.5
    w = n * 128 + 24
    top = round(2 * half * 10.67 + (frame_height(n) + 0.6) * tb.PX_PER_M) + 12
    ay = max(top, n * 32 + 12)
    h = ay + n * 32 + 14
    return (w, h), (w // 2, ay)


def path_name(n, kind):
    return "site_%s%s.png" % (kind, "" if n == 1 else "_%d" % n)


def box(cv, x0, x1, y0, y1, z0, z1, ramp="bois", lit=3):
    """Un pavé : faces +y (éclairée), +x (à l'ombre) et dessus."""
    c = COL[ramp]
    cv.face((x0, y1, 0), (1, 0, 0), (0, 0, 1), [(0, z0), (x1 - x0, z0), (x1 - x0, z1), (0, z1)], tb.solid(c[lit]))
    cv.face((x1, y1, 0), (0, -1, 0), (0, 0, 1), [(0, z0), (y1 - y0, z0), (y1 - y0, z1), (0, z1)], tb.solid(c[lit - 1]))
    cv.poly([(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], c[min(4, lit + 1)])


def line(cv, a, b, colors):
    """Un trait épais entre deux points 3D ; colors : une couleur par pixel
    d'épaisseur (vers le bas)."""
    pa, pb = cv.p(*a), cv.p(*b)
    n = int(max(abs(pb[0] - pa[0]), abs(pb[1] - pa[1]))) + 1
    for i in range(n + 1):
        t = i / n
        x = round(pa[0] + (pb[0] - pa[0]) * t)
        y = round(pa[1] + (pb[1] - pa[1]) * t)
        for k, c in enumerate(colors):
            cv.put(x, y + k, c)


def dug_earth(cv, half, seed):
    """La terre retournée de l'emprise, liseré plus sombre."""
    sp = tb.speckle_motif(COL["sable"][2], COL["sable"][1], 0.07, seed)
    sp2 = tb.speckle_motif(COL["sable"][3], COL["sable"][4], 0.05, seed + 1)

    def motif(a, b):
        out = sp(a, b)
        e = (a < 0.35) | (b < 0.35) | (a > 2 * half - 0.35) | (b > 2 * half - 0.35)
        out[e] = sp2(a[e], b[e])
        return out
    return cv.face((-half, -half, 0), (1, 0, 0), (0, 1, 0),
                   [(0, 0), (2 * half, 0), (2 * half, 2 * half), (0, 2 * half)], motif)


def low_wall(cv, e, z1, sides):
    """Muret de pierres rondes sur le pourtour [-e, e]² ; sides : faces à
    dessiner ('back_right', 'back_left' vus de l'intérieur, 'left', 'right')."""
    for side in sides:
        lit = side in ("left", "back_right")
        tb.wall_face(cv, side, -e, e, -e, e, 0, z1, tb.stone_motif("pierre", 3 if lit else 2, h=0.24, w=0.5))
    # le dessus du muret, en pierre claire
    t = 0.22
    for side in sides:
        if side in ("back_right", "left"):
            y = -e if side == "back_right" else e
            cv.poly([(-e, y - t / 2, z1), (e, y - t / 2, z1), (e, y + t / 2, z1), (-e, y + t / 2, z1)], COL["pierre"][4])
        else:
            x = -e if side == "back_left" else e
            cv.poly([(x - t / 2, -e, z1), (x + t / 2, -e, z1), (x + t / 2, e, z1), (x - t / 2, e, z1)], COL["pierre"][4])


def sills(cv, e, z, which):
    """Les sablières de bois posées sur le muret."""
    t = 0.14
    for w in which:
        if w == "back_x":   # le long de x, au fond (y = -e)
            box(cv, -e - t, e + t, -e - t, -e + t, z, z + 0.22, "bois", 2)
        elif w == "back_y":
            box(cv, -e - t, -e + t, -e - t, e + t, z, z + 0.22, "bois", 2)
        elif w == "front_x":
            box(cv, -e - t, e + t, e - t, e + t, z, z + 0.22, "bois", 2)
        elif w == "front_y":
            box(cv, e - t, e + t, -e - t, e + t, z, z + 0.22, "bois", 2)


def planks_pile(cv, x, y, rng, n=4):
    """Un tas de planches."""
    for k in range(n):
        dx = (rng.random() - 0.5) * 0.15
        box(cv, x - 0.75 + dx, x + 0.75 + dx, y - 0.32, y + 0.32, k * 0.1, k * 0.1 + 0.1, "bois", 3 if k % 2 else 4)


def stakes(cv, e):
    for x, y in ((-e - 0.3, -e - 0.3), (e + 0.3, -e - 0.3), (-e - 0.3, e + 0.3), (e + 0.3, e + 0.3)):
        px, py = cv.p(x, y)
        for k in range(16):
            cv.put(round(px), round(py) - k, COL["bois"][2])
            cv.put(round(px) + 1, round(py) - k, COL["bois"][1])
        cv.put(round(px), round(py) - 16, COL["rose"][2])
        cv.put(round(px) + 1, round(py) - 16, COL["rose"][1])


def foundation(n, seed=1):
    rng = random.Random(seed + n)
    canvas, anchor = geometry(n)
    cv = tb.Canvas(*canvas, anchor)
    half = n * 1.5
    e = half - 0.45
    dug_earth(cv, half, seed)
    stakes(cv, e) if n > 1 else None
    low_wall(cv, e, WALL_LOW, ("back_right", "back_left"))
    sills(cv, e, WALL_LOW, ("back_x", "back_y"))
    # dans l'emprise : des tas de pierres et de planches
    stones = [COL["pierre"][2], COL["pierre"][3], COL["pierre"][1], COL["pierre"][2]]
    if n == 1:
        rubble(cv, -0.2, 0.1, 0.55, rng, stones, 80)
        planks_pile(cv, 0.3, -0.3, rng, 2)
    else:
        for k in range(max(1, n // 2)):
            rubble(cv, -e * 0.45 + k * 1.3, e * 0.35 - k * 0.9, 0.75 + 0.06 * n, rng, stones, 70)
        planks_pile(cv, e * 0.3, -e * 0.4, rng, 3 + n // 3)
    low_wall(cv, e, WALL_LOW, ("left", "right"))
    sills(cv, e, WALL_LOW, ("front_x", "front_y"))
    tb.outline(cv)
    return cv


def scaffold(n, seed=2):
    rng = random.Random(seed + n)
    canvas, anchor = geometry(n)
    cv = tb.Canvas(*canvas, anchor)
    half = n * 1.5
    e = half - 0.45
    H = frame_height(n)
    z0 = WALL_HIGH + 0.22
    dug_earth(cv, half, seed)
    low_wall(cv, e, WALL_HIGH, ("back_right", "back_left"))
    sills(cv, e, WALL_HIGH, ("back_x", "back_y"))
    # plancher intérieur
    cv.face((-e, -e, WALL_HIGH + 0.2), (1, 0, 0), (0, 1, 0), [(0, 0), (2 * e, 0), (2 * e, 2 * e), (0, 2 * e)],
            tb.planks_motif("bois", 3, w=0.34, vertical=False))
    # poteaux
    k = max(1, round(2 * e / 2.3))
    xs = [-e + 2 * e * i / k for i in range(k + 1)]
    posts = sorted({(x, -e) for x in xs} | {(-e, x) for x in xs} | {(x, e) for x in xs} | {(e, x) for x in xs},
                   key=lambda q: q[0] + q[1])
    wood_l = [COL["bois"][3], COL["bois"][2], COL["bois"][1]]
    wood_d = [COL["bois"][2], COL["bois"][1], COL["bois"][0]]

    def frame_part(front):
        for x, y in posts:
            is_front = x == e or y == e
            if is_front != front:
                continue
            box(cv, x - POST, x + POST, y - POST, y + POST, z0, H, "bois", 2)
        t = 0.12
        if not front:
            box(cv, -e - t, e + t, -e - t, -e + t, H, H + 0.24, "bois", 2)
            box(cv, -e - t, -e + t, -e - t, e + t, H, H + 0.24, "bois", 2)
            # écharpes du fond
            line(cv, (-e, -e, z0), (-e + min(2.3, e), -e, H), wood_d)
            line(cv, (-e, -e, z0), (-e, -e + min(2.3, e), H), wood_d)
        else:
            box(cv, -e - t, e + t, e - t, e + t, H, H + 0.24, "bois", 2)
            box(cv, e - t, e + t, -e - t, e + t, H, H + 0.24, "bois", 2)
            # écharpes de devant
            line(cv, (e, e, z0), (e - min(2.3, e), e, H), wood_l)
            line(cv, (e, e, z0), (e, e - min(2.3, e), H), wood_d)
            if n >= 3:
                line(cv, (-e, e, z0), (-e + min(2.3, e), e, H), wood_l)
                line(cv, (e, -e, z0), (e, -e + min(2.3, e), H), wood_d)

    frame_part(False)
    # tas de matériaux à l'intérieur (sur le plancher), seulement s'il y a la place
    if n >= 3:
        planks_pile(cv, -e * 0.3, -e * 0.3, rng, 3)
    low_wall(cv, e, WALL_HIGH, ("left", "right"))
    sills(cv, e, WALL_HIGH, ("front_x", "front_y"))
    frame_part(True)
    # échafaudage : perches et plancher le long de la façade de gauche (face +y)
    if n >= 2:
        zp = min(2.2, H * 0.55)
        yo = e + 0.75
        span = (-e + 0.3, e - 0.3)
        for x in np.linspace(span[0], span[1], max(2, k)):
            box(cv, x - 0.07, x + 0.07, yo - 0.07, yo + 0.07, 0, zp + 1.1, "bois", 4)
        box(cv, span[0] - 0.2, span[1] + 0.2, e + 0.3, yo + 0.25, zp, zp + 0.12, "bois", 4)
        # garde-corps
        line(cv, (span[0], yo + 0.07, zp + 0.9), (span[1], yo + 0.07, zp + 0.9), [COL["bois"][3], COL["bois"][2]])
        # échelle appuyée sur le plancher
        lx = span[0] + 0.9
        foot, top = (lx, yo + 1.1, 0), (lx, yo + 0.25, zp + 0.5)
        for dx in (0.0, 0.5):
            line(cv, (foot[0] + dx, foot[1], 0), (top[0] + dx, top[1], top[2]), [COL["bois"][3], COL["bois"][1]])
        for t in np.linspace(0.1, 0.95, 6):
            p = (foot[0], foot[1] + (top[1] - foot[1]) * t, top[2] * t)
            line(cv, p, (p[0] + 0.5, p[1], p[2]), [COL["bois"][4]])
    # un tas de pierres devant, à droite
    stones = [COL["pierre"][2], COL["pierre"][3], COL["pierre"][4], COL["pierre"][1]]
    rubble(cv, e + 0.3, e * 0.2, 0.55 + 0.05 * n, rng, stones, 70) if n > 1 else None
    tb.outline(cv)
    return cv


def main():
    fmt = lambda pts: "[%s]" % ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    offsets, hit_f, hit_s = [], [], []
    imgs = {}
    for n in SIZES:
        canvas, anchor = geometry(n)
        f, s = foundation(n), scaffold(n)
        imgs[n] = (f, s)
        f.image().save(OUT / path_name(n, "foundation"))
        s.image().save(OUT / path_name(n, "scaffold"))
        offsets.append("%d: Vector2(%.1f, %.1f)" % (n, canvas[0] / 2 - anchor[0], canvas[1] / 2 - anchor[1]))
        hit_f.append("%d: %s" % (n, fmt(tb.simplify_hull(tb.opaque_hull([f.image()], 1.0, anchor, canvas), 8))))
        hit_s.append("%d: %s" % (n, fmt(tb.simplify_hull(tb.opaque_hull([s.image()], 1.0, anchor, canvas), 10))))
        print("# %d tuile(s) : toile %s, ancrage %s" % (n, canvas, anchor))
    print("const SITE_OFFSETS: Dictionary = {%s}" % ", ".join(offsets))
    print("const HIT_FOUNDATIONS: Dictionary = {\n\t%s,\n}" % ",\n\t".join(hit_f))
    print("const HIT_SCAFFOLDS: Dictionary = {\n\t%s,\n}" % ",\n\t".join(hit_s))
    if "--sheet" in sys.argv:
        path = sys.argv[sys.argv.index("--sheet") + 1]
        rows = [[(imgs[n][0].image(), "fondations, %d tuile%s" % (n, "s" if n > 1 else "")) for n in SIZES[:4]],
                [(imgs[n][1].image(), "échafaudage, %d tuile%s" % (n, "s" if n > 1 else "")) for n in SIZES[:4]],
                [(imgs[n][k].image(), "%s, %d tuiles" % (("fondations", "échafaudage")[k], n))
                 for n in SIZES[4:] for k in (0, 1)]]
        sheet_rows(rows).save(path)


if __name__ == "__main__":
    main()
