"""Dessins des petits (#69), tirés des dessins des adultes.

Décision du PO (question 18, 16 décembre) :
- le marcassin est roux clair, rayé de beige, comme les vrais ;
- le faon est tacheté de blanc ;
- le lapereau garde la robe du lapin, un peu plus claire.

Chaque dessin d'adulte (mêmes bandes d'images, mêmes directions) donne celui
du petit : les couleurs du pelage sont remplacées, le contour et l'ombre au
sol restent. Le jeu les affiche plus petits, et les fait grandir jusqu'à la
taille adulte (Animal.growth).

    python3 -B tools/pixel-art/make_young.py

Sorties dans assets/ (rangement : resources/dessins.cfg) : boarlet_<activité>_<direction>.png,
fawn_<activité>.png, kit_<activité>.png. Ébauches à retoucher dans l'atelier.

REMPLACÉ par make_animals_v2.py (nouveau style), qui dessine aussi les
petits ; gardé pour mémoire. Ne pas le relancer.
"""

import art_paths
import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
UNITS = art_paths.UNITS

BOAR_ACTIVITIES = ["idle", "walk", "attack", "hurt", "death"]
BOAR_DIRS = ["e", "se", "s", "ne", "n"]
BOAR_FRAME_W = 64
SMALL_ACTIVITIES = ["idle", "walk", "death"]
DEER_FRAME_W = 56
RABBIT_FRAME_W = 24

# Le marcassin : une rampe de roux clair, du plus sombre au plus clair.
RUSSET = [(92, 50, 26), (134, 76, 40), (172, 104, 58), (198, 130, 78), (222, 160, 104)]
BEIGE = (232, 206, 156)
BOAR_OUTLINE = (58, 34, 20)
# Le faon : le pelage fauve un peu plus roux, des taches blanches.
FAWN_BODY = (176, 108, 58)
SPOT = (246, 238, 222)
ANTLER = (196, 170, 130)
FUR = {(166, 104, 56, 255), (206, 156, 104, 255)}


def lum(p):
    return 0.299 * p[0] + 0.587 * p[1] + 0.114 * p[2]


def boarlet(src):
    im = src.convert("RGBA")
    out = im.copy()
    px, po = im.load(), out.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 200:
                continue  # l'ombre au sol, le vide
            l = lum((r, g, b))
            if l < 22:
                po[x, y] = BOAR_OUTLINE + (a,)
                continue
            # la rampe roux clair, selon la clarté d'origine (18 à 120)
            t = max(0.0, min(0.999, (l - 18.0) / 102.0))
            c = RUSSET[int(t * len(RUSSET))]
            # rayures beiges, le long du corps : une ligne sur trois, sur
            # les tons moyens (pas le groin, pas les pattes sombres)
            if 0.25 < t < 0.9 and y % 3 == 0 and _has_body_above_below(px, x, y, h):
                c = BEIGE
            po[x, y] = c + (a,)
    return out


def _has_body_above_below(px, x, y, h):
    """Vrai au milieu du corps : du pelage au-dessus et en dessous."""
    def solid(yy):
        return 0 <= yy < h and px[x, yy][3] >= 200 and lum(px[x, yy][:3]) >= 22
    return solid(y - 2) and solid(y + 2)


def fawn(src, frame_w):
    im = src.convert("RGBA")
    out = im.copy()
    px, po = im.load(), out.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 200:
                continue
            if (r, g, b) == ANTLER:
                po[x, y] = (0, 0, 0, 0)  # le faon n'a pas encore de bois
                continue
            if (r, g, b) == (166, 104, 56):
                c = FAWN_BODY
                fx = x % frame_w
                # taches en quinconce, sur le dos et les flancs seulement
                row = y // 3
                if (fx + (row % 2) * 2) % 4 == 0 and y % 3 == 1 and _is_back(px, x, y) \
                        and _row_fur(px, x - fx, frame_w, y) >= 8:
                    c = SPOT
                po[x, y] = c + (a,)
    _drop_loose_outline(out)
    return out


def _row_fur(px, x0, frame_w, y):
    """Pixels de pelage sur cette ligne de l'image : le corps, pas les pattes."""
    return sum(1 for x in range(x0, x0 + frame_w) if px[x, y] in FUR)


def _drop_loose_outline(im):
    """Efface le contour resté seul une fois les bois retirés."""
    p = im.load()
    w, h = im.size
    for _ in range(3):
        gone = []
        for y in range(h):
            for x in range(w):
                if p[x, y][3] < 200 or lum(p[x, y][:3]) >= 60:
                    continue
                near = False
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        xx, yy = x + dx, y + dy
                        if 0 <= xx < w and 0 <= yy < h and p[xx, yy][3] >= 200 and lum(p[xx, yy][:3]) >= 60:
                            near = True
                if not near:
                    gone.append((x, y))
        for xy in gone:
            p[xy] = (0, 0, 0, 0)


def _is_back(px, x, y):
    """Vrai sur le dos et les flancs : du pelage sous ce point, sur 3 pixels."""
    try:
        return all(px[x, y + k] in FUR for k in (1, 2, 3))
    except IndexError:
        return False


def kit(src):
    im = src.convert("RGBA")
    out = im.copy()
    px, po = im.load(), out.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 200 or lum((r, g, b)) < 50:
                continue
            po[x, y] = (min(255, r + 22), min(255, g + 20), min(255, b + 18), a)
    return out


def main():
    for act in BOAR_ACTIVITIES:
        for d in BOAR_DIRS:
            src = Image.open(UNITS / f"boar_{act}_{d}.png")
            boarlet(src).save(UNITS / f"boarlet_{act}_{d}.png")
    for act in SMALL_ACTIVITIES:
        fawn(Image.open(UNITS / f"deer_{act}.png"), DEER_FRAME_W).save(UNITS / f"fawn_{act}.png")
        kit(Image.open(UNITS / f"rabbit_{act}.png")).save(UNITS / f"kit_{act}.png")
    print("petits : %d dessins" % (len(BOAR_ACTIVITIES) * len(BOAR_DIRS) + 2 * len(SMALL_ACTIVITIES)))


if __name__ == "__main__":
    main()
