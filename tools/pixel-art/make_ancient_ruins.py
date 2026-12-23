"""Les ruines du peuple ancien (mode Histoire), au nouveau style.

    python3 -B tools/pixel-art/make_ancient_ruins.py [--only NOM]

Un peuple disparu, en avance sur son temps grâce aux pierres célestes. Son
langage visuel tourne le dos à celui des Bretons : tout est rond (anneaux,
coupoles, roues), sans bois ni tuiles, dans une pierre de lune bleu pâle
(rampe « lune »), parcourue de veines de métal céleste (rampe « glace »).
Le temps a cassé, enfoui et couvert de mousse. Rien n'est noir.

Chaque ruine a deux dessins, à sa taille d'affichage (échelle 1) :
- `NOM.png` : la ruine endormie, signes gravés, veines ternes ;
- `NOM_glow.png` : la lumière des signes et des veines, à poser par-dessus en
  fondu quand la ruine s'éveille (sur une stèle, le jeu peut n'en montrer que
  le bas, puis monter : les phrases se lisent de bas en haut).

L'écriture vient de ancient_signs.py. Écrit dans assets/shared/ruins/ ; le
fichier ruines.json donne pour chaque dessin l'ancre (centre de l'emprise au
sol), les mots gravés et, pour une stèle, la place de chaque mot ; signes.png
réunit les signes seuls, dans l'ordre de la clé « signes ».
"""

import argparse
import json
import math
import pathlib
import random
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import ancient_signs as signs  # noqa: E402
import twinbee as tb  # noqa: E402
import twinbee_rustique as tr  # noqa: E402
from twinbee import COL  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/shared/ruins"

# Les deux rampes du peuple ancien, ajoutées à celles du décor.
for _name, _ramp in {
    "lune": ["#6c6a94", "#8f91b8", "#b3b9d6", "#d3dbea", "#f0f5f9"],
    "glace": ["#466f9e", "#5f9cc2", "#84cbe0", "#b4ecf2", "#eefffb"],
}.items():
    COL[_name] = [tb.hx(c) for c in _ramp]
    for _i, _c in enumerate(COL[_name]):
        tb._WHERE.setdefault(_c[:3], (_name, _i))

VEIN = COL["glace"][1]          # une veine éteinte
SHADOW = (74, 66, 104, 62)      # ombre posée sur l'herbe
RAMP = np.array(COL["lune"], np.uint8)
LEAF = np.array(COL["feuille"], np.uint8)
# Le plan qui regarde le joueur : u vers la droite de l'écran, w vers l'œil.
R2 = math.sqrt(0.5)


# --- Matière -----------------------------------------------------------------

def weather(idx, X, Y, seed, moss):
    """Des crans de rampe usés (idx) aux couleurs : éclats, mousse. moss :
    tableau de 0 (jamais) à 1 (partout)."""
    n1, n2 = tb.vnoise(X, Y, 1.1, seed), tb.vnoise(X, Y, 3.7, seed + 5)
    idx = np.where(n1 * 0.7 + n2 * 0.3 > 0.74, idx - 1, idx)
    out = RAMP[np.clip(idx, 0, 4)]
    m = n1 * 0.6 + n2 * 0.4 + moss
    lit = np.clip(idx, 1, 3)
    green = m > 1.0
    out[green] = LEAF[np.clip(lit[green] + (n2[green] > 0.62), 1, 4)]
    return out


def slab(lit, seed=0, w=1.7, h=0.95, moss=0.35, moss_h=1.0, veins=(), vveins=(), joints=True):
    """Grandes dalles presque sans joint (joints=False : une seule pierre). veins : hauteurs des veines de métal
    céleste ; vveins : leurs abscisses."""
    def m(a, b):
        a, b = np.asarray(a, float), np.asarray(b, float)
        row = np.floor(b / h)
        u = a / w + ((row * 0.37 + seed * 0.13) % 1.0)
        joint = ((b / h) % 1.0 < 0.05) | ((u % 1.0) < 0.03)
        joint &= joints
        k = (np.floor(u) * 5 + row * 3 + seed) % 7
        idx = np.where(k == 0, lit - 1, lit)
        idx = np.where(joint, lit - 1, idx).astype(int)
        out = weather(idx, a, b, seed, moss * np.clip(1.6 - b / moss_h, 0, 1.6))
        for z in veins:
            out[np.abs(b - z) < 0.035] = VEIN
        for x in vveins:
            out[np.abs(a - x) < 0.045] = VEIN
        return out
    return m


def paving(sc, r, seed, gaps=0.5):
    """Un dallage rond, mangé par l'herbe."""
    def m(a, b):
        d = np.hypot(a, b)
        n = tb.vnoise(a, b, 0.9, seed) * 0.6 + tb.vnoise(a, b, 2.6, seed + 2) * 0.4
        ring = np.floor(d / 1.1)
        t = np.arctan2(b, a) / (2 * math.pi) * np.maximum(1, np.round(ring * 5 + 3)) + ring * 0.4
        joint = ((d / 1.1) % 1.0 < 0.09) | (t % 1.0 < 0.06 / np.maximum(0.4, d / 3))
        idx = np.where((np.floor(t) + ring) % 3 == 0, 2, 3)
        out = weather(idx, a, b, seed, np.full(len(a), 0.2))
        out[joint] = COL["feuille"][2]
        out[(d > r) | (n + 0.35 * d / r > gaps + 0.35)] = 0
        return out
    oid = sc.new_id(outline=False)
    sc.face((0, 0, 0), (1, 0, 0), (0, 1, 0), [(-r, -r), (r, -r), (r, r), (-r, r)], m, oid)


def round_shade(seed, shift=0, moss=0.0, vein=None, inside=None):
    """Couleur d'une surface courbe : lumière en cinq crans, usure. vein(P) :
    masque des veines ; inside(n, P) : couleurs d'une face vue de dedans."""
    def f(n, P):
        idx = tr.band(n, shift)
        out = weather(idx, P[:, 0] + P[:, 1] * 0.7, P[:, 2] + P[:, 1] * 0.5, seed,
                      moss * np.clip(1.5 - P[:, 2], 0, 1.5))
        if vein is not None:
            out[vein(P)] = VEIN
        if inside is not None:
            back = n @ tr.VIEW < 0
            out[back] = inside(n[back], P[back])
        return out
    return f


def disc_piece(sc, o, A, B, thick, r_in, r_out, t0, t1, motif, seed=0, zmin=0.0):
    """Un morceau d'anneau épais. o : centre de la face avant ; A, B : les axes
    du plan ; l'épaisseur part derrière. r_out : rayon ou fonction de l'angle.
    motif(t, r) colore la face avant ; rien sous zmin (enfoui)."""
    o, A, B = (np.array(v, float) for v in (o, A, B))
    N = np.cross(A, B)
    N *= np.sign(N @ tr.VIEW)
    ro = r_out if callable(r_out) else (lambda t: np.full(np.shape(t), float(r_out)))
    oid = sc.new_id()

    def buried(P, C):
        C = C.copy()
        C[P[:, 2] < zmin] = 0
        return C

    def side(points, normal):
        C = round_shade(seed + 3, 0, 0.25)(normal, points)
        sc.splat(points, buried(points, C), oid)

    rmax = float(np.max(ro(np.linspace(t0, t1, 400))))
    nt = int(rmax * (t1 - t0) / 0.012) + 2
    T, K = np.meshgrid(np.linspace(t0, t1, nt), np.linspace(0, thick, int(thick / 0.012) + 2))
    T, K = T.ravel(), K.ravel()
    radial = np.cos(T)[:, None] * A + np.sin(T)[:, None] * B
    side(o + ro(T)[:, None] * radial - K[:, None] * N, radial)
    if r_in > 0:
        side(o + r_in * radial - K[:, None] * N, -radial)
    # les flancs des dents et les deux cassures
    edges = [(t0, -1.0), (t1, 1.0)]
    fine = np.linspace(t0, t1, nt)
    jump = np.nonzero(np.abs(np.diff(ro(fine))) > 0.05)[0]
    edges += [(fine[j], math.copysign(1.0, ro(fine[j:j + 1])[0] - ro(fine[j + 1:j + 2])[0])) for j in jump]
    for t, s in edges:
        R, K2 = np.meshgrid(np.arange(r_in, max(ro(np.array([t - 0.01]))[0], ro(np.array([t + 0.01]))[0]), 0.012),
                            np.linspace(0, thick, int(thick / 0.012) + 2))
        R, K2 = R.ravel(), K2.ravel()
        d = math.cos(t) * A + math.sin(t) * B
        tang = s * (-math.sin(t) * A + math.cos(t) * B)
        side(o + R[:, None] * d - K2[:, None] * N, np.tile(tang, (len(R), 1)))

    def front(a, b):
        r = np.hypot(a, b)
        t = (np.arctan2(b, a) - t0) % (2 * math.pi) + t0
        C = np.array(motif(t, r))
        C[(r < r_in) | (r > ro(t)) | (t > t1)] = 0
        C[(o[2] + a * A[2] + b * B[2]) < zmin] = 0
        return C
    q = rmax + 0.1
    sc.face(o, A, B, [(-q, -q), (q, -q), (q, q), (-q, q)], front, oid, eps=0.05)
    return oid


def tufts(sc, spots, rng):
    """Des touffes d'herbe et de mousse au pied des pierres."""
    for x, y, r in spots:
        oid = sc.new_id()
        for _ in range(4):
            dx, dy = (rng.uniform(-r, r) * 0.8 for _ in range(2))
            sc.ellipsoid((x + dx, y + dy, 0.0), r * 0.6, r * 0.6, r * rng.uniform(0.5, 0.95),
                         tr.ramp_shade("feuille", 0), oid, zmin=0.0)


def fallen(sc, spots, rng):
    """Des blocs tombés, à demi enfouis."""
    for x, y, s in spots:
        h = s * rng.uniform(0.35, 0.75)
        w = s * rng.uniform(0.7, 1.0)
        k = rng.randrange(90)
        sc.box(x - s / 2, x + s / 2, y - w / 2, y + w / 2, 0.0, h, slab(4, k, moss=0.45, moss_h=9),
               slab(3, k), slab(1, k))


# --- Gravure et lumière ------------------------------------------------------

class Ruin:
    """Une scène, ses signes gravés et sa couche de lumière."""

    def __init__(self, name, w, h, anchor):
        self.name = name
        self.sc = tr.Scene(w, h, anchor)
        self.anchor = anchor
        self.stamps = []         # (dessin, x, y, décalage(x), face)
        self.words = []
        self.spans = []
        self.shadow = []

    def engrave(self, mask, x, y, lean, oid, stretch=1):
        """Grave `mask`, coin haut gauche en (x, y) ; lean : pixels de descente
        par pixel vers la droite (0,5 face gauche, −0,5 face droite), ou une
        fonction de l'abscisse ; stretch 2 : couché au sol (2 pour 1)."""
        self.stamps.append((np.repeat(mask, stretch, axis=1), round(x), round(y), lean, oid))

    def finish(self):
        sc = self.sc
        sc.inner_outline()
        tb.outline(sc.cv)
        a = sc.cv.a
        lit = np.all(a[..., :3] == VEIN[:3], axis=-1) & (a[..., 3] > 0)
        carved = np.zeros_like(lit)
        for mask, x0, y0, lean, oid in self.stamps:
            for gy, gx in zip(*np.nonzero(mask)):
                off = lean(x0 + gx) if callable(lean) else math.floor(gx * lean)
                x, y = x0 + gx, y0 + gy + round(off)
                if 0 <= x < sc.w and 0 <= y < sc.h and a[y, x, 3] and (oid is None or sc.id[y, x] == oid):
                    carved[y, x] = True
        # le trait gravé, et son arête éclairée en bas à droite
        ys, xs = np.nonzero(carved)
        src = a.copy()
        for y, x in zip(ys, xs):
            a[y, x] = COL["glace"][0]
            if y + 1 < sc.h and not carved[y + 1, x] and src[y + 1, x, 3] and sc.id[y + 1, x] == sc.id[y, x]:
                a[y + 1, x] = tb.shade(tuple(src[y + 1, x]), -1)
        lit |= carved
        glow = np.zeros_like(a)
        near = np.zeros(lit.shape, int)
        for dy, dx, k in ((0, 1, 2), (0, -1, 2), (1, 0, 2), (-1, 0, 2), (1, 1, 1), (-1, 1, 1), (1, -1, 1), (-1, -1, 1),
                          (0, 2, 1), (0, -2, 1), (2, 0, 1), (-2, 0, 1)):
            near = np.maximum(near, np.roll(np.roll(lit, dy, 0), dx, 1) * k)
        glow[near == 1] = COL["glace"][2][:3] + (80,)
        glow[near == 2] = COL["glace"][2][:3] + (150,)
        # un signe allumé : blanc dans un halo bleu profond, pour rester
        # lisible sur la pierre claire
        for reach, alpha in ((2, 120), (1, 225)):
            grown = np.zeros_like(carved)
            for dy in range(-reach, reach + 1):
                for dx in range(-reach, reach + 1):
                    if abs(dy) + abs(dx) <= reach + 1:
                        grown |= np.roll(np.roll(carved, dy, 0), dx, 1)
            glow[grown] = COL["glace"][0 if reach == 1 else 1][:3] + (alpha,)
        glow[lit] = COL["glace"][3]
        glow[carved] = COL["glace"][4]
        self.glow = glow
        if self.shadow:
            pts = [(x, y) for x, y, _ in self.shadow] + [(x + 0.45 * z, y - 0.2 * z) for x, y, z in self.shadow]
            m = sc.cv._mask([sc.p(x, y) for x, y in tb.hull(pts)]) & (a[..., 3] == 0)
            a[m] = SHADOW

    def save(self, meta):
        Image.fromarray(self.sc.cv.a, "RGBA").save(OUT / f"{self.name}.png")
        Image.fromarray(self.glow, "RGBA").save(OUT / f"{self.name}_glow.png")
        meta[self.name] = {"ancre": list(self.anchor), "mots": self.words}
        if self.spans:
            meta[self.name]["places"] = self.spans


# --- Les ruines --------------------------------------------------------------

STELES = {
    "stele_chute": ["pierre*", "tomber", "maison+"],
    "stele_savoir": ["personne+", "main", "pierre*", "roue"],
    "stele_prophetie": ["n1000", "annee", "demon", "revenir"],
    "stele_heros": ["heros", "bouclier", "personne+"],
    "stele_ascension": ["personne+", "monter", "lumiere", "paix"],
}


def stele(name, words, seed):
    """Une pierre levée, une phrase sur sa face éclairée ; au sommet, un œil
    rond où tenait une pierre céleste."""
    rng = random.Random(seed)
    text, spans = signs.column(words)
    wide = 1.95
    top = text.shape[0] / tb.PX_PER_M + 2.4
    r = Ruin(name, 150, round(top * 30) + 80, (70, round(top * 30) + 44))
    sc = r.sc
    x0, x1, y0, y1 = -wide / 2, wide / 2, -0.35, 0.35
    sc.box(x0 - 0.4, x1 + 0.4, y0 - 0.4, y1 + 0.4, 0, 0.3, slab(4, seed), slab(3, seed), slab(1, seed))
    oid = sc.new_id()
    crest = top - wide / 2
    chip = rng.choice((-1, 1))

    def shape(motif):
        def m(a, b):
            c = motif(a, b)
            da = a - wide / 2
            c[(b > crest) & (np.hypot(da, b - crest) > wide / 2)] = 0
            hole = np.hypot(da, b - crest)
            c[hole < 0.52] = VEIN
            c[hole < 0.43] = COL["lune"][0]
            c[(hole < 0.43) & (da + (b - crest) < -0.12)] = tb.INSIDE
            # un coin parti avec le temps
            n = tb.vnoise(a, b, 2.3, seed)
            c[(chip * da > 0.35 + 0.35 * n) & (b > crest + 0.1 + 0.3 * n)] = 0
            return c
        return m
    # l'épaisseur : des tranches de l'arrière vers l'avant
    for k in range(18):
        y = y0 + (y1 - y0) * k / 17
        sc.face((x0, y, 0), (1, 0, 0), (0, 0, 1), [(0, 0.3), (wide, 0.3), (wide, top), (0, top)],
                shape(tb.solid(COL["lune"][1] if k < 17 else COL["lune"][3])), oid)
    sc.face((x1, y1, 0), (0, -1, 0), (0, 0, 1), [(0, 0.3), (0.7, 0.3), (0.7, crest), (0, crest)], slab(1, seed), oid)
    sc.face((x0, y1, 0), (1, 0, 0), (0, 0, 1), [(0, 0.3), (wide, 0.3), (wide, top), (0, top)],
            shape(slab(3, 2, w=99, h=99, joints=False, moss=0.3, vveins=(0.13, wide - 0.13))), oid)
    fallen(sc, [(x1 + 0.7, 0.7, 0.5)], rng)
    tufts(sc, [(x0 - 0.3, 0.75, 0.32), (0.5, 0.95, 0.22), (x1 + 0.4, -0.2, 0.3)], rng)
    left, foot = sc.p(x0, y1, 0.55)
    dx = round((wide * tb.TW / tb.M_PER_TILE - text.shape[1]) / 2)
    y = round(foot - text.shape[0] + dx / 2)
    r.engrave(text, left + dx, y, 0.5, oid)
    r.words = words
    r.spans = [[y + a - 3, y + b + text.shape[1] // 2 + 2] for a, b in spans]
    r.shadow = [(x0, y0, 0), (x1, y0, 0), (x0, y1, 0), (x1, y1, 0), (x0, 0, crest), (x1, 0, crest), (0, 0, top)]
    return r


def arch():
    """La Porte du ciel : un anneau de pierre dressé, à demi enfoui, brisé en
    haut ; les morceaux manquants flottent encore."""
    rng = random.Random(5)
    r = Ruin("porte_du_ciel", 330, 330, (150, 250))
    sc = r.sc
    paving(sc, 4.6, 8, 0.45)
    ro, ri, zc, th = 3.5, 2.35, 2.55, 1.0
    for k, (e, z) in enumerate(((0.75, 0.22), (0.35, 0.44))):
        sc.box(-ro - e, ro + e, -th / 2 - e, th / 2 + e, 0 if k == 0 else 0.22, z,
               slab(4, k + 2, moss=0.3, moss_h=9), slab(3, k), slab(1, k))
    ws = ["ciel", "etoile", "personne", "main", "porte", "lumiere", "soleil"]
    A, B = (1, 0, 0), (0, 0, 1)

    def motif(t, rr):
        idx = np.full(len(t), 3)
        idx[(t * 180 / math.pi / 24) % 1.0 < 0.035] = 2
        idx[(np.floor(t * 180 / math.pi / 24) % 3) == 1] -= 1
        out = weather(np.clip(idx, 2, 4), rr * np.cos(t), rr * np.sin(t) + zc, 11,
                      0.5 * np.clip(1.2 - (rr * np.sin(t) + zc), 0, 1.2))
        out[(np.abs(rr - ri - 0.13) < 0.045) | (np.abs(rr - ro + 0.13) < 0.045)] = VEIN
        return out
    d = math.pi / 180
    front = (0, th / 2, zc)
    main = [disc_piece(sc, front, A, B, th, ri, ro, 88 * d, 232 * d, motif, 1, 0.44),
            disc_piece(sc, front, A, B, th, ri, ro, -52 * d, 30 * d, motif, 2, 0.44)]
    bits = [disc_piece(sc, (0.28, th / 2, zc + 0.3), A, B, th, ri, ro, 60 * d, 80 * d, motif, 3),
            disc_piece(sc, (0.42, th / 2, zc + 0.08), A, B, th, ri, ro, 37 * d, 52 * d, motif, 4)]
    rm = (ro + ri) / 2
    for word, ang, oid in zip(ws, (212, 186, 160, 134, 108, 70, 4), [main[0]] * 5 + [bits[0], main[1]]):
        o = (0.28, 0.3) if oid == bits[0] else (0, 0)
        px, py = sc.p(rm * math.cos(ang * d) + o[0], th / 2, zc + rm * math.sin(ang * d) + o[1])
        r.engrave(signs.sign(word), px - 6, py - 6 - 3, 0.5, oid)
    fallen(sc, [(3.6, 1.9, 0.9), (2.6, 2.6, 0.55), (-3.9, 1.7, 0.6)], rng)
    tufts(sc, [(-4.2, 1.1, 0.4), (-1.2, 1.35, 0.3), (1.9, 1.5, 0.35), (4.3, 0.2, 0.4)], rng)
    r.words = ws
    r.shadow = [(x, y, z) for x in (-ro - 0.7, ro + 0.7) for y in (-1.2, 1.2) for z in (0, 0.3)] + \
               [(-ro, 0, zc), (ro, 0, zc), (0, 0, zc + ro)]
    # le voile de lumière entre les pierres, quand la porte s'éveille
    cv = tb.Canvas(sc.w, sc.h, r.anchor)

    def veil(a, b):
        q = np.hypot(a, b)
        c = np.zeros((len(a), 4), np.uint8)
        wave = np.sin(q * 5.0 + 2.2 * np.arctan2(b, a))
        c[:] = COL["glace"][2][:3] + (105,)
        c[wave > 0.55] = COL["glace"][3][:3] + (150,)
        c[tb.vnoise(a, b, 5.0, 3) > 0.93] = COL["glace"][4][:3] + (230,)
        c[(q > ri) | (b + zc < 0.44)] = 0
        return c
    cv.face((0, 0, zc), A, B, [(-3, -3), (3, -3), (3, 3), (-3, 3)], veil)
    r.veil = cv.a
    return r


def dome():
    """La Maison des étoiles : une coupole éventrée ; dedans, la carte du ciel
    incrustée dans la voûte et le socle d'une pierre céleste."""
    rng = random.Random(9)
    r = Ruin("maison_des_etoiles", 390, 380, (190, 245))
    sc = r.sc
    paving(sc, 6.0, 4, 0.42)
    R, Rin, H, RZ = 4.4, 4.05, 1.45, 4.3
    face_a = math.radians(20)
    knots = [rng.random() for _ in range(40)]

    def gap(ang):
        """Écart (rad) à l'axe de la brèche, tournée vers le joueur."""
        return np.abs((ang - face_a + math.pi) % (2 * math.pi) - math.pi)

    def wall_top(ang):
        j = np.array(knots)[(np.floor(ang * 5.5) % 40).astype(int)]
        g = gap(ang)
        return np.where(g < 0.28, 0.25, np.where(g < 0.86, 0.4 + 0.9 * j * np.clip(g, 0, 1), H))

    def broken(P):
        n = P / np.linalg.norm(P, axis=1)[:, None]
        ang = np.arctan2(P[:, 1], P[:, 0])
        jag = np.array(knots)[(np.floor(ang * 6 + 40) % 40).astype(int)] * 0.18
        h = np.array([0.80, 0.42, 0.42])
        return np.arccos(np.clip(n @ (h / np.linalg.norm(h)), -1, 1)) - 0.98 - jag

    stars = [(rng.uniform(2.3, 5.6), rng.uniform(0.08, 1.2), rng.choice((0.09, 0.13, 0.2))) for _ in range(60)]

    def vault(n, P):
        """La voûte vue de dedans : un ciel prune et bleu, semé d'étoiles."""
        ang = np.arctan2(P[:, 1], P[:, 0]) % (2 * math.pi)
        el = np.arctan2(P[:, 2] - H, np.hypot(P[:, 0], P[:, 1]))
        out = np.empty((len(P), 4), np.uint8)
        out[:] = COL["lune"][0]
        out[tb.vnoise(ang * 3, el * 3, 1.4, 5) > 0.6] = COL["lilas"][1]
        for k, e in enumerate((0.35, 0.75, 1.15)):
            out[np.abs(el - e - 0.08 * np.sin(ang * 2 + k)) < 0.012] = VEIN
        for sa, se, s in stars:
            da, de = np.abs((ang - sa)) * np.cos(se) * 4.0, np.abs(el - se) * 4.0
            out[(da + de < s) | ((da < 0.03) & (de < s * 1.7)) | ((de < 0.03) & (da < s * 1.7))] = VEIN
        return out

    # la voûte : deux coques, et la tranche de la cassure
    dom = sc.new_id()
    for rad, inner in ((R, False), (Rin, True)):
        nph, nth = int(2 * math.pi * rad / 0.013), int(math.pi / 2 * rad / 0.013)
        TT, EE = np.meshgrid(np.linspace(0, 2 * math.pi, nph, endpoint=False), np.linspace(0, math.pi / 2, nth))
        TT, EE = TT.ravel(), EE.ravel()
        s = np.stack([np.cos(EE) * np.cos(TT), np.cos(EE) * np.sin(TT), np.sin(EE)], 1)
        q = np.array([rad, rad, RZ * rad / R])
        P = s * q + np.array([0, 0, H])
        cut = broken(s * q)
        n = s / q
        n /= np.linalg.norm(n, axis=1)[:, None]
        ok = cut > 0
        front = n @ tr.VIEW > 0

        def ribs(P):
            ang = np.arctan2(P[:, 1], P[:, 0])
            return (np.abs((ang * 6 / math.pi) % 1.0 - 0.5) < 0.012) & (P[:, 2] < H + 0.9 * RZ)
        if inner:
            k = ok & ~front
            sc.splat(P[k], vault(n[k], P[k]), sc.new_id())
        else:
            k = ok & front
            C = round_shade(21, 0, 0.0, vein=ribs)(n[k], P[k])
            ang, el = np.arctan2(P[k][:, 1], P[k][:, 0]), P[k][:, 2]
            jo = ((el - H) / 0.9) % 1.0 < 0.035
            C[jo & (C[:, 2] > 120)] = COL["lune"][1]
            u, v = P[k][:, 0] - P[k][:, 1], P[k][:, 0] + P[k][:, 1] - el
            mo = tb.vnoise(u, v, 0.8, 31) * 0.6 + tb.vnoise(u, v, 2.6, 32) * 0.4
            g = mo + 0.12 * np.clip(2.6 - el, -1, 1) > 0.74
            C[g] = LEAF[np.clip(tr.band(n[k][g]), 1, 4)]
            sc.splat(P[k], C, dom)
            edge = (cut > 0) & (cut < 0.02)
            for t in np.linspace(0, 1, 26):
                Q = s[edge] * (q * (1 - t * (1 - Rin / R))) + np.array([0, 0, H])
                sc.splat(Q, np.tile(np.array(COL["lune"][3 if t < 0.3 else 2], np.uint8), (len(Q), 1)), dom)

    # le mur rond, sa corniche veinée, sa frise de signes
    wall = sc.new_id()
    na = int(2 * math.pi * R / 0.013)
    TT, ZZ = np.meshgrid(np.linspace(0, 2 * math.pi, na, endpoint=False), np.arange(0, H, 0.014))
    TT, ZZ = TT.ravel(), ZZ.ravel()
    keep = ZZ < wall_top(TT)
    TT, ZZ = TT[keep], ZZ[keep]
    n = np.stack([np.cos(TT), np.sin(TT), np.zeros(len(TT))], 1)
    front = n @ tr.VIEW > 0
    Po = n * R + np.array([0, 0, 1]) * ZZ[:, None]
    Co = round_shade(23, 0, 0.35, vein=lambda P: (np.abs(P[:, 2] - 1.38) < 0.035) | (np.abs(P[:, 2] - 0.32) < 0.035))(n, Po)
    sc.splat(Po[front], Co[front], wall)
    Pi = n * Rin + np.array([0, 0, 1]) * ZZ[:, None]
    ins = np.tile(np.array(COL["lune"][1], np.uint8), (len(Pi), 1))
    ins[((TT * 8 / math.pi) % 1.0 < 0.06)] = COL["lune"][0]
    ins[np.abs(ZZ - 1.38) < 0.04] = VEIN
    sc.splat(Pi[~front], ins[~front], sc.new_id())
    ta = np.linspace(0, 2 * math.pi, na, endpoint=False)
    for t in np.linspace(0, 1, 28):
        rad = Rin + (R - Rin) * t
        Q = np.stack([np.cos(ta) * rad, np.sin(ta) * rad, wall_top(ta)], 1)
        Q = Q[wall_top(ta) < H - 0.01]
        sc.splat(Q, np.tile(np.array(COL["lune"][4], np.uint8), (len(Q), 1)), wall)

    # le sol de la salle, un cercle de métal, le socle
    def floor(a, b):
        d = np.hypot(a, b)
        out = weather(np.where((np.floor(d / 0.9) % 2) == 0, 3, 2), a, b, 14, np.full(len(a), 0.12))
        out[(np.abs(d - 2.7) < 0.06) | (np.abs(d - 1.5) < 0.06)] = VEIN
        out[d > Rin] = 0
        return out
    fl = sc.new_id(outline=False)
    sc.face((0, 0, 0.06), (1, 0, 0), (0, 1, 0), [(-R, -R), (R, -R), (R, R), (-R, R)], floor, fl)
    cap = lambda rho, ang, n, P: np.where((np.abs(rho - 0.7) < 0.08)[:, None], np.array(VEIN, np.uint8), RAMP[4])  # noqa: E731
    sidec = lambda t, ang, n, P: round_shade(6)(n, P)  # noqa: E731
    sc.cylinder((0, 0, 0.06), (0, 0, 0.35), 0.95, sidec, cap)
    sc.cylinder((0, 0, 0.35), (0, 0, 0.95), 0.6, sidec, cap, r1=0.45)
    ws = ["ciel", "etoile", "main", "roue"]
    # la frise court sur le flanc éclairé
    k = tb.TW / tb.M_PER_TILE
    for i, word in enumerate(ws):
        ang = math.radians((113, 99, 87, 76)[i])
        px, _ = sc.p(R * math.cos(ang), R * math.sin(ang))

        def lean(x):
            u = (x - r.anchor[0]) / k          # x − y sur le mur
            s = math.sqrt(max(0.0, 2 * R * R - u * u))
            return r.anchor[1] + s * tb.TH / tb.M_PER_TILE
        r.engrave(signs.sign(word), px - 6, -0.86 * 30 - 6, lean, wall)
    fallen(sc, [(4.4, 3.4, 1.1), (3.3, 4.7, 0.8), (2.5, 2.9, 0.6), (5.2, 2.2, 0.5), (4.9, 4.6, 0.4)], rng)
    tufts(sc, [(-1.2, 4.9, 0.45), (1.0, 4.9, 0.35), (4.9, -0.7, 0.45), (4.9, 1.2, 0.3), (-3.4, 3.6, 0.35)], rng)
    r.words = ws
    r.shadow = [(R * math.cos(t), R * math.sin(t), z) for t in np.linspace(0, 6.2, 24) for z in (0, H)] + \
               [(2.6 * math.cos(t), 2.6 * math.sin(t), 4.8) for t in np.linspace(0, 6.2, 12)]
    return r


def machine():
    """La Grande Roue : une machine arrêtée, une roue penchée à demi enfouie,
    une autre couchée ; leurs moyeux étaient des pierres célestes."""
    rng = random.Random(3)
    r = Ruin("grande_roue", 340, 270, (150, 185))
    sc = r.sc
    paving(sc, 4.0, 6, 0.4)

    def teeth(ro, n, h):
        return lambda t: ro + np.where((np.asarray(t) * n / (2 * math.pi)) % 1.0 < 0.5, h, 0.0)

    def gear(ro, ri, zc=None, lit=3):
        def motif(t, rr):
            idx = np.full(len(t), lit)
            idx[(t * 6 / math.pi) % 1.0 < 0.05] -= 1
            idx[(rr > ro - 0.02)] -= 1
            moss = 0.45 * np.clip(1.3 - (rr * np.sin(t) + zc), 0, 1.3) if zc is not None else np.full(len(t), 0.33)
            out = weather(idx, rr * np.cos(t), rr * np.sin(t), 17, moss)
            out[(np.abs(rr - ri - 0.14) < 0.045) | (np.abs(rr - ro + 0.14) < 0.045)] = VEIN
            return out
        return motif
    s, c = math.sin(0.28), math.cos(0.28)
    A, B, o = (1, 0, 0), (0, -s, c), np.array((-0.3, -0.3, 1.35))
    N = np.array((0, c, s))
    ro, ri = 2.7, 1.75
    full = 2 * math.pi
    big = disc_piece(sc, o, A, B, 0.6, ri, teeth(ro, 14, 0.42), 0.0, full - 1e-3, gear(ro, ri, 1.35), 5, 0.0)
    for k in range(3):
        t = 0.45 + k * full / 3
        d = math.cos(t) * np.array(A) + math.sin(t) * np.array(B)
        sc.cylinder(o - 0.3 * N + d * 0.5, o - 0.3 * N + d * (ri + 0.05), 0.2,
                    lambda t_, a_, n, P: np.where((P[:, 2] > 0)[:, None], round_shade(8)(n, P), 0).astype(np.uint8))
    disc_piece(sc, o + 0.12 * N, A, B, 0.8, 0.36, 0.78, 0.0, full - 1e-3, gear(0.78, 0.3, 3.0), 6, 0.0)
    ws = ["roue", "pierre", "main", "feu", "soleil"]
    for word, deg in zip(ws, (168, 133, 98, 63, 28)):
        q = o + 2.22 * (math.cos(math.radians(deg)) * np.array(A) + math.sin(math.radians(deg)) * np.array(B))
        px, py = sc.p(*q)
        r.engrave(signs.sign(word), px - 6, py - 9, 0.5, big)
    disc_piece(sc, (3.3, 2.1, 0.42), (1, 0, 0), (0, 1, 0), 0.42, 0.6, teeth(1.35, 9, 0.32), 0.0, full - 1e-3,
               gear(1.35, 0.6, None, 4), 7, 0.0)
    fallen(sc, [(-2.9, 1.6, 0.8), (0.9, 2.9, 0.5)], rng)
    tufts(sc, [(-3.2, 0.6, 0.4), (0.3, 0.9, 0.4), (2.6, 0.4, 0.35), (4.9, 1.0, 0.3), (-1.6, 1.2, 0.3)], rng)
    r.words = ws
    r.shadow = [(-3.3, -0.5, 0), (2.8, -0.5, 0), (-3, 0.4, 0), (2.6, 0.4, 0), (-2.6, -1, 2.6), (2, -1, 2.6), (-0.3, -1.2, 4.2),
                (4.8, 1.2, 0.3), (4.6, 3.4, 0.3), (1.8, 3.2, 0.3)]
    return r


def colossus(forest=False):
    """La Veilleuse : la tête d'une statue immense, tombée, les yeux clos.
    forest : la première ruine de l'Histoire (chapitre 3), avalée par la
    forêt : enfouie jusqu'à la bouche, moussue, couverte de lierre."""
    rng = random.Random(12)
    r = Ruin("la_veilleuse_foret" if forest else "la_veilleuse", 330, 330, (160, 245))
    moss = 0.75 if forest else 0.3
    sc = r.sc
    paving(sc, 4.4, 12, 0.36)
    BIG = 1.5
    c0 = np.array((0.0, 0.0, 1.6 if forest else 2.35))
    tilt = 0.16
    U = np.array((R2, -R2, 0.0))
    W = np.array((R2, R2, 0.0))

    def local(P):
        q = P - c0
        u, v = q @ U, q[:, 2]
        return ((u * math.cos(tilt) - v * math.sin(tilt)) / BIG, (u * math.sin(tilt) + v * math.cos(tilt)) / BIG,
                q @ W / BIG)

    def place(u, v, w):
        a, b = u * math.cos(tilt) + v * math.sin(tilt), -u * math.sin(tilt) + v * math.cos(tilt)
        return c0 + BIG * (a * U + w * W + np.array((0, 0, b)))

    def skull(u, v, w):
        jaw = np.clip(-v / 2.2, 0, 1)
        up = np.where(v > 0, 1.75, 2.15)
        return np.abs(u / (1.5 - 0.42 * jaw)) ** 2.3 + np.abs(v / up) ** 2.5 + np.abs(w / 1.6) ** 2.2

    def skin(n, P):
        u, v, w = local(P)
        out = round_shade(41, 0, moss)(n, P)
        if forest:
            # la mousse coule aussi du sommet
            top = tb.vnoise(P @ U, P[:, 2], 1.0, 77) * 0.6 + tb.vnoise(P @ U, P[:, 2], 3.2, 78) * 0.4 + 0.5 * (v - 0.75) - 0.2 * u
            green = (top > 0.72) & ~((v > 1.02) & (v < 1.5) & (np.abs(u) < 1.0) & (w > 0))
            out[green] = LEAF[np.clip(tr.band(n[green]), 1, 4)]
        front = w > 0
        au = np.abs(u)
        dark, soft = COL["lune"][0], COL["lune"][1]
        # orbites, paupières closes, bouche
        out[front & ((au - 0.62) ** 2 / 0.16 + (v - 0.32) ** 2 / 0.035 < 1)] = soft
        lid = 0.2 + 0.9 * (au - 0.62) ** 2
        out[front & (np.abs(v - lid) < 0.055) & (np.abs(au - 0.62) < 0.42)] = dark
        brow = 0.72 - 0.35 * (au - 0.55) ** 2
        out[front & (np.abs(v - brow) < 0.05) & (au > 0.16) & (au < 1.12)] = soft
        out[front & (np.abs(v + 0.83 - 0.25 * u * u) < 0.05) & (au < 0.44)] = dark
        out[front & (np.abs(v + 1.0) < 0.05) & (au < 0.2)] = soft
        # deux veines, des yeux vers le menton, et le bandeau
        out[front & (np.abs(au - 0.68) < 0.05) & (v < 0.05) & (v > -1.15)] = VEIN
        out[(v > 1.02) & (v < 1.5)] = RAMP[np.clip(tr.band(n[(v > 1.02) & (v < 1.5)], 1), 1, 4)]
        out[(np.abs(v - 1.02) < 0.045) | (np.abs(v - 1.5) < 0.045)] = VEIN
        return out
    # la tête : une boule de rayon variable (mâchoire plus étroite)
    PH, TH = np.meshgrid(np.linspace(0, math.pi, 900), np.linspace(0, 2 * math.pi, 1600, endpoint=False))
    s = np.stack([np.sin(PH.ravel()) * np.cos(TH.ravel()), np.cos(PH.ravel()), np.sin(PH.ravel()) * np.sin(TH.ravel())], 1)
    k = 1 / np.sqrt(skull(*s.T))
    for _ in range(8):
        k = k / np.sqrt(skull(*(s * k[:, None]).T))
    L = s * k[:, None]
    e = 1e-3
    g = np.stack([skull(L[:, 0] + e * (i == 0), L[:, 1] + e * (i == 1), L[:, 2] + e * (i == 2)) - skull(*L.T)
                  for i in range(3)], 1)

    def world(v3):
        a = v3[:, 0] * math.cos(tilt) + v3[:, 1] * math.sin(tilt)
        b = -v3[:, 0] * math.sin(tilt) + v3[:, 1] * math.cos(tilt)
        return a[:, None] * U + v3[:, 2][:, None] * W + b[:, None] * np.array((0, 0, 1.0))
    P, n = c0 + BIG * world(L), world(g)
    n /= np.linalg.norm(n, axis=1)[:, None]
    keep = P[:, 2] > 0
    head = sc.new_id()
    sc.splat(P[keep], skin(n[keep], P[keep]), head)
    for t in np.linspace(0, 1, 60):
        q = place(0.0, 0.62 - 0.95 * t, 1.55)
        sc.ellipsoid(q, 0.13 + 0.15 * t, 0.13 + 0.15 * t, 0.14, tr.ramp_shade("lune", 0, rim=False), head)
    # derrière elle, un disque de pierre brisé
    def halo(t, rr):
        idx = np.where((t * 9 / math.pi) % 1.0 < 0.06, 1, 2)
        out = weather(idx, rr * np.cos(t), rr * np.sin(t), 45, np.full(len(t), 0.42 if forest else 0.15))
        out[(np.abs(rr - 3.2) < 0.06) | (np.abs(rr - 2.55) < 0.05)] = VEIN
        return out
    ha, hb = U * math.cos(tilt) - np.array((0, 0, math.sin(tilt))), U * math.sin(tilt) + np.array((0, 0, math.cos(tilt)))
    for t0, t1 in ((-0.35, 0.95), (1.25, 3.5)):
        disc_piece(sc, c0 - 0.9 * W + np.array((0, 0, 0.35)), ha, hb, 0.45, 1.6, 3.4, t0, t1, halo, 46)
    ws = ["paix", "oeil", "etoile"]
    for word, u in zip(ws, (-0.72, 0.0, 0.72)):
        px, py = sc.p(*place(u, 1.26, 1.2))
        r.engrave(signs.sign(word), px - 6, py - 6, 0.0, head)
    fallen(sc, [(3.4, 0.6, 1.0), (0.6, 3.5, 0.7), (-1.6, 3.0, 0.5)], rng)
    tufts(sc, [(2.5, 1.0, 0.4), (1.0, 2.6, 0.3), (-0.9, 2.5, 0.45), (2.7, -0.9, 0.4), (-2.2, 1.6, 0.35)], rng)
    if forest:
        # le lierre : des tiges qui descendent du bandeau et du disque
        for u0, v0, n_leaf, drift in ((-1.25, 1.0, 20, 0.02), (1.1, 1.0, 24, -0.015), (0.95, 1.55, 12, 0.05),
                                      (-0.3, 1.72, 7, -0.06), (-1.05, 0.3, 13, -0.02)):
            oid = sc.new_id()
            for j in range(n_leaf):
                u, v = u0 + drift * j + 0.07 * math.sin(j * 1.3), v0 - 0.085 * j
                depth = 1 - abs(u / 1.5) ** 2.3 - abs(v / (1.75 if v > 0 else 2.15)) ** 2.5
                q = place(u, v, 1.6 * max(0.02, depth) ** 0.45 + 0.04)
                if q[2] > 0:
                    size = rng.uniform(0.09, 0.17)
                    sc.ellipsoid(q, size, size, size, tr.ramp_shade("feuille", -1), oid)
        tufts(sc, [(3.0, 1.9, 0.6), (1.7, 3.0, 0.5), (-0.2, 3.1, 0.55), (-2.7, 2.4, 0.6), (3.4, -0.6, 0.6),
                   (2.0, 2.0, 0.4), (-3.2, 0.9, 0.5)], rng)
    r.words = ws
    r.shadow = [(1.9 * math.cos(t), 1.9 * math.sin(t), z) for t in np.linspace(0, 6.2, 16) for z in (0, 2.4)] + [(0, 0, 5.2)]
    return r


def calendar():
    """Le Cadran des mille ans : un disque couché dans l'herbe, une phrase en
    rond, le héros au centre."""
    rng = random.Random(8)
    r = Ruin("cadran_des_mille_ans", 330, 200, (165, 100))
    sc = r.sc
    R = 4.5

    def motif(t, rr):
        idx = np.where(rr < 1.75, 4, np.where(rr < 3.75, 3, 2))
        idx[(rr > 3.9) & ((t * 36 / math.pi) % 1.0 < 0.16)] = 1
        idx[(rr > 1.75) & (rr < 3.75) & (((t + math.pi / 8) * 4 / math.pi) % 1.0 < 0.035)] = 2
        out = weather(idx, rr * np.cos(t), rr * np.sin(t), 27, np.full(len(t), 0.17))
        for q in (1.75, 3.8):
            out[np.abs(rr - q) < 0.06] = VEIN
        # une longue fissure, un bord parti
        x, y = rr * np.cos(t), rr * np.sin(t)
        fis = np.abs(y - 0.5 * x - 1.4 - 0.25 * np.sin(x * 4)) < 0.05
        out[fis] = COL["lune"][0]
        gone = tb.vnoise(x, y, 0.8, 6) * 0.5 + rr / R
        out[gone > 1.36] = 0
        return out
    oid = disc_piece(sc, (0, 0, 0.18), (1, 0, 0), (0, 1, 0), 0.18, 0, R, 0, 2 * math.pi - 1e-3, motif, 9, 0.0)
    ws = ["annee", "etoile", "tomber", "demon", "bouclier", "personne", "soleil", "revenir"]
    for i, word in enumerate(ws):
        a = -math.pi / 2 + i * math.pi / 4                 # à l'écran, en partant du haut
        rad = 2.76 * math.sqrt(2) * tb.TW / tb.M_PER_TILE
        r.engrave(signs.sign(word), 165 - 13 + rad * math.cos(a), 100 - 5 - 6 + rad / 2 * math.sin(a), 0.0, oid, 2)
    r.engrave(np.repeat(signs.sign("heros"), 2, axis=0), 165 - 27, 100 - 5 - 12, 0.0, oid, 4)
    fallen(sc, [(4.6, 1.3, 0.6), (-1.2, 4.7, 0.5)], rng)
    tufts(sc, [(3.4, 3.4, 0.4), (0.6, 4.6, 0.35), (4.5, -1.6, 0.35), (-3.2, 3.4, 0.4)], rng)
    r.words = ws + ["heros"]
    return r


def crystal():
    """La pierre céleste taillée : elle flotte au-dessus d'un socle (dessin à
    part, que le jeu fait monter et descendre)."""
    r = Ruin("pierre_celeste", 48, 76, (24, 38))
    sc = r.sc
    h, w = 1.0, 0.5
    top, low = (0, 0, h), (0, 0, -h)
    ring = [(w, 0, 0), (0, w, 0), (-w, 0, 0), (0, -w, 0)]
    G = COL["glace"]
    m = [(ring[1], ring[2], G[4], G[3]), (ring[0], ring[1], G[2], G[1])]
    # vue de face : quatre facettes, coupées par l'arête du milieu
    for a, b, up, down in m:
        sc.cv.poly([a, b, top], up)
        sc.cv.poly([a, b, low], down)
    q = [(0.12, 0.12)]
    for x, y in q:
        px, py = sc.p(x, y, 0.42)
        for d in range(5):
            sc.cv.put(round(px) - 4, round(py) + d, G[4])
    return r


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    only = ap.parse_args().only
    OUT.mkdir(parents=True, exist_ok=True)
    path = OUT / "ruines.json"
    meta = json.loads(path.read_text()) if path.exists() else {}
    jobs = {n: (lambda n=n, w=w, i=i: stele(n, w, 20 + i)) for i, (n, w) in enumerate(STELES.items())}
    jobs.update({"porte_du_ciel": arch, "maison_des_etoiles": dome, "grande_roue": machine,
                 "la_veilleuse": colossus,
                 "la_veilleuse_foret": lambda: colossus(True), "cadran_des_mille_ans": calendar, "pierre_celeste": crystal})
    for name, job in jobs.items():
        if only not in name:
            continue
        r = job()
        r.finish()
        r.save(meta)
        if hasattr(r, "veil"):
            Image.fromarray(r.veil, "RGBA").save(OUT / f"{name}_voile.png")
        print(name)
    # les signes seuls, en crème, une case de 13 × 13 chacun : pour un carnet de
    # déchiffrage ou une boîte de dialogue
    strip = np.zeros((signs.SIZE, signs.SIZE * len(signs.MEANING), 4), np.uint8)
    for i, name in enumerate(signs.MEANING):
        strip[:, i * signs.SIZE:(i + 1) * signs.SIZE][signs.SIGNS[name]] = COL["mur"][4]
    Image.fromarray(strip, "RGBA").save(OUT / "signes.png")
    meta["signes"] = signs.MEANING
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n")


if __name__ == "__main__":
    main()
