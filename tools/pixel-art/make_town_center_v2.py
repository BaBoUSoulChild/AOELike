"""La Maison commune au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_town_center_v2.py [--sheet APERCU.png]

Un manoir breton tout rond : soubassement de pierres rondes, murs crème à
colombages roses, fenêtres en arc avec leurs jardinières, une grande porte
en arc, un toit à quatre pans en tuiles roses en écailles, et au sommet une
lanterne coiffée de lilas avec son fanion. Pas de noir : les ombres vont
vers le prune et le taupe rosé.

Dessiné à sa taille d'affichage (docs/12-direction-artistique.md) : emprise
de 6 × 6 tuiles (18 m), 30 pixels par mètre en hauteur, montré à l'échelle 1.
Toile CANVAS, centre de l'emprise en ANCHOR.

Écrit dans assets/ (rangement : resources/dessins.cfg) : town_center.png, _neglected (mousse,
fleurs fanées, taches), _damaged (tuiles arrachées, fissures, vitres
cassées), _burning (trous plus grands et suie ; le jeu ajoute les flammes),
_ruin (pans de murs bas, poutres tombées, tas de tuiles) et _lights (les
vitres allumées le soir, seules). Affiche les constantes à recopier dans
scenes/entities/town_center.gd (zones de clic, points du feu).
"""

import art_paths
import pathlib
import random
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
from twinbee import COL  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

CANVAS = (800, 780)
ANCHOR = (400, 570)
HALF = 9.0                # demi-emprise (m)
B = 6.4                   # demi-côté du corps de logis (m)
PLINTH = 1.0
WALL = 6.0
EAVE_Z = 5.85
OVER = 0.75               # débord du toit
TOP = 10.5                # plate-forme sous la lanterne
LANTERN = 1.7
LANTERN_TOP = 12.8
LANTERN_ROOF = 15.6
POLE_TOP = 18.0

POSTS = (0.2, 2.75, 4.7, 8.1, 10.05, 12.6)
WIN_LOW = (1.48, 3.72, 9.08, 11.32)
BEAMS = ((PLINTH, PLINTH + 0.25), (3.45, 3.7), (WALL - 0.25, WALL))


def walls(cv, side, rng, state):
    lit = side == "left"
    x0, x1, y0, y1 = -B, B, -B, B
    tb.wall_face(cv, side, x0, x1, y0, y1, 0, PLINTH, tb.stone_motif("pierre", 3 if lit else 2))
    m = tb.wall_face(cv, side, x0, x1, y0, y1, PLINTH, WALL,
                     tb.plaster_motif(lit, POSTS, BEAMS, base_z=PLINTH, top_z=WALL - 0.25))
    broken = set()
    if state in ("damaged", "burning"):
        broken = {1, 3} if lit else {0, 2}
    for i, c in enumerate(WIN_LOW):
        tb.arch_window(cv, side, x0, x1, y0, y1, c, 1.75, 3.05, 1.05, lit,
                       broken=(i in broken), box=True)
    uppers = WIN_LOW + (6.4,)
    for c in uppers:
        tb.round_window(cv, side, x0, x1, y0, y1, c, 4.75, 0.42, lit)
    if lit:
        tb.arch_door(cv, side, x0, x1, y0, y1, 6.4, 2.3, 3.2, True, broken=(state == "burning"))
    else:
        tb.arch_window(cv, side, x0, x1, y0, y1, 6.4, 1.75, 3.05, 1.05, lit,
                       broken=(state == "burning"))
    return m


def lantern(cv, state):
    s = LANTERN
    for side in ("left", "right"):
        lit = side == "left"
        tb.wall_face(cv, side, -s, s, -s, s, TOP - 0.4, LANTERN_TOP,
                     tb.plaster_motif(lit, (0.15, 2 * s - 0.15), ((TOP - 0.4, TOP + 0.1), (LANTERN_TOP - 0.25, LANTERN_TOP)),
                                      base_z=TOP, top_z=LANTERN_TOP - 0.25))
        tb.round_window(cv, side, -s, s, -s, s, s, (TOP + LANTERN_TOP) / 2 + 0.1, 0.55, lit)
    holes = [(0.6, 0.9, 0.45)] if state == "burning" else []
    tb.hip_roof(cv, -s - 0.55, s + 0.55, -s - 0.55, s + 0.55, LANTERN_TOP - 0.15, LANTERN_ROOF,
                s + 0.55, "lilas", holes=holes)
    # mât et fanion
    top = cv.p(0, 0, POLE_TOP)
    base = cv.p(0, 0, LANTERN_ROOF - 0.2)
    x = round(top[0])
    for y in range(round(top[1]), round(base[1])):
        cv.put(x, y, COL["bois"][1])
        cv.put(x + 1, y, COL["bois"][0])
    cv.put(x, round(top[1]) - 1, COL["automne"][3])
    cv.put(x + 1, round(top[1]) - 1, COL["automne"][2])
    if state in ("intact", "neglected", "damaged"):
        flag = COL["eau"][2] if state != "neglected" else COL["brume"][2]
        flag_hi = COL["eau"][3] if state != "neglected" else COL["brume"][3]
        flag_lo = COL["eau"][1] if state != "neglected" else COL["brume"][1]
        y0 = round(top[1]) + 1
        for j in range(18):
            # fanion à deux pointes, qui ondule
            wave = round(1.5 * np.sin(j / 3.2))
            h = 12 if j < 13 else (12 if (j - 13) % 1 == 0 else 12)
            for k in range(h):
                if j >= 13 and 3 <= k <= 8 and (k - 3) < (j - 12) * 1.3:
                    continue
                c = flag_hi if k < 3 else (flag_lo if k > 9 else flag)
                cv.put(x + 2 + j, y0 + k + wave, c)


def town_center(state="intact", seed=7):
    rng = random.Random(seed)
    cv = tb.Canvas(*CANVAS, ANCHOR)
    pad = tb.ground_pad(cv, HALF, lit=3)
    # ombre portée claire
    tb.cast_shadow(cv, [(-B, -B), (B, -B), (B, B), (-B, B)],
                   [(B, -B, WALL), (B + OVER, -B - OVER, EAVE_Z), (0, 0, LANTERN_ROOF), (LANTERN, -LANTERN, LANTERN_TOP)],
                   clip=pad, color=COL["sable"][2])
    wl = walls(cv, "left", rng, state)
    wr = walls(cv, "right", rng, state)
    wallmask = wl | wr

    holes, moss, soot = [], [], []
    if state == "neglected":
        moss = [(-3.0, 6.0, 1.6), (-1.5, 4.8, 0.9), (5.5, -2.0, 1.4), (3.0, 4.2, 1.0), (6.4, 3.5, 1.2), (6.2, -5.5, 1.0)]
    elif state == "damaged":
        holes = [(-2.5, 5.0, 0.8), (5.0, -1.5, 0.7)]
    elif state == "burning":
        holes = [(-3.0, 5.2, 1.3), (5.2, -2.0, 1.2), (2.0, 3.8, 1.0)]
        soot = [(x, y, r + 2.4) for x, y, r in holes]
    tb.hip_roof(cv, -B - OVER, B + OVER, -B - OVER, B + OVER, EAVE_Z, TOP, B + OVER - 2.2,
                "rose", top=COL["rose"][3], holes=holes, moss=moss, soot=soot)
    lantern(cv, state)

    if state == "neglected":
        tb.cracks(cv, wallmask, 6, rng, length=(6, 14))
        _stains(cv, wallmask, rng, 9)
    elif state == "damaged":
        tb.cracks(cv, wallmask, 12, rng)
    elif state == "burning":
        tb.cracks(cv, wallmask, 16, rng)
        for x, y, z in ((-B + 3.7, B, 3.0), (B, B - 1.5, 3.0), (B, -B + 5, 3.4)):
            px, py = cv.p(x, y, z)
            tb.soot(cv, wallmask, px, py - 20, 60, rng, 0.55)
        cv.glass[:] = False
    tb.outline(cv)
    fire = [tuple(round(v) for v in cv.p(x, y, _roof_z(x, y))) for x, y, _ in holes]
    return cv, fire


def _roof_z(x, y):
    """Hauteur du toit au-dessus de (x, y)."""
    e = B + OVER
    d = e - max(abs(x), abs(y))
    return EAVE_Z + (TOP - EAVE_Z) * min(1.0, d / (e - 2.2))


def _stains(cv, mask, rng, n):
    ys, xs = np.nonzero(mask)
    for _ in range(n):
        i = rng.randrange(len(xs))
        cx, cy = int(xs[i]), int(ys[i])
        for dy in range(0, rng.randint(10, 26)):
            for dx in range(-2, 3):
                x, y = cx + dx + (dy // 6) % 2, cy + dy
                if 0 <= y < cv.h and mask[y, x] and rng.random() < 0.8 - dy * 0.025:
                    c = tuple(cv.a[y, x])
                    if c[:3] in (COL["mur"][4][:3], COL["mur"][3][:3], COL["mur"][2][:3]):
                        cv.a[y, x] = tb.shade(c, 1)


def ruin(seed=11):
    rng = random.Random(seed)
    cv = tb.Canvas(*CANVAS, ANCHOR)
    pad = tb.ground_pad(cv, HALF, lit=3)

    def jag(seed2, base, amp):
        r = random.Random(seed2)
        knots = [base + r.random() * amp for _ in range(20)]

        def f(a):
            i = np.clip((a / 0.9).astype(int), 0, 19)
            return np.array(knots)[i]
        return f

    def clipped(motif, top):
        def m(a, b):
            out = motif(a, b)
            cut = b > top(a)
            out[cut] = 0
            # haut des pans : pierres claires
            rim = (b > top(a) - 0.18) & ~cut
            out[rim] = COL["pierre"][4]
            return out
        return m

    # sol intérieur jonché de débris
    cv.face((-B, -B, 0), (1, 0, 0), (0, 1, 0), [(0, 0), (2 * B, 0), (2 * B, 2 * B), (0, 2 * B)],
            tb.speckle_motif(COL["sable"][2], COL["sable"][1], 0.06, 3))
    # murs du fond, vus de l'intérieur (à l'ombre)
    tb.wall_face(cv, "back_right", -B, B, -B, B, 0, WALL,
                 clipped(tb.plaster_motif(True, POSTS, BEAMS, base_z=0), jag(1, 1.6, 2.8)))
    tb.wall_face(cv, "back_left", -B, B, -B, B, 0, WALL,
                 clipped(tb.plaster_motif(False, POSTS, BEAMS, base_z=0), jag(2, 1.4, 3.2)))
    # poutres calcinées tombées et tas de tuiles
    for (x0, y0, x1, y1) in ((-4.5, -2, 2, 1.5), (-1, -5, 0.5, 3), (1.5, 0.5, 5, -3.5)):
        for t in np.linspace(0, 1, 160):
            x = x0 + (x1 - x0) * t
            y = y0 + (y1 - y0) * t
            px, py = cv.p(x, y, 0.3)
            for k in range(6):
                c = COL["bois"][1] if k < 2 else (COL["bois"][0] if k < 4 else tb.INSIDE)
                if (t * 23) % 1.0 < 0.15 and k < 3:
                    c = tb.SOOT
                cv.put(round(px), round(py) + k - 3, c)
    for (x, y, r) in ((-3, 3, 2.0), (3, -3, 1.8), (2.5, 3.5, 1.5), (-4, -3.5, 1.4), (0, 0, 1.2)):
        _rubble(cv, x, y, r, rng)
    # murs de devant, plus bas
    tb.wall_face(cv, "left", -B, B, -B, B, 0, WALL,
                 clipped(tb.stone_motif("pierre", 3), lambda a: np.full(len(a), PLINTH)))
    tb.wall_face(cv, "right", -B, B, -B, B, 0, WALL,
                 clipped(tb.stone_motif("pierre", 2), lambda a: np.full(len(a), PLINTH)))
    tb.wall_face(cv, "left", -B, B, -B, B, PLINTH, WALL,
                 clipped(tb.plaster_motif(True, POSTS, BEAMS, base_z=PLINTH), jag(3, 1.4, 1.6)))
    tb.wall_face(cv, "right", -B, B, -B, B, PLINTH, WALL,
                 clipped(tb.plaster_motif(False, POSTS, BEAMS, base_z=PLINTH), jag(4, 1.4, 1.4)))
    for (x, y, r) in ((-2.0, B + 1.2, 1.3), (B + 1.4, 1.5, 1.2), (3.5, B + 1.0, 0.9)):
        _rubble(cv, x, y, r, rng)
    tb.outline(cv)
    return cv


def _rubble(cv, x, y, r, rng):
    """Un tas de tuiles roses et de pierres."""
    pieces = []
    for _ in range(int(55 * r * r)):
        a = rng.random() * 6.283
        d = (rng.random() ** 0.7) * r
        h = (1 - d / r) * 0.8 * r * (0.6 + 0.4 * rng.random())
        pieces.append((x + d * np.cos(a), y + d * np.sin(a), h))
    pieces.sort(key=lambda q: (q[0] + q[1], q[2]))
    for qx, qy, qz in pieces:
        px, py = cv.p(qx, qy, qz)
        c = rng.choice([COL["rose"][2], COL["rose"][3], COL["rose"][1], COL["pierre"][3], COL["pierre"][2], COL["mur"][3]])
        w = rng.choice((3, 4, 5))
        for dx in range(w):
            cv.put(round(px) + dx, round(py), tb.shade(c, -1))
            cv.put(round(px) + dx, round(py) + 1, c)
            cv.put(round(px) + dx, round(py) + 2, tb.shade(c, 1))


def lights(cv):
    """Les vitres seules, allumées en jaune chaud."""
    out = tb.Canvas(*CANVAS, ANCHOR)
    g = cv.glass
    out.a[g] = COL["automne"][4]
    # le bord bas de chaque vitre un peu plus orangé
    below = np.zeros_like(g)
    below[:-1] = g[:-1] & ~g[1:]
    out.a[below] = COL["automne"][3]
    return out


def main():
    imgs = {}
    fires = {}
    for state in ("intact", "neglected", "damaged", "burning"):
        cv, fire = town_center(state)
        imgs[state] = cv
        fires[state] = fire
    imgs["ruin"] = ruin()
    names = {"intact": "town_center.png", "neglected": "town_center_neglected.png",
             "damaged": "town_center_damaged.png", "burning": "town_center_burning.png",
             "ruin": "town_center_ruin.png"}
    for k, n in names.items():
        imgs[k].image().save(OUT / n)
    lights(imgs["intact"]).image().save(OUT / "town_center_lights.png")

    hit = tb.simplify_hull(tb.opaque_hull([imgs[k].image() for k in ("intact", "neglected", "damaged", "burning")],
                                          1.0, ANCHOR, CANVAS))
    hit_ruin = tb.simplify_hull(tb.opaque_hull([imgs["ruin"].image()], 1.0, ANCHOR, CANVAS))
    fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    print("CANVAS = Vector2%s, ANCHOR = Vector2%s" % (CANVAS, ANCHOR))
    print("HIT_SPRITE = [%s]" % fmt(hit))
    print("HIT_RUIN = [%s]" % fmt(hit_ruin))
    print("FIRE_SPOTS = [%s]" % ", ".join("Vector2(%d.0, %d.0)" % q for q in fires["burning"]))
    if "--sheet" in sys.argv:
        path = sys.argv[sys.argv.index("--sheet") + 1]
        order = ["intact", "neglected", "damaged", "burning", "ruin"]
        labels = ["intacte", "négligée", "endommagée", "en feu", "ruine"]
        tb.sheet([imgs[k].image() for k in order], labels).save(path)


if __name__ == "__main__":
    main()
