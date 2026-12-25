"""L'hôpital (#119) au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_hospital_v2.py [--sheet APERCU.png]

Une longue salle des mêmes matières que la Maison commune : soubassement de
pierres rondes, murs crème à colombages, fenêtres en arc bleu pâle avec
leurs jardinières, un toit à deux pans en tuiles lilas en écailles, une
cheminée de pierre. Au-dessus de la porte et sur le pignon, l'enseigne : une
croix verte douce (rampe feuillage) sur fond crème. Devant : un jardin de
simples en carrés bordés de bois, un banc contre le mur, un chemin de dalles
jusqu'au coin de l'emprise (où sortent les patients) et un fil à linge où
sèchent les draps (ils flottent au vent : make_motion.py les tire à part).
Pas de noir : les ombres vont vers le prune.

Dessiné à sa taille d'affichage (docs/12-direction-artistique.md) : emprise
de 4 × 4 tuiles (12 m), 30 pixels par mètre en hauteur, montré à l'échelle 1.
Toile CANVAS, centre de l'emprise en ANCHOR.

Écrit dans assets/ (rangement : resources/dessins.cfg) : hospital.png, _damaged (tuiles
arrachées, fissures, vitres cassées, jardin piétiné), _burning (trous plus
grands et suie ; le jeu ajoute les flammes) et _ruin (pans de murs bas
déchiquetés, poutres tombées, tas de tuiles). Affiche les constantes à
recopier dans scenes/entities/hospital.gd (zones de clic, points du feu).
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

CANVAS = (560, 460)
ANCHOR = (280, 320)
HALF = 6.0                 # demi-emprise (m)
X0, X1, Y0, Y1 = -5.0, 3.8, -5.0, -1.2     # la salle
PLINTH = 0.6
EAVE_Z = 3.5
OVER = 0.45
YM = (Y0 + Y1) / 2
RUN = Y1 + OVER - YM       # demi-largeur du toit
RIDGE_Z = EAVE_Z + RUN * 1.0
WALL_Z = EAVE_Z + OVER * (RIDGE_Z - EAVE_Z) / RUN - 0.1   # haut des murs, sous l'avant-toit

POSTS = (0.15, 2.2, 3.55, 5.6, 7.0, 8.65)
BEAMS = ((PLINTH, PLINTH + 0.22), (WALL_Z - 0.22, WALL_Z))
DOOR_A = 4.55              # abscisse de la porte sur la façade (depuis X0)
WIN_A = (1.15, 2.9, 6.3, 7.85)


def roof_z(y):
    """Hauteur du dessus du toit au-dessus de l'ordonnée y."""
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
            tb.stone_motif("pierre", 3 if lit else 2), oid)
    if lit:
        posts, beams, braces = POSTS, BEAMS, ((0.15, PLINTH + 0.2, 1.0, WALL_Z - 0.2), (8.65, PLINTH + 0.2, 7.8, WALL_Z - 0.2))
    else:
        w = length
        posts = (0.15, w / 2, w - 0.15)
        beams = BEAMS
        braces = ((0.15, WALL_Z, w / 2, RIDGE_Z - 0.25), (w - 0.15, WALL_Z, w / 2, RIDGE_Z - 0.25))
    corners_up = [(a, max(b, PLINTH)) for a, b in corners]
    m = sc.face(orig, A, (0, 0, 1), corners_up,
                tb.plaster_motif(lit, posts, beams, braces, base_z=PLINTH, top_z=None), oid)
    cv = sc.cv
    broken = state in ("damaged", "burning")
    if lit:
        for i, c in enumerate(WIN_A):
            tb.arch_window(cv, side, X0, X1, Y0, Y1, c, 1.15, 2.35, 0.9, True,
                           broken=broken and i in (1, 3), box=True)
        tb.arch_door(cv, side, X0, X1, Y0, Y1, DOOR_A, 1.25, 2.05, True, z0=0.0, broken=state == "burning")
        _sign(sc, "left", DOOR_A, 2.75, 0.36, state)
    else:
        w = Y1 - Y0
        tb.arch_window(cv, side, X0, X1, Y0, Y1, w / 2, 1.15, 2.35, 0.9, False, broken=broken, box=True)
        _sign(sc, "right", w / 2, 4.35, 0.42, state)
    return m


def _sign(sc, side, a, zc, r, state):
    """L'enseigne de la façade : un médaillon crème, la croix verte."""
    def motif(aa, b):
        out = np.zeros((len(aa), 4), np.uint8)
        da, db = aa - a, b - zc
        d2 = da * da + db * db
        out[d2 <= (r + 0.09) ** 2] = COL["bois"][1 - k]
        disc = d2 <= r * r
        out[disc] = COL["mur"][4 - k]
        out[disc & (da + db < -0.25)] = COL["mur"][3 - k]
        cross = disc & (((np.abs(da) < r * 0.2) & (np.abs(db) < r * 0.66)) | ((np.abs(db) < r * 0.2) & (np.abs(da) < r * 0.66)))
        out[cross] = COL["feuille"][2 - k] if state != "burning" else COL["feuille"][1 - k]
        out[cross & ((da < -r * 0.06) & (db > r * 0.06) | (db > r * 0.08) & (np.abs(da) < r * 0.06))] = COL["feuille"][3 - k]
        return out
    lit = side == "left"
    orig, A = ((X0, Y1 + 0.02, 0), (1, 0, 0)) if lit else ((X1 + 0.02, Y1, 0), (0, -1, 0))
    k = 0 if lit else 1
    sc.face(orig, A, (0, 0, 1),
            [(a - r - 0.1, zc - r - 0.1), (a + r + 0.1, zc - r - 0.1), (a + r + 0.1, zc + r + 0.1), (a - r - 0.1, zc + r + 0.1)],
            motif)


def roof(sc, state):
    holes, soot = [], []
    if state == "damaged":
        holes = [(-3.2, -2.0, 0.55), (1.9, -1.5, 0.5)]
    elif state == "burning":
        holes = [(-3.0, -2.0, 0.85), (1.6, -1.6, 0.8), (-0.6, -2.6, 0.55)]
        soot = [(x, y, r + 1.8) for x, y, r in holes]
    xa, xb = X0 - OVER, X1 + OVER
    rise = RIDGE_Z - EAVE_Z
    L = math.hypot(RUN, rise)
    rid = sc.new_id()
    # pan arrière, puis pan avant
    sc.face((xa, Y0 - OVER, EAVE_Z), (1, 0, 0), (0, RUN / L, rise / L),
            [(0, 0), (xb - xa, 0), (xb - xa, L), (0, L)], tb.tiles_motif("lilas", 1), rid)

    def to_xyz(a, b):
        return xa + a, Y1 + OVER - b * RUN / L
    motif = tr.roof_damage(tb.tiles_motif("lilas", 3, ridge=L), to_xyz, holes, soot)
    pan = sc.face((xa, Y1 + OVER, EAVE_Z), (1, 0, 0), (0, -RUN / L, rise / L),
                  [(0, 0), (xb - xa, 0), (xb - xa, L), (0, L)], motif, rid)
    # rive avant et planches de rive du pignon
    t = 0.16
    sc.face((xa, Y1 + OVER, 0), (1, 0, 0), (0, 0, 1),
            [(0, EAVE_Z - t), (xb - xa, EAVE_Z - t), (xb - xa, EAVE_Z), (0, EAVE_Z)], tb.solid(COL["lilas"][2]), rid)
    sc.face((xb, Y1 + OVER, EAVE_Z - t), (0, -RUN / L, rise / L), (0, 0, 1),
            [(0, 0), (L, 0), (L, t), (0, t)], tb.solid(COL["bois"][1]), rid)
    sc.face((xb, YM, RIDGE_Z - t), (0, -RUN / L, -rise / L), (0, 0, 1),
            [(0, 0), (L, 0), (L, t), (0, t)], tb.solid(COL["bois"][0]), rid)
    # faîtage
    for i in range(int((xb - xa) * 22)):
        x = xa + i / 22
        px, py = sc.p(x, YM, RIDGE_Z + 0.02)
        sc.cv.put(round(px), round(py), COL["lilas"][4])
    # la cheminée, sur le pan arrière
    cx, cy = 1.6, -3.9
    sc.box(cx - 0.35, cx + 0.35, cy - 0.35, cy + 0.35, 2.5, RIDGE_Z + 0.75,
           COL["pierre"][3], tb.stone_motif("pierre", 3, h=0.3, w=0.45), tb.stone_motif("pierre", 1, h=0.3, w=0.45))
    sc.box(cx - 0.42, cx + 0.42, cy - 0.42, cy + 0.42, RIDGE_Z + 0.75, RIDGE_Z + 0.9,
           COL["pierre"][4], COL["pierre"][3], COL["pierre"][1])
    sc.box(cx - 0.22, cx + 0.22, cy - 0.22, cy + 0.22, RIDGE_Z + 0.9, RIDGE_Z + 0.905,
           tb.INSIDE, tb.INSIDE, tb.INSIDE)
    fire = [tuple(round(v) for v in sc.p(x, y, roof_z(y))) for x, y, _ in holes]
    return pan, fire


def path(sc):
    """Le chemin de dalles, de la porte au coin de l'emprise."""
    a = np.array([X0 + DOOR_A, Y1 + 0.35])
    b = np.array([HALF - 0.6, HALF - 0.6])
    n = 9
    for i in range(n):
        t = i / (n - 1)
        c = a + (b - a) * t
        w = 0.42 + 0.06 * ((i * 37) % 3)
        sc.ellipsoid((c[0], c[1], -0.05), w, w * 0.8, 0.07, lambda n_, P: tr.ramp_colors("pierre", np.where(n_[:, 2] > 0.9, 4, 3)),
                     oid=None, zmin=0.0)


def garden(sc, state, rng):
    """Le jardin de simples : trois carrés bordés de bois."""
    beds = [(-5.3, -2.9, 0.3, 2.2), (-5.3, -2.9, 2.8, 4.7), (-2.4, -0.6, 2.2, 4.6)]
    dead = state in ("burning", "ruin")
    for k, (x0, x1, y0, y1) in enumerate(beds):
        oid = sc.new_id()
        sc.box(x0, x1, y0, y1, 0, 0.22, COL["bois"][3], tb.planks_motif("bois", 2, 0.5), tb.planks_motif("bois", 1, 0.5), oid)
        sc.face((x0 + 0.1, y0 + 0.1, 0.2), (1, 0, 0), (0, 1, 0),
                [(0, 0), (x1 - x0 - 0.2, 0), (x1 - x0 - 0.2, y1 - y0 - 0.2), (0, y1 - y0 - 0.2)],
                tb.speckle_motif(COL["bois"][2], COL["bois"][3], 0.12, 5 + k), oid)
        # rangs de touffes
        flowers = [COL["lilas"][3], COL["rose"][3], COL["automne"][4], COL["eau"][3]]
        fl = flowers[k % 4]
        for yy in np.arange(y0 + 0.35, y1 - 0.15, 0.36):
            for xx in np.arange(x0 + 0.3, x1 - 0.15, 0.34):
                if state == "damaged" and rng.random() < 0.3:
                    continue
                if state == "ruin" and rng.random() < 0.7:
                    continue
                xx2 = xx + rng.uniform(-0.06, 0.06)
                r = rng.uniform(0.11, 0.17)
                if dead:
                    sc.ellipsoid((xx2, yy, 0.22 + r * 0.3), r, r, r * 0.6, tr.ramp_shade("bois", -1, rim=False), zmin=0.22)
                    continue
                if k == 0:
                    # lavande : des épis lilas
                    sc.ellipsoid((xx2, yy, 0.22 + r * 0.4), r, r, r * 0.6, tr.ramp_shade("feuille", 0, rim=False), zmin=0.22)
                    for dx in (-0.06, 0.06):
                        sc.ellipsoid((xx2 + dx, yy - dx, 0.22 + r + 0.16), 0.045, 0.045, 0.16, tr.ramp_shade("lilas", 0, rim=False))
                    continue
                sc.ellipsoid((xx2, yy, 0.22 + r * 0.6), r, r, r * 1.1, tr.ramp_shade("feuille", (k == 2), rim=False), zmin=0.22)
                if rng.random() < 0.5:
                    px, py = sc.p(xx2 - 0.03, yy, 0.22 + r * 1.6)
                    for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
                        sc.cv.put(round(px) + dx, round(py) + dy, fl)
                    sc.cv.put(round(px), round(py), tb.shade(fl, -1))


def bench(sc, state):
    if state == "ruin":
        sc.wood_box(1.0, 2.6, -0.6, -0.3, 0, 0.1)
        return
    x0, x1 = 0.9, 2.7
    for x in (x0 + 0.15, x1 - 0.15):
        sc.wood_box(x - 0.07, x + 0.07, -0.75, -0.35, 0, 0.45, lit=2)
    sc.wood_box(x0, x1, -0.85, -0.3, 0.45, 0.56)


# Le fil à linge : ses deux poteaux (x) et leur ordonnée ; ses draps (x de
# début, x de fin, couleur).
LINE = (3.4, 5.7, 2.6)
SHEETS = ((3.6, 4.45, COL["mur"][4]), (4.65, 5.5, COL["eau"][4]))


def laundry(sc, state):
    """Le fil à linge, sans ses draps."""
    if state == "ruin":
        return
    xa, xb, y = LINE
    for x in (xa, xb):
        sc.cylinder((x, y, 0), (x, y, 1.9), 0.06, tr.wood_side(0, grain=False))
    # le fil
    for i in range(int((xb - xa) * 25)):
        x = xa + i / 25
        sag = 0.12 * math.sin(math.pi * (x - xa) / (xb - xa))
        px, py = sc.p(x, y, 1.82 - sag)
        sc.cv.put(round(px), round(py), COL["brume"][1])
        sc.cv.put(round(px), round(py) + 1, COL["brume"][0])


def sheet_cloth(cv, x0, x1, c):
    """Un drap au repos, pendu au fil, sans contour."""
    xa, xb, y = LINE

    def motif(a, b):
        out = np.empty((len(a), 4), np.uint8)
        out[:] = c
        fold = ((a / 0.25) % 1.0) < 0.22
        out[fold] = tb.shade(c, 1)
        out[b > 1.65] = tb.shade(c, -1) if c != COL["mur"][4] else c
        return out
    sag0 = 0.12 * math.sin(math.pi * (x0 - xa) / (xb - xa))
    cv.face((x0, y, 0), (1, 0, 0), (0, 0, 1),
            [(0, 0.85), (x1 - x0, 0.95), (x1 - x0, 1.8 - sag0), (0, 1.8 - sag0)], motif)


def hospital(state="intact", seed=5):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    pad = sc.pad(HALF, lit=3, seed=3)
    tb.cast_shadow(sc.cv, [(X0, Y0), (X1, Y0), (X1, Y1), (X0, Y1)],
                   [(X1 + OVER, Y0 - OVER, EAVE_Z), (X1 + OVER, YM, RIDGE_Z), (X0, YM, RIDGE_Z), (1.6, -3.9, RIDGE_Z + 0.9)],
                   clip=pad, color=COL["sable"][2])
    path(sc)
    wl = facade(sc, state, "left")
    wr = facade(sc, state, "right")
    pan, fire = roof(sc, state)
    garden(sc, state, rng)
    bench(sc, state)
    laundry(sc, state)
    walls = wl | wr
    if state == "damaged":
        tb.cracks(sc.cv, walls, 9, rng, length=(8, 16))
    elif state == "burning":
        tb.cracks(sc.cv, walls, 12, rng)
        for x, y, z in ((X0 + 2.5, Y1, 2.4), (X1, Y1 - 1.8, 2.6), (X0 + 7.0, Y1, 2.2)):
            px, py = sc.p(x, y, z)
            tb.soot(sc.cv, walls, px, py - 10, 42, rng, 0.55)
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc, fire


def ruin(seed=11):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    sc.pad(HALF, lit=3, seed=3)
    path(sc)
    rim = COL["pierre"][4]
    # sol intérieur jonché
    sc.face((X0, Y0, 0.01), (1, 0, 0), (0, 1, 0), [(0, 0), (X1 - X0, 0), (X1 - X0, Y1 - Y0), (0, Y1 - Y0)],
            tb.speckle_motif(COL["sable"][2], COL["sable"][1], 0.08, 3))
    # murs du fond, vus de l'intérieur
    sc.face((X0, Y0, 0), (1, 0, 0), (0, 0, 1), [(0, 0), (X1 - X0, 0), (X1 - X0, WALL_Z), (0, WALL_Z)],
            tr.cut_above(tb.plaster_motif(True, POSTS, BEAMS, base_z=0), tr.jagged(1, 0.9, 1.6), rim))
    sc.face((X0, Y1, 0), (0, -1, 0), (0, 0, 1), [(0, 0), (Y1 - Y0, 0), (Y1 - Y0, WALL_Z), (0, WALL_Z)],
            tr.cut_above(tb.plaster_motif(False, (0.15, 1.9), BEAMS, base_z=0), tr.jagged(2, 1.0, 1.8), rim))
    # poutres tombées et tas de tuiles lilas
    for (xa, ya, xb, yb) in ((-4.2, -4.3, -0.5, -1.8), (-1.5, -4.6, 2.8, -2.2), (0.5, -2.0, 3.2, -4.4)):
        sc.cylinder((xa, ya, 0.18), (xb, yb, 0.3), 0.14, tr.wood_side(-1), tr.log_end())
    pal = [COL["lilas"][2], COL["lilas"][3], COL["lilas"][1], COL["pierre"][3], COL["mur"][3]]
    for (x, y, r) in ((-3.2, -3.2, 1.2), (1.2, -3.6, 1.0), (-0.6, -2.4, 0.9), (2.8, -2.2, 0.7)):
        tr.rubble(sc, x, y, r, rng, pal)
    # façades basses, déchiquetées
    for side, length in (("left", X1 - X0), ("right", Y1 - Y0)):
        lit = side == "left"
        orig = (X0, Y1, 0) if lit else (X1, Y1, 0)
        A = (1, 0, 0) if lit else (0, -1, 0)
        sc.face(orig, A, (0, 0, 1), [(0, 0), (length, 0), (length, PLINTH), (0, PLINTH)],
                tb.stone_motif("pierre", 3 if lit else 2))
        top = tr.jagged(3 if lit else 4, PLINTH + 0.3, 1.1)

        def topd(a, top=top, lit=lit):
            t = top(a)
            if lit:
                t = np.where(np.abs(a - DOOR_A) < 0.75, PLINTH - 0.6, t)
            return t
        sc.face(orig, A, (0, 0, 1), [(0, PLINTH), (length, PLINTH), (length, WALL_Z), (0, WALL_Z)],
                tr.cut_above(tb.plaster_motif(lit, POSTS if lit else (0.15, 1.9, 3.65), BEAMS, base_z=PLINTH), topd, rim))
    for (x, y, r) in ((-2.0, 0.0, 0.9), (X1 + 0.9, -3.0, 0.9)):
        tr.rubble(sc, x, y, r, rng, pal)
    garden(sc, "ruin", rng)
    bench(sc, "ruin")
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc


def main():
    imgs, fires = {}, {}
    for state in ("intact", "damaged", "burning"):
        imgs[state], fires[state] = hospital(state)
    imgs["ruin"] = ruin()
    names = {"intact": "hospital.png", "damaged": "hospital_damaged.png",
             "burning": "hospital_burning.png", "ruin": "hospital_ruin.png"}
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
