"""La hutte de la sorcière (#78) au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_witch_hut_v2.py [--sheet APERCU.png]

Une hutte ronde un peu tordue : un muret de pierres rondes, des murs
d'enduit lilas pâle (rampe brume) tenus par des poteaux de bois, une porte
ronde, une petite fenêtre bleu pâle, et un toit de chaume lilas pointu dont
la pointe se courbe, coiffée d'un croissant de lune. Devant, un chaudron
prune où bouillonne une potion vert tendre (rampe feuillage), sa vapeur
pâle, un balai appuyé au mur et des champignons roses et lilas. Étrange,
mais mignonne. Pas de noir : les ombres vont vers le prune.

Dessinée à sa taille d'affichage (docs/12-direction-artistique.md) :
emprise de 2 × 2 tuiles (6 m), 30 pixels par mètre en hauteur, montrée à
l'échelle 1. Toile CANVAS, centre de l'emprise en ANCHOR.

Écrit dans assets/ (rangement : resources/dessins.cfg) : witch_hut.png, _damaged (trous dans
le chaume, fissures, vitre cassée), _burning (trous plus grands et suie ;
le jeu ajoute les flammes) et _ruin (muret déchiqueté, chaume effondré,
chaudron renversé ; les champignons, eux, s'en moquent). Affiche les
constantes à recopier dans scenes/entities/witch_hut.gd (zones de clic,
points du feu).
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

CANVAS = (300, 300)
ANCHOR = (150, 200)
HALF = 3.0
CX, CY = -0.45, -0.5       # centre de la hutte
R = 1.45                   # rayon du mur
WALL = 1.75
BASE = 0.45                # muret de pierres
EAVE_R, EAVE_Z = 2.0, 1.55
TIP_Z = 4.7
DOOR_ANG = math.radians(78)    # la porte, face à l'avant gauche (éclairée)
WIN_ANG = math.radians(12)     # la fenêtre, côté ombre
TAU = 2 * math.pi


def wall_point(U, V, top=WALL):
    """Un point du mur : U autour (0 à 1), V en hauteur (0 à 1). Le mur
    penche un peu et ondule."""
    ang = U * TAU
    z = V * top
    r = R * (1 + 0.04 * np.sin(3 * ang + 0.7)) * (1 - 0.05 * V)
    lx, ly = 0.12 * V, -0.06 * V
    return np.stack([CX + lx + r * np.cos(ang), CY + ly + r * np.sin(ang), z], 1)


def angdiff(a, b):
    return (a - b + math.pi) % TAU - math.pi


def walls(sc, state, top_fn=None):
    """Le mur rond : muret de pierres, enduit lilas pâle, poteaux, porte et
    fenêtre. top_fn(ang) : hauteur du haut du mur (ruine)."""
    oid = sc.new_id()

    def color(U, V, n, P):
        ang = U * TAU
        z = P[:, 2]
        lit = tr.band(n, 1)
        out = tr.ramp_colors("brume", np.clip(lit - 1, 1, 3))
        # muret de pierres rondes
        rows = np.floor(z / 0.22)
        u = (ang * R / 0.42 + 0.5 * (rows % 2)) % 1.0
        v = (z / 0.22) % 1.0
        stone = z < BASE
        sidx = np.clip(lit - 1, 0, 4)
        joint = stone & ((u < 0.12) | (v < 0.16))
        hi = stone & (v > 0.6) & (u < 0.5)
        out[stone] = tr.ramp_colors("pierre", sidx[stone])
        out[hi] = tr.ramp_colors("pierre", np.clip(sidx[hi] + 1, 0, 4))
        out[joint] = tr.ramp_colors("pierre", np.clip(sidx[joint] - 2, 0, 4))
        # poteaux de bois, un peu de travers
        post = ~stone & (np.abs(((ang + 0.12 * z) / (TAU / 7) + 0.5) % 1.0 - 0.5) * (TAU / 7) * R < 0.09)
        out[post] = tr.ramp_colors("bois", np.clip(lit[post] - 1, 0, 4))
        # la porte ronde
        dd = angdiff(ang, DOOR_ANG) * R
        door_r = 0.48
        dz = z - 0.95
        in_door = (np.abs(dd) < door_r) & (z < 0.95) | (dd ** 2 + dz ** 2 < door_r ** 2) & (z >= 0.95)
        frame = (np.abs(dd) < door_r + 0.12) & (z < 0.95) | (dd ** 2 + dz ** 2 < (door_r + 0.12) ** 2) & (z >= 0.95)
        out[frame & ~in_door] = COL["bois"][1]
        plank = ((dd + door_r) / 0.24) % 1.0
        out[in_door] = COL["lilas"][1]
        out[in_door & (plank < 0.18)] = COL["lilas"][0]
        out[in_door & (plank > 0.82)] = COL["lilas"][2]
        knob = in_door & ((dd - 0.25) ** 2 + (z - 0.75) ** 2 < 0.006)
        out[knob] = COL["automne"][3]
        if state == "burning":
            out[in_door & ((dd + 0.1) ** 2 + (z - 0.6) ** 2 < 0.05)] = tb.INSIDE
        # la fenêtre ronde
        wd = angdiff(ang, WIN_ANG) * R
        wz = z - 1.15
        w2 = wd ** 2 + wz ** 2
        out[w2 < 0.3 ** 2] = COL["bois"][0]
        glass = w2 < 0.22 ** 2
        out[glass] = COL["eau"][1]
        out[glass & (wd < 0) & (wz > 0) & (w2 > 0.006)] = COL["eau"][3]
        out[glass & ((np.abs(wd) < 0.03) | (np.abs(wz) < 0.03))] = COL["bois"][0]
        if state in ("damaged", "burning"):
            out[glass & (np.abs(wd * 1.5 - wz) < 0.05)] = tb.INSIDE
        if top_fn is not None:
            t = top_fn(ang)
            out[z > t] = 0
            out[(z > t - 0.1) & (z <= t)] = COL["pierre"][4]
        return out
    nu = int(TAU * R / 0.012)
    nv = int(WALL / 0.012)
    tr.param_surface(sc, wall_point, color, nu, nv, oid)
    return oid


def roof_point(U, V):
    """Un point du chaume : U autour, V de l'avant-toit (0) à la pointe (1).
    La pointe se courbe vers l'arrière droite."""
    ang = U * TAU
    bend_x = 0.95 * V ** 2.3
    bend_y = -0.6 * V ** 2.3
    r = EAVE_R * (1 - V) ** 1.05 * (1 + 0.05 * np.sin(4 * ang + V * 4.0)) + 0.02
    z = EAVE_Z + (TIP_Z - EAVE_Z) * (V ** 0.92) - 0.35 * V ** 3
    return np.stack([CX + 0.12 + bend_x + r * np.cos(ang), CY - 0.06 + bend_y + r * np.sin(ang), z], 1)


def thatch(sc, state):
    holes, soot = [], []
    if state == "damaged":
        holes = [(math.radians(75), 0.3, 0.32), (math.radians(15), 0.45, 0.26)]
    elif state == "burning":
        holes = [(math.radians(80), 0.26, 0.45), (math.radians(15), 0.38, 0.4), (math.radians(48), 0.62, 0.28)]
        soot = [(a, v, r + 0.9) for a, v, r in holes]
    slant = math.hypot(EAVE_R, TIP_Z - EAVE_Z)

    def color(U, V, n, P):
        ang = U * TAU
        lit = tr.band(n, -1)
        # le chaume en rangs de bottes : un bord festonné plus sombre en
        # bas de chaque rang, un reflet en haut, quelques brins
        rows = 5.5
        f = V * rows
        row = np.floor(f)
        fr = f - row
        scallop = 0.16 * np.abs(np.sin(ang * 7 + row * 1.3))
        idx = lit.copy()
        idx = np.where(fr < 0.16 + scallop, lit - 1, idx)
        idx = np.where(fr > 0.78, lit + 1, idx)
        strand = ((ang * 11 / TAU * 2 + row * 0.37 + fr * 0.15) % 1.0) < 0.1
        idx = np.where(strand & (fr >= 0.16 + scallop), lit - 1, idx)
        # un lien de prune près de la pointe
        idx = np.where(np.abs(V - 0.8) < 0.02, 0, idx)
        out = tr.ramp_colors("lilas", np.clip(idx, 0, 4))
        if tb.SNOW:
            # l'hiver : la neige sur le chaume, sauf le bord de l'avant-toit
            # (festonné) ; les rangs restent lisibles, un cran plus clairs
            edge = 0.07 + 0.04 * np.abs(np.sin(ang * 6.0))
            cover = V > edge
            snow = tr.ramp_colors("brume", np.clip(idx + 2, 2, 4))
            out[cover] = snow[cover]
            lip = cover & (V < edge + 0.025)
            out[lip] = tr.ramp_colors("brume", np.clip(idx, 1, 3))[lip]
        if holes or soot:
            # coordonnées sur le toit (m) : arc et pente
            # coordonnées sur le toit (m) : l'arc, qui se resserre vers la
            # pointe, et la pente
            Xs = angdiff(ang, 0) * EAVE_R * (1 - V)
            Y = V * slant
            h = [(angdiff(a, 0) * EAVE_R * (1 - v), v * slant, r) for a, v, r in holes]
            so = [(angdiff(a, 0) * EAVE_R * (1 - v), v * slant, r) for a, v, r in soot]
            out = tr.apply_damage(out, Xs, Y, h, so)
        return out
    nu = int(TAU * EAVE_R / 0.011)
    nv = int(slant / 0.011)
    tr.param_surface(sc, roof_point, color, nu, nv)
    fire = []
    for a, v, r in holes:
        P = roof_point(np.array([a / TAU]), np.array([v]))[0]
        fire.append(tuple(round(c) for c in sc.p(*P)))
    if state in ("intact", "damaged"):
        moon(sc)
    return fire


def moon(sc):
    """Le croissant de lune au bout de la pointe, sur une petite tige."""
    P = roof_point(np.array([0.0]), np.array([1.0]))[0]
    x, y = sc.p(*P)
    x, y = round(x), round(y)
    for k in range(6):
        sc.cv.put(x, y - k, COL["bois"][1])
    cx, cy = x + 1, y - 11
    for dy in range(-6, 7):
        for dx in range(-6, 7):
            d1 = dx * dx + dy * dy
            d2 = (dx - 3) ** 2 + (dy + 1) ** 2
            if d1 <= 30 and d2 > 20:
                c = COL["automne"][4] if dx + dy < -2 else COL["automne"][3]
                sc.cv.put(cx + dx, cy + dy, c)


def cauldron(sc, state, x=1.5, y=0.65):
    r = 0.42
    iron = tr.ramp_shade("lilas", -2)
    # trois pieds
    for k in range(3):
        a = k * TAU / 3 + 0.4
        sc.cylinder((x + 0.3 * math.cos(a), y + 0.3 * math.sin(a), 0), (x + 0.22 * math.cos(a), y + 0.22 * math.sin(a), 0.3),
                    0.04, lambda t, ang, n, P: tr.ramp_colors("lilas", np.clip(tr.band(n) - 2, 0, 4)))
    if state == "ruin":
        # renversé, couché sur le flanc, la potion répandue
        sc.face((x - 0.2, y - 0.1, 0.01), (1, 0, 0), (0, 1, 0), [(0, 0), (1.1, 0.1), (1.2, 0.9), (0.1, 1.0)],
                lambda a, b: np.where((((a - 0.6) ** 2 + (b - 0.5) ** 2) < 0.22)[:, None],
                                      np.array(COL["feuille"][2]), np.zeros(4, np.uint8)).astype(np.uint8))
        sc.ellipsoid((x, y, r * 0.85), r * 0.8, r, r * 0.85, iron)
        sc.cylinder((x + 0.25, y + 0.1, r * 0.85), (x + 0.45, y + 0.15, r * 0.85), r * 0.85,
                    lambda t, ang, n, P: tr.ramp_colors("lilas", np.clip(tr.band(n) - 2, 0, 4)),
                    lambda rho, ang, n, P: np.tile(np.array(tb.INSIDE, np.uint8), (len(rho), 1)), caps=(False, True))
        return
    zc = 0.68
    sc.ellipsoid((x, y, zc), r, r, r * 0.9, iron, zmax=zc + 0.12)
    # le bord
    sc.cylinder((x, y, zc + 0.1), (x, y, zc + 0.17), r * 0.96,
                lambda t, ang, n, P: tr.ramp_colors("lilas", np.clip(tr.band(n) - 1, 0, 4)),
                lambda rho, ang, n, P: _brew(rho, ang, P, state), caps=(False, True))
    # les braises dessous
    if state != "burning":
        for k in range(5):
            px, py = sc.p(x - 0.25 + k * 0.12, y + 0.25 - k * 0.03, 0.05)
            sc.cv.put(round(px), round(py), COL["automne"][2 + k % 2])
            sc.cv.put(round(px) + 1, round(py), COL["automne"][3])
    # la vapeur
    if state == "intact":
        for k, (dx, dz, rr) in enumerate(((0.05, 0.45, 0.17), (-0.12, 0.75, 0.14), (0.05, 1.05, 0.11), (-0.05, 1.3, 0.08))):
            sc.ellipsoid((x + dx, y - dx, zc + dz), rr, rr, rr * 0.85,
                         tr.ramp_shade("feuille" if k == 0 else "brume", 2 if k == 0 else 1, rim=False))


def _brew(rho, ang, P, state):
    out = np.empty((len(rho), 4), np.uint8)
    if state == "intact":
        out[:] = COL["feuille"][3]
        bub = (np.sin(P[:, 0] * 40) * np.sin(P[:, 1] * 37) > 0.75)
        out[bub] = COL["feuille"][4]
    else:
        out[:] = COL["feuille"][2]
    out[rho > 0.93] = COL["lilas"][3]
    return out


def mushroom(sc, x, y, h, r, ramp):
    sc.cylinder((x, y, 0), (x + 0.02, y - 0.01, h), r * 0.32,
                lambda t, ang, n, P: tr.ramp_colors("mur", np.clip(tr.band(n) + 1, 2, 4)))

    def cap(n, P):
        out = tr.ramp_colors(ramp, tr.band(n, 0))
        dots = (np.sin(P[:, 0] * 70) * np.sin(P[:, 1] * 63) > 0.8) & (n[:, 2] > 0.4)
        out[dots] = COL["mur"][4]
        return out
    sc.ellipsoid((x, y, h), r, r, r * 0.7, cap, zmin=h - 0.03)


def mushrooms(sc, rng, state):
    spots = [(-2.25, 0.8, 0.42, 0.28, "rose"), (-1.85, 1.3, 0.28, 0.19, "lilas"), (-2.5, 1.45, 0.22, 0.15, "rose"),
             (1.9, -1.7, 0.36, 0.24, "lilas"), (2.25, -1.25, 0.24, 0.16, "rose"),
             (0.2, 2.2, 0.22, 0.15, "rose"), (0.6, 2.45, 0.32, 0.21, "lilas")]
    for x, y, h, r, ramp in spots:
        mushroom(sc, x, y, h, r, ramp)


def broom(sc, state):
    if state == "ruin":
        sc.cylinder((-1.9, 1.9, 0.05), (-0.6, 2.4, 0.05), 0.035, tr.wood_side(1, grain=False))
        return
    ang = DOOR_ANG + 0.62
    x, y = CX + (R + 0.12) * math.cos(ang), CY + (R + 0.12) * math.sin(ang)
    sc.cylinder((x + 0.05, y + 0.3, 0.45), (x - 0.1, y - 0.05, 1.75), 0.035, tr.wood_side(1, grain=False))
    sc.cylinder((x + 0.1, y + 0.42, 0.0), (x + 0.05, y + 0.3, 0.5), 0.13,
                lambda t, ang_, n, P: tr.ramp_colors("sable", np.clip(tr.band(n) + ((ang_ * 6) % 1.0 < 0.3) * -1, 0, 4)),
                r1=0.06)


def hut(state="intact", seed=3):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    pad = sc.pad(HALF, lit=3, seed=6)
    if state != "ruin":
        tb.cast_shadow(sc.cv, [(CX + R * math.cos(a), CY + R * math.sin(a)) for a in np.linspace(0, TAU, 16)],
                       [(CX + 0.12 + EAVE_R * math.cos(a), CY + EAVE_R * math.sin(a), EAVE_Z) for a in np.linspace(-1.6, 0.2, 6)]
                       + [(CX + 0.9, CY - 0.6, TIP_Z - 0.3)],
                       clip=pad, color=COL["sable"][2])
    wid = walls(sc, state)
    fire = thatch(sc, state)
    cauldron(sc, state)
    broom(sc, state)
    mushrooms(sc, rng, state)
    if state in ("damaged", "burning"):
        wm = sc.id == wid
        tb.cracks(sc.cv, wm, 4 if state == "damaged" else 7, rng, length=(5, 10))
    if state == "burning":
        wm = sc.id == wid
        px, py = sc.p(CX + R, CY + R * 0.3, 1.0)
        tb.soot(sc.cv, wm, px, py, 40, rng, 0.5)
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc, fire


def ruin(seed=9):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    sc.pad(HALF, lit=3, seed=6)
    # le sol de la hutte, jonché
    jag = tr.jagged(4, 0.35, 0.75, step=0.3, n=30)

    def top(ang):
        t = jag(ang * R)
        return np.where(np.abs(angdiff(ang, DOOR_ANG)) < 0.35, 0.12, t)
    walls(sc, "ruin", top_fn=top)
    pal = [COL["lilas"][2], COL["lilas"][3], COL["lilas"][1], COL["brume"][3], tb.SOOT, COL["bois"][1]]
    tr.rubble(sc, CX, CY, 1.3, rng, pal, density=110)
    tr.rubble(sc, CX + 1.4, CY + 0.6, 0.6, rng, pal, density=90)
    for (x0, y0, x1, y1) in ((-1.6, -0.9, 0.4, 0.1), (-0.9, -1.6, 0.2, 0.6)):
        sc.cylinder((x0, y0, 0.55), (x1, y1, 0.45), 0.07, tr.wood_side(-1), tr.log_end())
    cauldron(sc, "ruin")
    broom(sc, "ruin")
    mushrooms(sc, rng, "ruin")
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc


def main():
    imgs, fires = {}, {}
    for state in ("intact", "damaged", "burning"):
        imgs[state], fires[state] = hut(state)
    imgs["ruin"] = ruin()
    names = {"intact": "witch_hut.png", "damaged": "witch_hut_damaged.png",
             "burning": "witch_hut_burning.png", "ruin": "witch_hut_ruin.png"}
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
        path = sys.argv[sys.argv.index("--sheet") + 1]
        order = ["intact", "damaged", "burning", "ruin"]
        labels = ["intacte", "endommagée", "en feu", "ruine"]
        tb.sheet([imgs[k].image() for k in order], labels).save(path)


if __name__ == "__main__":
    main()
