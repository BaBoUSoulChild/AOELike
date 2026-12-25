"""La maison au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_house_v2.py [--sheet APERCU.png]

Une petite maison de village bretonne, plus simple que la Maison commune :
un rez-de-chaussée sur un soubassement de pierres rondes, une porte en arc
et trois fenêtres à jardinière, un toit à deux pans bien pentu avec son
pignon et un œil-de-bœuf, et une cheminée de pierre sur le faîte. Pas de
noir : les ombres vont vers le prune et le taupe rosé.

Deux matériaux, pour bien les distinguer :
- en bois : murs crème à colombages, toit rose en écailles ;
- en pierre : murs de pierres rondes, toit lilas.

Dessinée à sa taille d'affichage (docs/12-direction-artistique.md) : emprise
de 3 × 3 tuiles (9 m), 30 pixels par mètre en hauteur, montrée à l'échelle 1.
Toile CANVAS, centre de l'emprise en ANCHOR.

Écrit dans assets/ (rangement : resources/dessins.cfg) : house.png et house_stone.png, et pour
chacune _neglected (mousse, fleurs fanées, taches), _damaged (tuiles
arrachées, fissures, vitres cassées), _burning (trous plus grands et suie ;
le jeu ajoute les flammes) et _ruin (pans de murs bas, cheminée debout, tas
de tuiles). Affiche les constantes à recopier dans scenes/entities/house.gd
(zones de clic, points du feu).

Le toit à deux pans (gable_roof) et le décor des toits (trous, mousse,
suie : roof_decor) servent aussi aux autres scripts du lot.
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

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

CANVAS = (400, 372)
ANCHOR = (200, 266)
HALF = 4.5                # demi-emprise (m)
BX = 2.9                  # demi-longueur du logis (le long du faîte, axe x)
BY = 2.05                 # demi-largeur (axe y)
PLINTH = 0.75
WALL = 3.2
OVER = 0.5                # débord du toit sur les longs pans
VERGE = 0.3               # débord au pignon
RIDGE = 6.3
ROOF_Y = BY + OVER
EAVE_Z = WALL - 0.12
SLOPE = (RIDGE - EAVE_Z) / ROOF_Y
CHIMNEY_X = -1.7
CHIMNEY_R = 0.38
CHIMNEY_TOP = 7.5

# façade longue (face +y) : a de 0 (x = -BX) à 2·BX
POSTS_LONG = (0.15, 2.4, 4.4, 2 * BX - 0.15)
WIN_LONG = (1.3, 5.12)
DOOR_AT = 3.4
# pignon (face +x) : a de 0 (y = +BY) à 2·BY
POSTS_GABLE = (0.15, 2 * BY - 0.15)
WIN_GABLE = (BY,)
BEAMS = ((PLINTH, PLINTH + 0.22), (WALL - 0.22, WALL))


def roof_z(y):
    """Hauteur du toit au-dessus d'un point d'ordonnée y."""
    return RIDGE - abs(y) * SLOPE


# --- Primitives communes au lot -----------------------------------------------

def roof_decor(motif, to_xyz, holes=(), moss=(), soot=()):
    """Habille un motif de toit : suie, mousse et trous aux bords irréguliers
    (comme hip_roof de twinbee.py). to_xyz(a, b) rend (X, Y) au sol, en m ;
    holes, moss, soot : listes de (x, y, rayon)."""
    if not (holes or moss or soot):
        return motif

    def m(a, b):
        out = motif(a, b)
        X, Y = to_xyz(a, b)
        n1 = tb.vnoise(X, Y, 1.3, 1)
        n2 = tb.vnoise(X, Y, 3.1, 2)
        for (hxp, hyp, r) in soot:
            dd = np.sqrt((X - hxp) ** 2 + (Y - hyp) ** 2) / r
            k = np.clip((1.0 - dd) * 0.9 + (n1 - 0.5) * 0.6, 0, 0.6)
            out[:, :3] = (out[:, :3] * (1 - k[:, None]) + np.array(tb.SOOT[:3]) * k[:, None]).astype(np.uint8)
        for (hxp, hyp, r) in moss:
            dd = np.sqrt((X - hxp) ** 2 + (Y - hyp) ** 2) / r
            s = dd + (n1 - 0.5) * 0.9 + (n2 - 0.5) * 0.5 < 0.75
            lum = out[s][:, :3].astype(int).sum(1)
            if len(lum):
                out[s] = np.where((lum > np.median(lum))[:, None], COL["feuille"][3], COL["feuille"][2])
            out[s & (n2 > 0.72)] = COL["feuille"][4]
        for (hxp, hyp, r) in holes:
            dd = np.sqrt((X - hxp) ** 2 + (Y - hyp) ** 2) / r + (n1 - 0.5) * 0.7 + (n2 - 0.5) * 0.3
            out[(dd < 1.45) & (n2 > 0.35)] = COL["bois"][2]
            out[(dd >= 1.0) & (dd < 1.15)] = COL["bois"][1]
            hole = dd < 1.0
            out[hole] = tb.INSIDE
            out[hole & (((X + Y) * 1.6) % 1.0 < 0.22)] = COL["bois"][0]
            out[(dd > 1.2) & (dd < 2.2) & (n2 > 0.8)] = COL["bois"][1]
        return out
    return m


def gable_roof(cv, x0, x1, y0, y1, z_eave, z_ridge, ramp, holes=(), moss=(), soot=(), board=None):
    """Toit à deux pans, faîte le long de x : avant-toit [x0,x1]×[y0,y1] à
    z_eave, faîte à z_ridge. Pan du fond (face -y), pan de devant (face +y,
    éclairé), puis la planche de rive du pignon de droite (x = x1) et
    l'épaisseur de l'avant-toit. Rend le masque du pan de devant."""
    half = (y1 - y0) / 2
    rise = z_ridge - z_eave
    L = math.hypot(half, rise)
    ln = x1 - x0
    cv.face((x0, y0, z_eave), (1, 0, 0), (0, half / L, rise / L),
            [(0, 0), (ln, 0), (ln, L), (0, L)],
            roof_decor(tb.tiles_motif(ramp, 1), lambda a, b: (x0 + a, y0 + b / L * half), holes, moss, soot))
    front = cv.face((x0, y1, z_eave), (1, 0, 0), (0, -half / L, rise / L),
                    [(0, 0), (ln, 0), (ln, L), (0, L)],
                    roof_decor(tb.tiles_motif(ramp, 3, ridge=L), lambda a, b: (x0 + a, y1 - b / L * half),
                               holes, moss, soot))
    # épaisseur de l'avant-toit
    cv.face((x0, y1, 0), (1, 0, 0), (0, 0, 1), [(0, z_eave - 0.2), (ln, z_eave - 0.2), (ln, z_eave), (0, z_eave)],
            tb.solid(COL[ramp][1]))
    # planche de rive : une bande le long des deux rampants du pignon
    bc = board or COL[ramp][1]
    t = 0.24

    def rive(a, b):
        out = np.empty((len(a), 4), np.uint8)
        out[:] = bc
        top = z_eave + (half - np.abs(a - half)) * rise / half
        out[top - b < 0.07] = tb.shade(bc, -2)
        return out
    cv.face((x1, y1, 0), (0, -1, 0), (0, 0, 1),
            [(0, z_eave - t), (0, z_eave), (half, z_ridge), (2 * half, z_eave), (2 * half, z_eave - t), (half, z_ridge - t)],
            rive)
    return front


def chimney(cv, cx, cy, r, z_base, z_top, ramp="pierre", broken=False):
    """Une cheminée carrée de pierres rondes posée sur le faîte (z_base(y) :
    hauteur du toit), avec son chapeau et un conduit."""
    x0, x1, y0, y1 = cx - r, cx + r, cy - r, cy + r
    zl = z_base(y1)
    # face +y (éclairée)
    cv.face((x0, y1, 0), (1, 0, 0), (0, 0, 1), [(0, zl), (2 * r, zl), (2 * r, z_top), (0, z_top)],
            tb.stone_motif(ramp, 3, h=0.32, w=0.42))
    # face +x (à l'ombre) : le bas suit les deux pentes
    cv.face((x1, y1, 0), (0, -1, 0), (0, 0, 1),
            [(0, z_base(y1)), (y1 - cy, z_base(cy)), (2 * r, z_base(y0)), (2 * r, z_top), (0, z_top)],
            tb.stone_motif(ramp, 2, h=0.32, w=0.42))
    if broken:
        return
    # chapeau, un peu plus large
    c = 0.1
    cv.face((x0 - c, y1 + c, 0), (1, 0, 0), (0, 0, 1),
            [(0, z_top), (2 * (r + c), z_top), (2 * (r + c), z_top + 0.2), (0, z_top + 0.2)], tb.solid(COL[ramp][3]))
    cv.face((x1 + c, y1 + c, 0), (0, -1, 0), (0, 0, 1),
            [(0, z_top), (2 * (r + c), z_top), (2 * (r + c), z_top + 0.2), (0, z_top + 0.2)], tb.solid(COL[ramp][2]))
    cv.poly([(x0 - c, y0 - c, z_top + 0.2), (x1 + c, y0 - c, z_top + 0.2), (x1 + c, y1 + c, z_top + 0.2),
             (x0 - c, y1 + c, z_top + 0.2)], COL[ramp][4])
    k = 0.6 * r
    cv.poly([(cx - k, cy - k, z_top + 0.2), (cx + k, cy - k, z_top + 0.2), (cx + k, cy + k, z_top + 0.2),
             (cx - k, cy + k, z_top + 0.2)], tb.INSIDE)


def rubble(cv, x, y, r, rng, colors, n_per=55):
    """Un tas de tuiles et de pierres."""
    pieces = []
    for _ in range(int(n_per * r * r)):
        a = rng.random() * 6.283
        d = (rng.random() ** 0.7) * r
        h = (1 - d / r) * 0.8 * r * (0.6 + 0.4 * rng.random())
        pieces.append((x + d * np.cos(a), y + d * np.sin(a), h))
    pieces.sort(key=lambda q: (q[0] + q[1], q[2]))
    for qx, qy, qz in pieces:
        px, py = cv.p(qx, qy, qz)
        c = rng.choice(colors)
        w = rng.choice((3, 4, 5))
        for dx in range(w):
            cv.put(round(px) + dx, round(py), tb.shade(c, -1))
            cv.put(round(px) + dx, round(py) + 1, c)
            cv.put(round(px) + dx, round(py) + 2, tb.shade(c, 1))


def beam(cv, x0, y0, x1, y1, z, thick=6):
    """Une poutre calcinée couchée au sol."""
    n = int(max(abs(cv.p(x1, y1)[0] - cv.p(x0, y0)[0]), 4) * 1.5)
    for t in np.linspace(0, 1, n):
        px, py = cv.p(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, z)
        for k in range(thick):
            c = COL["bois"][1] if k < 2 else (COL["bois"][0] if k < 4 else tb.INSIDE)
            if (t * 13) % 1.0 < 0.15 and k < 3:
                c = tb.SOOT
            cv.put(round(px), round(py) + k - thick // 2, c)


def stains(cv, mask, rng, n, colors):
    """Coulures sur les murs (négligé) : un cran plus sombre."""
    ys, xs = np.nonzero(mask)
    keys = {c[:3] for c in colors}
    for _ in range(n):
        i = rng.randrange(len(xs))
        cx, cy = int(xs[i]), int(ys[i])
        for dy in range(0, rng.randint(8, 18)):
            for dx in range(-1, 2):
                x, y = cx + dx + (dy // 5) % 2, cy + dy
                if 0 <= y < cv.h and 0 <= x < cv.w and mask[y, x] and rng.random() < 0.8 - dy * 0.03:
                    c = tuple(cv.a[y, x])
                    if c[:3] in keys:
                        cv.a[y, x] = tb.shade(c, 1)


def sheet_rows(rows, bg=(206, 214, 180, 255), pad=16):
    """Une planche sur plusieurs rangées : rows = [[(image, légende), ...], ...].
    Légendes en DejaVu Sans si elle est là (les accents passent)."""
    from PIL import Image, ImageDraw, ImageFont
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 13)
    except OSError:
        font = ImageFont.load_default()
    W = max(sum(im.width for im, _ in row) + pad * (len(row) + 1) for row in rows)
    hs = [max(im.height for im, _ in row) for row in rows]
    H = sum(h + pad + 22 for h in hs) + pad
    out = Image.new("RGBA", (W, H), bg)
    d = ImageDraw.Draw(out)
    y = pad
    for row, h in zip(rows, hs):
        x = pad
        for im, lab in row:
            out.alpha_composite(im, (x, y + h - im.height))
            d.text((x, y + h + 4), lab, fill=(90, 70, 80, 255), font=font)
            x += im.width + pad
        y += h + pad + 22
    return out


def jagged(seed, base, amp, step=0.6, n=30):
    """Une ligne de crête déchiquetée (le haut d'un pan de mur en ruine)."""
    r = random.Random(seed)
    knots = np.array([base + r.random() * amp for _ in range(n)])

    def f(a):
        return knots[np.clip((a / step).astype(int), 0, n - 1)]
    return f


def clipped(motif, top, rim=COL["pierre"][4]):
    """Un motif coupé au-dessus de top(a), le bord coupé en pierre claire."""
    def m(a, b):
        out = motif(a, b)
        cut = b > top(a)
        out[cut] = 0
        out[(b > top(a) - 0.15) & ~cut] = rim
        return out
    return m


# --- La maison ----------------------------------------------------------------

def wall_motif(stone, lit, side, gable=False):
    if stone:
        return tb.stone_motif("pierre", 3 if lit else 2)
    posts = POSTS_LONG if side == "left" else POSTS_GABLE
    braces = ()
    if gable:
        braces = ((0.3, WALL, BY - 0.25, RIDGE - 0.7), (2 * BY - 0.3, WALL, BY + 0.25, RIDGE - 0.7))
    return tb.plaster_motif(lit, posts, BEAMS + ((WALL + 1.5, WALL + 1.7),) if gable else BEAMS,
                            braces=braces, base_z=PLINTH, top_z=WALL - 0.22)


def walls(cv, side, stone, state):
    lit = side == "left"
    x0, x1, y0, y1 = -BX, BX, -BY, BY
    if not stone:
        tb.wall_face(cv, side, x0, x1, y0, y1, 0, PLINTH, tb.stone_motif("pierre", 3 if lit else 2))
    zb = 0 if stone else PLINTH
    if lit:
        m = tb.wall_face(cv, side, x0, x1, y0, y1, zb, WALL, wall_motif(stone, lit, side))
    else:
        # le pignon : le mur monte en triangle jusqu'au faîte
        m = cv.face((x1, y1, 0), (0, -1, 0), (0, 0, 1),
                    [(0, zb), (2 * BY, zb), (2 * BY, roof_z(BY)), (BY, RIDGE), (0, roof_z(BY))],
                    wall_motif(stone, lit, side, gable=True))
        if stone:
            # chaînage du pignon : une poutre sous le triangle
            tb.wall_face(cv, side, x0, x1, y0, y1, WALL - 0.05, WALL + 0.17, tb.solid(COL["bois"][1]))
    broken = state in ("damaged", "burning")
    if lit:
        for i, c in enumerate(WIN_LONG):
            tb.arch_window(cv, side, x0, x1, y0, y1, c, 1.45, 2.6, 0.92, lit, broken=broken and i == 1)
        tb.arch_door(cv, side, x0, x1, y0, y1, DOOR_AT, 1.15, 2.15, True, broken=state == "burning")
    else:
        for c in WIN_GABLE:
            tb.arch_window(cv, side, x0, x1, y0, y1, c, 1.45, 2.6, 0.92, lit, broken=broken)
        tb.round_window(cv, side, x0, x1, y0, y1, BY, 4.35, 0.36, lit)
    return m


def house(stone=False, state="intact", seed=5):
    rng = random.Random(seed + (100 if stone else 0))
    ramp = "lilas" if stone else "rose"
    cv = tb.Canvas(*CANVAS, ANCHOR)
    pad = tb.ground_pad(cv, HALF, lit=3)
    tb.cast_shadow(cv, [(-BX, -BY), (BX, -BY), (BX, BY), (-BX, BY)],
                   [(BX + VERGE, -BY, RIDGE), (BX + VERGE, -ROOF_Y, EAVE_Z), (-BX, 0, RIDGE),
                    (CHIMNEY_X, -CHIMNEY_R, CHIMNEY_TOP)],
                   clip=pad, color=COL["sable"][2])
    wl = walls(cv, "left", stone, state)
    wr = walls(cv, "right", stone, state)
    wallmask = wl | wr

    holes, moss, soot = [], [], []
    if state == "neglected":
        moss = [(-1.6, 1.7, 0.8), (1.5, 1.0, 0.6), (2.7, 2.1, 0.55), (-2.9, 2.3, 0.5)]
    elif state == "damaged":
        holes = [(0.9, 1.2, 0.55)]
    elif state == "burning":
        holes = [(0.4, 1.4, 0.75), (2.3, 0.8, 0.5)]
        soot = [(x, y, r + 1.6) for x, y, r in holes]
    gable_roof(cv, -BX - VERGE, BX + VERGE, -ROOF_Y, ROOF_Y, EAVE_Z, RIDGE, ramp,
               holes=holes, moss=moss, soot=soot)
    chimney(cv, CHIMNEY_X, 0.0, CHIMNEY_R, roof_z, CHIMNEY_TOP)

    plaster = [COL["mur"][i] for i in (2, 3, 4)] + [COL["pierre"][i] for i in (2, 3)]
    if state == "neglected":
        tb.cracks(cv, wallmask, 3, rng, length=(5, 10))
        stains(cv, wallmask, rng, 7, plaster)
    elif state == "damaged":
        tb.cracks(cv, wallmask, 6, rng, length=(6, 14))
    elif state == "burning":
        tb.cracks(cv, wallmask, 9, rng, length=(6, 16))
        for x, y, z in ((-BX + 2.0, BY, 2.4), (BX, 0.3, 2.6)):
            px, py = cv.p(x, y, z)
            tb.soot(cv, wallmask, px, py - 10, 36, rng, 0.55)
    tb.outline(cv)
    fire = [tuple(round(v) for v in cv.p(x, y, roof_z(y))) for x, y, _ in holes]
    return cv, fire


def ruin(stone=False, seed=13):
    rng = random.Random(seed + (100 if stone else 0))
    ramp = "lilas" if stone else "rose"
    cv = tb.Canvas(*CANVAS, ANCHOR)
    tb.ground_pad(cv, HALF, lit=3)
    x0, x1, y0, y1 = -BX, BX, -BY, BY
    rim = COL["pierre"][4]
    # sol intérieur
    cv.face((x0, y0, 0), (1, 0, 0), (0, 1, 0), [(0, 0), (2 * BX, 0), (2 * BX, 2 * BY), (0, 2 * BY)],
            tb.speckle_motif(COL["sable"][2], COL["sable"][1], 0.06, 3))

    def inner(lit, side):
        if stone:
            return tb.stone_motif("pierre", 3 if lit else 2)
        return tb.plaster_motif(lit, POSTS_LONG if side in ("back_right",) else POSTS_GABLE, BEAMS, base_z=0)
    # murs du fond, vus de l'intérieur
    tb.wall_face(cv, "back_right", x0, x1, y0, y1, 0, WALL, clipped(inner(True, "back_right"), jagged(1, 1.3, 1.5), rim))
    tb.wall_face(cv, "back_left", x0, x1, y0, y1, 0, WALL, clipped(inner(False, "back_left"), jagged(2, 1.1, 1.7), rim))
    # la cheminée, restée debout contre le pignon du fond
    chimney(cv, CHIMNEY_X, 0.0, CHIMNEY_R, lambda y: 0.0, 4.2 + rng.random() * 0.3, broken=True)
    cv.poly([(CHIMNEY_X - CHIMNEY_R, -CHIMNEY_R, 4.3), (CHIMNEY_X + CHIMNEY_R, -CHIMNEY_R, 4.3),
             (CHIMNEY_X + CHIMNEY_R, CHIMNEY_R, 4.3), (CHIMNEY_X - CHIMNEY_R, CHIMNEY_R, 4.3)], COL["pierre"][4])
    beam(cv, -1.2, -1.4, 1.8, 0.8, 0.25)
    beam(cv, 0.6, -1.6, -0.4, 1.4, 0.35)
    roof_cols = [COL[ramp][2], COL[ramp][3], COL[ramp][1], COL["pierre"][3], COL["pierre"][2], COL["mur"][3]]
    for (x, y, r) in ((-0.6, 0.4, 1.3), (1.6, -0.8, 1.0), (0.5, 1.2, 0.8)):
        rubble(cv, x, y, r, rng, roof_cols)
    # murs de devant, plus bas
    if not stone:
        tb.wall_face(cv, "left", x0, x1, y0, y1, 0, PLINTH, tb.stone_motif("pierre", 3))
        tb.wall_face(cv, "right", x0, x1, y0, y1, 0, PLINTH, tb.stone_motif("pierre", 2))
    zb = 0 if stone else PLINTH
    lo = 0.5 if stone else 0.25
    tb.wall_face(cv, "left", x0, x1, y0, y1, zb, WALL,
                 clipped(wall_motif(stone, True, "left"), jagged(3, PLINTH + lo, 1.1), rim))
    tb.wall_face(cv, "right", x0, x1, y0, y1, zb, WALL,
                 clipped(wall_motif(stone, False, "right"), jagged(4, PLINTH + lo, 1.0), rim))
    for (x, y, r) in ((-1.0, BY + 0.9, 0.9), (BX + 0.9, 0.5, 0.8), (1.9, BY + 0.7, 0.6)):
        rubble(cv, x, y, r, rng, roof_cols)
    tb.outline(cv)
    return cv


def render():
    """Toutes les images : {(pierre, état): Canvas}, et les points du feu."""
    imgs, fires = {}, {}
    for stone in (False, True):
        for state in ("intact", "neglected", "damaged", "burning"):
            cv, fire = house(stone, state)
            imgs[(stone, state)] = cv
            fires[(stone, state)] = fire
        imgs[(stone, "ruin")] = ruin(stone)
    return imgs, fires


SUFFIX = {"intact": "", "neglected": "_neglected", "damaged": "_damaged", "burning": "_burning", "ruin": "_ruin"}


def main():
    imgs, fires = render()
    for (stone, state), cv in imgs.items():
        cv.image().save(OUT / ("house%s%s.png" % ("_stone" if stone else "", SUFFIX[state])))
    fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    print("CANVAS = Vector2%s, ANCHOR = Vector2%s" % (CANVAS, ANCHOR))
    for stone, name in ((False, "HIT_SPRITE"), (True, "HIT_STONE")):
        hit = tb.simplify_hull(tb.opaque_hull([imgs[(stone, k)].image() for k in ("intact", "neglected", "damaged", "burning")],
                                              1.0, ANCHOR, CANVAS))
        ruin_hit = tb.simplify_hull(tb.opaque_hull([imgs[(stone, "ruin")].image()], 1.0, ANCHOR, CANVAS))
        print("%s = [%s]" % (name, fmt(hit)))
        print("%s = [%s]" % ("HIT_STONE_RUIN" if stone else "HIT_RUIN", fmt(ruin_hit)))
    # les deux matériaux ont les mêmes trous : un seul jeu de foyers
    print("FIRE_SPOTS = [%s]" % ", ".join("Vector2(%d.0, %d.0)" % q for q in fires[(False, "burning")]))
    if "--sheet" in sys.argv:
        path = sys.argv[sys.argv.index("--sheet") + 1]
        order = ["intact", "neglected", "damaged", "burning", "ruin"]
        labels = ["intacte", "négligée", "endommagée", "en feu", "ruine"]
        rows = [[(imgs[(s, k)].image(), lab + (" (pierre)" if s else " (bois)")) for k, lab in zip(order, labels)]
                for s in (False, True)]
        sheet_rows(rows).save(path)


if __name__ == "__main__":
    main()
