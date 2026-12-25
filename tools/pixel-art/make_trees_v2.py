#!/usr/bin/env python3
"""Les arbres au nouveau style « Pop'n TwinBee » (docs/12-direction-artistique.md).

Arbres en « sucette » : un feuillage fait de petites touffes rondes, chaque
touffe éclairée en haut à gauche, sans contour noir ; seul le bord bas-droit
du feuillage est souligné d'un prune. L'ombre au sol est une ellipse claire et
translucide, jamais une tache sombre.

Chaque arbre est dessiné à sa taille d'affichage, pour être montré à
l'échelle 1 : une image par espèce, par taille (jeune, adulte, grand, hauteurs
de resources/arbres.cfg à 30 pixels par mètre) et par saison (été, automne,
hiver), plus une souche par espèce et par taille.

Disposition de chaque image (lue par TreeSizes) : le pied du tronc est au
milieu de la largeur, FOOT_BOTTOM pixels au-dessus du bas ; le plus haut pixel
du feuillage est TOP_MARGIN pixels sous le haut.

Fichiers écrits dans assets/shared/resources/ :
    tree_<espèce>_<taille>.png, _autumn.png, _winter.png, _spring.png, _stump.png

Usage (depuis la racine du repo) :
    python3 -B tools/pixel-art/make_trees_v2.py
    python3 -B tools/pixel-art/make_trees_v2.py --planche apercu.png

Dépendances : Pillow.
"""

import art_paths
import argparse
import configparser
import math
import random
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUT = art_paths.RESOURCES

FOOT_BOTTOM = 10   # doit rester synchro avec TreeSizes.FOOT_BOTTOM
TOP_MARGIN = 2     # doit rester synchro avec TreeSizes.TOP_MARGIN


def h(s, a=255):
    return (int(s[1:3], 16), int(s[3:5], 16), int(s[5:7], 16), a)


# Rampes de cinq teintes, de l'ombre (prune, jamais noir) à la lumière (crème).
RAMPS = {
    "chene": ["#4f6f6a", "#5f907a", "#7fb08a", "#a9cf9c", "#d4e8b8"],
    "chene_automne": ["#9a5a5a", "#c4734f", "#e0945c", "#f1b874", "#f9d79a"],
    "sapin": ["#3f6066", "#4c7a76", "#5f907a", "#7fb08a", "#b4d6a4"],
    "pin": ["#4a6a68", "#5a8674", "#76a283", "#9cc495", "#c8e0b0"],
    "bouleau": ["#5f8a72", "#7aa884", "#a0c890", "#c6e0a4", "#e6f0c0"],
    "bouleau_automne": ["#a8705a", "#cf9a52", "#e8bc62", "#f4d68a", "#fbecc6"],
    "saule": ["#567f6c", "#709e7c", "#96bf8c", "#bcdaa2", "#e0eec0"],
    "saule_automne": ["#a07058", "#c8964e", "#e0b460", "#f0d088", "#f9e6b8"],
    # l'érable roux (demande du PO du 19/12) : un vert franc l'été, un rouge
    # vif mêlé d'orange à l'automne, un vert tendre au printemps
    "erable": ["#566c5a", "#6c8a68", "#8eaa78", "#b6c890", "#dce4b0"],
    "erable_automne": ["#8e4658", "#bc5452", "#dc6e54", "#ef9668", "#f8c290"],
    "erable_automne_orange": ["#9c5a52", "#cc7448", "#e89452", "#f4b66c", "#fad69a"],
    "erable_printemps": ["#64946e", "#80b27e", "#a8d28a", "#cce69c", "#ecf4c2"],
    # printemps : des verts tendres (le chêne garde son vert et fleurit)
    "bouleau_printemps": ["#6a9a74", "#86b886", "#b0d890", "#d2ea9e", "#eef6c4"],
    "saule_printemps": ["#5f8f70", "#7cb080", "#a4d08c", "#c8e6a0", "#e8f4c2"],
}
# Écorce : brun prune (le côté ombré à droite) ; bouleau : blanc crème.
BARK = ["#5e3c4c", "#6c4250", "#8a5a50", "#a8766a", "#c89a88"]
BARK_MAPLE = ["#5a4c5c", "#6a5a68", "#827280", "#9e9098", "#c0b4b6"]  # érable : gris lisse
BARK_BIRCH = ["#8f7a80", "#b8a39c", "#d6c6b4", "#ece0cc", "#faf3e4"]
OUTLINE = h("#7a4a5a")          # le bord bas-droit du feuillage
SNOW = [h("#d2c4dc"), h("#e8def0"), h("#f8f2fa")]
# printemps : les fleurs du chêne (rose pâle et crème), les pousses claires
# des résineux
BLOSSOM = [h("#e3aeb0"), h("#f2cbc4"), h("#fae3d8"), h("#faf3e4")]
SHOOT = [h("#a9cf9c"), h("#d4e8b8")]
# printemps : les petites fleurs rouges de l'érable roux, avant ses feuilles
MAPLE_FLOWER = [h("#a8404e"), h("#d0505a"), h("#ec7a78")]
SHADOW = (95, 144, 122, 80)     # ombre au sol : un vert d'eau translucide
CUT = [h("#d9a982"), h("#ecc795"), h("#f6dcaa"), h("#fbecc6")]  # la coupe de la souche

LIGHT = (-0.6, -0.7, 0.4)
_n = math.sqrt(sum(v * v for v in LIGHT))
LIGHT = tuple(v / _n for v in LIGHT)

SIZES = ["jeune", "adulte", "grand"]
# marge de travail au-dessus du dessin, retirée ensuite (fit_height)
HEADROOM = 80
TOP = TOP_MARGIN + HEADROOM
SPECIES = ["chene", "sapin", "pin", "bouleau", "saule", "erable"]


def heights_px():
    """Hauteur de chaque taille à l'écran, en pixels (arbres.cfg et echelle.cfg)."""
    arbres = configparser.ConfigParser(inline_comment_prefixes=(";",))
    arbres.read(ROOT / "resources/arbres.cfg", encoding="utf-8")
    echelle = configparser.ConfigParser(inline_comment_prefixes=(";",))
    echelle.read(ROOT / "resources/echelle.cfg", encoding="utf-8")
    ppm = float(echelle["echelle"]["pixels_par_metre"])
    return {s: round(float(arbres[s]["hauteur"]) * ppm) for s in SIZES}


class Canvas:
    def __init__(self, w, hgt):
        self.im = Image.new("RGBA", (w, hgt))
        self.px = self.im.load()
        self.w, self.h = w, hgt

    def put(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[x, y] = c

    def blend(self, x, y, c):
        """Pose une couleur translucide (l'ombre au sol) sous ce qui existe."""
        if 0 <= x < self.w and 0 <= y < self.h and self.px[x, y][3] == 0:
            self.px[x, y] = c


def shadow(cv, cx, cy, rx, ry):
    for y in range(int(cy - ry), int(cy + ry) + 1):
        for x in range(int(cx - rx), int(cx + rx) + 1):
            if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1:
                cv.blend(x, y, SHADOW)


def trunk(cv, cx, y_top, y_foot, half, bark, flare=True, birch=False, rng=None):
    """Un tronc court, éclairé à gauche, évasé au pied."""
    for y in range(int(y_top), int(y_foot) + 1):
        w = half
        if flare and y > y_foot - half * 2:
            w = half + (y - (y_foot - half * 2)) // 2
        for x in range(int(cx - w), int(cx + w) + 1):
            t = (x - (cx - w)) / max(1, 2 * w)
            k = 3 if t < 0.3 else 2 if t < 0.65 else 1
            cv.put(x, y, h(bark[k]))
    if birch and rng is not None:
        # les marques sombres du bouleau : de petits traits horizontaux
        y = int(y_top) + 4
        while y < y_foot - 4:
            x0 = int(cx - half + rng.randint(0, max(1, half)))
            for x in range(x0, min(int(cx + half) + 1, x0 + rng.randint(2, max(3, half)))):
                cv.put(x, y, h(BARK_BIRCH[0]))
            y += rng.randint(5, 11)


def blobs(cv, clumps, ramp, gc, gr, rim=True):
    """Dessine des touffes rondes (x, y, rx, ry), dans l'ordre donné.

    Chaque pixel mélange la normale de sa touffe (70 %) et celle de la boule
    entière (30 %, centre gc, rayons gr) : la touffe a son reflet, le feuillage
    garde son volume. Le bas de chaque touffe prend l'ombre (prune)."""
    gx0, gy0 = gc
    grx, gry = gr
    for (x0, y0, rx, ry) in clumps:
        for y in range(int(y0 - ry), int(y0 + ry) + 1):
            for x in range(int(x0 - rx), int(x0 + rx) + 1):
                dx, dy = (x + 0.5 - x0) / rx, (y + 0.5 - y0) / ry
                d2 = dx * dx + dy * dy
                if d2 > 1:
                    continue
                nz = math.sqrt(1 - d2)
                gx, gy = (x - gx0) / grx, (y - gy0) / gry
                gz = math.sqrt(max(0.0, 1 - gx * gx - gy * gy))
                v = 0.7 * (dx * LIGHT[0] + dy * LIGHT[1] + nz * LIGHT[2]) \
                    + 0.3 * (gx * LIGHT[0] + gy * LIGHT[1] + gz * LIGHT[2])
                k = 0 if rim and d2 > 0.86 and dy > 0.1 else min(4, max(1, int((v + 0.05) * 3.6)))
                cv.put(x, y, h(ramp[k]))


def outline_low_right(cv, y_max, cx, cy):
    """Souligne en prune le bord bas-droit du feuillage (au-dessus de y_max)."""
    src = cv.im.copy().load()
    for y in range(1, min(cv.h - 1, int(y_max))):
        for x in range(1, cv.w - 1):
            if src[x, y][3] == 255 and any(src[x + a, y + b][3] < 255 for a, b in ((1, 0), (0, 1))):
                if (x - cx) + (y - cy) > 0:
                    cv.put(x, y, OUTLINE)


def snow_on_top(cv, y_max):
    """La neige se pose sur le haut éclairé de chaque touffe."""
    src = cv.im.copy().load()
    for y in range(1, int(y_max)):
        for x in range(cv.w):
            c = src[x, y]
            if c[3] < 255:
                continue
            above = src[x, y - 1][3] < 255 or src[x, y - 2][3] < 255 if y >= 2 else True
            if above:
                cv.put(x, y, SNOW[2])
                if y + 1 < cv.h and src[x, y + 1][3] == 255:
                    cv.put(x, y + 1, SNOW[1])
                if y + 2 < cv.h and src[x, y + 2][3] == 255 and (x * 7 + y) % 3 == 0:
                    cv.put(x, y + 2, SNOW[0])


def branches(cv, x, y, angle, length, width, depth, bark, rng, ends, droop=0.0):
    """Branches nues, récursives : éclairées à gauche, plus fines au bout."""
    steps = max(1, int(length))
    for i in range(steps):
        t = i / steps
        w = max(1.0, width * (1 - 0.5 * t))
        a = angle + droop * t
        px = x + math.cos(a) * i
        py = y - math.sin(a) * i
        for dx in range(-int(w), int(w) + 1):
            k = 3 if dx < 0 else 2 if dx == 0 else 1
            cv.put(int(px + dx), int(py), h(bark[k]))
            cv.put(int(px + dx), int(py) + 1, h(bark[max(1, k - 1)]))
    ex = x + math.cos(angle + droop) * length
    ey = y - math.sin(angle + droop) * length
    if depth <= 0 or width < 1.2:
        ends.append((ex, ey))
        return
    for da in (-0.45 - rng.random() * 0.2, 0.4 + rng.random() * 0.2):
        branches(cv, ex, ey, angle + da, length * (0.62 + rng.random() * 0.12),
                 width * 0.62, depth - 1, bark, rng, ends, droop * 1.3)


def scatter(rng, n, inside, box, r_min, r_max, squash=1.0):
    """n touffes au hasard dans une forme (inside(x, y)), triées de haut en bas."""
    x0, y0, x1, y1 = box
    out = []
    tries = 0
    while len(out) < n and tries < n * 50:
        tries += 1
        x, y = rng.uniform(x0, x1), rng.uniform(y0, y1)
        if inside(x, y):
            r = rng.uniform(r_min, r_max)
            out.append((x, y, r, r * squash))
    return sorted(out, key=lambda c: c[1])


# --- Les espèces --------------------------------------------------------------
# Chaque fonction reçoit la hauteur H (pied -> sommet, en pixels), la saison et
# un tirage, et renvoie (image, largeur_du_tronc).

def size_for(H, ratio):
    return int(H * ratio) // 2 * 2 + 2


def season_ramp(sp, season):
    """La rampe du feuillage selon la saison : automne, printemps tendre s'il
    y en a un, sinon le vert d'été."""
    if season == "autumn":
        return RAMPS[sp + "_automne"]
    if season == "spring" and sp + "_printemps" in RAMPS:
        return RAMPS[sp + "_printemps"]
    return RAMPS[sp]


def spring_touch(im, sp, rng):
    """Le printemps sur le dessin d'été (mêmes pixels opaques, même hauteur) :
    le chêne se couvre de petites fleurs roses et crème, le sapin et le pin
    de pousses claires au bout des branches. Le bouleau et le saule ont déjà
    leur vert tendre (season_ramp)."""
    px = im.load()
    W, Hh = im.size
    bark = {h(c) for c in BARK + BARK_BIRCH + BARK_MAPLE}

    def leaf(x, y):
        return 0 <= x < W and 0 <= y < Hh and px[x, y][3] == 255 and px[x, y] not in bark

    if sp == "chene":
        # des grappes de fleurs : de petites boules roses éclairées en haut à
        # gauche, posées seulement sur le feuillage
        r = max(2, W // 70)
        n = W * Hh // (90 * r)
        for _ in range(n):
            x, y = rng.randrange(r + 1, W - r - 1), rng.randrange(r + 1, Hh - r - 1)
            cells = [(dx, dy) for dy in range(-r, r + 1) for dx in range(-r, r + 1) if dx * dx + dy * dy <= r * r + r // 2]
            if not all(leaf(x + dx, y + dy) for dx, dy in cells):
                continue
            pale = rng.random() < 0.35
            for dx, dy in cells:
                lit = dx + dy < 0
                px[x + dx, y + dy] = BLOSSOM[(3 if lit else 2) if pale else (1 if lit else 0)]
    elif sp == "erable":
        # des bouquets de fleurs rouges, trois ou quatre pixels, semés sur le
        # vert tendre
        n = W * Hh // 70
        for _ in range(n):
            x, y = rng.randrange(1, W - 2), rng.randrange(1, Hh - 2)
            cells = [(0, 0), (1, 0), (0, 1), (1, 1)] + ([(2, 1), (1, 2)] if rng.random() < 0.4 else [])
            if not all(leaf(x + dx, y + dy) for dx, dy in cells):
                continue
            for dx, dy in cells:
                px[x + dx, y + dy] = MAPLE_FLOWER[2 if (dx, dy) == (0, 0) else 1 if dx + dy == 1 else 0]
    elif sp in ("sapin", "pin"):
        # une pousse claire sur le haut de chaque touffe : un pixel opaque
        # dont le voisin du dessus est vide
        for y in range(1, Hh):
            for x in range(W):
                if leaf(x, y) and px[x, y - 1][3] == 0 and rng.random() < 0.7:
                    px[x, y] = SHOOT[1]
                    for k in (1, 2):
                        if leaf(x, y + k):
                            px[x, y + k] = SHOOT[0]
    return im


def make_chene(H, season, rng):
    W = size_for(H, 0.86)
    cv = Canvas(W, H + FOOT_BOTTOM + TOP)
    cx, foot = W / 2, H + TOP
    R = H * 0.36
    cy = TOP + R
    k = math.sqrt(H / 116)
    half = max(3, round(H * 0.028))
    shadow(cv, cx + 2, foot + 1, R * 0.85, R * 0.2)
    trunk(cv, cx, cy + R * 0.4, foot, half, BARK)
    if season == "winter":
        ends = []
        branches(cv, cx, cy + R * 0.45, math.pi / 2, R * 0.5, half * 0.9, 4, BARK, rng, ends)
        return cv.im, half
    ramp = season_ramp("chene", season)
    # les touffes gardent la proportion de l'arbre validé (rayon 36, touffes
    # de 6 à 10) ; un grand arbre en a un peu plus
    n = int(55 * (R / 36) ** 0.5)
    cl = scatter(rng, n, lambda x, y: ((x - cx) / (R * 0.78)) ** 2 + ((y - cy) / (R * 0.72)) ** 2 <= 1,
                 (cx - R, cy - R, cx + R, cy + R), R * 0.17, R * 0.27)
    blobs(cv, [(cx, cy, R * 0.72, R * 0.72)] + cl, ramp, (cx, cy), (R, R))
    outline_low_right(cv, cy + R + 2, cx, cy)
    return cv.im, half


def make_bouleau(H, season, rng):
    W = size_for(H, 0.5)
    cv = Canvas(W, H + FOOT_BOTTOM + TOP)
    cx, foot = W / 2, H + TOP
    rx, ry = H * 0.21, H * 0.33
    cy = TOP + ry
    k = math.sqrt(H / 116) * 0.85
    half = max(2, round(H * 0.018))
    shadow(cv, cx + 2, foot + 1, rx * 0.9, rx * 0.25)
    trunk(cv, cx, cy - ry * 0.2, foot, half, BARK_BIRCH, flare=False, birch=True, rng=rng)
    if season == "winter":
        ends = []
        for i, a in enumerate((1.25, 1.9, 1.05, 2.1)):
            y = cy - ry * 0.1 + i * ry * 0.28
            branches(cv, cx, y, a, rx * 0.8, max(1.0, half * 0.6), 2, BARK, rng, ends)
        return cv.im, half
    ramp = season_ramp("bouleau", season)
    n = int(60 * (rx / 30) ** 0.5)
    cl = scatter(rng, n, lambda x, y: ((x - cx) / (rx * 0.78)) ** 2 + ((y - cy) / (ry * 0.82)) ** 2 <= 1,
                 (cx - rx, cy - ry, cx + rx, cy + ry), rx * 0.2, rx * 0.3)
    blobs(cv, [(cx, cy, rx * 0.7, ry * 0.75)] + cl, ramp, (cx, cy), (rx, ry))
    outline_low_right(cv, cy + ry + 2, cx, cy)
    return cv.im, half


def make_saule(H, season, rng):
    W = size_for(H, 0.98)
    cv = Canvas(W, H + FOOT_BOTTOM + TOP)
    cx, foot = W / 2, H + TOP
    rx, ry = H * 0.44, H * 0.3
    cy = TOP + ry
    k = math.sqrt(H / 116)
    half = max(3, round(H * 0.03))
    shadow(cv, cx + 2, foot + 1, rx * 0.9, rx * 0.2)
    trunk(cv, cx, cy, foot, half, BARK)
    if season == "winter":
        ends = []
        branches(cv, cx, cy + ry * 0.4, math.pi / 2, ry * 0.55, half * 0.9, 4, BARK, rng, ends)
        # les rameaux retombent, fins et dorés
        for (ex, ey) in ends:
            for dx in (-3, -1, 1, 3):
                L = int(ry * rng.uniform(0.5, 1.0))
                for i in range(L):
                    cv.put(int(ex + dx + math.sin(i / 6) * 0.8), int(ey + i), h("#c8a070" if dx < 1 else "#a8806a"))
        return cv.im, half
    ramp = season_ramp("saule", season)
    n = int(60 * (rx / 40) ** 0.5)
    dome = [(cx, cy, rx * 0.8, ry * 0.8)] + scatter(rng, n, lambda x, y: ((x - cx) / (rx * 0.8)) ** 2 + ((y - cy) / (ry * 0.75)) ** 2 <= 1,
                   (cx - rx, cy - ry, cx + rx, cy + ry), ry * 0.22, ry * 0.34)
    # rideaux : des touffes allongées qui pendent du bord du dôme
    curtains = []
    step = ry * 0.16
    for i in range(int(1.9 * rx / step)):
        x = cx - rx * 0.92 + i * step + rng.uniform(-step * 0.3, step * 0.3)
        edge = cy + ry * math.sqrt(max(0.0, 1 - ((x - cx) / rx) ** 2)) * 0.35
        drop = ry * rng.uniform(0.9, 1.4) * (1 - 0.45 * abs(x - cx) / rx)
        curtains.append((x, edge + drop / 2, step * rng.uniform(0.6, 0.9), drop / 2))
    blobs(cv, dome + sorted(curtains, key=lambda c: c[1] - c[3]), ramp, (cx, cy), (rx, ry * 1.4))
    outline_low_right(cv, foot - 6, cx, cy)
    return cv.im, half


def make_sapin(H, season, rng):
    W = size_for(H, 0.5)
    cv = Canvas(W, H + FOOT_BOTTOM + TOP)
    cx, foot = W / 2, H + TOP
    k = math.sqrt(H / 116) * 0.8
    top = TOP
    base = top + H * 0.86
    half_base = H * 0.23
    half = max(2, round(H * 0.022))
    shadow(cv, cx + 2, foot + 1, half_base * 0.9, half_base * 0.25)
    trunk(cv, cx, base - 6, foot, half, BARK)
    ramp = RAMPS["sapin"]
    tiers = max(4, int(H / 40))
    clumps = []
    for t in range(tiers):
        y_b = top + (base - top) * (t + 1) / tiers
        y_t = top + (base - top) * t / tiers - (base - top) / tiers * 0.6
        w_b = half_base * (t + 1) / tiers + 3 * k
        r = max(3.0, (5 + 3.0 * t / tiers) * k)
        # touffes du bas de l'étage, en festons, puis le remplissage
        row = []
        n = max(2, int(2 * w_b / (r * 1.1)))
        for i in range(n + 1):
            x = cx - w_b + i * 2 * w_b / n
            row.append((x, y_b - r * 0.8 - abs(x - cx) / w_b * r * 0.5, r, r * 0.8))
        fill = scatter(rng, int(n * 4 + 4), lambda x, y, yb=y_b, yt=y_t, wb=w_b:
                       yt <= y <= yb - r * 0.6 and abs(x - cx) <= wb * (y - yt) / max(1, yb - yt) + r * 0.3,
                       (cx - w_b, y_t, cx + w_b, y_b), r * 0.9, r * 1.25, 0.85)
        clumps += fill + row
    blobs(cv, clumps, ramp, (cx, (top + base) / 2), (half_base, (base - top) / 2))
    outline_low_right(cv, base + 2, cx, (top + base) / 2)
    if season == "winter":
        snow_on_top(cv, base)
    return cv.im, half


def make_pin(H, season, rng):
    W = size_for(H, 0.82)
    cv = Canvas(W, H + FOOT_BOTTOM + TOP)
    cx, foot = W / 2, H + TOP
    rx, ry = H * 0.39, H * 0.15
    cy = TOP + ry
    k = math.sqrt(H / 116) * 0.9
    half = max(2, round(H * 0.022))
    shadow(cv, cx + 2, foot + 1, rx * 0.7, rx * 0.16)
    # tronc élancé, un peu penché, avec deux branches sous le parasol
    lean = H * 0.04
    for y in range(int(cy), int(foot) + 1):
        t = (foot - y) / (foot - cy)
        x0 = cx + lean * math.sin(t * math.pi * 0.9)
        w = half + (2 if y > foot - half * 2 else 0)
        for x in range(int(x0 - w), int(x0 + w) + 1):
            u = (x - (x0 - w)) / max(1, 2 * w)
            cv.put(x, y, h(BARK[3 if u < 0.3 else 2 if u < 0.65 else 1]))
    ends = []
    for a in (0.55, 2.55):
        branches(cv, cx + lean * 0.8, cy + ry * 1.1, a, rx * 0.35, max(1.0, half * 0.7), 1, BARK, rng, ends)
    ramp = RAMPS["pin"]
    n = int(60 * (rx / 45) ** 0.5)
    cl = scatter(rng, n, lambda x, y: ((x - cx) / (rx * 0.85)) ** 2 + ((y - cy) / (ry * 0.65)) ** 2 <= 1,
                 (cx - rx, cy - ry, cx + rx, cy + ry), ry * 0.3, ry * 0.45, 0.8)
    blobs(cv, [(cx, cy, rx * 0.8, ry * 0.6)] + cl, ramp, (cx, cy), (rx, ry))
    outline_low_right(cv, cy + ry + 2, cx, cy)
    if season == "winter":
        snow_on_top(cv, cy + ry + 2)
    return cv.im, half


def make_erable(H, season, rng):
    """L'érable roux : une cime ovale et dressée, un peu plus étroite que le
    chêne, posée sur un tronc gris et lisse qui se fourche. À l'automne, ses
    touffes sont rouges, quelques-unes orangées ; au printemps, un vert tendre
    semé de petites fleurs rouges (spring_touch) ; nu l'hiver."""
    W = size_for(H, 0.72)
    cv = Canvas(W, H + FOOT_BOTTOM + TOP)
    cx, foot = W / 2, H + TOP
    rx, ry = H * 0.31, H * 0.38
    cy = TOP + ry
    half = max(3, round(H * 0.024))
    shadow(cv, cx + 2, foot + 1, rx * 0.85, rx * 0.22)
    trunk(cv, cx, cy + ry * 0.35, foot, half, BARK_MAPLE)
    if season == "winter":
        ends = []
        # la fourche : deux maîtresses branches qui montent en V, puis leurs
        # rameaux
        for a in (1.25, 1.9):
            branches(cv, cx, cy + ry * 0.5, a, ry * 0.45, half * 0.8, 3, BARK_MAPLE, rng, ends)
        return cv.im, half
    ramp = season_ramp("erable", season)
    n = int(58 * (rx / 32) ** 0.5)
    # une cime en œuf, plus étroite en haut : on la distingue de la boule du
    # chêne
    def inside(x, y):
        t = min(1.0, max(0.0, (y - (cy - ry)) / (2 * ry)))
        return ((x - cx) / (rx * 0.82 * (0.62 + 0.45 * t))) ** 2 + ((y - cy) / (ry * 0.8)) ** 2 <= 1
    cl = scatter(rng, n, inside, (cx - rx, cy - ry, cx + rx, cy + ry), rx * 0.17, rx * 0.26)
    core = (cx, cy + ry * 0.08, rx * 0.68, ry * 0.7)
    if season == "autumn":
        # touffe par touffe, une sur quatre orangée : le même tirage d'une
        # saison à l'autre garde la silhouette
        orange = RAMPS["erable_automne_orange"]
        blobs(cv, [core], ramp, (cx, cy), (rx, ry))
        for c in cl:
            blobs(cv, [c], orange if rng.random() < 0.25 else ramp, (cx, cy), (rx, ry))
    else:
        blobs(cv, [core] + cl, ramp, (cx, cy), (rx, ry))
    outline_low_right(cv, cy + ry + 2, cx, cy)
    return cv.im, half


MAKERS = {"chene": make_chene, "sapin": make_sapin, "pin": make_pin,
          "bouleau": make_bouleau, "saule": make_saule, "erable": make_erable}


def make_stump(H, species, half):
    """La souche : un court cylindre, la coupe claire avec ses cernes."""
    birch = species == "bouleau"
    bark = BARK_BIRCH if birch else BARK_MAPLE if species == "erable" else BARK
    r = half + 2
    th = max(5, r)
    W = (r + 6) * 2
    cv = Canvas(W, th + r + FOOT_BOTTOM + 6)
    cx, foot = W / 2, th + r + 4
    shadow(cv, cx + 2, foot + 1, r + 4, (r + 4) * 0.3)
    for y in range(int(foot - th), int(foot) + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            t = (x - (cx - r)) / (2 * r)
            cv.put(x, y, h(bark[3 if t < 0.3 else 2 if t < 0.65 else 1]))
        for x in (int(cx - r - 1), int(cx + r + 1)):
            if y > foot - 3:
                cv.put(x, y, h(bark[2]))
    ry = max(2, r // 2)
    top = foot - th
    for y in range(int(top - ry), int(top + ry) + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            d = ((x + 0.5 - cx) / r) ** 2 + ((y + 0.5 - top) / ry) ** 2
            if d <= 1:
                ring = int(math.sqrt(d) * 4)
                cv.put(x, y, CUT[3 if ring in (0, 2) else 2] if d < 0.85 else h(bark[2]))
    return cv.im


def top_of(im):
    """Plus haute ligne qui a un pixel opaque."""
    a = im.getchannel("A").point(lambda v: 255 if v == 255 else 0)
    box = a.getbbox()
    return box[1] if box else 0


def fit_height(sp, size, target):
    """Cherche la hauteur de travail qui donne au dessin d'été exactement la
    hauteur voulue (du pied au plus haut pixel), puis rogne la marge du haut
    pour que ce pixel soit à TOP_MARGIN. Renvoie les trois saisons et le tronc."""
    def measure(H):
        im, _ = MAKERS[sp](H, "summer", random.Random(f"{sp}-{size}"))
        return (H + TOP) - top_of(im)

    # première estimation à la règle de trois, puis on cherche autour
    guess = round(target * target / measure(target))
    best = None
    for dh in [0] + [d for k in range(1, 15) for d in (k, -k)]:
        H = guess + dh
        actual = measure(H)
        if best is None or abs(actual - target) < abs(best[1] - target):
            best = (H, actual)
        if actual == target:
            break
    H = best[0]
    out = {}
    for season in ("summer", "autumn", "winter", "spring"):
        rng = random.Random(f"{sp}-{size}")  # même silhouette d'une saison à l'autre
        im, half = MAKERS[sp](H, "summer" if season == "spring" and sp in ("chene", "sapin", "pin") else season, rng)
        if season == "spring":
            im = spring_touch(im, sp, random.Random(f"{sp}-{size}-printemps"))
        crop = (H + TOP) - target - TOP_MARGIN
        out[season] = im.crop((0, crop, im.width, im.height))
    return out, half, best[1]


def generate():
    heights = heights_px()
    written = []
    for sp in SPECIES:
        for size in SIZES:
            images, half, actual = fit_height(sp, size, heights[size])
            if actual != heights[size]:
                print(f"attention : {sp} {size} mesure {actual} px au lieu de {heights[size]}")
            for season, suffix in (("summer", ""), ("autumn", "_autumn"), ("winter", "_winter"), ("spring", "_spring")):
                path = OUT / f"tree_{sp}_{size}{suffix}.png"
                images[season].save(path)
                written.append(path)
            make_stump(heights[size], sp, half).save(OUT / f"tree_{sp}_{size}_stump.png")
            written.append(OUT / f"tree_{sp}_{size}_stump.png")
    return written


def planche(path, bg=(0xAE, 0xD3, 0x9E)):
    """Toutes les espèces, en adulte, aux trois saisons, plus les tailles du chêne."""
    rows = []
    for season in ("_spring", "", "_autumn", "_winter"):
        rows.append([Image.open(OUT / f"tree_{sp}_adulte{season}.png") for sp in SPECIES])
    sizes = [Image.open(OUT / f"tree_chene_{s}.png") for s in SIZES] + \
        [Image.open(OUT / f"tree_{sp}_adulte_stump.png") for sp in ("chene", "bouleau")]
    W = max(sum(i.width for i in r) + 20 * (len(r) + 1) for r in rows + [sizes])
    Hh = sum(max(i.height for i in r) + 20 for r in rows + [sizes]) + 20
    out = Image.new("RGBA", (W, Hh), bg + (255,))
    y = 20
    for r in rows + [sizes]:
        x = 20
        mh = max(i.height for i in r)
        for i in r:
            out.alpha_composite(i, (x, y + mh - i.height))
            x += i.width + 20
        y += mh + 20
    out.save(path)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--planche", type=Path, help="écrit aussi une planche de toutes les espèces")
    args = parser.parse_args()
    files = generate()
    print(f"{len(files)} dessins écrits dans {OUT.relative_to(ROOT)}")
    if args.planche:
        planche(args.planche)
        print(f"planche : {args.planche}")


if __name__ == "__main__":
    main()
