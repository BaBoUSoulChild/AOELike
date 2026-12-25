"""Le marché (décision du PO du 22/12) au nouveau style (Pop'n TwinBee).

    python3 -B tools/pixel-art/make_market.py [--sheet APERCU.png]

Une petite halle de bois ouverte sur ses poteaux, sous un toit de tuiles
roses. Dessous, un long comptoir avec la balance du changeur et ses pièces
d'or. Devant, un étal à l'auvent rayé, des cageots de légumes, un tonneau,
des sacs de grain et une pile de bûches : ce qu'on donne contre de l'or.

Dessiné à sa taille d'affichage (docs/12-direction-artistique.md) : emprise
de 3 × 3 tuiles (9 m), 30 pixels par mètre en hauteur, montré à l'échelle 1.

Écrit dans assets/ (rangement : resources/dessins.cfg) : market.png, _damaged, _burning (le jeu
ajoute les flammes) et _ruin. Affiche les constantes à recopier dans
scenes/entities/market.gd (zones de clic, points du feu).
"""

import art_paths
import math
import pathlib
import random
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
import twinbee_rustique as tr  # noqa: E402
from twinbee import COL  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

CANVAS = (440, 400)
ANCHOR = (220, 270)
HALF = 4.5
X0, X1, Y0, Y1 = -3.6, 2.2, -3.6, -0.2      # la halle
EAVE_Z = 2.7
OVER = 0.45
YM = (Y0 + Y1) / 2
RUN = Y1 + OVER - YM
RIDGE_Z = EAVE_Z + RUN * 0.8
ROOF = "rose"
GOLD = [tb.hx(c) for c in ("#c4734f", "#f0b45c", "#fbdc8a")]


def roof_z(y):
    return RIDGE_Z - abs(y - YM) * (RIDGE_Z - EAVE_Z) / RUN


def posts(sc, state):
    for y in (Y0, Y1):
        for x in (X0, (X0 + X1) / 2, X1):
            top = EAVE_Z + OVER * 0.8 - 0.25
            sc.box(x - 0.17, x + 0.17, y - 0.17, y + 0.17, 0, 0.3, COL["pierre"][4], COL["pierre"][2], COL["pierre"][1])
            sc.wood_box(x - 0.11, x + 0.11, y - 0.11, y + 0.11, 0.3, top, lit=2)
    # le fond de la halle : une cloison de planches
    sc.face((X0, Y0, 0), (1, 0, 0), (0, 0, 1), [(0, 0), (X1 - X0, 0), (X1 - X0, EAVE_Z + 0.4), (0, EAVE_Z + 0.4)],
            tb.planks_motif("bois", 1, 0.34))
    # la sablière, et le pignon de planches côté droit
    sc.wood_box(X0, X1, Y1 - 0.09, Y1 + 0.09, EAVE_Z, EAVE_Z + 0.2, lit=2)
    w = Y1 - Y0
    sc.face((X1 + 0.02, Y1, 0), (0, -1, 0), (0, 0, 1),
            [(0, EAVE_Z + 0.2), (w, EAVE_Z + 0.2), (w / 2, RIDGE_Z - 0.15)], tb.planks_motif("bois", 1, 0.3))


def roof(sc, state):
    holes, soot = [], []
    if state == "damaged":
        holes = [(-1.0, -1.1, 0.5)]
    elif state == "burning":
        holes = [(-1.6, -1.2, 0.7), (1.0, -1.0, 0.55)]
        soot = [(x, y, r + 1.4) for x, y, r in holes]
    xa, xb = X0 - OVER, X1 + OVER
    rise = RIDGE_Z - EAVE_Z
    L = math.hypot(RUN, rise)
    rid = sc.new_id()

    def to_xyz(a, b):
        return xa + a, Y1 + OVER - b * RUN / L
    motif = tr.roof_damage(tb.tiles_motif(ROOF, 2, ridge=L), to_xyz, holes, soot)
    sc.face((xa, Y1 + OVER, EAVE_Z), (1, 0, 0), (0, -RUN / L, rise / L),
            [(0, 0), (xb - xa, 0), (xb - xa, L), (0, L)], motif, rid)
    t = 0.15
    sc.face((xa, Y1 + OVER, 0), (1, 0, 0), (0, 0, 1),
            [(0, EAVE_Z - t), (xb - xa, EAVE_Z - t), (xb - xa, EAVE_Z), (0, EAVE_Z)], tb.solid(COL[ROOF][1]), rid)
    sc.face((xb, Y1 + OVER, EAVE_Z - t), (0, -RUN / L, rise / L), (0, 0, 1),
            [(0, 0), (L, 0), (L, t), (0, t)], tb.solid(COL["bois"][1]), rid)
    sc.face((xb, YM, RIDGE_Z - t), (0, -RUN / L, -rise / L), (0, 0, 1),
            [(0, 0), (L, 0), (L, t), (0, t)], tb.solid(COL["bois"][0]), rid)
    for i in range(int((xb - xa) * 22)):
        px, py = sc.p(xa + i / 22, YM, RIDGE_Z + 0.02)
        sc.cv.put(round(px), round(py), COL[ROOF][4])
    return [tuple(round(v) for v in sc.p(x, y, roof_z(y))) for x, y, _ in holes]


def coins(sc, x, y, z, n):
    for k in range(n):
        sc.cylinder((x, y, z + k * 0.07), (x, y, z + k * 0.07 + 0.06), 0.13,
                    lambda t, a, nn, P: np.tile(np.array(GOLD[1], np.uint8), (len(t), 1)),
                    lambda r, a, nn, P: np.tile(np.array(GOLD[2], np.uint8), (len(r), 1)))


def counter(sc, state):
    """Le comptoir du changeur, sa balance et ses piles de pièces."""
    x0, x1, y0, y1 = -3.0, 0.0, -0.1, 0.6
    sc.box(x0, x1, y0, y1, 0, 0.9, COL["bois"][4], tb.planks_motif("bois", 3, 0.34), tb.planks_motif("bois", 1, 0.34))
    if state == "burning":
        return
    x, y = -1.5, 0.25
    sc.wood_box(x - 0.18, x + 0.18, y - 0.1, y + 0.1, 0.9, 0.97, lit=1)
    sc.wood_box(x - 0.04, x + 0.04, y - 0.04, y + 0.04, 0.97, 1.75, lit=1)
    sc.box(x - 0.55, x + 0.55, y - 0.035, y + 0.035, 1.68, 1.75, GOLD[2], GOLD[1], GOLD[0])
    for dx, dz in ((-0.5, 0.0), (0.5, 0.08)):
        sc.box(x + dx - 0.02, x + dx + 0.02, y - 0.02, y + 0.02, 1.3 + dz, 1.68, GOLD[0], GOLD[0], GOLD[0])
        sc.box(x + dx - 0.2, x + dx + 0.2, y - 0.14, y + 0.14, 1.23 + dz, 1.3 + dz, GOLD[2], GOLD[1], GOLD[0])
    coins(sc, -2.6, 0.3, 0.9, 5)
    coins(sc, -2.3, 0.38, 0.9, 3)
    coins(sc, -0.45, 0.35, 0.9, 4)


def crate(sc, x, y, ramp, k, lying=0.0):
    sc.box(x - 0.36, x + 0.36, y - 0.3, y + 0.3, 0, 0.42 + lying, COL["bois"][1],
           tb.planks_motif("bois", 3, 0.2, vertical=False), tb.planks_motif("bois", 1, 0.2, vertical=False))
    for i, (dx, dy) in enumerate(((-0.18, -0.12), (0.14, -0.14), (-0.2, 0.12), (0.02, 0.02), (0.2, 0.12))):
        sc.ellipsoid((x + dx, y + dy, 0.44 + lying), 0.14, 0.14, 0.13, tr.ramp_shade(ramp, k))


def stall(sc, state):
    """L'étal à l'auvent rayé, à droite."""
    x0, x1, y0, y1 = 1.0, 3.6, 1.2, 2.3
    sc.box(x0, x1, y0, y1, 0, 0.75, COL["bois"][4], tb.planks_motif("bois", 2, 0.3), tb.planks_motif("bois", 1, 0.3))
    for i, (ramp, k) in enumerate((("automne", 0), ("feuille", 0), ("rose", -1), ("automne", 1))):
        for j in range(5):
            sc.ellipsoid((x0 + 0.35 + i * 0.62 + (j % 2) * 0.2 - 0.05, y1 - 0.2 - (j // 2) * 0.22, 0.83 + (0.1 if j == 4 else 0)),
                         0.13, 0.13, 0.12, tr.ramp_shade(ramp, k))
    for x in (x0 + 0.06, x1 - 0.06):
        sc.wood_box(x - 0.06, x + 0.06, y1 - 0.08, y1 + 0.04, 0, 1.85, lit=2)
        sc.wood_box(x - 0.06, x + 0.06, y0, y0 + 0.12, 0, 2.35, lit=2)
    if state == "burning":
        return
    # la toile : bandes crème et bleues, un feston au bord
    A = np.array([0, -(y1 + 0.35 - y0), 0.62])
    L = float(np.linalg.norm(A))
    wide = x1 - x0 + 0.3
    torn = state == "damaged"

    def stripes(light):
        def m(a, b):
            out = np.empty((len(a), 4), np.uint8)
            s = np.floor(a / 0.36).astype(int) % 2 == 0
            out[s] = COL["mur"][4 if light else 2]
            out[~s] = COL["eau"][2 if light else 1]
            if torn:
                out[np.hypot((a - 1.9) / 0.4, (b - 0.6) / 0.32) < 1.0 + 0.3 * np.sin(a * 21)] = 0
            return out
        return m
    oid = sc.new_id()
    sc.face((x0 - 0.15, y1 + 0.35, 1.8), (1, 0, 0), tuple(A / L), [(0, 0), (wide, 0), (wide, L), (0, L)], stripes(True), oid)

    def fringe(a, b):
        out = stripes(False)(a, b + 5.0)
        out[b < 0.1 * np.abs(((a / 0.36) % 1.0) * 2 - 1) ** 2] = 0
        return out
    sc.face((x0 - 0.15, y1 + 0.35, 1.56), (1, 0, 0), (0, 0, 1), [(0, 0), (wide, 0), (wide, 0.24), (0, 0.24)], fringe, oid)


def goods(sc, state):
    """Ce qu'on vient échanger : le bois et la nourriture."""
    # la pile de bûches
    for i, (dy, z) in enumerate(((0, 0.17), (0.36, 0.17), (0.72, 0.17), (0.18, 0.47), (0.54, 0.47), (0.36, 0.77))):
        if state == "ruin" and z > 0.2:
            continue
        sc.cylinder((-3.9, 1.7 + dy, z), (-2.6, 1.7 + dy, z), 0.17, tr.wood_side(0), tr.log_end())
    if state == "ruin":
        return
    # les sacs de grain
    for x, y, r in ((-1.5, 2.5, 0.4), (-0.85, 2.75, 0.36)):
        sc.ellipsoid((x, y, 0.34), r, r * 0.85, 0.42, tr.ramp_shade("sable", 0), zmin=0)
        sc.ellipsoid((x, y, 0.8), 0.13, 0.12, 0.1, tr.ramp_shade("sable", -1))
    crate(sc, 0.2, 3.4, "automne", 0)
    crate(sc, 1.1, 3.55, "feuille", 0)
    # le tonneau
    sc.cylinder((3.7, -0.4, 0), (3.7, -0.4, 0.95), 0.36, tr.wood_side(0, rings=(0.2, 0.8)), tr.log_end())


def market(state="intact", seed=5):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    pad = sc.pad(HALF, lit=3, seed=6)
    tb.cast_shadow(sc.cv, [(X0, Y0), (X1, Y0), (X1, Y1), (X0, Y1)],
                   [(X1 + OVER, Y0 - OVER, EAVE_Z), (X1 + OVER, YM, RIDGE_Z), (X0, YM, RIDGE_Z)],
                   clip=pad, color=COL["sable"][2])
    posts(sc, state)
    fire = roof(sc, state)
    counter(sc, state)
    stall(sc, state)
    goods(sc, state)
    if state == "burning":
        everything = sc.id > 1
        for x, y, z in ((-2.0, 0.6, 0.6), (2.2, 2.3, 0.6)):
            px, py = sc.p(x, y, z)
            tb.soot(sc.cv, everything, px, py, 32, rng, 0.55)
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc, fire


def ruin(seed=11):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    sc.pad(HALF, lit=3, seed=6)
    for y in (Y0, Y1):
        for i, x in enumerate((X0, (X0 + X1) / 2, X1)):
            sc.box(x - 0.17, x + 0.17, y - 0.17, y + 0.17, 0, 0.3, COL["pierre"][4], COL["pierre"][2], COL["pierre"][1])
            sc.wood_box(x - 0.11, x + 0.11, y - 0.11, y + 0.11, 0.3, (1.7, 0.7, 1.2)[(i + (y > -1)) % 3], lit=1)
    pal = [COL[ROOF][1], COL[ROOF][2], COL["bois"][1], COL["bois"][2], COL["eau"][2]]
    for x, y, r in ((-1.8, -1.9, 1.2), (0.6, -1.6, 0.9), (2.4, 1.7, 0.8)):
        tr.rubble(sc, x, y, r, rng, pal)
    sc.cylinder((-3.2, -0.8, 0.18), (0.8, -2.8, 0.3), 0.13, tr.wood_side(-1), tr.log_end())
    sc.cylinder((1.0, 1.2, 0.12), (3.2, 2.6, 0.2), 0.09, tr.wood_side(-1), tr.log_end())
    goods(sc, "ruin")
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc


def main():
    imgs, fires = {}, {}
    for state in ("intact", "damaged", "burning"):
        imgs[state], fires[state] = market(state)
    imgs["ruin"] = ruin()
    names = {"intact": "market.png", "damaged": "market_damaged.png",
             "burning": "market_burning.png", "ruin": "market_ruin.png"}
    for k, n in names.items():
        imgs[k].image().save(OUT / n)
    hit = tb.simplify_hull(tb.opaque_hull([imgs[k].image() for k in ("intact", "damaged", "burning")], 1.0, ANCHOR, CANVAS), 10)
    hit_ruin = tb.simplify_hull(tb.opaque_hull([imgs["ruin"].image()], 1.0, ANCHOR, CANVAS), 10)

    def fmt(pts):
        return ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    print("HIT_SPRITE = [%s]" % fmt(hit))
    print("HIT_RUIN = [%s]" % fmt(hit_ruin))
    print("FIRE_SPOTS = [%s]" % ", ".join("Vector2(%d.0, %d.0)" % q for q in fires["burning"]))
    if "--sheet" in sys.argv:
        path_ = sys.argv[sys.argv.index("--sheet") + 1]
        order = ["intact", "damaged", "burning", "ruin"]
        labels = ["intact", "endommagé", "en feu", "ruine"]
        tb.sheet([imgs[k].image() for k in order], labels).save(path_)


if __name__ == "__main__":
    main()
