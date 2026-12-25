"""Le chevalier au nouveau style (#47) : un soldat à cheval.

    python3 -B tools/pixel-art/make_knight_v2.py [--sheet APERCU.png]

Même méthode que les humains à pied (make_humans_v2.py, dont il reprend les
outils et le cavalier, habillé en soldat) : le dessin est fait en grand,
avec des grilles de lettres, puis ramené à sa taille d'affichage (× 0,7)
avant le contour coloré ; le jeu l'affiche à l'échelle 1.

Le cheval est bai, aux tons doux, sous un caparaçon de toile claire qui
prend la couleur du camp (comme la cotte du soldat). Cinq vues dessinées
(e, se, s, ne, n) : le jeu retourne les trois autres. Images de 96 × 100,
sabots à la ligne 97.

Écrit dans assets/ (rangement : resources/dessins.cfg) : knight.png (repos, de face),
knight_idle_<d>.png (une image : le repos, comme les autres humains),
knight_walk_<d>.png (4 images : le pas), knight_attack_<d>.png (6 images
de 128 × 100, le geste des humains à pied ; seules avec --coups),
knight_run.png et knight_charge.png (le galop, 5 vues de 8 images de 128 × 100 ;
seuls avec --galop), knight_wave.png (4 images de face : le coucou ; seul avec --wave), knight_death.png (de profil, le
cheval se couche sur le flanc) ; et assets/civilizations/bretons/units/knight/portrait_knight.png.
Relancer ce script écrase les retouches faites dans l'atelier.
"""

import art_paths
import math
import pathlib
import sys

from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import make_humans_v2 as hm  # noqa: E402

G = hm.G
ROOT = hm.ROOT
OUT = hm.OUT

hm.FRAME_W, hm.FRAME_H, hm.FEET_Y = 96, 100, 97
hm.OX = 12
hm.SHADOW_HALF = 28

# Le cheval : robe baie (a sombre … T clair), crins et queue, sabots.
hm.BASE_PAL.update({'a': '#5a3036', 'z': '#8f5440', 'J': '#bb7a52', 'T': '#e0a874',
                    'N': '#3a2430', 'V': '#5f3a3a', 'E': '#2f2028'})
hm.LOOKS['knight'] = dict(hm.LOOKS['soldier'])
DIRS = ['e', 'se', 's', 'ne', 'n']
CX = 36                     # milieu du cheval dans la grille
SWING_W = 128               # les images du coup d'épée, plus larges
GROUND = 63                 # ligne des sabots dans la grille
HORSE_K = 1.2               # le cheval est dessiné × 1,2 (2,4 m du sabot au casque)


class Big:
    """Une grille vue à travers un agrandissement autour des sabots : le
    cheval (et ce qui s'y attache) y est dessiné à HORSE_K, le cavalier non."""
    def __init__(self, g, k=HORSE_K):
        self.g, self.k = g, k

    def _map(self, x, y):
        return CX + (x - CX) * self.k, GROUND + (y - GROUND) * self.k

    def put(self, x, y, c):
        x0, y0 = self._map(x - 0.5, y - 0.5)
        x1, y1 = self._map(x + 0.5, y + 0.5)
        for yy in range(math.ceil(y0 - 0.5), max(math.ceil(y0 - 0.5) + 1, math.ceil(y1 - 0.5))):
            for xx in range(math.ceil(x0 - 0.5), max(math.ceil(x0 - 0.5) + 1, math.ceil(x1 - 0.5))):
                self.g.put(xx, yy, c)

    def get(self, x, y):
        mx, my = self._map(x, y)
        return self.g.get(round(mx), round(my))

    def y(self, y):
        """Où tombe, dans la vraie grille, la ligne y du cheval."""
        return round(GROUND + (y - GROUND) * self.k)


def _ellipse(g, cx, cy, rx, ry, ramp, light=(-0.6, -0.8)):
    """Un volume ovale ombré : lumière en haut à gauche, ombre en bas."""
    for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
        for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
            nx, ny = (x - cx) / rx, (y - cy) / ry
            d = nx * nx + ny * ny
            if d > 1:
                continue
            v = -(nx * light[0] + ny * light[1])
            if d > 0.8 and ny > 0.2:
                c = ramp[0]
            elif v < -0.25:
                c = ramp[1]
            elif v < 0.35:
                c = ramp[2]
            else:
                c = ramp[3]
            g.put(x, y, c)


def _leg(g, hip, phase, far, length=23, reach=7, up=3, air=0):
    """Une jambe de cheval : cuisse, canon, sabot ; `phase` balance le pied, de
    `reach` cases, levé de `up` quand il revient (et de `air` au galop)."""
    foot_dx = reach * math.sin(phase)
    lift = max(0.0, up * math.cos(phase)) + air
    # au galop, le genou monte quand le pied revient
    knee = (hip[0] + foot_dx * 0.4 + (3 * max(0.0, math.cos(phase)) if reach > 7 else 0), hip[1] + length * 0.5 - lift * 0.3)
    foot = (hip[0] + foot_dx, GROUND - 2 - lift)
    col = 'a' if far else 'z'
    hm._thick(g, hip, knee, 2, col)
    hm._thick(g, knee, foot, 1, col)
    if not far:
        hm._thick(g, (hip[0] - 1, hip[1]), (knee[0] - 1, knee[1]), 0, 'J')
    for dx in range(-2, 3):
        g.put(round(foot[0] + dx), round(foot[1] + 1), 'E')
        g.put(round(foot[0] + dx), round(foot[1] + 2), 'E')


def _caparison(g, x0, x1, y0, y1, sag=3):
    """Le caparaçon : toile claire (couleur du camp), coins arrondis, le bas
    qui retombe en arrondi, bordé d'un galon festonné."""
    mid, half = (x0 + x1) / 2, max(1, (x1 - x0) / 2)
    for x in range(x0, x1 + 1):
        u = (x - mid) / half
        bottom = round(y1 + sag * (1 - u * u))           # le bas en arc
        top = y0 + (1 if abs(u) > 0.9 else 0)             # coins arrondis
        for y in range(top, bottom + 1):
            if y >= bottom - 1:
                c = 'G' if (x - x0) % 4 != 3 or y == bottom - 1 else None
            elif y < y0 + 3:
                c = 'f'
            elif abs(u) > 0.88:
                c = 'G'
            else:
                c = 'g'
            if c:
                g.put(x, y, c)


## Le galop, 8 images : le corps du cheval, plus bas (+) ou en l'air (-).
GALLOP_BOB = [0, 1, 1, 0, -2, -4, -3, -1]


def _front_lifts(f):
    """Au galop, vu de face ou de dos : (corps, sabot gauche, sabot droit)."""
    bob = GALLOP_BOB[f]
    a, b = (max(0.0, math.sin((f - 1 - late) * math.pi / 4)) for late in (0, 0.9))
    return bob, round(9 * a) + max(0, -bob), round(9 * b) + max(0, -bob)


def horse_side(g, f, L=1.0, anim='walk'):
    """Le cheval de profil, tourné vers la droite (L < 1 : vu de trois quarts)."""
    bob = 1 if (anim == 'walk' and f in (1, 3)) else 0
    nod = 1 if (anim == 'idle' and f in (1, 2)) else 0
    swish = [0, 2, 3, 1][f] if anim == 'idle' else [0, 1, 0, -1][f % 4]
    ph = f * math.pi / 2 if anim == 'walk' else 0.0
    # jambes du côté loin d'abord : devant, derrière ; puis du côté proche
    phases, stretch = [ph + math.pi, ph, ph, ph + math.pi], {}
    if anim == 'gallop':
        # les deux jambes de devant, puis les deux de derrière, presque ensemble
        ph = f * math.pi / 4
        bob, nod, swish = GALLOP_BOB[f], [0, 1, 2, 2, 1, 0, 0, 0][f], [7, 9, 10, 9, 7, 6, 5, 6][f]
        phases = [ph + 0.7, ph + math.pi - 0.2, ph, ph + math.pi - 0.9]
        stretch = {'reach': 13 * L, 'up': 8, 'air': max(0, -bob)}
    _leg(g, (CX + 16 * L, 34 + bob), phases[0], True, **stretch)
    _leg(g, (CX - 16 * L, 34 + bob), phases[1], True, **stretch)
    # queue
    fly = 14 if anim == 'gallop' else 0                   # au galop, elle flotte derrière lui
    hm._thick(g, (CX - 26 * L, 24 + bob), (CX - 30 * L - swish, 46 - fly), 2, 'N')
    hm._thick(g, (CX - 27 * L, 26 + bob), (CX - 31 * L - swish, 42 - fly), 0, 'V')
    # corps
    _ellipse(g, CX, 28 + bob, 28 * L, 12, "azJT")
    # encolure et tête : la tête longue, penchée vers le bas, le bout du nez arrondi
    hx, hy = CX + 25 * L, 4 + bob + nod
    hm._thick(g, (CX + 17 * L, 24 + bob), (hx, hy + 7), 6, 'z')
    hm._thick(g, (CX + 15 * L, 21 + bob), (hx - 3, hy + 5), 2, 'J')
    for k in range(9):                                    # le chanfrein, du front au nez
        t = k / 8
        _ellipse(g, hx + 2 + 10 * L * t, hy + 4 + 9 * t, 5.5 - 1.5 * t, 4.5 - 1.0 * t, "azJT")
    _ellipse(g, hx + 1, hy + 6, 4, 4, "azJJ")            # la ganache
    nx, ny = round(hx + 12 * L), round(hy + 13)
    g.put(nx, ny, 'N'); g.put(nx + 1, ny - 1, 'a')       # naseau
    for dx in range(-2, 2):                               # la bouche
        g.put(nx - 1 + dx, ny + 2, 'a')
    g.put(round(hx + 3), round(hy + 2), 'e'); g.put(round(hx + 4), round(hy + 2), 'e')   # l'œil
    g.put(round(hx + 3), round(hy + 3), 'e')
    for ex in (0, 1):                                     # oreilles
        g.put(round(hx - 1 + ex), round(hy - 3), 'z'); g.put(round(hx - 1 + ex), round(hy - 2), 'z')
        g.put(round(hx - 1 + ex), round(hy - 4), 'a')
    for k in range(10):                                   # la crinière
        t = k / 9
        x = CX + 14 * L + (hx - 2 - CX - 14 * L) * t
        y = 19 + bob + (hy - 19 - bob) * t
        hm._thick(g, (x - 2, y), (x - 2, y + 2), 1, 'N')
    hm._thick(g, (hx, hy - 1), (hx + 2, hy + 1), 0, 'N')  # le toupet
    # jambes du côté proche
    _leg(g, (CX + 16 * L, 36 + bob), phases[2], False, **stretch)
    _leg(g, (CX - 16 * L, 36 + bob), phases[3], False, **stretch)
    _caparison(g, round(CX - 22 * L), round(CX + 16 * L), 20 + bob, 36 + bob)
    return bob


def horse_front(g, f, anim='walk'):
    """Le cheval de face : la tête en avant, le poitrail, les jambes avant."""
    bob = 1 if (anim == 'walk' and f in (1, 3)) else 0
    nod = 1 if (anim == 'idle' and f in (1, 2)) else 0
    lift = [0, 2, 0, 0][f] if anim == 'walk' else 0
    lift2 = [0, 0, 0, 2][f] if anim == 'walk' else 0
    if anim == 'gallop':
        bob, lift, lift2 = _front_lifts(f)
    _ellipse(g, CX, 28 + bob, 16, 14, "azJT")          # le poitrail et le corps derrière
    _caparison(g, CX - 16, CX + 16, 20 + bob, 38 + bob)
    for x, lf in ((CX - 8, lift), (CX + 8, lift2)):
        hm._thick(g, (x, 38 + bob), (x, GROUND - 2 - lf), 2, 'z')
        hm._thick(g, (x - 1, 38 + bob), (x - 1, GROUND - 4 - lf), 0, 'J')
        for dx in range(-2, 3):
            g.put(x + dx, GROUND - 1 - lf, 'E'); g.put(x + dx, GROUND - lf, 'E')
    hy = 22 + bob + nod
    hm._thick(g, (CX, hy - 2), (CX, hy + 12), 7, 'z')     # la tête, vue de face
    _ellipse(g, CX, hy + 2, 8, 8, "azJT")
    _ellipse(g, CX, hy + 13, 6, 4, "aazJ")
    for y in range(hy - 2, hy + 10):                       # la liste blanche du chanfrein
        g.put(CX, y, 'T'); g.put(CX - 1, y, 'T')
    g.put(CX - 3, hy + 14, 'N'); g.put(CX + 2, hy + 14, 'N')
    for x in (CX - 7, CX + 6):                             # les yeux, sur les côtés
        g.put(x, hy + 1, 'e'); g.put(x, hy + 2, 'e'); g.put(x + 1, hy + 1, 'e')
    for x in (CX - 6, CX + 5):                             # les oreilles
        for y in range(hy - 9, hy - 5):
            g.put(x, y, 'z'); g.put(x + 1, y, 'a' if y == hy - 9 else 'z')
    for y in range(hy - 6, hy - 1):                        # le toupet
        g.put(CX + 1, y, 'N'); g.put(CX - 2, y, 'N')
    return bob


def horse_back(g, f, anim='walk'):
    """Le cheval de dos : la croupe, la queue, les jambes arrière."""
    bob = 1 if (anim == 'walk' and f in (1, 3)) else 0
    swish = [0, 2, 3, 1][f] if anim == 'idle' else [0, 1, 0, -1][f % 4]
    lift = [0, 2, 0, 0][f] if anim == 'walk' else 0
    lift2 = [0, 0, 0, 2][f] if anim == 'walk' else 0
    if anim == 'gallop':
        bob, lift, lift2 = _front_lifts(f)
    for x, lf in ((CX - 9, lift), (CX + 9, lift2)):
        hm._thick(g, (x, 36 + bob), (x, GROUND - 2 - lf), 3, 'z')
        for dx in range(-2, 3):
            g.put(x + dx, GROUND - 1 - lf, 'E'); g.put(x + dx, GROUND - lf, 'E')
    _ellipse(g, CX, 28 + bob, 18, 14, "azJT")
    _caparison(g, CX - 18, CX + 18, 18 + bob, 34 + bob)
    hm._thick(g, (CX, 22 + bob), (CX + swish, 48), 3, 'N')
    hm._thick(g, (CX - 1, 24 + bob), (CX - 1 + swish, 44), 0, 'V')
    for x in (CX - 3, CX + 3):                             # les oreilles, au loin
        g.put(x, 6 + bob, 'z'); g.put(x, 5 + bob, 'a')
    return bob


def _rider(view):
    """Le cavalier (un soldat) : buste, tête, bras ; sans jambes."""
    hm.use('knight')
    up = G()
    if view == 'e':
        hm.torso_profile(up); hm.head_profile(up); hm.extras(up, 'profile', 'e')
        hm.arm_profile(up, 0)
    elif view in ('n', 'ne'):
        hm.torso_front(up, back=True); hm.hair_dome(up); hm.head_back(up)
        hm.tool_front(up); hm.extras(up, 'back', view)
    else:
        hm.torso_front(up, shift=2 if view == 'se' else 0); hm.tool_front(up)
        hm.hair_dome(up); hm.face_front(up, shift=2 if view == 'se' else 0)
        hm.extras(up, 'front', view)
    rider = G()
    for x, y, c in up.cells():
        if y <= 44:                                        # le bas du buste disparaît dans la selle
            rider.put(x, y, c)
    return rider


def _legs_rider(g, view, bob, dx):
    """Les jambes du cavalier de part et d'autre du cheval."""
    if view in ('s', 'n'):
        for x in (CX - 17, CX + 17):
            hm._thick(g, (x, 14 + bob), (x + (1 if x > CX else -1), 32 + bob), 2, 'p')
            hm._thick(g, (x, 32 + bob), (x, 36 + bob), 2, 'd')
    else:
        hm._thick(g, (CX + dx - 6, 16 + bob), (CX + dx + 2, 26 + bob), 3, 'p')
        hm._thick(g, (CX + dx + 2, 26 + bob), (CX + dx, 36 + bob), 2, 'p')
        hm._thick(g, (CX + dx, 36 + bob), (CX + dx + 4, 39 + bob), 2, 'd')


def knight_frame(view, f, anim='walk'):
    """Une image du chevalier (anim : idle, walk)."""
    g = G()
    h = Big(g)
    hm.use('knight')
    hf = f
    ha = 'walk' if anim == 'walk' else 'idle'
    if view in ('e', 'se', 'ne'):
        L = 1.0 if view == 'e' else 0.65
        bob = horse_side(h, hf, L, ha)
        dx = -4
    elif view == 's':
        bob = horse_front(h, hf, ha)
        dx = 0
    else:
        bob = horse_back(h, hf, ha)
        dx = 0
    # la selle
    for x in range(CX + dx - 9, CX + dx + 9):
        h.put(x, 16 + bob, 'B'); h.put(x, 17 + bob, 'b')
    rider = _rider(view)
    # le cavalier assis : sa taille (ligne 44 de sa grille) sur la selle
    ox = CX + dx - 20 + (0 if view != 'e' else 2)
    oy = h.y(16 + bob) - 44
    for x, y, c in rider.cells():
        g.put(x + ox, y + oy, c)
    _legs_rider(h, view, bob, dx)
    if view == 's':                    # la tête du cheval passe devant le cavalier
        horse_front(h, hf, ha)
    return G(), g, 0


def swing_image(view, f):
    """Une image du coup d'épée : le geste des humains à pied (hm.SWINGS), le
    buste du cavalier penché sur sa selle, l'épée et sa traînée."""
    base, top = G(), G()
    h = Big(base)
    hm.use('knight')
    side = view in ('e', 'se', 'ne')
    if side:
        bob = horse_side(h, 0, 1.0 if view == 'e' else 0.65, 'idle')
    else:
        bob = (horse_front if view == 's' else horse_back)(h, 0, 'idle')
    dx = -4 if side else 0
    for x in range(CX + dx - 9, CX + dx + 9):
        h.put(x, 16 + bob, 'B'); h.put(x, 17 + bob, 'b')
    _low, body, act, behind = hm.swing_layers(view, f, 'sword')
    ox = CX + dx - 20 + (2 if view == 'e' else 0)
    oy = h.y(16 + bob) - 44
    for x, y, c in body.cells():
        if y <= 44:
            top.put(x + ox, y + oy, c)
    _legs_rider(Big(top), view, bob, dx)
    if view == 's':
        horse_front(Big(top), 0, 'idle')
    arms = G()
    for x, y, c in act.cells():
        arms.put(x + ox, y + oy, c)
    size = (hm.FRAME_W, hm.FRAME_H)
    trail = Image.new('RGBA', size)
    hm.swing_trail(trail, view, f, 'sword', lambda x, y: (x + ox, y + oy))
    im = hm.render((G(), base, 0))
    riding = hm.render((G(), top, 0), shadow=False)
    sword = hm.render((G(), arms, 0), shadow=False)
    for layer in ((trail, sword, riding) if behind else (riding, trail, sword)):
        im.alpha_composite(layer)
    x, y = hm._lean(view, f, *hm.swing_pose(view, hm.SWING_AT[f], 'sword')[2])
    tip = hm._to_px(x + ox, y + oy)
    if f == 1:
        hm.glint(im, *tip)
    return im, tip


def make_swings():
    """knight_attack_<d>.png : 6 images de 128 × 100. Affiche où tombe le coup
    (Knight.IMPACT_POINTS)."""
    old = hm.FRAME_W, hm.OX
    hm.FRAME_W, hm.OX = SWING_W, hm.OX + (SWING_W - hm.FRAME_W) // 2
    points, strips = {}, []
    for d in DIRS:
        st = Image.new('RGBA', (SWING_W * hm.SWING_FRAMES, hm.FRAME_H))
        for f in range(hm.SWING_FRAMES):
            im, tip = swing_image(d, f)
            st.alpha_composite(im, (SWING_W * f, 0))
            if f == 3:
                points[d] = (round(tip[0] - SWING_W / 2), round(tip[1] - hm.FEET_Y))
        st.save(OUT / f"knight_attack_{d}.png")
        strips.append(st)
    hm.FRAME_W, hm.OX = old
    print('knight', points)
    return strips


## L'épée pointée vers l'ennemi pendant la charge : la main et l'angle, par vue.
POINTED = {'e': ((33, 31), -14), 'se': ((38, 27), -28), 's': ((35, 17), -76), 'ne': ((37, 25), -34), 'n': ((35, 17), -76)}


def gallop_image(view, gait, f):
    """Une image du galop : la course (l'épée au repos) ou la charge (l'épée
    pointée, le cavalier penché sur l'encolure, des traits de vitesse)."""
    import make_gaits as gaits
    base, top, arms = G(), G(), G()
    h = Big(base)
    hm.use('knight')
    side = view in ('e', 'se', 'ne')
    if side:
        bob = horse_side(h, f, 1.0 if view == 'e' else 0.65, 'gallop')
    else:
        bob = (horse_front if view == 's' else horse_back)(h, f, 'gallop')
    dx = -4 if side else 0
    for x in range(CX + dx - 9, CX + dx + 9):
        h.put(x, 16 + bob, 'B'); h.put(x, 17 + bob, 'b')
    act = G()
    if gait == 'charge':
        keep, hm.HOLDING = hm.HOLDING, False
        body = hm._body(view)[1]
        hm.HOLDING = keep
        hand, ang = POINTED[view]
        hand = (hand[0], hand[1] + math.sin(f * math.pi / 4))
        hm.arm(act, (19, 30) if view == 'e' else (28, 30), hand)
        hm.tool_swing(act, hand, ang, False, big=True)
        for ddy in range(-1, 2):
            for ddx in range(-1, 2):
                act.put(round(hand[0] + ddx), round(hand[1] + ddy), 't' if ddx + ddy < 1 else 's')
    else:
        body = _rider(view)
    lean = 8 if gait == 'charge' else 4
    body, act = gaits.lean(body, view, lean), gaits.lean(act, view, lean)
    ox = CX + dx - 20 + (2 if view == 'e' else 0)
    oy = h.y(16 + bob) - 44
    for x, y, c in body.cells():
        if y <= 44:
            top.put(x + ox, y + oy, c)
    _legs_rider(Big(top), view, bob, dx)
    if view == 's':
        horse_front(Big(top), f, 'gallop')
    for x, y, c in act.cells():
        arms.put(x + ox, y + oy, c)
    im = Image.new('RGBA', (hm.FRAME_W, hm.FRAME_H))
    gaits.dust(im, view, 'charge', f, behind=22 if side else 6)
    if gait == 'charge':
        gaits.streaks(im, view, f, away=14 if side else 4)
    im.alpha_composite(hm.render((G(), base, 0)))
    layers = [hm.render((G(), top, 0), shadow=False), hm.render((G(), arms, 0), shadow=False)]
    for layer in (reversed(layers) if view in ('n', 'ne') else layers):
        im.alpha_composite(layer)
    return im


def make_gallop():
    """knight_run.png et knight_charge.png : 5 vues de haut en bas, 8 images de
    128 × 100."""
    old = hm.FRAME_W, hm.OX
    hm.FRAME_W, hm.OX = SWING_W, hm.OX + (SWING_W - hm.FRAME_W) // 2
    sheets = []
    for gait in ('run', 'charge'):
        sheet = Image.new('RGBA', (SWING_W * 8, hm.FRAME_H * len(DIRS)))
        for i, d in enumerate(DIRS):
            for f in range(8):
                sheet.alpha_composite(gallop_image(d, gait, f), (SWING_W * f, hm.FRAME_H * i))
        sheet.save(OUT / f"knight_{gait}.png")
        sheets.append(sheet)
    hm.FRAME_W, hm.OX = old
    return sheets


def wave_frame(f):
    """Le coucou, de face : l'épée au fourreau, le bras levé et la main qui va
    et vient (hm.wave_frame) ; le cheval ne fait que hocher la tête, d'un
    pixel, et le cavalier ne bouge pas sur sa selle."""
    g = G()
    h = Big(g)
    hm.use('knight')
    horse_front(h, f, 'idle')
    for x in range(CX - 9, CX + 9):
        h.put(x, 16, 'B'); h.put(x, 17, 'b')
    _low, up, _bob = hm.wave_frame('s', f)
    ox, oy = CX - 20, h.y(16) - 44
    for x, y, c in up.cells():
        if y <= 44:
            g.put(x + ox, y + oy, c)
    _legs_rider(h, 's', 0, 0)
    horse_front(h, f, 'idle')
    return G(), g, 0


def make_wave():
    """knight_wave.png : 4 images de 96 × 100, de face."""
    out = Image.new('RGBA', (96 * 4, 100))
    for f in range(4):
        out.alpha_composite(hm.render(wave_frame(f)), (96 * f, 0))
    out.save(OUT / "knight_wave.png")
    return out


def death_frame(f):
    """Le cheval s'affaisse : les jambes se plient sous lui, le corps descend
    et penche vers l'avant ; le cavalier glisse avec lui."""
    _, g, _ = knight_frame('e', 0, 'idle')
    drop = [2, 9, 16, 20][f]                 # de combien le corps descend
    ang = math.radians([-6, 4, 10, 14][f])   # cabré, puis penché vers l'avant
    knees = round(GROUND - (GROUND - 40) * HORSE_K)   # au-dessus : le corps ; dessous : les jambes
    span = GROUND - knees
    out = G()
    pivot = (CX, GROUND)
    for x, y, c in g.cells():
        if y <= knees:
            ny = y + drop
        else:                                # les jambes, tassées
            ny = knees + drop + (y - knees) * (span - drop) / span
        dx, dy = x - pivot[0], ny - pivot[1]
        rx = pivot[0] + dx * math.cos(ang) - dy * math.sin(ang)
        ry = pivot[1] + dx * math.sin(ang) + dy * math.cos(ang)
        for ox, oy in ((0, 0), (0, 1)):      # pas de trous quand les jambes se tassent
            if out.get(round(rx) + ox, round(ry) + oy) == '.' or (ox, oy) == (0, 0):
                out.put(round(rx) + ox, min(GROUND, round(ry) + oy), c)
    return G(), out, 0


def strip(view, anim):
    out = Image.new('RGBA', (96 * 4, 100))
    for f in range(4):
        out.alpha_composite(hm.render(knight_frame(view, f, anim)), (96 * f, 0))
    return out


def main():
    hm.use('knight')
    sheet = []
    if "--coups" in sys.argv:
        make_swings()
        return
    if "--wave" in sys.argv:
        make_wave()
        return
    if "--galop" in sys.argv:
        make_gallop()
        return
    for anim in ('idle', 'walk'):
        for d in DIRS:
            st = strip(d, anim)
            if anim == 'idle':                 # le jeu n'anime pas le repos
                st.crop((0, 0, 96, 100)).save(OUT / f"knight_{anim}_{d}.png")
            else:
                st.save(OUT / f"knight_{anim}_{d}.png")
            sheet.append(st)
    make_swings()
    make_gallop()
    sheet.append(make_wave())
    hm.render(knight_frame('s', 0, 'idle')).save(OUT / "knight.png")
    death = Image.new('RGBA', (96 * 4, 100))
    for f in range(4):
        death.alpha_composite(hm.render(death_frame(f)), (96 * f, 0))
    death.save(OUT / "knight_death.png")
    sheet.append(death)
    # le portrait : le cavalier, comme le soldat
    hm.FRAME_W, hm.FRAME_H, hm.FEET_Y = 64, 92, 89
    hm.use('knight')
    hm.portrait().save(art_paths.UI / "portrait_knight.png")
    if "--sheet" in sys.argv:
        out = Image.new('RGBA', (384, 100 * len(sheet)), (246, 220, 170, 255))
        for i, st in enumerate(sheet):
            out.alpha_composite(st, (0, 100 * i))
        out.resize((out.width * 2, out.height * 2), Image.NEAREST).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
