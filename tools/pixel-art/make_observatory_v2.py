"""L'observatoire (#78) au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_observatory_v2.py [--sheet APERCU.png]

Une tour ronde de pierre claire, au soubassement plus sombre, coiffée d'une
coupole d'ardoises bleues (rampe eau) aux nervures dorées. La coupole est
fendue : l'astronome y pointe une longue lunette de laiton vers le ciel.
Une porte ronde, des fenêtres en arc, une frise d'étoiles sous la corniche,
une étoile d'or au sommet. Devant : une sphère armillaire sur son socle, une
table où une carte du ciel est étalée. Pas de noir : les ombres vont vers le
prune.

Dessiné à sa taille d'affichage (docs/12-direction-artistique.md) : emprise
de 3 × 3 tuiles (9 m), 30 pixels par mètre en hauteur, montré à l'échelle 1.
Toile CANVAS, centre de l'emprise en ANCHOR.

Écrit dans assets/ (rangement : resources/dessins.cfg) : observatory.png, _damaged (ardoises
arrachées, fissures, vitres cassées), _burning (trous plus grands et suie ;
le jeu ajoute les flammes) et _ruin (tour décapitée, coupole éventrée au
sol, lunette tombée). Affiche les constantes à recopier dans
scenes/entities/observatory.gd (zones de clic, points du feu).

Ce qui bouge (demande du PO du 25/12) : la lunette qui monte et descend dans
la fente, les cercles de la sphère armillaire qui tournent, l'étoile du
sommet qui scintille. Intact et endommagé, le dessin les laisse de côté ; ils
sont tirés en bandes motion_lunette, motion_armillary et motion_star_glint,
que le jeu pose par-dessus (scenes/entities/building_motion.gd). En feu et en
ruine, tout est figé dans le dessin. observatory_article.png est l'image
complète de l'encyclopédie.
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
from make_motion import write_strip  # noqa: E402
from twinbee import COL  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

CANVAS = (440, 480)
ANCHOR = (220, 350)
HALF = 4.5                     # demi-emprise (m)
CX, CY = -0.7, -0.7            # centre de la tour
R = 2.6                        # rayon du mur
WALL = 5.4                     # hauteur du mur
PLINTH = 0.8
DOME_R = 2.75
DOME_H = 2.55
DOOR_ANG = math.radians(62)    # la porte, face éclairée (avant gauche)
SLIT_ANG = math.radians(88)    # la fente de la coupole et la lunette
WINDOWS = ((math.radians(102), 1.95), (math.radians(20), 1.95), (math.radians(-14), 1.95),
           (math.radians(42), 3.6), (math.radians(82), 3.6), (math.radians(3), 3.6))
TAU = 2 * math.pi
# la lunette : hauteur visée, en degrés, une image par cran
TILTS = tuple(range(24, 56, 2))
TILT_REST = 38
SPINS = 24                     # images d'un tour de la sphère armillaire
GLINTS = (3, 6, 9, 6, 3)       # l'éclat de l'étoile : longueur des rayons (px)


def angdiff(a, b):
    return (a - b + math.pi) % TAU - math.pi


def star(da, db, r):
    """Une étoile à cinq branches de rayon r, centrée en (0, 0)."""
    ang = np.arctan2(da, db)
    d = np.hypot(da, db)
    k = np.abs(((ang / (TAU / 5)) + 0.5) % 1.0 - 0.5) * 2      # 0 à la pointe, 1 au creux
    return d < r * (1.0 - 0.58 * k)


def tower(sc, state, top_fn=None):
    """Le mur rond de pierre : soubassement, porte, fenêtres, frise."""
    oid = sc.new_id()
    broken = state in ("damaged", "burning")

    def side(t, _a, n, P):
        z = P[:, 2]
        # l'angle dans l'emprise : celui du cylindre part d'un axe quelconque
        ang = np.arctan2(P[:, 1] - CY, P[:, 0] - CX)
        lit = tr.band(n, 0)
        s = ang * R
        # l'appareil de pierres, décalé d'un rang sur l'autre
        h, w = 0.5, TAU * R / 18
        row = np.floor(z / h)
        u = (s / w + 0.5 * (row % 2)) % 1.0
        v = (z / h) % 1.0
        cell = np.floor(s / w + 0.5 * (row % 2))
        tone = ((np.sin(cell * 12.9 + row * 78.2) * 43758.5) % 1.0)
        idx = np.clip(lit, 1, 3) + np.where(tone > 0.86, 1, 0) - np.where(tone < 0.1, 1, 0)
        idx = np.where((u > 0.12) & (u < 0.55) & (v > 0.68) & (v < 0.86), idx + 1, idx)
        idx = np.where((u < 0.07) | (v < 0.1), np.clip(lit, 1, 3) - 1, idx)
        out = tr.ramp_colors("mur", np.clip(idx, 0, 4))
        base = z < PLINTH
        out[base] = tr.ramp_colors("pierre", np.clip(idx - 1, 0, 4))[base]
        ledge = (z >= PLINTH) & (z < PLINTH + 0.1)
        out[ledge] = tr.ramp_colors("pierre", np.clip(lit + 1, 0, 4))[ledge]
        # la frise bleue aux étoiles d'or
        frieze = (z > WALL - 0.85) & (z < WALL - 0.2)
        out[frieze] = tr.ramp_colors("eau", np.clip(lit - 1, 0, 3))[frieze]
        step = TAU / 14
        fa = (((ang / step) + 0.5) % 1.0 - 0.5) * step * R
        gold = frieze & star(fa, z - (WALL - 0.53), 0.25)
        out[gold] = tr.ramp_colors("automne", np.clip(lit + 1, 2, 4))[gold]
        # les fenêtres en arc
        for i, (wa, zc) in enumerate(WINDOWS):
            dd = angdiff(ang, wa) * R
            dz = z - zc
            hw, hh = 0.32, 0.5
            inside = (np.abs(dd) < hw) & (dz > -hh) & (dz < 0.2) | (dd ** 2 + (dz - 0.2) ** 2 < hw ** 2) & (dz >= 0.2)
            f = 0.12
            frame = (np.abs(dd) < hw + f) & (dz > -hh - f) & (dz < 0.2) \
                | (dd ** 2 + (dz - 0.2) ** 2 < (hw + f) ** 2) & (dz >= 0.2)
            out[frame & ~inside] = tr.ramp_colors("pierre", np.clip(lit + 1, 1, 4))[frame & ~inside]
            out[inside] = COL["eau"][1]
            out[inside & (dd + dz < 0.05)] = COL["eau"][3]
            out[inside & ((np.abs(dd) < 0.035) | (np.abs(dz) < 0.035))] = COL["bois"][0]
            if broken and i in (0, 3, 5):
                out[inside & (np.abs(dd * 1.4 - dz) < 0.09)] = tb.INSIDE
        # la porte ronde, sous son arc de pierre
        dd = angdiff(ang, DOOR_ANG) * R
        dz = z - 1.35
        hw = 0.62
        door = (np.abs(dd) < hw) & (dz < 0) | (dd ** 2 + dz ** 2 < hw ** 2) & (dz >= 0)
        frame = (np.abs(dd) < hw + 0.2) & (dz < 0) | (dd ** 2 + dz ** 2 < (hw + 0.2) ** 2) & (dz >= 0)
        out[frame & ~door] = tr.ramp_colors("pierre", np.clip(lit + 1, 1, 4))[frame & ~door]
        plank = ((dd + hw) / 0.25) % 1.0
        out[door] = COL["bois"][2]
        out[door & (plank < 0.18)] = COL["bois"][0]
        out[door & (plank > 0.8)] = COL["bois"][3]
        out[door & ((np.abs(z - 0.45) < 0.06) | (np.abs(z - 1.3) < 0.06))] = COL["automne"][3]
        out[door & ((dd - 0.36) ** 2 + (z - 0.88) ** 2 < 0.008)] = COL["automne"][4]
        if state == "burning":
            out[door & ((dd + 0.1) ** 2 + (z - 1.0) ** 2 < 0.09)] = tb.INSIDE
        if top_fn is not None:
            tt = top_fn(ang)
            out[z > tt] = 0
            out[(z > tt - 0.14) & (z <= tt)] = COL["pierre"][4]
        return out
    sc.cylinder((CX, CY, 0), (CX, CY, WALL), R, side, oid=oid)
    return oid


def cornice(sc):
    """La corniche de pierre, un peu plus large que le mur."""
    def side(t, ang, n, P):
        lit = tr.band(n, 1)
        teeth = ((ang * 28 / TAU) % 1.0 < 0.5) & (t < 0.45)
        return tr.ramp_colors("pierre", np.clip(lit - teeth, 0, 4))
    sc.cylinder((CX, CY, WALL - 0.18), (CX, CY, WALL + 0.14), DOME_R + 0.12, side,
                lambda rho, ang, n, P: np.tile(np.array(COL["pierre"][3], np.uint8), (len(rho), 1)))


def dome(sc, state):
    """La coupole : ardoises en écailles, nervures d'or, la fente ouverte."""
    holes, soot = [], []
    if state == "damaged":
        holes = [(math.radians(45), 0.42, 0.34), (math.radians(4), 0.6, 0.3)]
    elif state == "burning":
        holes = [(math.radians(45), 0.4, 0.55), (math.radians(4), 0.62, 0.5), (math.radians(-22), 0.35, 0.35)]
        soot = [(a, v, r + 1.0) for a, v, r in holes]
    z0 = WALL + 0.14

    def point(U, V):
        ang = U * TAU
        phi = V * math.pi / 2
        r = DOME_R * np.cos(phi)
        return np.stack([CX + r * np.cos(ang), CY + r * np.sin(ang), z0 + DOME_H * np.sin(phi)], 1)

    def color(U, V, n, P):
        ang = U * TAU
        lit = tr.band(n, 0)
        r = DOME_R * np.cos(V * math.pi / 2)
        row = np.floor(V * 9)
        fr = V * 9 - row
        # des écailles rondes, moins nombreuses vers le sommet
        count = np.maximum(8, np.round(34 * np.cos((row + 0.5) / 9 * math.pi / 2)))
        fu = (ang / TAU * count + 0.5 * (row % 2)) % 1.0
        scale = 0.42 * (1 - np.sqrt(np.clip(1 - (2 * fu - 1) ** 2, 0, 1)))
        idx = np.where(fr < 0.16 + scale, lit - 1, lit)
        idx = np.where((fr > 0.72) & (np.abs(fu - 0.4) < 0.2), lit + 1, idx)
        out = tr.ramp_colors("eau", np.clip(idx, 0, 4))
        # les nervures d'or, écartées de la fente
        rel = angdiff(ang, SLIT_ANG)
        k = (rel / (TAU / 8) + 0.5) % 1.0 - 0.5
        rib = (np.abs(k) * (TAU / 8) * r < 0.075) & (np.abs(rel) > 0.3)
        out[rib] = tr.ramp_colors("automne", np.clip(lit + 1, 1, 4))[rib]
        ring = V < 0.045
        out[ring] = tr.ramp_colors("automne", np.clip(lit, 1, 4))[ring]
        # la fente : l'intérieur sombre, bordé d'or
        w = np.abs(rel) * r
        front = np.abs(rel) < 1.2
        slit = front & (w < 0.42) & (V > 0.12) & (V < 0.93)
        edge = front & (w < 0.55) & (V > 0.075) & (V < 0.96) & ~slit
        out[edge] = tr.ramp_colors("automne", np.clip(lit + 1, 2, 4))[edge]
        out[slit] = tb.INSIDE
        out[slit & (V < 0.2)] = COL["lilas"][0]
        if holes:
            X = angdiff(ang, SLIT_ANG) * r
            Y = V * DOME_R * 1.5
            h = [(angdiff(a, SLIT_ANG) * DOME_R * math.cos(v * math.pi / 2), v * DOME_R * 1.5, q) for a, v, q in holes]
            so = [(angdiff(a, SLIT_ANG) * DOME_R * math.cos(v * math.pi / 2), v * DOME_R * 1.5, q) for a, v, q in soot]
            out = tr.apply_damage(out, X, Y, h, so)
        return out
    tr.param_surface(sc, point, color, int(TAU * DOME_R / 0.012), int(DOME_R * 1.6 / 0.012))
    fire = []
    for a, v, _ in holes:
        P = point(np.array([a / TAU]), np.array([v]))[0]
        fire.append(tuple(round(c) for c in sc.p(*P)))
    # l'étoile d'or au sommet
    if state != "burning":
        top = z0 + DOME_H
        sc.cylinder((CX, CY, top - 0.05), (CX, CY, top + 0.45), 0.05, brass(0))
        px, py = sc.p(CX, CY, top + 0.72)
        for dy in range(-12, 13):
            for dx in range(-12, 13):
                if star(np.array([dx]), np.array([-dy]), 11.0)[0]:
                    sc.cv.put(round(px) + dx, round(py) + dy, COL["automne"][4 if dx + dy < 1 else 3])
    return fire


def brass(shift=0):
    return lambda t, ang, n, P: tr.ramp_colors("automne", np.clip(tr.band(n, shift + 1), 0, 4))


def dark_end(rho, ang, n, P):
    out = np.tile(np.array(COL["eau"][3], np.uint8), (len(rho), 1))
    out[rho > 0.7] = COL["automne"][4]
    out[(rho < 0.45) & (np.cos(ang) > 0.2)] = COL["eau"][4]
    return out


def tube(sc, base, d, length, r=0.24):
    """La lunette : trois tubes de laiton emboîtés, cerclés de prune."""
    d = np.array(d, float)
    d /= np.linalg.norm(d)
    p = np.array(base, float)
    for k, (a, b, q) in enumerate(((0.0, 0.42, 0.72), (0.38, 0.75, 0.86), (0.7, 1.0, 1.0))):
        def side(t, ang, n, P, k=k):
            out = tr.ramp_colors("automne", np.clip(tr.band(n, 1), 0, 4))
            ring = (t > 0.88) | ((k == 2) & (t < 0.12))
            out[ring] = tr.ramp_colors("lilas", np.clip(tr.band(n, 0), 0, 3))[ring]
            return out
        sc.cylinder(p + d * length * a, p + d * length * b, r * q, side, dark_end)


def lunette(sc, tilt=TILT_REST):
    """La lunette pivote dans le plan de la fente ; tilt : hauteur visée (°)."""
    ux, uy = math.cos(SLIT_ANG), math.sin(SLIT_ANG)
    flat, up = math.cos(math.radians(tilt)), math.sin(math.radians(tilt))
    tube(sc, (CX + ux * 1.35, CY + uy * 1.35, WALL + 1.25), (ux * flat, uy * flat, up), 3.3, 0.33)


def armillary(sc, state, x=3.2, y=1.6, spin=0.0):
    """La sphère armillaire sur son socle de pierre : des cercles de laiton
    autour d'un globe bleu. spin : le tour des cercles (radians), None sans eux."""
    stone = lambda t, ang, n, P: tr.ramp_colors("pierre", np.clip(tr.band(n, 0), 0, 4))
    top = lambda rho, ang, n, P: np.tile(np.array(COL["pierre"][4], np.uint8), (len(rho), 1))
    sc.cylinder((x, y, 0), (x, y, 0.18), 0.5, stone, top)
    if state == "ruin":
        sc.cylinder((x, y, 0.18), (x, y, 0.5), 0.26, stone, top)
        cx, cy, cz = x - 0.9, y + 0.75, 0.4
    else:
        sc.cylinder((x, y, 0.18), (x, y, 0.8), 0.26, stone, top)
        sc.cylinder((x, y, 0.8), (x, y, 1.0), 0.07, brass(0))
        cx, cy, cz = x, y, 1.55
    r = 0.55 if state != "ruin" else 0.42
    sc.ellipsoid((cx, cy, cz), 0.2, 0.2, 0.2, tr.ramp_shade("eau", 1))
    if spin is None:
        return
    c, s = math.cos(spin), math.sin(spin)
    for ax, ay, az in ((0.25, 0.1, 1.0), (1.0, -0.35, 0.25), (0.45, 1.0, -0.35)):
        ax = (ax * c - ay * s, ax * s + ay * c, az)
        u = np.array(ax) / np.linalg.norm(ax)
        e1 = np.cross(u, (0.0, 0.0, 1.0) if abs(u[2]) < 0.9 else (1.0, 0.0, 0.0))
        e1 /= np.linalg.norm(e1)
        e2 = np.cross(u, e1)
        a = np.linspace(0, TAU, 500)
        for q in (-0.03, 0.0, 0.03):
            P = np.array((cx, cy, cz)) + r * (np.cos(a)[:, None] * e1 + np.sin(a)[:, None] * e2) + q * u
            sc.splat(P, tr.ramp_colors("automne", np.where(P[:, 2] > cz, 4, 2)), sc.new_id())


def table(sc, state, x0=-3.2, y0=2.5):
    """Une table basse et la carte du ciel étalée."""
    w, d, h = 1.7, 0.95, 0.72
    if state == "ruin":
        sc.box(x0, x0 + w, y0, y0 + d, 0.0, 0.1, COL["bois"][2], COL["bois"][1], COL["bois"][0])
        return
    for (a, b) in ((0.05, 0.05), (w - 0.17, 0.05), (0.05, d - 0.17), (w - 0.17, d - 0.17)):
        sc.wood_box(x0 + a, x0 + a + 0.12, y0 + b, y0 + b + 0.12, 0, h, lit=2)
    sc.wood_box(x0, x0 + w, y0, y0 + d, h, h + 0.1)

    def chart(a, b):
        out = np.tile(np.array(COL["mur"][4], np.uint8), (len(a), 1))
        sky = (a > 0.08) & (a < 1.17) & (b > 0.08) & (b < 0.6)
        out[sky] = COL["eau"][0]
        for sx, sy in ((0.25, 0.25), (0.45, 0.45), (0.66, 0.2), (0.85, 0.42), (1.05, 0.27)):
            out[(np.abs(a - sx) + np.abs(b - sy)) < 0.07] = COL["automne"][4]
        return out
    sc.face((x0 + 0.2, y0 + 0.13, h + 0.11), (1, 0, 0), (0, 1, 0), [(0, 0), (1.25, 0), (1.25, 0.68), (0, 0.68)], chart)


def path(sc):
    """Les dalles qui mènent à la porte."""
    ux, uy = math.cos(DOOR_ANG), math.sin(DOOR_ANG)
    oid = sc.new_id(outline=False)
    for k in range(3):
        x, y = CX + ux * (R + 0.5 + k * 0.85), CY + uy * (R + 0.5 + k * 0.85)
        sc.cylinder((x, y, 0.0), (x, y, 0.05), 0.4 - 0.03 * k,
                    lambda t, ang, n, P: tr.ramp_colors("pierre", np.full(len(t), 2)),
                    lambda rho, ang, n, P: tr.ramp_colors("pierre", np.where(rho > 0.82, 3, 4)), oid=oid)


def observatory(state="intact", seed=5, tilt=TILT_REST, spin=0.0):
    """tilt et spin : la pose de la lunette et de la sphère, None sans elles."""
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    pad = sc.pad(HALF, lit=3, seed=8)
    path(sc)
    tb.cast_shadow(sc.cv, [(CX + R * math.cos(a), CY + R * math.sin(a)) for a in np.linspace(0, TAU, 20)],
                   [(CX + DOME_R * math.cos(a), CY + DOME_R * math.sin(a), WALL) for a in np.linspace(-1.6, 0.4, 8)]
                   + [(CX, CY, WALL + DOME_H)], clip=pad, color=COL["sable"][2])
    wid = tower(sc, state)
    cornice(sc)
    fire = dome(sc, state)
    if tilt is not None:
        lunette(sc, tilt)
    armillary(sc, state, spin=spin)
    table(sc, state)
    wm = sc.id == wid
    if state == "damaged":
        tb.cracks(sc.cv, wm, 8, rng, length=(8, 16))
    elif state == "burning":
        tb.cracks(sc.cv, wm, 11, rng)
        for a, z in ((math.radians(82), 3.9), (math.radians(3), 3.9), (DOOR_ANG, 2.0)):
            px, py = sc.p(CX + R * math.cos(a), CY + R * math.sin(a), z)
            tb.soot(sc.cv, wm, px, py - 8, 36, rng, 0.55)
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc, fire


def ruin(seed=12):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    sc.pad(HALF, lit=3, seed=8)
    path(sc)
    jag = tr.jagged(6, 0.9, 1.5, step=0.55, n=40)
    # l'intérieur du fond, puis l'extérieur : la même tour, coupée
    sc.cylinder((CX, CY, 0.0), (CX, CY, 0.04), R - 0.05,
                lambda t, ang, n, P: tr.ramp_colors("sable", np.full(len(t), 1)),
                lambda rho, ang, n, P: tr.ramp_colors("sable", np.where((np.sin(P[:, 0] * 31) * np.sin(P[:, 1] * 27)) > 0.7, 1, 2)))

    def inner(t, _a, n, P):
        ang = np.arctan2(P[:, 1] - CY, P[:, 0] - CX)
        out = tr.ramp_colors("mur", np.clip(1 + (tr.band(-n) > 2), 0, 3))
        joint = ((P[:, 2] / 0.5) % 1.0 < 0.1)
        out[joint] = COL["mur"][0]
        out[P[:, 2] > jag((ang % TAU) * R)] = 0
        return out
    sc.cylinder((CX, CY, 0), (CX, CY, 2.6), R - 0.22, inner, caps=(False, False))
    tower(sc, "ruin", lambda ang: np.where(np.abs(angdiff(ang, DOOR_ANG)) * R < 0.95, 0.7, jag((ang % TAU) * R)))
    pal = [COL["eau"][1], COL["eau"][2], COL["eau"][0], COL["pierre"][3], COL["mur"][3], COL["mur"][4], COL["automne"][2]]
    for x, y, r in ((CX - 0.3, CY - 0.2, 1.3), (CX + 1.0, CY - 1.0, 0.8), (2.6, -1.6, 1.0), (-2.6, 2.6, 0.7), (0.4, 3.1, 0.8)):
        tr.rubble(sc, x, y, r, rng, pal)

    # un morceau de coupole, posé de travers, et la lunette tombée
    def shell(n, P):
        out = tr.ramp_colors("eau", np.clip(tr.band(n, 0), 0, 4))
        a = np.arctan2(P[:, 1] - 2.0, P[:, 0] - 1.7)
        rib = np.abs(((a / (TAU / 6)) + 0.5) % 1.0 - 0.5) < 0.05
        out[rib] = COL["automne"][3]
        out[P[:, 2] < 0.25 + 0.18 * np.sin(a * 7)] = 0
        return out
    sc.ellipsoid((1.7, 0.9 + 1.1, 0.0), 1.05, 1.05, 0.95, shell, zmin=0.0)
    tube(sc, (-1.6, 3.6, 0.3), (1.0, 0.12, 0.06), 2.2, 0.24)
    armillary(sc, "ruin", 3.4, 0.3)
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc


def moving(bare, **pose):
    """Ce que la pose change au dessin nu `bare` : le morceau et son contour."""
    full = observatory(**{"tilt": None, "spin": None, **pose})[0].cv.a
    out = full.copy()
    out[(full == bare).all(axis=2)] = 0
    return out


def glint(length):
    """Un éclat à quatre branches sur l'étoile du sommet."""
    cv = tb.Canvas(*CANVAS, ANCHOR)
    px, py = cv.p(CX, CY, WALL + 0.14 + DOME_H + 0.72)
    px, py = round(px) - 3, round(py) - 3
    for d in range(-length, length + 1):
        wide = 1 if abs(d) <= length // 4 else 0
        for q in range(-wide, wide + 1):
            for dx, dy in ((d, q), (q, d)):
                cv.put(px + dx, py + dy, COL["mur"][4])
    return cv.a


def strips():
    """Les bandes de ce qui bouge ; rend l'image complète de l'article."""
    bare = observatory(tilt=None, spin=None)[0].cv.a
    article = Image.fromarray(bare, "RGBA")
    for name, frames, rest in (
            ("motion_lunette", [moving(bare, tilt=t) for t in TILTS], TILTS.index(TILT_REST)),
            ("motion_armillary", [moving(bare, spin=TAU * k / SPINS) for k in range(SPINS)], 0),
            ("motion_star_glint", [np.zeros_like(bare)] + [glint(n) for n in GLINTS], 0)):
        print("%s : Vector2(%d.0, %d.0), %d images" % (name, *write_strip(name, frames, (0, 0)), len(frames)))
        article.alpha_composite(Image.fromarray(frames[rest], "RGBA"))
    article.save(OUT / "observatory_article.png")


def main():
    imgs, fires = {}, {}
    for state in ("intact", "damaged", "burning"):
        imgs[state], fires[state] = observatory(state)
    imgs["ruin"] = ruin()
    names = {"intact": "observatory.png", "damaged": "observatory_damaged.png",
             "burning": "observatory_burning.png", "ruin": "observatory_ruin.png"}
    for k, n in names.items():
        drawn = imgs[k] if k in ("burning", "ruin") else observatory(k, tilt=None, spin=None)[0]
        drawn.image().save(OUT / n)
    strips()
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
