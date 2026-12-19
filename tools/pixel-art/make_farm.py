"""Dessins de la ferme (#71) : un champ de 2 × 2 tuiles, à quatre stades.

- farm_sown.png     : la terre labourée, les sillons, à peine semée ;
- farm_growing.png  : les pousses vertes en rangs ;
- farm_ripe.png     : le blé mûr, doré ;
- farm_fallow.png   : le chaume après la moisson, à ressemer.

Nouveau style : la ferme vient désormais de make_farm_v2.py (8 tuiles,
échelle 1) ; ce script n'écrit plus rien.

Le champ suit l'emprise au sol (losange de 256 × 128 à l'écran), avec une
petite clôture de piquets aux coins. Échelle 1 : le centre de l'emprise est
au point ANCHOR du dessin, que le jeu place sur le centre de la ferme
(Farm.SPRITE_OFFSET).

    python3 -B tools/pixel-art/make_farm.py
"""

import pathlib
import random

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets/shared/buildings"

W, H = 264, 160
ANCHOR = (132, 92)
HW, HH = 128, 64  # demi-emprise de 2 tuiles

OUTLINE = (40, 28, 18, 255)
EARTH = (122, 88, 54, 255)
EARTH_DARK = (96, 68, 40, 255)
EARTH_LIGHT = (146, 108, 68, 255)
SPROUT = (98, 160, 62, 255)
SPROUT_DARK = (62, 118, 44, 255)
WHEAT = (222, 186, 84, 255)
WHEAT_DARK = (178, 138, 52, 255)
WHEAT_LIGHT = (244, 214, 120, 255)
STUBBLE = (190, 160, 96, 255)
POST = (96, 62, 32, 255)


def P(a, b, z=0.0):
    """Point au sol : a, b dans [0, 1] le long des deux bords de l'emprise
    depuis le coin du haut, relevé de z pixels."""
    x = ANCHOR[0] + a * HW - b * HW
    y = ANCHOR[1] - HH + a * HH + b * HH - z
    return (round(x), round(y))


def field(stage):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rng = random.Random(71)
    m = 0.04  # marge sous la clôture
    d.polygon([P(m, m), P(1 - m, m), P(1 - m, 1 - m), P(m, 1 - m)], fill=EARTH, outline=OUTLINE)
    rows = 11
    for i in range(rows):
        b = m + (1 - 2 * m) * (i + 0.5) / rows
        # un sillon : une ligne sombre, sa crête claire juste à côté
        d.line([P(m + 0.02, b), P(1 - m - 0.02, b)], fill=EARTH_DARK, width=2)
        d.line([P(m + 0.02, b + 0.018), P(1 - m - 0.02, b + 0.018)], fill=EARTH_LIGHT, width=1)
        steps = 22
        for j in range(steps):
            a = m + 0.03 + (1 - 2 * m - 0.06) * (j + rng.random() * 0.4) / steps
            x, y = P(a, b - 0.01)
            if stage == "sown":
                if rng.random() < 0.35:
                    d.point((x, y), fill=SPROUT)
            elif stage == "growing":
                d.line([(x, y), (x, y - 4)], fill=SPROUT_DARK)
                d.point((x - 1, y - 3), fill=SPROUT)
                d.point((x + 1, y - 4), fill=SPROUT)
            elif stage == "ripe":
                d.line([(x, y), (x, y - 9)], fill=WHEAT_DARK)
                d.rectangle([x - 1, y - 12, x + 1, y - 8], fill=WHEAT)
                d.point((x, y - 12), fill=WHEAT_LIGHT)
            elif stage == "fallow":
                if rng.random() < 0.8:
                    d.line([(x, y), (x, y - 2)], fill=STUBBLE)
    # la clôture : un piquet à chaque coin et au milieu des bords
    for a, b in [(0, 0), (1, 0), (1, 1), (0, 1), (0.5, 0), (1, 0.5), (0.5, 1), (0, 0.5)]:
        x, y = P(a, b)
        d.rectangle([x - 1, y - 9, x + 1, y], fill=POST, outline=OUTLINE)
    return img


def main():
    # nouveau style : les dessins viennent de make_farm_v2.py
    print("Ferme : rien d'écrit, voir make_farm_v2.py")


if __name__ == "__main__":
    main()
