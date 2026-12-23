"""Le camp de Kevin sur l'îlot aux pierres (mode Histoire, quête 6), et la
vieille clé de la sorcière (quête 8).

    python3 -B tools/pixel-art/make_heron_camp.py [--sheet APERCU.png]

- la tente : deux pans de toile bleue et grise sur une faîtière, le héron
  blanc au-dessus de l'entrée ; quatre états, comme les bâtiments ;
- les blocs : des pierres taillées, longues comme un homme, toutes pareilles
  et numérotées, rangées sur des cales ;
- la maquette : une table, un petit mur de bois et, derrière, de toutes
  petites maisons ;
- la clé, pendue près de la porte de la sorcière : une barre droite, trois
  dents l'une au-dessus de l'autre, un anneau en haut. On y lit un E.

Dessinés à leur taille d'affichage (docs/12-direction-artistique.md) avec
twinbee_rustique.Scene. Écrit dans assets/shared/buildings/ (heron_tent*.png)
et assets/shared/resources/ (carved_blocks_<0 à 2>.png, dike_model.png). Affiche les
constantes à recopier dans scenes/entities/heron_tent.gd.
"""

import math
import pathlib
import random
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import make_herons as mh  # noqa: E402
import twinbee as tb  # noqa: E402
import twinbee_rustique as tr  # noqa: E402
from twinbee import COL  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/shared/buildings"
DECOR = ROOT / "assets/shared/resources"

CANVAS = (260, 260)
ANCHOR = (130, 170)
HALF = 3.0
# La toile : demi-largeur au sol, l'arrière et l'avant, le bas et la faîtière.
W, Y0, Y1 = 1.95, -2.1, 1.7
LOW, TOP = 0.35, 2.75

# Les chiffres peints sur les blocs, 3 × 5 pixels.
DIGITS = {
    "0": "777 7.7 7.7 7.7 777", "1": ".7. 77. .7. .7. 777", "2": "777 ..7 777 7.. 777", "3": "777 ..7 .77 ..7 777",
    "4": "7.7 7.7 777 ..7 ..7", "5": "777 7.. 777 ..7 777", "6": "777 7.. 777 7.7 777", "7": "777 ..7 ..7 .7. .7.",
    "8": "777 7.7 777 7.7 777", "9": "777 7.7 777 ..7 777"}


def canvas_motif(lit, holes=(), soot=()):
    """La toile en lés larges, bleus et gris ; brûlée, elle laisse voir
    l'intérieur."""
    def motif(a, b):
        lane = np.floor(a / 0.62) % 2 == 0
        u = (a / 0.62) % 1.0
        idx = np.full(len(a), lit)
        idx = np.where(b < 0.14, lit - 1, idx)
        out = tr.ramp_colors("eau", np.clip(idx - 1, 0, 4))
        grey = tr.ramp_colors("pierre", np.clip(idx, 0, 4))
        out[lane] = grey[lane]
        out[u < 0.07] = COL["eau"][0]
        return tr.apply_damage(out, a, b, holes, soot)
    return motif


def tent(state="intact"):
    rng = random.Random(4)
    sc = tr.Scene(*CANVAS, ANCHOR)
    pad = sc.pad(HALF, lit=2, seed=9)
    tb.cast_shadow(sc.cv, [(-W, Y0), (W, Y0), (W, Y1), (-W, Y1)], [(0, Y0, TOP), (0, Y1, TOP)], clip=pad, color=COL["sable"][1])
    holes, soot = [], []
    if state == "damaged":
        holes = [(1.2, 1.2, 0.35), (2.9, 1.9, 0.3)]
    elif state == "burning":
        holes = [(1.0, 1.3, 0.55), (2.8, 1.9, 0.5)]
        soot = [(a, b, r + 0.8) for a, b, r in holes]
    slope = math.hypot(W, TOP - LOW)
    # le pan caché, vu par les trous
    sc.face((0, Y0, LOW), (0, 1, 0), (0, 0, 1), [(0, 0), (Y1 - Y0, 0), (Y1 - Y0, TOP - LOW - 0.2), (0, TOP - LOW - 0.2)],
            tb.solid(tb.INSIDE))
    # l'avant : la toile, l'entrée sombre et un pan relevé
    def front(a, b):
        x = a - W
        out = tr.ramp_colors("eau", np.full(len(a), 3))
        edge = (TOP - 0.02) - np.abs(x) * (TOP - LOW) / W - b
        out[edge < 0.12] = COL["pierre"][3]
        door = np.abs(x + 0.05) < 0.62 * np.clip((1.75 - b) / 1.75, 0, 1)
        out[door] = tb.INSIDE
        flap = door & (x < -0.05 - 0.28 * np.clip((1.75 - b) / 1.75, 0, 1))
        out[flap] = COL["pierre"][4]
        return out
    sc.face((-W, Y1, 0), (1, 0, 0), (0, 0, 1), [(0, 0), (2 * W, 0), (2 * W, LOW), (W, TOP), (0, LOW)], front)
    # le côté à l'ombre : un petit mur, puis le pan de toit
    sc.face((W, Y1, 0), (0, -1, 0), (0, 0, 1), [(0, 0), (Y1 - Y0, 0), (Y1 - Y0, LOW), (0, LOW)], canvas_motif(1))
    B = (-W / slope, 0, (TOP - LOW) / slope)
    sc.face((W, Y1 + 0.12, LOW), (0, -1, 0), B, [(0, 0), (Y1 - Y0 + 0.12, 0), (Y1 - Y0 + 0.12, slope), (0, slope)],
            canvas_motif(2, holes, soot))
    # la faîtière et les piquets
    sc.cylinder((0, Y0 - 0.1, TOP), (0, Y1 + 0.35, TOP), 0.05, tr.wood_side(1, grain=False))
    for x, y in ((W + 0.55, Y1 - 0.3), (W + 0.55, Y0 + 0.5), (-W - 0.4, Y1 + 0.35)):
        sc.cylinder((x, y, 0), (x, y, 0.3), 0.05, tr.wood_side(0, grain=False))
    for (x0, y0, z0), (x1, y1, z1) in (((W, Y1 - 0.4, LOW), (W + 0.55, Y1 - 0.3, 0.25)), ((W, Y0 + 0.4, LOW), (W + 0.55, Y0 + 0.5, 0.25))):
        sc.cylinder((x0, y0, z0), (x1, y1, z1), 0.022, lambda t, ang, n, P: tr.ramp_colors("sable", np.full(len(t), 3)))
    if state == "burning":
        tb.soot(sc.cv, sc.z > 0.4, *sc.p(0.9, 0.2, 1.8), 50, rng, 0.4)
    sc.inner_outline()
    tb.outline(sc.cv)
    im = sc.image()
    if state != "burning":
        bird = mh.heron()
        x, y = sc.p(0, Y1, 2.1)
        im.alpha_composite(bird, (round(x) - bird.width // 2 - 1, round(y) - bird.height // 2 + 1))
    fire = [tuple(round(v) for v in sc.p(W - b * W / slope, Y1 + 0.12 - a, LOW + b * (TOP - LOW) / slope)) for a, b, _ in holes]
    return im, fire


def ruin():
    rng = random.Random(11)
    sc = tr.Scene(*CANVAS, ANCHOR)
    sc.pad(HALF, lit=2, seed=9)
    # la toile, tombée en tas, et les bois dessous
    for x, y, rx, ry, h, ramp in ((-0.5, 0.2, 1.5, 1.2, 0.35, "eau"), (0.7, -0.6, 1.2, 1.0, 0.42, "pierre"), (0.6, 0.9, 0.9, 0.7, 0.25, "eau")):
        sc.ellipsoid((x, y, 0.02), rx, ry, h, tr.ramp_shade(ramp, 0, rim=False), zmin=0.02)
    for x0, y0, x1, y1, z in ((-1.7, -0.9, 1.3, 0.8, 0.45), (-0.6, 1.5, 1.6, -1.0, 0.4)):
        sc.cylinder((x0, y0, z), (x1, y1, z * 0.6), 0.055, tr.wood_side(0), tr.log_end())
    tr.rubble(sc, -0.2, -0.3, 1.5, rng, [COL["eau"][0], COL["pierre"][2], tb.SOOT, COL["bois"][1]], density=16)
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc.image()


def number(im, x, y, text, color):
    for k, ch in enumerate(text):
        for dy, row in enumerate(DIGITS[ch].split()):
            for dx, c in enumerate(row):
                if c == "7":
                    im.putpixel((x + 4 * k + dx, y + dy), color)


def blocks(first):
    """Trois rangs de blocs taillés, tous pareils, sur des cales."""
    size, anchor = (210, 170), (105, 110)
    sc = tr.Scene(*size, anchor)
    long, deep, high = 1.8, 0.72, 0.62
    faces = []
    for x in (-1.5, 1.4):
        for y in (-1.6, 1.0):
            sc.wood_box(x - 0.12, x + 0.12, y, y + 0.9, 0, 0.12)
    order = 0
    for z, rows in ((0.12, 3), (0.12 + high, 2), (0.12 + 2 * high, 1)):
        for r in range(rows):
            y = -1.55 + r * (deep + 0.12) + (3 - rows) * 0.1
            for c in range(2 if rows > 1 else 1):
                x = -1.95 + c * (long + 0.12) + (0.9 if rows == 1 else 0.0)
                sc.box(x, x + long, y, y + deep, z, z + high, tb.speckle_motif(COL["pierre"][4], COL["pierre"][3], 0.1, order),
                       tb.speckle_motif(COL["pierre"][3], COL["pierre"][2], 0.08, order), COL["pierre"][1])
                order += 1
                faces.append((r == rows - 1, x + long / 2, y + deep, z + high / 2, first + order))
    sc.inner_outline()
    tb.outline(sc.cv)
    im = sc.image()
    for seen, x, y, z, n in faces:
        if seen:
            px, py = sc.p(x, y, z)
            number(im, round(px) - 4, round(py) - 2, str(n), COL["eau"][0])
    return im, anchor


def model():
    """La maquette : la mer, un mur de bois, onze petites maisons derrière."""
    size, anchor = (150, 130), (75, 86)
    sc = tr.Scene(*size, anchor)
    for x in (-1.3, 1.3):
        for y in (-0.9, 0.9):
            sc.wood_box(x - 0.08, x + 0.08, y - 0.08, y + 0.08, 0, 0.75, lit=1)
    sc.box(-1.5, 1.5, -1.1, 1.1, 0.75, 0.85, tb.solid(COL["feuille"][3]), COL["bois"][2], COL["bois"][1])
    sc.face((-1.5, 0.62, 0.86), (1, 0, 0), (0, 1, 0), [(0, 0), (3.0, 0), (3.0, 0.48), (0, 0.48)], tb.speckle_motif(COL["eau"][2], COL["eau"][4], 0.2, 3))
    sc.wood_box(-1.5, 1.5, 0.38, 0.6, 0.86, 1.22, lit=3)
    for k in range(9):
        x, y = -1.22 + (k % 5) * 0.58 + (0.28 if k > 4 else 0), -0.72 if k > 4 else -0.12
        sc.box(x - 0.14, x + 0.14, y - 0.14, y + 0.14, 0.86, 1.08, COL["rose"][2], COL["mur"][4], COL["mur"][2])
        sc.box(x - 0.17, x + 0.17, y - 0.08, y + 0.08, 1.08, 1.2, COL["rose"][2], COL["rose"][1], COL["rose"][0])
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc.image(), anchor


# La vieille clé (croquis du PO, 23/12) : une barre et trois pointes, celle du
# milieu plus courte, on y lit un E ; la barre finit en un manche plus épais.
KEY = [
    ".kkkkkkkkkk.",
    ".kYYYYYYYYyk",
    ".kYyyyykkkk.",
    ".kYyokk.....",
    ".kYyk.......",
    ".kYykkk.....",
    ".kYyyyyk....",
    ".kYyookk....",
    ".kYykk......",
    ".kYyk.......",
    ".kYyykk.....",
    ".kYyyyykkkk.",
    ".kYyyyyyyyok",
    "kkyookkkkkk.",
    "kYyyyok.....",
    "kYkkyok.....",
    "kYyyyok.....",
    "kYkkyok.....",
    "kYyyyok.....",
    "kyooook.....",
    ".kkkkk......",
]
KEY_COLORS = {"k": "#5a4250", "Y": "#f9d79a", "y": "#e0945c", "o": "#c4734f"}


def old_key():
    im = Image.new("RGBA", (len(KEY[0]), len(KEY)))
    for y, row in enumerate(KEY):
        for x, c in enumerate(row):
            if c != ".":
                im.putpixel((x, y), tb.hx(KEY_COLORS[c]))
    return im


def main():
    imgs, fires = {}, []
    for state in ("intact", "damaged", "burning"):
        imgs[state], fires = tent(state)
    imgs["ruin"] = ruin()
    for k, im in imgs.items():
        im.save(OUT / ("heron_tent%s.png" % ("" if k == "intact" else "_" + k)))
    stacks = [blocks(n) for n in (11, 34, 71)]
    stack, stack_at = stacks[0]
    table, table_at = model()
    for i, (im, _) in enumerate(stacks):
        im.save(DECOR / f"carved_blocks_{i}.png")
    table.save(DECOR / "dike_model.png")
    old_key().save(DECOR / "old_key.png")
    fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    for name, states in (("HIT_SPRITE", ("intact", "damaged", "burning")), ("HIT_RUIN", ("ruin",))):
        print("%s = [%s]" % (name, fmt(tb.simplify_hull(tb.opaque_hull([imgs[s] for s in states], 1.0, ANCHOR, CANVAS), 10))))
    print("FIRE_SPOTS = [%s]" % ", ".join("Vector2(%d.0, %d.0)" % q for q in fires))
    print("blocs", stack.size, stack_at, "maquette", table.size, table_at)
    if "--sheet" in sys.argv:
        tb.sheet([*imgs.values(), stack, table], ["intacte", "endommagée", "en feu", "ruine", "blocs", "maquette"]).save(
            sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
