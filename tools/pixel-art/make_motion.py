"""Ce qui bouge sur les bâtiments (demande du PO du 24/12) : les draps de
l'hôpital et la bannière des étendards au vent, les chevaux de l'écurie.

    python3 -B tools/pixel-art/make_motion.py [--sheet PLANCHE.png]

Les dessins des bâtiments (make_hospital_v2.py, make_stable_v2.py,
make_barracks_v2.py) laissent ces morceaux de côté. Ils sont tirés ici en
bandes d'images côte à côte, que le jeu pose par-dessus le bâtiment
(scenes/entities/building_motion.gd). Une même bande sert à tous les
bâtiments qui portent le même morceau.

- le tissu (flutter) : le dessin au repos est décalé ligne par ligne, d'un
  nombre entier de pixels, par une vague qui descend et grandit vers le bas ;
  les creux s'assombrissent, les bosses s'éclairent. Une rafale par boucle ;
- le cheval : une pose par image (HORSE_POSES) ; le rythme est dans stable.gd.

Écrit dans assets/shared/buildings/ : motion_sheets, motion_sheets_burning,
motion_flag, motion_flag_burning, motion_flag_enemy,
motion_flag_enemy_burning, motion_horse_bay, motion_horse_white ; et les
images complètes de l'encyclopédie (<dessin>_article). À lancer après les
scripts des trois bâtiments. Affiche la
place (coin haut gauche, en pixels du dessin) à recopier dans hospital.gd,
barracks.gd et stable.gd.
"""

import math
import pathlib
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
import make_barracks_v2 as mb  # noqa: E402
import make_hospital_v2 as mh  # noqa: E402
import make_stable_v2 as ms  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "assets/shared/buildings"
FRAMES = 16                # images d'une boucle de vent
WAVES = 2                  # vagues par boucle
RELIEF = 0.5               # force des ombres et des reflets (1 : un cran de rampe)
SLOPE = 0.5                # pente à l'écran d'un tissu pendu face à +y


def flutter(cloth, t, sway, lean, phase=0.0, ripples=0.9):
    """Le tissu `cloth` (toile RGBA, au repos) à l'instant t (0 à 1) de la
    boucle. sway : balancement du bas, lean : poussée du vent, en pixels."""
    op = cloth[..., 3] > 0
    ys, xs = np.nonzero(op)
    x0, x1 = xs.min(), xs.max()
    top0 = ys[xs == x0].min()
    height = np.bincount(xs)[x0:x1 + 1].max()
    H, W = op.shape
    yy, xx = np.mgrid[0:H, 0:W]
    depth = np.clip((yy - top0 - SLOPE * (xx - x0)) / height, 0, 1.2)
    gust = 0.75 + 0.25 * math.sin(2 * math.pi * t)
    wave = 2 * math.pi * (ripples * depth + 0.35 * (xx - x0) / (x1 - x0 + 1) - WAVES * t) + phase
    dx = np.round(gust * depth * (lean + sway * np.sin(wave))).astype(int)
    lift = np.round(gust * depth * 1.6 * np.cos(wave) + gust * depth ** 2 * lean * 0.35).astype(int)
    sx = np.clip(xx - dx, 0, W - 1)
    sy = np.clip(yy - np.floor(SLOPE * dx + 0.5).astype(int) + lift, 0, H - 1)
    out = cloth[sy, sx].copy()
    relief = np.cos(wave) * np.minimum(1.0, depth * 2.5)
    for mask, k in ((relief > 0.62, 1), (relief < -0.8, -1)):
        m = mask & (out[..., 3] > 0)
        for c in np.unique(out[m], axis=0):
            to = np.array(tb.shade(tuple(int(v) for v in c), k), float)
            out[m & (out == c).all(axis=2)] = np.round(c + (to - c) * RELIEF).astype(np.uint8)
    return out


def outlined(a):
    cv = tb.Canvas(a.shape[1], a.shape[0], (0, 0))
    cv.a[:] = a
    tb.outline(cv)
    return cv.a


def write_strip(name, frames, origin):
    """Écrit la bande, recadrée au plus juste ; rend le coin haut gauche du
    cadre par rapport à `origin`."""
    op = np.any([f[..., 3] > 0 for f in frames], axis=0)
    ys, xs = np.nonzero(op)
    box = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1))
    Image.fromarray(np.concatenate([f[box] for f in frames], axis=1), "RGBA").save(OUT / (name + ".png"))
    return int(xs.min() - origin[0]), int(ys.min() - origin[1])


def sheets(burning):
    layers = []
    for i, (x0, x1, c) in enumerate(mh.SHEETS[:1] if burning else mh.SHEETS):
        cv = tb.Canvas(*mh.CANVAS, mh.ANCHOR)
        mh.sheet_cloth(cv, x0, x1, c)
        layers.append((cv.a, i * 1.3))
    frames = []
    for f in range(FRAMES):
        out = np.zeros_like(layers[0][0])
        for a, phase in layers:
            s = outlined(flutter(a, f / FRAMES, 3.0, 4.2, phase, 0.7))
            m = s[..., 3] > 0
            out[m] = s[m]
        frames.append(out)
    return frames


# Le pied du mât est posé sur un pixel entier : la bannière est la même pour
# tous les étendards de même hauteur, à un décalage près.
FLAG_ANCHOR = (40, 250)


def flag(pal, burning, emblem):
    cv = tb.Canvas(120, 270, FLAG_ANCHOR)
    mb.banner_cloth(cv, 0, 0, mb.POLE, mb.PALETTES[pal], burning, emblem)
    return [outlined(flutter(cv.a, f / FRAMES, 4.0, 5.0)) for f in range(FRAMES)]


NOD_PAD = 5
NECK_ROWS = 26
NECK_FROM = 10              # le cou commence à cette ligne de la tête
LEFT = 12                  # colonnes ajoutées à gauche, pour l'encolure
STILL = 8                  # colonnes du cou, de la joue et de l'œil : elles ne bougent pas


def nod(rows, k):
    """Une pose : le chanfrein pivote autour de la joue, chaque colonne descend
    d'autant plus qu'elle est près des naseaux (k : pixels au bout du nez). Le
    cou s'allonge sous la tête, crinière à gauche, jusque derrière la porte du
    box (horse() coupe ce qui dépasse)."""
    w = max(len(r) for r in rows)
    out = [["."] * (LEFT + w) for _ in range(NOD_PAD + len(rows) + NECK_ROWS)]
    for n in range(len(rows) - NECK_FROM + NECK_ROWS):
        left = LEFT + round(2 - n * 0.42)
        right = LEFT + round(9 + n * 0.2)
        neck = "mmb" + "B" * (right - left - 4) + "bo"
        for i, ch in enumerate(neck):
            if left + i >= 0:
                out[NOD_PAD + NECK_FROM + n][left + i] = ch
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            down = round(k * max(0, i - STILL) / (w - 1 - STILL))
            if ch != "." and not (j >= NECK_FROM and i <= STILL):
                out[NOD_PAD + j + down][LEFT + i] = ch
    return ["".join(r) for r in out]


EAR_BACK = [".....................", "...oo................", "...oBBBo............."]
# la paupière : un trait à la place du bas de l'œil
BLINK = [r.replace("e", "o" if "e" in ms.HORSE[j - 1] else "B") for j, r in enumerate(ms.HORSE)]
FLICK = EAR_BACK + ms.HORSE[3:]
# repos, tête qui descend (deux crans), tête qui se lève, oreille couchée, yeux clos
HORSE_POSES = ((ms.HORSE, 0), (ms.HORSE, 2), (ms.HORSE, 4), (ms.HORSE, -2), (FLICK, 0), (BLINK, 0), (BLINK, 4))


def horse(coat, foot):
    """Les poses d'un cheval dont le cou passe la porte en `foot` (pixel du
    dessin de l'écurie)."""
    stable = np.array(Image.open(OUT / "stable.png").convert("RGBA"))
    dark = (stable == np.array(tb.INSIDE, np.uint8)).all(axis=2)
    x0, y0 = foot[0] - 30, foot[1] - 30
    opening = dark[y0:y0 + 80, x0:x0 + 60]
    neck_top = 30 - ms.HORSE_OY + len(ms.HORSE)
    frames = []
    for rows, k in HORSE_POSES:
        cv = tb.Canvas(60, 80, (30, 30))
        # la pose a NOD_PAD lignes de plus en haut
        ms.horse_head(cv, 0, 0, NOD_PAD / tb.PX_PER_M, coat, nod(rows, k), ms.HORSE_OX + LEFT)
        # le cou reste derrière la porte ; la tête, elle, passe devant
        hidden = ~opening
        hidden[:neck_top + NOD_PAD] = False
        low = ~opening & (np.arange(60)[None, :] < 30 - ms.HORSE_OX + STILL + 1)
        low[:neck_top] = False
        cv.a[hidden | low] = 0
        frames.append(cv.a)
    return frames


# Les articles de l'encyclopédie montrent les bâtiments au complet.
def article_images(corners):
    for name, parts in (("hospital", ("motion_sheets",)), ("barracks", ("motion_flag",)),
                        ("barracks_stone", ("motion_flag",)), ("enemy_barracks", ("motion_flag_enemy",)),
                        ("stable", ("motion_horse_bay", "motion_horse_white")),
                        ("stable_stone", ("motion_horse_bay", "motion_horse_white"))):
        im = Image.open(OUT / (name + ".png")).convert("RGBA")
        script = name.replace("enemy_", "").split("_")[0] + ".gd"
        for part in parts:
            strip = Image.open(OUT / (part + ".png")).convert("RGBA")
            n = len(HORSE_POSES) if "horse" in part else FRAMES
            im.alpha_composite(strip.crop((0, 0, strip.width // n, strip.height)), corners[script + " " + part])
        im.save(OUT / (name + "_article.png"))


def main():
    places = []

    def at(cv, point):
        return tuple(round(v) for v in cv.p(*point))
    for burning in (False, True):
        s = "_burning" if burning else ""
        places.append(("hospital.gd motion_sheets" + s, write_strip("motion_sheets" + s, sheets(burning), (0, 0))))
        for who, pal, emblem in (("", "bois", mb.SWORDS), ("_enemy", "ennemi", mb.SKULL)):
            rel = write_strip("motion_flag" + who + s, flag(pal, burning, emblem), FLAG_ANCHOR)
            foot = at(tb.Canvas(*mb.CANVAS, mb.ANCHOR), (*mb.BANNER, 0))
            places.append(("barracks.gd motion_flag" + who + s, (foot[0] + rel[0], foot[1] + rel[1])))
            if who:
                foot = at(tb.Canvas(*ms.CANVAS, ms.ANCHOR), (*ms.BANNER, 0))
                drop = round((mb.POLE - ms.POLE) * tb.PX_PER_M)
                places.append(("stable.gd motion_flag" + who + s, (foot[0] + rel[0], foot[1] + rel[1] + drop)))
    for name, coat, stall in zip(("bay", "white"), ms.COATS, ms.HORSE_STALLS):
        foot = at(tb.Canvas(*ms.CANVAS, ms.ANCHOR), ms.horse_foot(stall))
        rel = write_strip("motion_horse_" + name, horse(coat, foot), (30, 30))
        places.append(("stable.gd motion_horse_" + name, (foot[0] + rel[0], foot[1] + rel[1])))
    article_images(dict(places))
    for label, (x, y) in places:
        print("%s : Vector2(%d.0, %d.0)" % (label, x, y))
    if "--sheet" in sys.argv:
        ims = [Image.open(p).convert("RGBA") for p in sorted(OUT.glob("motion_*.png"))]
        out = Image.new("RGBA", (max(i.width for i in ims), sum(i.height + 8 for i in ims)), (206, 214, 180, 255))
        y = 0
        for im in ims:
            out.alpha_composite(im, (0, y))
            y += im.height + 8
        out.save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
