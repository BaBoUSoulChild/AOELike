"""Étapes de coupe de l'arbre (#44), tirées de l'arbre dessiné (tree.png).

    python3 tools/pixel-art/make_tree_stages.py [--sheet APERCU.png]

Écrit dans assets/shared/resources/ :
- tree_notched.png : l'arbre entaillé (encoche claire dans le tronc, copeaux) ;
- tree_leaning.png : l'arbre penché depuis l'entaille, feuillage écorné,
  encoche plus profonde, feuilles et copeaux au sol ;
- tree_falling.png : le haut de l'arbre penché seul (sans ombre ni sol), que
  le jeu fait basculer au dernier coup de hache avant d'afficher la souche.

Tous gardent la taille et l'ancrage de tree.png (96 × 116) : le jeu les
affiche au même endroit. Ce sont des premières versions, à retoucher dans
l'atelier (tools/pixel-editor).
"""

import math
import pathlib
import random
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
RES = ROOT / "assets/shared/resources"

# Couleurs de l'arbre et de la souche
OUTLINE_WOOD = (46, 28, 16, 255)
BARK_DARK = (82, 54, 32, 255)
WOOD_MID = (168, 128, 74, 255)
WOOD_LIGHT = (208, 168, 104, 255)
WOOD_HIGHLIGHT = (232, 200, 144, 255)
CHIP = (74, 47, 28, 255)
CHIP_LIGHT = (128, 96, 46, 255)
LEAF_OUTLINE = (28, 42, 18, 255)
LEAVES = [(95, 132, 70, 255), (134, 173, 94, 255), (65, 96, 47, 255)]
SHADOW_ALPHA = 94

# Le tronc : colonnes 42 à 54. L'entaille s'ouvre à droite, côté où l'arbre
# tombera ; sa pointe est sur la ligne HINGE_Y.
TRUNK_RIGHT = 54
HINGE_Y = 81
## Pivot de la chute, dans le dessin (lu par le jeu : ResourceNode.FALL_HINGE).
HINGE = (50, HINGE_Y)
LEAN_DEG = 12.0


def is_leaf(c):
    return c[3] == 255 and c[1] > c[0] and c[1] > c[2]


def is_shadow(c):
    return 0 < c[3] < 255


def notch(img, depth):
    """Encoche en « > » couché, ouverte à droite : face du haut en biais,
    face du bas plate, bois clair à l'intérieur."""
    px = img.load()
    apex = TRUNK_RIGHT - depth
    half = max(2, depth // 2 + 1)
    for dy in range(-half, half + 1):
        y = HINGE_Y + dy
        # face du haut : en biais ; face du bas : plus plate
        k = abs(dy) / half
        left = apex + round(depth * (k if dy < 0 else k * k))
        for x in range(left, TRUNK_RIGHT + 1):
            if dy == -half or dy == half or x == left:
                px[x, y] = OUTLINE_WOOD
            elif dy < 0:
                px[x, y] = WOOD_HIGHLIGHT if x > left + 1 else WOOD_LIGHT
            else:
                px[x, y] = WOOD_MID if x == left + 1 else WOOD_LIGHT
    # le bord droit de l'entaille est ouvert : pas de contour au-delà du tronc
    for dy in range(-half + 1, half):
        px[TRUNK_RIGHT, HINGE_Y + dy] = WOOD_LIGHT if dy >= 0 else WOOD_HIGHLIGHT


def chips(img, spots):
    px = img.load()
    for x, y, light in spots:
        px[x, y] = CHIP_LIGHT if light else CHIP
        px[x + 1, y] = CHIP


def bite_canopy(img, rng):
    """Feuillage écorné : des bouchées dans le bord de la silhouette (jamais
    au milieu), puis le contour refait autour."""
    px = img.load()
    w, h = img.size
    leaves = [(x, y) for y in range(h) for x in range(w) if is_leaf(px[x, y])]
    cx = sum(p[0] for p in leaves) / len(leaves)
    cy = sum(p[1] for p in leaves) / len(leaves)
    # le bord, rangé par angle autour du centre du feuillage (sauf le bas,
    # où le tronc sort)
    border = []
    for x, y in leaves:
        if any(not (0 <= nx < w and 0 <= ny < h) or px[nx, ny][3] == 0
               for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))):
            a = math.degrees(math.atan2(y - cy, x - cx)) % 360
            if not 50 < a < 130:
                border.append((a, x, y))
    for target, r in ((195, 8), (235, 7), (275, 8), (315, 7), (350, 6), (20, 6), (160, 7)):
        a, bx, by = min(border, key=lambda b: min(abs(b[0] - target), 360 - abs(b[0] - target)))
        # centre de la bouchée un peu hors du feuillage : elle mord le bord
        d = math.hypot(bx - cx, by - cy)
        mx = bx + (bx - cx) / d * r * 0.4
        my = by + (by - cy) / d * r * 0.4
        for y in range(int(my) - r - 1, int(my) + r + 2):
            for x in range(int(mx) - r - 1, int(mx) + r + 2):
                if 0 <= x < w and 0 <= y < h and (x - mx) ** 2 + (y - my) ** 2 <= r * r + rng.random() * r:
                    if is_leaf(px[x, y]):
                        px[x, y] = (0, 0, 0, 0)
    # pixels isolés laissés par les bouchées : effacés
    for _ in range(2):
        for y in range(h):
            for x in range(w):
                if is_leaf(px[x, y]) and sum(
                        1 for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))
                        if 0 <= nx < w and 0 <= ny < h and is_leaf(px[nx, ny])) <= 1:
                    px[x, y] = (0, 0, 0, 0)
    # contour : une feuille au bord d'un vide devient contour
    edge = []
    for y in range(h):
        for x in range(w):
            if not is_leaf(px[x, y]) or px[x, y] == LEAF_OUTLINE:
                continue
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] == 0:
                    edge.append((x, y))
                    break
    for x, y in edge:
        px[x, y] = LEAF_OUTLINE


def lean(img):
    """Penche tout ce qui est au-dessus de l'entaille, vers la droite, ligne
    par ligne (pas de rotation : les pixels restent nets). L'ombre au sol ne
    bouge pas."""
    w, h = img.size
    src = img.copy()
    out = img.copy()
    spx, opx = src.load(), out.load()
    t = math.tan(math.radians(LEAN_DEG))
    for y in range(HINGE_Y):
        shift = round((HINGE_Y - y) * t)
        # on efface la ligne (sauf l'ombre), puis on la recopie décalée
        for x in range(w):
            if not is_shadow(spx[x, y]):
                opx[x, y] = (0, 0, 0, 0)
        for x in range(w):
            c = spx[x, y]
            if c[3] == 255 and 0 <= x + shift < w:
                opx[x + shift, y] = c
    return out


def fallen_leaves(img, rng):
    px = img.load()
    for _ in range(9):
        x = rng.randint(24, 76)
        y = rng.randint(90, 99)
        if px[x, y][3] < 255:
            px[x, y] = rng.choice(LEAVES)


def main():
    rng = random.Random(44)
    tree = Image.open(RES / "tree.png").convert("RGBA")

    notched = tree.copy()
    notch(notched, 4)
    chips(notched, [(60, 92, True), (64, 95, False), (57, 96, False)])
    notched.save(RES / "tree_notched.png")

    leaning = tree.copy()
    bite_canopy(leaning, rng)
    notch(leaning, 7)
    leaning = lean(leaning)
    chips(leaning, [(60, 92, True), (64, 95, False), (57, 96, False), (67, 91, True), (35, 95, False)])
    fallen_leaves(leaning, rng)
    leaning.save(RES / "tree_leaning.png")

    # le haut seul : au-dessus de la pointe de l'entaille, sans ombre
    falling = Image.new("RGBA", tree.size, (0, 0, 0, 0))
    lpx, fpx = leaning.load(), falling.load()
    for y in range(HINGE_Y):
        for x in range(tree.size[0]):
            if lpx[x, y][3] == 255:
                fpx[x, y] = lpx[x, y]
    falling.save(RES / "tree_falling.png")

    if "--sheet" in sys.argv:
        out = pathlib.Path(sys.argv[sys.argv.index("--sheet") + 1])
        stump = Image.open(RES / "tree_stump.png").convert("RGBA")
        frames = [tree, notched, leaning, falling, stump]
        sheet = Image.new("RGBA", (96 * len(frames), 116), (88, 138, 60, 255))
        for i, f in enumerate(frames):
            sheet.alpha_composite(f, (96 * i, 0))
        sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST).save(out)
    print("ok")


if __name__ == "__main__":
    main()
