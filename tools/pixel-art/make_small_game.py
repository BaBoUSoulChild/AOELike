"""Le petit gibier (#51) : le lapin et le cerf, vus de profil.

    python3 -B tools/pixel-art/make_small_game.py

Écrit dans assets/ (rangement : resources/dessins.cfg), pour le lapin (images de 24 × 20) et le
cerf (images de 56 × 52), tournés vers la droite (le jeu les retourne) :
- <animal>_idle.png  : 2 images, il broute (tête levée, tête baissée) ;
- <animal>_walk.png  : 4 images, il bondit (lapin) ou trotte (cerf) ;
- <animal>_death.png : 3 images, il tombe ;
- <animal>_carcass.png, <animal>_carcass_eaten.png : sa carcasse, entière
  puis entamée (une nourriture, #52).

Le point au sol est au milieu du bas de l'image (le jeu les pose avec
Rabbit.SPRITE_OFFSET et Deer.SPRITE_OFFSET). Premières versions, à
retoucher dans l'atelier (tools/pixel-editor) : relancer ce script écrase
les retouches.

REMPLACÉ par make_animals_v2.py (nouveau style), gardé pour mémoire. Ne pas
le relancer : il écraserait les dessins au nouveau style.
"""

import art_paths
import math
import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
UNITS = art_paths.UNITS

OUTLINE = (40, 30, 24, 255)
MEAT = (176, 48, 44, 255)
MEAT_DARK = (120, 30, 28, 255)
BONE = (232, 222, 196, 255)

RABBIT = {"main": (150, 124, 96, 255), "dark": (110, 88, 68, 255), "light": (196, 176, 150, 255), "white": (240, 236, 226, 255)}
DEER = {"main": (166, 104, 56, 255), "dark": (120, 72, 38, 255), "light": (206, 156, 104, 255), "white": (240, 230, 214, 255)}


class Canvas:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.px = self.im.load()
        self.fill = set()

    def ellipse(self, cx, cy, rx, ry, color, angle=0.0):
        ca, sa = math.cos(angle), math.sin(angle)
        for y in range(self.h):
            for x in range(self.w):
                dx, dy = x + 0.5 - cx, y + 0.5 - cy
                u = dx * ca + dy * sa
                v = -dx * sa + dy * ca
                if (u / rx) ** 2 + (v / ry) ** 2 <= 1.0:
                    self.px[x, y] = color
                    self.fill.add((x, y))

    def line(self, x0, y0, x1, y1, color, width=1):
        n = int(max(abs(x1 - x0), abs(y1 - y0)) * 2) + 1
        for i in range(n + 1):
            t = i / n
            x = x0 + (x1 - x0) * t
            y = y0 + (y1 - y0) * t
            for k in range(width):
                xi, yi = int(round(x + k)), int(round(y))
                if 0 <= xi < self.w and 0 <= yi < self.h:
                    self.px[xi, yi] = color
                    self.fill.add((xi, yi))

    def dot(self, x, y, color):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[x, y] = color
            self.fill.add((x, y))

    def outline(self):
        """Contour sombre autour de la silhouette."""
        edge = []
        for (x, y) in self.fill:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < self.w and 0 <= ny < self.h and (nx, ny) not in self.fill:
                    edge.append((nx, ny))
        for p in edge:
            self.px[p] = OUTLINE


def rabbit(pose):
    """pose : idle0, idle1, walk0..3, death0..2, carcass, eaten."""
    c = Canvas(24, 20)
    p = RABBIT
    ground = 18
    if pose.startswith("death") or pose in ("carcass", "eaten"):
        tilt = {"death0": 0.5, "death1": 1.1}.get(pose, 1.57)
        if tilt < 1.5:
            c.ellipse(11, ground - 5, 6, 4, p["main"], tilt * 0.6)
            c.ellipse(17, ground - 8 + tilt * 2, 3, 2.5, p["main"])
            c.line(16, ground - 10 + tilt * 2, 13, ground - 15 + tilt * 3, p["dark"])
        else:
            c.ellipse(11, ground - 3, 7, 3, p["main"])
            c.ellipse(18, ground - 3, 3, 2.5, p["main"])
            c.line(19, ground - 5, 22, ground - 6, p["dark"])
            c.dot(5, ground - 3, p["white"])
            if pose == "eaten":
                c.ellipse(11, ground - 3, 4, 2, MEAT)
                c.dot(10, ground - 3, BONE)
                c.dot(12, ground - 3, BONE)
        c.outline()
        return c.im
    lift = 0
    stretch = 0.0
    head_down = pose == "idle1"
    if pose.startswith("walk"):
        k = int(pose[-1])
        lift = [0, 2, 3, 1][k]
        stretch = [0.0, 0.25, 0.35, 0.1][k]
    body_y = ground - 5 - lift
    c.ellipse(10, body_y, 6 + stretch * 4, 4.2, p["main"])
    c.ellipse(9, body_y + 1.5, 4, 2, p["light"])
    hx, hy = (17, body_y + 1) if head_down else (16, body_y - 3)
    c.ellipse(hx, hy, 3.2, 2.8, p["main"])
    # oreilles
    c.line(hx - 1, hy - 2, hx - 3, hy - 7 + (2 if head_down else 0), p["dark"])
    c.line(hx, hy - 2, hx - 1, hy - 7 + (2 if head_down else 0), p["main"])
    # pattes
    if lift == 0:
        c.line(13, body_y + 3, 13, ground, p["dark"])
        c.line(6, body_y + 3, 7, ground, p["dark"])
    else:
        c.line(14, body_y + 3, 16, body_y + 4, p["dark"])
        c.line(6, body_y + 3, 3, body_y + 5, p["dark"])
    c.ellipse(4, body_y - 1, 1.6, 1.6, p["white"])
    c.outline()
    c.px[int(hx + 1), int(hy - 1)] = OUTLINE
    return c.im


def deer(pose):
    c = Canvas(56, 52)
    p = DEER
    ground = 49
    if pose.startswith("death") or pose in ("carcass", "eaten"):
        tilt = {"death0": 0.35, "death1": 0.9}.get(pose, 1.57)
        if tilt < 1.5:
            body_y = ground - 16 + tilt * 9
            c.ellipse(26, body_y, 14, 7, p["main"], tilt * 0.3)
            c.line(36, body_y - 4, 42, body_y - 12 + tilt * 9, p["main"], 3)
            c.ellipse(44, body_y - 13 + tilt * 9, 4, 3, p["main"])
            for lx in (18, 22, 30, 34):
                c.line(lx, body_y + 5, lx + tilt * 6, ground, p["dark"])
        else:
            c.ellipse(26, ground - 6, 15, 6, p["main"])
            c.ellipse(25, ground - 4, 10, 2.5, p["light"])
            c.line(40, ground - 7, 46, ground - 6, p["main"], 3)
            c.ellipse(48, ground - 6, 4, 3, p["main"])
            for lx in (16, 22, 28, 32):
                c.line(lx, ground - 3, lx + 7, ground - 1, p["dark"])
            c.dot(11, ground - 8, p["white"])
            if pose == "eaten":
                c.ellipse(25, ground - 6, 8, 3.5, MEAT)
                c.ellipse(25, ground - 6, 5, 2, MEAT_DARK)
                for bx in (20, 23, 26, 29):
                    c.line(bx, ground - 9, bx, ground - 4, BONE)
        c.outline()
        return c.im
    head_down = pose == "idle1"
    step = int(pose[-1]) if pose.startswith("walk") else -1
    body_y = ground - 20 - (1 if step in (1, 3) else 0)
    # pattes : avant (x 34, 37) et arrière (x 18, 21)
    swing = [0, 3, 0, -3][step] if step >= 0 else 0
    for i, lx in enumerate((18, 21, 34, 37)):
        s = swing if i % 2 == 0 else -swing
        c.line(lx, body_y + 5, lx + s, ground, p["dark"] if i % 2 else p["main"])
    c.ellipse(27, body_y, 13, 7, p["main"])
    c.ellipse(26, body_y + 3, 9, 3, p["light"])
    c.ellipse(14, body_y - 3, 2.2, 2.2, p["white"])
    if head_down:
        c.line(37, body_y - 2, 43, body_y + 10, p["main"], 3)
        hx, hy = 45, body_y + 13
    else:
        c.line(37, body_y - 3, 42, body_y - 13, p["main"], 3)
        hx, hy = 45, body_y - 15
    c.ellipse(hx, hy, 4.5, 3.2, p["main"])
    c.ellipse(hx + 3, hy + 1, 2, 1.8, p["light"])
    # oreille et bois
    c.line(hx - 2, hy - 2, hx - 5, hy - 5, p["dark"])
    c.line(hx - 1, hy - 3, hx - 2, hy - 10, (196, 170, 130, 255))
    c.line(hx - 2, hy - 7, hx - 5, hy - 10, (196, 170, 130, 255))
    c.line(hx - 1, hy - 7, hx + 2, hy - 10, (196, 170, 130, 255))
    c.outline()
    c.px[int(hx + 1), int(hy - 1)] = OUTLINE
    return c.im


def strip(frames):
    w = sum(f.width for f in frames)
    im = Image.new("RGBA", (w, frames[0].height), (0, 0, 0, 0))
    x = 0
    for f in frames:
        im.alpha_composite(f, (x, 0))
        x += f.width
    return im


def make():
    out = {}
    for name, draw in (("rabbit", rabbit), ("deer", deer)):
        out[f"{name}_idle"] = strip([draw("idle0"), draw("idle1")])
        out[f"{name}_walk"] = strip([draw(f"walk{k}") for k in range(4)])
        out[f"{name}_death"] = strip([draw(f"death{k}") for k in range(3)])
        out[f"{name}_carcass"] = draw("carcass")
        out[f"{name}_carcass_eaten"] = draw("eaten")
    return out


if __name__ == "__main__":
    for name, im in make().items():
        im.save(UNITS / f"{name}.png")
        print("écrit", UNITS / f"{name}.png")
