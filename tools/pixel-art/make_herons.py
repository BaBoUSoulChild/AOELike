#!/usr/bin/env python3
"""Les gens du chapitre 2 du mode Histoire : Kevin et ses Hérons, et les
portraits de ceux qui parlent.

    python3 -B tools/pixel-art/make_herons.py [--sheet APERCU.png]

Le corps, la marche et le portrait sont ceux de make_humans_v2.py ; ce fichier
n'ajoute que des habits, des coiffures et des outils :
- kevin : blond presque blanc, coupe au bol, cape ardoise au héron, un harpon ;
- lancier : un Héron, casque de fer, une longue lance ;
- corentin : le vieux maître d'armes, cheveux et barbe gris, la bannière ;
- corentin_libre, corentin_seau : lui encore, sans sa bannière ;
- guide : on ne voit pas son visage, sous un capuchon prune.
Ce sont des figurants (scenes/entities/extra.gd) : ils marchent, rien de plus.

Écrit <qui>_walk_<direction>.png dans assets/ (rangement : resources/dessins.cfg) (bandes de 4 images,
cinq directions, les autres en miroir), et dans assets/ (idem)  :
portrait_<qui>.png (aussi pour Nolwenn, Tanguy, Soizic et le pêcheur),
far_<qui>.png (la tête vue de loin) et heron.png (le héron seul, blanc).
"""
import art_paths
import pathlib
import sys

from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import make_far_heads as fh  # noqa: E402
import make_humans_v2 as hm  # noqa: E402

UI = art_paths.UI
VIEWS = ('s', 'se', 'e', 'ne', 'n')

## Le héron de Port-Héron, debout sur une patte, tourné vers la droite.
HERON = [
    "......www...",
    ".....wwewyyy",
    ".....ww.....",
    ".....ww.....",
    "......ww....",
    "...wwwwww...",
    ".wwwvwwww...",
    "wwvvvwww....",
    "wvvwwww.....",
    "...wyy......",
    "....y.......",
    "....yy......",
    "....y.......",
    "...yy.......",
]
HERON_COLORS = {'w': '#fbf8ff', 'v': '#c2c6dc', 'e': '#2a2240', 'y': '#e8b060'}

## Les couleurs de Port-Héron : l'ardoise, de l'ombre à la lumière.
SLATE = {'5': '#39415c', '6': '#5d6886', '7': '#8894ae'}
hm.BASE_PAL.update({'I': '#fbf8ff'})


def heron():
    im = Image.new('RGBA', (len(HERON[0]), len(HERON)))
    for y, row in enumerate(HERON):
        for x, c in enumerate(row):
            if c != '.':
                im.putpixel((x, y), hm.hx(HERON_COLORS[c]))
    return im


# ---------- les outils ----------
def harpoon(g, x):
    for y in range(-4, 60):
        g.R(y, (x, "lL"))
    for y, (dx, st) in {-13: (0, "n"), -12: (0, "nm"), -11: (-1, "nnmM"), -10: (-1, "nnmM"), -9: (-2, "nnnmmM"),
                        -8: (-3, "nM_nm_mM"), -7: (-3, "M__nm__M"), -6: (0, "nm"), -5: (0, "nm"), -3: (-1, "OooW"),
                        -2: (-1, "OooW"), 0: (-1, "OooW")}.items():
        g.R(y, (x + dx, st))


def spear(g, x):
    for y in range(-14, 60):
        g.R(y, (x, "lL"))
    for y, (dx, st) in {-24: (0, "n"), -23: (0, "nm"), -22: (0, "nm"), -21: (-1, "nnmM"), -20: (-1, "nnmM"),
                        -19: (-1, "nnmM"), -18: (-1, "nnmM"), -17: (0, "nm"), -16: (-1, "MMMM"), -15: (0, "mM")}.items():
        g.R(y, (x + dx, st))


## La hampe de la bannière ; le tissu est posé après la réduction (dress).
def pole(g, x):
    for y in range(-34, 60):
        g.R(y, (x, "lL"))
    g.R(-36, (x, "yy")); g.R(-35, (x - 1, "yyyy"))


def nothing(_g, _x):
    pass


def pail(g, x):
    """Un seau plein, au bout du bras (quête 7)."""
    for y in range(36, 41):
        g.R(y, (x - 4 + (40 - y) // 2, "L"), (x + 5 - (40 - y) // 2, "L"))
    g.R(41, (x - 5, "LIIIIIIIIIIL"))
    for y in range(42, 53):
        k = (y - 42) // 5
        g.R(y, (x - 5 + k, "L" + ("M" if y in (44, 50) else "l") * (10 - 2 * k) + "L"))
    g.R(53, (x - 3, "LLLLLLLL"))


# ---------- les têtes et les habits ----------
def bowl(g, side, view):
    """La coupe au bol : un casque de cheveux, coupé droit tout autour."""
    for y in range(5, 12):                       # les épis du villageois s'en vont
        g.R(y, (4, "...."), (32, "...."))
    sh = 2 if view == 'se' else 0
    if side == 'front':
        for y in range(4, 12):
            g.R(y, (7, "hjjjkkkjjjjhhhhhhhhhhhhhHH"))
        g.R(12, (7, "hjjj" + "HHHHHHHHHHHHHHHHHH" + "hhHH"))
        for y in range(13, 19):
            g.R(y, (7, "hjj"), (30 - sh // 2, "hHH"))
        g.R(19, (7, "HHH"), (30 - sh // 2, "HHH"))
    elif side == 'back':
        for y in range(4, 18):
            g.R(y, (7, "hjjjkkkjjjjhhhhhhhhhhhhhHH"))
        g.R(18, (7, "HHHHHHHHHHHHHHHHHHHHHHHHHH"))
        for y in range(19, 24):
            g.R(y, (8, "." * 24))
            g.R(y, (13, "HSssssssssssSH" if y < 22 else "_HSssssssssSH"))
    else:
        for y in range(4, 13):
            g.R(y, (7, "hjjjkkkjjjhhhhhhhhhhhhH"))
        for y in (13, 14):
            g.R(y, (7, "hjjjjjhhhhhhhhhhHHHHHHH"))
        for y in range(15, 19):
            g.R(y, (7, "hjjjhhhhhhH"))
        g.R(19, (7, "HHHHHHHHHHH"))
        for y in range(20, 24):
            g.R(y, (7, "." * 7))


def kevin(g, side, view):
    hm._cape(g, side, view)
    bowl(g, side, view)
    if side == 'front':                          # les sourcils toujours froncés
        sh = 2 if view == 'se' else 0
        g.R(14, (12 + sh, "vv"), (24 + sh, "vv")); g.R(15, (14 + sh, "vv"), (22 + sh, "vv"))


def tabard(g, side, view):
    """Un petit héron blanc sur la poitrine : un losange, à cette taille."""
    sh = 2 if view == 'se' else 0
    if side == 'front':
        for y, (x, st) in {29: (19, "II"), 30: (18, "IIII"), 31: (17, "IIIIII"), 32: (17, "IIIIII"), 33: (18, "IIII"),
                           34: (19, "II")}.items():
            g.R(y, (x + sh, st))


def beard(g, side, view, long=True):
    sh = 2 if view == 'se' else 0
    if side == 'front':
        g.R(19, (10 + sh // 2, "hj"), (28, "hH"))
        g.R(20, (10 + sh // 2, "hjjkkkkjjjjjhhhhhhH"))
        g.R(21, (11 + sh // 2, "hjkkkjjjxxjjjhhhH"))
        g.R(22, (11 + sh // 2, "hjjkkkjjjjjjhhhhH"))
        g.R(23, (12 + sh // 2, "hjjkkjjjjjhhhhH"))
        if long:
            g.R(24, (13 + sh // 2, "hjjkjjjjhhhhH")); g.R(25, (14 + sh // 2, "hjjjjjhhhhH"))
            g.R(26, (15 + sh // 2, "hjjjhhhhH")); g.R(27, (17 + sh // 2, "hjhhH"))
    elif side == 'profile':
        g.R(19, (20, "hjjjj")); g.R(20, (20, "hjjjjjjhH")); g.R(21, (20, "hjjjjjhxH")); g.R(22, (20, "hjjjjjhhH"))
        g.R(23, (21, "hjjjjhhH"))
        if long:
            g.R(24, (22, "hjjjhH")); g.R(25, (22, "hjjhH")); g.R(26, (23, "hhH"))


def corentin(g, side, view):
    hm._cape(g, side, view)
    beard(g, side, view)


def cowl(g, side, view):
    """Le capuchon du guide, tiré bas : le haut du visage est dans l'ombre."""
    keep, hm.HOLDING = hm.HOLDING, None
    hm._cape(g, side, view)
    hm.HOLDING = keep
    sh = 2 if view == 'se' else 0
    for y in range(6, 11):
        g.R(y, (4, "....") if side != 'profile' else (4, "...."), (32, "...."))
    if side == 'front':
        for y in range(9, 24):
            k = 0 if y < 19 else y - 18
            g.R(y, (7 + k, "hjjh"), (29 - k + (1 if k else 0), "hhH"))
        for y in range(9, 19):
            g.R(y, (11 + sh, "Z" * (18 - sh)))
        g.R(8, (8, "hjjjj" + "HHHHHHHHHHHHHH" + "hhhH"))
        g.R(19, (12 + sh, "sssssssssssssss"[:15 - sh // 2]))
    elif side == 'profile':
        for y in range(9, 24):
            k = max(0, y - 17)
            g.R(y, (7 + k, "hjjjhhhhhhhhhh" + "H"))
        for y in range(9, 19):
            g.R(y, (22, "HZZZZZZ"))
        g.R(8, (8, "hjjjhhhhhhhhhhhhhhHH"))


def braid(g, side, view):
    """Nolwenn : le casque du soldat, une tresse rousse sur l'épaule."""
    for k, y in enumerate(range(18, 36)):
        g.R(y, (6 if k < 8 else 7, "9893" if False else ("oOi" if k % 4 < 2 else "WoO")))
    g.R(36, (7, "uuu")); g.R(37, (8, "oO"))


def bun(g, side, view):
    """Soizic : un chignon gris, des lunettes rondes."""
    for y, (x, st) in {-7: (17, "HHHHHH"), -6: (15, "HjjjhhhhHH"), -5: (14, "HjkkjjhhhhHH"), -4: (14, "HjkkjjhhhhhH"),
                       -3: (14, "HjjjjhhhhhhH"), -2: (14, "HjjjhhhhhhhH"), -1: (14, "HHHHHHHHHHHH")}.items():
        g.R(y, (x, st))
    for y in range(5, 11):
        g.R(y, (4, "...."), (32, "...."))
    for x in (12, 21):                           # les lunettes
        g.R(13, (x + 1, "yyyyy")); g.R(19, (x + 1, "yyyyy"))
        for y in range(14, 19):
            g.put(x, y, 'y'); g.put(x + 6, y, 'y')
    g.R(16, (19, "yy"))


def moustache(g, side, view):
    beard(g, side, view, long=False)


def cap(g, side, view):
    """Le pêcheur : un bonnet de laine rouge, une barbe de trois jours."""
    for y in range(5, 11):
        g.R(y, (4, "...."), (32, "...."))
    for y in range(-3, 9):
        w = [8, 12, 15, 17, 19, 20, 21, 22, 23, 24, 24, 24][y + 3]
        x0 = 20 - w // 2
        g.R(y, (x0, ''.join('U' if i < w * 0.3 else ('R' if i > w * 0.8 else 'u') for i in range(w))))
    g.R(9, (7, "Uuu" * 8 + "RR")); g.R(10, (7, "UuR" * 8 + "RR"))
    g.R(-5, (17, "iiiiii")); g.R(-4, (16, "iiiiOOOO"))


_SOLDIER = hm.LOOKS['soldier']['pal']
_ARTISAN = hm.LOOKS['artisan']['pal']
GREY = {'H': '#5a5668', 'h': '#8e8c9c', 'j': '#bcbac6', 'k': '#e4e2ea'}
TUNIC = {'G': '#4b4f66', 'g': '#8f97b4', 'f': '#bcc3d8'}
LOOKS = {
    'kevin': {'pal': dict(SLATE, G='#5d5a70', g='#d3cfc6', f='#f3efe4', H='#b0925e', h='#ecd9a0', j='#f8ecc4', k='#fffbea'),
              'tool': harpoon, 'extra': kevin},
    'lancier': {'pal': dict(TUNIC, H='#3a4256', h='#6c7690', j='#98a3ba', k='#c4cddd'),
                'tool': spear, 'helmet': True, 'extra': tabard},
    'corentin': {'pal': dict(SLATE, **GREY, **TUNIC), 'tool': pole, 'extra': corentin},
    'guide': {'pal': {'G': '#3c2742', 'g': '#5f3f66', 'f': '#7d5884', 'H': '#3c2742', 'h': '#6a4470', 'j': '#8a6290',
                      'k': '#a880ac', '5': '#3c2742', '6': '#6a4470', '7': '#8a6290', 'Z': '#38264a'},
              'tool': nothing, 'extra': cowl},
}
## Corentin sans sa bannière (quêtes 5 et suivantes), les mains vides ou un seau
## au bout du bras : la marche seule.
SPARE = {'corentin_libre': nothing, 'corentin_seau': pail}
## Ceux de la ville : dans le jeu, ils gardent l'habit de leur métier.
FACES = {
    'nolwenn': {'pal': _SOLDIER, 'tool': 'sword', 'helmet': True, 'extra': braid},
    'tanguy': {'pal': dict(_ARTISAN, H='#33232a', h='#5a3c36', j='#7d5848', k='#a07a5e'), 'tool': 'hammer', 'apron': True,
               'extra': moustache},
    'soizic': {'pal': dict(GREY, G='#5a3a5a', g='#96688e', f='#c096b4'), 'tool': 'axe', 'extra': bun},
    'pecheur': {'pal': {'G': '#33506a', 'g': '#5b86a4', 'f': '#92b8cc', 'H': '#4a3a3e', 'h': '#7a6660', 'j': '#9a867a', 'k': '#b8a498'},
                'tool': 'axe', 'extra': cap},
    'mineur': {'pal': {'H': '#5a2f26', 'h': '#8a4a34', 'j': '#ab6646', 'k': '#c98a5e'}, 'tool': 'axe', 'extra': moustache},
}


# ---------- les images ----------
def seated():
    """Corentin sur le sable (quête 4) : assis, une jambe raide devant lui, sans
    sa bannière. Le buste est celui de la marche, posé au sol ; une image."""
    look = LOOKS['corentin']
    hm.LOOKS['corentin'] = dict(look, tool=nothing)
    hm.use('corentin')
    body = hm.strip('s').crop((hm.FRAME_W, 0, hm.FRAME_W * 2, hm.FRAME_H))
    hm.LOOKS['corentin'] = look
    top = body.crop((0, 0, hm.FRAME_W, 74))
    im = Image.new('RGBA', (hm.FRAME_W, hm.FRAME_H))
    im.alpha_composite(top, (0, 9))
    ink = {'o': '#2c2a3c', 'b': '#5b5468', 'l': '#7d7688', 'w': '#e9e2d6', 'W': '#c5bcb2', 'k': '#3a3142'}
    legs = ["..oooooooooooo..............",
            ".obllllbbllbboooooo........",
            "obllbbbbbblwwwlbbbooooo....",
            "obbbbbbbbbbWwwWbbbbbkkko...",
            ".oobbbbbooobWwWbbbbbkkkko..",
            "...ooooo..ooooobbbbbkkkko..",
            "...............ooooookkko..",
            ".....................ooo..."]
    for y, row in enumerate(legs):
        for x, c in enumerate(row):
            if c != '.':
                im.putpixel((21 + x, 82 + y), hm.hx(ink[c]))
    return im


def dropped():
    """La bannière au héron dans la gueule de Bao : la hampe, et le tissu mouillé
    qui pend."""
    flag = cloth().rotate(-90, expand=True)
    im = Image.new('RGBA', (52, 28))
    for x in range(52):
        for y, c in enumerate(('#c8955f', '#9a6a45', '#5a3a30')):
            im.putpixel((x, y + 1), hm.hx(c))
    im.alpha_composite(flag, (24, 4))
    return im


def cloth():
    """Le tissu de la bannière portée, à la taille du jeu."""
    w, h = 22, 27
    im = Image.new('RGBA', (w, h))
    for x in range(w):
        low = h - 1 - (0 if (x // 4) % 2 else 2)
        for y in range(low + 1):
            edge = x in (0, w - 1) or y in (0, low)
            im.putpixel((x, y), hm.hx('#2c3350' if edge else '#8894ae' if x < 4 else '#4a5474' if x > w - 5 else '#5d6886'))
    im.alpha_composite(heron(), (5, 5))
    return im


def dress(who, strip, view):
    """La bannière de Corentin, accrochée à sa hampe image par image, et le
    héron dans le dos de Kevin."""
    flag = cloth()
    for f in range(4):
        bob = -1 if f in (1, 3) else 0
        if who == 'kevin' and view in ('n', 'ne'):
            strip.alpha_composite(heron(), (hm.FRAME_W * f + 26, 67 + bob))
        if who != 'corentin':
            continue
        x = hm._to_px(32 if view != 'e' else 20 + {0: 1, 1: 0, 2: -1, 3: 0}[f], -33)
        px, py = int(x[0]) + 2, int(x[1]) + bob + 1
        if view == 'e':                          # de profil, le tissu flotte derrière lui
            px -= flag.width + 1
        px = max(0, min(px, hm.FRAME_W - flag.width))
        strip.alpha_composite(flag, (hm.FRAME_W * f + px, max(0, py)))
    return strip


def walk(who, view):
    return dress(who, hm.strip(view), view)


def main():
    made = {}
    for who, look in {**LOOKS, **FACES}.items():
        hm.LOOKS[who] = look
        hm.use(who)
        hm.portrait().save(UI / f"portrait_{who}.png")
        if who in FACES:
            continue
        for v in VIEWS:
            made[who, v] = walk(who, v)
            made[who, v].save(hm.OUT / f"{who}_walk_{v}.png")
        fh.medal(fh.walker(who)).save(UI / f"far_{who}.png")
    for who, tool in SPARE.items():
        hm.LOOKS[who] = dict(LOOKS['corentin'], tool=tool)
        hm.use(who)
        for v in VIEWS:
            made[who, v] = hm.strip(v)
            made[who, v].save(hm.OUT / f"{who}_walk_{v}.png")
    heron().save(UI / "heron.png")
    seated().save(hm.OUT / "corentin_assis.png")
    dropped().save(hm.OUT / "bao_banniere.png")
    if "--sheet" in sys.argv:
        out = Image.new('RGBA', (64 * 4 * 5, 92 * (len(LOOKS) + len(SPARE)) + 70), (150, 190, 120, 255))
        for i, who in enumerate([*LOOKS, *SPARE]):
            for j, v in enumerate(VIEWS):
                out.alpha_composite(made[who, v], (256 * j, 92 * i))
        for i, who in enumerate([*LOOKS, *FACES]):
            out.alpha_composite(Image.open(UI / f"portrait_{who}.png"), (68 * i, 92 * len(made) // 5 + 3))
        for i, who in enumerate(LOOKS):
            out.alpha_composite(Image.open(UI / f"far_{who}.png"), (560 + 34 * i, 92 * len(made) // 5 + 16))
        out.alpha_composite(heron(), (720, 92 * len(made) // 5 + 20))
        out.save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
