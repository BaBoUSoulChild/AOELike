"""Les jumelles du bandeau des ressources : le bouton qui retrouve ses
personnages par métier. 32 × 32 pixels, dessinées à leur taille d'affichage
(direction artistique, docs/12-direction-artistique.md) : palette « Pop'n
soir », lumière en haut à gauche, ombrage en quatre teintes, contour sombre
mais teinté (jamais noir).

Deux tubes de laiton (rampe « Automne ») réunis par un pont, deux lentilles
bleues (rampe « Eau ») avec leur reflet.

Lancer : python3 -B tools/pixel-art/make_binoculars.py
Sortie : assets/shared/ui/icon_binoculars.png
"""
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "shared" / "ui" / "icon_binoculars.png"
SIZE = 32

# rampe « Automne » : ombre, sombre, moyen, clair, lumière
BRASS = [(0x9A, 0x5A, 0x5A), (0xC4, 0x73, 0x4F), (0xE0, 0x94, 0x5C), (0xF1, 0xB8, 0x74), (0xF9, 0xD7, 0x9A)]
# rampe « Eau »
GLASS = [(0x4A, 0x5F, 0x8E), (0x5A, 0x7F, 0xB3), (0x79, 0xA2, 0xCC), (0xA3, 0xC4, 0xDE), (0xCF, 0xE2, 0xEC)]
OUTLINE = (0x5A, 0x34, 0x40)       # prune sombre : le contour
OUTLINE_LIT = (0x7A, 0x48, 0x50)   # un peu plus clair côté lumière


def shade_at(x: float, y: float, cx: float, cy: float, r: float) -> int:
    """Teinte d'une forme ronde éclairée en haut à gauche : 4 lumière … 0 ombre."""
    t = ((x - cx) * 0.8 + (y - cy) * 0.6) / r
    if t < -0.6:
        return 4
    if t < -0.15:
        return 3
    if t < 0.4:
        return 2
    if t < 0.8:
        return 1
    return 0


def main() -> None:
    px: dict[tuple[int, int], tuple[int, int, int]] = {}
    for cx in (8.5, 23.5):
        # l'oculaire : un tube étroit en haut
        for y in range(4, 14):
            for x in range(SIZE):
                if abs(x + 0.5 - cx) <= 3.5:
                    px[(x, y)] = BRASS[shade_at(x + 0.5, y + 0.5, cx, 9.0, 4.0)]
        # sa bague, plus claire
        for x in range(int(cx - 3.5), int(cx + 4)):
            px[(x, 5)] = BRASS[4] if x + 0.5 < cx else BRASS[2]
        # l'objectif : un gros tube rond, vu de trois quarts
        for y in range(10, 31):
            for x in range(SIZE):
                d = ((x + 0.5 - cx) / 7.2) ** 2 + ((y + 0.5 - 21.5) / 8.0) ** 2
                if d <= 1.0:
                    px[(x, y)] = BRASS[shade_at(x + 0.5, y + 0.5, cx, 21.5, 7.5)]
        # la lentille : bleue, avec son reflet en haut à gauche
        for y in range(15, 29):
            for x in range(SIZE):
                d = ((x + 0.5 - cx) / 4.6) ** 2 + ((y + 0.5 - 22.5) / 5.0) ** 2
                if d <= 1.0:
                    px[(x, y)] = GLASS[min(3, shade_at(x + 0.5, y + 0.5, cx, 22.5, 5.0))]
                elif d <= 1.45 and (x, y) in px:
                    px[(x, y)] = BRASS[0]   # le creux autour du verre
        for dx, dy in ((-2, -3), (-1, -3), (-2, -2)):
            px[(int(cx + dx), 22 + dy)] = GLASS[4]
    # le pont entre les tubes, avec sa molette
    for y in range(9, 15):
        for x in range(12, 20):
            px[(x, y)] = BRASS[3] if y == 9 else BRASS[1] if y == 14 else BRASS[2]
    for y in range(6, 9):
        for x in range(14, 18):
            px[(x, y)] = BRASS[4] if x == 14 else BRASS[2] if x < 17 else BRASS[1]

    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    for (x, y), c in px.items():
        img.putpixel((x, y), c + (255,))
    # contour teinté : un pixel autour de la forme, plus clair en haut à gauche
    out = img.copy()
    for y in range(SIZE):
        for x in range(SIZE):
            if (x, y) in px:
                continue
            near = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            if any(p in px for p in near):
                lit = (x + 1, y) in px or (x, y + 1) in px
                out.putpixel((x, y), (OUTLINE_LIT if lit else OUTLINE) + (255,))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    out.save(OUT)
    print("écrit", OUT)


if __name__ == "__main__":
    main()
