"""La ferme au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_farm_v2.py [--sheet APERCU.png]

Un champ plat de 8 × 8 tuiles (24 m) à quatre stades, cerné d'un liseré de
terre battue claire, avec une petite clôture basse de piquets et de lisses
sur les deux côtés du fond (ceux de devant restent ouverts : on voit les
villageois qui moissonnent) :

- farm_fallow.png  : le chaume après la moisson (sillons, chaumes dorés
  pâles, brins de paille), à ressemer ;
- farm_sown.png    : la terre fraîchement labourée, sillons bien marqués et
  minuscules pousses ;
- farm_growing.png : les rangs de pousses vert tendre ;
- farm_ripe.png    : le blé mûr, épis dorés serrés ;
- farm_fence.png   : la clôture seule, redessinée par-dessus ceux qui
  passent derrière elle.

Les sillons suivent l'axe x de l'emprise (rampes sable et automne), les
plantes sont posées rang par rang dans l'ordre du peintre. Pas de noir.

Dessinée à sa taille d'affichage (docs/12-direction-artistique.md) : 128 ×
64 pixels par tuile, 30 pixels par mètre en hauteur, montrée à l'échelle 1.
Toile CANVAS, centre de l'emprise en ANCHOR ; Farm.SPRITE_OFFSET vaut
CANVAS / 2 - ANCHOR. Le champ est plat : sa zone de clic est son emprise.
"""

import art_paths
import pathlib
import random
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
from twinbee import COL  # noqa: E402
from make_house_v2 import sheet_rows  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

TILES = 8
HALF = TILES * 1.5          # demi-emprise (m)
CANVAS = (TILES * 128 + 16, TILES * 64 + 72)
ANCHOR = (CANVAS[0] // 2, 56 + TILES * 32)
BORDER = 0.9                # liseré de terre battue autour du champ (m)
ROW = 0.75                  # écart entre deux sillons (m)
STEP = 0.42                 # écart entre deux plantes d'un rang (m)
FENCE_H = 0.85


def field_motif(stage):
    """Les sillons : crête claire, creux sombre, le long de l'axe x.
    a : x depuis le bord (m) ; b : y depuis le bord (m)."""
    if stage == "sown":
        crest, mid, trough, dots = COL["automne"][3], COL["sable"][1], COL["automne"][1], COL["sable"][0]
    elif stage == "fallow":
        crest, mid, trough, dots = COL["sable"][3], COL["sable"][2], COL["sable"][1], COL["sable"][4]
    elif stage == "ripe":
        crest, mid, trough, dots = COL["automne"][4], COL["automne"][3], COL["automne"][2], COL["sable"][4]
    else:
        crest, mid, trough, dots = COL["sable"][2], COL["sable"][1], COL["automne"][1], COL["automne"][2]
    rim = COL["sable"][3]
    rim2 = COL["sable"][4]

    def motif(a, b):
        out = np.empty((len(a), 4), np.uint8)
        out[:] = mid
        inner = (a > BORDER) & (a < 2 * HALF - BORDER) & (b > BORDER) & (b < 2 * HALF - BORDER)
        f = ((b - BORDER) / ROW) % 1.0
        out[inner & (f < 0.3)] = crest
        out[inner & (f >= 0.7)] = trough
        h = (np.sin(np.floor(a * 5) * 12.99 + np.floor(b * 5) * 78.23) * 43758.5) % 1.0
        out[inner & (h < 0.025)] = dots
        out[~inner] = rim
        out[~inner & (h < 0.06)] = rim2
        # le bord du champ, un cran plus sombre
        edge = ~inner & ((np.abs(a - BORDER) < 0.12) | (np.abs(b - BORDER) < 0.12)
                         | (np.abs(a - (2 * HALF - BORDER)) < 0.12) | (np.abs(b - (2 * HALF - BORDER)) < 0.12))
        edge &= (a > BORDER - 0.12) & (a < 2 * HALF - BORDER + 0.12) & (b > BORDER - 0.12) & (b < 2 * HALF - BORDER + 0.12)
        out[edge] = COL["sable"][1]
        return out
    return motif


# --- Les plantes (petits sprites posés au pixel) --------------------------------

def _blit(cv, x, y, rows, pal):
    """Une grille de lettres, pied au point (x, y) (bas centre)."""
    h = len(rows)
    w = len(rows[0])
    for j, r in enumerate(rows):
        for i, ch in enumerate(r):
            if ch != ".":
                cv.put(x - w // 2 + i, y - h + 1 + j, pal[ch])


SPROUT_TINY = [".l.",
               "lkd",
               ".d."]
SPROUT = ["..l..l.",
          ".llkll.",
          "lklkkld",
          ".kdkdk.",
          "dkdddkd",
          ".ddddd."]
SPROUT_B = [".l..l.",
            "lkllkl",
            "klkkdk",
            "dkdkdd",
            ".dddd."]
WHEAT = [".H...",
         "Hhh.H",
         "hgHhh",
         "ghhgg",
         "sgghs",
         ".sggs",
         "s.ss.",
         ".s.se",
         "e.es.",
         ".ee.."]
WHEAT_B = ["..H.",
           ".HhH",
           "Hhhg",
           "hghg",
           "gghs",
           "sgs.",
           ".ss.",
           "s.se",
           ".ee."]
STUBBLE = ["s.s",
           "e.e"]


def plants(cv, stage, rng):
    if stage == "ripe":
        pal = {"h": COL["automne"][4], "H": COL["sable"][4], "g": COL["automne"][3], "s": COL["sable"][2],
               "e": COL["automne"][2]}
        sprites, step, jit = (WHEAT, WHEAT_B), STEP * 0.5, 0.08
    elif stage == "growing":
        pal = {"l": COL["feuille"][4], "k": COL["feuille"][2], "d": COL["feuille"][1]}
        sprites, step, jit = (SPROUT, SPROUT_B), STEP * 0.5, 0.06
    elif stage == "sown":
        pal = {"l": COL["feuille"][3], "k": COL["feuille"][2], "d": COL["feuille"][1]}
        sprites, step, jit = (SPROUT_TINY,), STEP * 1.2, 0.15
    else:
        pal = {"s": COL["sable"][4], "e": COL["automne"][1]}
        sprites, step, jit = (STUBBLE,), STEP * 1.1, 0.1
    pts = []
    y = -HALF + BORDER + ROW * 0.15
    while y < HALF - BORDER - 0.1:
        x = -HALF + BORDER + 0.25
        while x < HALF - BORDER - 0.1:
            if stage != "sown" or rng.random() < 0.8:
                pts.append((x + (rng.random() - 0.5) * jit, y + (rng.random() - 0.5) * jit * 0.5))
            x += step
        y += ROW
    if stage == "ripe":
        # l'ombre au pied de chaque rang, sous les épis
        y = -HALF + BORDER + ROW * 0.15
        while y < HALF - BORDER - 0.1:
            cv.face((-HALF + BORDER, y - 0.12, 0), (1, 0, 0), (0, 1, 0),
                    [(0, 0), (2 * (HALF - BORDER), 0), (2 * (HALF - BORDER), 0.3), (0, 0.3)], tb.solid(COL["automne"][2]))
            y += ROW
    pts.sort(key=lambda q: q[0] + q[1])
    for x, y in pts:
        px, py = cv.p(x, y)
        _blit(cv, round(px), round(py), rng.choice(sprites), pal)
    if stage == "fallow":
        # brins de paille éparpillés
        for _ in range(500):
            x = rng.uniform(-HALF + BORDER, HALF - BORDER)
            y = rng.uniform(-HALF + BORDER, HALF - BORDER)
            px, py = cv.p(x, y)
            d = rng.choice((-1, 1))
            for k in range(3):
                cv.put(round(px) + k, round(py) + (k * d) // 2, COL["sable"][4] if k else COL["automne"][3])


# --- Clôture ---------------------------------------------------

def fence(cv):
    """Clôture basse sur les deux côtés du fond (x = -HALF et y = -HALF)."""
    e = HALF - 0.25
    # côté y = -e (en haut à droite à l'écran) et côté x = -e (en haut à gauche)
    for side in ("back_right", "back_left"):
        lit = side == "back_right"
        wood = COL["bois"][3] if lit else COL["bois"][2]
        wood_hi = COL["bois"][4] if lit else COL["bois"][3]
        wood_lo = COL["bois"][2] if lit else COL["bois"][1]

        def rails(a, b, wood=wood, wood_hi=wood_hi, wood_lo=wood_lo):
            out = np.zeros((len(a), 4), np.uint8)
            for z0 in (0.32, 0.66):
                r = (b >= z0) & (b < z0 + 0.13)
                out[r] = wood
                out[r & (b >= z0 + 0.09)] = wood_hi
                out[r & (b < z0 + 0.03)] = wood_lo
            return out
        # les lisses, faces vues de devant (x = -e : face +x vers le spectateur ; y = -e : face +y)
        if side == "back_right":
            cv.face((-e, -e, 0), (1, 0, 0), (0, 0, 1), [(0, 0), (2 * e, 0), (2 * e, FENCE_H), (0, FENCE_H)], rails)
        else:
            cv.face((-e, e, 0), (0, -1, 0), (0, 0, 1), [(0, 0), (2 * e, 0), (2 * e, FENCE_H), (0, FENCE_H)], rails)
    posts = [(-e + t, -e) for t in np.arange(0, 2 * e + 0.01, 2.0)] + [(-e, -e + t) for t in np.arange(0, 2 * e + 0.01, 2.0)]
    posts = sorted(set((round(x, 2), round(y, 2)) for x, y in posts), key=lambda q: q[0] + q[1])
    for x, y in posts:
        px, py = cv.p(x, y)
        x0, y0 = round(px), round(py)
        top = round(py - (FENCE_H + 0.2) * tb.PX_PER_M)
        for yy in range(top, y0 + 1):
            cv.put(x0 - 1, yy, COL["bois"][3])
            cv.put(x0, yy, COL["bois"][2])
            cv.put(x0 + 1, yy, COL["bois"][1])
        cv.put(x0 - 1, top - 1, COL["bois"][4])
        cv.put(x0, top - 1, COL["bois"][3])


def farm(stage, seed=3):
    rng = random.Random(seed)
    cv = tb.Canvas(*CANVAS, ANCHOR)
    cv.face((-HALF, -HALF, 0), (1, 0, 0), (0, 1, 0),
            [(0, 0), (2 * HALF, 0), (2 * HALF, 2 * HALF), (0, 2 * HALF)], field_motif(stage))
    fence(cv)
    plants(cv, stage, rng)
    tb.outline(cv)
    return cv


def fence_only(imgs):
    """La clôture seule, aux couleurs exactes du champ : le jeu la redessine
    par-dessus ceux qui passent derrière. Sans les pixels qu'une plante couvre."""
    cv = tb.Canvas(*CANVAS, ANCHOR)
    fence(cv)
    keep = cv.a[..., 3] > 0
    first = imgs[0].a
    for other in imgs[1:]:
        keep &= (other.a == first).all(axis=-1)
    cv.a[:] = np.where(keep[..., None], first, 0)
    return cv


def main():
    stages = ["fallow", "sown", "growing", "ripe"]
    imgs = {s: farm(s) for s in stages}
    for s in stages:
        imgs[s].image().save(OUT / ("farm_%s.png" % s))
    fence_only(list(imgs.values())).image().save(OUT / "farm_fence.png")
    print("CANVAS = Vector2%s, ANCHOR = Vector2%s" % (CANVAS, ANCHOR))
    print("SPRITE_OFFSET = Vector2(%.1f, %.1f)" % (CANVAS[0] / 2 - ANCHOR[0], CANVAS[1] / 2 - ANCHOR[1]))
    if "--sheet" in sys.argv:
        path = sys.argv[sys.argv.index("--sheet") + 1]
        labels = {"fallow": "en chaume", "sown": "semé", "growing": "en herbe", "ripe": "mûr"}
        rows = [[(imgs[s].image(), labels[s]) for s in stages[:2]], [(imgs[s].image(), labels[s]) for s in stages[2:]]]
        sheet_rows(rows).save(path)


if __name__ == "__main__":
    main()
