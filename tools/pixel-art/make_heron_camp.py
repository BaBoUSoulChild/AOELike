"""Le camp de Kevin sur l'îlot aux pierres (mode Histoire, quête 6).

    python3 -B tools/pixel-art/make_heron_camp.py [--sheet APERCU.png]

- la tente : deux pans de toile bleue et grise sur une faîtière, le héron
  blanc au-dessus de l'entrée ; quatre états, comme les bâtiments ;
- les blocs : des pierres taillées, longues comme un homme, toutes pareilles
  et numérotées, rangées sur des cales ;
- la maquette : une table, un petit mur de bois et, derrière, de toutes
  petites maisons ;
- la forge de campagne, sur le second îlot (quête 9) : un foyer de pierres,
  son soufflet, une enclume sur son billot ;
- la caisse : six lames du ciel, bleues, sur de la paille.

Dessinés à leur taille d'affichage (docs/12-direction-artistique.md) avec
twinbee_rustique.Scene. Écrit dans assets/ (rangement : resources/dessins.cfg) (heron_tent*.png)
et assets/shared/resources/ (carved_blocks_<0 à 2>.png, dike_model.png,
field_forge.png, blade_chest.png). Affiche les
constantes à recopier dans scenes/entities/heron_tent.gd.
"""

import art_paths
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
OUT = art_paths.BUILDINGS
DECOR = art_paths.RESOURCES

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


def field_forge():
    size, anchor = (150, 130), (70, 100)
    sc = tr.Scene(*size, anchor)
    rng = random.Random(5)
    # le foyer : un anneau de pierres, des braises
    for k in range(9):
        a = k / 9 * math.tau
        sc.ellipsoid((-0.55 + 0.62 * math.cos(a), -0.35 + 0.62 * math.sin(a), 0.16), 0.24, 0.22, 0.24, tr.ramp_shade("pierre", rng.choice((0, 1)), rim=False), zmin=0.0)
    sc.ellipsoid((-0.55, -0.35, 0.12), 0.46, 0.46, 0.2, lambda *n: tr.ramp_colors("automne", np.full(len(n[0]), 1)), zmin=0.02)
    for k in range(7):
        a = k * 2.4
        r = 0.09 * k ** 0.6
        sc.ellipsoid((-0.55 + r * 2 * math.cos(a), -0.35 + r * 2 * math.sin(a), 0.3), 0.1, 0.1, 0.08, lambda *n, i=k: tr.ramp_colors("sable", np.full(len(n[0]), 2 + i % 3)), zmin=0.0)
    # le soufflet de Kevin : court, rapiécé, une honte
    sc.wood_box(-1.5, -1.42, -0.62, -0.1, 0.0, 0.5)
    sc.box(-1.95, -1.3, -0.62, -0.1, 0.32, 0.4, COL["bois"][3], COL["bois"][2], COL["bois"][1])
    sc.box(-1.85, -1.35, -0.56, -0.16, 0.4, 0.58, COL["automne"][1], COL["automne"][1], COL["automne"][0])
    sc.box(-1.95, -1.3, -0.62, -0.1, 0.58, 0.66, COL["bois"][4], COL["bois"][2], COL["bois"][1])
    # l'enclume sur son billot
    sc.cylinder((0.75, 0.55, 0.0), (0.75, 0.55, 0.42), 0.3, tr.wood_side(1), tr.log_end())
    iron = COL["pierre"]
    sc.box(0.58, 0.92, 0.42, 0.68, 0.42, 0.56, iron[1], iron[1], iron[0])
    sc.box(0.4, 1.12, 0.38, 0.72, 0.56, 0.74, iron[3], iron[1], iron[0])
    sc.box(1.12, 1.34, 0.47, 0.63, 0.62, 0.74, iron[3], iron[1], iron[0])
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc.image(), anchor


def blade_chest():
    size, anchor = (90, 72), (45, 52)
    sc = tr.Scene(*size, anchor)
    sc.box(-0.72, 0.72, -0.36, 0.36, 0.0, 0.42, COL["sable"][3], COL["bois"][2], COL["bois"][1])
    for x0, x1, y0, y1 in ((-0.76, 0.76, 0.32, 0.4), (-0.76, 0.76, -0.4, -0.32), (-0.76, -0.68, -0.4, 0.4), (0.68, 0.76, -0.4, 0.4)):
        sc.wood_box(x0, x1, y0, y1, 0.0, 0.5, lit=2)
    for k in range(6):
        y = -0.26 + k * 0.105
        sc.box(-0.55 + 0.05 * (k % 2), 0.36, y - 0.022, y + 0.022, 0.43, 0.49, COL["eau"][4], COL["eau"][3], COL["eau"][2])
        sc.box(0.36, 0.42, y - 0.045, y + 0.045, 0.43, 0.52, COL["automne"][3], COL["automne"][2], COL["automne"][1])
        sc.box(0.42, 0.6, y - 0.02, y + 0.02, 0.43, 0.49, COL["bois"][1], COL["bois"][1], COL["bois"][0])
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc.image(), anchor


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
    hearth, _ = field_forge()
    hearth.save(DECOR / "field_forge.png")
    chest, _ = blade_chest()
    chest.save(DECOR / "blade_chest.png")
    fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    for name, states in (("HIT_SPRITE", ("intact", "damaged", "burning")), ("HIT_RUIN", ("ruin",))):
        print("%s = [%s]" % (name, fmt(tb.simplify_hull(tb.opaque_hull([imgs[s] for s in states], 1.0, ANCHOR, CANVAS), 10))))
    print("FIRE_SPOTS = [%s]" % ", ".join("Vector2(%d.0, %d.0)" % q for q in fires))
    print("blocs", stack.size, stack_at, "maquette", table.size, table_at)
    if "--sheet" in sys.argv:
        tb.sheet([*imgs.values(), stack, table, hearth, chest], ["intacte", "endommagée", "en feu", "ruine", "blocs", "maquette", "forge de campagne", "caisse"]).save(
            sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
