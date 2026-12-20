#!/usr/bin/env python3
"""Le métal céleste (#77) : le gisement laissé par une météorite dans son
cratère, son icône, son tas de débris. Tirés des dessins de l'or : la roche
grise devient une roche noire fondue, les pépites dorées un métal bleu glacé
qui luit.

  python3 -B tools/pixel-art/make_celestial_metal.py
"""
from __future__ import annotations

import colorsys
import os

from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PAIRS = [
    ("assets/shared/resources/gold_rock.png", "assets/shared/resources/celestial_metal.png"),
    ("assets/shared/resources/gold_rock_empty.png", "assets/shared/resources/celestial_metal_empty.png"),
    ("assets/shared/resources/debris_gold.png", "assets/shared/resources/debris_metal.png"),
    ("assets/shared/ui/icon_gold.png", "assets/shared/ui/icon_metal.png"),
]


def recolor(px: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    r, g, b, a = px
    if a == 0:
        return px
    h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
    if s > 0.35 and 0.02 < h < 0.2:
        # une pépite d'or : du métal bleu glacé, plus clair, qui luit
        nr, ng, nb = colorsys.hsv_to_rgb(0.55, 0.55 * s + 0.15, min(1.0, v * 1.08 + 0.05))
    else:
        # la roche : noire et violacée, comme fondue en traversant le ciel
        nr, ng, nb = colorsys.hsv_to_rgb(0.72, min(1.0, s + 0.12), v * 0.42 + 0.06)
    return int(nr * 255), int(ng * 255), int(nb * 255), a


def main() -> None:
    for src, dst in PAIRS:
        im = Image.open(os.path.join(ROOT, src)).convert("RGBA")
        im.putdata([recolor(p) for p in im.getdata()])
        im.save(os.path.join(ROOT, dst))
        print(dst)


if __name__ == "__main__":
    main()
