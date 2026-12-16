"""Les espèces d'arbres (#136) : sapin, pin parasol, bouleau, saule pleureur.

    python3 -B tools/pixel-art/make_tree_species.py [--sheet APERCU.png] [--out DOSSIER]

Dessine chaque espèce à sa vraie échelle (#124) : un arbre de 10 m fait
300 pixels de haut, soit 30 pixels par mètre, comme l'écran au zoom 1. Le
jeu agrandit ou réduit le dessin selon la taille de l'arbre (jeune 7 m,
adulte 14 m, grand 20 m : resources/arbres.cfg).

Écrit dans assets/shared/resources/, pour chaque espèce <nom> :
- tree_<nom>.png : l'arbre au printemps et en été ;
- tree_<nom>_autumn.png : en automne (les feuillus roussissent, les
  conifères restent verts) ;
- tree_<nom>_winter.png : en hiver (les feuillus sont nus, les conifères
  gardent leurs aiguilles sous un peu de neige).

Le pied du tronc est au point FOOT de chaque dessin (le jeu l'aligne sur le
centre de la tuile). Le chêne garde son dessin d'avant (tree.png) et ses
étapes de coupe dessinées ; les nouvelles espèces penchent et tombent par le
jeu lui-même (ResourceNode).

Palette dans l'esprit des autres dessins : contour sombre, quatre ou cinq
tons par matière, lumière venue du haut à gauche, ombre portée au sol
translucide. Premières versions, à retoucher dans l'atelier
(tools/pixel-editor) : relancer ce script écrase les retouches.
"""

import math
import pathlib
import random
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
RES = ROOT / "assets/shared/resources"

## Pixels du dessin par mètre (un arbre de 10 m fait 300 pixels).
PX_PER_M = 30
## Ombre portée au sol (même teinte que celle des autres arbres).
SHADOW = (30, 24, 19, 94)
## Lumière venue du haut à gauche.
LIGHT = (-0.55, -0.75)

# Palettes, du contour au plus clair
SPRUCE = [(14, 30, 24), (24, 52, 40), (34, 72, 52), (48, 96, 66), (72, 124, 84), (110, 156, 108)]
PINE = [(22, 38, 20), (36, 62, 32), (52, 86, 42), (72, 110, 54), (100, 138, 70), (142, 170, 96)]
BIRCH = [(40, 56, 18), (70, 98, 32), (104, 136, 46), (140, 170, 62), (178, 200, 90), (214, 228, 140)]
BIRCH_AUTUMN = [(70, 46, 10), (138, 96, 18), (190, 142, 28), (222, 182, 46), (242, 214, 86), (252, 238, 150)]
WILLOW = [(30, 52, 20), (54, 84, 30), (82, 116, 42), (114, 148, 58), (150, 180, 80), (196, 214, 124)]
WILLOW_AUTUMN = [(64, 52, 14), (110, 92, 24), (156, 134, 36), (196, 170, 54), (224, 200, 84), (244, 228, 140)]
SNOW = [(168, 182, 198), (206, 218, 230), (236, 242, 248)]

BARK_BROWN = [(36, 22, 14), (64, 42, 26), (92, 62, 38), (122, 86, 54), (150, 112, 74)]
BARK_PINE = [(44, 20, 14), (92, 44, 28), (132, 66, 40), (166, 94, 56), (194, 128, 80)]
BARK_BIRCH = [(30, 28, 26), (120, 116, 108), (184, 180, 170), (222, 220, 212), (244, 242, 236)]
BARK_WILLOW = [(34, 26, 18), (60, 48, 34), (86, 70, 50), (114, 96, 70), (140, 122, 92)]


class Canvas:
    """Une image RGBA et ses calques de couleur indexée (palette, ton)."""

    def __init__(self, w, h, foot):
        self.w, self.h = w, h
        self.foot = foot
        self.img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.px = self.img.load()
        # matière de chaque pixel (pour le contour) : None, "bois", "feuille"
        self.kind = [[None] * h for _ in range(w)]

    def put(self, x, y, color, kind=None):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[x, y] = color if len(color) == 4 else color + (255,)
            if kind:
                self.kind[x][y] = kind

    def get_kind(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.kind[x][y]
        return None

    def shadow(self, rx, ry, dx=0):
        """Ombre portée : une ellipse au sol, un peu décalée à droite."""
        fx, fy = self.foot
        for y in range(int(fy - ry), int(fy + ry) + 1):
            for x in range(int(fx - rx + dx), int(fx + rx + dx) + 1):
                if ((x - fx - dx) / rx) ** 2 + ((y - fy) / ry) ** 2 <= 1.0:
                    if 0 <= x < self.w and 0 <= y < self.h and self.px[x, y][3] == 0:
                        self.px[x, y] = SHADOW

    def outline(self, kind, color):
        """Contour : les pixels de cette matière qui touchent le vide."""
        edges = []
        for x in range(self.w):
            for y in range(self.h):
                if self.kind[x][y] != kind:
                    continue
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    if not (0 <= nx < self.w and 0 <= ny < self.h) or self.px[nx, ny][3] < 255:
                        edges.append((x, y))
                        break
        for x, y in edges:
            self.px[x, y] = color + (255,)


def tone(pal, level, x, y, rng, dither=0.18):
    """Ton de la palette pour une lumière `level` (0 sombre, 1 clair), avec
    un tramage léger qui évite les aplats."""
    level += (rng.random() - 0.5) * dither
    # le premier ton est le contour : on dessine avec les autres
    n = len(pal) - 1
    i = 1 + int(max(0.0, min(0.999, level)) * n)
    return pal[min(i, n)]


def blob(cv, cx, cy, rx, ry, pal, rng, kind="feuille", bump=0.22, lit=0.0):
    """Une touffe de feuillage : une ellipse aux bords bosselés, éclairée du
    haut à gauche."""
    seeds = [rng.uniform(0, math.tau) for _ in range(3)]
    for y in range(int(cy - ry * 1.3), int(cy + ry * 1.3) + 1):
        for x in range(int(cx - rx * 1.3), int(cx + rx * 1.3) + 1):
            dx, dy = (x - cx) / rx, (y - cy) / ry
            a = math.atan2(dy, dx)
            edge = 1.0 + bump * (0.5 * math.sin(5 * a + seeds[0]) + 0.3 * math.sin(9 * a + seeds[1])
                                 + 0.2 * math.sin(13 * a + seeds[2]))
            d = math.hypot(dx, dy)
            if d > edge:
                continue
            light = 0.55 - 0.45 * (dx * LIGHT[0] + dy * LIGHT[1]) * -1.0 - 0.25 * d + lit
            cv.put(x, y, tone(pal, light, x, y, rng), kind)


def trunk(cv, x0, y0, x1, y1, w0, w1, pal, rng, kind="bois", marks=None):
    """Un tronc ou une branche, du pied (x0, y0) au sommet (x1, y1), qui
    s'affine de w0 à w1 pixels. Lumière à gauche."""
    steps = int(max(abs(y1 - y0), abs(x1 - x0))) + 1
    for i in range(steps):
        t = i / max(1, steps - 1)
        cx = x0 + (x1 - x0) * t
        cy = y0 + (y1 - y0) * t
        w = w0 + (w1 - w0) * t
        for k in range(-int(w / 2), int(w / 2) + 1):
            u = (k + w / 2) / max(1.0, w)  # 0 à gauche, 1 à droite
            light = 0.95 - u * 0.8
            c = tone(pal, light, cx + k, cy, rng, 0.12)
            if marks and marks(cx + k, cy, rng):
                c = pal[0]
            cv.put(cx + k, cy, c, kind)


def branch_tree(cv, x0, y0, length, angle, width, depth, pal, rng, tips, spread=0.5, shrink=0.72):
    """Ramure récursive (arbres nus en hiver, charpente des feuillus) ;
    les bouts des branches vont dans `tips`."""
    x1 = x0 + math.cos(angle) * length
    y1 = y0 + math.sin(angle) * length
    trunk(cv, x0, y0, x1, y1, width, max(1.0, width * 0.7), pal, rng)
    if depth == 0 or width < 1.2:
        tips.append((x1, y1))
        return
    n = 2 if rng.random() < 0.7 else 3
    for i in range(n):
        a = angle + rng.uniform(-spread, spread) + (i - (n - 1) / 2) * spread * 0.8
        branch_tree(cv, x1, y1, length * rng.uniform(shrink - 0.08, shrink + 0.06), a, width * 0.68,
                    depth - 1, pal, rng, tips, spread, shrink)


def snow_on_top(cv, pal_snow, rng, density=0.85):
    """Neige posée : le haut de chaque masse de feuillage blanchit."""
    for x in range(cv.w):
        for y in range(1, cv.h):
            if cv.kind[x][y] == "feuille" and cv.px[x, y - 1][3] < 255:
                if rng.random() < density:
                    cv.px[x, y] = pal_snow[2] + (255,)
                    if y + 1 < cv.h and cv.kind[x][y + 1] == "feuille" and rng.random() < 0.6:
                        cv.px[x, y + 1] = pal_snow[1] + (255,)


# --------------------------------------------------------------------------
# Les espèces
# --------------------------------------------------------------------------
def spruce(season, seed=11):
    """Sapin (épicéa) : une flèche sombre en étages tombants, tronc à peine
    visible au pied. Toujours vert ; un peu de neige en hiver."""
    rng = random.Random(seed)
    cv = Canvas(150, 340, (75, 330))
    fx, fy = cv.foot
    cv.shadow(46, 13, 10)
    trunk(cv, fx, fy, fx, fy - 60, 11, 8, BARK_BROWN, rng)
    top = fy - 300
    tiers = 14
    tier_of = {}
    for i in reversed(range(tiers)):
        t = i / (tiers - 1)                      # 0 en haut, 1 en bas
        y = top + 22 + t * 232 + rng.uniform(-3, 3)
        half = (5 + t * 60) * rng.uniform(0.9, 1.08)
        lean = rng.uniform(-3, 3)
        # un étage : une jupe de branches qui retombent vers les bords
        for x in range(int(fx - half - 4), int(fx + half + 5)):
            u = (x - fx - lean) / half
            if abs(u) > 1.0:
                continue
            droop = 8 + 16 * t
            wave = 1.6 * math.sin(x * 0.55 + i * 2.1) + 0.9 * math.sin(x * 1.3 + i)
            # le bord de la jupe s'amincit : pas de colonne haute au bout
            h0 = y - 18 - 8 * t + abs(u) ** 1.5 * (18 + 22 * t) + wave * 0.5
            h1 = y + droop * (0.3 + 0.7 * abs(u) ** 1.6) + wave
            for yy in range(int(h0), int(h1) + 1):
                v = (yy - h0) / max(1.0, h1 - h0)
                light = 0.8 - 0.5 * u - 0.55 * v + 0.12 * (1 - t)
                cv.put(x, yy, tone(SPRUCE, light, x, yy, rng, 0.26), "feuille")
                tier_of[(x, yy)] = i
        # pointes de branches qui dépassent sur les bords
        for side in (-1, 1):
            for k in range(2):
                bx = fx + lean + side * (half + rng.uniform(-4, 1))
                by = y + 8 + 14 * t + rng.uniform(-8, 2)
                for j in range(5):
                    cv.put(bx + side * j, by + j * 0.6, SPRUCE[2 if j < 3 else 1], "feuille")
                    tier_of[(int(round(bx + side * j)), int(round(by + j * 0.6)))] = i
    # la cime
    for j in range(20):
        cv.put(fx, top + j, SPRUCE[3 if j < 10 else 2], "feuille")
        if j > 8:
            cv.put(fx - 1, top + j, SPRUCE[3], "feuille")
            cv.put(fx + 1, top + j, SPRUCE[2], "feuille")
    if season == "winter":
        # la neige sur le dessus de chaque étage
        for (x, yy), i in tier_of.items():
            above = tier_of.get((x, yy - 1))
            if (above is None or above < i) and rng.random() < 0.9:
                cv.put(x, yy, SNOW[2], "feuille")
                if tier_of.get((x, yy + 1)) == i and rng.random() < 0.7:
                    cv.put(x, yy + 1, SNOW[1], "feuille")
                if tier_of.get((x, yy + 2)) == i and rng.random() < 0.25:
                    cv.put(x, yy + 2, SNOW[0], "feuille")
    cv.outline("feuille", SPRUCE[0])
    cv.outline("bois", BARK_BROWN[0])
    return cv


def stone_pine(season, seed=23):
    """Pin parasol : un long tronc roux et un peu tordu, nu jusqu'en haut,
    portant un parasol de touffes d'aiguilles. Toujours vert."""
    rng = random.Random(seed)
    cv = Canvas(250, 340, (110, 330))
    fx, fy = cv.foot
    cv.shadow(70, 14, 26)
    # tronc en S léger
    pts = [(fx, fy), (fx + 6, fy - 75), (fx - 4, fy - 150), (fx + 14, fy - 212)]
    widths = [15, 12, 10, 8]
    tips = []
    for (a, b), (wa, wb) in zip(zip(pts, pts[1:]), zip(widths, widths[1:])):
        trunk(cv, a[0], a[1], b[0], b[1], wa, wb, BARK_PINE, rng,
              marks=lambda x, y, r: r.random() < 0.06)
    # charpente du parasol
    cx, cy = pts[-1]
    for a in (-2.6, -2.1, -1.6, -1.1, -0.6):
        branch_tree(cv, cx, cy, 34, a, 6, 2, BARK_PINE, rng, tips, 0.35, 0.8)
    # touffes : un parasol plat, plus dense au centre
    clumps = []
    for _ in range(26):
        ang = rng.uniform(math.pi * 1.05, math.pi * 1.95)
        r = rng.uniform(0.2, 1.0)
        clumps.append((cx + math.cos(ang) * 95 * r, cy - 40 + math.sin(ang) * 32 * r))
    for x, y in tips:
        clumps.append((x, y - 6))
    clumps.sort(key=lambda c: c[1])
    for x, y in clumps:
        blob(cv, x, y, rng.uniform(16, 24), rng.uniform(9, 13), PINE, rng, bump=0.3,
             lit=0.12 * (1 - (y - (cy - 80)) / 80))
    cv.outline("feuille", PINE[0])
    cv.outline("bois", BARK_PINE[0])
    if season == "winter":
        snow_on_top(cv, SNOW, rng, 0.8)  # après le contour : la neige fait le bord
    return cv


def birch(season, seed=37):
    """Bouleau : un tronc fin et blanc, marqué de noir, et un feuillage
    léger, en petites touffes avec des trous de ciel. Doré à l'automne,
    nu en hiver."""
    rng = random.Random(seed)
    cv = Canvas(170, 360, (85, 350))
    fx, fy = cv.foot
    cv.shadow(44, 12, 12)

    def marks(x, y, r):
        return (int(y) % 17 < 2 and r.random() < 0.7) or r.random() < 0.04

    tips = []
    trunk(cv, fx, fy, fx - 4, fy - 250, 9, 4, BARK_BIRCH, rng, marks=marks)
    for i in range(7):
        y = fy - 120 - i * 22
        side = -1 if i % 2 else 1
        branch_tree(cv, fx - 4 * (i / 7), y, 28 + rng.uniform(-4, 6),
                    -math.pi / 2 + side * rng.uniform(0.5, 0.9), 3.2, 2, BARK_BIRCH, rng, tips, 0.4, 0.75)
    branch_tree(cv, fx - 4, fy - 250, 30, -math.pi / 2, 3.0, 2, BARK_BIRCH, rng, tips, 0.4, 0.75)
    if season != "winter":
        pal = BIRCH_AUTUMN if season == "autumn" else BIRCH
        tips.sort(key=lambda c: c[1])
        for x, y in tips:
            for _ in range(2):
                blob(cv, x + rng.uniform(-8, 8), y + rng.uniform(-6, 8), rng.uniform(9, 14), rng.uniform(8, 12),
                     pal, rng, bump=0.35)
        cv.outline("feuille", pal[0])
    cv.outline("bois", BARK_BIRCH[0])
    return cv


def weeping_willow(season, seed=53):
    """Saule pleureur : un tronc court et noueux, un large dôme, et de
    longues mèches de feuilles qui retombent jusqu'au sol. Jaune à
    l'automne, nu en hiver (ses rameaux pendent encore)."""
    rng = random.Random(seed)
    cv = Canvas(290, 340, (145, 330))
    fx, fy = cv.foot
    cv.shadow(100, 18, 14)
    tips = []
    trunk(cv, fx, fy, fx - 6, fy - 110, 26, 16, BARK_WILLOW, rng, marks=lambda x, y, r: r.random() < 0.08)
    for a in (-2.5, -2.0, -1.55, -1.1, -0.65):
        branch_tree(cv, fx - 6, fy - 110, 52, a, 9, 3, BARK_WILLOW, rng, tips, 0.45, 0.72)
    pal = WILLOW_AUTUMN if season == "autumn" else WILLOW
    if season == "winter":
        # rameaux nus qui pendent
        for x, y in tips:
            length = rng.uniform(50, 120)
            for j in range(int(length)):
                xx = x + math.sin(j / 18.0) * 2
                cv.put(xx, y + j, BARK_WILLOW[2], "bois")
        cv.outline("bois", BARK_WILLOW[0])
        return cv
    # le dôme
    dome = []
    for _ in range(38):
        ang = rng.uniform(math.pi * 1.0, math.pi * 2.0)
        r = math.sqrt(rng.uniform(0.02, 1.0))
        dome.append((fx - 6 + math.cos(ang) * 95 * r, fy - 170 + math.sin(ang) * 70 * r))
    dome.sort(key=lambda c: c[1])
    for x, y in dome:
        blob(cv, x, y, rng.uniform(18, 26), rng.uniform(12, 18), pal, rng, bump=0.25)
    # les mèches qui retombent, de plus en plus longues vers les bords
    for _ in range(150):
        x = fx - 6 + rng.uniform(-118, 118)
        u = abs(x - fx + 6) / 118
        y0 = fy - 170 - 55 * math.sqrt(max(0.0, 1 - u * u)) + rng.uniform(10, 40)
        y1 = fy - rng.uniform(4, 40) - 30 * (1 - u)
        sway = rng.uniform(-0.04, 0.04)
        for yy in range(int(y0), int(y1)):
            v = (yy - y0) / max(1.0, y1 - y0)
            xx = x + sway * (yy - y0) + 1.5 * math.sin(yy / 9.0 + x)
            light = 0.7 - 0.5 * v - 0.25 * (x - fx) / 118
            if rng.random() < 0.85:
                cv.put(xx, yy, tone(pal, light, xx, yy, rng, 0.3), "feuille")
            cv.put(xx + 1, yy, tone(pal, light - 0.12, xx, yy, rng, 0.3), "feuille")
            if rng.random() < 0.35:
                cv.put(xx + (2 if rng.random() < 0.5 else -1), yy, tone(pal, light - 0.2, xx, yy, rng, 0.3), "feuille")
    cv.outline("feuille", pal[0])
    cv.outline("bois", BARK_WILLOW[0])
    return cv


SPECIES = {
    "sapin": spruce,
    "pin": stone_pine,
    "bouleau": birch,
    "saule": weeping_willow,
}


def drawn_height(cv):
    """Du pied au plus haut pixel opaque (l'ombre portée ne compte pas) :
    la valeur hauteur_dessin de resources/arbres.cfg."""
    for y in range(cv.h):
        if any(cv.px[x, y][3] == 255 for x in range(cv.w)):
            return cv.foot[1] - y
    return 0


def main():
    global RES
    sheet_path = None
    if "--out" in sys.argv:
        RES = pathlib.Path(sys.argv[sys.argv.index("--out") + 1]).resolve()
    if "--sheet" in sys.argv:
        sheet_path = sys.argv[sys.argv.index("--sheet") + 1]
    made = []
    for name, draw in SPECIES.items():
        for season, suffix in (("summer", ""), ("autumn", "_autumn"), ("winter", "_winter")):
            cv = draw(season)
            path = RES / f"tree_{name}{suffix}.png"
            cv.img.save(path)
            made.append((name, season, cv))
            print(f"{path} : {cv.w} × {cv.h}, pied en {cv.foot}, hauteur dessinée {drawn_height(cv)}")
    if sheet_path:
        w = sum(cv.w for n, s, cv in made if s == "summer") + 40 * len(SPECIES)
        H = max(cv.h for n, s, cv in made) + 5
        sheet = Image.new("RGBA", (w, H * 3), (110, 150, 80, 255))
        for row, season in enumerate(("summer", "autumn", "winter")):
            x = 20
            for n, s, cv in made:
                if s == season:
                    sheet.alpha_composite(cv.img, (x, row * H + H - 5 - cv.h))
                    x += cv.w + 40
        sheet.save(sheet_path)


if __name__ == "__main__":
    main()
