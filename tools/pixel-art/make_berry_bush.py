"""Buisson de baies (#103) : une nourriture sûre, près du Town Center.

    python3 tools/pixel-art/make_berry_bush.py

Écrit dans assets/shared/resources/ :
- berry_bush.png : le buisson chargé de baies rouges ;
- berry_bush_empty.png : le même, cueilli : sans baies, plus petit et plus sombre.

- ../units/villager_carry_berries.png (64 × 92) : le villageois qui rapporte
  des baies, un panier dans les mains. Il part du villageois qui porte l'or :
  le sac est effacé (comme dans make_food.py), puis le panier est dessiné.

Les deux buissons ont la même taille (64 × 52) et le même ancrage (le jeu les pose
avec ResourceNode.OFFSET_BERRY). Ce sont des premières versions, à retoucher
dans l'atelier (tools/pixel-editor) : relancer ce script écrase les
retouches.

ATTENTION (nouveau style) : ce script part des anciens dessins du villageois,
en grand. Depuis make_villager_v2.py et bake_villager_scale.py, ces dessins
sont réduits à leur taille d'affichage : relancer ce script tel quel donnerait
des personnages trop petits. Ne pas le relancer avant de le passer au nouveau
style.

NOUVEAU STYLE : la carrière, le rocher et le buisson sont maintenant dessinés
par make_resources_v2.py (plus grands, montrés à l'échelle 1) ; ce script les
écraserait par les anciens.
"""

import pathlib
import random

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
RES = ROOT / "assets/shared/resources"
UNITS = ROOT / "assets/shared/units"
WICKER = (150, 104, 52, 255)
WICKER_DARK = (96, 62, 30, 255)
WICKER_LIGHT = (196, 150, 86, 255)

W, H = 64, 52
# Couleurs reprises de l'arbre (make_tree_stages.py), pour rester dans la palette
LEAF_OUTLINE = (28, 42, 18, 255)
LEAF_DARK = (65, 96, 47, 255)
LEAF_MID = (95, 132, 70, 255)
LEAF_LIGHT = (134, 173, 94, 255)
TWIG = (82, 54, 32, 255)
BERRY = (176, 28, 48, 255)
BERRY_DARK = (110, 16, 36, 255)
BERRY_LIGHT = (240, 128, 136, 255)
SHADOW = (0, 0, 0, 94)

# Le buisson : des boules de feuillage, (centre x, centre y, rayon)
BLOBS = [(20, 32, 12), (32, 26, 14), (44, 32, 12), (27, 37, 10), (38, 37, 10)]


def inside(x, y, blobs):
    return any((x - cx) ** 2 + (y - cy) ** 2 <= r * r for cx, cy, r in blobs)


def bush(berries):
    rng = random.Random(103)
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = img.load()
    # ombre au sol, un ovale couché sous le buisson
    for y in range(H):
        for x in range(W):
            if ((x - 32) / 27) ** 2 + ((y - 44) / 7) ** 2 <= 1:
                px[x, y] = SHADOW
    blobs = BLOBS if berries else [(cx, cy + 1, r - 1) for cx, cy, r in BLOBS]
    leaf = [[False] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            if inside(x, y, blobs):
                leaf[y][x] = True
    for y in range(H):
        for x in range(W):
            if not leaf[y][x]:
                continue
            edge = any(not (0 <= x + dx < W and 0 <= y + dy < H) or not leaf[y + dy][x + dx]
                       for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge:
                px[x, y] = LEAF_OUTLINE
                continue
            # lumière en haut à gauche, ombre en bas à droite, un peu de grain
            k = (x - 32) * 0.4 + (y - 26) * 0.8 + rng.uniform(-5, 5) + (0 if berries else 7)
            px[x, y] = LEAF_LIGHT if k < -6 else (LEAF_MID if k < 6 else LEAF_DARK)
    if not berries:
        # quelques brindilles nues qui dépassent
        for x0, y0, dx in ((22, 22, -1), (40, 20, 1), (31, 15, 0)):
            for i in range(4):
                px[x0 + dx * i // 2, y0 - i] = TWIG
        return img
    # baies : grappes de 3 à 4 grains, avec un reflet
    spots = [(18, 28), (26, 22), (35, 19), (42, 26), (48, 31), (22, 37), (31, 33), (40, 38), (14, 33), (34, 27)]
    for bx, by in spots:
        for gx, gy in ((0, 0), (2, 1), (1, 2), (-1, 2))[: rng.randint(3, 4)]:
            x, y = bx + gx, by + gy
            px[x, y] = BERRY
            px[x + 1, y] = BERRY_DARK
            px[x, y + 1] = BERRY_DARK
        px[bx, by] = BERRY_LIGHT
    return img


def carry():
    """Le villageois qui porte l'or, le sac remplacé par un panier de baies."""
    gold = Image.open(UNITS / "villager_carry_gold.png").convert("RGBA")
    idle = Image.open(UNITS / "villager.png").convert("RGBA")
    out = gold.copy()
    po, pg, pi = out.load(), gold.load(), idle.load()
    for y in range(40, 66):
        for x in range(20, 44):
            if pg[x, y] != pi[x, y]:
                po[x, y] = pi[x, y]
    # le panier : tressé (rangs clairs et foncés), bord et anse foncés
    x0, x1, y0, y1 = 24, 39, 51, 60
    for y in range(y0, y1 + 1):
        inset = (y - y0) // 4  # il s'évase vers le haut
        for x in range(x0 + inset, x1 - inset + 1):
            edge = x in (x0 + inset, x1 - inset) or y in (y0, y1)
            po[x, y] = WICKER_DARK if edge else (WICKER_LIGHT if (x + y) % 3 == 0 else WICKER)
    for x in range(x0 + 2, x1 - 1):  # l'anse
        dy = round(5 * (1 - ((x - (x0 + x1) / 2) / ((x1 - x0) / 2 - 1)) ** 2))
        po[x, y0 - dy] = WICKER_DARK
    # les baies qui dépassent du bord
    for bx in range(x0 + 2, x1 - 1, 3):
        po[bx, y0 - 1] = BERRY
        po[bx + 1, y0 - 1] = BERRY_DARK
        po[bx, y0 - 2] = BERRY_LIGHT
    return out


def main():
    bush(True).save(RES / "berry_bush.png")
    bush(False).save(RES / "berry_bush_empty.png")
    carry().save(UNITS / "villager_carry_berries.png")
    print("berry_bush.png, berry_bush_empty.png, villager_carry_berries.png")


if __name__ == "__main__":
    main()
