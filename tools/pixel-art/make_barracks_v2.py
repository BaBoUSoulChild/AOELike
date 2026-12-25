"""La caserne au nouveau style (décors façon Pop'n TwinBee), du village et
du camp ennemi.

    python3 -B tools/pixel-art/make_barracks_v2.py [--sheet PLANCHE.png]

Une longue salle d'armes au toit à deux pans, le faîte dans le sens de la
longueur, posée au fond de l'emprise ; devant elle, sur le côté éclairé, une
cour d'entraînement de terre battue avec deux mannequins de paille, un
râtelier de lances et de boucliers, et un étendard à son mât. Sur la façade,
des boucliers ronds accrochés entre les fenêtres. Militaire, mais mignonne.

- en bois : soubassement de pierres rondes, murs crème à colombages, toit
  rose en écailles (les matières de la Maison commune) ;
- en pierre : murs de pierres rondes et toit lilas ;
- ennemie (camp des pillards, mode Conquête) : mêmes formes, mais toit
  prune, bois sombre, enduit ocre, tentures rouille au lieu des boucliers,
  étendard rouille à tête de mort crème et une rangée de pieux devant la
  cour. Pas de noir : les teintes les plus sombres restent prune.

Dessinée à sa taille d'affichage (docs/12-direction-artistique.md) : emprise
de 5 × 5 tuiles (15 m), 30 pixels par mètre en hauteur, montrée à l'échelle
1. Toile CANVAS, centre de l'emprise en ANCHOR.

Écrit dans assets/ (rangement : resources/dessins.cfg) : barracks.png, barracks_stone.png et
enemy_barracks.png, chacun avec _damaged (tuiles arrachées, fissures, vitres
cassées), _burning (trous plus grands et suie ; le jeu ajoute les flammes)
et _ruin (pans de murs bas déchiquetés, poutres et tuiles tombées).
Affiche les constantes à recopier dans scenes/entities/barracks.gd (zones de
clic, points du feu).

Ce script porte aussi les outils que make_stable_v2.py reprend : toit à
deux pans, pignon, petites boîtes (bottes de foin, abreuvoir, clôtures),
calques à contour, étendard, ruine.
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

# Une rampe de plus pour le camp ennemi : le prune des toits, du plus sombre
# (la couleur d'un trou, jamais plus sombre) au plus clair. On l'inscrit dans
# twinbee pour que shade() et le contour la connaissent.
PRUNE = ["#5a4250", "#6e5068", "#86627c", "#a07a92", "#bc98aa"]
tb.COL["prune"] = [tb.hx(c) for c in PRUNE]
for _i, _c in enumerate(tb.COL["prune"]):
    tb._WHERE.setdefault(_c[:3], ("prune", _i))

# --- Les trois habits d'un même bâtiment -----------------------------------------
# lit/shade : (enduit, enduit sombre, poutre, chant de poutre) pour la face
# éclairée et la face à l'ombre.
PALETTES = {
    "bois": {
        "walls": "enduit", "roof": "rose",
        "lit": (COL["mur"][4], COL["mur"][3], COL["bois"][2], COL["bois"][1]),
        "shade": (COL["mur"][2], COL["mur"][1], COL["bois"][1], COL["bois"][0]),
        "flowers": True, "rubble": "rose",
        "banner": (COL["eau"][3], COL["eau"][2], COL["eau"][1]),
        "emblem": COL["mur"][4],
    },
    "pierre": {
        "walls": "pierre", "roof": "lilas",
        "lit": (COL["mur"][4], COL["mur"][3], COL["bois"][2], COL["bois"][1]),
        "shade": (COL["mur"][2], COL["mur"][1], COL["bois"][1], COL["bois"][0]),
        "flowers": True, "rubble": "lilas",
        "banner": (COL["eau"][3], COL["eau"][2], COL["eau"][1]),
        "emblem": COL["mur"][4],
    },
    "ennemi": {
        "walls": "enduit", "roof": "prune",
        "lit": (COL["sable"][1], COL["sable"][0], COL["bois"][0], tb.INSIDE),
        "shade": (COL["automne"][0], COL["bois"][1], tb.INSIDE, tb.INSIDE),
        "flowers": False, "rubble": "prune",
        "banner": (COL["automne"][1], COL["automne"][0], COL["bois"][0]),
        "emblem": COL["mur"][4],
    },
}


def plaster(pal, lit, posts=(), beams=(), braces=(), base_z=0.0, top_z=None):
    """Enduit et colombages aux couleurs de la palette (twinbee.plaster_motif
    n'a que celles du village)."""
    pl, pl2, wood, wood2 = pal["lit" if lit else "shade"]

    def motif(a, b):
        z = b
        wd = np.zeros(len(a), bool)
        wd_edge = np.zeros(len(a), bool)
        for x in posts:
            wd |= np.abs(a - x) < 0.17
            wd_edge |= (a - x > 0.1) & (a - x < 0.17)
        for z0, z1 in beams:
            wd |= (z >= z0) & (z < z1)
            wd_edge |= (z >= z0) & (z < z0 + 0.07)
        for a0, z0, a1, z1 in braces:
            t = (a - a0) / (a1 - a0)
            zz = z0 + t * (z1 - z0)
            wd |= (t >= 0) & (t <= 1) & (np.abs(z - zz) < 0.15)
        ao = (z - base_z) < 0.25
        if top_z is not None:
            ao |= (top_z - z) < 0.45
        return tb.pick(len(a), [wd & wd_edge, wd, ao], [wood2, wood, pl2], pl)
    return motif


def with_plinth(motif, plinth, lit):
    """Le même motif, avec un soubassement de pierres rondes sous `plinth`."""
    stone = tb.stone_motif("pierre", lit)

    def m(a, b):
        out = motif(a, b)
        low = b < plinth
        if low.any():
            out[low] = stone(a[low], b[low])
        return out
    return m


def wall_motif(pal,lit, posts=(), beams=(), braces=(), base_z=0.0, top_z=None, seed=0):
    if pal["walls"] == "pierre":
        return tb.stone_motif("pierre", 3 if lit else 2, seed=seed)
    return plaster(pal, lit, posts, beams, braces, base_z, top_z)


# --- Calques -------------------------------------------------------------------
def layer(cv):
    """Un calque vide de la taille de la toile : on y dessine un objet, on le
    détoure (contour coloré), puis on le pose sur la toile."""
    return tb.Canvas(cv.w, cv.h, (cv.ax, cv.ay))


def stamp(cv, lay, outline=True):
    if outline:
        tb.outline(lay)
    m = lay.a[..., 3] > 0
    cv.a[m] = lay.a[m]
    cv.glass[m] = lay.glass[m]
    return m


# --- Toit à deux pans --------------------------------------------------------------
def decorate(motif, to_xy, holes=(), soot=()):
    """Trous et suie sur un pan de toit (repris de twinbee.hip_roof)."""
    def m(a, b):
        out = motif(a, b)
        if not holes and not soot:
            return out
        X, Y = to_xy(a, b)
        n1 = tb.vnoise(X, Y, 1.3, 1)
        n2 = tb.vnoise(X, Y, 3.1, 2)
        for (hxp, hyp, r) in soot:
            dd = np.sqrt((X - hxp) ** 2 + (Y - hyp) ** 2) / r
            k = np.clip((1.0 - dd) * 0.9 + (n1 - 0.5) * 0.6, 0, 0.6)
            out[:, :3] = (out[:, :3] * (1 - k[:, None]) + np.array(tb.SOOT[:3]) * k[:, None]).astype(np.uint8)
        for (hxp, hyp, r) in holes:
            dd = np.sqrt((X - hxp) ** 2 + (Y - hyp) ** 2) / r + (n1 - 0.5) * 0.7 + (n2 - 0.5) * 0.3
            rim = dd < 1.45
            out[rim & (n2 > 0.35)] = COL["bois"][2]
            out[(dd >= 1.0) & (dd < 1.15)] = COL["bois"][1]
            hole = dd < 1.0
            out[hole] = tb.INSIDE
            raf = hole & (((X + Y) * 1.1) % 1.0 < 0.2)
            out[raf] = COL["bois"][0]
            miss = (dd > 1.2) & (dd < 2.2) & (n2 > 0.8)
            out[miss] = COL["bois"][1]
        return out
    return m


def gable_roof(cv, along, x0, x1, y0, y1, z_eave, z_ridge, ramp, holes=(), soot=(), board=None):
    """Toit à deux pans sur [x0,x1]×[y0,y1] (débords compris), faîte au
    milieu, dans le sens `along` ('x' ou 'y'). Le pan de devant (face +y si
    le faîte suit x, face +x s'il suit y) cache celui de derrière ; la rive
    du pignon de devant (x1 ou y1) porte une planche de bois. Rend le masque
    du pan de devant."""
    if along == "x":
        run = (y1 - y0) / 2.0
        L = math.hypot(run, z_ridge - z_eave)
        s, c = run / L, (z_ridge - z_eave) / L
        length = x1 - x0
        back = ((x0, y0, z_eave), (1, 0, 0), (0, s, c))
        front = ((x0, y1, z_eave), (1, 0, 0), (0, -s, c))
        lit_back, lit_front = 1, 3
    else:
        run = (x1 - x0) / 2.0
        L = math.hypot(run, z_ridge - z_eave)
        s, c = run / L, (z_ridge - z_eave) / L
        length = y1 - y0
        back = ((x0, y0, z_eave), (0, 1, 0), (s, 0, c))
        front = ((x1, y0, z_eave), (0, 1, 0), (-s, 0, c))
        lit_back, lit_front = 3, 2
    masks = []
    for (o, A, Bv), lit in ((back, lit_back), (front, lit_front)):
        o3, A3, B3 = np.array(o, float), np.array(A, float), np.array(Bv, float)

        def to_xy(a, b, o3=o3, A3=A3, B3=B3):
            return o3[0] + a * A3[0] + b * B3[0], o3[1] + a * A3[1] + b * B3[1]
        motif = decorate(tb.tiles_motif(ramp, lit, ridge=L), to_xy, holes, soot)
        masks.append(cv.face(o, A, Bv, [(0, 0), (length, 0), (length, L), (0, L)], motif))
    # rive du pignon de devant : une planche le long des deux rampants
    t = 0.32
    wood = COL["bois"][1] if along == "x" else COL["bois"][2]
    if board is not None:
        wood = board
    if along == "x":
        yc = (y0 + y1) / 2
        pts = [(x1, y0, z_eave), (x1, yc, z_ridge), (x1, y1, z_eave),
               (x1, y1, z_eave - t), (x1, yc, z_ridge - t), (x1, y0, z_eave - t)]
    else:
        xc = (x0 + x1) / 2
        pts = [(x0, y1, z_eave), (xc, y1, z_ridge), (x1, y1, z_eave),
               (x1, y1, z_eave - t), (xc, y1, z_ridge - t), (x0, y1, z_eave - t)]
    cv.poly(pts, wood)
    # le liseré clair du haut de la planche
    for (p, q) in ((pts[0], pts[1]), (pts[1], pts[2])):
        line3(cv, p, q, tb.shade(wood, -1), 1)
    return masks[1]


def gable_wall(cv, along, x0, x1, y0, y1, z_eave, z_ridge, motif):
    """Le pignon (mur en pentagone) au bout de devant du bâtiment."""
    if along == "x":
        d = y1 - y0
        return cv.face((x1, y1, 0), (0, -1, 0), (0, 0, 1),
                       [(0, 0), (d, 0), (d, z_eave), (d / 2, z_ridge), (0, z_eave)], motif)
    d = x1 - x0
    return cv.face((x0, y1, 0), (1, 0, 0), (0, 0, 1),
                   [(0, 0), (d, 0), (d, z_eave), (d / 2, z_ridge), (0, z_eave)], motif)


# --- Petits outils ---------------------------------------------------------------
def line3(cv, p, q, color, width=1, dx=0):
    """Un trait entre deux points 3D, épais de `width` pixels vers le bas."""
    a = cv.p(*p)
    b = cv.p(*q)
    n = int(max(abs(b[0] - a[0]), abs(b[1] - a[1]))) + 1
    for i in range(n + 1):
        t = i / n
        px = round(a[0] + (b[0] - a[0]) * t)
        py = round(a[1] + (b[1] - a[1]) * t)
        for k in range(width):
            cv.put(px + dx, py + k, color)


def box(cv, x0, x1, y0, y1, z0, z1, top=None, left=None, right=None):
    """Un pavé : face de droite (+x, ombre), de gauche (+y, lumière), dessus."""
    if right is not None:
        cv.face((x1, y1, 0), (0, -1, 0), (0, 0, 1), [(0, z0), (y1 - y0, z0), (y1 - y0, z1), (0, z1)], right)
    if left is not None:
        cv.face((x0, y1, 0), (1, 0, 0), (0, 0, 1), [(0, z0), (x1 - x0, z0), (x1 - x0, z1), (0, z1)], left)
    if top is not None:
        cv.face((x0, y0, z1), (1, 0, 0), (0, 1, 0), [(0, 0), (x1 - x0, 0), (x1 - x0, y1 - y0), (0, y1 - y0)], top)


def wood_box(cv, x0, x1, y0, y1, z0, z1, lit=2):
    box(cv, x0, x1, y0, y1, z0, z1, tb.solid(COL["bois"][min(4, lit + 1)]),
        tb.solid(COL["bois"][lit]), tb.solid(COL["bois"][max(0, lit - 1)]))


def blob_shadow(cv, x, y, rx, ry, clip=None):
    """Une petite ombre claire au sol, décalée vers la droite."""
    def motif(a, b):
        out = np.zeros((len(a), 4), np.uint8)
        d = (a / rx) ** 2 + (b / ry) ** 2
        out[d < 1.0] = COL["sable"][2]
        return out
    return cv.face((x + 0.25, y - 0.15, 0), (1, 0, 0), (0, 1, 0),
                   [(-rx, -ry), (rx, -ry), (rx, ry), (-rx, ry)], motif, clip)


def grid_sprite(cv, rows, colors, x, y, z=0.0, ox=None, oy=None):
    """Un petit dessin au pixel près (une lettre par couleur, '.' : vide),
    posé avec son pied (milieu du bas) sur le point (x, y, z)."""
    h = len(rows)
    w = max(len(r) for r in rows)
    px, py = cv.p(x, y, z)
    ox = w // 2 if ox is None else ox
    oy = h - 1 if oy is None else oy
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch != "." and ch != " ":
                cv.put(round(px) - ox + i, round(py) - oy + j, colors[ch])


# --- Décor de façade ------------------------------------------------------------
def round_shield(cv, side, x0, x1, y0, y1, center, zc, r, field, field2, rim=None, boss=None):
    """Un bouclier rond accroché au mur, deux quartiers de couleur."""
    rim = rim or COL["bois"][1]
    boss = boss or COL["pierre"][4]

    def motif(a, b):
        out = np.zeros((len(a), 4), np.uint8)
        da, db = a - center, b - zc
        d2 = da * da + db * db
        out[d2 <= r * r] = rim
        f = d2 <= (r - 0.1) ** 2
        out[f] = field
        out[f & ((da > 0) ^ (db > 0))] = field2
        out[f & (d2 > (r - 0.18) ** 2) & (da < 0) & (db > 0)] = tb.shade(field, -1)
        out[d2 <= 0.13 ** 2] = boss
        out[(d2 <= 0.13 ** 2) & (da > 0.02) & (db < 0)] = COL["pierre"][2]
        return out
    tb.wall_face(cv, side, x0, x1, y0, y1, zc - r - 0.1, zc + r + 0.1, motif)


def drape(cv, side, x0, x1, y0, y1, center, ztop, w, h, c, c2, emblem=None):
    """Une tenture pendue au mur (pointe en bas)."""
    def motif(a, b):
        out = np.zeros((len(a), 4), np.uint8)
        da = a - center
        tip = ztop - h + 0.35 * (1 - np.abs(da) / (w / 2))
        m = (np.abs(da) <= w / 2) & (b <= ztop) & (b >= tip)
        out[m] = c
        out[m & (np.abs(da) > w / 2 - 0.09)] = c2
        out[m & (b > ztop - 0.12)] = COL["bois"][0]
        if emblem is not None:
            e = m & (np.abs(da) < 0.16) & (np.abs(b - (ztop - h * 0.42)) < 0.16)
            out[e] = emblem
            out[e & (np.abs(da) > 0.03) & (np.abs(da) < 0.09) & (b > ztop - h * 0.42)] = c2
        return out
    tb.wall_face(cv, side, x0, x1, y0, y1, ztop - h - 0.1, ztop + 0.05, motif)


# Têtes de mort et épées croisées des étendards (une case : un pixel).
SKULL = [
    "..xxxxx..",
    ".xxxxxxx.",
    "xxxxxxxxx",
    "xx..x..xx",
    "xx..x..xx",
    "xxxx.xxxx",
    ".xxxxxxx.",
    "..x.x.x..",
    "..xxxxx..",
]
SWORDS = [
    "x.......x",
    ".x.....x.",
    "..x...x..",
    "...x.x...",
    "....x....",
    "...x.x...",
    "xxx...xxx",
    ".x.....x.",
    "x.......x",
]


# La bannière d'un étendard, en mètres : largeur, hauteur, creux des pointes,
# et son bord haut sous le sommet du mât.
BAN_W, BAN_H, BAN_CUT, BAN_DROP = 1.35, 2.1, 0.45, 0.25


def standard(cv, x, y, height, pal, state):
    """Un étendard : un mât et sa traverse, dans le plan face +y (éclairé).
    Sa bannière flotte au vent : elle est tirée à part (banner_cloth, par
    make_motion.py) et le jeu la pose par-dessus. Ruine : un tronçon de mât
    et la bannière au sol."""
    lay = layer(cv)
    _, c, c_lo = pal["banner"]
    pole = (COL["bois"][2], COL["bois"][1])
    top = height if state != "ruin" else 1.3
    # le mât, deux pixels
    a = lay.p(x, y, 0)
    b = lay.p(x, y, top)
    for py in range(round(b[1]), round(a[1]) + 1):
        lay.put(round(a[0]), py, pole[0])
        lay.put(round(a[0]) + 1, py, pole[1])
    # pied du mât : une petite borne de pierre
    box(lay, x - 0.25, x + 0.25, y - 0.25, y + 0.25, 0, 0.35,
        tb.solid(COL["pierre"][4]), tb.solid(COL["pierre"][3]), tb.solid(COL["pierre"][2]))
    if state == "ruin":
        # bannière tombée à plat au pied du mât
        def flat(aa, bb):
            out = np.zeros((len(aa), 4), np.uint8)
            m = (aa >= 0) & (aa <= 1.4) & (bb >= 0) & (bb <= 0.9 + 0.2 * np.sin(aa * 7))
            out[m] = c_lo
            out[m & (bb > 0.3) & (bb < 0.6) & (aa > 0.4) & (aa < 1.0)] = c
            return out
        lay.face((x + 0.4, y + 0.3, 0.02), (1, 0, 0), (0, 1, 0), [(0, 0), (1.4, 0), (1.4, 1.2), (0, 1.2)], flat)
        stamp(cv, lay)
        return
    # boule dorée en haut
    lay.put(round(b[0]), round(b[1]) - 1, COL["automne"][3])
    lay.put(round(b[0]) + 1, round(b[1]) - 1, COL["automne"][2])
    lay.put(round(b[0]), round(b[1]) - 2, COL["automne"][4])
    # traverse
    zt = top - BAN_DROP
    line3(lay, (x - 0.05, y, zt + 0.08), (x + BAN_W + 0.2, y, zt + 0.08), pole[1], 2)
    stamp(cv, lay)


def banner_cloth(lay, x, y, height, pal, burnt, emblem_rows):
    """La bannière à deux pointes d'un étendard, au repos, sans contour.
    Brûlée : déchirée et roussie."""
    c_hi, c, c_lo = pal["banner"]
    W, H, cut = BAN_W, BAN_H, BAN_CUT
    zt = height - BAN_DROP
    torn = random.Random(5)
    rag = [torn.random() for _ in range(40)]

    def ban(aa, bb):
        out = np.zeros((len(aa), 4), np.uint8)
        da = aa - W / 2
        # deux pointes en bas
        bottom = zt - H + cut - cut * (1 - np.abs(np.abs(da) - W / 4) / (W / 4)).clip(0, 1)
        if burnt:
            idx = np.clip((aa / W * 39).astype(int), 0, 39)
            bottom = bottom + 0.3 + np.array(rag)[idx] * 0.7
        m = (aa >= 0) & (aa <= W) & (bb <= zt) & (bb >= bottom)
        out[m] = c
        # plis : bandes plus claires et plus sombres
        f = (aa / 0.45) % 1.0
        out[m & (f < 0.22)] = c_hi
        out[m & (f > 0.8)] = c_lo
        out[m & (bb > zt - 0.12)] = c_lo
        if burnt:
            k = m & (bb < bottom + 0.22)
            out[k] = tb.SOOT
        return out
    lay.face((x + 0.1, y, 0), (1, 0, 0), (0, 0, 1), [(0, zt - H - 0.1), (W, zt - H - 0.1), (W, zt), (0, zt)], ban)
    # l'emblème au milieu de la bannière, au pixel près
    if emblem_rows is not None:
        cx, cy = lay.p(x + 0.1 + W / 2, y, zt - H * 0.42)
        h = len(emblem_rows)
        w = len(emblem_rows[0])
        pts = [(round(cx) - w // 2 + i, round(cy) - h // 2 + j + round(i * 0.5) - w // 4)
               for j, row in enumerate(emblem_rows) for i, ch in enumerate(row) if ch == "x"]
        for (ex, ey) in pts:
            for ddx, ddy in ((1, 0), (0, 1), (1, 1)):
                lay.put(ex + ddx, ey + ddy, c_lo)
        for (ex, ey) in pts:
            lay.put(ex, ey, pal["emblem"])


# --- Cour : mannequin, cible, tonneaux, râtelier, pieux, clôture -----------------
def disc(lay, cx, cy, rx, ry, cols):
    """Un disque (ellipse) ombré en volume, lumière en haut à gauche ; cols :
    (ombre, moyen, clair, reflet)."""
    for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
        for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
            dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            d = dx * dx + dy * dy
            if d > 1.0:
                continue
            t = dx * 0.6 + dy * 0.8
            c = cols[1]
            if t > 0.45 or d > 0.82 and t > 0.0:
                c = cols[0]
            elif t < -0.35 and d < 0.7 and d > 0.12:
                c = cols[3] if t < -0.55 and d < 0.45 else cols[2]
            lay.put(x, y, c)


def rect(lay, x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            lay.put(x, y, c)


STRAW = (COL["automne"][2], COL["automne"][3], COL["sable"][4], COL["mur"][4])


def dummy(cv, x, y, pal, fallen=False):
    """Un mannequin de paille sur son poteau : bras en croix, cible peinte
    sur la poitrine, un vieux casque sur la tête (≈ 2 m)."""
    lay = layer(cv)
    enemy = pal is PALETTES["ennemi"]
    target = COL["automne"][0] if enemy else COL["rose"][1]
    px, py = (round(v) for v in cv.p(x, y, 0))
    if fallen:
        # couché au sol, le poteau cassé
        rect(lay, px - 22, py - 3, px - 4, py - 1, COL["bois"][2])
        rect(lay, px - 22, py - 1, px - 4, py, COL["bois"][1])
        disc(lay, px + 4, py - 5, 12, 7, STRAW)
        disc(lay, px + 4, py - 5, 4, 3, (target, target, COL["mur"][4], COL["mur"][4]))
        disc(lay, px + 20, py - 6, 6, 5, STRAW)
        rect(lay, px - 2, py - 11, px + 10, py - 10, COL["bois"][1])
        stamp(cv, lay)
        return
    # poteau
    rect(lay, px - 2, py - 34, px + 1, py, COL["bois"][2])
    rect(lay, px + 1, py - 34, px + 2, py, COL["bois"][1])
    rect(lay, px - 4, py - 2, px + 4, py, COL["bois"][1])
    # bras : une traverse et deux bottes de paille
    rect(lay, px - 17, py - 43, px + 17, py - 41, COL["bois"][2])
    rect(lay, px - 17, py - 40, px + 17, py - 40, COL["bois"][1])
    for sx in (-15, 15):
        disc(lay, px + sx, py - 41, 5, 4, STRAW)
        rect(lay, px + sx - (2 if sx < 0 else -2), py - 45, px + sx - (2 if sx < 0 else -2), py - 38, COL["bois"][1])
    # corps
    disc(lay, px, py - 38, 9, 13, STRAW)
    for k in (-50, -27):
        rect(lay, px - 7, py + k + 1 if k == -50 else py + k, px + 7, py + k + 1 if k == -50 else py + k, COL["bois"][1])
    disc(lay, px - 1, py - 38, 5, 5, (target, target, target, target))
    disc(lay, px - 1, py - 38, 3, 3, (COL["mur"][4],) * 4)
    disc(lay, px - 1, py - 38, 1.3, 1.3, (target,) * 4)
    # tête et casque
    disc(lay, px, py - 56, 6, 6, STRAW)
    rect(lay, px - 3, py - 55, px - 2, py - 54, COL["bois"][1])
    rect(lay, px + 2, py - 55, px + 3, py - 54, COL["bois"][1])
    disc(lay, px, py - 60, 7, 4, (COL["pierre"][1], COL["pierre"][2], COL["pierre"][3], COL["pierre"][4]))
    rect(lay, px - 8, py - 58, px + 8, py - 58, COL["pierre"][1])
    stamp(cv, lay)


def archery_target(cv, x, y, pal, broken=False):
    """Une cible ronde de paille sur un chevalet, tournée vers la cour."""
    lay = layer(cv)
    enemy = pal is PALETTES["ennemi"]
    ring = COL["automne"][0] if enemy else COL["rose"][1]
    px, py = (round(v) for v in cv.p(x, y, 0))
    if broken:
        disc(lay, px, py - 6, 13, 6, STRAW)
        disc(lay, px, py - 6, 6, 3, (ring,) * 4)
        stamp(cv, lay)
        return
    for sx in (-9, 9):
        for k in range(36):
            lay.put(px + sx - (k // 6) * (1 if sx < 0 else -1) // 2, py - k, COL["bois"][2])
            lay.put(px + sx + 1 - (k // 6) * (1 if sx < 0 else -1) // 2, py - k, COL["bois"][1])
    rect(lay, px + 1, py - 30, px + 2, py - 2, COL["bois"][0])
    disc(lay, px, py - 34, 14, 14, STRAW)
    disc(lay, px, py - 34, 11, 11, (ring,) * 4)
    disc(lay, px, py - 34, 8, 8, (COL["mur"][4],) * 4)
    disc(lay, px, py - 34, 5, 5, (ring,) * 4)
    disc(lay, px, py - 34, 2, 2, (COL["automne"][3],) * 4)
    # deux flèches plantées
    for (ax, ay) in ((-4, -38), (5, -30)):
        for k in range(7):
            lay.put(px + ax + k, py + ay - k // 2, COL["bois"][1])
        lay.put(px + ax + 7, py + ay - 4, COL["mur"][4])
        lay.put(px + ax + 8, py + ay - 4, COL["rose"][2] if not enemy else COL["automne"][1])
    stamp(cv, lay)


def barrel(cv, x, y, lid=True):
    """Un tonneau debout."""
    lay = layer(cv)
    px, py = (round(v) for v in cv.p(x, y, 0))
    w, h = 8, 24
    for yy in range(py - h, py + 1):
        bulge = 1 if py - h + 5 < yy < py - 4 else 0
        for xx in range(px - w - bulge, px + w + bulge + 1):
            t = (xx - px) / (w + 0.5)
            c = COL["bois"][3] if t < -0.35 else (COL["bois"][2] if t < 0.4 else COL["bois"][1])
            if t < -0.6 and t > -0.85:
                c = COL["bois"][4]
            lay.put(xx, yy, c)
    for yy in (py - h + 4, py - 4):
        for xx in range(px - w - 1, px + w + 2):
            lay.put(xx, yy, COL["brume"][1])
    for yy in range(py - h - 3, py - h + 4):
        for xx in range(px - w, px + w + 1):
            if ((xx - px) / (w + 0.5)) ** 2 + ((yy - (py - h)) / 3.5) ** 2 <= 1:
                lay.put(xx, yy, COL["bois"][3] if lid else tb.INSIDE)
    stamp(cv, lay)


def crate(cv, x, y, s=0.45, z=0.0):
    lay = layer(cv)
    pl = lambda lit: tb.planks_motif("bois", lit, 0.22)
    box(lay, x - s, x + s, y - s, y + s, z, z + 2 * s * 0.95, pl(4), pl(3), pl(2))
    stamp(cv, lay)


def fence(cv, segs, rng, broken=False):
    """Une clôture basse de bois : des poteaux et deux lisses ; segs : listes
    de ((x0, y0), (x1, y1)) le long des axes, dessinées du fond vers l'avant."""
    for (xa, ya), (xb, yb) in segs:
        lay = layer(cv)
        n = max(1, int(round(max(abs(xb - xa), abs(yb - ya)) / 1.5)))
        pts = [(xa + (xb - xa) * i / n, ya + (yb - ya) * i / n) for i in range(n + 1)]
        for i, (x, y) in enumerate(pts):
            h = 0.95 if not (broken and rng.random() < 0.4) else 0.45
            box(lay, x - 0.08, x + 0.08, y - 0.08, y + 0.08, 0, h,
                tb.solid(COL["bois"][4]), tb.solid(COL["bois"][2]), tb.solid(COL["bois"][1]))
        for z in (0.4, 0.8):
            if broken and z > 0.5:
                continue
            x0, x1 = sorted((xa, xb))
            y0, y1 = sorted((ya, yb))
            box(lay, x0 - 0.04, x1 + 0.04, y0 - 0.04, y1 + 0.04, z - 0.1, z,
                tb.solid(COL["bois"][4]), tb.solid(COL["bois"][3]), tb.solid(COL["bois"][2]))
        stamp(cv, lay)


def rack(cv, x, y, length, pal, broken=False):
    """Un râtelier le long de x : deux montants, deux traverses, des lances
    debout et des boucliers ronds posés devant."""
    lay = layer(cv)
    wood = COL["bois"][2] if pal is not PALETTES["ennemi"] else COL["bois"][1]
    wood_d = tb.shade(wood, 1)
    tip = COL["pierre"][4]
    if broken:
        line3(lay, (x, y + 0.2, 0.05), (x + length, y + 0.6, 0.05), wood, 2)
        line3(lay, (x + 0.3, y + 0.8, 0.05), (x + length * 0.7, y - 0.2, 0.05), wood_d, 2)
        for i in range(3):
            line3(lay, (x + 0.4 + i * 0.5, y + 0.9 + 0.2 * i, 0.05), (x + 1.6 + i * 0.4, y + 0.2 + 0.3 * i, 0.05), COL["bois"][3], 1)
        stamp(cv, lay)
        return
    for xx in (x, x + length):
        wood_box(lay, xx - 0.1, xx + 0.1, y - 0.1, y + 0.1, 0, 1.75, 2)
    # lances (derrière la traverse de devant)
    n = int(length / 0.42)
    for i in range(n):
        xx = x + 0.25 + i * (length - 0.5) / max(1, n - 1)
        line3(lay, (xx, y - 0.05, 0.05), (xx, y - 0.05, 2.35), COL["bois"][3], 1)
        line3(lay, (xx, y - 0.05, 0.05), (xx, y - 0.05, 2.35), COL["bois"][1], 1, dx=1)
        a = lay.p(xx, y - 0.05, 2.35)
        for k, w in ((0, 1), (1, 2), (2, 2), (3, 2), (4, 2)):
            for d in range(w):
                lay.put(round(a[0]) + d, round(a[1]) - 5 + k, tip if d == 0 else COL["pierre"][2])
    for z in (0.75, 1.55):
        box(lay, x - 0.1, x + length + 0.1, y - 0.06, y + 0.06, z - 0.12, z,
            tb.solid(tb.shade(wood, -1)), tb.solid(wood), tb.solid(wood_d))
    stamp(cv, lay)
    # boucliers posés devant le râtelier
    for i, cx in enumerate((x + 0.6, x + length - 0.7)):
        lay2 = layer(cv)
        f1, f2 = (COL["eau"][2], COL["mur"][4]) if pal is not PALETTES["ennemi"] else (COL["automne"][0], COL["bois"][1])
        if i == 1:
            f1, f2 = (COL["rose"][2], COL["mur"][4]) if pal is not PALETTES["ennemi"] else (COL["prune"][2], COL["sable"][1])
        round_shield(lay2, "left", cx - 1, cx + 1, y, y + 0.3, 1.0, 0.5, 0.42, f1, f2)
        stamp(cv, lay2)


def stakes(cv, x0, x1, y, rng, lean=0.35, broken=False):
    """Une rangée de pieux aiguisés penchés vers l'extérieur (+y)."""
    xs = np.arange(x0, x1 + 0.01, 0.75)
    for i, xx in enumerate(xs):
        lay = layer(cv)
        h = 1.35 + 0.25 * rng.random()
        if broken and rng.random() < 0.6:
            h *= 0.45
        tx = xx + rng.uniform(-0.08, 0.08)
        for d, c in ((0, COL["bois"][2]), (1, COL["bois"][2]), (2, COL["bois"][1]), (3, COL["bois"][0])):
            line3(lay, (xx, y, 0), (tx, y + lean * h / 1.4, h), c, 1, dx=d)
        if not (broken and h < 1.0):
            a = lay.p(tx, y + lean * h / 1.4, h)
            for k in range(5):
                for d in range(max(1, 3 - k)):
                    lay.put(round(a[0]) + d + (1 if k > 2 else 0), round(a[1]) + 2 - k, COL["mur"][3] if d == 0 else COL["sable"][1])
        line3(lay, (xx - 0.15, y - 0.05, 0.4), (xx + 0.15, y + 0.05, 0.42), COL["automne"][0], 1)
        stamp(cv, lay)


def stakes_x(cv, x, y0, y1, rng, lean=0.35, broken=False):
    """Une rangée de pieux le long de y, penchés vers +x."""
    for yy in np.arange(y0, y1 + 0.01, 0.75):
        lay = layer(cv)
        h = 1.35 + 0.25 * rng.random()
        if broken and rng.random() < 0.6:
            h *= 0.45
        tip = (x + lean * h / 1.4, yy + rng.uniform(-0.08, 0.08), h)
        for d, c in ((0, COL["bois"][2]), (1, COL["bois"][2]), (2, COL["bois"][1]), (3, COL["bois"][0])):
            line3(lay, (x, yy, 0), tip, c, 1, dx=d)
        if not (broken and h < 1.0):
            a = lay.p(*tip)
            for k in range(5):
                for d in range(max(1, 3 - k)):
                    lay.put(round(a[0]) + d + (1 if k > 2 else 0), round(a[1]) + 2 - k, COL["mur"][3] if d == 0 else COL["sable"][1])
        stamp(cv, lay)


def sand_yard(cv, x0, x1, y0, y1, r=1.2):
    """Le carré de terre battue de la cour, aux coins arrondis."""
    base, dots, rim = COL["sable"][2], COL["sable"][3], COL["sable"][1]
    sp = tb.speckle_motif(base, dots, 0.06, 4)
    w, h = x1 - x0, y1 - y0

    def motif(a, b):
        out = sp(a, b)
        dx = np.maximum(0, np.maximum(r - a, a - (w - r)))
        dy = np.maximum(0, np.maximum(r - b, b - (h - r)))
        d = np.sqrt(dx * dx + dy * dy)
        out[d > r] = 0
        out[(d > r - 0.22) & (d <= r)] = rim
        return out
    return cv.face((x0, y0, 0), (1, 0, 0), (0, 1, 0), [(0, 0), (w, 0), (w, h), (0, h)], motif)


# --- Ruine -----------------------------------------------------------------------
def jag(seed, base, amp, n=40, step=0.6):
    r = random.Random(seed)
    knots = [base + r.random() * amp for _ in range(n)]

    def f(a):
        i = np.clip((a / step).astype(int), 0, n - 1)
        return np.array(knots)[i]
    return f


def clipped(motif, top, rim_color=None):
    """Un pan de mur coupé en dents de scie : rien au-dessus de top(a)."""
    rim_color = rim_color or COL["pierre"][4]

    def m(a, b):
        out = motif(a, b)
        cut = b > top(a)
        out[cut] = 0
        rim = (b > top(a) - 0.16) & ~cut
        out[rim] = rim_color
        return out
    return m


def rubble(cv, x, y, r, rng, ramp):
    """Un tas de tuiles (de la couleur du toit) et de pierres."""
    pieces = []
    for _ in range(int(55 * r * r)):
        a = rng.random() * 6.283
        d = (rng.random() ** 0.7) * r
        h = (1 - d / r) * 0.8 * r * (0.6 + 0.4 * rng.random())
        pieces.append((x + d * np.cos(a), y + d * np.sin(a), h))
    pieces.sort(key=lambda q: (q[0] + q[1], q[2]))
    for qx, qy, qz in pieces:
        px, py = cv.p(qx, qy, qz)
        c = rng.choice([COL[ramp][2], COL[ramp][3], COL[ramp][1], COL["pierre"][3], COL["pierre"][2], COL["mur"][3]])
        w = rng.choice((3, 4, 5))
        for dx in range(w):
            cv.put(round(px) + dx, round(py), tb.shade(c, -1))
            cv.put(round(px) + dx, round(py) + 1, c)
            cv.put(round(px) + dx, round(py) + 2, tb.shade(c, 1))


def fallen_beams(cv, beams):
    for (x0, y0, x1, y1) in beams:
        for t in np.linspace(0, 1, 160):
            x = x0 + (x1 - x0) * t
            y = y0 + (y1 - y0) * t
            px, py = cv.p(x, y, 0.3)
            for k in range(6):
                c = COL["bois"][1] if k < 2 else (COL["bois"][0] if k < 4 else tb.INSIDE)
                if (t * 23) % 1.0 < 0.15 and k < 3:
                    c = tb.SOOT
                cv.put(round(px), round(py) + k - 3, c)


def ruin_walls(cv, pal, x0, x1, y0, y1, plinth, posts_x, posts_y, beams, seed):
    """Les murs d'un corps de bâtiment en ruine : murs du fond vus de
    l'intérieur, sol jonché, puis murs de devant plus bas."""
    rim = COL["pierre"][4]
    cv.face((x0, y0, 0), (1, 0, 0), (0, 1, 0), [(0, 0), (x1 - x0, 0), (x1 - x0, y1 - y0), (0, y1 - y0)],
            tb.speckle_motif(COL["sable"][2], COL["sable"][1], 0.06, 3))
    tb.wall_face(cv, "back_right", x0, x1, y0, y1, 0, 5.0,
                 clipped(wall_motif(pal, True, posts_x, beams, base_z=0), jag(seed, 1.4, 2.2), rim))
    tb.wall_face(cv, "back_left", x0, x1, y0, y1, 0, 5.0,
                 clipped(wall_motif(pal, False, posts_y, beams, base_z=0), jag(seed + 1, 1.2, 2.4), rim))


def ruin_front(cv, pal, x0, x1, y0, y1, plinth, posts_x, posts_y, beams, seed):
    tb.wall_face(cv, "left", x0, x1, y0, y1, 0, plinth,
                 clipped(tb.stone_motif("pierre", 3), lambda a: np.full(len(a), plinth)))
    tb.wall_face(cv, "right", x0, x1, y0, y1, 0, plinth,
                 clipped(tb.stone_motif("pierre", 2), lambda a: np.full(len(a), plinth)))
    tb.wall_face(cv, "left", x0, x1, y0, y1, plinth, 5.0,
                 clipped(wall_motif(pal, True, posts_x, beams, base_z=plinth), jag(seed + 2, plinth + 0.3, 1.3)))
    tb.wall_face(cv, "right", x0, x1, y0, y1, plinth, 5.0,
                 clipped(wall_motif(pal, False, posts_y, beams, base_z=plinth), jag(seed + 3, plinth + 0.3, 1.1)))


# --- La caserne -------------------------------------------------------------------
CANVAS = (680, 580)
ANCHOR = (340, 400)
HALF = 7.5                    # demi-emprise (m)
# corps de logis : long selon x, au fond de l'emprise
X0, X1, Y0, Y1 = -6.6, 6.0, -6.7, -1.5
PLINTH = 0.8
WALL = 4.2
EAVE = 4.05
OVER = 0.55
RIDGE = 8.1
POSTS = (0.2, 2.55, 4.6, 8.0, 10.05, 12.4)
POSTS_G = (0.2, 2.6, 5.0)     # pignon (face +x)
BEAMS = ((PLINTH, PLINTH + 0.22), (WALL - 0.22, WALL))
# la cour, devant le côté éclairé
YARD = (-6.2, 6.4, -0.6, 6.4)
BANNER = (-6.3, -0.2)
POLE = 7.4                 # hauteur du mât de l'étendard
HOLES = {"damaged": [(-3.2, -2.8, 0.6), (2.8, -3.4, 0.5)],
         "burning": [(-3.4, -2.8, 0.95), (2.8, -3.4, 0.9), (-0.2, -2.4, 0.7)]}


def roof_z(x, y):
    """Hauteur du toit au-dessus de (x, y)."""
    yc = (Y0 + Y1) / 2
    e = (Y1 - Y0) / 2 + OVER
    return EAVE + (RIDGE - EAVE) * max(0.0, 1 - abs(y - yc) / e)


def hall(cv, pal, state, rng):
    lay = layer(cv)
    lit_motif = wall_motif(pal, True, POSTS, BEAMS, base_z=PLINTH, top_z=WALL, seed=1)
    sh_motif = wall_motif(pal, False, POSTS_G, BEAMS, base_z=PLINTH, top_z=WALL, seed=2)
    for side in ("left", "right"):
        tb.wall_face(lay, side, X0, X1, Y0, Y1, 0, PLINTH, tb.stone_motif("pierre", 3 if side == "left" else 2))
    wl = tb.wall_face(lay, "left", X0, X1, Y0, Y1, PLINTH, WALL, lit_motif)
    D = Y1 - Y0
    if pal["walls"] == "pierre":
        upper = sh_motif
    else:
        upper = plaster(pal, False, POSTS_G, BEAMS,
                        braces=((0.2, WALL, D / 2 - 0.1, RIDGE - 0.6), (D - 0.2, WALL, D / 2 + 0.1, RIDGE - 0.6)),
                        base_z=PLINTH)
    gm = gable_wall(lay, "x", X0, X1, Y0, Y1, WALL, RIDGE - 0.35, with_plinth(upper, PLINTH, 2))
    broken = state in ("damaged", "burning")
    # façade éclairée : fenêtres, boucliers (ou tentures), grande porte
    L = X1 - X0
    for i, c in enumerate((1.4, 3.55, 9.05, 11.2)):
        tb.arch_window(lay, "left", X0, X1, Y0, Y1, c, 1.55, 2.95, 0.95, True,
                       box=pal["flowers"], broken=broken and i in (1, 2))
    if pal is PALETTES["ennemi"]:
        for c in (2.45, 10.15):
            drape(lay, "left", X0, X1, Y0, Y1, c, 3.85, 0.62, 1.55, COL["automne"][0], COL["bois"][1], pal["emblem"])
    else:
        shields = [(2.48, COL["eau"][2], COL["mur"][4]), (10.12, COL["rose"][2], COL["mur"][4])]
        for c, f1, f2 in shields:
            round_shield(lay, "left", X0, X1, Y0, Y1, c, 3.3, 0.42, f1, f2)
    tb.arch_door(lay, "left", X0, X1, Y0, Y1, L / 2, 2.2, 3.05, True, broken=(state == "burning"))
    # pignon : une fenêtre et un œil-de-bœuf
    tb.arch_window(lay, "right", X0, X1, Y0, Y1, D / 2, 1.55, 2.95, 0.95, False,
                   box=pal["flowers"], broken=state == "burning")
    tb.round_window(lay, "right", X0, X1, Y0, Y1, D / 2, 5.45, 0.42, False)
    if pal is PALETTES["ennemi"]:
        drape(lay, "right", X0, X1, Y0, Y1, 1.0, 3.85, 0.55, 1.4, COL["automne"][0], COL["bois"][0], pal["emblem"])
    holes = HOLES.get(state, [])
    soot_spots = [(x, y, r + 1.3) for x, y, r in holes] if state == "burning" else []
    gable_roof(lay, "x", X0 - OVER, X1 + OVER, Y0 - OVER, Y1 + OVER, EAVE - 0.15, RIDGE, pal["roof"],
               holes=holes, soot=soot_spots)
    wallmask = wl | gm
    if state == "damaged":
        tb.cracks(lay, wallmask, 10, rng)
    elif state == "burning":
        tb.cracks(lay, wallmask, 14, rng)
        for x, y, z in ((X0 + 3.0, Y1, 3.0), (X1, Y0 + 2.0, 3.2), (X0 + 9.5, Y1, 3.2)):
            px, py = lay.p(x, y, z)
            tb.soot(lay, wallmask, px, py - 16, 55, rng, 0.55)
        lay.glass[:] = False
    stamp(cv, lay)


def yard(cv, pal, state, pad):
    """La cour d'entraînement, dessinée du fond vers le devant."""
    enemy = pal is PALETTES["ennemi"]
    ruin = state == "ruin"
    rng = random.Random(3)
    items = [
        (-4.6 + 0.6, lambda: rack(cv, -4.6, 0.6, 3.2, pal, broken=ruin)),
        (2.0 - 1.0, lambda: barrel(cv, 2.0, -1.0, lid=not ruin)),
        (2.9 - 0.6, lambda: barrel(cv, 2.9, -0.6)),
        (-2.3 - 0.9, lambda: crate(cv, -2.3, -0.9)),
        (-2.3 - 0.9 + 0.01, lambda: None if ruin else crate(cv, -2.3, -0.9, 0.32, 0.86)),
        (-2.6 + 3.4, lambda: dummy(cv, -2.6, 3.4, pal, fallen=ruin)),
        (1.4 + 2.4, lambda: dummy(cv, 1.4, 2.4, pal)),
        (4.4 + 1.6, lambda: dummy(cv, 4.4, 1.6, pal, fallen=ruin)),
        (4.2 + 4.6, lambda: archery_target(cv, 4.2, 4.6, pal, broken=ruin)),
        (-4.6 + 5.0, lambda: archery_target(cv, -4.6, 5.0, pal, broken=ruin)),
        (-5.6 + 2.6, lambda: barrel(cv, -5.6, 2.6, lid=not ruin)),
        (-5.0 + 2.2, lambda: crate(cv, -5.0, 2.2, 0.38)),
        (BANNER[0] + BANNER[1], lambda: standard(cv, *BANNER, POLE, pal, state)),
    ]
    if not ruin:
        for x, y in ((-2.6, 3.4), (1.4, 2.4), (4.4, 1.6), (4.2, 4.6), (-4.6, 5.0)):
            blob_shadow(cv, x + 0.3, y - 0.2, 0.6, 0.35, pad)
        blob_shadow(cv, BANNER[0] + 0.6, BANNER[1] - 0.4, 0.8, 0.35, pad)
    for _, draw in sorted(items, key=lambda t: t[0]):
        draw()
    if enemy:
        stakes(cv, -6.2, 6.4, 6.8, random.Random(3), broken=ruin)
        stakes_x(cv, 6.8, -0.6, 6.2, random.Random(4), broken=ruin)
    else:
        fence(cv, [((6.9, -0.9), (6.9, 6.9)), ((-6.9, 6.9), (-1.2, 6.9)), ((1.4, 6.9), (6.9, 6.9))],
              rng, broken=ruin)


def barracks(pal, state="intact", seed=7):
    rng = random.Random(seed)
    cv = tb.Canvas(*CANVAS, ANCHOR)
    pad = tb.ground_pad(cv, HALF, lit=3)
    sand_yard(cv, *YARD)
    tb.cast_shadow(cv, [(X0, Y0), (X1, Y0), (X1, Y1), (X0, Y1)],
                   [(X1 + OVER, Y0 - OVER, EAVE), (X1 + OVER, (Y0 + Y1) / 2, RIDGE), (X0, (Y0 + Y1) / 2, RIDGE)],
                   clip=pad, color=COL["sable"][2])
    hall(cv, pal, state, rng)
    yard(cv, pal, state, pad)
    tb.outline(cv)
    fire = [tuple(round(v) for v in cv.p(x, y, roof_z(x, y))) for x, y, _ in HOLES["burning"]]
    return cv, fire


def barracks_ruin(pal, seed=11):
    rng = random.Random(seed)
    cv = tb.Canvas(*CANVAS, ANCHOR)
    pad = tb.ground_pad(cv, HALF, lit=3)
    sand_yard(cv, *YARD)
    ruin_walls(cv, pal, X0, X1, Y0, Y1, PLINTH, POSTS, POSTS_G, BEAMS, 1)
    fallen_beams(cv, ((-5.5, -5.5, -1.0, -3.0), (0.5, -6.0, 2.0, -2.5), (3.0, -3.5, 5.5, -5.5)))
    for (x, y, r) in ((-3.5, -4.0, 1.6), (2.5, -4.5, 1.5), (-0.5, -3.0, 1.1), (4.8, -3.0, 1.0)):
        rubble(cv, x, y, r, rng, pal["rubble"])
    ruin_front(cv, pal, X0, X1, Y0, Y1, PLINTH, POSTS, POSTS_G, BEAMS, 1)
    for (x, y, r) in ((-1.0, Y1 + 0.9, 1.0), (X1 + 1.0, -4.0, 1.0), (4.5, Y1 + 0.7, 0.8)):
        rubble(cv, x, y, r, rng, pal["rubble"])
    yard(cv, pal, "ruin", pad)
    tb.outline(cv)
    return cv


# --- Sortie commune aux deux scripts --------------------------------------------------
STATES = ("intact", "damaged", "burning")
SUFFIX = {"intact": "", "damaged": "_damaged", "burning": "_burning", "ruin": "_ruin"}
NAMES = {"bois": "{k}", "pierre": "{k}_stone", "ennemi": "enemy_{k}"}
LABELS = {"intact": "intacte", "damaged": "endommagée", "burning": "en feu", "ruin": "ruine"}


def write_all(kind, draw, draw_ruin, canvas, anchor):
    """Dessine les trois habits et leurs quatre états, écrit les PNG, affiche
    les constantes et fait la planche si on la demande."""
    imgs = {}
    fire = None
    for pal_name in ("bois", "pierre", "ennemi"):
        pal = PALETTES[pal_name]
        for st in STATES:
            cv, f = draw(pal, st)
            imgs[(pal_name, st)] = cv.image()
            fire = f
        imgs[(pal_name, "ruin")] = draw_ruin(pal).image()
        for st in STATES + ("ruin",):
            name = NAMES[pal_name].format(k=kind) + SUFFIX[st] + ".png"
            imgs[(pal_name, st)].save(OUT / name)

    def hit(keys):
        return tb.simplify_hull(tb.opaque_hull([imgs[k] for k in keys], 1.0, anchor, canvas))
    # l'ennemie a la même zone de clic que celle du village en bois
    fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    print("CANVAS = Vector2%s, ANCHOR = Vector2%s, SPRITE_OFFSET = Vector2(%.1f, %.1f)"
          % (canvas, anchor, canvas[0] / 2 - anchor[0], canvas[1] / 2 - anchor[1]))
    print("HIT_SPRITE = [%s]" % fmt(hit([(p, s) for p in ("bois", "ennemi") for s in STATES])))
    print("HIT_RUIN = [%s]" % fmt(hit([("bois", "ruin"), ("ennemi", "ruin")])))
    print("HIT_STONE = [%s]" % fmt(hit([("pierre", s) for s in STATES])))
    print("HIT_STONE_RUIN = [%s]" % fmt(hit([("pierre", "ruin")])))
    print("FIRE_SPOTS = [%s]" % ", ".join("Vector2(%d.0, %d.0)" % q for q in fire))
    top = min(np.nonzero(np.array(imgs[(p, "intact")])[..., 3])[0].min() for p in PALETTES)
    print("haut du dessin : %d pixels au-dessus du centre de l'emprise" % (anchor[1] - top))
    if "--sheet" in sys.argv:
        path = sys.argv[sys.argv.index("--sheet") + 1]
        rows = []
        for pal_name, title in (("bois", "bois"), ("pierre", "pierre"), ("ennemi", "ennemie")):
            rows.append(tb.sheet([imgs[(pal_name, s)] for s in STATES + ("ruin",)],
                                 ["%s, %s" % (title, LABELS[s]) for s in STATES + ("ruin",)]))
        from PIL import Image
        W = max(r.width for r in rows)
        out = Image.new("RGBA", (W, sum(r.height for r in rows)), (206, 214, 180, 255))
        y = 0
        for r in rows:
            out.alpha_composite(r, (0, y))
            y += r.height
        out.save(path)


def main():
    write_all("barracks", barracks, barracks_ruin, CANVAS, ANCHOR)


if __name__ == "__main__":
    main()
