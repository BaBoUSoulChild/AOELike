"""Outils communs aux bâtiments au nouveau style (décors façon Pop'n TwinBee).

Un petit moteur de dessin isométrique en pixel art, partagé par tous les
scripts make_*_v2.py des bâtiments, pour qu'ils parlent la même langue :

- la palette « Pop'n soir » (docs/12-direction-artistique.md), plus une
  rampe BOIS (poutres, portes) et une rampe PIERRE (soubassements) tirées
  des mêmes teintes : pas de noir, les ombres vont vers le prune ;
- la projection : tuiles de 128 × 64 pixels pour 3 m, 30 pixels par mètre
  en hauteur, comme le reste du jeu ; un bâtiment est dessiné à sa taille
  d'affichage et montré à l'échelle 1 ;
- `Canvas.face()` : remplit une face plane (mur, pente de toit, sol) en
  appelant un « motif » qui reçoit, pour chaque pixel, ses coordonnées en
  mètres sur la face. Les lignes des motifs suivent ainsi les axes du
  bâtiment (pentes de 2 pour 1 à l'écran, ou verticales) et restent nettes ;
- les motifs communs : enduit et colombages, pierres rondes, tuiles en
  écailles, planches, fenêtres en arc, porte ;
- le contour coloré (la teinte sombre de la couleur voisine, jamais du noir)
  et les états de dégâts (trous, fissures, suie, mousse).

Lumière en haut à gauche : la face de gauche (face +y) est éclairée, la face
de droite (face +x) est à l'ombre, en taupe rosé.
"""

import math
import random

import numpy as np
from PIL import Image, ImageDraw

TW, TH = 64, 32          # demi-tuile en pixels
M_PER_TILE = 3.0
PX_PER_M = 30.0          # hauteur


def hx(s):
    return tuple(int(s[i:i + 2], 16) for i in (1, 3, 5)) + (255,)


# Rampes : ombre, sombre, moyen, clair, lumière (index 0 à 4).
RAMPS = {
    "sable":   ["#b98a74", "#d9a982", "#ecc795", "#f6dcaa", "#fbecc6"],
    "automne": ["#9a5a5a", "#c4734f", "#e0945c", "#f1b874", "#f9d79a"],
    "feuille": ["#4f6f6a", "#5f907a", "#7fb08a", "#a9cf9c", "#d4e8b8"],
    "rose":    ["#9b6a7c", "#c98d98", "#e3aeb0", "#f2cbc4", "#fae3d8"],
    "lilas":   ["#6e6a96", "#8e88bd", "#aea8d8", "#cac6ea", "#e6e2f6"],
    "mur":     ["#8f7a80", "#b8a39c", "#d6c6b4", "#ece0cc", "#faf3e4"],
    "eau":     ["#4a5f8e", "#5a7fb3", "#79a2cc", "#a3c4de", "#cfe2ec"],
    "brume":   ["#8a7a9c", "#b2a2c4", "#d2c4dc", "#e8def0", "#f8f2fa"],
    # Ajouts des bâtiments, dans les mêmes tons : le bois des poutres et des
    # portes (brun rosé vers le prune) et la pierre des soubassements (gris
    # lilas chaud).
    "bois":    ["#6b4c5a", "#8c5f5c", "#ad7663", "#c9946f", "#e2b789"],
    "pierre":  ["#7d7088", "#9d90a4", "#bdb0bc", "#d8cdd2", "#efe8e6"],
}
COL = {name: [hx(c) for c in ramp] for name, ramp in RAMPS.items()}
# La couleur la plus sombre du décor : l'intérieur d'un trou, un âtre.
INSIDE = hx("#5a4250")
SOOT = hx("#6e5a66")

# Pour assombrir une couleur : sa rampe et sa place dans la rampe.
_WHERE = {}
for _name, _ramp in COL.items():
    for _i, _c in enumerate(_ramp):
        _WHERE.setdefault(_c[:3], (_name, _i))


def shade(c, k=1):
    """La couleur k crans plus sombre (k < 0 : plus claire) dans sa rampe."""
    w = _WHERE.get(tuple(c[:3]))
    if w is None:
        f = 0.78 ** k
        return tuple(int(max(0, min(255, v * f))) for v in c[:3]) + (255,)
    name, i = w
    return COL[name][max(0, min(4, i - k))]


def hull(points):
    """Enveloppe convexe (chaîne monotone)."""
    pts = sorted(set((round(x, 3), round(y, 3)) for x, y in points))
    if len(pts) <= 2:
        return pts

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
    return lower[:-1] + upper[:-1]


class Canvas:
    """Une toile RGBA ; (x, y, z) en mètres depuis le centre de l'emprise."""

    def __init__(self, w, h, anchor):
        self.w, self.h = w, h
        self.ax, self.ay = anchor
        self.a = np.zeros((h, w, 4), np.uint8)
        # Marque des pixels de vitre (pour les lumières du soir).
        self.glass = np.zeros((h, w), bool)

    def p(self, x, y, z=0.0):
        k = TW / M_PER_TILE
        return (self.ax + (x - y) * k, self.ay + (x + y) * (TH / M_PER_TILE) - z * PX_PER_M)

    def _mask(self, pts):
        m = Image.new("L", (self.w, self.h), 0)
        ImageDraw.Draw(m).polygon([(round(x), round(y)) for x, y in pts], fill=255)
        return np.array(m) > 0

    def face(self, origin, ax_a, ax_b, corners, motif, clip=None):
        """Remplit la face plane origin + a·ax_a + b·ax_b, de contour `corners`
        (liste de (a, b) en mètres). `motif(a, b)` reçoit deux tableaux et rend
        un tableau (N, 4) de couleurs ; un alpha nul laisse le pixel tel quel.
        `clip` : masque booléen optionnel (H, W) qui limite le dessin."""
        o3 = np.array(origin, float)
        A = np.array(ax_a, float)
        B = np.array(ax_b, float)
        pts = [self.p(*(o3 + a * A + b * B)) for a, b in corners]
        m = self._mask(pts)
        if clip is not None:
            m &= clip
        ys, xs = np.nonzero(m)
        if len(xs) == 0:
            return m
        p0 = np.array(self.p(*o3))
        pa = np.array(self.p(*(o3 + A))) - p0
        pb = np.array(self.p(*(o3 + B))) - p0
        M = np.array([[pa[0], pb[0]], [pa[1], pb[1]]])
        Minv = np.linalg.inv(M)
        d = np.stack([xs + 0.5 - p0[0], ys + 0.5 - p0[1]])
        ab = Minv @ d
        cols = np.asarray(motif(ab[0], ab[1]), np.uint8)
        keep = cols[:, 3] > 0
        self.a[ys[keep], xs[keep]] = cols[keep]
        out = np.zeros_like(m)
        out[ys[keep], xs[keep]] = True
        return out

    def poly(self, pts3, color):
        """Un polygone uni (points 3D)."""
        m = self._mask([self.p(*q) for q in pts3])
        self.a[m] = color
        return m

    def put(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.a[y, x] = c

    def image(self):
        return Image.fromarray(self.a, "RGBA")


def vnoise(x, y, freq, seed):
    """Bruit de valeur lissé (0 à 1), pour des taches aux bords irréguliers."""
    def h(i, j):
        return (np.sin(i * 127.1 + j * 311.7 + seed * 74.7) * 43758.5453) % 1.0
    X, Y = x * freq, y * freq
    i, j = np.floor(X), np.floor(Y)
    fx, fy = X - i, Y - j
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a, b, c, d = h(i, j), h(i + 1, j), h(i, j + 1), h(i + 1, j + 1)
    return a + (b - a) * fx + (c - a) * fy + (a - b - c + d) * fx * fy


# --- Neige ------------------------------------------------------------------

# Rendu d'hiver (make_snow_v2.py) : quand SNOW est vrai, les toits sortent
# couverts de neige. Le jeu montre la différence avec le rendu normal par-
# dessus le bâtiment, en fondu, quand l'hiver s'installe.
SNOW = False


def snow_cover(out, a, b, lit, seed=3):
    """Pose la neige sur un pan de toit déjà peint (out, (N, 4)) : a le long
    de l'avant-toit, b en remontant la pente (m), lit le cran du pan.
    La neige s'arrête un peu avant l'avant-toit, en festons, avec un bourrelet
    arrondi plus sombre au bord et quelques creux. Teintes de la rampe brume
    (blanc lilas, jamais de blanc pur ni de gris)."""
    s = COL["brume"]
    base = s[min(4, lit + 1)]
    shade_ = s[max(1, lit)]
    deep = s[max(0, lit - 1)]
    n = vnoise(a, b, 2.4, seed)
    edge = 0.2 + 0.1 * np.abs(np.sin(a * 4.7 + seed)) + 0.12 * (n - 0.5)
    cover = b > edge
    res = out.copy()
    res[cover] = base
    res[cover & (b < edge + 0.1)] = shade_
    res[cover & (b >= edge + 0.1) & (b < edge + 0.16) & (n > 0.6)] = shade_
    pock = cover & (b > edge + 0.3) & (vnoise(a, b, 4.3, seed + 9) > 0.86)
    res[pock] = shade_
    res[pock & (vnoise(a, b, 9.7, seed + 4) > 0.8)] = deep
    return res


# --- Motifs -----------------------------------------------------------------

def pick(n, conds, colors, default):
    """np.select sur des couleurs RGBA : rend un tableau (n, 4)."""
    out = np.empty((n, 4), np.uint8)
    out[:] = default
    for cond, c in reversed(list(zip(conds, colors))):
        out[cond] = c
    return out


def tiles_motif(ramp, lit, width=0.8, row=0.55, length=None, ridge=None):
    """Tuiles rondes en écailles (toit), lit = cran de base (0 à 4).
    a : le long de l'avant-toit (m) ; b : en remontant la pente (m)."""
    base = COL[ramp][lit]
    dark = COL[ramp][max(0, lit - 1)]
    light = COL[ramp][min(4, lit + 1)]

    def motif(a, b):
        r = np.floor(b / row)
        ra = (a / width + 0.5 * (r % 2)) % 1.0
        rb = (b / row) % 1.0
        d = (ra - 0.5) * 2.0
        c = 0.42 * d * d
        edge = (rb >= c) & (rb < c + 0.2)
        side = (np.abs(d) > 0.9) & (rb >= c + 0.2)
        hi = (rb >= c + 0.2) & (rb < c + 0.42) & (d > -0.75) & (d < -0.15)
        eave = b < 0.18
        conds = [eave, edge | side, hi]
        cols = [dark, dark, light]
        if ridge is not None:
            conds.insert(0, b > ridge - 0.25)
            cols.insert(0, light)
        out = pick(len(a), conds, cols, base)
        if SNOW:
            out = snow_cover(out, a, b, lit)
        return out
    return motif


def stone_motif(ramp, lit, h=0.5, w=0.9, seed=0):
    """Pierres arrondies, joints plus sombres, reflet en haut à gauche."""
    base = COL[ramp][lit]
    joint = COL[ramp][max(0, lit - 2)]
    edge = COL[ramp][max(0, lit - 1)]
    light = COL[ramp][min(4, lit + 1)]

    def motif(a, b):
        r = np.floor(b / h)
        jitter = ((r * 7.31) % 1.0) * 0.5
        ra = (a / w + jitter) % 1.0
        rb = (b / h) % 1.0
        # coins arrondis : distance au bord de la pierre
        da = np.minimum(ra, 1 - ra) * w
        db = np.minimum(rb, 1 - rb) * h
        corner = (da < 0.12) & (db < 0.12) & ((0.12 - da) ** 2 + (0.12 - db) ** 2 > 0.12 ** 2 * 0.6)
        j = (da < 0.05) | (db < 0.04) | corner
        lo = (rb < 0.25)
        hi = (rb > 0.68) & (ra < 0.45)
        return pick(len(a), [j, lo, hi], [joint, edge, light], base)
    return motif


def plaster_motif(lit_face, posts=(), beams=(), braces=(), base_z=0.0, top_z=None):
    """Enduit et colombages. posts : abscisses (m) des poteaux ; beams :
    (z0, z1) des poutres horizontales ; braces : (a0, z0, a1, z1) diagonales.
    Face éclairée : enduit crème ; à l'ombre : taupe rosé."""
    if lit_face:
        pl, pl2, wood, wood2 = COL["mur"][4], COL["mur"][3], COL["bois"][2], COL["bois"][1]
    else:
        pl, pl2, wood, wood2 = COL["mur"][2], COL["mur"][1], COL["bois"][1], COL["bois"][0]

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
            ao |= (top_z - z) < 0.55
        return pick(len(a), [wd & wd_edge, wd, ao], [wood2, wood, pl2], pl)
    return motif


def planks_motif(ramp, lit, w=0.32, vertical=True):
    base = COL[ramp][lit]
    dark = COL[ramp][max(0, lit - 1)]
    light = COL[ramp][min(4, lit + 1)]

    def motif(a, b):
        u = a if vertical else b
        f = (u / w) % 1.0
        return pick(len(a), [f < 0.14, f > 0.82], [dark, light], base)
    return motif


def solid(c):
    def motif(a, b):
        out = np.empty((len(a), 4), np.uint8)
        out[:] = c
        return out
    return motif


def speckle_motif(base, dots, density=0.03, seed=1):
    """Un aplat avec quelques points (sol de terre battue)."""
    def motif(a, b):
        h = (np.sin(np.floor(a * 4.0) * 12.9898 + np.floor(b * 4.0) * 78.233 + seed) * 43758.5453) % 1.0
        out = np.empty((len(a), 4), np.uint8)
        out[:] = base
        out[h < density] = dots
        return out
    return motif


# --- Éléments d'architecture --------------------------------------------------

def wall_face(cv, side, x0, x1, y0, y1, z0, z1, motif, clip=None, inner=False):
    """Un mur vertical du bloc [x0,x1]×[y0,y1]. side : 'left' (face +y,
    éclairée), 'right' (face +x, à l'ombre), 'back_left' (face -x vue de
    l'intérieur), 'back_right' (face -y vue de l'intérieur).
    a : abscisse le long du mur depuis son bout gauche à l'écran ; b : z."""
    if side == "left":
        return cv.face((x0, y1, 0), (1, 0, 0), (0, 0, 1), [(0, z0), (x1 - x0, z0), (x1 - x0, z1), (0, z1)], motif, clip)
    if side == "right":
        return cv.face((x1, y1, 0), (0, -1, 0), (0, 0, 1), [(0, z0), (y1 - y0, z0), (y1 - y0, z1), (0, z1)], motif, clip)
    if side == "back_left":
        return cv.face((x0, y1, 0), (0, -1, 0), (0, 0, 1), [(0, z0), (y1 - y0, z0), (y1 - y0, z1), (0, z1)], motif, clip)
    if side == "back_right":
        return cv.face((x0, y0, 0), (1, 0, 0), (0, 0, 1), [(0, z0), (x1 - x0, z0), (x1 - x0, z1), (0, z1)], motif, clip)
    raise ValueError(side)


def hip_roof(cv, x0, x1, y0, y1, z_eave, z_top, inset, ramp, top=None, holes=(), moss=(), soot=()):
    """Toit à quatre pans : avant-toit [x0,x1]×[y0,y1] à z_eave ; il monte
    de `inset` mètres vers l'intérieur jusqu'à z_top (si les pans se
    rejoignent, une arête de faîte). Rend les masques des pans visibles.
    holes, moss, soot : listes de (x, y, rayon) en mètres sur le toit."""
    tx0, tx1, ty0, ty1 = x0 + inset, x1 - inset, y0 + inset, y1 - inset
    if tx0 > tx1:
        tx0 = tx1 = (x0 + x1) / 2
    if ty0 > ty1:
        ty0 = ty1 = (y0 + y1) / 2
    rise = z_top - z_eave
    # longueur d'une pente (m) : sert de coordonnée b
    slope_y = math.hypot(ty0 - y0, rise)
    slope_x = math.hypot(tx0 - x0, rise)
    masks = {}

    def decorate(motif, to_xyz):
        def m(a, b):
            out = motif(a, b)
            if holes or moss or soot:
                X, Y = to_xyz(a, b)
                n1 = vnoise(X, Y, 1.3, 1)
                n2 = vnoise(X, Y, 3.1, 2)
                for (hxp, hyp, r) in soot:
                    dd = np.sqrt((X - hxp) ** 2 + (Y - hyp) ** 2) / r
                    k = np.clip((1.0 - dd) * 0.9 + (n1 - 0.5) * 0.6, 0, 0.6)
                    out[:, :3] = (out[:, :3] * (1 - k[:, None]) + np.array(SOOT[:3]) * k[:, None]).astype(np.uint8)
                for (hxp, hyp, r) in moss:
                    dd = np.sqrt((X - hxp) ** 2 + (Y - hyp) ** 2) / r
                    s = dd + (n1 - 0.5) * 0.9 + (n2 - 0.5) * 0.5 < 0.75
                    base = out[s].copy()
                    # la mousse suit les tuiles : clair sur le haut, sombre au bord
                    lum = base[:, :3].astype(int).sum(1)
                    out[s] = np.where((lum > np.median(lum) if len(lum) else lum > 0)[:, None],
                                      COL["feuille"][3], COL["feuille"][2])
                    s2 = s & (n2 > 0.72)
                    out[s2] = COL["feuille"][4]
                for (hxp, hyp, r) in holes:
                    dd = np.sqrt((X - hxp) ** 2 + (Y - hyp) ** 2) / r + (n1 - 0.5) * 0.7 + (n2 - 0.5) * 0.3
                    rim = dd < 1.45
                    out[rim & (n2 > 0.35)] = COL["bois"][2]
                    out[(dd >= 1.0) & (dd < 1.15)] = COL["bois"][1]
                    hole = dd < 1.0
                    out[hole] = INSIDE
                    raf = hole & (((X + Y) * 1.1) % 1.0 < 0.2)
                    out[raf] = COL["bois"][0]
                    # quelques tuiles manquantes autour
                    miss = (dd > 1.2) & (dd < 2.2) & (n2 > 0.8)
                    out[miss] = COL["bois"][1]
            return out
        return m

    # ordre du peintre : pans du fond, puis de devant
    # pan arrière droit (face -y) : a le long de x, b vers le haut de la pente
    def back_right_xyz(a, b):
        t = b / slope_y
        return x0 + a, y0 + t * (ty0 - y0)
    cv.face((x0, y0, z_eave), (1, 0, 0), (0, (ty0 - y0) / slope_y, rise / slope_y),
            [(0, 0), (x1 - x0, 0), (tx1 - x0, slope_y), (tx0 - x0, slope_y)],
            decorate(tiles_motif(ramp, 1), back_right_xyz))

    def back_left_xyz(a, b):
        t = b / slope_x
        return x0 + t * (tx0 - x0), y1 - a
    cv.face((x0, y1, z_eave), (0, -1, 0), ((tx0 - x0) / slope_x, 0, rise / slope_x),
            [(0, 0), (y1 - y0, 0), (y1 - ty0, slope_x), (y1 - ty1, slope_x)],
            decorate(tiles_motif(ramp, 3), back_left_xyz))

    # pan avant gauche (face +y), éclairé
    def left_xyz(a, b):
        t = b / slope_y
        return x0 + a, y1 + t * (ty1 - y1)
    masks["left"] = cv.face((x0, y1, z_eave), (1, 0, 0), (0, (ty1 - y1) / slope_y, rise / slope_y),
                            [(0, 0), (x1 - x0, 0), (tx1 - x0, slope_y), (tx0 - x0, slope_y)],
                            decorate(tiles_motif(ramp, 3), left_xyz))

    # pan avant droit (face +x), à l'ombre
    def right_xyz(a, b):
        t = b / slope_x
        return x1 + t * (tx1 - x1), y1 - a
    masks["right"] = cv.face((x1, y1, z_eave), (0, -1, 0), ((tx1 - x1) / slope_x, 0, rise / slope_x),
                             [(0, 0), (y1 - y0, 0), (y1 - ty0, slope_x), (y1 - ty1, slope_x)],
                             decorate(tiles_motif(ramp, 2), right_xyz))

    # arêtiers : une ligne claire du coin vers le haut
    for (cx, cy), (tx, ty) in (((x1, y1), (tx1, ty1)), ((x0, y1), (tx0, ty1)), ((x1, y0), (tx1, ty0))):
        a = cv.p(cx, cy, z_eave)
        b = cv.p(tx, ty, z_top)
        n = int(max(abs(b[0] - a[0]), abs(b[1] - a[1])))
        for i in range(n + 1):
            t = i / max(1, n)
            px = round(a[0] + (b[0] - a[0]) * t)
            py = round(a[1] + (b[1] - a[1]) * t)
            cv.put(px, py, COL[ramp][4])
            cv.put(px, py + 1, COL[ramp][1] if (cx, cy) != (x0, y1) else COL[ramp][4])
    # faîte (si les pans se rejoignent en ligne) ou plate-forme
    if top is not None and (tx1 > tx0 and ty1 > ty0):
        cv.poly([(tx0, ty0, z_top), (tx1, ty0, z_top), (tx1, ty1, z_top), (tx0, ty1, z_top)], top)
    return masks


def arch_window(cv, side, x0, x1, y0, y1, center, z0, z1, width, lit, box=True, broken=False):
    """Une fenêtre en arc sur un mur (voir wall_face pour side et a) :
    cadre de bois, vitre bleu pâle avec un reflet, jardinière fleurie."""
    r = width / 2.0
    zc = z1 - r
    glass = COL["eau"][2] if lit else COL["eau"][1]
    glass_hi = COL["eau"][4] if lit else COL["eau"][3]
    frame = COL["bois"][1] if lit else COL["bois"][0]
    sill = COL["pierre"][3] if lit else COL["pierre"][2]

    def inside(a, b, grow):
        da = a - center
        in_rect = (np.abs(da) <= r + grow) & (b >= z0 - grow) & (b <= zc)
        in_arc = (da * da + (b - zc) ** 2 * 1.0) <= (r + grow) ** 2
        return in_rect | (in_arc & (b > zc))

    def motif(a, b):
        out = np.zeros((len(a), 4), np.uint8)
        fr = inside(a, b, 0.14)
        gl = inside(a, b, 0.0)
        out[fr] = frame
        out[gl] = glass
        da = a - center
        refl = gl & (((da + (b - z0) * 0.5) % 0.9) < 0.18)
        out[refl] = glass_hi
        mull = gl & ((np.abs(da) < 0.05) | (np.abs(b - (z0 + zc) / 2) < 0.04))
        out[mull] = frame
        if broken:
            crack = gl & (np.abs(da * 1.6 - (b - z0) + 0.3) < 0.07)
            out[crack] = INSIDE
        sl = (np.abs(da) <= r + 0.22) & (b >= z0 - 0.26) & (b < z0 - 0.12)
        out[sl] = sill
        return out

    big = (center - r - 0.4, center + r + 0.4)
    mask = wall_face(cv, side, x0, x1, y0, y1, z0 - 0.3, z1 + 0.2, motif)
    gmask = mask & (np.all(cv.a[..., :3] == glass[:3], axis=-1) | np.all(cv.a[..., :3] == glass_hi[:3], axis=-1))
    cv.glass |= gmask
    if box:
        flower_box(cv, side, x0, x1, y0, y1, center, z0 - 0.26, width + 0.3, lit, dead=broken)
    return big


def flower_box(cv, side, x0, x1, y0, y1, center, z, width, lit, dead=False):
    """Une jardinière sous une fenêtre : caisse de bois et touffes fleuries."""
    wood = COL["bois"][2] if lit else COL["bois"][1]
    leaf = COL["feuille"][3] if lit else COL["feuille"][2]
    leaf2 = COL["feuille"][2] if lit else COL["feuille"][1]
    flower = COL["rose"][2] if not dead else COL["automne"][0]
    flower2 = COL["lilas"][3] if not dead else COL["bois"][1]
    if dead:
        leaf, leaf2 = COL["automne"][1], COL["bois"][1]
    r = width / 2

    def motif(a, b):
        out = np.zeros((len(a), 4), np.uint8)
        da = a - center
        boxm = (np.abs(da) <= r) & (b >= z - 0.35) & (b < z)
        out[boxm] = wood
        out[boxm & (b > z - 0.08)] = shade(wood, -1)
        bump = (np.abs(da) <= r - 0.05) & (b >= z) & (b < z + 0.32 - 0.12 * np.cos(da * 9.0) ** 2)
        out[bump] = leaf
        out[bump & ((da * 6.0) % 1.0 < 0.35) & (b < z + 0.12)] = leaf2
        fl = bump & (((da + 0.17) / 0.34) % 1.0 < 0.3) & (b > z + 0.1)
        out[fl] = flower
        fl2 = bump & (((da) / 0.34) % 1.0 < 0.22) & (b > z + 0.16) & ~fl
        out[fl2] = flower2
        return out
    wall_face(cv, side, x0, x1, y0, y1, z - 0.4, z + 0.4, motif)


def round_window(cv, side, x0, x1, y0, y1, center, zc, radius, lit):
    """Un œil-de-bœuf."""
    glass = COL["eau"][2] if lit else COL["eau"][1]
    glass_hi = COL["eau"][4] if lit else COL["eau"][3]
    frame = COL["bois"][1] if lit else COL["bois"][0]

    def motif(a, b):
        out = np.zeros((len(a), 4), np.uint8)
        da, db = a - center, b - zc
        d2 = da * da + db * db
        out[d2 <= (radius + 0.13) ** 2] = frame
        gl = d2 <= radius ** 2
        out[gl] = glass
        out[gl & (da < -0.02) & (db > 0.02) & (d2 > (radius * 0.45) ** 2) & (d2 < (radius * 0.8) ** 2)] = glass_hi
        out[gl & ((np.abs(da) < 0.045) | (np.abs(db) < 0.045))] = frame
        return out
    mask = wall_face(cv, side, x0, x1, y0, y1, zc - radius - 0.2, zc + radius + 0.2, motif)
    cv.glass |= mask & (np.all(cv.a[..., :3] == glass[:3], axis=-1) | np.all(cv.a[..., :3] == glass_hi[:3], axis=-1))


def arch_door(cv, side, x0, x1, y0, y1, center, width, height, lit, z0=0.0, broken=False):
    """Une grande porte en arc, planches verticales et encadrement de pierre."""
    r = width / 2.0
    zc = z0 + height - r
    wood = 2 if lit else 1

    def motif(a, b):
        out = np.zeros((len(a), 4), np.uint8)
        da = a - center

        def inside(g):
            rect = (np.abs(da) <= r + g) & (b >= z0) & (b <= zc)
            arc = (da * da + (b - zc) ** 2) <= (r + g) ** 2
            return rect | (arc & (b > zc))
        stone = inside(0.38)
        out[stone] = COL["pierre"][3 if lit else 2]
        ang = np.arctan2(b - zc, da)
        vous = stone & (b > zc) & ((ang * 4.0 / math.pi) % 1.0 < 0.13)
        out[vous] = COL["pierre"][1 if lit else 0]
        out[stone & ~inside(0.32)] = COL["pierre"][2 if lit else 1]
        dr = inside(0.0)
        f = ((da + r) / 0.36) % 1.0
        out[dr] = COL["bois"][wood]
        out[dr & (f < 0.16)] = COL["bois"][wood - 1]
        out[dr & (f > 0.84)] = COL["bois"][wood + 1]
        band = dr & ((np.abs(b - (z0 + height * 0.25)) < 0.09) | (np.abs(b - (z0 + height * 0.62)) < 0.09))
        out[band] = COL["brume"][0]
        out[dr & (np.abs(da) < 0.04)] = COL["bois"][0]
        ring = dr & (((da - r * 0.45) ** 2 + (b - z0 - height * 0.45) ** 2) < 0.012)
        out[ring] = COL["automne"][3]
        if broken:
            hole = dr & (((da + 0.2) ** 2 + (b - z0 - height * 0.4) ** 2) < 0.18)
            out[hole] = INSIDE
        return out
    wall_face(cv, side, x0, x1, y0, y1, z0, z0 + height + 0.5, motif)


def outline(cv, keep_glass=True):
    """Contour coloré : chaque pixel opaque qui touche le vide prend la teinte
    deux crans plus sombre de sa propre couleur (un cran du côté de la
    lumière, en haut et à gauche)."""
    a = cv.a
    op = a[..., 3] > 0
    pad = np.pad(op, 1)
    up = ~pad[:-2, 1:-1]
    left = ~pad[1:-1, :-2]
    down = ~pad[2:, 1:-1]
    right = ~pad[1:-1, 2:]
    edge_light = op & (up | left)
    edge_dark = op & (down | right) & ~edge_light
    cache = {}
    for mask, k in ((edge_light, 1), (edge_dark, 2)):
        ys, xs = np.nonzero(mask)
        for y, x in zip(ys, xs):
            c = tuple(a[y, x])
            key = (c, k)
            if key not in cache:
                cache[key] = shade(c, k)
            a[y, x] = cache[key]


def cast_shadow(cv, footprint_pts, top_pts, height_dir=(0.45, -0.2), clip=None, color=None):
    """Ombre portée claire, vers la droite : l'enveloppe du pied du bâtiment et
    de ses points hauts (x, y, z) couchés au sol."""
    pts = [(x, y) for x, y in footprint_pts]
    for x, y, z in top_pts:
        pts.append((x + height_dir[0] * z, y + height_dir[1] * z))
    hl = hull(pts)
    m = cv._mask([cv.p(x, y, 0) for x, y in hl])
    if clip is not None:
        m &= clip
    col = np.array(color, np.uint8)
    cv.a[m] = col
    return m


def ground_pad(cv, half, ramp="sable", lit=3, rim=0.35, seed=1):
    """Le sol de l'emprise : terre battue claire, un liseré plus sombre."""
    base = COL[ramp][lit]
    dots = COL[ramp][lit + 1 if lit < 4 else lit - 1]
    rimc = COL[ramp][lit - 1]

    sp = speckle_motif(base, dots, 0.05, seed)

    def motif(a, b):
        out = sp(a, b)
        e = (a < rim) | (b < rim) | (a > 2 * half - rim) | (b > 2 * half - rim)
        out[e] = rimc
        return out
    return cv.face((-half, -half, 0), (1, 0, 0), (0, 1, 0),
                   [(0, 0), (2 * half, 0), (2 * half, 2 * half), (0, 2 * half)], motif)


def cracks(cv, mask, n, rng, color=None, length=(10, 22)):
    """Des fissures en zigzag dans la zone `mask` (pixels)."""
    ys, xs = np.nonzero(mask)
    if len(xs) == 0:
        return
    for _ in range(n):
        i = rng.randrange(len(xs))
        x, y = int(xs[i]), int(ys[i])
        for _ in range(rng.randint(*length)):
            if 0 <= y < cv.h and 0 <= x < cv.w and mask[y, x]:
                c = cv.a[y, x]
                cv.a[y, x] = color if color is not None else shade(tuple(c), 2)
            y += 1
            x += rng.choice((-1, 0, 0, 1))


def soot(cv, mask, cx, cy, r, rng, strength=0.5):
    """Noircit (vers le prune, jamais le noir) autour de (cx, cy) pixels."""
    ys, xs = np.nonzero(mask)
    d = np.hypot(xs - cx, ys - cy)
    k = np.clip(1.0 - d / r, 0, 1) * strength
    noise = np.array([rng.random() for _ in range(len(xs))]) * 0.25
    k = np.clip(k + noise * (k > 0), 0, 0.85)
    src = cv.a[ys, xs, :3].astype(float)
    cv.a[ys, xs, :3] = (src * (1 - k[:, None]) + np.array(SOOT[:3]) * k[:, None]).astype(np.uint8)


def opaque_hull(images, scale, anchor, canvas):
    """Zone de clic : enveloppe convexe des pixels opaques de plusieurs
    images, en coordonnées du nœud (pixels depuis le centre de l'emprise)."""
    pts = []
    for img in images:
        a = np.array(img)[..., 3] > 0
        ys, xs = np.nonzero(a)
        # bords gauche et droit de chaque ligne, coins des pixels
        for y in np.unique(ys):
            row = xs[ys == y]
            for x in (row.min(), row.max() + 1):
                pts.append((x, y))
                pts.append((x, y + 1))
    hl = hull(pts)
    return [((x - anchor[0]) * scale, (y - anchor[1]) * scale) for x, y in hl]


def simplify_hull(pts, max_pts=12):
    """Réduit une enveloppe convexe à max_pts sommets sans rien découvrir :
    on supprime l'arête dont la disparition ajoute le moins de surface, en
    prolongeant ses deux voisines jusqu'à leur intersection."""
    pts = [tuple(map(float, q)) for q in pts]

    def inter(p1, p2, p3, p4):
        d = (p1[0] - p2[0]) * (p3[1] - p4[1]) - (p1[1] - p2[1]) * (p3[0] - p4[0])
        if abs(d) < 1e-9:
            return None
        t = ((p1[0] - p3[0]) * (p3[1] - p4[1]) - (p1[1] - p3[1]) * (p3[0] - p4[0])) / d
        if t < 1.0:
            return None
        return (p1[0] + t * (p2[0] - p1[0]), p1[1] + t * (p2[1] - p1[1]))

    while len(pts) > max_pts:
        n = len(pts)
        best = None
        for i in range(n):
            a, b, c, d = pts[i - 1], pts[i], pts[(i + 1) % n], pts[(i + 2) % n]
            q = inter(a, b, c, d)
            if q is None:
                continue
            # le nouveau sommet doit être en avant de l'arête (b, c)
            area = abs((c[0] - b[0]) * (q[1] - b[1]) - (q[0] - b[0]) * (c[1] - b[1])) / 2
            if best is None or area < best[0]:
                best = (area, i, q)
        if best is None:
            break
        _, i, q = best
        j = (i + 1) % n
        pts[i] = q
        del pts[j]
    return [(round(x, 1), round(y, 1)) for x, y in pts]


def sheet(images, labels, bg=(206, 214, 180, 255), zoom=1, pad=16):
    """Une planche : les images côte à côte sur un fond d'herbe pâle."""
    from PIL import ImageFont
    ws = [im.width * zoom for im in images]
    hmax = max(im.height for im in images) * zoom
    W = sum(ws) + pad * (len(images) + 1)
    H = hmax + pad * 2 + 18
    out = Image.new("RGBA", (W, H), bg)
    d = ImageDraw.Draw(out)
    x = pad
    for im, lab in zip(images, labels):
        big = im.resize((im.width * zoom, im.height * zoom), Image.NEAREST)
        out.alpha_composite(big, (x, pad + hmax - big.height))
        d.text((x, pad + hmax + 4), lab, fill=(90, 70, 80, 255))
        x += big.width + pad
    return out
