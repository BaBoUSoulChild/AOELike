"""Les bâtiments de la rive (sprint 23) au nouveau style : le port de pêche
et le chantier naval.

    python3 -B tools/pixel-art/make_ports.py [--sheet APERCU.png]

Ils sont à cheval sur la plage : le sable d'un côté, un ponton sur pilotis de
l'autre. Deux vues de chacun, l'eau à droite (« front », le côté (1, 0) du
jeu) ou l'eau derrière à gauche (« back », le côté (-1, 0)) ; le jeu retourne
le dessin pour les deux autres côtés (Port.is_mirrored).

- le port de pêche (3 × 3 tuiles) : une cabane à toit d'ardoise bleue, des
  filets qui sèchent, des caisses de poissons, une lanterne ;
- le chantier naval (4 × 4 tuiles) : une coque en membrures sur sa cale, une
  grue de bois, un atelier au toit de bardeaux, des planches et des rondins.

- le port des pillards (#230) : le chantier naval aux couleurs de l'ennemi,
  toit prune et bannière à tête de mort.

En bois ou en pierre (les murs de la cabane et de l'atelier en granit ; le
ponton reste en bois). Quatre états, comme les autres : intact, _damaged, _burning, _ruin. Pas de
noir. Écrit dans assets/ (rangement : resources/dessins.cfg) : fishing_port_front.png,
fishing_port_back.png, shipyard_front.png, shipyard_back.png, leurs versions _stone_ et leurs états ;
enemy_shipyard_front.png et enemy_shipyard_back.png ;
affiche les constantes à recopier dans scenes/entities/port.gd.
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
from make_boats import SKULL  # noqa: E402

# Le prune des toits ennemis, comme make_barracks_v2.py.
COL["prune"] = [tb.hx(c) for c in ("#5a4250", "#6e5068", "#86627c", "#a07a92", "#bc98aa")]
for _i, _c in enumerate(COL["prune"]):
    tb._WHERE.setdefault(_c[:3], ("prune", _i))

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

SPEC = {"port": dict(half=4.5, canvas=(420, 380), anchor=(210, 270), name="fishing_port"),
        "yard": dict(half=6.0, canvas=(550, 500), anchor=(275, 350), name="shipyard")}
DECK = 0.42               # hauteur du ponton (m)


class Shore:
    """La scène, dans un repère où u va vers l'eau et v le long de la rive."""

    def __init__(self, kind, view, state, seed=5, stone=False):
        self.stone = stone                # les murs de l'atelier en granit
        s = SPEC[kind]
        self.half = s["half"]
        self.sc = tr.Scene(*s["canvas"], s["anchor"])
        self.dir = 1 if view == "front" else -1
        self.state = state
        self.rng = random.Random(seed)
        self.fire = []

    def at(self, u, v, z=0.0):
        return (self.dir * u, v, z)

    def span(self, u0, u1):
        a, b = self.dir * u0, self.dir * u1
        return (min(a, b), max(a, b))

    def box(self, u0, u1, v0, v1, z0, z1, top, left, right, oid=None):
        x0, x1 = self.span(u0, u1)
        return self.sc.box(x0, x1, v0, v1, z0, z1, top, left, right, oid)

    def wood(self, u0, u1, v0, v1, z0, z1, lit=3, oid=None):
        x0, x1 = self.span(u0, u1)
        i = self.sc.wood_box(x0, x1, v0, v1, z0, z1, oid, lit)
        if self.state == "ruin":
            char(self.sc, i, self.rng, 0.35)
        return i

    def pole(self, p0, p1, r, shift=0, ramp="bois", cap=None):
        return self.sc.cylinder(self.at(*p0), self.at(*p1), r, tr.wood_side(shift, ramp, grain=False),
                                cap or tr.log_end(2), caps=(True, True))

    def ball(self, u, v, z, r, ramp, shift=0, flat=1.0):
        self.sc.ellipsoid(self.at(u, v, z), r, r, r * flat, tr.ramp_shade(ramp, shift))

    # --- le sol ------------------------------------------------------------------
    def beach(self, limit):
        """Le sable, de l'arrière jusqu'à u = limit, au bord irrégulier."""
        h = self.half
        base = tb.speckle_motif(COL["sable"][3], COL["sable"][4], 0.05, 3)
        d = self.dir

        def motif(a, b):
            u = (a - h) * d
            edge = limit + 0.35 * np.sin(b * 1.3) + 0.2 * np.sin(b * 3.1 + 1)
            out = base(a, b)
            out[(b < 0.3) | (b > 2 * h - 0.3) | (u < -h + 0.3)] = COL["sable"][2]
            out[u > edge - 0.5] = COL["sable"][2]
            out[u > edge] = 0
            return out
        self.sc.face((-h, -h, 0), (1, 0, 0), (0, 1, 0), [(0, 0), (2 * h, 0), (2 * h, 2 * h), (0, 2 * h)], motif,
                     self.sc.new_id(outline=False))

    def pier(self, u0, u1, v0, v1, gaps=()):
        """Un ponton de planches sur pilotis."""
        for v in np.arange(v0 + 0.2, v1, (v1 - v0 - 0.4) / max(1, round((v1 - v0) / 2.2)) - 1e-6):
            for u in np.arange(u0 + 0.25, u1 + 0.01, (u1 - u0 - 0.45) / max(1, round((u1 - u0) / 2.0)) - 1e-6):
                self.pole((u, v, -0.35), (u, v, DECK - 0.1), 0.11, -1)
        x0, x1 = self.span(u0, u1)
        ruin = self.state == "ruin"
        rng = self.rng
        lost = [rng.random() < (0.45 if ruin else 0.0) for _ in range(80)]

        def planks(a, b):
            k = np.floor(a / 0.42).astype(int)
            idx = 3 + ((k * 7) % 3 == 0)
            idx = np.where(np.mod(a, 0.42) < 0.05, 1, idx)
            idx = np.where((b < 0.1) | (b > v1 - v0 - 0.1), 2, idx)
            out = tr.ramp_colors("bois", np.clip(idx, 0, 4))
            out[np.array(lost)[np.clip(k, 0, 79)]] = 0
            for (gu, gv, r) in gaps:
                gx = self.dir * gu - x0
                out[np.hypot(a - gx, b - (gv - v0)) < r] = 0
            if self.state in ("burning", "ruin"):
                n = tb.vnoise(a, b, 1.1, 4)
                dark = (n > 0.6) & (out[:, 3] > 0)
                out[dark] = COL["bois"][1]
            return out
        oid = self.sc.new_id()
        self.sc.face((x0, v0, DECK), (1, 0, 0), (0, 1, 0), [(0, 0), (x1 - x0, 0), (x1 - x0, v1 - v0), (0, v1 - v0)],
                     planks, oid)
        self.sc.face((x0, v1, 0), (1, 0, 0), (0, 0, 1), [(0, DECK - 0.16), (x1 - x0, DECK - 0.16), (x1 - x0, DECK), (0, DECK)],
                     tb.solid(COL["bois"][2]), oid)
        self.sc.face((x1, v1, 0), (0, -1, 0), (0, 0, 1), [(0, DECK - 0.16), (v1 - v0, DECK - 0.16), (v1 - v0, DECK), (0, DECK)],
                     tb.solid(COL["bois"][1]), oid)

    # --- une cabane à deux pans, le faîte le long de u ou de v ------------------------
    def hut(self, u0, u1, v0, v1, z0, wall, ridge, ramp, door="right", lit_tiles=3):
        """Murs de planches sur un pied de pierre, toit à deux pans, faîte
        le long de l'axe x."""
        x0, x1 = self.span(u0, u1)
        sc, st = self.sc, self.state
        zt = z0 + (wall if st != "ruin" else 1.1)
        cut = tr.jagged(3, zt - z0 - 0.2, 0.5) if st == "ruin" else None
        w = sc.new_id()
        mid = (v0 + v1) / 2

        def walls(lit, length, gable):
            pl = tb.planks_motif("bois", lit, 0.3)
            st_ = tb.stone_motif("pierre", lit, 0.3, 0.55, 2)

            def m(a, b):
                out = pl(a, b)
                low = b < z0 + (99 if self.stone else 0.5)
                out[low] = st_(a[low], b[low])
                if gable:
                    top = zt + (ridge - 0.05) * (1 - np.abs(a - length / 2) / (length / 2))
                    if st == "ruin":
                        top = np.full_like(top, zt)
                    out[b > top] = 0
                if cut is not None:
                    out[b > z0 + cut(a)] = 0
                return out
            return m
        sc.face((x0, v1, 0), (1, 0, 0), (0, 0, 1), [(0, z0), (x1 - x0, z0), (x1 - x0, zt), (0, zt)],
                walls(3, x1 - x0, False), w)
        top = zt + (ridge if st != "ruin" else 0)
        sc.face((x1, v1, 0), (0, -1, 0), (0, 0, 1), [(0, z0), (v1 - v0, z0), (v1 - v0, top), (0, top)],
                walls(2, v1 - v0, True), w)
        if st == "ruin":
            tr.rubble(sc, (x0 + x1) / 2, mid, min(x1 - x0, v1 - v0) * 0.42, self.rng,
                      [COL[ramp][2], COL[ramp][3], COL["bois"][2], COL["bois"][1], tb.SOOT], density=70)
            return None
        # la porte (face +x) et une fenêtre (face +y)
        dark = tb.INSIDE

        def door_m(a, b):
            out = np.zeros((len(a), 4), np.uint8)
            arch = 1.55 + 0.28 * np.sqrt(np.clip(1 - ((a - 0.65) / 0.65) ** 2, 0, 1))
            out[b < arch] = COL["bois"][1]
            inner = (np.abs(a - 0.65) < 0.52) & (b < arch - 0.14)
            out[inner] = dark
            leaf = inner & (a < 0.6)
            out[leaf] = COL["eau"][1]
            out[leaf & (np.mod(a, 0.2) < 0.05)] = COL["eau"][0]
            return out
        sc.face((x1 + 0.02, mid + 0.65, z0), (0, -1, 0), (0, 0, 1), [(0, 0), (1.3, 0), (1.3, 1.95), (0, 1.95)], door_m, w)

        def window(a, b):
            out = np.empty((len(a), 4), np.uint8)
            out[:] = COL["bois"][4]
            glass = (np.abs(a - 0.45) < 0.33) & (np.abs(b - 0.4) < 0.28)
            out[glass] = COL["automne"][4]
            out[glass & ((np.abs(a - 0.45) < 0.04) | (np.abs(b - 0.4) < 0.04))] = COL["bois"][2]
            return out
        for fx in (0.28, 0.72):
            wx = x0 + (x1 - x0) * fx
            sc.face((wx - 0.45, v1 + 0.02, z0 + 0.95), (1, 0, 0), (0, 0, 1), [(0, 0), (0.9, 0), (0.9, 0.8), (0, 0.8)], window, w)
        # le toit
        ov, ex = 0.45, 0.4
        half = (v1 - v0) / 2 + ov
        drop = ridge * ov / ((v1 - v0) / 2)
        slope = math.hypot(half, ridge + drop)
        L = x1 - x0 + 2 * ex
        holes, soot = [], []
        if st == "damaged":
            holes = [(x0 + (x1 - x0) * 0.3, mid + half * 0.45, 0.42)]
        if st == "burning":
            holes = [(x0 + (x1 - x0) * 0.28, mid + half * 0.45, 0.6), (x0 + (x1 - x0) * 0.74, mid + half * 0.4, 0.5)]
            soot = [(a, b, r + 1.3) for a, b, r in holes]
        rid = sc.new_id()
        ze = zt - drop
        B = (0, half / slope, -(ridge + drop) / slope)
        motif = tr.roof_damage(tb.tiles_motif(ramp, lit_tiles, width=0.5, row=0.36, length=L, ridge=None),
                               lambda a, b: (x0 - ex + a, v1 + ov - b * half / slope), holes, soot)
        roof = sc.face((x0 - ex, v1 + ov, ze), (1, 0, 0), (0, -half / slope, (ridge + drop) / slope),
                       [(0, 0), (L, 0), (L, slope), (0, slope)], motif, rid)
        # le pan arrière, vu seulement par sa tranche ; la rive, le faîte
        sc.face((x0 - ex, v0 - ov, ze), (1, 0, 0), (0, half / slope, (ridge + drop) / slope),
                [(0, 0), (L, 0), (L, slope), (0, slope)], tb.tiles_motif(ramp, 1, width=0.5, row=0.36), rid)
        for s, v in ((1, v1 + ov), (-1, v0 - ov)):
            sc.face((x1 + ex, v, ze), (0, -s * half / slope, (ridge + drop) / slope), (0, 0, 1),
                    [(0, -0.2), (slope, -0.2), (slope, 0), (0, 0)], tb.solid(COL["bois"][1]), rid)
        sc.face((x0 - ex, v1 + ov, ze - 0.17), (1, 0, 0), (0, 0, 1), [(0, 0), (L, 0), (L, 0.17), (0, 0.17)],
                tb.solid(COL["bois"][2]), rid)
        sc.cylinder((x0 - ex, mid, zt + ridge), (x1 + ex, mid, zt + ridge), 0.14, tr.wood_side(1, ramp, grain=False),
                    tr.log_end(1), caps=(True, True))
        for hx_, hy_, _ in holes:
            z = ze + (v1 + ov - hy_) / half * (ridge + drop)
            self.fire.append(tuple(round(q) for q in sc.p(hx_, hy_, z)))
        if st in ("damaged", "burning"):
            tb.cracks(sc.cv, roof, 5 if st == "damaged" else 8, self.rng, length=(5, 10))
        return roof

    # --- accessoires --------------------------------------------------------------------
    def net_rack(self, u0, u1, v, z, h=1.9):
        """Un filet qui sèche entre deux poteaux, avec ses lièges."""
        for u in (u0, u1):
            self.pole((u, v, z - 0.2), (u, v, z + h * (1 if self.state != "ruin" else 0.5)), 0.075, 0)
        if self.state == "ruin":
            return
        self.pole((u0, v, z + h - 0.1), (u1, v, z + h - 0.1), 0.05, 1)
        x0, x1 = self.span(u0, u1)
        torn = self.state in ("damaged", "burning")

        def motif(a, b):
            L = x1 - x0
            out = np.zeros((len(a), 4), np.uint8)
            sag = 0.35 + 0.25 * np.sin(a / L * math.pi) + 0.08 * np.sin(a * 5)
            mesh = (np.mod((a + b) * 4.2, 1.0) < 0.2) | (np.mod((a - b) * 4.2, 1.0) < 0.2)
            inside = b > sag
            out[mesh & inside] = COL["feuille"][1]
            hem = inside & (b < sag + 0.07)
            out[hem] = COL["sable"][1]
            if torn:
                out[np.hypot(a - L * 0.6, b - 1.0) < 0.38] = 0
            return out
        self.sc.face((x0, v + 0.02, z), (1, 0, 0), (0, 0, 1), [(0, 0), (x1 - x0, 0), (x1 - x0, h - 0.1), (0, h - 0.1)], motif,
                     self.sc.new_id(outline=False))
        for k in range(4):
            u = u0 + (u1 - u0) * (0.15 + 0.23 * k)
            self.ball(u, v + 0.05, z + 0.4 + 0.2 * math.sin(math.pi * (0.15 + 0.23 * k)), 0.09, "automne", 0)

    def fish_crate(self, u, v, z, s=0.36):
        self.box(u - s, u + s, v - s * 0.8, v + s * 0.8, z, z + 0.42, tb.solid(COL["bois"][1]),
                 tb.planks_motif("bois", 3, 0.2, vertical=False), tb.planks_motif("bois", 2, 0.2, vertical=False))
        if self.state == "ruin":
            return
        rng = random.Random(int(u * 100) + int(v * 10))
        for k in range(7):
            du, dv = rng.uniform(-0.2, 0.2), rng.uniform(-0.17, 0.17)
            self.sc.ellipsoid(self.at(u + du, v + dv, z + 0.46), 0.16, 0.07, 0.06, tr.ramp_shade("eau", 1))

    def barrel(self, u, v, z, r=0.27, h=0.75):
        self.sc.cylinder(self.at(u, v, z), self.at(u, v, z + h), r,
                         tr.wood_side(0, rings=(0.2, 0.8)), tr.log_end(2), caps=(False, True))

    def lantern(self, u, v, z):
        self.pole((u, v, z), (u, v, z + 1.9), 0.07, 0)
        self.box(u - 0.16, u + 0.16, v - 0.16, v + 0.16, z + 1.9, z + 2.25, COL["bois"][1], COL["automne"][4],
                 COL["automne"][3])

    def bollard(self, u, v, z=DECK):
        self.pole((u, v, z - 0.1), (u, v, z + 0.45), 0.13, -1)
        self.sc.cylinder(self.at(u, v, z + 0.18), self.at(u, v, z + 0.3), 0.18, tr.wood_side(1, "sable", grain=False))

    def finish(self):
        if self.state == "burning":
            solid = self.sc.id > 0
            for x, y in self.fire:
                tb.soot(self.sc.cv, solid, x, y, 42, self.rng, 0.4)
        self.sc.inner_outline()
        tb.outline(self.sc.cv)
        return self.sc


def char(sc, oid, rng, share):
    ys, xs = np.nonzero(sc.id == oid)
    for y, x in zip(ys, xs):
        if rng.random() < share:
            sc.cv.a[y, x] = tb.shade(tuple(sc.cv.a[y, x]), 1)


def shadow(s, u0, u1, v0, v1, z, clip=None):
    x0, x1 = s.span(u0, u1)
    tb.cast_shadow(s.sc.cv, [(x0, v0), (x1, v0), (x1, v1), (x0, v1)], [(x1 + 0.3, v0 - 0.3, z), (x1 + 0.3, v1, z)],
                   clip=clip, color=COL["sable"][2])


# --- Le port de pêche -------------------------------------------------------------------
def port(view, state, stone=False):
    s = Shore("port", view, state, stone=stone)
    s.beach(0.9)
    sand = s.sc.id > 0
    if state != "ruin":
        shadow(s, -4.0, -0.7, -3.8, -0.2, 3.4, sand)
    gaps = [(2.2, 1.0, 0.45)] if state in ("damaged", "burning") else []
    s.pier(0.2, 4.4, -2.0, 2.2, gaps)
    s.hut(-4.0, -0.6, -3.7, -0.1, 0.0, 2.1, 1.5, "eau")
    # les filets sèchent sur la plage, devant ; sur le ponton, les caisses
    s.net_rack(-3.9, -0.9, 2.9, 0.0)
    s.fish_crate(-0.7, 1.3, 0.0)
    s.fish_crate(1.0, -1.35, DECK)
    if state != "ruin":
        s.fish_crate(1.9, -1.4, DECK, 0.32)
    s.barrel(-2.0, 1.2, 0.0)
    s.barrel(-2.7, 0.9, 0.0, 0.25, 0.65)
    for v in (-1.7, 1.9):
        s.bollard(4.1, v)
    if state in ("intact", "damaged"):
        s.lantern(3.2, -1.7, DECK)
        s.pole((0.6, 1.95, DECK), (0.6, 1.95, DECK + 0.5), 0.1)
    # une barque de service échouée : non ; des rames contre la cabane
    if state != "ruin":
        for k in (0, 0.3):
            s.pole((-0.35 - k, 0.35, 0.0), (-0.75 - k, -0.02, 2.0), 0.045, 1)
    return s.finish(), s.fire


# --- Le chantier naval ----------------------------------------------------------------
def frame_hull(s, u0, u1, v, z, state):
    """Une coque en chantier : la quille, l'étrave, les membrures, et des
    bordés jusqu'à mi-hauteur."""
    L = u1 - u0
    s.wood(u0, u1, v - 0.1, v + 0.1, z, z + 0.2, 2)
    s.pole((u1 - 0.05, v, z + 0.1), (u1 + 0.45, v, z + 2.1), 0.11, 0)
    s.pole((u0 + 0.05, v, z + 0.1), (u0 - 0.25, v, z + 1.7), 0.11, 0)
    n = 8
    for k in range(n):
        t = (k + 0.6) / n
        half = 1.35 * math.sin(math.pi * (0.12 + 0.78 * t)) ** 0.7
        u = u0 + L * t
        if state == "ruin" and k % 3 != 0:
            continue
        for side in (1, -1):
            pts = [(u, v, z + 0.15)]
            for j in range(1, 7):
                a = j / 6 * math.pi / 2
                pts.append((u, v + side * half * math.sin(a), z + 0.15 + 1.55 * (1 - math.cos(a))))
            oid = s.sc.new_id()
            for p, q in zip(pts[:-1], pts[1:]):
                s.sc.cylinder(s.at(*p), s.at(*q), 0.075, tr.wood_side(1, grain=False), oid=oid, caps=(False, False))
    if state == "ruin":
        return

    def shell(U, V):
        t = 0.02 + 0.96 * U
        half = 1.42 * np.sin(math.pi * (0.1 + 0.8 * t)) ** 0.7
        a = (0.15 + 0.52 * V) * math.pi / 2
        x = s.dir * (u0 + L * t)
        return np.stack([x, v + half * np.sin(a), z + 0.13 + 1.55 * (1 - np.cos(a))], 1)

    def color(U, V, nrm, P):
        nrm = nrm * np.where(nrm[:, 1] < 0, -1.0, 1.0)[:, None]
        idx = tr.band(nrm, 0)
        idx = np.where(np.mod(V * 5, 1.0) < 0.14, np.maximum(idx - 1, 0), idx)
        col = tr.ramp_colors("bois", idx)
        if state != "intact":
            col[np.hypot((U - 0.4) * 4, V - 0.5) < 0.35] = 0
        return col
    tr.param_surface(s.sc, shell, color, int(L * 75), 150)


def crane(s, u, v, z, state):
    """La grue : un mât, une flèche vers la coque, un palan et sa charge."""
    if state == "ruin":
        s.pole((u, v, z), (u, v, z + 1.6), 0.15)
        s.pole((u + 0.4, v + 0.6, z + 0.15), (u + 3.0, v + 1.6, z + 0.15), 0.12)
        return
    s.wood(u - 0.5, u + 0.5, v - 0.5, v + 0.5, z, z + 0.25, 2)
    s.pole((u, v, z), (u, v, z + 5.0), 0.16)
    # la flèche part vers la gauche de l'écran, dans les deux vues
    tip = (u - s.dir * 2.6, v + 1.9, z + 5.7)
    s.pole((u, v, z + 3.4), tip, 0.12)
    for p in ((u, v, z + 5.0),):
        rope(s, p, tip)
        rope(s, p, (u - 0.6, v - 0.4, z + 0.2))
    rope(s, tip, (tip[0], tip[1], z + 3.6))
    s.pole((tip[0] - 0.9, tip[1], z + 3.5), (tip[0] + 0.9, tip[1], z + 3.5), 0.13, 1)


def rope(s, p, q):
    p, q = np.array(s.at(*p)), np.array(s.at(*q))
    t = np.linspace(0, 1, 260)[:, None]
    s.sc.splat(p + (q - p) * t, np.tile(np.array(COL["bois"][1], np.uint8), (260, 1)), s.sc.new_id(outline=False))


def banner(s, u, v, state):
    """La bannière des pillards, sur son mât : rouge brique, tête de mort."""
    s.pole((u, v, 0), (u, v, 6.4 if state != "ruin" else 1.8), 0.12)
    if state == "ruin":
        return
    grid = np.array([[c == "x" for c in row] for row in SKULL])

    def motif(a, b):
        out = np.empty((len(a), 4), np.uint8)
        out[:] = COL["automne"][0]
        out[np.mod(a, 0.7) < 0.35] = COL["bois"][0]
        out[(b < 0.12) | (b > 2.3)] = COL["automne"][1]
        c, r = np.floor((a - 0.3) / 0.16).astype(int), np.floor((2.05 - b) / 0.16).astype(int)
        inside = (r >= 0) & (r < 9) & (c >= 0) & (c < 9)
        bone = np.zeros(len(a), bool)
        bone[inside] = grid[r[inside], c[inside]]
        out[bone] = COL["mur"][4]
        # le bas en dents, et un accroc quand il est abîmé
        out[b < 0.35 * np.abs(np.mod(a / 0.68, 1.0) - 0.5) * 2] = 0
        if state != "intact":
            out[(a > 1.5) & (b < 0.9)] = 0
        return out
    x = s.dir * u
    s.sc.face((x + 0.1, v, 3.7), (1, 0, 0), (0, 0, 1), [(0, 0), (2.04, 0), (2.04, 2.45), (0, 2.45)], motif, s.sc.new_id())


def yard(view, state, stone=False, foe=False):
    s = Shore("yard", view, state, 9, stone)
    s.beach(1.6)
    sand = s.sc.id > 0
    if state != "ruin":
        shadow(s, -5.5, -2.0, -5.3, -1.7, 3.6, sand)
    # la cale : deux rails qui descendent dans l'eau
    for v in (1.0, 3.2):
        s.wood(-4.2, 5.7, v - 0.14, v + 0.14, 0.0, 0.22, 2)
    for k in range(9):
        s.wood(-4.0 + 1.15 * k, -3.75 + 1.15 * k, 0.6, 3.6, 0.0, 0.14, 1)
    gaps = [(3.5, -3.0, 0.5)] if state in ("damaged", "burning") else []
    s.pier(1.2, 5.9, -4.6, -1.5, gaps)
    s.hut(-5.5, -1.8, -5.3, -1.6, 0.0, 2.2, 1.6, "prune" if foe else "automne")
    if foe:
        banner(s, -5.2, 0.6, state)
    frame_hull(s, -3.4, 3.0, 2.1, 0.42, state)
    for k in (-2.4, 0.0, 2.2):
        s.wood(k - 0.15, k + 0.15, 1.3, 2.9, 0.2, 0.5, 2)
    crane(s, 0.3, -0.75, 0.0, state)
    # les planches et les rondins, devant
    for j in range(3 if state != "ruin" else 1):
        for i in range(3):
            s.wood(-5.3, -2.7, 4.35 + 0.32 * i, 4.62 + 0.32 * i, 0.16 * j, 0.16 * j + 0.13, 3 + (i + j) % 2)
    for i, (v, z) in enumerate(((4.6, 0.24), (5.12, 0.24), (4.86, 0.66))):
        if state == "ruin" and i == 2:
            continue
        s.sc.cylinder(s.at(-1.9, v, z), s.at(1.2, v, z), 0.25, tr.wood_side(0), tr.log_end(), caps=(True, True))
    s.barrel(-1.0, -2.2, 0.0)
    s.barrel(-0.4, -2.7, 0.0, 0.24, 0.6)
    for v in (-4.3, -1.8):
        s.bollard(5.6, v)
    if state in ("intact", "damaged"):
        s.lantern(4.4, -4.4, DECK)
    return s.finish(), s.fire


DRAW = {"port": port, "yard": yard}
STATES = ("intact", "damaged", "burning", "ruin")
SUFFIX = {"intact": "", "damaged": "_damaged", "burning": "_burning", "ruin": "_ruin"}


def main():
    made = []
    for kind, draw in DRAW.items():
        spec = SPEC[kind]
        mats = ("", "_stone", "enemy_") if kind == "yard" else ("", "_stone")
        for mat, view in ((m, v) for m in mats for v in ("front", "back")):
            name = mat + spec["name"] if mat == "enemy_" else spec["name"] + mat
            imgs, fire = {}, []
            for state in STATES:
                sc, f = draw(view, state, mat == "_stone", **({"foe": True} if mat == "enemy_" else {}))
                imgs[state] = sc.image()
                if state == "burning":
                    fire = f
                imgs[state].save(OUT / ("%s_%s%s.png" % (name, view, SUFFIX[state])))
                made.append((imgs[state], "%s%s %s %s" % (kind, mat, view, state)))
            fmt = lambda pts: ", ".join("Vector2(%.1f, %.1f)" % q for q in pts)
            hits = [tb.simplify_hull(tb.opaque_hull(group, 1.0, spec["anchor"], spec["canvas"]), 10)
                    for group in ([imgs[k] for k in STATES[:3]], [imgs["ruin"]])]
            print('"%s_%s": HIT [%s] RUIN [%s] FIRE [%s]' % (name, view, fmt(hits[0]), fmt(hits[1]),
                                                            ", ".join("Vector2(%d, %d)" % q for q in fire)))
    if "--sheet" in sys.argv:
        tb.sheet([m[0] for m in made], [m[1] for m in made]).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
