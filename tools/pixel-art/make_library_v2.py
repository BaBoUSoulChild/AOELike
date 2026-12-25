"""La bibliothèque (#85) au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_library_v2.py [--sheet APERCU.png]

Une salle d'étude en pierre, plus noble que l'hôpital : murs de pierres
rondes jusqu'au toit, hautes fenêtres en arc bleu pâle (on y lit à la
lumière du jour), un toit à deux pans en ardoises bleues (rampe eau), une
cheminée. Au-dessus de la porte et sur le pignon, l'enseigne : un livre
ouvert, pages crème et couverture de cuir. Devant : un pupitre où repose un
grand livre, un banc, des caisses de parchemins roulés et un cadran solaire
de pierre (médiéval : pas d'anachronisme). Pas de noir : les ombres vont vers
le prune.

Dessiné à sa taille d'affichage (docs/12-direction-artistique.md) : emprise
de 4 × 4 tuiles (12 m), 30 pixels par mètre en hauteur, montré à l'échelle 1.
Toile CANVAS, centre de l'emprise en ANCHOR.

Écrit dans assets/ (rangement : resources/dessins.cfg) : library.png, _damaged (ardoises
arrachées, fissures, vitres cassées), _burning (trous plus grands et suie ;
le jeu ajoute les flammes) et _ruin (pans de murs bas déchiquetés, poutres
tombées, tas d'ardoises et de livres). Affiche les constantes à recopier
dans scenes/entities/library.gd (zones de clic, points du feu).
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

CANVAS = (560, 480)
ANCHOR = (280, 330)
HALF = 6.0                 # demi-emprise (m)
X0, X1, Y0, Y1 = -5.0, 3.6, -5.0, -0.8     # la salle
PLINTH = 0.7
EAVE_Z = 4.2
OVER = 0.45
YM = (Y0 + Y1) / 2
RUN = Y1 + OVER - YM       # demi-largeur du toit
RIDGE_Z = EAVE_Z + RUN * 1.1
WALL_Z = EAVE_Z + OVER * (RIDGE_Z - EAVE_Z) / RUN - 0.1

DOOR_A = 4.3               # abscisse de la porte sur la façade (depuis X0)
WIN_A = (1.2, 2.75, 5.85, 7.4)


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
    # soubassement plus sombre, puis la pierre jusqu'au toit
    sc.face(orig, A, (0, 0, 1), [(0, 0), (length, 0), (length, PLINTH), (0, PLINTH)],
            tb.stone_motif("pierre", 2 if lit else 1, h=0.45, w=0.8), oid)
    corners_up = [(a, max(b, PLINTH)) for a, b in corners]
    m = sc.face(orig, A, (0, 0, 1), corners_up, tb.stone_motif("mur", 3 if lit else 2, h=0.55, w=1.0, seed=4), oid)
    # chaînage d'angle en pierres claires
    for a0 in (0.0, length - 0.35):
        sc.face(orig, A, (0, 0, 1), [(a0, PLINTH), (a0 + 0.35, PLINTH), (a0 + 0.35, WALL_Z), (a0, WALL_Z)],
                tb.stone_motif("pierre", 4 if lit else 3, h=0.5, w=0.35, seed=7), oid)
    cv = sc.cv
    broken = state in ("damaged", "burning")
    if lit:
        for i, c in enumerate(WIN_A):
            tb.arch_window(cv, side, X0, X1, Y0, Y1, c, 1.3, 3.2, 0.85, True,
                           broken=broken and i in (0, 3), box=False)
        tb.arch_door(cv, side, X0, X1, Y0, Y1, DOOR_A, 1.3, 2.3, True, z0=0.0, broken=state == "burning")
        _sign(sc, "left", DOOR_A, 3.15, 0.42, state)
    else:
        w = Y1 - Y0
        tb.arch_window(cv, side, X0, X1, Y0, Y1, w / 2, 1.3, 3.2, 0.9, False, broken=broken, box=False)
        tb.round_window(cv, side, X0, X1, Y0, Y1, w / 2, 4.65, 0.35, False)
    return m


def _sign(sc, side, a, zc, r, state):
    """L'enseigne : un livre ouvert, pages crème, couverture de cuir."""
    def motif(aa, b):
        out = np.zeros((len(aa), 4), np.uint8)
        da, db = aa - a, b - zc
        # la couverture, un peu plus grande que les pages
        cover = (np.abs(da) <= r * 1.15) & (np.abs(db + 0.06) <= r * 0.72) & (db - 0.18 * np.abs(da) / r < r * 0.62)
        out[cover] = COL["automne"][0] if state != "burning" else COL["bois"][0]
        pages = (np.abs(da) <= r) & (np.abs(db) <= r * 0.6) & (db - 0.18 * np.abs(da) / r < r * 0.52)
        out[pages] = COL["mur"][4]
        out[pages & (da > 0)] = COL["mur"][3]
        # les lignes d'écriture
        lines = pages & (np.abs(da) > r * 0.18) & (np.abs(da) < r * 0.85) & (((db / (r * 0.18)) % 1.0) < 0.3) & (np.abs(db) < r * 0.45)
        out[lines] = COL["lilas"][1]
        # la reliure au milieu
        out[pages & (np.abs(da) < r * 0.07)] = COL["bois"][1]
        return out
    lit = side == "left"
    orig, A = ((X0, Y1 + 0.02, 0), (1, 0, 0)) if lit else ((X1 + 0.02, Y1, 0), (0, -1, 0))
    sc.face(orig, A, (0, 0, 1),
            [(a - r * 1.3, zc - r - 0.1), (a + r * 1.3, zc - r - 0.1), (a + r * 1.3, zc + r + 0.1), (a - r * 1.3, zc + r + 0.1)],
            motif)


def roof(sc, state):
    holes, soot = [], []
    if state == "damaged":
        holes = [(-3.0, -1.8, 0.55), (1.6, -1.4, 0.5)]
    elif state == "burning":
        holes = [(-3.0, -1.8, 0.85), (1.4, -1.5, 0.8), (-0.8, -2.5, 0.55)]
        soot = [(x, y, r + 1.8) for x, y, r in holes]
    xa, xb = X0 - OVER, X1 + OVER
    rise = RIDGE_Z - EAVE_Z
    L = math.hypot(RUN, rise)
    rid = sc.new_id()
    sc.face((xa, Y0 - OVER, EAVE_Z), (1, 0, 0), (0, RUN / L, rise / L),
            [(0, 0), (xb - xa, 0), (xb - xa, L), (0, L)], tb.tiles_motif("eau", 1, width=0.6, row=0.45), rid)

    def to_xyz(a, b):
        return xa + a, Y1 + OVER - b * RUN / L
    motif = tr.roof_damage(tb.tiles_motif("eau", 2, width=0.6, row=0.45, ridge=L), to_xyz, holes, soot)
    pan = sc.face((xa, Y1 + OVER, EAVE_Z), (1, 0, 0), (0, -RUN / L, rise / L),
                  [(0, 0), (xb - xa, 0), (xb - xa, L), (0, L)], motif, rid)
    t = 0.16
    sc.face((xa, Y1 + OVER, 0), (1, 0, 0), (0, 0, 1),
            [(0, EAVE_Z - t), (xb - xa, EAVE_Z - t), (xb - xa, EAVE_Z), (0, EAVE_Z)], tb.solid(COL["eau"][1]), rid)
    sc.face((xb, Y1 + OVER, EAVE_Z - t), (0, -RUN / L, rise / L), (0, 0, 1),
            [(0, 0), (L, 0), (L, t), (0, t)], tb.solid(COL["pierre"][2]), rid)
    sc.face((xb, YM, RIDGE_Z - t), (0, -RUN / L, -rise / L), (0, 0, 1),
            [(0, 0), (L, 0), (L, t), (0, t)], tb.solid(COL["pierre"][1]), rid)
    for i in range(int((xb - xa) * 22)):
        x = xa + i / 22
        px, py = sc.p(x, YM, RIDGE_Z + 0.02)
        sc.cv.put(round(px), round(py), COL["eau"][4])
    # la cheminée, sur le pan arrière
    cx, cy = -2.6, -4.0
    sc.box(cx - 0.35, cx + 0.35, cy - 0.35, cy + 0.35, 2.5, RIDGE_Z + 0.6,
           COL["pierre"][3], tb.stone_motif("pierre", 3, h=0.3, w=0.45), tb.stone_motif("pierre", 1, h=0.3, w=0.45))
    sc.box(cx - 0.42, cx + 0.42, cy - 0.42, cy + 0.42, RIDGE_Z + 0.6, RIDGE_Z + 0.75,
           COL["pierre"][4], COL["pierre"][3], COL["pierre"][1])
    sc.box(cx - 0.22, cx + 0.22, cy - 0.22, cy + 0.22, RIDGE_Z + 0.75, RIDGE_Z + 0.755,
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


def lectern(sc, state):
    """Le pupitre et son grand livre ouvert, à gauche du chemin."""
    if state == "ruin":
        sc.wood_box(-4.2, -3.2, 1.0, 1.3, 0, 0.12)
        return
    x, y = -3.6, 1.4
    sc.wood_box(x - 0.08, x + 0.08, y - 0.08, y + 0.08, 0, 1.0, lit=2)
    sc.wood_box(x - 0.35, x + 0.35, y - 0.3, y + 0.3, 0.0, 0.08, lit=2)
    sc.wood_box(x - 0.45, x + 0.45, y - 0.32, y + 0.32, 1.0, 1.12)
    if state != "burning":
        sc.box(x - 0.42, x - 0.02, y - 0.26, y + 0.26, 1.12, 1.18, COL["mur"][4], COL["mur"][3], COL["mur"][2])
        sc.box(x + 0.02, x + 0.42, y - 0.26, y + 0.26, 1.12, 1.17, COL["mur"][3], COL["mur"][3], COL["mur"][2])


def bench(sc, state):
    if state == "ruin":
        sc.wood_box(-1.8, -0.2, 0.0, 0.3, 0, 0.1)
        return
    x0, x1 = -2.0, -0.2
    for x in (x0 + 0.15, x1 - 0.15):
        sc.wood_box(x - 0.07, x + 0.07, -0.35, 0.05, 0, 0.45, lit=2)
    sc.wood_box(x0, x1, -0.45, 0.1, 0.45, 0.56)


def scrolls(sc, state, rng):
    """Deux caisses de parchemins roulés, contre le mur de droite."""
    for k, (x, y) in enumerate(((X1 + 0.9, -2.2), (X1 + 0.9, -3.3))):
        if state == "ruin" and k == 1:
            continue
        oid = sc.new_id()
        sc.box(x - 0.45, x + 0.45, y - 0.42, y + 0.42, 0, 0.55, COL["bois"][3],
               tb.planks_motif("bois", 2, 0.3), tb.planks_motif("bois", 1, 0.3), oid)
        if state in ("burning", "ruin"):
            continue
        for i in range(5):
            yy = y - 0.3 + i * 0.15
            sc.cylinder((x - 0.35, yy, 0.62), (x + 0.4, yy, 0.62 + rng.uniform(0.0, 0.05)), 0.07,
                        lambda t, ang, n_, P: tr.ramp_colors("mur", np.where(n_[:, 2] > 0.3, 4, 3)),
                        lambda rho, ang, n_, P: tr.ramp_colors("automne", np.where(rho > 0.6, 1, 0)))


def sundial(sc, state):
    """Le cadran solaire : un fût de pierre, une table ronde et son style."""
    x, y = 4.3, 1.4
    top = 0.95 if state != "ruin" else 0.4
    sc.cylinder((x, y, 0), (x, y, top), 0.16, lambda t, ang, n_, P: tr.ramp_colors("pierre", np.where(n_[:, 0] + n_[:, 1] > 0, 3, 2)))
    if state == "ruin":
        return
    sc.cylinder((x, y, top), (x, y, top + 0.08), 0.42, lambda t, ang, n_, P: tr.ramp_colors("pierre", np.where(n_[:, 0] + n_[:, 1] > 0, 3, 1)),
                lambda rho, ang, n_, P: tr.ramp_colors("pierre", np.where(rho > 0.85, 3, 4)))
    px, py = sc.p(x, y, top + 0.08)
    for i in range(7):
        sc.cv.put(round(px) - i // 2, round(py) - i, COL["bois"][0])


def library(state="intact", seed=5):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    pad = sc.pad(HALF, lit=3, seed=3)
    tb.cast_shadow(sc.cv, [(X0, Y0), (X1, Y0), (X1, Y1), (X0, Y1)],
                   [(X1 + OVER, Y0 - OVER, EAVE_Z), (X1 + OVER, YM, RIDGE_Z), (X0, YM, RIDGE_Z), (-2.6, -4.0, RIDGE_Z + 0.75)],
                   clip=pad, color=COL["sable"][2])
    path(sc)
    wl = facade(sc, state, "left")
    wr = facade(sc, state, "right")
    pan, fire = roof(sc, state)
    lectern(sc, state)
    bench(sc, state)
    scrolls(sc, state, rng)
    sundial(sc, state)
    walls = wl | wr
    if state == "damaged":
        tb.cracks(sc.cv, walls, 9, rng, length=(8, 16))
    elif state == "burning":
        tb.cracks(sc.cv, walls, 12, rng)
        for x, y, z in ((X0 + 2.3, Y1, 2.8), (X1, Y1 - 2.0, 3.0), (X0 + 6.6, Y1, 2.6)):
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
    sc.face((X0, Y0, 0.01), (1, 0, 0), (0, 1, 0), [(0, 0), (X1 - X0, 0), (X1 - X0, Y1 - Y0), (0, Y1 - Y0)],
            tb.speckle_motif(COL["sable"][2], COL["sable"][1], 0.08, 3))
    sc.face((X0, Y0, 0), (1, 0, 0), (0, 0, 1), [(0, 0), (X1 - X0, 0), (X1 - X0, WALL_Z), (0, WALL_Z)],
            tr.cut_above(tb.stone_motif("mur", 3, h=0.55, w=1.0, seed=4), tr.jagged(1, 1.1, 1.8), rim))
    sc.face((X0, Y1, 0), (0, -1, 0), (0, 0, 1), [(0, 0), (Y1 - Y0, 0), (Y1 - Y0, WALL_Z), (0, WALL_Z)],
            tr.cut_above(tb.stone_motif("mur", 2, h=0.55, w=1.0, seed=5), tr.jagged(2, 1.2, 2.0), rim))
    for (xa, ya, xb, yb) in ((-4.2, -4.3, -0.5, -1.8), (-1.5, -4.6, 2.6, -2.2)):
        sc.cylinder((xa, ya, 0.18), (xb, yb, 0.3), 0.14, tr.wood_side(-1), tr.log_end())
    pal = [COL["eau"][1], COL["eau"][2], COL["eau"][0], COL["pierre"][3], COL["mur"][3], COL["mur"][4], COL["automne"][0]]
    for (x, y, r) in ((-3.2, -3.2, 1.2), (1.2, -3.6, 1.0), (-0.6, -2.2, 0.9), (2.6, -1.8, 0.7)):
        tr.rubble(sc, x, y, r, rng, pal)
    for side, length in (("left", X1 - X0), ("right", Y1 - Y0)):
        lit = side == "left"
        orig = (X0, Y1, 0) if lit else (X1, Y1, 0)
        A = (1, 0, 0) if lit else (0, -1, 0)
        sc.face(orig, A, (0, 0, 1), [(0, 0), (length, 0), (length, PLINTH), (0, PLINTH)],
                tb.stone_motif("pierre", 2 if lit else 1, h=0.45, w=0.8))
        top = tr.jagged(3 if lit else 4, PLINTH + 0.4, 1.3)

        def topd(a, top=top, lit=lit):
            t = top(a)
            if lit:
                t = np.where(np.abs(a - DOOR_A) < 0.75, PLINTH - 0.7, t)
            return t
        sc.face(orig, A, (0, 0, 1), [(0, PLINTH), (length, PLINTH), (length, WALL_Z), (0, WALL_Z)],
                tr.cut_above(tb.stone_motif("mur", 3 if lit else 2, h=0.55, w=1.0, seed=4), topd, rim))
    for (x, y, r) in ((-2.0, 0.3, 0.9), (X1 + 0.9, -3.0, 0.9)):
        tr.rubble(sc, x, y, r, rng, pal)
    lectern(sc, "ruin")
    bench(sc, "ruin")
    scrolls(sc, "ruin", rng)
    sundial(sc, "ruin")
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc


def main():
    imgs, fires = {}, {}
    for state in ("intact", "damaged", "burning"):
        imgs[state], fires[state] = library(state)
    imgs["ruin"] = ruin()
    names = {"intact": "library.png", "damaged": "library_damaged.png",
             "burning": "library_burning.png", "ruin": "library_ruin.png"}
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
