#!/usr/bin/env python3
"""Les poissons vivants (#224), en pixel art (retour du PO, 25/12) : ceux du
banc, vus de dessus à travers l'eau, celui qui saute, et celui qui pend au
bout de la ligne. Les poissons échoués du tsunami sont dans make_fish.py.

Rien n'est tourné ni agrandi par le jeu (docs/12-direction-artistique.md,
§ 12.4) : chaque direction a son dessin, à l'échelle 1. Un poisson est un corps
posé le long d'une arête qui ondule ; chaque pixel est plein ou vide, sans
lissage, et sa teinte dit s'il est côté lumière (en haut à gauche) ou ombre.

    python3 -B tools/pixel-art/make_shoal.py [--planche APERCU.png]

Écrit dans assets/shared/fx/ :
- fish_swim.png et fish_swim_small.png : 16 lignes (les directions, dans le
  sens des aiguilles d'une montre depuis l'est), 4 colonnes (la nage) ;
- fish_jump.png : 7 images, de la montée à la plongée ;
- fish_caught.png : 4 images, pendu par la bouche, qui se débat.
"""

import argparse
import math
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets/shared/fx"
DIRECTIONS = 16
SWIM_FRAMES = 4
JUMP_ANGLES = [-60, -45, -22, 0, 22, 45, 60]
CAUGHT_FRAMES = 4
## Sous-points par pixel, sur chaque axe : un pixel est plein à la moitié.
SUB = 5
## La hauteur d'un objet couché dans l'eau, vue par la caméra du jeu.
FLAT = 0.75

# Du contour à l'éclat : sous l'eau, la rampe Eau tirée vers la nuit ; hors de
# l'eau, l'argent des poissons échoués (make_fish.py).
WATER = {"edge": "#35416c", "fin": "#3c4b7c", "dark": "#3f5085", "mid": "#526ba0", "light": "#93b6d6", "shine": "#cfe2ec",
         "eye": "#35416c"}
SILVER = {"edge": "#5d6690", "fin": "#98b4d2", "dark": "#98b4d2", "mid": "#c4d8e8", "light": "#eef4f8", "shine": "#ffffff",
          "eye": "#4a4060"}


def rgba(c):
    return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) + (255,)


def lerp_table(table, s):
    for (a, va), (b, vb) in zip(table, table[1:]):
        if s <= b:
            return va + (vb - va) * (s - a) / (b - a)
    return table[-1][1]


# demi-largeur du corps, du museau (0) à la naissance de la queue (1)
TOP_BODY = [(0.0, 0.5), (0.07, 0.84), (0.26, 1.0), (0.5, 0.86), (0.8, 0.36), (1.0, 0.22)]
SIDE_BODY = [(0.0, 0.34), (0.1, 0.74), (0.36, 1.0), (0.62, 0.84), (0.88, 0.3), (1.0, 0.3)]


def fish_part(s, n, length, half, side_view):
    """La partie du poisson à cette place : s le long de l'arête (en pixels
    depuis le museau), n en travers (négatif : le dos, de profil)."""
    u = s / length
    if 0.0 <= u <= 1.0:
        w = half * lerp_table(SIDE_BODY if side_view else TOP_BODY, u)
        if abs(n) <= w:
            return "body", n / w
    # la queue, fourchue
    tail = length * (0.34 if side_view else 0.36)
    t = (s - length * 0.94) / tail
    if 0.0 <= t <= 1.0:
        spread = half * (0.25 + (1.0 if side_view else 0.8) * t)
        if abs(n) <= spread and t <= 0.62 + 0.38 * abs(n) / spread:
            return "fin", 0.0
    if side_view:
        # la nageoire du dos, puis celle du ventre
        if 0.3 <= u <= 0.66 and -half * (1.55 - (u - 0.3) * 1.8) <= n < 0:
            return "fin", 0.0
        if 0.52 <= u <= 0.7 and 0 < n <= half * 1.25:
            return "fin", 0.0
    else:
        # les deux nageoires de côté, couchées vers l'arrière
        f = (u - 0.27) / 0.24
        if 0.0 <= f <= 1.0 and abs(n) <= half * (0.9 + 0.85 * f) and abs(n) >= half * (0.4 + 0.9 * f * f):
            return "fin", 0.0
    return None, 0.0


def draw_fish(size, head, angle, length, half, colors, flat=1.0, wave=0.0, phase=0.0, side_view=False, eye=True):
    """head : la place du museau ; angle : où il va, en radians, vu au sol."""
    w, h = size
    ca, sa = math.cos(angle), math.sin(angle)
    parts = {}
    for y in range(h):
        for x in range(w):
            seen = {}
            turn = 0.0
            for j in range(SUB):
                for i in range(SUB):
                    dx = x + (i + 0.5) / SUB - head[0]
                    dy = (y + (j + 0.5) / SUB - head[1]) / flat
                    s = -(dx * ca + dy * sa)
                    n = -dx * sa + dy * ca
                    u = max(0.0, s / length)
                    n -= wave * u ** 1.6 * math.sin(phase - u * 2.6)
                    if side_view and ca < 0:
                        n = -n
                    part, k = fish_part(s, n, length, half, side_view)
                    if part:
                        seen[part] = seen.get(part, 0) + 1
                        turn += k if part == "body" else 0.0
            if sum(seen.values()) * 2 >= SUB * SUB:
                part = "body" if seen.get("body", 0) >= seen.get("fin", 0) else "fin"
                parts[x, y] = (part, turn / max(1, seen.get("body", 1)))
    im = Image.new("RGBA", size)
    # le côté lumière : la normale du flanc tournée vers le haut à gauche
    toward = (sa * 0.45 - ca * 0.9) if not side_view else -1.0
    if abs(toward) < 0.2:
        toward = math.copysign(0.7, toward)
    toward = math.copysign(1.0, toward)
    for (x, y), (part, k) in parts.items():
        if part == "fin":
            tone = "fin"
        else:
            v = k * toward
            tone = "light" if v > 0.3 else "mid" if v > -0.35 else "dark"
            # le bas du corps, bordé d'ombre
            if (x, y + 1) not in parts:
                tone = "dark" if side_view else "edge"
        im.putpixel((x, y), rgba(colors[tone]))
    if side_view:
        # hors de l'eau, le contour coloré des personnages
        for x, y in {(x + i, y + j) for x, y in parts for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))} - set(parts):
            if 0 <= x < w and 0 <= y < h:
                im.putpixel((x, y), rgba(colors["edge"]))
        ex = head[0] - ca * length * 0.17 + sa * half * 0.2 * (1 if ca >= 0 else -1)
        ey = head[1] - sa * length * 0.17 - abs(ca) * half * 0.2
        if eye and (int(ex), int(ey)) in parts:
            im.putpixel((int(ex), int(ey)), rgba(colors["eye"]))
    else:
        # un éclat sur le dos, derrière la tête
        gx = int(head[0] - ca * length * 0.3 + sa * half * 0.3 * toward * -1)
        gy = int(head[1] + (-sa * length * 0.3 + ca * half * 0.3 * toward) * flat)
        if parts.get((gx, gy), ("", 0))[0] == "body":
            im.putpixel((gx, gy), rgba(colors["shine"]))
    return im


def swim_sheet(cell, length, half):
    w, h = cell
    sheet = Image.new("RGBA", (w * SWIM_FRAMES, h * DIRECTIONS))
    whole = length * 1.3
    for d in range(DIRECTIONS):
        a = math.tau * d / DIRECTIONS
        head = (w / 2 + math.cos(a) * whole / 2, h / 2 + math.sin(a) * whole / 2 * FLAT)
        for f in range(SWIM_FRAMES):
            sheet.paste(draw_fish(cell, head, a, length, half, WATER, FLAT, half * 0.75, math.tau * f / SWIM_FRAMES), (w * f, h * d))
    return sheet


def jump_strip():
    w, h = 32, 32
    strip = Image.new("RGBA", (w * len(JUMP_ANGLES), h))
    for i, deg in enumerate(JUMP_ANGLES):
        a = math.radians(deg)
        head = (w / 2 + math.cos(a) * 11.5, h / 2 + math.sin(a) * 11.5)
        # cambré : la queue suit la courbe du saut
        strip.paste(draw_fish((w, h), head, a, 17.0, 4.2, SILVER, wave=-2.6 if deg <= 0 else 2.0, phase=math.pi / 2 + 2.6,
                              side_view=True), (w * i, 0))
    return strip


def caught_strip():
    w, h = 22, 28
    strip = Image.new("RGBA", (w * CAUGHT_FRAMES, h))
    for f in range(CAUGHT_FRAMES):
        a = -math.pi / 2 + 0.001
        strip.paste(draw_fish((w, h), (w / 2, 2.0), a, 16.0, 4.0, SILVER, wave=4.0, phase=math.tau * f / CAUGHT_FRAMES + 1.0,
                              side_view=True), (w * f, 0))
    return strip


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--planche", type=Path)
    args = ap.parse_args()
    images = {
        "fish_swim": swim_sheet((34, 26), 19.0, 4.3),
        "fish_swim_small": swim_sheet((26, 20), 13.5, 3.3),
        "fish_jump": jump_strip(),
        "fish_caught": caught_strip(),
    }
    for name, im in images.items():
        im.save(OUT / f"{name}.png")
        print(f"{name}.png : {im.width} × {im.height}")
    if args.planche:
        sheet = Image.new("RGBA", (480, 400), rgba("#5f8cc4"))
        for name, at, tall in (("fish_swim", 0, 26), ("fish_swim_small", 216, 20)):
            im = images[name]
            for d in range(DIRECTIONS):
                row = im.crop((0, d * tall, im.width, (d + 1) * tall))
                sheet.alpha_composite(row, (8 + (d // 8) * (im.width + 8), 8 + at + (d % 8) * tall))
        sheet.alpha_composite(images["fish_jump"], (250, 230))
        sheet.alpha_composite(images["fish_caught"], (250, 280))
        sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST).save(args.planche)


if __name__ == "__main__":
    main()
