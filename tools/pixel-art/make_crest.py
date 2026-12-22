#!/usr/bin/env python3
"""Le blason d'Ewen, le héros du mode Histoire : un lionceau d'or sur champ
rouge (demande du PO du 22/12). Deux dessins, à la taille du jeu :
- assets/shared/ui/blason_ewen.png : l'écu (cadre des quêtes, bouton) ;
- assets/shared/ui/banniere_ewen.png : le tissu de la bannière à rejoindre.

    python3 tools/pixel-art/make_crest.py [--sheet /tmp/blason.png]
"""
import sys
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "shared" / "ui"

COLORS = {
    'o': '#6b2f1e', 'g': '#f0b44a', 'l': '#ffd98a', 'm': '#c9762f', 'w': '#fff0cf',
    'e': '#3a1f2e', 'n': '#8a3a3a', 'p': '#e08a6a',
    # l'écu : bord d'or, champ rouge de l'ombre à la lumière
    'G': '#f0c65e', 'Y': '#b8803a', 'R': '#cf4552', 'L': '#e2606a', 'D': '#a83648', 'K': '#5a1f30',
}

## La tête du lionceau : la moitié gauche, l'autre est son reflet autour de la
## dernière colonne.
CUB = [
    "..ooo....",
    ".ogggo.oo",
    ".ogppgogm",
    ".oggpgggm",
    "..ogggggm",
    "..oggglgg",
    ".oggglllg",
    ".oggeellg",
    ".oggwellg",
    ".oggglllw",
    ".omgglwww",
    ".ommgwwnn",
    "..omgwwwn",
    "..oomwwow",
    "...oomwwo",
    ".....oooo",
]


def rgb(c):
    return tuple(int(COLORS[c][i:i + 2], 16) for i in (1, 3, 5)) + (255,)


def cub(im, x0, y0):
    px = im.load()
    for j, half in enumerate(CUB):
        for i, c in enumerate(half + half[-2::-1]):
            if c != '.':
                px[x0 + i, y0 + j] = rgb(c)


def shield():
    """L'écu : droit en haut, en pointe en bas."""
    w, h = 27, 30
    im = Image.new("RGBA", (w, h))
    px = im.load()

    def inset(y):
        return 0 if y < 16 else round(13 * ((y - 16) / 13.0) ** 2)
    for y in range(h):
        a = inset(y)
        for x in range(a, w - a):
            d = min(x - a, w - a - 1 - x, y, h - 1 - y)
            px[x, y] = rgb('K' if d == 0 else 'G' if d == 1 and x < 13 else 'Y' if d == 1
                           else 'L' if x < 7 else 'D' if x > 20 else 'R')
    cub(im, 5, 6)
    return im


def banner():
    """La bannière : un tissu rouge frangé d'or, pendu à sa traverse."""
    w, h = 27, 34
    im = Image.new("RGBA", (w, h))
    px = im.load()
    for x in range(w):
        bottom = h - 1 - abs(13 - x) // 2      # le bas en pointe
        for y in range(bottom + 1):
            edge = x in (0, w - 1) or y == bottom
            gold = x in (1, w - 2) or y == bottom - 1 or y in (1, 2)
            px[x, y] = rgb('K' if edge or y == 0 else ('G' if x < 14 else 'Y') if gold
                           else 'L' if x < 6 else 'D' if x > 21 else 'R')
    cub(im, 5, 6)
    return im


def main():
    made = {"blason_ewen": shield(), "banniere_ewen": banner()}
    for name, im in made.items():
        im.save(OUT / (name + ".png"))
    if "--sheet" in sys.argv:
        sheet = Image.new("RGBA", (64, 40), (136, 187, 102, 255))
        sheet.alpha_composite(made["blason_ewen"], (3, 3))
        sheet.alpha_composite(made["banniere_ewen"], (34, 3))
        sheet.resize((640, 400), Image.NEAREST).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
