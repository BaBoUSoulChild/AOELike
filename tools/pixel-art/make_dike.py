"""La digue (#76) au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_dike.py [--sheet APERCU.png]

Un muret de gros blocs de pierre (rampe pierre), posé un par tuile le long de
la côte pour arrêter le tsunami. Pas de noir : la pierre va vers le prune ;
pas d'ombre portée (le muret est bas).

Comme la palissade (make_palisade_v2.py) : une case par tuile, toile de
CELL × CELL pixels, centre de la tuile en ANCHOR. Chaque case se dessine vers
ses voisins de digue, du centre de la tuile jusqu'au milieu de chaque côté
qui touche un voisin (1,5 m) : deux cases voisines se rejoignent. 16 dessins,
un par combinaison de voisins (bit 1 : voisin en x + 1, 2 : x − 1, 4 :
y + 1, 8 : y − 1 ; aucun voisin : un bout de muret selon x), en planche de
4 × 4 cases, comme le découpe scenes/entities/dike.gd.

Écrit dans assets/ (rangement : resources/dessins.cfg) : dike.png, dike_damaged.png (blocs
tombés, brèches ; sert aussi en feu) et dike_ruin.png (un talus de blocs
éboulés) ; et dike_gate.png, la porte (scenes/entities/dike_gate.gd). Affiche les constantes à recopier dans dike.gd (zones de clic).
"""

import art_paths
import pathlib
import random
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
import twinbee_rustique as tr  # noqa: E402
from twinbee import COL  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

CELL = 160
ANCHOR = (80, 116)
HALF_W = 0.75              # demi-largeur du muret (m)
HEIGHT = 1.2               # hauteur (m)
ROW = 0.4                  # hauteur d'une rangée de blocs
BLOCK = 0.6                # longueur d'un bloc
P = COL["pierre"]


def stones(lit, seed):
    """Le motif d'une face : des blocs en quinconce, joints plus sombres,
    quelques blocs plus clairs ou plus sombres (aplats francs)."""
    def m(a, b):
        a = np.asarray(a, float)
        b = np.asarray(b, float)
        row = np.floor(b / ROW).astype(int)
        u = a + (row % 2) * BLOCK * 0.5
        col = np.floor(u / BLOCK).astype(int)
        joint = ((b % ROW) < 0.05) | ((u % BLOCK) < 0.05)
        h = (col * 73 + row * 151 + seed * 37) % 7
        base = np.where(h == 0, max(0, lit - 1), np.where(h == 1, min(4, lit + 1), lit))
        idx = np.where(joint, np.maximum(0, base - 2), base)
        ramp = np.array([list(c) for c in P], np.uint8)
        return ramp[idx]
    return m


def top_motif():
    def m(a, b):
        a = np.asarray(a, float)
        b = np.asarray(b, float)
        joint = ((a % BLOCK) < 0.05) | ((b % (HALF_W * 2 / 2)) < 0.04)
        ramp = np.array([list(c) for c in P], np.uint8)
        return ramp[np.where(joint, 2, 4)]
    return m


def segment(sc, x0, x1, y0, y1, z1, seed):
    sc.box(x0, x1, y0, y1, 0.0, z1, top_motif(), stones(3, seed), stones(1, seed + 1))


def arms_of(mask):
    return [d for d in (1, 2, 4, 8) if mask & d] or [1, 2]


def boxes(mask):
    """Les boîtes du muret : le bloc du centre et un bras par voisin."""
    out = [(-HALF_W, HALF_W, -HALF_W, HALF_W)]
    for d in arms_of(mask):
        if d == 1:
            out.append((0.0, 1.5, -HALF_W, HALF_W))
        elif d == 2:
            out.append((-1.5, 0.0, -HALF_W, HALF_W))
        elif d == 4:
            out.append((-HALF_W, HALF_W, 0.0, 1.5))
        else:
            out.append((-HALF_W, HALF_W, -1.5, 0.0))
    return out


def cell(mask, state, rng):
    sc = tr.Scene(CELL, CELL, ANCHOR)
    if state == "ruin":
        for x0, x1, y0, y1 in boxes(mask):
            cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
            r = max(x1 - x0, y1 - y0) / 2
            tr.rubble(sc, cx, cy, min(0.9, r), rng, [P[1], P[2], P[3]], density=40)
    else:
        for k, (x0, x1, y0, y1) in enumerate(boxes(mask)):
            if state == "damaged" and k > 0:
                # une brèche : le bras s'arrête plus bas, des blocs tombés devant
                cut = rng.uniform(0.45, 0.75)
                segment(sc, x0, x1, y0, y1, HEIGHT * cut, k)
                tr.rubble(sc, (x0 + x1) / 2 + 0.4, (y0 + y1) / 2 + 0.4, 0.45, rng, [P[1], P[2]], density=40)
            else:
                segment(sc, x0, x1, y0, y1, HEIGHT, k)
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc.image()


def gate(axis, state, opened):
    """La porte : deux piles de pierre aux bouts du tronçon, deux battants de
    bois entre elles ; ouverts, ils se rabattent contre les piles."""
    sc = tr.Scene(CELL, CELL, ANCHOR)
    leaf = 1.05 * (0.8 if state == "damaged" else 1.0)

    def put(fn, a0, a1, b0, b1, z0, z1, *rest):
        """a : le long de la digue ; b : en travers."""
        if axis == 0:
            fn(a0, a1, b0, b1, z0, z1, *rest)
        else:
            fn(b0, b1, a0, a1, z0, z1, *rest)

    for k, (a0, a1) in enumerate(((-1.5, -0.95), (0.95, 1.5))):
        top = HEIGHT + (0.2 if state == "intact" or k else -0.25)
        put(sc.box, a0, a1, -HALF_W, HALF_W, 0.0, top, top_motif(), stones(3, k), stones(1, k + 1))
    if opened:
        put(sc.wood_box, -0.95, -0.81, HALF_W, HALF_W + 0.85, 0.0, leaf)
        put(sc.wood_box, 0.81, 0.95, HALF_W, HALF_W + 0.85, 0.0, leaf)
    else:
        put(sc.wood_box, -0.95, -0.02, -0.1, 0.1, 0.0, leaf)
        put(sc.wood_box, 0.02, 0.95, -0.1, 0.1, 0.0, HEIGHT - 0.15)
        put(sc.wood_box, -0.95, 0.95, 0.1, 0.2, 0.45, 0.62)
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc.image()


def gate_sheet():
    """2 × 4 cases, comme les lit dike_gate.gd."""
    sheet = Image.new("RGBA", (CELL * 2, CELL * 4), (0, 0, 0, 0))
    for row, (state, opened) in enumerate((("intact", False), ("intact", True), ("damaged", False), ("damaged", True))):
        for axis in (0, 1):
            sheet.alpha_composite(gate(axis, state, opened), (axis * CELL, row * CELL))
    return sheet


def sheets():
    out = {}
    for state in ("intact", "damaged", "ruin"):
        sheet = Image.new("RGBA", (CELL * 4, CELL * 4), (0, 0, 0, 0))
        cells = []
        for mask in range(16):
            rng = random.Random(900 + mask * 7 + len(state))
            im = cell(mask, state, rng)
            cells.append(im)
            sheet.alpha_composite(im, ((mask % 4) * CELL, (mask // 4) * CELL))
        out[state] = (sheet, cells)
    return out


def line_preview(drawn):
    """Une digue qui tourne, pour vérifier les raccords."""
    line = [(i, 0) for i in range(-3, 2)] + [(1, j) for j in range(1, 4)]
    W, H = 900, 520
    img = Image.new("RGBA", (W, H), (206, 214, 180, 255))
    cells = set(line)
    for (i, j) in sorted(cells, key=lambda q: (q[0] + q[1], q[0])):
        m = 0
        for bit, (di, dj) in ((1, (1, 0)), (2, (-1, 0)), (4, (0, 1)), (8, (0, -1))):
            if (i + di, j + dj) in cells:
                m |= bit
        state = "damaged" if (i, j) == (-1, 0) else ("ruin" if (i, j) == (1, 3) else "intact")
        im = drawn[state][1][m]
        cx = W // 2 + (i - j) * 64
        cy = H // 2 - 60 + (i + j) * 32
        img.alpha_composite(im, (cx - ANCHOR[0], cy - ANCHOR[1]))
    return img


def main():
    drawn = sheets()
    names = {"intact": "dike.png", "damaged": "dike_damaged.png", "ruin": "dike_ruin.png"}
    for k, n in names.items():
        drawn[k][0].save(OUT / n)
    gate_sheet().save(OUT / "dike_gate.png")
    tile = [(-64.0, 0.0), (0.0, -32.0), (64.0, 0.0), (0.0, 32.0)]
    hit = tb.simplify_hull(tb.hull(tb.opaque_hull(drawn["intact"][1] + drawn["damaged"][1], 1.0, ANCHOR, (CELL, CELL)) + tile), 8)
    hit_ruin = tb.simplify_hull(tb.hull(tb.opaque_hull(drawn["ruin"][1], 1.0, ANCHOR, (CELL, CELL)) + tile), 8)
    fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    print("HIT_SPRITE = [%s]" % fmt(hit))
    print("HIT_RUIN = [%s]" % fmt(hit_ruin))
    sc = tr.Scene(CELL, CELL, ANCHOR)
    print("FIRE_SPOTS = [Vector2(%d.0, %d.0)]" % tuple(round(v) for v in sc.p(0, 0, 0.8)))
    if "--sheet" in sys.argv:
        path = sys.argv[sys.argv.index("--sheet") + 1]
        planche = tb.sheet([drawn[k][0] for k in ("intact", "damaged", "ruin")], ["intacte", "endommagée", "ruine"])
        prev = line_preview(drawn)
        W = max(planche.width, prev.width)
        out = Image.new("RGBA", (W, planche.height + prev.height), (206, 214, 180, 255))
        out.alpha_composite(planche, (0, 0))
        out.alpha_composite(prev, (0, planche.height))
        out.save(path)


if __name__ == "__main__":
    main()
