"""La palissade du camp ennemi (#80) au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_palisade_v2.py [--sheet APERCU.png]

Des pieux de bois ronds (rampe bois), au bout arrondi, serrés et liés par
deux cordes, posés un par tuile en anneau autour du camp. Pas de noir : le
bois va vers le prune ; l'ombre au sol est un voile prune léger.

Une case par tuile (emprise d'une tuile, montrée à l'échelle 1) : toile de
CELL × CELL pixels, centre de la tuile en ANCHOR. Chaque case se dessine vers
ses voisins de palissade : du centre de la tuile jusqu'au milieu de chaque
côté qui touche un voisin (1,5 m), si bien que deux cases voisines se
rejoignent sur le même pieu de bord (dessiné à l'identique des deux côtés).
16 dessins, un par combinaison de voisins (bit 1 : voisin en x + 1, 2 :
x − 1, 4 : y + 1, 8 : y − 1 ; aucun voisin : un bout de mur selon x),
rangés en planche de 4 × 4 cases (la case du masque m en colonne m % 4,
ligne m / 4), comme le découpe scenes/entities/palisade.gd.

Écrit dans assets/ (rangement : resources/dessins.cfg) : palisade.png, palisade_damaged.png
(pieux arrachés, cassés ou penchés ; sert aussi en feu, le jeu ajoute les
flammes) et palisade_ruin.png (souches et pieux couchés). Un fanion rouille
(le rouge des pillards, adouci) flotte aux angles de l'anneau. La palissade du
village (#193) est la même, au fanion bleu : palisade_own.png (abîmée ou en
ruine, elle n'a plus de fanion). palisade_gate.png est sa porte, rangée comme
celle de la digue : 2 colonnes (selon x, selon y) × 4 rangées (fermée,
ouverte, fermée abîmée, ouverte abîmée). Affiche les
constantes à recopier dans palisade.gd (zones de clic, point du feu).
"""

import art_paths
import math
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
DIRS = {1: (1.5, 0.0), 2: (-1.5, 0.0), 4: (0.0, 1.5), 8: (0.0, -1.5)}
N_SEG = 5                  # intervalles entre le centre et le bord
R_STAKE = 0.15
H_STAKE = 2.3
ROPES = (0.75, 1.75)       # hauteurs des liens
SHADOW = (120, 84, 118, 70)


def stakes(mask):
    """Les pieux d'une case : (x, y, rang le long du bras, numéro du bras)."""
    arms = [d for d in (1, 2, 4, 8) if mask & d] or [1, 2]
    out = {(0.0, 0.0): (0.0, 0.0, 0, 0)}
    for d in arms:
        dx, dy = DIRS[d]
        for k in range(1, N_SEG + 1):
            t = k / N_SEG
            out[(round(dx * t, 3), round(dy * t, 3))] = (dx * t, dy * t, k, d)
    return list(out.values())


def height(k, d):
    """Hauteur d'un pieu : le centre et le pieu de bord sont fixes (les deux
    cases voisines les dessinent pareils), les autres varient un peu."""
    if k == 0:
        return H_STAKE + 0.05
    if k == N_SEG:
        return H_STAKE - 0.04
    return H_STAKE + 0.12 * math.sin(k * 2.3 + d * 0.9)


def stake(sc, x, y, h, lean=(0.0, 0.0), broken=False):
    top = (x + lean[0] * h, y + lean[1] * h, h)
    rings = [z / h for z in ROPES if z < h - 0.1]
    sc.cylinder((x, y, 0), top, R_STAKE, tr.wood_side(1, rings=rings),
                tr.log_end() if broken else None, caps=(False, broken))
    oid = sc._next - 1
    if not broken:
        sc.ellipsoid(top, R_STAKE, R_STAKE, R_STAKE * 1.1,
                     lambda n, P: tr.ramp_colors("bois", np.clip(tr.band(n, 1), 0, 4)), oid=oid, zmin=h)
    else:
        # éclats : quelques pixels clairs au-dessus de la cassure
        px, py = sc.p(*top)
        for dx, dy in ((-2, -2), (0, -3), (2, -1)):
            sc.cv.put(round(px) + dx, round(py) + dy, COL["automne"][4])


def fallen(sc, x, y, ang, length, z=0.0):
    x1, y1 = x + math.cos(ang) * length, y + math.sin(ang) * length
    sc.cylinder((x, y, z + R_STAKE), (x1, y1, z + R_STAKE), R_STAKE * 0.95, tr.wood_side(0), tr.log_end(), caps=(True, True))


def pennant(sc, h, ramp="automne"):
    """Le fanion des angles, au-dessus du pieu du centre."""
    px, py = sc.p(0, 0, h + R_STAKE)
    x, y = round(px), round(py)
    for k in range(1, 18):
        sc.cv.put(x, y - k, COL["bois"][1])
    top = y - 17
    for j in range(14):
        wave = round(1.2 * math.sin(j / 2.5))
        hh = max(1, round(9 * (1 - j / 15)))
        for i in range(hh):
            c = COL[ramp][2] if i < 2 else (COL[ramp][0] if i >= hh - 2 else COL[ramp][1])
            sc.cv.put(x + 1 + j, top + 1 + i + wave - (hh // 2) + 4, c)


def cell(mask, state, rng, ramp="automne"):
    sc = tr.Scene(CELL, CELL, ANCHOR)
    pts = stakes(mask)
    shadow = []
    if state == "ruin":
        for x, y, k, d in pts:
            if k in (0, N_SEG) or rng.random() < 0.7:
                stake(sc, x, y, rng.uniform(0.25, 0.7), broken=True)
                shadow.append((x, y, 0.5))
        arms = [d for d in (1, 2, 4, 8) if mask & d] or [1, 2]
        for d in arms[:2]:
            dx, dy = DIRS[d]
            ang = math.atan2(dy, dx) + rng.uniform(0.5, 1.2) * rng.choice((-1, 1))
            fallen(sc, dx * 0.3, dy * 0.3, ang, rng.uniform(1.2, 1.8))
    else:
        for x, y, k, d in pts:
            h = height(k, d)
            lean, broken = (0.0, 0.0), False
            if state == "damaged" and 0 < k < N_SEG:
                r = rng.random()
                if r < 0.25:
                    continue                       # arraché
                if r < 0.5:
                    h, broken = rng.uniform(0.7, 1.4), True
                elif r < 0.65:
                    s = rng.choice((-0.16, 0.16))
                    lean = (s, -s) if d in (1, 2) else (s, s)
            stake(sc, x, y, h, lean, broken)
            shadow.append((x, y, h))
        if state == "damaged":
            arms = [d for d in (1, 2, 4, 8) if mask & d] or [1, 2]
            dx, dy = DIRS[arms[0]]
            fallen(sc, dx * 0.5 + 0.3, dy * 0.5 + 0.3, math.atan2(dy, dx) + 0.9, 1.3)
    corner = bool(mask & 3) and bool(mask & 12)
    if corner and state == "intact":
        pennant(sc, height(0, 0), ramp)
    sc.inner_outline()
    tb.outline(sc.cv)
    return ground_shadow(sc, shadow)


def ground_shadow(sc, shadow):
    """L'ombre au sol, vers la droite, seulement sur le vide."""
    a = sc.cv.a
    for x, y, h in shadow:
        for i in range(10):
            t = i / 9
            sx, sy = sc.p(x + 0.35 * h * t * 0.9, y - 0.15 * h * t * 0.9, 0)
            for dx in range(-4, 5):
                for dy in range(-2, 3):
                    X, Y = round(sx) + dx, round(sy) + dy
                    if 0 <= X < CELL and 0 <= Y < CELL and a[Y, X, 3] == 0 and dx * dx / 16 + dy * dy / 4 <= 1:
                        a[Y, X] = SHADOW
    return sc.image()


def gate(axis, state, opened):
    """La porte : deux grands pieux sous une traverse, deux battants de
    planches entre eux ; ouverts, ils se rabattent vers l'avant."""
    sc = tr.Scene(CELL, CELL, ANCHOR)
    shadow = []
    damaged = state == "damaged"

    def at(a, b):
        """a : le long du mur ; b : en travers."""
        return (a, b) if axis == 0 else (b, a)

    def boards(a0, a1, b0, b1, z0, z1):
        x0, y0 = at(a0, b0)
        x1, y1 = at(a1, b1)
        sc.wood_box(x0, x1, y0, y1, z0, z1)

    for a in (-1.5, -1.24, 1.24, 1.5):
        k = N_SEG if abs(a) == 1.5 else 4
        x, y = at(a, 0.0)
        h = height(k, 1) * (0.55 if damaged and a == -1.24 else 1.0)
        stake(sc, x, y, h, broken=damaged and a == -1.24)
        shadow.append((x, y, h))
    for a in (-0.98, 0.98):
        x, y = at(a, 0.0)
        sc.cylinder((x, y, 0), (x, y, 2.75), 0.19, tr.wood_side(1, rings=[0.3, 0.7]), tr.log_end(), caps=(False, True))
        shadow.append((x, y, 2.75))
    left, right = 1.75, 1.75 * (0.6 if damaged else 1.0)
    if opened:
        for a0, a1, h in ((-0.84, -0.72, left), (0.72, 0.84, right)):
            boards(a0, a1, 0.12, 0.92, 0.0, h)
    else:
        for a0, a1, h in ((-0.8, -0.42, left), (-0.4, -0.02, left), (0.02, 0.4, right), (0.42, 0.8, right)):
            boards(a0, a1, -0.08, 0.08, 0.0, h)
        boards(-0.8, 0.8, 0.08, 0.17, 0.35, 0.52)
        if not damaged:
            boards(-0.8, 0.8, 0.08, 0.17, 1.2, 1.37)
    x0, y0 = at(-1.2, 0.0)
    x1, y1 = at(1.2, 0.0)
    drop = 0.35 if damaged else 0.0
    sc.cylinder((x0, y0, 2.45), (x1, y1, 2.45 - drop), 0.14, tr.wood_side(1), tr.log_end(), caps=(True, True))
    sc.inner_outline()
    tb.outline(sc.cv)
    return ground_shadow(sc, shadow)


def gate_sheet():
    sheet = Image.new("RGBA", (CELL * 2, CELL * 4), (0, 0, 0, 0))
    for row, (state, opened) in enumerate((("intact", False), ("intact", True), ("damaged", False), ("damaged", True))):
        for axis in (0, 1):
            sheet.alpha_composite(gate(axis, state, opened), (axis * CELL, row * CELL))
    return sheet


def own_sheet():
    """La palissade du village : le même bois, le fanion bleu."""
    sheet = Image.new("RGBA", (CELL * 4, CELL * 4), (0, 0, 0, 0))
    for mask in range(16):
        im = cell(mask, "intact", random.Random(800 + mask * 7 + len("intact")), "eau")
        sheet.alpha_composite(im, ((mask % 4) * CELL, (mask // 4) * CELL))
    return sheet


def article(own, gates):
    """L'illustration de l'encyclopédie : un angle, et la porte ouverte."""
    def case(m):
        return own.crop(((m % 4) * CELL, (m // 4) * CELL, (m % 4 + 1) * CELL, (m // 4 + 1) * CELL))

    items = [(0, 0, case(5)), (1, 0, case(3)), (2, 0, gates.crop((0, CELL, CELL, 2 * CELL))), (3, 0, case(2)),
             (0, 1, case(12)), (0, 2, case(8))]
    img = Image.new("RGBA", (560, 400), (0, 0, 0, 0))
    for i, j, im in sorted(items, key=lambda q: (q[0] + q[1], q[0])):
        img.alpha_composite(im, (220 + (i - j) * 64 - ANCHOR[0], 130 + (i + j) * 32 - ANCHOR[1]))
    return img.crop(img.getbbox())


def sheets():
    out = {}
    for state in ("intact", "damaged", "ruin"):
        sheet = Image.new("RGBA", (CELL * 4, CELL * 4), (0, 0, 0, 0))
        cells = []
        for mask in range(16):
            rng = random.Random(800 + mask * 7 + len(state))
            im = cell(mask, state, rng)
            cells.append(im)
            sheet.alpha_composite(im, ((mask % 4) * CELL, (mask // 4) * CELL))
        out[state] = (sheet, cells)
    return out


def ring_preview(drawn):
    """Un petit anneau de palissade assemblé, pour vérifier les raccords."""
    ring = set()
    for i in range(-3, 4):
        for j in range(-3, 4):
            if max(abs(i), abs(j)) == 3 and not (i == 0 and j == 3):
                ring.add((i, j))
    W, H = 1000, 640
    img = Image.new("RGBA", (W, H), (206, 214, 180, 255))
    for (i, j) in sorted(ring, key=lambda q: (q[0] + q[1], q[0])):
        m = 0
        for bit, (di, dj) in ((1, (1, 0)), (2, (-1, 0)), (4, (0, 1)), (8, (0, -1))):
            if (i + di, j + dj) in ring:
                m |= bit
        state = "damaged" if (i, j) in ((3, 1), (3, 2)) else ("ruin" if (i, j) == (-3, 0) else "intact")
        im = drawn[state][1][m]
        cx = W // 2 + (i - j) * 64
        cy = H // 2 - 40 + (i + j) * 32
        img.alpha_composite(im, (cx - ANCHOR[0], cy - ANCHOR[1]))
    return img


def main():
    drawn = sheets()
    names = {"intact": "palisade.png", "damaged": "palisade_damaged.png", "ruin": "palisade_ruin.png"}
    for k, n in names.items():
        drawn[k][0].save(OUT / n)
    own, gates = own_sheet(), gate_sheet()
    own.save(OUT / "palisade_own.png")
    gates.save(OUT / "palisade_gate.png")
    article(own, gates).save(OUT / "palisade_article.png")
    # zone de clic : les pixels opaques de toutes les cases, et toute la tuile
    tile = [(-64.0, 0.0), (0.0, -32.0), (64.0, 0.0), (0.0, 32.0)]
    hit = tb.simplify_hull(tb.hull(tb.opaque_hull(drawn["intact"][1] + drawn["damaged"][1], 1.0, ANCHOR, (CELL, CELL)) + tile), 8)
    hit_ruin = tb.simplify_hull(tb.hull(tb.opaque_hull(drawn["ruin"][1], 1.0, ANCHOR, (CELL, CELL)) + tile), 8)
    fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    print("CELL = Vector2(%d, %d), ANCHOR = Vector2%s" % (CELL, CELL, ANCHOR))
    print("HIT_SPRITE = [%s]" % fmt(hit))
    print("HIT_RUIN = [%s]" % fmt(hit_ruin))
    sc = tr.Scene(CELL, CELL, ANCHOR)
    print("FIRE_SPOTS = [Vector2(%d.0, %d.0)]" % tuple(round(v) for v in sc.p(0, 0, 1.5)))
    if "--sheet" in sys.argv:
        path = sys.argv[sys.argv.index("--sheet") + 1]
        planche = tb.sheet([drawn[k][0] for k in ("intact", "damaged", "ruin")], ["intacte", "endommagée", "ruine"])
        ring = ring_preview(drawn)
        W = max(planche.width, ring.width)
        out = Image.new("RGBA", (W, planche.height + ring.height), (206, 214, 180, 255))
        out.alpha_composite(planche, (0, 0))
        out.alpha_composite(ring, (0, planche.height))
        out.save(path)


if __name__ == "__main__":
    main()
