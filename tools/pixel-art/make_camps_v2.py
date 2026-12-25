"""Les camps de récolte (#135) au nouveau style (décors façon Pop'n TwinBee).

    python3 -B tools/pixel-art/make_camps_v2.py [--sheet APERCU.png]

Deux camps sur le même plan : un appentis ouvert sur l'avant (quatre
poteaux, un fond et un côté en planches, un toit en bardeaux de bois en
écailles qui descend vers l'avant), sur un sol de terre battue clair.

- le camp de bûcherons : sous l'appentis un chevalet et sa bûche ; devant,
  une pile de bûches aux coupes claires, un billot et sa hache, des copeaux ;
- le camp de mineurs : sous l'appentis des caisses et une lanterne ; devant,
  un chariot plein d'or, un tas de pierres rondes, un petit tas d'or, une
  pioche et une pelle appuyées au poteau.

Pas de noir : le bois va vers le prune, la pierre vers le gris lilas.

Dessinés à leur taille d'affichage (docs/12-direction-artistique.md) :
emprise de 3 × 3 tuiles (9 m), 30 pixels par mètre en hauteur, montrés à
l'échelle 1. Toile CANVAS, centre de l'emprise en ANCHOR.

Écrit dans assets/ (rangement : resources/dessins.cfg) : lumber_camp.png et mining_camp.png,
avec _damaged (bardeaux arrachés, fissures), _burning (trous plus grands et
suie ; le jeu ajoute les flammes) et _ruin (poteaux calcinés, toit effondré,
débris). Affiche les constantes à recopier dans scenes/entities/camp.gd
(zones de clic, points du feu).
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

CANVAS = (420, 340)
ANCHOR = (210, 230)
HALF = 4.5                # demi-emprise (m)
# L'appentis : poteaux aux coins de [X0, X1] × [Y0, Y1].
X0, X1, Y0, Y1 = -3.4, 1.0, -3.5, -0.6
POST = 0.13               # demi-côté d'un poteau
Z_FRONT, Z_BACK = 2.35, 3.25
OVER = 0.45               # débord du toit


def roof_z(y):
    """Hauteur du dessus du toit au-dessus de l'ordonnée y."""
    t = (Y1 + OVER - y) / (Y1 - Y0 + 2 * OVER)
    return Z_FRONT + (Z_BACK - Z_FRONT) * t


def shed(sc, state, rng):
    """L'appentis : fond, côté, poteaux, toit. Rend le masque du toit."""
    wood = sc.new_id()
    # fond (face -y vue de l'intérieur) et côté gauche (face -x vue de
    # l'intérieur), en planches
    zb = Z_BACK - 0.1
    if state != "ruin":
        back = tr.cut_above(tb.planks_motif("bois", 3, 0.34), lambda a: np.full(len(a), zb))
        side = tr.cut_above(tb.planks_motif("bois", 2, 0.34), lambda a: roof_z(Y1 - a) - 0.15)
        sc.face((X0, Y0, 0), (1, 0, 0), (0, 0, 1), [(0, 0), (X1 - X0, 0), (X1 - X0, zb), (0, zb)], back, wood)
        sc.face((X0, Y1, 0), (0, -1, 0), (0, 0, 1), [(0, 0), (Y1 - Y0, 0), (Y1 - Y0, zb), (0, zb)],
                side, wood)
    # poteaux
    heights = {}
    for x in (X0, X1):
        for y in (Y0, Y1):
            h = roof_z(y) - 0.12
            if state == "ruin":
                h = rng.uniform(0.5, 1.6)
            heights[(x, y)] = h
            pid = sc.wood_box(x - POST, x + POST, y - POST, y + POST, 0, h)
            if state in ("burning", "ruin"):
                _char(sc, pid, rng)
    if state == "ruin":
        return None
    # poutre sous l'avant-toit
    sc.wood_box(X0 - 0.2, X1 + 0.2, Y1 - 0.12, Y1 + 0.12, Z_FRONT - 0.32, Z_FRONT - 0.1, lit=2)
    # toit en bardeaux
    holes, soot = [], []
    if state == "damaged":
        holes = [(-2.4, -1.2, 0.5), (0.2, -2.6, 0.45)]
    elif state == "burning":
        holes = [(-2.3, -1.3, 0.8), (0.1, -2.5, 0.75)]
        soot = [(x, y, r + 1.4) for x, y, r in holes]
    depth = Y1 - Y0 + 2 * OVER
    rise = Z_BACK - Z_FRONT
    slope = math.hypot(depth, rise)
    B = (0, -depth / slope, rise / slope)
    xa, xb = X0 - OVER, X1 + OVER

    def to_xyz(a, b):
        return xa + a, Y1 + OVER - b * depth / slope
    motif = tr.roof_damage(tb.tiles_motif("bois", 3, width=0.55, row=0.4), to_xyz, holes, soot)
    rid = sc.new_id()
    roof = sc.face((xa, Y1 + OVER, Z_FRONT), (1, 0, 0), B,
                   [(0, 0), (xb - xa, 0), (xb - xa, slope), (0, slope)], motif, rid)
    # épaisseur du toit : la rive avant et la rive droite
    sc.face((xa, Y1 + OVER, 0), (1, 0, 0), (0, 0, 1),
            [(0, Z_FRONT - 0.16), (xb - xa, Z_FRONT - 0.16), (xb - xa, Z_FRONT), (0, Z_FRONT)],
            tb.solid(COL["bois"][2]), rid)
    sc.face((xb, Y1 + OVER, Z_FRONT - 0.16), (0, -depth / slope, rise / slope), (0, 0, 1),
            [(0, 0), (slope, 0), (slope, 0.16), (0, 0.16)], tb.solid(COL["bois"][1]), rid)
    fire = [tuple(round(v) for v in sc.p(x, y, roof_z(y))) for x, y, _ in holes]
    return roof, fire


def _char(sc, oid, rng):
    """Noircit (vers le prune) les pixels d'un objet."""
    ys, xs = np.nonzero(sc.id == oid)
    for y, x in zip(ys, xs):
        if rng.random() < 0.55:
            sc.cv.a[y, x] = tb.shade(tuple(sc.cv.a[y, x]), 1)


def log(sc, x0, y0, x1, y1, z, r, oid=None, shift=0):
    """Une bûche couchée de (x0, y0) à (x1, y1), coupe visible au bout 1."""
    return sc.cylinder((x0, y0, z + r), (x1, y1, z + r), r, tr.wood_side(shift), tr.log_end(),
                       oid=oid, caps=(False, True))


def lumber_props(sc, state, rng):
    # sous l'appentis : un chevalet et sa bûche
    for x in (-2.6, -1.2):
        for s in (-1, 1):
            p0 = (x, -1.35 + 0.35 * s, 0)
            p1 = (x, -1.35 - 0.15 * s, 0.85)
            sc.cylinder(p0, p1, 0.05, tr.wood_side(0, grain=False))
    if state != "ruin":
        log(sc, -3.0, -1.35, -0.6, -1.35, 0.72, 0.2)
    # la pile de bûches, coupes vers l'avant gauche (face +y)
    pile = [(-3.3, 0), (-2.72, 0), (-2.14, 0), (-1.56, 0), (-3.01, 1), (-2.43, 1), (-1.85, 1), (-2.72, 2), (-2.14, 2)]
    if state == "damaged":
        pile = pile[:7] + [(-2.43, 2)]
    if state in ("burning",):
        pile = pile[:7]
    if state == "ruin":
        pile = [(-3.3, 0), (-2.72, 0), (-1.56, 0), (-3.01, 1)]
    r = 0.29
    for x, row in pile:
        log(sc, x, 0.5, x, 2.9 - 0.06 * row, row * 0.5, r)
    if state == "ruin":
        # bûches éparses
        log(sc, -0.6, 2.2, 1.6, 3.4, 0, 0.26)
        log(sc, 2.6, -0.3, 3.0, 2.0, 0, 0.24)
    else:
        # deux bûches posées à côté
        log(sc, -0.9, 1.0, -0.4, 3.2, 0, 0.27)
    # le billot et sa hache
    bx, by = 1.9, 1.7
    sc.cylinder((bx, by, 0), (bx, by, 0.62), 0.42, tr.wood_side(0), tr.log_end(4))
    if state != "ruin":
        # manche planté de biais, fer dans le billot
        sc.cylinder((bx - 0.05, by + 0.05, 0.6), (bx - 0.55, by + 0.45, 1.35), 0.05, tr.wood_side(1, grain=False))
        sc.box(bx - 0.08, bx + 0.12, by - 0.2, by + 0.18, 0.56, 0.82,
               COL["pierre"][4], COL["pierre"][3], COL["pierre"][1])
    # copeaux
    for _ in range(14):
        a = rng.random() * 6.28
        d = 0.55 + rng.random() * 0.8
        x, y = bx + math.cos(a) * d, by + math.sin(a) * d
        px, py = sc.p(x, y, 0)
        c = rng.choice((COL["automne"][4], COL["automne"][3], COL["sable"][4]))
        for dx in range(rng.choice((2, 3))):
            sc.cv.put(round(px) + dx, round(py), c)


def stone_heap(sc, x, y, rng, n=14, ramp="pierre", size=(0.22, 0.36), spread=0.85, shift=0, z0=0.0):
    """Un tas de pierres rondes (ou de pépites d'or)."""
    stones = []
    for i in range(n):
        a = rng.random() * 6.28
        d = (rng.random() ** 0.8) * spread
        r = rng.uniform(*size)
        z = z0 + (1 - d / spread) * spread * 0.55
        stones.append((x + d * math.cos(a), y + d * math.sin(a), z, r))
    for sx, sy, sz, r in sorted(stones, key=lambda s: s[2]):
        sc.ellipsoid((sx, sy, sz + r * 0.6), r, r * 0.9, r * 0.7, tr.ramp_shade(ramp, shift), zmin=z0)


def mining_props(sc, state, rng):
    # sous l'appentis : des caisses et une lanterne
    for (x, y, s) in ((-2.8, -2.4, 0.42), (-1.9, -2.5, 0.38), (-2.7, -1.55, 0.34)):
        if state == "ruin" and x > -2.5:
            continue
        sc.box(x - s, x + s, y - s, y + s, 0, 2 * s * 0.9, tb.planks_motif("bois", 4, 0.22),
               tb.planks_motif("bois", 3, 0.22), tb.planks_motif("bois", 1, 0.22))
    # le tas de pierres (devant à gauche)
    stone_heap(sc, -2.3, 1.5, random.Random(5), n=11 if state != "ruin" else 6, size=(0.3, 0.46), spread=1.0, shift=-1)
    # un petit tas d'or
    if state != "ruin":
        stone_heap(sc, -0.2, 2.9, random.Random(9), n=12, ramp="automne", size=(0.17, 0.26), spread=0.7)
    # le chariot : caisse, deux roues, brancards
    cx0, cx1, cy0, cy1 = 1.5, 3.2, 1.0, 2.1
    if state == "ruin":
        sc.box(cx0, cx1, cy0, cy1, 0.0, 0.35, tb.planks_motif("bois", 2, 0.3), tb.planks_motif("bois", 2, 0.3),
               tb.planks_motif("bois", 0, 0.3))
        # une roue tombée à plat
        sc.cylinder((cx0 + 0.6, cy1 + 0.7, 0.0), (cx0 + 0.6, cy1 + 0.7, 0.12), 0.46, tr.wood_side(), tr.log_end(2))
        return
    for s in (1, -1):
        sc.cylinder((cx0 - 0.1, cy0 + 0.6 + 0.4 * s, 0.7), (cx0 - 1.3, cy0 + 0.6 + 0.4 * s, 0.25), 0.05,
                    tr.wood_side(1, grain=False))
    # roue arrière (côté -y), cachée en partie
    wheel(sc, (cx0 + 0.9, cy0 - 0.08), 0.48)
    sc.box(cx0, cx1, cy0, cy1, 0.45, 1.05, tb.solid(COL["bois"][1]), tb.planks_motif("bois", 3, 0.3, vertical=False),
           tb.planks_motif("bois", 1, 0.3, vertical=False))
    n = 22 if state == "intact" else 12
    stone_heap(sc, (cx0 + cx1) / 2, (cy0 + cy1) / 2, random.Random(3), n=n, ramp="automne", size=(0.14, 0.22),
               spread=0.6, shift=1, z0=0.85)
    wheel(sc, (cx0 + 0.9, cy1 + 0.08), 0.48)
    # pioche et pelle appuyées au poteau avant droit
    sc.cylinder((X1 + 0.05, Y1 + 0.75, 0), (X1 + 0.05, Y1 + 0.18, 1.45), 0.05, tr.wood_side(1, grain=False))
    sc.box(X1 - 0.4, X1 + 0.45, Y1 + 0.16, Y1 + 0.28, 1.33, 1.47, COL["pierre"][4], COL["pierre"][3], COL["pierre"][1])
    sc.cylinder((X1 + 0.55, Y1 + 0.85, 0.35), (X1 + 0.3, Y1 + 0.2, 1.3), 0.045, tr.wood_side(1, grain=False))
    sc.box(X1 + 0.4, X1 + 0.75, Y1 + 0.82, Y1 + 0.9, 0.0, 0.42, COL["pierre"][4], COL["pierre"][3], COL["pierre"][1])
    # la lanterne pendue sous la poutre
    if state == "intact":
        sc.box(-1.3, -1.1, Y1 - 0.1, Y1 + 0.1, Z_FRONT - 0.75, Z_FRONT - 0.45,
               COL["bois"][1], COL["automne"][4], COL["automne"][3])


def wheel(sc, c, r):
    """Une roue de chariot, l'essieu suivant y, jante et moyeu."""
    x, y = c

    def side(t, ang, n, P):
        return tr.ramp_colors("bois", np.clip(tr.band(n) - 1, 0, 4))

    def cap(rho, ang, n, P):
        out = np.empty((len(rho), 4), np.uint8)
        out[:] = COL["bois"][3]
        spoke = (np.abs(((ang * 6 / (2 * math.pi)) % 1.0) - 0.5) > 0.42)
        out[spoke & (rho < 0.8)] = COL["bois"][1]
        out[(rho >= 0.8)] = COL["bois"][2]
        out[(rho >= 0.8) & (rho < 0.86)] = COL["bois"][1]
        hole = (rho < 0.8) & (rho > 0.25) & ~spoke
        out[hole] = 0
        out[rho < 0.22] = COL["pierre"][2]
        return out
    sc.cylinder((x, y - 0.07, r), (x, y + 0.07, r), r, side, cap, caps=(True, True))


def camp(kind, state="intact", seed=7):
    rng = random.Random(seed)
    sc = tr.Scene(*CANVAS, ANCHOR)
    pad = sc.pad(HALF, lit=3, seed=2 if kind == "lumber" else 4)
    if state != "ruin":
        tb.cast_shadow(sc.cv, [(X0, Y0), (X1, Y0), (X1, Y1), (X0, Y1)],
                       [(X1 + OVER, Y0 - OVER, Z_BACK), (X1 + OVER, Y1 + OVER, Z_FRONT)],
                       clip=pad, color=COL["sable"][2])
    fire = []
    roof = None
    if state == "ruin":
        shed(sc, state, rng)
        _fallen_roof(sc, rng)
    if kind == "lumber":
        lumber_props(sc, state, rng)
    else:
        mining_props(sc, state, rng)
    if state != "ruin":
        roof, fire = shed(sc, state, rng)
    else:
        for (x, y, r) in ((-2.0, -2.0, 1.1), (0.4, -1.0, 0.8), (-3.4, -0.2, 0.7)):
            tr.rubble(sc, x, y, r, rng, [COL["bois"][2], COL["bois"][3], COL["bois"][1], tb.SOOT, COL["sable"][1]],
                      density=90)
    if state == "burning":
        allm = sc.id > 0
        for x, y in ((X0, Y1), (X1, Y1)):
            px, py = sc.p(x, y, 1.5)
            tb.soot(sc.cv, allm & ~pad, px, py, 40, rng, 0.45)
    if state in ("damaged", "burning") and roof is not None:
        tb.cracks(sc.cv, roof, 5 if state == "damaged" else 8, rng, length=(5, 10))
    sc.inner_outline()
    tb.outline(sc.cv)
    return sc, fire


def _fallen_roof(sc, rng):
    """Le toit effondré : un pan de bardeaux couché de biais, calciné."""
    motif = tr.roof_damage(tb.tiles_motif("bois", 2, width=0.55, row=0.4), lambda a, b: (a, b),
                           holes=[(1.0, 1.4, 0.4), (3.0, 1.0, 0.35)], soot=[(2.0, 1.2, 1.6)])
    sc.face((X0 + 0.3, Y0 + 0.3, 0.55), (1, 0.08, 0), (0, 0.97, -0.2),
            [(0, 0), (3.6, 0), (3.2, 2.0), (0.2, 2.4)], motif)


def main():
    imgs, fires = {}, {}
    for kind in ("lumber", "mining"):
        for state in ("intact", "damaged", "burning", "ruin"):
            sc, fire = camp(kind, state)
            imgs[(kind, state)] = sc
            fires[(kind, state)] = fire
    suffix = {"intact": "", "damaged": "_damaged", "burning": "_burning", "ruin": "_ruin"}
    for (kind, state), sc in imgs.items():
        sc.image().save(OUT / ("%s_camp%s.png" % (kind, suffix[state])))
    standing = [imgs[(k, s)].image() for k in ("lumber", "mining") for s in ("intact", "damaged", "burning")]
    ruins = [imgs[(k, "ruin")].image() for k in ("lumber", "mining")]
    hit = tb.simplify_hull(tb.opaque_hull(standing, 1.0, ANCHOR, CANVAS), 10)
    hit_ruin = tb.simplify_hull(tb.opaque_hull(ruins, 1.0, ANCHOR, CANVAS), 10)
    fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
    print("CANVAS = Vector2%s, ANCHOR = Vector2%s" % (CANVAS, ANCHOR))
    print("HIT_SPRITE = [%s]" % fmt(hit))
    print("HIT_RUIN = [%s]" % fmt(hit_ruin))
    print("FIRE_SPOTS = [%s]" % ", ".join("Vector2(%d.0, %d.0)" % q for q in fires[("lumber", "burning")]))
    if "--sheet" in sys.argv:
        path = sys.argv[sys.argv.index("--sheet") + 1]
        order = [(k, s) for k in ("lumber", "mining") for s in ("intact", "damaged", "burning", "ruin")]
        names = {"lumber": "bûcherons", "mining": "mineurs"}
        labels = {"intact": "intact", "damaged": "endommagé", "burning": "en feu", "ruin": "ruine"}
        tb.sheet([imgs[o].image() for o in order], ["%s, %s" % (names[k], labels[s]) for k, s in order]).save(path)


if __name__ == "__main__":
    main()
