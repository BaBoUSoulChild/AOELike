"""L'abri au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_shelter_v2.py [--sheet APERCU.png]

Une cave à demi enterrée sous un tertre tout rond : l'herbe vert tendre en
touffes, éclairée en haut à gauche, semée de petites fleurs ; devant, une
entrée en pierres rondes avec sa porte en arc et un dallage ; au sommet,
un conduit d'aération de pierre coiffé de lilas. Pas de noir : les ombres
vont vers le vert-de-gris et le prune.

Dessiné à sa taille d'affichage (docs/12-direction-artistique.md) : emprise
de 3 × 3 tuiles (9 m), 30 pixels par mètre en hauteur, montré à l'échelle 1.
Toile CANVAS, centre de l'emprise en ANCHOR. La porte est tournée vers la
face +y (en bas à gauche), devant Shelter.door().

Écrit dans assets/ (rangement : resources/dessins.cfg) : shelter.png, shelter_damaged.png
(herbe arrachée par plaques, pierres fendues), shelter_burning.png (herbe
roussie, trous effondrés, porte brisée ; le jeu ajoute les flammes) et
shelter_ruin.png (le tertre affaissé dans son trou, l'entrée écroulée).
Affiche les constantes à recopier dans scenes/entities/shelter.gd.
"""

import art_paths
import math
import pathlib
import random
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
from twinbee import COL  # noqa: E402
from make_house_v2 import clipped, jagged, rubble, sheet_rows  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

CANVAS = (408, 300)
ANCHOR = (204, 196)
HALF = 4.5
R = 3.95                  # rayon du tertre (m)
H = 2.7                   # hauteur du tertre
DOOR_X = 1.45             # milieu de la porte
FACADE = (0.0, 2.9)       # façade de pierre, le long de x
FACADE_Y = 2.3            # plan de la façade
DOOR_W, DOOR_H = 1.25, 1.85
VENT = (-1.0, -1.0)
STEP = 0.035
LIGHT = np.array([-0.35, 0.6, 0.72])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


def mound_z(x, y, h=H, r=R):
    d = np.clip(1.0 - (x * x + y * y) / (r * r), 0, None)
    return h * d ** 0.7


def cut(x, y):
    """Vrai devant la façade : le tertre y est entaillé jusqu'au sol."""
    return (y > FACADE_Y) & (x > FACADE[0]) & (x < FACADE[1])


def mound(cv, rng, state, h=H, crater=None):
    """Le tertre : un champ de hauteurs rendu point par point, du fond vers
    l'avant ; l'ombrage vient de la normale. Rend le masque des pixels."""
    g = np.arange(-R, R + STEP, STEP)
    X, Y = np.meshgrid(g, g)
    X, Y = X.ravel(), Y.ravel()
    Z = mound_z(X, Y, h)
    keep = (Z > 0.02) & ~cut(X, Y)
    if crater is not None:
        cx, cy, cr, depth = crater
        dd = np.hypot(X - cx, Y - cy) / cr
        Z = np.where(dd < 1, Z - depth * (1 - dd * dd), Z)
    X, Y, Z = X[keep], Y[keep], Z[keep]
    # normale par différences finies
    e = 0.05
    dzx = (mound_z(X + e, Y, h) - mound_z(X - e, Y, h)) / (2 * e)
    dzy = (mound_z(X, Y + e, h) - mound_z(X, Y - e, h)) / (2 * e)
    if crater is not None:
        cx, cy, cr, depth = crater
        dd = np.hypot(X - cx, Y - cy) / cr
        inside = dd < 1
        dzx = np.where(inside, dzx + depth * 2 * (X - cx) / cr ** 2, dzx)
        dzy = np.where(inside, dzy + depth * 2 * (Y - cy) / cr ** 2, dzy)
    n = np.stack([-dzx, -dzy, np.ones_like(X)], 1)
    n /= np.linalg.norm(n, axis=1)[:, None]
    lum = n @ LIGHT
    n1 = tb.vnoise(X, Y, 1.4, 3)
    n2 = tb.vnoise(X, Y, 4.0, 4)
    lum = lum + (n1 - 0.5) * 0.18
    level = np.digitize(lum, [0.15, 0.4, 0.74, 0.93])   # 0 à 4
    ramp = COL["feuille"]
    cols = np.array([ramp[1], ramp[2], ramp[2], ramp[3], ramp[4]], np.uint8)[level]
    # touffes : quelques points un cran plus sombres en bas de chaque touffe
    tuft = (((X * 3.1 + np.floor(Y * 3.1) * 0.37) % 1.0) < 0.22) & (((Y * 3.1) % 1.0) > 0.7)
    darker = np.array([ramp[0], ramp[1], ramp[1], ramp[2], ramp[3]], np.uint8)[level]
    cols[tuft] = darker[tuft]
    # petites fleurs
    h1 = (np.sin(np.floor(X * 6) * 12.99 + np.floor(Y * 6) * 78.23) * 43758.5) % 1.0
    fl = (h1 < 0.012) & (level >= 2)
    fcol = np.array([COL["rose"][3], COL["lilas"][3], COL["sable"][4]], np.uint8)
    cols[fl] = fcol[(h1[fl] * 1000).astype(int) % 3]
    # l'hiver (twinbee.SNOW) : la neige couvre le tertre, sauf le bas des
    # flancs où l'herbe perce en festons
    if tb.SNOW:
        snow = Z > 0.55 + (n1 - 0.5) * 0.35
        scol = np.array([COL["brume"][1], COL["brume"][2], COL["brume"][3], COL["brume"][4], COL["brume"][4]],
                        np.uint8)[level]
        cols[snow] = scol[snow]
        rim = snow & (Z < 0.68 + (n1 - 0.5) * 0.35)
        cols[rim] = np.array([COL["brume"][1], COL["brume"][1], COL["brume"][2], COL["brume"][3], COL["brume"][3]],
                             np.uint8)[level[rim]]
    # états : terre à nu, herbe roussie
    if state in ("damaged", "burning"):
        patches = [(1.6, -1.2, 0.9), (-1.8, 1.4, 0.8), (-0.2, 2.2, 0.5)]
        if state == "burning":
            patches += [(0.4, -0.2, 1.0), (2.4, 0.9, 0.7)]
        for px, py, pr in patches:
            d = np.hypot(X - px, Y - py) / pr + (n2 - 0.5) * 0.6
            earth = d < 1.0
            ecol = np.array([COL["automne"][1], COL["sable"][1], COL["sable"][2], COL["sable"][3], COL["sable"][3]],
                            np.uint8)[level]
            cols[earth] = ecol[earth]
            cols[(d >= 1.0) & (d < 1.15)] = np.array([COL["bois"][1]] * 5, np.uint8)[level[(d >= 1.0) & (d < 1.15)]]
    if state == "burning":
        for px, py, pr in ((0.4, -0.2, 2.2), (-1.5, 0.8, 1.6), (2.0, 1.0, 1.4)):
            d = np.hypot(X - px, Y - py) / pr
            k = np.clip((1.0 - d) * 0.9 + (n1 - 0.5) * 0.5, 0, 0.6)
            cols[:, :3] = (cols[:, :3] * (1 - k[:, None]) + np.array(tb.SOOT[:3]) * k[:, None]).astype(np.uint8)
        for px, py, pr in HOLES:
            d = np.hypot(X - px, Y - py) / pr + (n2 - 0.5) * 0.5
            cols[d < 1.0] = np.array(tb.INSIDE, np.uint8)
            cols[(d >= 1.0) & (d < 1.2)] = np.array(COL["bois"][1], np.uint8)
    if crater is not None:
        cx, cy, cr, _ = crater
        d = np.hypot(X - cx, Y - cy) / cr + (n2 - 0.5) * 0.4
        inner = d < 0.55
        cols[inner] = np.where((lum[inner] > 0.8)[:, None], np.array(COL["automne"][1], np.uint8),
                               np.array(tb.INSIDE, np.uint8))
        ring = (d >= 0.55) & (d < 0.95)
        cols[ring] = np.array([COL["sable"][0], COL["sable"][1], COL["sable"][1], COL["sable"][2], COL["sable"][3]],
                              np.uint8)[level[ring]]
    order = np.argsort(X + Y, kind="stable")
    out = np.zeros((cv.h, cv.w), bool)
    k = tb.TW / tb.M_PER_TILE
    sx = np.round(cv.ax + (X - Y) * k).astype(int)
    sy = np.round(cv.ay + (X + Y) * (tb.TH / tb.M_PER_TILE) - Z * tb.PX_PER_M).astype(int)
    for i in order:
        x, y = sx[i], sy[i]
        for dy in (0, 1, 2):
            for dx in (0, 1):
                yy, xx = y + dy, x + dx
                if 0 <= yy < cv.h and 0 <= xx < cv.w:
                    cv.a[yy, xx] = cols[i]
                    out[yy, xx] = True
    return out


HOLES = [(-0.6, 0.4, 0.45), (1.0, -1.4, 0.38)]


def facade_top(a, h=H):
    """Haut de la façade : un peu au-dessus du tertre derrière."""
    x = FACADE[0] + a
    behind = mound_z(x, np.full_like(x, FACADE_Y - 0.4), h) + 0.2
    u = np.clip(1 - ((x - DOOR_X) / 1.55) ** 2, 0, None)
    arch = (DOOR_H + 0.75) * np.sqrt(u)
    return np.maximum(behind, arch)


def entrance(cv, state):
    x0, x1 = FACADE
    y0, y1 = FACADE_Y - 1.0, FACADE_Y
    w = x1 - x0
    # dallage devant la porte, jusqu'au bord de l'emprise
    def flag(a, b):
        out = tb.stone_motif("pierre", 3, h=0.55, w=0.7)(a, b)
        return out
    cv.face((DOOR_X - 0.9, FACADE_Y, 0), (1, 0, 0), (0, 1, 0), [(0, 0), (1.8, 0), (1.8, HALF - FACADE_Y), (0, HALF - FACADE_Y)], flag)
    # la façade (face +y)
    tb.wall_face(cv, "left", x0, x1, y0, y1, 0, H + 0.6,
                 clipped(tb.stone_motif("pierre", 3, h=0.38, w=0.6), facade_top))
    tb.arch_door(cv, "left", x0, x1, y0, y1, DOOR_X - x0, DOOR_W, DOOR_H, True, broken=state == "burning")
    # la joue de gauche de la tranchée (face +x, vers le spectateur)
    ln = HALF - 0.5 - FACADE_Y

    def cheek(a, b):
        out = tb.stone_motif("pierre", 2, h=0.3, w=0.45)(a, b)
        yy = HALF - 0.5 - a
        top = mound_z(np.full_like(a, x0 - 0.05), yy) + 0.15
        top = np.maximum(top, 0.35)
        out[b > top] = 0
        out[(b > top - 0.12) & (b <= top)] = COL["pierre"][4]
        return out
    cv.face((x0, HALF - 0.5, 0), (0, -1, 0), (0, 0, 1), [(0, 0), (ln, 0), (ln, H), (0, H)], cheek)
    # une lanterne à côté de la porte
    lx, lz = DOOR_X - x0 + DOOR_W / 2 + 0.55, 1.65
    px, py = cv.p(x0 + lx, y1 + 0.05, lz)
    px, py = round(px), round(py)
    for dy in range(-6, 1):
        for dx in range(-2, 3):
            c = COL["automne"][4] if abs(dx) < 2 and -5 < dy < 0 else COL["bois"][1]
            if state == "burning" or state == "damaged":
                c = COL["bois"][1] if abs(dx) == 2 or dy in (-6, 0) else COL["eau"][2]
            cv.put(px + dx, py + dy, c)
    cv.put(px, py - 7, COL["bois"][1])


def vent(cv, state):
    x, y = VENT
    r = 0.28
    zb = float(mound_z(np.array([x + r]), np.array([y + r]))[0]) - 0.1
    zt = float(mound_z(np.array([x]), np.array([y]))[0]) + 0.75
    tb.wall_face(cv, "left", x - r, x + r, y - r, y + r, zb, zt, tb.stone_motif("pierre", 3, h=0.25, w=0.3))
    tb.wall_face(cv, "right", x - r, x + r, y - r, y + r, zb, zt, tb.stone_motif("pierre", 2, h=0.25, w=0.3))
    if state == "burning":
        cv.poly([(x - r, y - r, zt), (x + r, y - r, zt), (x + r, y + r, zt), (x - r, y + r, zt)], tb.INSIDE)
        return
    from make_house_v2 import gable_roof
    gable_roof(cv, x - r - 0.15, x + r + 0.15, y - r - 0.2, y + r + 0.2, zt + 0.15, zt + 0.6, "lilas")


def shelter(state="intact", seed=9):
    rng = random.Random(seed)
    cv = tb.Canvas(*CANVAS, ANCHOR)
    pad = tb.ground_pad(cv, HALF, lit=3)
    # ombre portée claire : une ellipse couchée vers la droite
    pts = [(R * math.cos(t) + 0.9, R * math.sin(t) - 0.5) for t in np.linspace(0, 2 * math.pi, 40)]
    m = cv._mask([cv.p(x, y) for x, y in pts]) & pad
    cv.a[m] = COL["sable"][2]
    mm = mound(cv, rng, state)
    vent(cv, state)
    entrance(cv, state)
    if state in ("damaged", "burning"):
        fm = np.zeros_like(mm)
        x0, x1 = FACADE
        fm = tb.wall_face(tb.Canvas(*CANVAS, ANCHOR), "left", x0, x1, FACADE_Y - 1, FACADE_Y, 0, H, tb.solid(COL["mur"][0]))
        tb.cracks(cv, fm, 4 if state == "damaged" else 7, rng, length=(6, 12))
    if state == "burning":
        px, py = cv.p(DOOR_X, FACADE_Y, 1.2)
        tb.soot(cv, fm, px, py - 10, 40, rng, 0.6)
    tb.outline(cv)
    fire = [tuple(round(v) for v in cv.p(x, y, float(mound_z(np.array([x]), np.array([y]))[0]))) for x, y, _ in HOLES]
    fire.append(tuple(round(v) for v in cv.p(DOOR_X, FACADE_Y, 1.0)))
    return cv, fire


def ruin(seed=21):
    rng = random.Random(seed)
    cv = tb.Canvas(*CANVAS, ANCHOR)
    pad = tb.ground_pad(cv, HALF, lit=3)
    mound(cv, rng, "ruin", h=1.3, crater=(0.2, -0.2, 2.6, 1.0))
    # l'entrée écroulée : un pan bas, des pierres
    x0, x1 = FACADE
    tb.wall_face(cv, "left", x0, x1, FACADE_Y - 1, FACADE_Y, 0, H,
                 clipped(tb.stone_motif("pierre", 3, h=0.38, w=0.6), jagged(5, 0.3, 0.8, step=0.35)))
    stones = [COL["pierre"][2], COL["pierre"][3], COL["pierre"][1], COL["bois"][1], COL["bois"][2]]
    for x, y, r in ((DOOR_X, FACADE_Y + 0.8, 0.7), (x1 + 0.4, FACADE_Y + 0.3, 0.5), (-1.0, -1.0, 0.5)):
        rubble(cv, x, y, r, rng, stones, 70)
    tb.outline(cv)
    return cv


def main():
    imgs, fires = {}, {}
    for state in ("intact", "damaged", "burning"):
        imgs[state], fires[state] = shelter(state)
    imgs["ruin"] = ruin()
    names = {"intact": "shelter.png", "damaged": "shelter_damaged.png", "burning": "shelter_burning.png",
             "ruin": "shelter_ruin.png"}
    for k, n in names.items():
        imgs[k].image().save(OUT / n)
    fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    hit = tb.simplify_hull(tb.opaque_hull([imgs[k].image() for k in ("intact", "damaged", "burning")], 1.0, ANCHOR, CANVAS))
    hit_ruin = tb.simplify_hull(tb.opaque_hull([imgs["ruin"].image()], 1.0, ANCHOR, CANVAS))
    print("CANVAS = Vector2%s, ANCHOR = Vector2%s" % (CANVAS, ANCHOR))
    print("HIT_SPRITE = [%s]" % fmt(hit))
    print("HIT_RUIN = [%s]" % fmt(hit_ruin))
    print("FIRE_SPOTS = [%s]" % ", ".join("Vector2(%d.0, %d.0)" % q for q in fires["burning"]))
    if "--sheet" in sys.argv:
        path = sys.argv[sys.argv.index("--sheet") + 1]
        order = ["intact", "damaged", "burning", "ruin"]
        labels = ["intact", "endommagé", "en feu", "ruine"]
        sheet_rows([[(imgs[k].image(), lab) for k, lab in zip(order, labels)]]).save(path)


if __name__ == "__main__":
    main()
