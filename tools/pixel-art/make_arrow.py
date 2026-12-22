"""La flèche des archers (#247), au pixel près.

    python3 -B tools/pixel-art/make_arrow.py [--sheet APERCU.png]

Tourner une image donnerait des pixels de travers : la flèche est donc
dessinée une fois par direction, 32 en tout, sur la grille de pixels des
personnages. Bois clair et liseré brun, pointe d'acier, empennage rouge ; pas
de noir.

Écrit assets/shared/fx/arrow.png : une bande de 32 images de 27 × 27, de
11,25° en 11,25° depuis l'est, dans le sens horaire de l'écran. Le milieu de
la flèche est au centre de l'image (scripts/volley.gd).
"""

import math
import pathlib
import sys

from PIL import Image

OUT = pathlib.Path(__file__).resolve().parents[2] / "assets" / "shared" / "fx"
SIZE = 27
TURNS = 32
## Demi-longueur : 19 pixels de la pointe à l'empennage, soit 65 cm.
HALF = 9
SHAFT, EDGE = '#f0c890', '#6a3f38'
STEEL, STEEL_DARK = '#eef4fb', '#5f6f92'
FEATHER, FEATHER_DARK = '#f08a7a', '#b8404a'


def rgba(c):
    return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) + (255,)


def arrow(turn):
    im = Image.new('RGBA', (SIZE, SIZE))
    px = im.load()
    a = 2 * math.pi * turn / TURNS
    ux, uy = math.cos(a), math.sin(a)
    c = SIZE // 2

    def put(along, across, color):
        x, y = round(c + ux * along - uy * across), round(c + uy * along + ux * across)
        px[x, y] = rgba(color)

    steps = [k / 2 for k in range(-HALF * 2, HALF * 2 + 1)]
    # le liseré, du côté de l'ombre : dessous, ou à droite quand elle est droite
    down = (0, 1) if abs(ux) > 0.38 else (1, 0)
    for s in steps[:-4]:                  # pas sous la pointe
        x, y = round(c + ux * s) + down[0], round(c + uy * s) + down[1]
        px[x, y] = rgba(EDGE)
    for s in steps:                       # l'empennage, deux barbes en biais
        if s <= -HALF + 4:
            for side in (-1, 1):
                put(s - 1, side * 1.5, FEATHER if side < 0 else FEATHER_DARK)
    for s in steps:
        put(s, 0, SHAFT)
    for s in (HALF - 3, HALF - 2.5, HALF - 2):    # la pointe, en fer de lance
        put(s, 1, STEEL_DARK)
        put(s, -1, STEEL)
    for k in range(5):
        put(HALF - 2 + k / 1.4, 0, STEEL)
    return im


def main():
    strip = Image.new('RGBA', (SIZE * TURNS, SIZE))
    for t in range(TURNS):
        strip.alpha_composite(arrow(t), (SIZE * t, 0))
    strip.save(OUT / "arrow.png")
    if "--sheet" in sys.argv:
        k = 6
        sheet = Image.new('RGBA', (SIZE * 8, SIZE * 4), (169, 207, 156, 255))
        for t in range(TURNS):
            sheet.alpha_composite(arrow(t), (SIZE * (t % 8), SIZE * (t // 8)))
        sheet.resize((sheet.width * k, sheet.height * k), Image.NEAREST).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
