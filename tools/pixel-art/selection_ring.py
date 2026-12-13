"""Dessine un anneau de sélection elliptique dans le style de selection_ring.png.

Ébauche de Claude pour l'anneau des bâtiments, à retoucher dans l'atelier :

    python3 tools/pixel-art/selection_ring.py 156 78 assets/shared/ui/selection_ring_building.png 4

Mêmes couleurs que l'anneau du villageois : contour sombre, or moyen, or
foncé en haut à droite, or clair en bas à gauche.
"""

import math
import sys

from PIL import Image

OUTLINE = (90, 62, 10, 255)
MID = (240, 200, 64, 255)
DARK = (184, 138, 32, 255)
LIGHT = (255, 240, 160, 255)


def _dist(X: float, Y: float, a: float, b: float) -> float:
    """Distance signée approchée (en pixels) au bord d'une ellipse."""
    r = math.sqrt((X / a) ** 2 + (Y / b) ** 2)
    if r == 0:
        return -min(a, b)
    g = math.hypot(X / (a * a * r), Y / (b * b * r))
    return (r - 1.0) / g


def ring(width: int, height: int, body: float) -> Image.Image:
    """Anneau vu en isométrie : body pixels d'épaisseur sur les côtés, moitié en haut et en bas."""
    im = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    a, b = width / 2 - 1.5, height / 2 - 1.5
    cx, cy = width / 2, height / 2
    for y in range(height):
        for x in range(width):
            X, Y = x + 0.5 - cx, y + 0.5 - cy
            d_out = _dist(X, Y, a, b)
            d_in = _dist(X, Y, a - body, b - body / 2)
            if d_out <= 0 and d_in >= 0:
                ang = math.atan2(-Y, X)  # 0 = est, positif vers le haut
                if 0.15 < ang < math.pi - 0.6:
                    color = DARK if ang < math.pi / 2 + 0.4 else MID
                elif -math.pi + 0.15 < ang < -0.6:
                    color = LIGHT if ang < -math.pi / 2 + 0.4 else MID
                else:
                    color = MID
                im.putpixel((x, y), color)
            elif 0 < d_out <= 1.0 or -1.0 <= d_in < 0:
                im.putpixel((x, y), OUTLINE)
    return im


if __name__ == "__main__":
    w, h, out = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
    ring(w, h, body=float(sys.argv[4]) if len(sys.argv) > 4 else 4.0).save(out)
    print(f"{out} : {w}×{h}")
