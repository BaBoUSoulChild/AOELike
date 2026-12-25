"""L'écurie au nouveau style (décors façon Pop'n TwinBee), du village et du
camp ennemi.

    python3 -B tools/pixel-art/make_stable_v2.py [--sheet PLANCHE.png]

Une grange basse et longue, au toit à deux pans dont le faîte court dans le
sens de la longueur, posée sur le côté gauche de l'emprise : son pignon
éclairé porte les grandes portes de la grange et, au-dessus, la porte du
fenil avec sa poulie ; son long côté à l'ombre aligne les box, portes
coupées en deux dont le haut est ouvert (deux chevaux passent la tête : ils
bougent, make_motion.py les tire à part). Sur
le faîte, un petit lanterneau d'aération et sa girouette. Devant, à droite,
le paddock de terre battue : abreuvoir, bottes de foin, barre d'attache,
seau, clôture basse.

- en bois : soubassement de pierres rondes, murs crème à colombages, toit
  rose en écailles (les matières de la Maison commune) ;
- en pierre : murs de pierres rondes et toit lilas ;
- ennemie (camp des pillards, mode Conquête) : mêmes formes, mais toit
  prune, bois sombre, enduit ocre et rouille, tentures rouille, étendard
  rouille à tête de mort crème, et des pieux aiguisés au lieu de la clôture.
  Pas de noir : les teintes les plus sombres restent prune.

Dessinée à sa taille d'affichage (docs/12-direction-artistique.md) : emprise
de 5 × 5 tuiles (15 m), 30 pixels par mètre en hauteur, montrée à l'échelle
1. Toile CANVAS, centre de l'emprise en ANCHOR. Les outils communs (toit à
deux pans, pignon, calques, étendard, ruine) viennent de make_barracks_v2.py.

Écrit dans assets/ (rangement : resources/dessins.cfg) : stable.png, stable_stone.png et
enemy_stable.png, chacun avec _damaged, _burning (le jeu ajoute les
flammes) et _ruin. Affiche les constantes à recopier dans
scenes/entities/stable.gd (zones de clic, points du feu).
"""

import pathlib
import random
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
from twinbee import COL  # noqa: E402
import make_barracks_v2 as mb  # noqa: E402
from make_barracks_v2 import PALETTES, layer, stamp, line3, rect, disc  # noqa: E402

CANVAS = (680, 560)
ANCHOR = (340, 390)
HALF = 7.5
# la grange : longue selon y, sur le côté gauche de l'emprise
X0, X1, Y0, Y1 = -6.8, -0.6, -6.6, 6.0
PLINTH = 0.6
WALL = 3.1
EAVE = 2.95
OVER = 0.5
RIDGE = 6.7
POSTS_R = (0.2, 3.25, 6.3, 9.35, 12.4)          # long côté (face +x)
STALLS = (1.72, 4.78, 7.82, 10.88)
BEAMS = ((PLINTH, PLINTH + 0.2), (WALL - 0.2, WALL))
YARD = (0.2, 6.6, -6.4, 6.4)
BANNER = (6.1, -5.9)
POLE = 7.2                 # hauteur du mât de l'étendard ennemi
HOLES = {"damaged": [(-2.6, 2.4, 0.6), (-2.2, -3.6, 0.5)],
         "burning": [(-2.4, 2.6, 0.9), (-2.0, -3.4, 0.9), (-3.0, -0.4, 0.7)]}
CUPOLA = 0.75                 # demi-côté du lanterneau


def roof_z(x, y):
    xc = (X0 + X1) / 2
    e = (X1 - X0) / 2 + OVER
    return EAVE + (RIDGE - EAVE) * max(0.0, 1 - abs(x - xc) / e)


def barn_door(cv, side, x0, x1, y0, y1, center, width, height, lit, pal, broken=False):
    """Les grandes portes de la grange : deux battants de planches, renforts
    en Z, encadrement de bois."""
    enemy = pal is PALETTES["ennemi"]
    w = 1 if enemy else 2
    if not lit:
        w -= 1
    r = width / 2

    def motif(a, b):
        out = np.zeros((len(a), 4), np.uint8)
        da = a - center
        frame = (np.abs(da) <= r + 0.2) & (b <= height + 0.2)
        out[frame] = COL["bois"][max(0, w - 1)]
        out[frame & (b > height + 0.08)] = COL["bois"][w]
        d = (np.abs(da) <= r) & (b <= height)
        f = ((da + r) / 0.3) % 1.0
        out[d] = COL["bois"][w + 1]
        out[d & (f < 0.15)] = COL["bois"][w]
        out[d & (f > 0.85)] = COL["bois"][w + 2]
        # renforts : traverses haute et basse, écharpe en diagonale par battant
        leaf = np.where(da < 0, da + r, da)     # 0..r dans chaque battant
        rail = d & ((np.abs(b - 0.35) < 0.1) | (np.abs(b - (height - 0.35)) < 0.1))
        diag = d & (np.abs((b - 0.35) - leaf / r * (height - 0.7)) < 0.12) & (b > 0.35) & (b < height - 0.35)
        out[rail | diag] = COL["bois"][w]
        out[(rail | diag) & (b % 0.5 < 0.05)] = COL["bois"][max(0, w - 1)]
        out[d & (np.abs(da) < 0.05)] = COL["bois"][0]
        # poignées
        out[d & (np.abs(np.abs(da) - 0.22) < 0.05) & (np.abs(b - height * 0.48) < 0.12)] = COL["brume"][0]
        if broken:
            hole = d & (((da - 0.6) ** 2 + (b - height * 0.45) ** 2) < 0.22)
            out[hole] = tb.INSIDE
        return out
    tb.wall_face(cv, side, x0, x1, y0, y1, 0, height + 0.25, motif)


def stall_door(cv, x0, x1, y0, y1, center, pal, broken=False):
    """Une porte de box sur le long côté à l'ombre : coupée en deux, le bas
    fermé, le haut ouvert sur la pénombre de l'écurie."""
    enemy = pal is PALETTES["ennemi"]
    w = 1 if not enemy else 0
    r = 0.72
    top = 2.45

    def motif(a, b):
        out = np.zeros((len(a), 4), np.uint8)
        da = a - center
        frame = (np.abs(da) <= r + 0.16) & (b <= top + 0.16)
        out[frame] = COL["bois"][w]
        low = (np.abs(da) <= r) & (b <= 1.3)
        f = ((da + r) / 0.29) % 1.0
        out[low] = COL["bois"][w + 1]
        out[low & (f < 0.16)] = COL["bois"][w]
        out[low & (b > 1.18)] = COL["bois"][w + 2]
        diag = low & (np.abs(b - 0.15 - (da + r) / (2 * r) * 1.0) < 0.1)
        out[diag] = COL["bois"][w]
        hi = (np.abs(da) <= r) & (b > 1.3) & (b <= top)
        out[hi] = tb.INSIDE
        if broken:
            out[low & (((da + 0.2) ** 2 + (b - 0.7) ** 2) < 0.1)] = tb.INSIDE
        return out
    tb.wall_face(cv, "right", x0, x1, y0, y1, 0, top + 0.2, motif)


HORSE = [
    ".....oo..............",
    "....oBBo.............",
    "....oBBBo............",
    "...mmBBBBo...........",
    "..mmmBBBBBoo.........",
    ".mmmBBBBBBBBoo.......",
    ".mmBBBeeBBBBBBoo.....",
    ".mmBBBeeBBBBBBBBo....",
    "..mBBBBBBBBBBBBBBo...",
    "..mbBBBBBoobBBBBBBo..",
    "...bBBBBo...obBBBMMo.",
    "...bBBBo.....oBBMMMMo",
    "...bBBBo......oMMnMMo",
    "...bbBBo......oMMMMMo",
    "...bbBBo.......ooooo.",
]


# Les robes des deux chevaux (sombre, robe, ombre, crinière) et leur box.
COATS = ((COL["bois"][1], COL["automne"][2], COL["automne"][1], COL["bois"][0]),
         (COL["pierre"][1], COL["mur"][3], COL["mur"][4], COL["brume"][1]))
HORSE_STALLS = (STALLS[0], STALLS[2])
HORSE_OX, HORSE_OY = 4, 11                      # le pied du dessin dans sa grille


def horse_foot(stall):
    """Le point (x, y, z) où le cou du cheval passe la porte de son box."""
    return X1 + 0.05, Y1 - stall + 0.05, 1.74


def horse_head(lay, x, y, z, coat, rows=HORSE, ox=HORSE_OX):
    """Une tête de cheval qui passe par le haut d'une porte de box, tournée
    vers la cour (vers +x, en bas à droite de l'écran)."""
    cols = {"B": coat[1], "b": coat[2], "o": coat[0], "m": coat[3], "M": COL["mur"][3],
            "e": tb.INSIDE, "n": COL["bois"][1]}
    mb.grid_sprite(lay, rows, cols, x, y, z, ox=ox, oy=HORSE_OY)
    tb.outline(lay)


def gable_motif(pal, plinth, wall, width):
    """Le pignon de devant (face +y, éclairé) : colombages en bas, planches
    verticales dans le triangle."""
    lower = mb.wall_motif(pal, True, (0.2, width - 0.2), BEAMS, base_z=plinth, top_z=wall, seed=3)
    enemy = pal is PALETTES["ennemi"]
    boards = tb.planks_motif("bois", 2 if enemy else 3, 0.3)
    stone = tb.stone_motif("pierre", 3)

    def m(a, b):
        out = lower(a, b)
        tri = b >= wall
        if tri.any():
            out[tri] = boards(a[tri], b[tri])
        low = b < plinth
        if low.any():
            out[low] = stone(a[low], b[low])
        return out
    return m


def hayloft(cv, pal, state):
    """La porte du fenil dans le triangle du pignon, avec du foin qui
    dépasse, et la poutre de la poulie au-dessus."""
    xc = (X0 + X1) / 2
    L = X1 - X0
    zc = WALL + 1.05

    def motif(a, b):
        out = np.zeros((len(a), 4), np.uint8)
        da = a - L / 2
        fr = (np.abs(da) <= 0.68) & (np.abs(b - zc) <= 0.62)
        out[fr] = COL["bois"][1]
        op = (np.abs(da) <= 0.52) & (np.abs(b - zc) <= 0.48)
        out[op] = tb.INSIDE
        hay = op & (b < zc - 0.48 + 0.32 + 0.12 * np.sin(da * 13.0))
        out[hay] = COL["automne"][3]
        out[hay & ((da * 9.0) % 1.0 < 0.3)] = COL["sable"][4]
        if state != "intact":
            out[hay] = COL["automne"][1]
        return out
    tb.wall_face(cv, "left", X0, X1, Y0, Y1, zc - 0.7, zc + 0.7, motif)


def hoist(cv, state):
    """La poutre de la poulie au-dessus du fenil, devant la rive du toit."""
    xc = (X0 + X1) / 2
    zb = RIDGE - 0.75
    for k, c in enumerate((COL["bois"][3], COL["bois"][2], COL["bois"][1])):
        line3(cv, (xc, Y1, zb - k * 0.035), (xc, Y1 + 1.0, zb - k * 0.035), c, 1)
    px, py = (round(v) for v in cv.p(xc, Y1 + 0.85, zb))
    disc(cv, px, py + 4, 3, 3, (COL["brume"][0], COL["brume"][1], COL["brume"][2], COL["brume"][3]))
    if state != "burning":
        for k in range(8, 34):
            cv.put(px - 2, py + k, COL["sable"][1])
            cv.put(px + 2, py + k + (0 if k < 26 else 0), COL["sable"][0] if k < 20 else COL["sable"][1])
        # une botte de foin suspendue
        rect(cv, px - 6, py + 34, px + 6, py + 44, COL["automne"][3])
        rect(cv, px - 6, py + 34, px + 6, py + 35, COL["sable"][4])
        rect(cv, px + 3, py + 36, px + 6, py + 44, COL["automne"][2])
        rect(cv, px - 6, py + 39, px + 6, py + 39, COL["bois"][1])


def cupola(cv, pal, state):
    """Le lanterneau d'aération sur le faîte, coiffé d'un petit toit et
    d'une girouette."""
    xc, yc = (X0 + X1) / 2, -0.3
    s = CUPOLA
    zb, zt = RIDGE - 0.9, RIDGE + 0.9
    enemy = pal is PALETTES["ennemi"]
    for side in ("left", "right"):
        lit = side == "left"
        lv = 3 if lit else 2
        if enemy:
            lv -= 1

        def louvres(a, b, lv=lv):
            out = np.empty((len(a), 4), np.uint8)
            out[:] = COL["bois"][lv]
            sl = (np.abs(a - s) < s - 0.22) & (b > zb + 0.95) & (b < zt - 0.2)
            out[sl] = tb.INSIDE
            out[sl & ((b * 6.0) % 1.0 < 0.45)] = COL["bois"][lv - 1]
            out[(a < 0.12) | (a > 2 * s - 0.12)] = COL["bois"][lv - 1]
            return out
        tb.wall_face(cv, side, xc - s, xc + s, yc - s, yc + s, zb, zt, louvres)
    holes = [(xc + 0.3, yc + 0.3, 0.35)] if state == "burning" else []
    tb.hip_roof(cv, xc - s - 0.35, xc + s + 0.35, yc - s - 0.35, yc + s + 0.35, zt - 0.1, zt + 1.15,
                s + 0.35, pal["roof"], holes=holes)
    # girouette
    top = cv.p(xc, yc, zt + 2.2)
    base = cv.p(xc, yc, zt + 1.05)
    x = round(top[0])
    for y in range(round(top[1]), round(base[1])):
        cv.put(x, y, COL["bois"][1])
    if state in ("intact", "damaged"):
        y = round(top[1]) + 5
        rect(cv, x - 8, y, x + 7, y, COL["bois"][1])
        for k, w in enumerate((1, 2, 3, 2, 1)):
            rect(cv, x + 8, y - 2 + k, x + 8 + w, y - 2 + k, COL["automne"][2])
        rect(cv, x - 11, y - 3, x - 8, y - 1, COL["automne"][3])
        rect(cv, x - 11, y + 1, x - 8, y + 3, COL["automne"][3])
    cv.put(x, round(top[1]) - 1, COL["automne"][3])


def barn(cv, pal, state, rng):
    lay = layer(cv)
    enemy = pal is PALETTES["ennemi"]
    broken = state in ("damaged", "burning")
    # long côté à l'ombre (face +x), avec les box
    tb.wall_face(lay, "right", X0, X1, Y0, Y1, 0, PLINTH, tb.stone_motif("pierre", 2))
    wr = tb.wall_face(lay, "right", X0, X1, Y0, Y1, PLINTH, WALL,
                      mb.wall_motif(pal, False, POSTS_R, BEAMS, base_z=PLINTH, top_z=WALL, seed=4))
    for i, c in enumerate(STALLS):
        stall_door(lay, X0, X1, Y0, Y1, c, pal, broken=(state == "burning" and i == 1))
    # pignon éclairé (face +y)
    L = X1 - X0
    gm = mb.gable_wall(lay, "y", X0, X1, Y0, Y1, WALL, RIDGE - 0.3, gable_motif(pal, PLINTH, WALL, L))
    barn_door(lay, "left", X0, X1, Y0, Y1, L / 2, 3.0, 2.55, True, pal, broken=(state == "burning"))
    for c in (0.75, L - 0.75):
        if enemy:
            mb.drape(lay, "left", X0, X1, Y0, Y1, c, WALL - 0.3, 0.5, 1.3, COL["automne"][0], COL["bois"][1],
                     pal["emblem"])
        else:
            # un fer à cheval porte-bonheur de chaque côté de la porte
            def shoe(a, b, c=c):
                out = np.zeros((len(a), 4), np.uint8)
                da, db = a - c, b - 2.0
                d = np.sqrt(da * da + db * db)
                ring = (d < 0.26) & (d > 0.13) & (db > -0.18)
                out[ring] = COL["pierre"][1]
                out[ring & (da < 0) & (db > 0)] = COL["pierre"][3]
                return out
            tb.wall_face(lay, "left", X0, X1, Y0, Y1, 1.6, 2.4, shoe)
    hayloft(lay, pal, state)
    holes = HOLES.get(state, [])
    soot_spots = [(x, y, r + 1.3) for x, y, r in holes] if state == "burning" else []
    mb.gable_roof(lay, "y", X0 - OVER, X1 + OVER, Y0 - OVER, Y1 + OVER, EAVE - 0.15, RIDGE, pal["roof"],
                  holes=holes, soot=soot_spots)
    hoist(lay, state)
    cupola(lay, pal, state)
    wallmask = wr | gm
    if state == "damaged":
        tb.cracks(lay, wallmask, 9, rng)
    elif state == "burning":
        tb.cracks(lay, wallmask, 13, rng)
        for x, y, z in ((X1, 2.0, 2.2), (X1, -4.0, 2.4), (X0 + 1.5, Y1, 3.0)):
            px, py = lay.p(x, y, z)
            tb.soot(lay, wallmask, px, py - 14, 50, rng, 0.55)
        lay.glass[:] = False
    stamp(cv, lay)


# --- Le paddock ------------------------------------------------------------------
def trough(cv, x, y, length, pal, broken=False):
    """L'abreuvoir : un bac de planches le long de y, plein d'eau."""
    lay = layer(cv)
    w = 0.35
    x0, x1, y0, y1 = x - w, x + w, y - length / 2, y + length / 2
    lv = 2 if pal is not PALETTES["ennemi"] else 1
    for xx, yy in ((x0 + 0.1, y0 + 0.1), (x0 + 0.1, y1 - 0.1), (x1 - 0.1, y0 + 0.1), (x1 - 0.1, y1 - 0.1)):
        mb.wood_box(lay, xx - 0.07, xx + 0.07, yy - 0.07, yy + 0.07, 0, 0.3, lv)
    pl = lambda lit: tb.planks_motif("bois", lit, 0.2, vertical=False)
    mb.box(lay, x0, x1, y0, y1, 0.25, 0.8, None, pl(lv + 1), pl(lv))
    if not broken:
        def water(a, b):
            out = np.empty((len(a), 4), np.uint8)
            out[:] = COL["eau"][2]
            rip = ((a * 2.2 + b * 0.8) % 1.0) < 0.12
            out[rip] = COL["eau"][4]
            out[(b < 0.12)] = COL["eau"][1]
            return out
        lay.face((x0 + 0.08, y0 + 0.08, 0.72), (0, 1, 0), (1, 0, 0),
                 [(0, 0), (length - 0.16, 0), (length - 0.16, 2 * w - 0.16), (0, 2 * w - 0.16)], water)
    # rebords
    mb.box(lay, x0, x1, y0, y0 + 0.08, 0.8, 0.86, tb.solid(COL["bois"][lv + 2]), None, None)
    mb.box(lay, x0, x1, y1 - 0.08, y1, 0.8, 0.86, tb.solid(COL["bois"][lv + 2]), None, None)
    mb.box(lay, x0, x0 + 0.08, y0, y1, 0.8, 0.86, tb.solid(COL["bois"][lv + 2]), None, None)
    mb.box(lay, x1 - 0.08, x1, y0, y1, 0.8, 0.86, tb.solid(COL["bois"][lv + 2]), None, None)
    stamp(cv, lay)


def hay_bale(cv, x, y, z=0.0, along="x", burnt=False):
    """Une botte de foin (1,1 × 0,55 × 0,5 m), liée de deux ficelles."""
    lay = layer(cv)
    if along == "x":
        x0, x1, y0, y1 = x - 0.55, x + 0.55, y - 0.28, y + 0.28
    else:
        x0, x1, y0, y1 = x - 0.28, x + 0.28, y - 0.55, y + 0.55
    h = 0.5
    ramp = (COL["automne"][2], COL["automne"][3], COL["sable"][4])
    if burnt:
        ramp = (COL["bois"][1], COL["automne"][1], COL["automne"][2])

    def straw(lit, along_a):
        base = ramp[lit]
        dark = ramp[max(0, lit - 1)] if lit > 0 else COL["automne"][1]

        def m(a, b):
            out = np.empty((len(a), 4), np.uint8)
            out[:] = base
            n = (np.sin(a * 37.0 + np.floor(b * 9.0) * 2.1) > 0.55)
            out[n] = dark
            twine = np.abs(((a - along_a * 0.27) % (along_a * 0.46 + 1e-9)) - 0.0) < 0.05 if along_a else np.zeros(len(a), bool)
            out[twine] = COL["bois"][1]
            return out
        return m
    lx = x1 - x0
    ly = y1 - y0
    # ficelles : sur la face longue, à 1/4 et 3/4
    mb.box(lay, x0, x1, y0, y1, z, z + h, straw(2, 0), straw(1, 0), straw(0, 0))
    long_side = "left" if along == "x" else "right"
    L = lx if along == "x" else ly
    for t in (0.25, 0.75):
        if along == "x":
            line3(lay, (x0 + L * t, y1, z), (x0 + L * t, y1, z + h), COL["bois"][2], 1)
            line3(lay, (x0 + L * t, y1, z + h), (x0 + L * t, y0, z + h), COL["bois"][2], 1)
        else:
            line3(lay, (x1, y1 - L * t, z), (x1, y1 - L * t, z + h), COL["bois"][1], 1)
            line3(lay, (x1, y1 - L * t, z + h), (x0, y1 - L * t, z + h), COL["bois"][2], 1)
    stamp(cv, lay)


def hitching_rail(cv, x, y, length, pal, broken=False):
    """Une barre d'attache le long de y, une selle posée dessus."""
    lay = layer(cv)
    lv = 2 if pal is not PALETTES["ennemi"] else 1
    for yy in (y - length / 2, y + length / 2):
        mb.wood_box(lay, x - 0.08, x + 0.08, yy - 0.08, yy + 0.08, 0, 1.1 if not broken else 0.5, lv)
    if not broken:
        mb.box(lay, x - 0.06, x + 0.06, y - length / 2 - 0.1, y + length / 2 + 0.1, 0.95, 1.08,
               tb.solid(COL["bois"][lv + 2]), tb.solid(COL["bois"][lv + 1]), tb.solid(COL["bois"][lv]))
        # la selle
        px, py = (round(v) for v in lay.p(x, y + 0.3, 1.08))
        saddle = COL["automne"][0] if pal is not PALETTES["ennemi"] else COL["prune"][1]
        disc(lay, px, py - 2, 8, 5, (tb.shade(saddle, 1), saddle, tb.shade(saddle, -1), tb.shade(saddle, -2)))
        rect(lay, px - 7, py + 1, px - 5, py + 9, saddle)
        rect(lay, px + 5, py + 1, px + 7, py + 9, tb.shade(saddle, 1))
        rect(lay, px - 1, py + 2, px + 1, py + 11, COL["bois"][1])
        rect(lay, px - 2, py + 11, px + 2, py + 12, COL["pierre"][2])
    stamp(cv, lay)


def bucket(cv, x, y):
    lay = layer(cv)
    px, py = (round(v) for v in lay.p(x, y, 0))
    for yy in range(py - 9, py + 1):
        for xx in range(px - 4, px + 5):
            t = (xx - px) / 4.5
            lay.put(xx, yy, COL["bois"][3] if t < -0.3 else (COL["bois"][2] if t < 0.4 else COL["bois"][1]))
    rect(lay, px - 4, py - 6, px + 4, py - 6, COL["brume"][1])
    rect(lay, px - 3, py - 11, px + 3, py - 10, COL["eau"][2])
    lay.put(px - 4, py - 10, COL["bois"][3])
    lay.put(px + 4, py - 10, COL["bois"][1])
    for k in range(-4, 5):
        lay.put(px + k, py - 14 + abs(k) // 2, COL["brume"][0])
    stamp(cv, lay)


def loose_hay(cv, x, y, r, rng):
    """Du foin éparpillé au sol."""
    for _ in range(int(40 * r * r)):
        a = rng.random() * 6.283
        d = rng.random() ** 0.6 * r
        px, py = cv.p(x + d * np.cos(a), y + d * np.sin(a), 0)
        c = rng.choice((COL["automne"][3], COL["sable"][4], COL["automne"][2]))
        L = rng.choice((2, 3, 4))
        s = rng.choice((-1, 0, 1))
        for k in range(L):
            cv.put(round(px) + k, round(py) + (k * s) // 2, c)


def paddock(cv, pal, state, pad):
    enemy = pal is PALETTES["ennemi"]
    ruin = state == "ruin"
    rng = random.Random(9)
    loose_hay(cv, 2.2, 4.4, 1.2, random.Random(1))
    loose_hay(cv, 1.4, -1.0, 0.8, random.Random(2))
    if not ruin:
        mb.blob_shadow(cv, 3.0, -2.6, 0.7, 1.7, pad)
        mb.blob_shadow(cv, 2.4, 4.6, 1.2, 0.8, pad)
    items = [
        (2.6 - 2.6, lambda: trough(cv, 2.6, -2.6, 2.8, pal, broken=ruin)),
        (5.2 + 1.2, lambda: hitching_rail(cv, 5.2, 1.2, 2.6, pal, broken=ruin)),
        (1.6 + 4.6, lambda: hay_bale(cv, 1.6, 4.6, burnt=ruin)),
        (1.6 + 5.3, lambda: hay_bale(cv, 1.6, 5.3, along="x", burnt=ruin)),
        (2.6 + 4.1, lambda: hay_bale(cv, 2.6, 4.1, along="y", burnt=ruin)),
        (1.6 + 4.9 + 0.1, lambda: None if ruin else hay_bale(cv, 1.6, 4.95, 0.5)),
        (3.6 - 1.2, lambda: bucket(cv, 3.6, -1.2)),
    ]
    if enemy:
        items.append((BANNER[0] + BANNER[1], lambda: mb.standard(cv, *BANNER, POLE, pal, state)))
    for _, draw in sorted(items, key=lambda t: t[0]):
        draw()
    if enemy:
        mb.stakes_x(cv, 7.0, -6.6, 6.4, random.Random(4), broken=ruin)
        mb.stakes(cv, 1.4, 6.6, 7.0, random.Random(3), broken=ruin)
    else:
        mb.fence(cv, [((7.0, -6.9), (7.0, 7.0)), ((0.0, 7.0), (7.0, 7.0))], rng, broken=ruin)


def stable(pal, state="intact", seed=7):
    rng = random.Random(seed)
    cv = tb.Canvas(*CANVAS, ANCHOR)
    pad = tb.ground_pad(cv, HALF, lit=3)
    mb.sand_yard(cv, *YARD)
    xc = (X0 + X1) / 2
    tb.cast_shadow(cv, [(X0, Y0), (X1, Y0), (X1, Y1), (X0, Y1)],
                   [(X1 + OVER, Y1 + OVER, EAVE), (xc, Y1 + OVER, RIDGE), (xc, Y0 - OVER, RIDGE),
                    (X1 + OVER, Y0 - OVER, EAVE), (xc + CUPOLA, -0.3, RIDGE + 2.0)],
                   clip=pad, color=COL["sable"][2])
    barn(cv, pal, state, rng)
    paddock(cv, pal, state, pad)
    tb.outline(cv)
    fire = [tuple(round(v) for v in cv.p(x, y, roof_z(x, y))) for x, y, _ in HOLES["burning"]]
    return cv, fire


def stable_ruin(pal, seed=11):
    rng = random.Random(seed)
    cv = tb.Canvas(*CANVAS, ANCHOR)
    pad = tb.ground_pad(cv, HALF, lit=3)
    mb.sand_yard(cv, *YARD)
    posts_y = (0.2, X1 - X0 - 0.2)
    mb.ruin_walls(cv, pal, X0, X1, Y0, Y1, PLINTH, posts_y, POSTS_R, BEAMS, 5)
    mb.fallen_beams(cv, ((-5.8, -5.0, -2.0, -1.0), (-4.5, 1.0, -1.5, 4.5), (-6.0, 3.0, -3.5, -0.5)))
    for (x, y, r) in ((-4.0, -3.5, 1.4), (-3.0, 2.5, 1.5), (-5.0, 0.5, 1.0), (-2.0, -0.8, 0.9)):
        mb.rubble(cv, x, y, r, rng, pal["rubble"])
    mb.ruin_front(cv, pal, X0, X1, Y0, Y1, PLINTH, posts_y, POSTS_R, BEAMS, 5)
    for (x, y, r) in ((X1 + 0.8, -2.0, 0.9), (-3.5, Y1 + 0.9, 1.0), (X1 + 0.7, 3.5, 0.7)):
        mb.rubble(cv, x, y, r, rng, pal["rubble"])
    paddock(cv, pal, "ruin", pad)
    tb.outline(cv)
    return cv


def main():
    mb.write_all("stable", stable, stable_ruin, CANVAS, ANCHOR)


if __name__ == "__main__":
    main()
