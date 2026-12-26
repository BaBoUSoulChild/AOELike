#!/usr/bin/env python3
"""Le marchand de passage, son âne bâté, et la pièce du trésor (#87).

    python3 -B tools/pixel-art/make_merchant.py [--sheet APERCU.png]

Le marchand a le corps et la marche de make_humans_v2.py, avec un grand
chapeau de feutre, une cape de voyage safran et un bâton. L'âne est le cheval
de make_knight_v2.py, plus petit, gris, aux longues oreilles, un ballot de
chaque côté. Ce sont des figurants (scenes/entities/extra.gd) : ils marchent,
rien de plus. Cinq vues, les autres en miroir ; 4 images par bande.

Écrit marchand_walk_<d>.png (64 × 92), ane_walk_<d>.png (96 × 100, sabots à la
ligne 97), portrait_marchand.png, far_marchand.png, far_ane.png et
icon_coin.png (le
dossier de chacun : resources/dessins.cfg).
"""
import art_paths
import pathlib
import sys

from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import make_far_heads as fh  # noqa: E402
import make_humans_v2 as hm  # noqa: E402

UNITS, UI = art_paths.UNITS, art_paths.UI
VIEWS = ('s', 'se', 'e', 'ne', 'n')
WALKER = (hm.FRAME_W, hm.FRAME_H, hm.FEET_Y, hm.OX, hm.SHADOW_HALF)


# ---------- le marchand ----------
def staff(g, x):
    """Un bâton de marche, plus haut que lui, une gourde au bout."""
    if x < 28:                                             # de profil : devant lui, pas devant son visage
        x += 11
    for y in range(-6, 60):
        g.R(y, (x, "lL"))
    g.R(-8, (x, "ll")); g.R(-7, (x - 1, "lllL"))
    for y, st in {2: "OO", 3: "ooO", 4: "WooO", 5: "WooO", 6: "ooO", 7: "OO"}.items():
        g.R(y, (x + 2, st))


def hat(g, side, view):
    """La cape de voyage, puis le chapeau de feutre à large bord et sa plume."""
    hm._cape(g, side, view)
    for y in range(4, 11):
        g.R(y, (4, "...."), (32, "...."))
    crown = {-6: (15, 10), -5: (13, 14), -4: (12, 16), -3: (11, 18), -2: (11, 18), -1: (10, 20), 0: (10, 20),
             1: (10, 20), 2: (10, 20), 3: (9, 22)}
    for y, (x, w) in crown.items():
        g.R(y, (x, ''.join('Y' if i < w * 0.28 else 'Q' if i > w * 0.74 else 'P' for i in range(w))))
    for y in (4, 5):                                       # le ruban
        g.R(y, (9, "UUUuuuuuuuuuuuuuRRRRRR"))
    for y, (x, w) in {6: (4, 32), 7: (2, 36), 8: (2, 36), 9: (4, 32)}.items():
        g.R(y, (x, ''.join(('Y' if i < w * 0.3 else 'P') if y < 8 else 'Q' for i in range(w))))
    if side != 'back':                                     # la plume blanche
        for y, (x, st) in {-9: (30, "II"), -8: (29, "III"), -7: (28, "III"), -6: (27, "IIv"), -5: (27, "IIv"),
                           -4: (28, "Iv"), -3: (28, "Iv"), -2: (28, "Iv")}.items():
            g.R(y, (x, st))


hm.BASE_PAL.update({'I': '#fbf8ff', 'Q': '#5c3b46', 'P': '#8a5a5c', 'Y': '#b5827a'})
LOOK = {'pal': {'G': '#3f5a58', 'g': '#6f9a90', 'f': '#a4c8b8', '5': '#a8642e', '6': '#dd9a3e', '7': '#f6c76a',
                'H': '#33232a', 'h': '#5a3c36', 'j': '#7d5848', 'k': '#a07a5e'},
        'tool': staff, 'extra': hat}


def merchant():
    hm.LOOKS['marchand'] = LOOK
    hm.use('marchand')
    hm.portrait().save(UI / "portrait_marchand.png")
    made = {v: hm.strip(v) for v in VIEWS}
    for v, im in made.items():
        im.save(UNITS / f"marchand_walk_{v}.png")
    fh.medal(fh.walker('marchand')).save(UI / "far_marchand.png")
    return made


# ---------- l'âne ----------
DONKEY = {'a': '#4c4658', 'z': '#7d778a', 'J': '#a5a0ae', 'T': '#cfcad2', 'N': '#3a3444', 'V': '#5c5668', 'E': '#2f2a38'}
K = 0.92                       # plus petit que le cheval (1,2)


def _pack(kn, g, x0, x1, y0):
    """Un ballot : toile écrue bombée, deux sangles, un pli d'ombre dessous."""
    w = x1 - x0
    for y in range(y0, y0 + 17):
        t = (y - y0) / 16
        k = 2 if t < 0.1 or t > 0.93 else 1 if t < 0.2 or t > 0.85 else 0
        for x in range(x0 + k, x1 + 1 - k):
            u = (x - x0) / max(1, w)
            c = 'W' if t > 0.75 or u > 0.85 else 'i' if u < 0.3 and t < 0.5 else 'o'
            if abs(u - 0.25) < 0.05 or abs(u - 0.72) < 0.05:
                c = 'L'
            g.put(x, y, c)


def _ears(kn, g, x, y, spread):
    for s in (-1, 1):
        for i in range(10):
            w = 1 if i in (0, 9) else 2
            for dx in range(w):
                g.put(round(x + s * (spread + i * 0.25) + dx), round(y - i), 'J' if dx == 0 and i < 8 else 'z' if i < 8 else 'a')


def donkey_frame(kn, view, f):
    g = hm.G()
    h = kn.Big(g, K)
    cx = kn.CX
    keep = kn._caparison
    kn._caparison = lambda *_a, **_k: None
    if view in ('e', 'se', 'ne'):
        L = 1.0 if view == 'e' else 0.65
        bob = kn.horse_side(h, f, L)
        hx, hy = cx + 25 * L, 4 + bob
        _ears(kn, h, hx, hy - 1, 1)
        x0, x1 = round(cx - 17 * L), round(cx + 11 * L)
        for y in range(13, 20):                            # la bosse du chargement, roulée au-dessus
            k = max(0, 16 - y)
            for x in range(x0 + 3 + k, x1 - 2 - k):
                h.put(x, y + bob, 'u' if (x // 4) % 2 else 'i')
        _pack(kn, h, x0, x1, 19 + bob)
    elif view == 's':
        bob = kn.horse_front(h, f)
        for x in (cx - 24, cx + 14):
            _pack(kn, h, x, x + 10, 18 + bob)
        kn.horse_front(h, f)
        _ears(kn, h, cx, 16 + bob, 5)
    else:
        bob = kn.horse_back(h, f)
        _ears(kn, h, cx, 6 + bob, 3)
        for x in (cx - 25, cx + 15):
            _pack(kn, h, x, x + 10, 18 + bob)
        for x in range(cx - 14, cx + 15):
            for y in range(10, 16):
                h.put(x, y + bob, 'u' if (x // 4) % 2 else 'i')
    kn._caparison = keep
    return hm.G(), g, 0


def donkey():
    import make_knight_v2 as kn                            # change la taille des images de hm
    hm.LOOKS['ane'] = {'pal': DONKEY, 'tool': 'axe'}
    hm.use('ane')
    hm.SHADOW_HALF = 22
    made = {}
    for v in VIEWS:
        out = Image.new('RGBA', (hm.FRAME_W * 4, hm.FRAME_H))
        for f in range(4):
            out.alpha_composite(hm.render(donkey_frame(kn, v, f)), (hm.FRAME_W * f, 0))
        out.save(UNITS / f"ane_walk_{v}.png")
        made[v] = out
    front = made['s'].crop((0, 0, hm.FRAME_W, 78))
    fh.medal(fh._bust(front, 40, 78)).save(UI / "far_ane.png")
    return made


# ---------- la pièce ----------
def coin():
    """Une pièce du trésor, 64 × 64 comme les autres icônes : un disque d'or
    cuivré au liseré clair, frappé d'une étoile, une seconde pièce derrière. Plus
    orangée que les pépites (icon_gold.png), pour ne pas s'y tromper (retour du PO
    du 26/12 : bleue, elle ressemblait au métal céleste)."""
    small = Image.new('RGBA', (32, 32))
    tones = [hm.hx(c) for c in ('#7a3b1c', '#c8742c', '#ee9f3a', '#ffd27a', '#fff3cf')]

    def disc(cx, cy, r, star):
        for y in range(32):
            for x in range(32):
                d = ((x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2) ** 0.5
                if d > r:
                    continue
                lit = -(x + 0.5 - cx) - (y + 0.5 - cy)
                c = 0 if d > r - 1.2 else (3 if lit > 0 else 1) if d > r - 3 else 2
                small.putpixel((x, y), tones[c])
        if star:
            for dy, half in {-5: 0, -4: 0, -3: 1, -2: 1, -1: 4, 0: 5, 1: 3, 2: 2, 3: 3, 4: 3}.items():
                for dx in range(-half, half + 1):
                    if dy >= 3 and abs(dx) < 2:
                        continue
                    small.putpixel((round(cx) + dx, round(cy) + dy), tones[4])
    disc(20, 12, 9.5, False)
    disc(13, 18, 12, True)
    im = small.resize((64, 64), Image.NEAREST)
    im.save(UI / "icon_coin.png")
    return im


def main():
    men = merchant()
    icon = coin()
    beasts = donkey()
    if "--sheet" in sys.argv:
        out = Image.new('RGBA', (384 * 5, 280), (150, 190, 120, 255))
        for j, v in enumerate(VIEWS):
            out.alpha_composite(men[v], (384 * j, 0))
            out.alpha_composite(beasts[v], (384 * j, 95))
        for i, im in enumerate([Image.open(UI / "portrait_marchand.png"), Image.open(UI / "far_marchand.png"), icon,
                                Image.open(UI / "icon_metal.png")]):
            out.alpha_composite(im.convert('RGBA'), (80 * i, 205))
        out.resize((out.width, out.height), Image.NEAREST).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
