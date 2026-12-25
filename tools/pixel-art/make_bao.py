"""Bao, le chiot d'Ewen (mode Histoire, demande du PO du 23/12), d'après sa
photo : un croisé labrador noir aux reflets bruns, oreilles tombantes,
poitrail blanc, bout des pattes et de la queue blancs, collier bleu.

    python3 -B tools/pixel-art/make_bao.py [--sheet planche.png]

Même rendu que les autres animaux (make_animals_v2.py) : un modèle en volumes
vu de trois quarts, à l'échelle 1. Cinq directions dessinées (e, se, s, ne,
n), le jeu retourne les trois autres.

Écrit dans assets/ (rangement : resources/dessins.cfg) bao_<activité>_<d>.png, images de 48 × 48,
point au sol en (24, 38) : stand (2, la queue bat), walk (4), sit (4, la queue
bat), sleep (2, il respire), bark (2, il jappe), growl (2, il grogne, le poil
hérissé), cower (2, tapi, il tremble).
Écrit aussi bao_baton.png, le bâton trop long qu'il porte au retour de
l'assaut, et assets/story/bao/far_bao.png, sa tête pour la vue de loin.
Relancer ce script écrase les retouches faites dans l'atelier.
"""

import art_paths
import math
import pathlib
import sys

from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import make_animals_v2 as ma  # noqa: E402  (le rendu, les pièces)

Part, rot_x, rot_y, rot_z, seg = ma.Part, ma.rot_x, ma.rot_y, ma.rot_z, ma.seg
SIZE, ANCHOR = (48, 48), (24.0, 38.0)
PAL = {
    # noir de labrador : prune très sombre, reflets bruns côté lumière
    "coat": [(36, 29, 46), (45, 37, 53), (59, 48, 61), (92, 73, 76)],
    "ear": [(30, 24, 40), (40, 32, 48), (60, 47, 58)],
    "muzzle": [(42, 34, 48), (58, 47, 59), (84, 69, 78)],
    "white": [(184, 176, 192), (222, 216, 222), (250, 247, 244)],
    "nose": [(26, 20, 34), (40, 31, 46)],
    "collar": [(24, 120, 152), (42, 164, 190), (108, 212, 222)],
    "tag": [(196, 160, 90), (244, 216, 140)],
    "tongue": [(212, 96, 112), (240, 136, 142)],
    "eye": [(128, 78, 50), (128, 78, 50)],
    "lid": [(28, 21, 36), (28, 21, 36)],
}


def head(at, pitch=0.0, turn=0.0, bark=False, asleep=False):
    """La tête, autour de la nuque : crâne rond, museau court, oreilles
    tombantes ; grosse, c'est un chiot."""
    parts = [
        Part((2.6, 0, 3.4), (5.0, 4.9, 4.7), "coat", "head"),
        Part((7.2, 0, 1.6), (3.6, 2.8, 2.4), "muzzle", "head"),
        Part((10.4, 0, 2.7), (1.2, 1.5, 1.1), "nose", "nose"),
        Part((1.6, 5.0, 2.2), (2.5, 1.2, 4.2), "ear", "ear", rot_y(-12) @ rot_x(-10)),
        Part((1.6, -5.0, 2.2), (2.5, 1.2, 4.2), "ear", "ear", rot_y(-12) @ rot_x(10)),
    ]
    for side in (1, -1):
        radii = (0.9, 1.0, 0.4) if asleep else (1.1, 1.2, 1.3)
        parts.append(Part((6.3, 2.7 * side, 4.4), radii, "lid" if asleep else "eye", "eye"))
    if bark:
        parts.append(Part((7.6, 0, -1.4), (2.6, 1.9, 1.2), "tongue", "tongue", rot_y(18)))
    rot = rot_z(turn) @ rot_y(pitch)
    return [Part(rot @ p.center + at, p.radii, p.mat, p.group, rot @ p.rot) for p in parts]


def collar(at, tilt):
    return [Part(at, (1.5, 5.0, 5.0), "collar", "collar", rot_y(tilt)),
            Part((at[0] + 3.6, 0, at[2] - 4.4), (1.1, 1.1, 1.3), "tag", "tag")]


def tail(root, end):
    tip = tuple(e + (e - r) * 0.3 for r, e in zip(root, end))
    return [seg(root, end, 1.4, "coat", "tail"), seg(end, tip, 1.2, "white", "tail")]


def upright(legs=(0, 0, 0, 0), wag=0.0, lift=0.0, bark=False, pitch=0.0):
    z = lift
    parts = [
        Part((-5.0, 0, 10.6 + z), (6.6, 4.4, 4.5), "coat", "body"),
        Part((2.6, 0, 11.0 + z), (6.0, 4.7, 5.1), "coat", "body"),
        Part((6.0, 0, 10.0 + z), (3.2, 3.2, 4.0), "white", "body"),
        seg((4.5, 0, 13.0 + z), (7.0, 0, 16.5 + z), 3.5, "coat", "neck"),
    ]
    parts += collar((5.8, 0, 13.6 + z), 50)
    parts += head((6.6, 0, 17.2 + z), pitch, bark=bark)
    parts += tail((-10.5, 0, 12.5 + z), (-15.0, wag, 17.5 + z))
    for (x, y), a in zip(((5.0, 2.7), (5.0, -2.7), (-7.6, 2.7), (-7.6, -2.7)), legs):
        r = math.radians(a)
        foot = (x + 7.6 * math.sin(r), y, 9.0 - 7.6 * math.cos(r) + z * 0.6)
        name = f"leg{x}{y}"
        parts.append(seg((x, y, 9.0 + z), foot, 1.9, "coat", name))
        parts.append(Part((foot[0] + 0.7, y, foot[2]), (2.3, 1.9, 1.5), "white", name))
    return parts


def seated(wag=0.0, turn=0.0):
    parts = [
        Part((-5.0, 0, 5.4), (5.8, 5.2, 5.2), "coat", "body"),
        seg((-3.5, 0, 6.5), (3.0, 0, 13.0), 4.5, "coat", "body"),
        Part((4.4, 0, 10.4), (2.9, 3.2, 4.3), "white", "body", rot_y(20)),
        seg((2.8, 0, 13.0), (4.6, 0, 17.0), 3.5, "coat", "neck"),
    ]
    parts += collar((3.9, 0, 14.2), 48)
    parts += head((4.2, 0, 17.8), 0.0, turn)
    parts += tail((-10.0, 0, 2.5), (-15.0, wag, 2.2))
    for y in (2.6, -2.6):
        parts.append(seg((4.0, y, 9.5), (5.8, y, 2.0), 1.8, "coat", f"fore{y}"))
        parts.append(Part((6.7, y, 1.4), (2.3, 1.9, 1.4), "white", f"fore{y}"))
        parts.append(Part((-3.0, y * 1.8, 4.2), (4.2, 2.0, 3.8), "coat", f"hind{y}"))
        parts.append(Part((1.4, y * 2.0, 1.3), (2.6, 1.7, 1.3), "white", f"hind{y}"))
    return parts


def growling(shake=0.0):
    """Campé sur ses pattes, la tête basse, les crocs dehors, l'échine
    hérissée et la queue raide."""
    parts = [
        Part((-5.0, 0, 11.0), (6.6, 4.4, 4.5), "coat", "body"),
        Part((2.6, 0, 9.8), (6.0, 4.9, 5.0), "coat", "body"),
        Part((6.0, 0, 8.4), (3.2, 3.2, 3.6), "white", "body"),
        seg((4.5, 0, 11.0), (8.0, 0, 12.6), 3.7, "coat", "neck"),
    ]
    parts += collar((6.8, 0, 11.6), 30)
    snout = head((8.0, shake, 12.0), 12.0)
    for y in (1.7, -1.7):                    # les crocs
        snout.append(Part((15.6, y + shake, 9.6), (0.9, 0.7, 1.2), "white", "teeth"))
    parts += snout
    for i in range(6):                       # le poil dressé, de la nuque à la croupe
        x = 3.0 - i * 2.4
        parts.append(seg((x, 0, 14.2), (x - 2.0, shake * 0.8, 18.4 + 0.8 * (i % 2)), 1.0, "coat", f"hair{i}"))
    parts += tail((-10.5, 0, 13.0), (-15.5, shake, 20.0))
    for (x, y), a in zip(((5.0, 3.2), (5.0, -3.2), (-7.6, 3.0), (-7.6, -3.0)), (16, 16, -12, -12)):
        r = math.radians(a)
        foot = (x + 7.6 * math.sin(r), y, 9.0 - 7.6 * math.cos(r))
        parts.append(seg((x, y, 9.0), foot, 1.9, "coat", f"leg{x}{y}"))
        parts.append(Part((foot[0] + 0.7, y, foot[2]), (2.3, 1.9, 1.5), "white", f"leg{x}{y}"))
    return parts


def cowering(shake=0.0):
    """Tapi au sol, les yeux grands ouverts."""
    parts = [p for p in lying() if p.group not in ("head", "ear", "eye", "nose", "tail")]
    parts += head((6.0, shake, 6.4), 8.0)
    return parts + tail((-11.0, 0, 2.0), (-7.0, 5.5, 1.4))


def lying(breath=0.0):
    parts = [
        Part((-5.0, 0, 4.6), (6.8, 5.2, 4.4 + breath), "coat", "body"),
        Part((2.0, 0, 4.8), (5.8, 4.8, 4.4 + breath), "coat", "body"),
        Part((6.0, 0, 3.6), (2.8, 3.4, 3.2), "white", "body"),
    ]
    parts += collar((6.0, 0, 6.2), 55)
    parts += head((7.0, 0, 4.6), 6.0, asleep=True)
    parts += tail((-11.0, 0, 2.0), (-13.5, -4.5, 1.6))
    for y in (3.4, -3.4):
        parts.append(seg((4.0, y, 2.4), (10.0, y, 1.6), 1.6, "coat", f"fore{y}"))
        parts.append(Part((12.0, y, 1.4), (2.2, 1.8, 1.4), "white", f"fore{y}"))
        parts.append(Part((-6.0, y * 1.5, 3.0), (4.0, 2.0, 2.8), "coat", f"hind{y}"))
        parts.append(Part((-2.0, y * 1.7, 1.3), (2.4, 1.6, 1.3), "white", f"hind{y}"))
    return parts


def walk(i):
    a = 30.0 * math.sin(i * math.pi / 2 + math.pi / 4)
    b = 30.0 * math.sin(i * math.pi / 2 + math.pi * 3 / 4)
    return upright((a, -a, -b, b), (2.5, -2.5)[i % 2], (0.0, 1.0)[i % 2], pitch=(2.0, -2.0)[i % 2])


ANIMS = {
    "stand": [upright(wag=w) for w in (3.0, -3.0)],
    "walk": [walk(i) for i in range(4)],
    "sit": [seated(w, t) for w, t in ((0.0, 0), (4.0, 0), (0.0, 0), (-4.0, 0))],
    "sleep": [lying(b) for b in (0.0, 0.7)],
    "bark": [upright(wag=3.0, pitch=6.0), upright(wag=-3.0, lift=1.5, bark=True, pitch=-14.0)],
    "growl": [growling(k) for k in (0.0, 0.7)],
    "cower": [cowering(k) for k in (0.0, 0.6)],
}


def strip(poses, yaw):
    sheet = Image.new("RGBA", (SIZE[0] * len(poses), SIZE[1]))
    for i, parts in enumerate(poses):
        sheet.paste(ma.render(parts, yaw, SIZE, ANCHOR, (11.0, 6.0), PAL), (i * SIZE[0], 0))
    return sheet


def far_head():
    """Le médaillon de la vue de loin : 28 × 38, centre en (14, 26)."""
    parts = head((-1.0, 0, 0)) + [seg((-3.0, 0, -4.0), (-1.0, 0, 1.0), 3.6, "coat", "neck")]
    parts += collar((-1.4, 0, -1.6), 30)
    return ma.render([p.scaled(1.15) for p in parts], -30.0, (28, 38), (12.0, 29.0), None, PAL)


def stick():
    """Un bâton trois fois trop long pour lui, deux feuilles au bout."""
    rows = ["............................gGg.........",
            ".oooooooooo...........oooooogGGgooooooo.",
            "oiiiiiiiiiioooooooooooiiiiiiiigiiiiiiiio",
            "ollllllllllliiiiiiiiiilllllllllllllllllo",
            ".ooooooooooollllllllloooooooooooooooooo.",
            "...........oooooooooo..................."]
    ink = {"o": (90, 58, 48), "i": (200, 149, 95), "l": (154, 106, 69), "g": (79, 154, 106), "G": (124, 195, 130)}
    im = Image.new("RGBA", (len(rows[0]), len(rows)))
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != ".":
                im.putpixel((x, y), ink[c] + (255,))
    return im


def main():
    stick().save(ma.UNITS / "bao_baton.png")
    rows = []
    for name, poses in ANIMS.items():
        for d, yaw in ma.BOAR_DIRS:
            im = strip(poses, yaw)
            im.save(ma.UNITS / f"bao_{name}_{d}.png")
            rows.append(im)
    far = far_head()
    far.save(art_paths.UI / "far_bao.png")
    if "--sheet" in sys.argv:
        out = Image.new("RGBA", (SIZE[0] * 18, SIZE[1] * 5 + 40), (122, 176, 92, 255))
        for i, im in enumerate(rows):
            col = (0, 2, 6, 10, 12, 14, 16)[i // 5]
            out.alpha_composite(im, (col * SIZE[0], i % 5 * SIZE[1]))
        ewen = Image.open(ma.UNITS / "ewen.png").convert("RGBA")
        out.alpha_composite(far, (4, SIZE[1] * 5))
        out.alpha_composite(ewen.crop((0, 40, 64, 92)).resize((49, 40), 0), (60, SIZE[1] * 5))
        out.resize((out.width * 3, out.height * 3), Image.NEAREST).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
