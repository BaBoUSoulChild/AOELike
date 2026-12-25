"""La forge (#86) au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_forge_v2.py [--sheet APERCU.png]

Un atelier trapu de pierre et de bois sous un toit de tuiles rousses, avec
une grosse cheminée de pierre d'où sort la lueur du foyer. La façade est
ouverte sur la droite : on voit le foyer rougeoyer. Devant : l'enclume sur
son billot, un baquet d'eau, un râtelier d'épées et un tas de lingots de
métal céleste, bleu glacier, qui brillent (pas d'anachronisme : tout est
médiéval). Pas de noir : les ombres vont vers le prune.

Dessiné à sa taille d'affichage (docs/12-direction-artistique.md) : emprise
de 3 × 3 tuiles (9 m), 30 pixels par mètre en hauteur, montré à l'échelle 1.
Toile CANVAS, centre de l'emprise en ANCHOR.

Écrit dans assets/ (rangement : resources/dessins.cfg) : forge.png, _damaged, _burning (le jeu
ajoute les flammes) et _ruin. Affiche les constantes à recopier dans
scenes/entities/forge.gd (zones de clic, points du feu).
"""

import art_paths
import math
import pathlib
import random
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
import twinbee_rustique as tr  # noqa: E402
from twinbee import COL  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

CANVAS = (440, 400)
ANCHOR = (220, 270)
HALF = 4.5
X0, X1, Y0, Y1 = -3.8, 1.4, -3.8, -0.6      # l'atelier
PLINTH = 0.9
EAVE_Z = 2.9
OVER = 0.4
YM = (Y0 + Y1) / 2
RUN = Y1 + OVER - YM
RIDGE_Z = EAVE_Z + RUN * 0.9
WALL_Z = EAVE_Z + OVER * (RIDGE_Z - EAVE_Z) / RUN - 0.1
CH = (-2.6, -2.9)          # la cheminée
GLOW = (0xF6, 0xB0, 0x5C, 255)
GLOW2 = (0xFB, 0xE0, 0x9A, 255)
METAL = [tb.hx(c) for c in ("#5f86b8", "#86b4dc", "#b4dcf2", "#e0f4fc")]


def roof_z(y):
    return RIDGE_Z - abs(y - YM) * (RIDGE_Z - EAVE_Z) / RUN


def facade(sc, state, side):
    lit = side == "left"
    oid = sc.new_id()
    if side == "left":
        orig, A, length = (X0, Y1, 0), (1, 0, 0), X1 - X0
        corners = [(0, 0), (length, 0), (length, WALL_Z), (0, WALL_Z)]
    else:
        orig, A, length = (X1, Y1, 0), (0, -1, 0), Y1 - Y0
        corners = [(0, 0), (length, 0), (length, WALL_Z), (length / 2, RIDGE_Z - 0.2), (0, WALL_Z)]
    sc.face(orig, A, (0, 0, 1), [(0, 0), (length, 0), (length, PLINTH), (0, PLINTH)],
            tb.stone_motif("pierre", 2 if lit else 1, h=0.45, w=0.7), oid)
    up = [(a, max(b, PLINTH)) for a, b in corners]
    m = sc.face(orig, A, (0, 0, 1), up, tb.planks_motif("bois", 3 if lit else 1, 0.34), oid)
    cv = sc.cv
    if lit:
        # la grande baie ouverte sur le foyer
        a0, a1 = 2.4, 4.6
        def opening(a, b):
            out = np.zeros((len(a), 4), np.uint8)
            out[:] = tb.INSIDE
            d = np.hypot((a - 3.0) / 1.2, (b - 0.9) / 0.9)
            out[d < 1.0] = GLOW if state != "burning" else COL["automne"][1]
            out[d < 0.5] = GLOW2 if state != "burning" else COL["automne"][3]
            return out
        sc.face((X0, Y1 + 0.01, 0), (1, 0, 0), (0, 0, 1),
                [(a0, 0.3), (a1, 0.3), (a1, 2.3), (a0, 2.3)], opening)
        sc.face((X0, Y1 + 0.02, 0), (1, 0, 0), (0, 0, 1),
                [(a0 - 0.15, 2.3), (a1 + 0.15, 2.3), (a1 + 0.15, 2.5), (a0 - 0.15, 2.5)], tb.solid(COL["bois"][1]))
        for a in (a0 - 0.15, a1):
            sc.face((X0, Y1 + 0.02, 0), (1, 0, 0), (0, 0, 1),
                    [(a, 0), (a + 0.15, 0), (a + 0.15, 2.3), (a, 2.3)], tb.solid(COL["bois"][1]))
        tb.arch_door(cv, side, X0, X1, Y0, Y1, 1.1, 1.0, 1.9, True, z0=0.0, broken=state == "burning")
    else:
        w = Y1 - Y0
        tb.round_window(cv, side, X0, X1, Y0, Y1, w / 2, 2.0, 0.32, False)
    return m


def roof(sc, state):
    holes, soot = [], []
    if state == "damaged":
        holes = [(-1.2, -1.6, 0.45)]
    elif state == "burning":
        holes = [(-1.4, -1.6, 0.7), (0.6, -1.4, 0.55)]
        soot = [(x, y, r + 1.4) for x, y, r in holes]
    xa, xb = X0 - OVER, X1 + OVER
    rise = RIDGE_Z - EAVE_Z
    L = math.hypot(RUN, rise)
    rid = sc.new_id()
    sc.face((xa, Y0 - OVER, EAVE_Z), (1, 0, 0), (0, RUN / L, rise / L),
            [(0, 0), (xb - xa, 0), (xb - xa, L), (0, L)], tb.tiles_motif("automne", 1), rid)

    def to_xyz(a, b):
        return xa + a, Y1 + OVER - b * RUN / L
    motif = tr.roof_damage(tb.tiles_motif("automne", 2, ridge=L), to_xyz, holes, soot)
    pan = sc.face((xa, Y1 + OVER, EAVE_Z), (1, 0, 0), (0, -RUN / L, rise / L),
                  [(0, 0), (xb - xa, 0), (xb - xa, L), (0, L)], motif, rid)
    t = 0.15
    sc.face((xa, Y1 + OVER, 0), (1, 0, 0), (0, 0, 1),
            [(0, EAVE_Z - t), (xb - xa, EAVE_Z - t), (xb - xa, EAVE_Z), (0, EAVE_Z)], tb.solid(COL["automne"][1]), rid)
    sc.face((xb, Y1 + OVER, EAVE_Z - t), (0, -RUN / L, rise / L), (0, 0, 1),
            [(0, 0), (L, 0), (L, t), (0, t)], tb.solid(COL["bois"][1]), rid)
    sc.face((xb, YM, RIDGE_Z - t), (0, -RUN / L, -rise / L), (0, 0, 1),
            [(0, 0), (L, 0), (L, t), (0, t)], tb.solid(COL["bois"][0]), rid)
    for i in range(int((xb - xa) * 22)):
        x = xa + i / 22
        px, py = sc.p(x, YM, RIDGE_Z + 0.02)
        sc.cv.put(round(px), round(py), COL["automne"][4])
    fire = [tuple(round(v) for v in sc.p(x, y, roof_z(y))) for x, y, _ in holes] or [tuple(round(v) for v in sc.p(-1.0, -1.5, roof_z(-1.5)))]
    return pan, fire


def chimney(sc, state):
    cx, cy = CH
    top = RIDGE_Z + 1.3 if state != "ruin" else 1.6
    sc.box(cx - 0.55, cx + 0.55, cy - 0.55, cy + 0.55, 0.0, top,
           COL["pierre"][3], tb.stone_motif("pierre", 3, h=0.32, w=0.5), tb.stone_motif("pierre", 1, h=0.32, w=0.5))
    if state == "ruin":
        return
    sc.box(cx - 0.65, cx + 0.65, cy - 0.65, cy + 0.65, top, top + 0.15,
           COL["pierre"][4], COL["pierre"][3], COL["pierre"][1])
    # la bouche, qui rougeoie
    sc.box(cx - 0.3, cx + 0.3, cy - 0.3, cy + 0.3, top + 0.15, top + 0.155, GLOW, GLOW, GLOW)
    px, py = sc.p(cx, cy, top + 0.4)
    for k, r in enumerate((7, 5, 3)):
        for dx in range(-r, r + 1):
            for dy in range(-r, r + 1):
                if dx * dx + dy * dy <= r * r and (dx + dy + k) % 3 == 0:
                    sc.cv.put(round(px) + dx, round(py) + dy - k * 6, COL["brume"][3 + (k > 0)])


def anvil(sc, state):
    x, y = -1.6, 1.4
    sc.cylinder((x, y, 0), (x, y, 0.55), 0.38, tr.wood_side(0), tr.log_end())
    if state == "ruin":
        return
    sc.box(x - 0.18, x + 0.18, y - 0.14, y + 0.14, 0.55, 0.8, COL["lilas"][1], COL["lilas"][1], COL["lilas"][0])
    sc.box(x - 0.42, x + 0.36, y - 0.18, y + 0.18, 0.8, 0.98, COL["lilas"][2], COL["lilas"][1], COL["lilas"][0])
    # la corne de l'enclume
    sc.box(x + 0.36, x + 0.58, y - 0.1, y + 0.1, 0.84, 0.96, COL["lilas"][2], COL["lilas"][1], COL["lilas"][0])


def trough(sc, state):
    x0, x1, y0, y1 = 2.0, 3.4, -0.2, 0.5
    sc.box(x0, x1, y0, y1, 0, 0.55, COL["bois"][3], tb.planks_motif("bois", 2, 0.3, vertical=False),
           tb.planks_motif("bois", 1, 0.3, vertical=False))
    if state in ("burning", "ruin"):
        return
    sc.box(x0 + 0.1, x1 - 0.1, y0 + 0.1, y1 - 0.1, 0.5, 0.505, COL["eau"][3], COL["eau"][3], COL["eau"][3])


def metal_pile(sc, state):
    """Un tas de lingots de métal céleste, qui brillent."""
    if state == "ruin":
        return
    x, y = 2.4, 2.3
    bars = [(0, 0, 0), (0.5, 0.05, 0), (0.25, 0.32, 0), (0.12, 0.12, 0.17), (0.4, 0.2, 0.17), (0.27, 0.15, 0.34)]
    for dx, dy, dz in bars:
        sc.box(x + dx - 0.22, x + dx + 0.22, y + dy - 0.1, y + dy + 0.1, dz, dz + 0.16, METAL[3], METAL[2], METAL[0])
    px, py = sc.p(x + 0.3, y + 0.1, 0.7)
    for d in range(-4, 5):
        sc.cv.put(round(px) + d, round(py), METAL[3])
        sc.cv.put(round(px), round(py) + d, METAL[3])


def sword_rack(sc, state):
    if state == "ruin":
        sc.wood_box(-3.4, -2.4, 0.6, 0.8, 0, 0.1)
        return
    x0, x1, y = -3.6, -2.4, 0.4
    for x in (x0, x1):
        sc.wood_box(x - 0.06, x + 0.06, y - 0.06, y + 0.06, 0, 1.2, lit=2)
    sc.wood_box(x0, x1, y - 0.05, y + 0.05, 1.0, 1.08)
    for i, x in enumerate((-3.4, -3.1, -2.8)):
        if state == "burning" and i == 1:
            continue
        col = METAL if i == 1 else [COL["pierre"][1], COL["pierre"][2], COL["pierre"][3], COL["pierre"][4]]
        sc.box(x - 0.03, x + 0.03, y + 0.07, y + 0.12, 0.15, 1.25, col[3], col[2], col[0])
        sc.box(x - 0.11, x + 0.11, y + 0.07, y + 0.12, 1.0, 1.05, COL["bois"][2], COL["bois"][2], COL["bois"][1])


def forge(state="intact", seed=5):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    pad = sc.pad(HALF, lit=3, seed=3)
    tb.cast_shadow(sc.cv, [(X0, Y0), (X1, Y0), (X1, Y1), (X0, Y1)],
                   [(X1 + OVER, Y0 - OVER, EAVE_Z), (X1 + OVER, YM, RIDGE_Z), (X0, YM, RIDGE_Z), (CH[0], CH[1], RIDGE_Z + 1.4)],
                   clip=pad, color=COL["sable"][2])
    wl = facade(sc, state, "left")
    wr = facade(sc, state, "right")
    pan, fire = roof(sc, state)
    chimney(sc, state)
    anvil(sc, state)
    trough(sc, state)
    metal_pile(sc, state)
    sword_rack(sc, state)
    walls = wl | wr
    if state == "damaged":
        tb.cracks(sc.cv, walls, 6, rng, length=(8, 14))
    elif state == "burning":
        tb.cracks(sc.cv, walls, 9, rng)
        for x, y, z in ((X0 + 1.5, Y1, 2.0), (X1, Y1 - 1.6, 2.2)):
            px, py = sc.p(x, y, z)
            tb.soot(sc.cv, walls, px, py - 8, 34, rng, 0.55)
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc, fire


def ruin(seed=11):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    sc.pad(HALF, lit=3, seed=3)
    rim = COL["pierre"][4]
    sc.face((X0, Y0, 0.01), (1, 0, 0), (0, 1, 0), [(0, 0), (X1 - X0, 0), (X1 - X0, Y1 - Y0), (0, Y1 - Y0)],
            tb.speckle_motif(COL["sable"][2], COL["sable"][1], 0.08, 3))
    chimney(sc, "ruin")
    for side, length in (("left", X1 - X0), ("right", Y1 - Y0)):
        lit = side == "left"
        orig = (X0, Y1, 0) if lit else (X1, Y1, 0)
        A = (1, 0, 0) if lit else (0, -1, 0)
        sc.face(orig, A, (0, 0, 1), [(0, 0), (length, 0), (length, PLINTH), (0, PLINTH)],
                tr.cut_above(tb.stone_motif("pierre", 2 if lit else 1, h=0.45, w=0.7), tr.jagged(3 if lit else 4, PLINTH - 0.2, 0.5), rim))
    pal = [COL["automne"][1], COL["automne"][2], COL["bois"][1], COL["pierre"][3], COL["bois"][2]]
    for (x, y, r) in ((-1.4, -2.0, 1.1), (0.4, -1.8, 0.8), (-2.8, -1.2, 0.7)):
        tr.rubble(sc, x, y, r, rng, pal)
    sc.cylinder((-3.0, -1.0, 0.18), (0.6, -2.6, 0.3), 0.13, tr.wood_side(-1), tr.log_end())
    anvil(sc, "ruin")
    trough(sc, "ruin")
    sword_rack(sc, "ruin")
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc


def main():
    imgs, fires = {}, {}
    for state in ("intact", "damaged", "burning"):
        imgs[state], fires[state] = forge(state)
    imgs["ruin"] = ruin()
    names = {"intact": "forge.png", "damaged": "forge_damaged.png",
             "burning": "forge_burning.png", "ruin": "forge_ruin.png"}
    for k, n in names.items():
        imgs[k].image().save(OUT / n)
    hit = tb.simplify_hull(tb.opaque_hull([imgs[k].image() for k in ("intact", "damaged", "burning")], 1.0, ANCHOR, CANVAS), 10)
    hit_ruin = tb.simplify_hull(tb.opaque_hull([imgs["ruin"].image()], 1.0, ANCHOR, CANVAS), 10)
    fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    print("CANVAS = Vector2%s, ANCHOR = Vector2%s" % (CANVAS, ANCHOR))
    print("HIT_SPRITE = [%s]" % fmt(hit))
    print("HIT_RUIN = [%s]" % fmt(hit_ruin))
    print("FIRE_SPOTS = [%s]" % ", ".join("Vector2(%d.0, %d.0)" % q for q in fires["burning"]))
    if "--sheet" in sys.argv:
        path_ = sys.argv[sys.argv.index("--sheet") + 1]
        order = ["intact", "damaged", "burning", "ruin"]
        labels = ["intact", "endommagé", "en feu", "ruine"]
        tb.sheet([imgs[k].image() for k in order], labels).save(path_)


if __name__ == "__main__":
    main()
