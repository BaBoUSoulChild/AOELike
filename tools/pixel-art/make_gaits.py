#!/usr/bin/env python3
"""Les démarches et l'entraînement des humains à pied (#299, #300).

    python3 -B tools/pixel-art/make_gaits.py [villager artisan scholar soldier archer witch ewen] [--sheet APERCU.png]

Le corps, les habits et les outils sont ceux de make_humans_v2.py. Ici, les
jambes et les bras ont un genou et un coude : chaque pose est une suite
d'angles, projetée dans les cinq vues dessinées (e, se, s, ne, n), la même
allure se lit donc pareil dans toutes les directions.

Le chevalier galope avec les mêmes effets : make_knight_v2.py --galop.

Trois allures de 8 images (GAITS), une même foulée deux fois, gauche puis droite :
- calme : le buste droit, l'outil au repos, le bras libre qui balance ;
- course : penché, les coudes pliés, un temps en l'air, un peu de poussière ;
- charge : très penché, l'arme brandie, des traits de vitesse.
L'entraînement (EXERCISES), quatre exercices de 8 images, les mains vides : pas
de côté bras levés, sauts en étoile, marche sur place, montées de genoux.

Écrit dans le dossier de chaque personnage (art_paths.py) :
<qui>_walk_<direction>.png (calme, 8 images de 64 × 92, 8 directions),
<qui>_carry_walk_<charge>.png (la même marche, chargé : 5 vues de haut en bas),
<qui>_run.png et <qui>_charge.png (5 vues de haut en bas, 8 images de 96 × 92),
<qui>_train.png (les 4 exercices de haut en bas, 8 images de 64 × 92).
"""
import math
import pathlib
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import make_humans_v2 as hm  # noqa: E402

FRAMES = 8
WIDE = 96
VIEWS = hm.CARRY_VIEWS
## La hauteur de la hanche et de l'épaule dans la grille, et la longueur des
## deux moitiés du bras (celle des jambes : LEG, un peu étirée quand il court).
HIP, SHOULDER, GROUND = 45.0, 30.0, 62.0
UPPER, FORE = 6.8, 6.2
SOLE = 2.6
LEG = {'calm': 7.6, 'run': 8.8, 'charge': 9.2, 'train': 8.6}

## Une foulée : la cuisse (degrés, vers l'avant), le genou plié, par image.
## `flight` : pixels en l'air ; `lean` : pixels d'avance à la tête ;
## `arm` : le bras (amplitude, vers l'avant) ; `elbow` : le coude plié.
GAITS = {
    'calm': {'thigh': [27, 17, 2, -13, -24, -10, 14, 28], 'knee': [4, 13, 5, 3, 12, 46, 50, 24],
             'flight': [0] * 8, 'lean': 0.5, 'arm': 32, 'elbow': 16},
    'run': {'thigh': [34, 8, -20, -46, -40, 4, 50, 64], 'knee': [16, 26, 12, 10, 62, 108, 100, 48],
            'flight': [0, 0, 0, 2, 0, 0, 0, 2], 'lean': 6.0, 'arm': 46, 'elbow': 88},
    'charge': {'thigh': [40, 12, -24, -58, -50, 2, 60, 74], 'knee': [18, 30, 12, 6, 58, 114, 108, 50],
               'flight': [0, 0, 1, 4, 0, 0, 1, 4], 'lean': 11.0, 'arm': 58, 'elbow': 80},
}


# ---------- le squelette, projeté dans la vue ----------
def direction(ahead, out, side):
    """Un membre qui pend, levé de `ahead` degrés vers l'avant et de `out`
    vers le dehors : (de côté, en avant, vers le bas)."""
    a, o = math.radians(ahead), math.radians(out)
    return side * math.sin(o), math.cos(o) * math.sin(a), math.cos(o) * math.cos(a)


def along(p, d, n):
    return tuple(a + b * n for a, b in zip(p, d))


def project(view, p, middle=19.5):
    """Un point du corps, sur la grille. `side` positif : la droite de
    l'écran, ou de profil le côté proche. Vu d'un peu haut, ce qui est devant
    descend quand il vient vers nous."""
    side, ahead, down = p
    if view == 'e':
        return 18.0 + ahead, down + side * 0.18
    turn, dip = {'se': (0.7, 0.22), 's': (0.0, 0.26), 'ne': (0.7, -0.22), 'n': (0.0, -0.26)}[view]
    return middle + side * (0.92 if turn else 1.0) + ahead * turn, down + ahead * dip


def limb(g, a, b, radius, colors):
    """Un segment arrondi, éclairé du haut à gauche : (clair, milieu, sombre)."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    n2 = dx * dx + dy * dy or 1.0
    r = math.ceil(radius) + 1
    for y in range(math.floor(min(a[1], b[1])) - r, math.ceil(max(a[1], b[1])) + r + 1):
        for x in range(math.floor(min(a[0], b[0])) - r, math.ceil(max(a[0], b[0])) + r + 1):
            t = max(0.0, min(1.0, ((x - a[0]) * dx + (y - a[1]) * dy) / n2))
            ex, ey = x - a[0] - dx * t, y - a[1] - dy * t
            if ex * ex + ey * ey <= radius * radius:
                k = (ex + ey) / (radius * 1.41)
                g.put(x, y, colors[0] if k < -0.45 else colors[2] if k > 0.5 else colors[1])


def leg_points(side, thigh, knee, out=0.0, half=LEG['train']):
    """La hanche, le genou, la cheville, le talon et la pointe du pied."""
    hip = (3.4 * side, 0.0, HIP)
    k = along(hip, direction(thigh, out, side), half)
    shin = thigh - knee
    a = along(k, direction(shin, out, side), half)
    # le pied suit le tibia quand la jambe est derrière, et se pose sur le talon devant
    tilt = math.radians(-shin * 0.75 if shin < -16 else -shin * 0.5 if shin > 16 and thigh > 20 else 0)
    toe = (a[0], a[1] + 4.6 * math.cos(tilt), a[2] + 1.0 + 4.6 * math.sin(tilt))
    heel = (a[0], a[1] - 0.8 * math.cos(tilt), a[2] + 1.0 - 0.8 * math.sin(tilt))
    return hip, k, a, heel, toe


def low_point(points):
    return max(points[3][2], points[4][2]) + SOLE


def draw_leg(g, view, points, drop, far):
    hip, k, a, heel, toe = (project(view, (p[0], p[1], p[2] + drop)) for p in points)
    # la robe suit les jambes
    cloth = ('gGG' if far else 'fgG') if hm.LOOK.get('robe') else 'qqQ' if far else 'ppP'
    limb(g, hip, k, 2.9, cloth)
    limb(g, k, a, 2.5, cloth)
    limb(g, heel, toe, 2.5, 'FFE' if far else 'ddD')


def arm_points(side, ahead, elbow, out=6.0, out_fore=None, stretch=1.0):
    s = (9.6 * side, 0.0, SHOULDER)
    e = along(s, direction(ahead, out, side), UPPER * stretch)
    return s, e, along(e, direction(ahead + elbow, out if out_fore is None else out_fore, side), FORE * stretch)


def draw_arm(g, view, points):
    s, e, h = (project(view, p) for p in points)
    if view == 'se':
        s, e, h = ((x + 0.6, y) for x, y in (s, e, h))
    limb(g, s, e, 2.5, 'fgG')
    limb(g, e, h, 2.2, 'fgG')
    limb(g, h, h, 1.6, 'tts')
    return h


def torso(view, tool_arm, cape_sway=0.0):
    """Le buste et la tête, sans le bras libre ; `tool_arm` : avec le bras droit
    au repos et son outil."""
    keep, hm.HOLDING = hm.HOLDING, tool_arm
    cape = hm.LOOK.get('cape') and cape_sway and view == 'e'
    look = hm.LOOK
    if cape:
        hm.LOOK = dict(look, cape=False)
    if tool_arm:
        up = hm.frame(view, 0)[1]
        if view != 'e':
            _free_side(up)
    else:
        up = hm._body(view)[1]
        if view != 'e':
            _free_side(up)
        # les pans de la cape, le camail et le tablier passent par-dessus
        hm.extras(up, {'e': 'profile', 'ne': 'back', 'n': 'back'}.get(view, 'front'), view)
    hm.LOOK = look
    hm.HOLDING = keep
    if cape:                                     # la cape se soulève derrière lui
        cloth = hm.G()
        hm._cape(cloth, 'profile', view)
        flown = hm.G()
        for x, y, c in cloth.cells():
            t = max(0, y - 27) / 23
            for k in (0, 1):
                flown.put(round(x - cape_sway * t ** 1.3) + k, round(y - abs(cape_sway) * 0.5 * t * t), c)
        flown.over(up)
        for x, y, c in cloth.cells():
            if y < 29:
                flown.put(x, y, c)
        return flown
    return up


def _free_side(up):
    """Enlève le bras gauche dessiné avec le buste."""
    for y in range(28, 43):
        for x in range(-2, 12):
            if up.get(x, y) in 'fgGtsSB':
                up.put(x, y, '.')
    for y in range(28, 40):
        up.put(12, y, 'G')


def lean(g, view, amount):
    if not amount:
        return g
    hm.GESTURE = (None, None, [amount], [0])
    out = hm._leaned(g, view, 0)
    hm.use_gesture(hm.LOOK['tool'])
    return out


def compose(low, behind, body, front, up_px, air=0, shadow=True):
    """Les couches, de l'arrière vers l'avant ; `up_px` : le buste remonté."""
    im = Image.new('RGBA', (hm.FRAME_W, hm.FRAME_H))
    if shadow:
        half = hm.SHADOW_HALF - min(3, air)
        ImageDraw.Draw(im).ellipse([hm.FRAME_W // 2 - half, hm.FEET_Y - 3, hm.FRAME_W // 2 + half, hm.FEET_Y + 2],
                                   fill=(70, 40, 70, 70))
    im.alpha_composite(hm.render((hm.G(), behind, -up_px), False))
    im.alpha_composite(hm.render((low, body, -up_px), False))
    im.alpha_composite(hm.render((hm.G(), front, -up_px), False))
    return im


# ---------- les trois allures ----------
def stride(gait, f):
    """Les deux jambes (gauche, droite) et la remontée du corps, en pixels."""
    g = GAITS[gait]
    legs = [leg_points(side, g['thigh'][(f + shift) % 8], g['knee'][(f + shift) % 8], half=LEG[gait])
            for side, shift in ((-1, 0), (1, 4))]
    drop = GROUND - max(low_point(p) for p in legs)
    px = round(-drop * hm.K) + g['flight'][f]
    return legs, px


def legs_layer(view, gait, f):
    legs, px = stride(gait, f)
    low = hm.G()
    order = [(-1, legs[0]), (1, legs[1])]
    if view in ('s', 'se'):                      # la jambe la plus avancée est devant
        order.sort(key=lambda o: o[1][2][1])
    elif view in ('n', 'ne'):
        order.sort(key=lambda o: -o[1][2][1])
    for i, (side, p) in enumerate(order):
        draw_leg(low, view, p, -px / hm.K, i == 0)
    return low, px


## L'arme brandie pendant la charge : la main (depuis l'épaule, sur la grille)
## et l'angle, de côté puis de face et de dos.
RAISED = {'axe': ((-5, -13), -122, (5, -14), -82), 'hammer': ((-5, -13), -122, (5, -14), -82),
          'sword': ((13, 3), -20, (6, -12), -74), 'staff': ((9, -1), -24, (6, -8), -78),
          'bow': ((16, 7), 32, (7, 5), 14), 'book': ((9, 4), 0, (4, 5), 0)}


def gait_image(view, gait, f):
    g = GAITS[gait]
    low, px = legs_layer(view, gait, f)
    behind, front = hm.G(), hm.G()
    swing = math.cos(f * math.pi / 4)            # la jambe gauche devant : +1
    side_view = view == 'e'
    away = view in ('n', 'ne')
    # le bras libre, à l'opposé de sa jambe
    ahead = -g['arm'] * swing + (8 if gait != 'calm' else 0)
    free = arm_points(-1, ahead, g['elbow'] + (abs(swing) * 6 if gait == 'calm' else 0))
    hand_ahead = free[2][1] > 0
    if side_view:
        layer = behind
    elif away:
        layer = behind if hand_ahead and gait != 'calm' else front
    else:
        layer = front if hand_ahead or gait == 'calm' else behind
    draw_arm(layer, view, free)
    tool = hm.LOOK['tool']
    if gait == 'calm':
        body = torso(view, True, 1.5 + swing)
        if side_view:                            # le bras de l'outil suit d'un rien
            body = hm.G()
            hm.torso_profile(body); hm.head_profile(body)
            hm.extras(body, 'profile', 'e')
            hm.arm_profile(body, round(swing))
    else:
        body = torso(view, False, 7 + 2.5 * math.sin(f * math.pi / 2) if gait == 'run' else 11 + 3 * math.sin(f * math.pi / 2))
        # le bras qui tient l'outil
        layer = behind if view in ('n', 'ne') else front
        if gait == 'run':
            mine = arm_points(1, g['arm'] * 0.55 * swing + 4, 82)
            hand = draw_arm(layer, view, mine)
            ang = {'e': -52, 'se': -60, 's': -72, 'ne': -62, 'n': -76}[view] + 9 * swing
            big = False
        else:
            shake = 1.2 * math.sin(f * math.pi / 2)
            shoulder = (18.5, 30.0) if side_view else (29.0, 30.0)
            at, a, at_front, a_front = RAISED[tool]
            turn = {'e': 1.0, 'se': 0.75, 'ne': 0.75}.get(view, 0.0)
            hand = tuple(shoulder[i] + at[i] * turn + at_front[i] * (1 - turn) for i in (0, 1))
            hand = (hand[0], hand[1] + shake)
            ang = a * turn + a_front * (1 - turn) + 3 * shake
            hm.arm(layer, shoulder, hand)
            big = tool in hm.SWING_LENGTH and tool != 'bow'
        if tool == 'bow':
            hm.bow(layer, hand, ang if gait == 'charge' else ang + (122 if view in ('e', 'se', 'ne') else 90), 0)
        elif tool == 'book':                     # il court, le livre serré contre lui
            hm.book(layer, round(hand[0]) - 4, round(hand[1]) - 6)
        else:
            hm.tool_swing(layer, hand, ang, False, big=big)
        for dy in range(-1, 2):                  # la main par-dessus le manche
            for dx in range(-1, 2):
                layer.put(round(hand[0] + dx), round(hand[1] + dy), 't' if dx + dy < 1 else 's')
    im = compose(low, lean(behind, view, g['lean']), lean(body, view, g['lean']), lean(front, view, g['lean']),
                 px, g['flight'][f])
    if gait != 'calm':
        out = Image.new('RGBA', im.size)
        dust(out, view, gait, f)
        if gait == 'charge':
            streaks(out, view, f)
        out.alpha_composite(im)
        return out
    return im


## Vers où il court, sur l'écran.
HEADING = {'e': (1.0, 0.0), 'se': (0.75, 0.5), 's': (0.0, 0.7), 'ne': (0.75, -0.5), 'n': (0.0, -0.7)}
## La poussière et les traits : assez colorés pour ne pas prendre la couleur du
## camp (team_color.gdshader ne teinte que les gris).
DUST = ('#e2c48c', '#f3dfae')


def dust(im, view, gait, f, behind=9):
    """Une petite bouffée derrière le pied qui pousse (à `behind` pixels) : elle
    grossit, puis se défait."""
    age = (f - 3) % 4
    size = {'run': (2, 2, 1, 0), 'charge': (3, 3, 2, 1)}[gait][age]
    if not size:
        return
    hx, hy = HEADING[view]
    side = -1 if (f - 3) % 8 < 4 else 1
    lateral = 0 if view == 'e' else 4 * side
    draw = ImageDraw.Draw(im)
    for k in range(1 + (gait == 'charge') + (age > 0)):
        back = behind + age * 4 + k * 4
        x = round(im.width / 2 - hx * back + lateral * (abs(hy) + 0.2) + (k % 2) * 2)
        y = round(hm.FEET_Y - 1 - hy * back * 0.6 - age - (k % 2) * 2)
        r = max(1, size - k)
        c = tuple(hm.hx(DUST[0])[:3]) + (235 - age * 45,)
        draw.ellipse([x - r, y - r, x + r, y + r - 1], fill=c)
        if r > 1:
            draw.rectangle([x - r + 1, y - r + 1, x, y - 1], fill=tuple(hm.hx(DUST[1])[:3]) + (235 - age * 45,))


def streaks(im, view, f, away=0):
    """Trois traits de vitesse derrière le buste, qui défilent."""
    hx, hy = HEADING[view]
    px = im.load()
    for k, (across, back, n) in enumerate(((-13, 15, 9), (1, 17, 12), (12, 14, 7))):
        go = (f * 2 + k * 3) % 8
        for d in range(n - go // 2):
            r = back + away + go + d
            if view in ('s', 'n'):
                x, y = im.width / 2 + across, 62 - (1 if hy > 0 else -1) * (r - 2)
            else:
                x, y = im.width / 2 - hx * r - (across * hy * 0.6), 62 + across - hy * r
            if 0 <= x < im.width and 0 <= y < im.height:
                px[int(x), int(y)] = tuple(hm.hx('#fff0c0' if d < 4 else '#ecd294')[:3]) + (225 - d * 12,)


# ---------- la marche avec une charge ----------
def carry_image(view, kind, f):
    low, px = legs_layer(view, 'calm', f)
    _low, up, _bob = hm.carry_walk_frame(kind)(view, f % 4)
    return compose(low, hm.G(), up, hm.G(), px)


# ---------- l'entraînement ----------
def _arms_up(k):
    """Les bras, du repos (0) aux mains jointes au-dessus de la tête (1). La
    tête est grosse : levés, ils s'étirent pour que les mains la dépassent."""
    return 8 + 140 * k, 10 + 200 * k, 1 + 1.7 * k * k


def star(legs, arms, air, sides=(1, 1)):
    """De face : `legs` l'écart de chaque jambe, `arms` la hauteur des bras."""
    pts = [leg_points(-1, 0, 6 if not air else 14, legs * sides[0]), leg_points(1, 0, 6 if not air else 14, legs * sides[1])]
    return 's', pts, [_arms_up(arms)] * 2, air


def exercise(name, f):
    """(vue, jambes, bras, pixels en l'air) d'une image d'un exercice."""
    if name == 'step':                           # un pas de côté, à droite puis à gauche
        k = [0.0, 0.55, 1.0, 0.6][f % 4]
        side = (0.12, 1.0) if f < 4 else (1.0, 0.12)
        return star(36 * k, k, 0, side)
    if name == 'jack':                           # le saut en étoile
        k = [0.0, 0.3, 0.75, 1.0, 1.0, 0.7, 0.3, 0.0][f]
        return star(40 * k, k, [0, 3, 4, 1, 0, 3, 3, 0][f])
    lift = [0.0, 0.55, 1.0, 0.55]                # le genou monte, à gauche puis à droite
    k = [lift[f % 4] if f < 4 else 0.0, lift[f % 4] if f >= 4 else 0.0]
    if name == 'march':
        legs = [leg_points(s, 92 * v, 94 * v) for s, v in zip((-1, 1), k)]
        air = 0
    else:                                        # genoux plus haut, sur la pointe des pieds
        legs = [leg_points(s, 100 * v, 104 * v) for s, v in zip((-1, 1), k)]
        air = [0, 2, 3, 1][f % 4]
    arms = [(-28 + 78 * k[1], 92), (-28 + 78 * k[0], 92)]
    return ('e' if name == 'march' else 'se'), legs, arms, air


EXERCISES = ('step', 'jack', 'march', 'knees')


def train_image(name, f):
    view, legs, arms, air = exercise(name, f)
    drop = GROUND - max(low_point(p) for p in legs)
    px = round(-drop * hm.K) + air
    low, behind, front = hm.G(), hm.G(), hm.G()
    order = sorted(zip((0, 1), legs), key=lambda o: 0 if view == 'e' else o[1][1][1])
    for i, (_, p) in enumerate(order):
        draw_leg(low, view, p, -px / hm.K, i == 0 and view != 's')
    keep, hm.HOLDING = hm.HOLDING, False
    body = torso(view, False)
    hm.HOLDING = keep
    for side, pose in zip((-1, 1), arms):
        if view == 's':
            draw_arm(front, view, arm_points(side, 0, 0, *pose))
        else:
            draw_arm(behind if view == 'e' and side < 0 else front, view, arm_points(side, pose[0], pose[1]))
    return compose(low, behind, body, front, px, air)


# ---------- les bandes et les planches ----------
def strip(draw, wide=False):
    """Une bande de 8 images ; `wide` : de 96 pixels de large."""
    old = hm.FRAME_W, hm.OX
    if wide:
        hm.FRAME_W, hm.OX = WIDE, hm.OX + (WIDE - hm.FRAME_W) // 2
    out = Image.new('RGBA', (hm.FRAME_W * FRAMES, hm.FRAME_H))
    for f in range(FRAMES):
        out.alpha_composite(draw(f), (hm.FRAME_W * f, 0))
    hm.FRAME_W, hm.OX = old
    return out


def stack(strips):
    out = Image.new('RGBA', (strips[0].width, sum(s.height for s in strips)))
    for i, s in enumerate(strips):
        out.alpha_composite(s, (0, s.height * i))
    return out


def make(who):
    """Toutes les démarches d'un personnage, et son entraînement."""
    hm.use(who)
    calm = {v: strip(lambda f: gait_image(v, 'calm', f)) for v in VIEWS}
    for v, st in calm.items():
        st.save(hm.OUT / f"{who}_walk_{v}.png")
    for v, m in (('se', 'sw'), ('e', 'w'), ('ne', 'nw')):
        hm.mirror(calm[v], FRAMES).save(hm.OUT / f"{who}_walk_{m}.png")
    run, charge = (stack([strip(lambda f: gait_image(v, g, f), True) for v in VIEWS]) for g in ('run', 'charge'))
    run.save(hm.OUT / f"{who}_run.png")
    charge.save(hm.OUT / f"{who}_charge.png")
    train = stack([strip(lambda f: train_image(e, f)) for e in EXERCISES])
    train.save(hm.OUT / f"{who}_train.png")
    for kind in hm.CARRIES:
        stack([strip(lambda f: carry_image(v, kind, f)) for v in VIEWS]).save(hm.OUT / f"{who}_carry_walk_{kind}.png")
    return stack(list(calm.values())), run, charge, train


def main():
    who = [a for a in sys.argv[1:] if a in hm.LOOKS] or list(hm.LOOKS)
    for w in who:
        sheets = make(w)
        if "--sheet" in sys.argv:
            out = Image.new('RGBA', (WIDE * FRAMES, sum(s.height for s in sheets)), (150, 200, 120, 255))
            y = 0
            for s in sheets:
                out.alpha_composite(s, (0, y))
                y += s.height
            path = sys.argv[sys.argv.index("--sheet") + 1].replace(".png", f"_{w}.png")
            out.resize((out.width * 2, out.height * 2), Image.NEAREST).save(path)


if __name__ == "__main__":
    main()
