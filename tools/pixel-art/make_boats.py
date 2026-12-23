"""Les bateaux (sprint 23) au nouveau style : barque de pêche, navire de
transport, navire de guerre ; et la barque des pillards (#230).

    python3 -B tools/pixel-art/make_boats.py [navire_heron…] [--sheet APERCU.png]

Un bateau est modelé en volume (twinbee_rustique.Scene), puis tourné vers
cinq caps : e, se, s, ne, n ; le jeu retourne les trois autres, comme pour
les personnages. Ses occupants sont les vrais dessins des personnages, posés
sur le pont : le bordage cache leurs jambes.

- la barque : vide (voile roulée), avec son pêcheur (voile latine), au filet ;
- le transport : vide (voile roulée), avec du monde (voile carrée rayée) ;
- le navire de guerre : vide, avec son équipage (voile, boucliers, brasero) ;
- le navire de Port-Héron (mode Histoire, chapitre 2) : la même coque, grise,
  un héron blanc sur la voile, des lanciers à bord ;
- la barque des pillards : pleine (voile rouge brique à tête de mort), ou sur
  le retour, un rameur seul à bord et la voile roulée. Basse et sombre, avec
  des rames, en quatre temps : on ne la confond pas avec un navire du village.

Dessinés à leur taille d'affichage, montrés à l'échelle 1 ; le centre de la
ligne de flottaison est en ANCHOR. Sous la ligne d'eau, rien n'est dessiné :
le jeu ajoute le sillage. Pas de noir.

Écrit dans assets/shared/boats/ : <bateau>_<variante>_<cap>.png, et dans
assets/shared/ui/ : portrait_<bateau>.png.
"""

import math
import pathlib
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
import twinbee_rustique as tr  # noqa: E402
from twinbee import COL  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/shared/boats"
UI = ROOT / "assets/shared/ui"
UNITS = ROOT / "assets/shared/units"

DIRS = ["e", "se", "s", "ne", "n"]
## Le cap au sol, en degrés : l'axe x descend à droite, l'axe y à gauche.
HEADING = {"e": -45, "se": 0, "s": 45, "ne": -90, "n": -135}

## Toile et ancre par bateau ; longueur, largeur, hauteur de bordé (m).
SPEC = {
    "barque": dict(canvas=(220, 230), anchor=(110, 160), L=2.2, B=0.85, H=0.62, bow=0.5, stern=0.3),
    "transport": dict(canvas=(340, 370), anchor=(170, 265), L=3.6, B=1.45, H=1.15, bow=0.9, stern=0.6),
    "guerre": dict(canvas=(360, 400), anchor=(180, 290), L=3.8, B=1.35, H=1.3, bow=1.3, stern=1.0),
    "barque_pillards": dict(canvas=(340, 340), anchor=(170, 245), L=3.3, B=1.05, H=0.8, bow=1.25, stern=0.95),
}
SPEC["navire_heron"] = SPEC["barque_pillards"]
CREW_FRAME = (64, 92)
## Les pillards : le dessin du soldat, le tissu à la couleur de leur camp
## (factions.cfg ; même règle que scenes/entities/team_color.gdshader).
FOE_COLOR = (200, 50, 42)
SKULL = [
    "..xxxxx..",
    ".xxxxxxx.",
    "xxxxxxxxx",
    "xx..x..xx",
    "xx..x..xx",
    "xxxx.xxxx",
    ".xxxxxxx.",
    "..x.x.x..",
    "..xxxxx..",
]
HERON = [
    ".....xx..",
    "....xx.xx",
    "....xx...",
    ".....xx..",
    "..xxxxx..",
    ".xxxxxx..",
    "xxxxxx...",
    "...x.....",
    "...x.....",
    "..xx.....",
]


def team_tint(im, color=FOE_COLOR, strength=0.8):
    """La couleur de camp sur un dessin, comme le fait le jeu."""
    rgb = im[:, :, :3].astype(float) / 255
    hi, lo = rgb.max(2), rgb.min(2)
    sat = np.where(hi > 0, (hi - lo) / np.maximum(hi, 1e-6), 0)

    def step(a, b, x):
        t = np.clip((x - a) / (b - a), 0, 1)
        return t * t * (3 - 2 * t)
    pick = ((1 - step(0.08, 0.16, sat)) * step(0.45, 0.7, hi) * strength)[:, :, None]
    tinted = np.array(color) / 255 * np.minimum(1, hi * 1.2)[:, :, None]
    out = im.copy()
    out[:, :, :3] = np.round((rgb * (1 - pick) + tinted * pick) * 255)
    return out


class Boat:
    """Un bateau dans son repère : a vers la proue, b vers tribord, z en haut."""

    def __init__(self, kind, d):
        s = SPEC[kind]
        self.__dict__.update(s)
        self.kind, self.d = kind, d
        t = math.radians(HEADING[d])
        self.fwd = np.array([math.cos(t), math.sin(t), 0.0])
        self.right = np.array([-math.sin(t), math.cos(t), 0.0])
        self.sc = tr.Scene(*s["canvas"], s["anchor"])

    def w(self, a, b, z):
        """Du repère du bateau au monde ; accepte des tableaux."""
        a, b, z = np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), np.asarray(z, float))
        return a[..., None] * self.fwd + b[..., None] * self.right + z[..., None] * np.array([0, 0, 1.0])

    def half_beam(self, t):
        t = np.clip(t, -1, 1)
        fore = (1 - np.maximum(t, 0) ** 2.0) ** 0.85
        aft = (1 - np.maximum(-t, 0) ** 3.4) ** 0.62
        return self.B * np.where(t > 0, fore, aft)

    def rail(self, t):
        """La hauteur du bordage : la proue et la poupe se relèvent."""
        return self.H + self.bow * np.maximum(t, 0) ** 2.6 + self.stern * np.maximum(-t, 0) ** 3.2

    def hull(self, accent, ramp="bois", shift=0):
        """La coque, en planches, avec un liseré de couleur."""
        n_u, n_v = int(self.L * 330), int(self.H * 95)

        def f(U, V):
            U = np.mod(U, 1.0)
            side = np.where(U < 0.5, 1.0, -1.0)
            t = np.where(U < 0.5, -1 + 4 * U, 3 - 4 * U)
            k = 0.66 + 0.34 * V ** 0.7
            a = t * self.L * (0.88 + 0.12 * V)
            return self.w(a, side * self.half_beam(t) * k, V * self.rail(t))

        def color(U, V, n, P):
            out = P @ self.right
            n = n * np.where((n * np.sign(out)[:, None]) @ self.right < 0, -1.0, 1.0)[:, None]
            idx = tr.band(n, shift)
            z = P[:, 2]
            seam = (np.mod(z, 0.24) < 0.045) & (V < 0.93)
            idx = np.where(seam, np.maximum(idx - 1, 0), idx)
            col = tr.ramp_colors(ramp, idx)
            band = (V > 0.66) & (V < 0.84)
            col[band] = tr.ramp_colors(accent, np.clip(idx, 0, 4))[band]
            col[V > 0.93] = tr.ramp_colors(ramp, np.minimum(idx + 1, 4))[V > 0.93]
            col[V < 0.1] = tr.ramp_colors("eau", np.clip(idx, 0, 3))[V < 0.1]
            return col
        return tr.param_surface(self.sc, f, color, n_u, n_v)

    def deck(self, z, ramp="bois", lit=3, benches=()):
        """Le pont : des planches en travers."""
        def f(U, V):
            t = -0.97 + 1.94 * U
            k = (0.66 + 0.34 * np.clip(z / self.H, 0, 1) ** 0.7) * 0.97
            return self.w(t * self.L * 0.96, (2 * V - 1) * self.half_beam(t) * k, np.full_like(U, z))

        def color(U, V, n, P):
            a = P @ self.fwd
            idx = np.full(len(a), lit)
            idx = np.where(np.mod(a, 0.34) < 0.05, lit - 2, idx)
            edge = np.abs(2 * V - 1) > 0.9
            idx = np.where(edge, lit - 1, idx)
            return tr.ramp_colors(ramp, np.clip(idx, 0, 4))
        tr.param_surface(self.sc, f, color, int(self.L * 190), int(self.B * 170))
        for a in benches:
            hw = float(self.half_beam(np.array(a / self.L))) * 0.9
            self.beam((a, -hw, z + 0.22), (a, hw, z + 0.22), 0.1, 1)

    def beam(self, p0, p1, r, shift=0, ramp="bois", cap=None, r1=None):
        q0, q1 = self.w(*p0), self.w(*p1)
        return self.sc.cylinder(q0, q1, r, tr.wood_side(shift, ramp, grain=False), cap or tr.log_end(2),
                                caps=(True, True), r1=r1)

    def mast(self, a, z0, z1, r=0.09):
        self.beam((a, 0, z0), (a, 0, z1), r, 0, r1=r * 0.7)
        self.sc.ellipsoid(self.w(a, 0, z1), r * 1.4, r * 1.4, r * 1.2, tr.ramp_shade("automne", 1))

    def rope(self, p0, p1):
        q0, q1 = self.w(*p0), self.w(*p1)
        n = 160
        t = np.linspace(0, 1, n)[:, None]
        self.sc.splat(q0 + (q1 - q0) * t, np.tile(np.array(COL["bois"][1], np.uint8), (n, 1)),
                      self.sc.new_id(outline=False))

    def cloth(self, f, paint, nu=170, nv=170):
        """Une voile : une surface à deux faces, éclairée du côté qu'on voit."""
        view = tr.VIEW / np.linalg.norm(tr.VIEW)

        def color(U, V, n, P):
            n = n * np.where(n @ view < 0, -1.0, 1.0)[:, None]
            return paint(U, V, np.clip(tr.band(n, 1), 1, 4))
        return tr.param_surface(self.sc, f, color, nu, nv)

    def square_sail(self, a, z0, z1, width, stripes, yaw=32, emblem=False, skull=False, heron=False):
        """Une voile carrée sous sa vergue, gonflée vers la proue."""
        y = math.radians(yaw)
        ax, bx = math.sin(y), math.cos(y)

        def f(U, V):
            s = 2 * U - 1
            hw = width * (0.92 + 0.08 * V)
            puff = 0.55 * np.cos(s * math.pi / 2) * np.sin(math.pi * np.clip(V, 0, 1)) ** 0.8
            return self.w(a + s * hw * ax + puff * bx + 0.1, s * hw * bx - puff * ax, z0 + (z1 - z0) * V)

        def paint(U, V, idx):
            col = tr.ramp_colors("brume", np.clip(idx, 2, 4))
            if stripes:
                band = np.mod(U * 5, 2.0) < 1.0
                col[band] = tr.ramp_colors(stripes, np.clip(idx - 0, 1, 4))[band]
            if emblem:
                d = np.hypot((U - 0.5) * 2 * width, (V - 0.52) * (z1 - z0))
                col[(d < 0.62)] = tr.ramp_colors("brume", np.clip(idx, 3, 4))[d < 0.62]
                ring = (d < 0.5) & (d > 0.3)
                col[ring] = tr.ramp_colors("automne", np.clip(idx, 1, 3))[ring]
            if skull:
                # rouge brique et prune, une tête de mort au milieu
                col = tr.ramp_colors("automne", np.clip(idx - 2, 0, 1))
                dark = np.mod(U * 7, 2.0) < 1.0
                col[dark] = tr.ramp_colors("bois", np.clip(idx - 3, 0, 1))[dark]
                r = np.floor((0.76 - V) / 0.52 * 9).astype(int)
                c = np.floor((U - 0.5) * 2 * width / ((z1 - z0) * 0.52) * 9 + 4.5).astype(int)
                inside = (r >= 0) & (r < 9) & (c >= 0) & (c < 9)
                bone = np.zeros(len(U), bool)
                grid = np.array([[q == "x" for q in row] for row in SKULL])
                bone[inside] = grid[r[inside], c[inside]]
                col[bone] = COL["mur"][4]
                return col
            if heron:
                # ardoise, un héron blanc au milieu
                col = tr.ramp_colors("eau", np.clip(idx - 2, 0, 1))
                r = np.floor((0.84 - V) / 0.68 * 10).astype(int)
                c = np.floor((U - 0.5) * 2 * width / ((z1 - z0) * 0.68) * 10 + 4.5).astype(int)
                inside = (r >= 0) & (r < 10) & (c >= 0) & (c < 9)
                white = np.zeros(len(U), bool)
                grid = np.array([[q == "x" for q in row] for row in HERON])
                white[inside] = grid[r[inside], c[inside]]
                col[white] = COL["mur"][4]
                return col
            col[(np.abs(V - 0.5) < 0.012)] = tr.ramp_colors("brume", np.clip(idx - 2, 0, 4))[np.abs(V - 0.5) < 0.012]
            return col
        self.cloth(f, paint, 230, 230)
        hw = width * 1.08
        self.beam((a + -hw * ax, -hw * bx, z1 + 0.05), (a + hw * ax, hw * bx, z1 + 0.05), 0.075, 0)

    def furled(self, a, z, width, yaw=32, ramp="brume", shift=0):
        """La voile roulée sur sa vergue."""
        y = math.radians(yaw)
        ax, bx = math.sin(y), math.cos(y)
        self.beam((a - width * 1.08 * ax, -width * 1.08 * bx, z + 0.12), (a + width * 1.08 * ax, width * 1.08 * bx, z + 0.12), 0.07)
        for k in range(-3, 4):
            s = k / 3.4
            c = self.w(a + s * width * ax, s * width * bx, z - 0.02)
            self.sc.ellipsoid(c, 0.17 * width, 0.17 * width, 0.15, tr.ramp_shade(ramp, shift - (0 if k % 2 else 1)))

    def lateen(self, a, z0, z1, length):
        """La voile triangulaire de la barque, sur sa vergue penchée."""
        y = math.radians(24)

        def f(U, V):
            fore, aft = a + 0.75, a - length
            top = np.array([a - 0.15, z1])
            t = fore + (aft - fore) * U
            r = (1 - V)
            A = top[0] + (t - top[0]) * r
            Z = top[1] + (z0 + 0.25 * (1 - U) - top[1]) * r
            puff = 0.32 * np.sin(math.pi * U) * np.sin(math.pi * V)
            off = (A - a) * math.sin(y) + puff
            return self.w(a + (A - a) * math.cos(y), off, Z)

        def paint(U, V, idx):
            col = tr.ramp_colors("brume", np.clip(idx, 2, 4))
            red = (V > 0.4) & (V < 0.56)
            col[red] = tr.ramp_colors("rose", np.clip(idx - 1, 1, 3))[red]
            return col
        self.cloth(f, paint, 200, 200)
        self.beam((a + 0.75 * math.cos(y), 0.75 * math.sin(y), z0 + 0.25), (a - 0.15, 0, z1), 0.04)

    def person(self, who, a, b, z, d=None, foe=False):
        """Un personnage debout sur le pont : son dessin de marche, au passage."""
        d = d or self.d
        sheet = Image.open(UNITS / ("%s_walk_%s.png" % (who, d))).convert("RGBA")
        im = np.array(sheet.crop((CREW_FRAME[0], 0, 2 * CREW_FRAME[0], CREW_FRAME[1])))
        if foe:
            im = team_tint(im)
        ys, xs = np.nonzero(im[:, :, 3] > 200)
        foot = self.w(a, b, z)
        px, py = self.sc.p(*foot)
        base = float(foot @ tr.VIEW)
        oid = self.sc.new_id(outline=False)
        for y, x in zip(ys, xs):
            X, Y = round(px) + x - 32, round(py) + y - 88
            if not (0 <= X < self.sc.w and 0 <= Y < self.sc.h):
                continue
            dep = base + (88 - y) / tb.PX_PER_M * tr.VIEW[2] + 0.15
            if dep >= self.sc.z[Y, X]:
                self.sc.cv.a[Y, X] = im[y, x]
                self.sc.z[Y, X] = dep
                self.sc.id[Y, X] = oid

    def crate(self, a, b, z, s, ramp="bois"):
        """Une caisse, un peu de travers (jamais une face vue par la tranche)."""
        c, n = math.cos(0.3), math.sin(0.3)
        F = (self.fwd * c + self.right * n) * 2 * s
        R = (self.right * c - self.fwd * n) * 2 * s
        Z = np.array([0, 0, 2 * s * 0.8])
        o = self.w(a, b, z) - F / 2 - R / 2
        oid = self.sc.new_id()
        quad = [(0, 0), (1, 0), (1, 1), (0, 1)]
        for org, A, B, lit in ((o + Z, F, R, 4), (o + R, F, Z, 3), (o, F, Z, 3), (o + F, R, Z, 2), (o, R, Z, 2)):
            self.sc.face(org, A, B, quad, tb.solid(COL[ramp][lit]), oid)

    def finish(self):
        self.sc.inner_outline()
        tb.outline(self.sc.cv)
        return self.sc.image()


# --- La barque -----------------------------------------------------------------
def barque(d, variant):
    # « peche_ewen », « filet_ewen » : le héros du mode Histoire à la barre
    variant, _, who = variant.partition("_")
    who = who or "villager"
    b = Boat("barque", d)
    b.hull("eau")
    b.deck(0.24, benches=(-1.05, 0.95))
    b.mast(0.35, 0.24, 3.1, 0.065)
    # la cale, au milieu : un panier de poissons
    b.crate(-0.35, 0.34, 0.24, 0.24)
    if variant == "vide":
        b.furled(0.35, 2.3, 0.75, yaw=62)
    elif variant == "peche":
        # de face, la voile le cacherait : il se tient d'un bord
        b.person(who, -1.15 if d != "s" else -0.75, 0.0 if d != "s" else -0.42, 0.2)
        b.lateen(0.35, 0.95, 3.0, 1.75)
    else:
        # au filet : la voile roulée, le filet jeté par-dessus bord
        b.furled(0.35, 2.3, 0.75, yaw=62)
        b.person(who, -0.75, -0.1, 0.2)
        _net(b)
    fish = tr.ramp_shade("eau", 1)
    for k, (da, db) in enumerate(((-0.42, 0.28), (-0.3, 0.42), (-0.28, 0.26))):
        if variant != "vide":
            b.sc.ellipsoid(b.w(da, db, 0.68), 0.13, 0.08, 0.05, fish)
    return b.finish()


def _net(b):
    """Le filet : des mailles qui pendent du bord et flottent, avec ses lièges."""
    side = 1.0 if b.d in ("e", "se", "ne", "n") else 1.0

    def f(U, V):
        a = -1.2 + 1.7 * U
        edge = b.half_beam(a / b.L)
        out = edge + 1.15 * V
        z = np.where(V < 0.28, b.H * (1 - V / 0.28) + 0.03, 0.02)
        return b.w(a, side * out, z + 0.03 * np.sin(U * 20))

    def color(U, V, n, P):
        out = np.zeros((len(U), 4), np.uint8)
        mesh = (np.mod(U * 9 + V * 6, 1.0) < 0.2) | (np.mod(U * 9 - V * 6, 1.0) < 0.2)
        out[mesh] = COL["sable"][2]
        rim = (V > 0.95) | (U < 0.03) | (U > 0.97)
        out[rim] = COL["bois"][2]
        return out
    tr.param_surface(b.sc, f, color, 240, 200, b.sc.new_id(outline=False))
    for k in range(5):
        a = -1.1 + 0.37 * k
        c = b.w(a, float(b.half_beam(np.array(a / b.L))) + 1.18, 0.05)
        b.sc.ellipsoid(c, 0.09, 0.09, 0.07, tr.ramp_shade("automne", 0))


# --- Le navire de transport ------------------------------------------------------
def transport(d, variant):
    b = Boat("transport", d)
    b.hull("feuille")
    b.deck(0.62)
    b.mast(0.3, 0.62, 6.2, 0.12)
    b.rope((0.3, 0, 6.0), (3.4, 0, 1.9))
    b.rope((0.3, 0, 6.0), (-3.3, 0, 1.6))
    for (a, s, k) in ((-2.5, 0.45, 0.27), (-2.4, -0.35, 0.3), (2.2, 0.1, 0.27)):
        b.crate(a, s, 0.62, k)
    if variant == "vide":
        b.furled(0.3, 4.6, 1.7)
    else:
        spots = [(-1.5, 0.55, "villager"), (-1.6, -0.45, "artisan"), (1.35, 0.5, "villager"), (1.45, -0.45, "soldier"),
                 (-0.6, -0.65, "soldier")]
        for a, s, who in spots:
            b.person(who, a, s, 0.62)
        b.square_sail(0.3, 2.6, 5.6, 1.75, "feuille")
    # le gouvernail
    b.beam((-3.35, 0.15, 1.9), (-3.85, 0.15, 0.1), 0.09, -1)
    return b.finish()


# --- Le navire de guerre ----------------------------------------------------------
def shields(b):
    """Des boucliers ronds accrochés au bordage, des deux côtés."""
    for side in (1.0, -1.0):
        for k, a in enumerate((-2.3, -1.4, -0.5, 0.4, 1.3, 2.2)):
            t = a / b.L
            y = float(b.half_beam(np.array(t)))
            z = float(b.rail(np.array(t))) - 0.12
            ramp = ("rose", "eau")[k % 2]
            slope = np.array(b.right) * side

            def cap(rho, ang, n, P, ramp=ramp):
                lit = 3 if (slope @ tr.VIEW) > 0 else 1
                out = tr.ramp_colors(ramp, np.full(len(rho), lit))
                out[rho > 0.78] = COL["pierre"][3]
                out[rho < 0.26] = COL["automne"][4]
                return out
            c0, c1 = b.w(a, side * (y - 0.02), z), b.w(a, side * (y + 0.09), z)
            b.sc.cylinder(c0, c1, 0.36, tr.wood_side(0, "pierre", grain=False), cap, caps=(True, True))


def guerre(d, variant):
    b = Boat("guerre", d)
    b.hull("rose", shift=-1)
    b.deck(0.7)
    shields(b)
    # l'étrave : une tête de dragon simple, dorée
    p = [(3.75, 0, 2.5), (4.05, 0, 3.0), (3.95, 0, 3.4), (4.35, 0, 3.45)]
    for q0, q1, r in zip(p[:-1], p[1:], (0.17, 0.15, 0.16)):
        b.beam(q0, q1, r, 0, "automne", cap=lambda rho, ang, n, P: tr.ramp_colors("automne", np.full(len(rho), 3)))
    b.sc.ellipsoid(b.w(3.95, 0, 3.45), 0.2, 0.2, 0.18, tr.ramp_shade("automne", 1))
    b.mast(0.1, 0.7, 6.8, 0.13)
    b.rope((0.1, 0, 6.6), (3.6, 0, 2.4))
    b.rope((0.1, 0, 6.6), (-3.6, 0, 2.1))
    # le nid de pie
    b.sc.cylinder(b.w(0.1, 0, 6.0), b.w(0.1, 0, 6.45), 0.42, tr.wood_side(0), None, r1=0.48)
    # le brasero des flèches
    b.sc.cylinder(b.w(1.95, 0, 0.7), b.w(1.95, 0, 1.15), 0.2, tr.wood_side(0, "pierre", grain=False), None, r1=0.3)
    if variant == "vide":
        b.furled(0.1, 4.9, 1.6)
    else:
        for dz, r, ramp, s in ((1.3, 0.24, "automne", 0), (1.5, 0.17, "automne", 2)):
            b.sc.ellipsoid(b.w(1.95, 0, dz), r, r, r * 1.2, tr.ramp_shade(ramp, s))
        for i, (a, s) in enumerate(((-1.35, 0.5), (-1.45, -0.5), (1.1, 0.5), (1.15, -0.5))):
            # les archers (#248) : tout l'équipage, ou la moitié
            archer = variant == "archers" or (variant == "melange" and i in (1, 2))
            b.person("archer" if archer else "soldier", a, s, 0.7)
        b.square_sail(0.1, 3.0, 5.75, 1.7, "rose", emblem=True)
    b.beam((-3.6, 0.15, 2.2), (-4.05, 0.15, 0.1), 0.09, -1)
    # le fanion
    top = 6.8

    def f(U, V):
        return b.w(0.1 - 1.1 * U, 0.12 * np.sin(U * 5), top - 0.05 - 0.45 * V * (1 - 0.75 * U))
    b.cloth(f, lambda U, V, idx: tr.ramp_colors("rose", np.clip(idx - 1, 1, 3)), 80, 50)
    return b.finish()


# --- La barque des pillards (#230) --------------------------------------------------
def barque_pillards(d, variant, heron=False):
    """`variant` finit par le moment du coup de rame, de 0 à 3 : les pelles
    tirent dans l'eau vers l'arrière, sortent, et reviennent en l'air.
    `heron` : aux couleurs de Port-Héron."""
    wood, sail = ("pierre", "eau") if heron else ("automne", "automne")
    variant, beat = variant[:-1], int(variant[-1]) * math.pi / 2
    sweep, lift = 0.6 * math.cos(beat) - 0.3, 0.55 * max(0.0, -math.sin(beat))
    b = Boat("barque_pillards", d)
    b.hull(wood, ramp=wood if heron else "bois", shift=-2)
    b.deck(0.4, lit=2, benches=(-1.9, -0.7, 1.7))
    # la proue et la poupe en crosse
    for sign, z in ((1, 2.0), (-1, 1.7)):
        b.beam((sign * 3.2, 0, z), (sign * 3.45, 0, z + 0.55), 0.13, -2)
        b.sc.ellipsoid(b.w(sign * 3.35, 0, z + 0.65), 0.2, 0.14, 0.18, tr.ramp_shade(wood, -2))
    # des boucliers sombres, puis les rames qui touchent l'eau
    for side in (1.0, -1.0):
        for a in (-2.1, -1.2, -0.3, 0.6, 1.5):
            t = np.array(a / b.L)
            y, z = float(b.half_beam(t)), float(b.rail(t))
            if variant == "monte":
                b.sc.cylinder(b.w(a + 0.4, side * (y - 0.02), z - 0.1), b.w(a + 0.4, side * (y + 0.08), z - 0.1), 0.27,
                              tr.wood_side(-1), lambda rho, ang, n, P: tr.ramp_colors(
                                  "pierre", np.where(rho < 0.35, 4, np.where(rho > 0.78, 2, 0))), caps=(True, True))
            b.beam((a, side * (y - 0.35), z + 0.12), (a + sweep, side * (y + 1.0), 0.06 + lift), 0.045, 1)
            b.beam((a + sweep, side * (y + 0.95), 0.08 + lift), (a + sweep * 1.18, side * (y + 1.27), 0.02 + lift), 0.09, 0)
    b.mast(0.25, 0.4, 5.0, 0.1)
    b.rope((0.25, 0, 4.8), (3.2, 0, 1.9))
    b.rope((0.25, 0, 4.8), (-3.2, 0, 1.6))
    if variant == "vide":
        b.furled(0.25, 3.6, 1.35, ramp=sail, shift=-2)
        b.person("lancier" if heron else "soldier", -1.2, 0.0, 0.4, foe=not heron)
    else:
        spots = [(-1.9, 0.25, "soldier"), (-1.15, -0.4, "soldier"), (-0.95, 0.42, "archer"), (1.2, 0.35, "soldier"),
                 (1.35, -0.35, "soldier"), (2.1, 0.0, "soldier")]
        for a, s, who in spots:
            b.person("lancier" if heron else who, a, s, 0.4, foe=not heron)
        b.square_sail(0.25, 2.35, 4.5, 1.45, None, skull=not heron, heron=heron)
    return b.finish()


def navire_heron(d, variant):
    return barque_pillards(d, variant, heron=True)


VARIANTS = {"barque": (barque, ("vide", "peche", "filet", "peche_ewen", "filet_ewen")), "transport": (transport, ("vide", "monte")),
            "guerre": (guerre, ("vide", "monte", "archers", "melange")),
            "barque_pillards": (barque_pillards, tuple("%s%d" % (v, k) for v in ("vide", "monte") for k in range(4))),
            "navire_heron": (navire_heron, ("vide0", "monte0", "monte1", "monte2", "monte3"))}


def portrait(im, box):
    """Le bateau dans un cadre carré, pour le bouton de production."""
    crop = im.crop(im.getbbox())
    side = max(crop.size)
    sq = Image.new("RGBA", (side, side))
    sq.alpha_composite(crop, ((side - crop.width) // 2, side - crop.height))
    return sq.resize((box, box), Image.LANCZOS)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    made = []
    only = [a for a in sys.argv[1:] if a in VARIANTS]
    for kind, (draw, variants) in VARIANTS.items():
        if only and kind not in only:
            continue
        for v in variants:
            for d in DIRS:
                im = draw(d, v)
                im.save(OUT / ("%s_%s_%s.png" % (kind, v, d)))
                made.append((im, "%s %s %s" % (kind, v, d)))
                if kind != "navire_heron" and d == "se" and v == variants[min(4, len(variants) - 1) if kind == "barque_pillards" else 1]:
                    portrait(im, 64).save(UI / ("portrait_%s.png" % kind))
    if "--sheet" in sys.argv:
        tb.sheet([m[0] for m in made], [m[1] for m in made], bg=(121, 162, 204, 255)).save(
            sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
