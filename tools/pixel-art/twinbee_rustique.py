"""Compléments rustiques au moteur twinbee.py (bâtiments du lot C : hôpital,
hutte de la sorcière, camps de récolte, palissade).

twinbee.py peint face après face, dans l'ordre du peintre. Les petits
bâtiments du lot C ont beaucoup d'objets ronds et imbriqués (pieux, bûches,
chaudron, champignons, hutte ronde) : on leur ajoute ici une profondeur par
pixel, pour que chaque objet passe devant ou derrière les autres sans qu'on
ait à trier à la main.

- `Scene` : une toile twinbee.Canvas, plus une profondeur et un numéro
  d'objet par pixel. `Scene.face()` remplit une face plane comme
  Canvas.face() (mêmes motifs) ; `Scene.splat()` pose des nuages de points
  3D (surfaces courbes échantillonnées finement) ;
- les volumes : boîte, cylindre (poteau, pieu, bûche, chaudron), ellipsoïde
  (pierre, touffe, chapeau de champignon), cône tordu (toit de chaume) ;
- l'éclairage des surfaces courbes : lumière en haut à gauche, rangée en
  cinq crans de la rampe (aucun dégradé, des aplats francs) ;
- le contour intérieur : un objet qui passe devant un autre prend, sur son
  bord, la teinte sombre de sa propre couleur (comme twinbee.outline() le
  fait contre le vide) ;
- les dégâts d'un toit (trous, suie) et les tas de débris.

Lumière en haut à gauche : la face +y est éclairée, la face +x à l'ombre,
comme dans twinbee.py.
"""

import math

import numpy as np

import twinbee as tb
from twinbee import COL

# Direction vers l'œil (le long de laquelle l'écran ne bouge pas) : plus le
# produit scalaire est grand, plus le point est près de nous.
VIEW = np.array([1.0, 1.0, 0.7111])
# Lumière : en haut, du côté de la face +y.
LIGHT = np.array([-0.25, 0.6, 0.75])
LIGHT = LIGHT / np.linalg.norm(LIGHT)
STEP = 0.014              # pas d'échantillonnage des surfaces courbes (m)


def band(n, shift=0):
    """Cran de rampe (0 à 4) d'une normale (tableau (N, 3)) sous la lumière."""
    s = n @ LIGHT
    idx = (np.digitize(s, [-0.45, -0.05, 0.35, 0.72]) + shift)
    return np.clip(idx, 0, 4)


def ramp_colors(ramp, idx):
    """Couleurs RGBA (N, 4) d'une rampe pour des crans (N,)."""
    table = np.array(COL[ramp], np.uint8)
    return table[np.asarray(idx, int)]


class Scene:
    """Une toile avec profondeur. (x, y, z) en mètres depuis le centre de
    l'emprise, comme twinbee.Canvas."""

    def __init__(self, w, h, anchor):
        self.cv = tb.Canvas(w, h, anchor)
        self.w, self.h = w, h
        self.z = np.full((h, w), -1e9)
        self.id = np.zeros((h, w), np.int32)
        self._next = 1
        self.no_outline = set()

    def new_id(self, outline=True):
        i = self._next
        self._next += 1
        if not outline:
            self.no_outline.add(i)
        return i

    def p(self, x, y, z=0.0):
        return self.cv.p(x, y, z)

    def face(self, origin, ax_a, ax_b, corners, motif, oid=None, eps=0.03, clip=None):
        """Comme twinbee.Canvas.face(), avec la profondeur : un pixel n'est
        peint que s'il n'est pas caché. Rend le masque des pixels peints."""
        cv = self.cv
        o3 = np.array(origin, float)
        A = np.array(ax_a, float)
        B = np.array(ax_b, float)
        pts = [cv.p(*(o3 + a * A + b * B)) for a, b in corners]
        m = cv._mask(pts)
        if clip is not None:
            m &= clip
        out = np.zeros_like(m)
        ys, xs = np.nonzero(m)
        if len(xs) == 0:
            return out
        p0 = np.array(cv.p(*o3))
        pa = np.array(cv.p(*(o3 + A))) - p0
        pb = np.array(cv.p(*(o3 + B))) - p0
        Minv = np.linalg.inv(np.array([[pa[0], pb[0]], [pa[1], pb[1]]]))
        d = np.stack([xs + 0.5 - p0[0], ys + 0.5 - p0[1]])
        ab = Minv @ d
        depth = (o3 @ VIEW) + ab[0] * (A @ VIEW) + ab[1] * (B @ VIEW)
        cols = np.asarray(motif(ab[0], ab[1]), np.uint8)
        keep = (cols[:, 3] > 0) & (depth >= self.z[ys, xs] - eps)
        ys, xs = ys[keep], xs[keep]
        cv.a[ys, xs] = cols[keep]
        self.z[ys, xs] = depth[keep]
        self.id[ys, xs] = oid if oid is not None else self.new_id()
        out[ys, xs] = True
        return out

    def splat(self, P, C, oid=None, eps=0.0):
        """Pose des points 3D P (N, 3) de couleurs C (N, 4) : le plus proche
        gagne. Rend le masque des pixels peints."""
        P = np.asarray(P, float)
        C = np.asarray(C, np.uint8)
        k = tb.TW / tb.M_PER_TILE
        sx = self.cv.ax + (P[:, 0] - P[:, 1]) * k
        sy = self.cv.ay + (P[:, 0] + P[:, 1]) * (tb.TH / tb.M_PER_TILE) - P[:, 2] * tb.PX_PER_M
        px = np.floor(sx).astype(int)
        py = np.floor(sy).astype(int)
        depth = P @ VIEW
        ok = (px >= 0) & (px < self.w) & (py >= 0) & (py < self.h) & (C[:, 3] > 0)
        px, py, depth, C = px[ok], py[ok], depth[ok], C[ok]
        order = np.argsort(depth, kind="stable")
        px, py, depth, C = px[order], py[order], depth[order], C[order]
        keep = depth >= self.z[py, px] - eps
        px, py, depth, C = px[keep], py[keep], depth[keep], C[keep]
        self.cv.a[py, px] = C
        self.z[py, px] = depth
        self.id[py, px] = oid if oid is not None else self.new_id()
        out = np.zeros((self.h, self.w), bool)
        out[py, px] = True
        return out

    # --- volumes -------------------------------------------------------------

    def box(self, x0, x1, y0, y1, z0, z1, top, left, right, oid=None):
        """Une boîte : trois motifs (dessus, face +y éclairée, face +x à
        l'ombre). Un motif peut être une couleur RGBA."""
        oid = oid or self.new_id()
        top, left, right = (_as_motif(m) for m in (top, left, right))
        self.face((x0, y0, z1), (1, 0, 0), (0, 1, 0), [(0, 0), (x1 - x0, 0), (x1 - x0, y1 - y0), (0, y1 - y0)], top, oid)
        self.face((x0, y1, 0), (1, 0, 0), (0, 0, 1), [(0, z0), (x1 - x0, z0), (x1 - x0, z1), (0, z1)], left, oid)
        self.face((x1, y1, 0), (0, -1, 0), (0, 0, 1), [(0, z0), (y1 - y0, z0), (y1 - y0, z1), (0, z1)], right, oid)
        return oid

    def wood_box(self, x0, x1, y0, y1, z0, z1, oid=None, lit=3):
        """Une poutre ou une planche de bois, aplats de la rampe bois."""
        return self.box(x0, x1, y0, y1, z0, z1, COL["bois"][min(4, lit + 1)], COL["bois"][lit],
                        COL["bois"][max(0, lit - 2)], oid)

    def cylinder(self, p0, p1, r, side, cap=None, oid=None, caps=(False, True), step=STEP, r1=None):
        """Un cylindre (ou tronc de cône si r1) de p0 à p1. side(t, ang, n,
        P) et cap(rho, ang, n, P) rendent des couleurs (N, 4) : t de 0 à 1
        le long de l'axe, ang l'angle autour, rho de 0 à 1 du centre au bord."""
        oid = oid or self.new_id()
        p0, p1 = np.array(p0, float), np.array(p1, float)
        ax = p1 - p0
        L = np.linalg.norm(ax)
        u = ax / L
        tmp = np.array([0.0, 0.0, 1.0]) if abs(u[2]) < 0.9 else np.array([1.0, 0.0, 0.0])
        e1 = np.cross(u, tmp)
        e1 /= np.linalg.norm(e1)
        e2 = np.cross(u, e1)
        r1 = r if r1 is None else r1
        rm = max(r, r1)
        na = max(12, int(2 * math.pi * rm / step))
        nt = max(2, int(L / step))
        T, A = np.meshgrid(np.linspace(0, 1, nt), np.linspace(0, 2 * math.pi, na, endpoint=False))
        T, A = T.ravel(), A.ravel()
        R = r + (r1 - r) * T
        radial = np.cos(A)[:, None] * e1 + np.sin(A)[:, None] * e2
        P = p0 + T[:, None] * ax + R[:, None] * radial
        n = radial - ((r1 - r) / L) * u
        n /= np.linalg.norm(n, axis=1)[:, None]
        self.splat(P, side(T, A, n, P), oid)
        if cap is not None:
            for end, (c, rr, sgn) in enumerate(((p0, r, -1.0), (p1, r1, 1.0))):
                if not caps[end]:
                    continue
                nr = max(2, int(rr / step))
                Rh, Ah = np.meshgrid(np.linspace(0, 1, nr), np.linspace(0, 2 * math.pi, na, endpoint=False))
                Rh, Ah = Rh.ravel(), Ah.ravel()
                Pc = c + (Rh * rr)[:, None] * (np.cos(Ah)[:, None] * e1 + np.sin(Ah)[:, None] * e2)
                nc = np.tile(sgn * u, (len(Rh), 1))
                self.splat(Pc, cap(Rh, Ah, nc, Pc), oid)
        return oid

    def ellipsoid(self, c, rx, ry, rz, color, oid=None, zmin=None, step=STEP, zmax=None):
        """Un ellipsoïde (coupé sous zmin, au-dessus de zmax si donnés).
        color(n, P) rend (N, 4)."""
        oid = oid or self.new_id()
        rm = max(rx, ry, rz)
        nphi = max(8, int(math.pi * rm / step))
        nth = max(12, int(2 * math.pi * rm / step))
        PH, TH = np.meshgrid(np.linspace(0, math.pi, nphi), np.linspace(0, 2 * math.pi, nth, endpoint=False))
        PH, TH = PH.ravel(), TH.ravel()
        s = np.stack([np.sin(PH) * np.cos(TH), np.sin(PH) * np.sin(TH), np.cos(PH)], 1)
        P = np.array(c, float) + s * np.array([rx, ry, rz])
        n = s / np.array([rx, ry, rz])
        n /= np.linalg.norm(n, axis=1)[:, None]
        if zmin is not None:
            k = P[:, 2] >= zmin
            P, n = P[k], n[k]
        if zmax is not None:
            k = P[:, 2] <= zmax
            P, n = P[k], n[k]
        self.splat(P, color(n, P), oid)
        return oid

    # --- finitions -------------------------------------------------------------

    def inner_outline(self, skip=()):
        """Contour intérieur : un pixel d'objet dont le voisin appartient à un
        autre objet plus lointain prend la teinte un cran (haut, gauche) ou
        deux crans (bas, droite) plus sombre."""
        a, z, ids = self.cv.a, self.z, self.id
        H, W = ids.shape
        skip = set(skip) | self.no_outline
        own = (ids > 0) & ~np.isin(ids, list(skip))
        res = {}
        for (dy, dx), k in (((-1, 0), 1), ((0, -1), 1), ((1, 0), 2), ((0, 1), 2)):
            nid = np.zeros_like(ids)
            nz = np.full_like(z, 1e9)
            ys0, ys1 = max(0, -dy), H - max(0, dy)
            xs0, xs1 = max(0, -dx), W - max(0, dx)
            nid[ys0:ys1, xs0:xs1] = ids[ys0 + dy:ys1 + dy, xs0 + dx:xs1 + dx]
            nz[ys0:ys1, xs0:xs1] = z[ys0 + dy:ys1 + dy, xs0 + dx:xs1 + dx]
            m = own & (nid > 0) & (nid != ids) & (nz < z - 0.12)
            for y, x in zip(*np.nonzero(m)):
                res[(y, x)] = max(res.get((y, x), 0), k)
        cache = {}
        orig = a.copy()
        for (y, x), k in res.items():
            c = tuple(orig[y, x])
            if (c, k) not in cache:
                cache[(c, k)] = tb.shade(c, k)
            a[y, x] = cache[(c, k)]

    def pad(self, half, ramp="sable", lit=3, rim=0.35, seed=1, oid=None):
        """Le sol de l'emprise (twinbee.ground_pad), avec sa profondeur."""
        base = COL[ramp][lit]
        dots = COL[ramp][lit + 1 if lit < 4 else lit - 1]
        rimc = COL[ramp][lit - 1]
        sp = tb.speckle_motif(base, dots, 0.05, seed)

        def motif(a, b):
            out = sp(a, b)
            e = (a < rim) | (b < rim) | (a > 2 * half - rim) | (b > 2 * half - rim)
            out[e] = rimc
            return out
        oid = oid or self.new_id(outline=False)
        return self.face((-half, -half, 0), (1, 0, 0), (0, 1, 0),
                         [(0, 0), (2 * half, 0), (2 * half, 2 * half), (0, 2 * half)], motif, oid)

    def image(self):
        return self.cv.image()


def _as_motif(m):
    if callable(m):
        return m
    return tb.solid(m)


def apply_damage(out, X, Y, holes=(), soot=()):
    """Trous irréguliers (chevrons visibles, bord de bois) et suie, comme
    twinbee.hip_roof(), sur des couleurs `out` (N, 4) aux coordonnées
    (X, Y) en mètres sur la surface. holes, soot : (x, y, rayon)."""
    n1 = tb.vnoise(X, Y, 1.3, 1)
    n2 = tb.vnoise(X, Y, 3.1, 2)
    for (hxp, hyp, r) in soot:
        dd = np.sqrt((X - hxp) ** 2 + (Y - hyp) ** 2) / r
        k = np.clip((1.0 - dd) * 0.9 + (n1 - 0.5) * 0.6, 0, 0.6)
        out[:, :3] = (out[:, :3] * (1 - k[:, None]) + np.array(tb.SOOT[:3]) * k[:, None]).astype(np.uint8)
    for (hxp, hyp, r) in holes:
        dd = np.sqrt((X - hxp) ** 2 + (Y - hyp) ** 2) / r + (n1 - 0.5) * 0.7 + (n2 - 0.5) * 0.3
        rim = dd < 1.45
        out[rim & (n2 > 0.35)] = COL["bois"][2]
        out[(dd >= 1.0) & (dd < 1.15)] = COL["bois"][1]
        hole = dd < 1.0
        out[hole] = tb.INSIDE
        raf = hole & (((X + Y) * 1.1) % 1.0 < 0.2)
        out[raf] = COL["bois"][0]
        miss = (dd > 1.2) & (dd < 2.2) & (n2 > 0.8)
        out[miss] = COL["bois"][1]
    return out


def roof_damage(motif, to_xyz, holes=(), soot=()):
    """Enveloppe un motif de toit plan : trous et suie (apply_damage) ;
    to_xyz(a, b) rend les coordonnées (x, y) au sol du point du pan."""
    if not holes and not soot:
        return motif

    def m(a, b):
        X, Y = to_xyz(a, b)
        return apply_damage(motif(a, b), X, Y, holes, soot)
    return m


def param_surface(sc, f, color, nu, nv, oid=None):
    """Une surface paramétrée quelconque : f(U, V) rend les points (N, 3)
    pour U, V dans [0, 1] ; color(U, V, n, P) leurs couleurs. Les normales
    sont prises par différences finies (orientées vers le haut ou vers
    l'extérieur selon l'ordre des paramètres : U autour, V vers le haut)."""
    oid = oid or sc.new_id()
    U, V = np.meshgrid(np.linspace(0, 1, nu, endpoint=False), np.linspace(0, 1, nv))
    U, V = U.ravel(), V.ravel()
    P = f(U, V)
    e = 1e-3
    du = f(U + e, V) - f(U - e, V)
    dv = f(U, np.minimum(V + e, 1.0)) - f(U, np.maximum(V - e, 0.0))
    n = np.cross(du, dv)
    ln = np.linalg.norm(n, axis=1)
    n = n / np.where(ln > 1e-12, ln, 1.0)[:, None]
    sc.splat(P, color(U, V, n, P), oid)
    return oid


def wood_side(lit_shift=0, ramp="bois", grain=True, rings=None):
    """Couleur du flanc d'un rondin ou d'un pieu : crans de lumière, et un
    fil du bois (traits plus sombres le long de l'axe)."""
    def f(t, ang, n, P):
        idx = band(n, lit_shift)
        if grain:
            g = ((ang * 3.0 / math.pi + np.sin(t * 7.0) * 0.15) % 1.0) < 0.12
            idx = np.where(g, np.maximum(idx - 1, 0), idx)
        if rings is not None:
            for tr in rings:
                idx = np.where(np.abs(t - tr) < 0.035, np.maximum(idx - 2, 0), idx)
        return ramp_colors(ramp, idx)
    return f


def log_end(r_px_rings=3):
    """La coupe d'une bûche : bois clair et cernes."""
    def f(rho, ang, n, P):
        out = np.empty((len(rho), 4), np.uint8)
        out[:] = COL["automne"][4]
        ring = ((rho * r_px_rings) % 1.0) < 0.28
        out[ring] = COL["automne"][3]
        out[rho > 0.82] = COL["bois"][2]
        out[rho < 0.12] = COL["automne"][3]
        return out
    return f


def ramp_shade(ramp, shift=0, rim=True):
    """Couleur d'un volume lisse d'une seule rampe : crans de lumière, et
    (rim) un bord sombre là où la surface se dérobe au regard, pour que
    deux galets voisins se détachent l'un de l'autre."""
    v = VIEW / np.linalg.norm(VIEW)

    def f(n, P):
        idx = band(n, shift)
        if rim:
            idx = np.where(n @ v < 0.28, np.maximum(idx - 2, 0), idx)
        return ramp_colors(ramp, idx)
    return f


def rubble(sc, x, y, r, rng, palette, oid=None, density=55):
    """Un tas de débris : de petits éclats de couleurs de `palette`."""
    oid = oid or sc.new_id()
    pieces = []
    for _ in range(int(density * r * r)):
        a = rng.random() * 6.283
        d = (rng.random() ** 0.7) * r
        h = (1 - d / r) * 0.7 * r * (0.6 + 0.4 * rng.random())
        pieces.append((x + d * np.cos(a), y + d * np.sin(a), h))
    pieces.sort(key=lambda q: (q[0] + q[1], q[2]))
    for qx, qy, qz in pieces:
        c = rng.choice(palette)
        w = rng.choice((3, 4, 5))
        px, py = sc.p(qx, qy, qz)
        dep = qx + qy + qz * 0.7111
        for dx in range(w):
            for dy, cc in ((0, tb.shade(c, -1)), (1, c), (2, tb.shade(c, 1))):
                X, Y = round(px) + dx, round(py) + dy
                if 0 <= X < sc.w and 0 <= Y < sc.h and dep >= sc.z[Y, X] - 0.4:
                    sc.cv.a[Y, X] = cc
                    sc.z[Y, X] = dep
                    sc.id[Y, X] = oid
    return oid


def jagged(seed, base, amp, step=0.35, n=60):
    """Un profil déchiqueté (hauteur selon l'abscisse) pour un pan de mur en
    ruine."""
    import random as _r
    rr = _r.Random(seed)
    knots = np.array([base + rr.random() * amp for _ in range(n)])

    def f(a):
        i = np.clip((np.asarray(a) / step).astype(int), 0, n - 1)
        return knots[i]
    return f


def cut_above(motif, top, rim_color=None):
    """Un motif coupé au-dessus du profil top(a), arête claire sur le haut."""
    def m(a, b):
        out = motif(a, b)
        t = top(a)
        cut = b > t
        out[cut] = 0
        if rim_color is not None:
            out[(b > t - 0.14) & ~cut] = rim_color
        return out
    return m
