#!/usr/bin/env python3
"""Le blason d'Ewen, le héros du mode Histoire : un lionceau d'or sur champ
rouge (demande du PO du 22/12 ; redessiné le même jour, plus cartoon, pour
qu'on reconnaisse l'animal : grosse tête, grands yeux, courte crinière).
Deux dessins, à la taille du jeu :
- assets/shared/ui/blason_ewen.png : l'écu (cadre des quêtes) ;
- assets/shared/ui/banniere_ewen.png : le tissu de la bannière à rejoindre.

    python3 tools/pixel-art/make_crest.py [--sheet /tmp/blason.png]
"""
import math
import sys
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "shared" / "ui"

COLORS = {
    # le lionceau : contour, pelage, crinière, museau, yeux, truffe, oreilles, joues
    'o': '#4a1f1c', 'g': '#f7b944', 'l': '#ffd777', 'd': '#dc8f33',
    'm': '#a9491f', 'M': '#c9652a', 'N': '#e0823a', 'w': '#fff3d8',
    'e': '#2c1626', 'W': '#ffffff', 'n': '#7a2c34', 'p': '#ef9a86', 'c': '#f08a72',
    # l'écu : bord d'or, champ rouge de l'ombre à la lumière
    'G': '#f0c65e', 'Y': '#b8803a', 'R': '#cf4552', 'L': '#e2606a', 'D': '#a83648', 'K': '#5a1f30',
}
CUB_W, CUB_H = 31, 32
## Le milieu du visage.
CX, CY = CUB_W // 2, 16.5
## Le toupet, une ligne par rang : combien de pixels de part et d'autre du
## milieu.
TUFT = [0, 1, 3, 4, 2, 1, 0, 0]


def rgb(c):
    return tuple(int(COLORS[c][i:i + 2], 16) for i in (1, 3, 5)) + (255,)


def oval(x, y, x0, y0, rx, ry):
    """Moins de 1 : dedans."""
    return ((x - x0) / rx) ** 2 + ((y - y0) / ry) ** 2


def cub_color(x, y):
    """La couleur d'un point de la moitié gauche, ou None ; le dernier trait
    posé l'emporte."""
    c = None
    top = int(CY)
    # la crinière, festonnée
    dx, dy = x - CX, y - CY + 0.5
    r = math.hypot(dx / 1.04, dy)
    edge = 12.6 + 1.3 * abs(math.cos(math.atan2(dy, dx) * 6))
    if r < edge:
        c = 'm' if r < edge - 2.2 else 'N' if dy < -5 else 'M'
    # l'oreille
    v = oval(x, y, 5.5, 6.5, 4.7, 4.7)
    if v < 1:
        c = 'g' if v > 0.34 or y < 4.5 else 'p'
    # le visage, éclairé au front, dans l'ombre au menton
    v = oval(x, y, CX, CY, 10.8, 9.9)
    if v < 1:
        c = 'l' if y < CY - 4 and x > CX - 7 else 'd' if v > 0.8 and y > CY + 2 else 'g'
    # le museau, la joue
    if oval(x, y, CX - 2.6, CY + 4.6, 4.6, 3.7) < 1 or oval(x, y, CX, CY + 6.6, 3.6, 3) < 1:
        c = 'w'
    if oval(x, y, CX - 8, CY + 3.6, 1.9, 1.3) < 1:
        c = 'c'
    # l'œil et ses deux éclats
    if oval(x, y, CX - 5, CY - 0.8, 2.4, 3.1) < 1:
        c = 'e'
    if (x in (CX - 6, CX - 5) and y in (top - 3, top - 2)) or (x, y) == (CX - 4, top + 1):
        c = 'W'
    # la truffe et le sourire
    nx, ny = CX - x, y - top - 2
    if (ny in (0, 1) and nx <= 2) or (ny == 2 and nx <= 1) or (ny in (3, 4) and nx == 0) \
            or (ny == 5 and nx in (1, 2)) or (ny == 4 and nx == 3):
        c = 'p' if (nx, ny) == (0, 0) else 'n'
    # le toupet
    row = y - 1
    if 0 <= row < len(TUFT) and nx <= TUFT[row]:
        c = 'N' if row < 3 else 'M'
    return c


def cub():
    """La tête : la moitié gauche, l'autre est son reflet ; puis le contour."""
    im = Image.new("RGBA", (CUB_W, CUB_H))
    px = im.load()
    inside = set()
    for y in range(CUB_H):
        for x in range(CX + 1):
            c = cub_color(x, y)
            if c:
                for i in (x, 2 * CX - x):
                    px[i, y] = rgb(c)
                    inside.add((i, y))
    for x, y in inside:
        for i, j in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if (i, j) not in inside and 0 <= i < CUB_W and 0 <= j < CUB_H:
                px[i, j] = rgb('o')
    return im


def shield():
    """L'écu : droit en haut, en pointe en bas."""
    w, h, cut = 39, 44, 26
    im = Image.new("RGBA", (w, h))
    px = im.load()

    def inset(y):
        return 0 if y < cut else w // 2 + 1 if y >= h else round((w // 2) * ((y - cut) / (h - cut - 1)) ** 2.2)
    for y in range(h):
        a = inset(y)
        for x in range(a, w - a):
            d = min(x - a, w - a - 1 - x, y, h - 1 - y)
            if not inset(y + 1) <= x < w - inset(y + 1):
                d = 0
            px[x, y] = rgb('K' if d == 0 else ('G' if x < w // 2 else 'Y') if d <= 2
                           else 'L' if x < 9 else 'D' if x > w - 10 else 'R')
    im.alpha_composite(cub(), (4, 5))
    return im


def banner():
    """La bannière : un tissu rouge frangé d'or, pendu à sa traverse."""
    w, h = 39, 50
    im = Image.new("RGBA", (w, h))
    px = im.load()
    for x in range(w):
        bottom = h - 1 - abs(w // 2 - x) // 2      # le bas en pointe
        for y in range(bottom + 1):
            edge = x in (0, w - 1) or y == bottom
            gold = x in (1, 2, w - 3, w - 2) or y in (bottom - 1, bottom - 2, 1, 2)
            px[x, y] = rgb('K' if edge or y == 0 else ('G' if x < w // 2 else 'Y') if gold
                           else 'L' if x < 8 else 'D' if x > w - 9 else 'R')
    im.alpha_composite(cub(), (4, 6))
    return im


def main():
    made = {"blason_ewen": shield(), "banniere_ewen": banner()}
    for name, im in made.items():
        im.save(OUT / (name + ".png"))
    if "--sheet" in sys.argv:
        sheet = Image.new("RGBA", (90, 56), (136, 187, 102, 255))
        sheet.alpha_composite(made["blason_ewen"], (3, 3))
        sheet.alpha_composite(made["banniere_ewen"], (47, 3))
        sheet.resize((900, 560), Image.NEAREST).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
