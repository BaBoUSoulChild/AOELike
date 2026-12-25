#!/usr/bin/env python3
"""Les coquillages du tsunami (#286), au nouveau style « Pop'n TwinBee »
(docs/12-direction-artistique.md) : un petit tas de coquillages ronds, à
moitié pris dans le sable que la vague a laissé. Une grande coquille
Saint-Jacques rose, une lilas et une crème derrière, un escargot de mer à
spirale, et deux petites coquilles devant.
Ils se ramassent comme un tas de débris (de la nourriture).

Des formes rondes, de grands aplats, un contour teinté seulement du côté de
l'ombre (retour du PO du 24/12 : la première version, en éventails raides et
dentelés, était « un peu moche »). Pas de bleu : de loin, on ne les confond pas
avec les poissons (make_fish.py). Même format que les débris du séisme
(make_debris_v2.py, 84 × 56), montré à l'échelle 1.

    python3 -B tools/pixel-art/make_shells.py [--planche APERCU.png]
"""

import art_paths
import argparse
import importlib.util
import math
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
RES = art_paths.RESOURCES

_here = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("debris_v2", _here / "make_debris_v2.py")
deb = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(deb)
h, Canvas, shadow = deb.h, deb.Canvas, deb.shadow

SIZE = deb.SIZE
# contour, sillon, moyen, clair, lumière : l'ombre vire au prune, jamais au noir
ROSE = ["#a8627c", "#d98a9a", "#eeaaae", "#f8cbc6", "#fdebe2"]
CREME = ["#a87c70", "#d9ab88", "#efcfa6", "#f9e6c6", "#fffaec"]
LILAS = ["#746e9e", "#a49acc", "#c4b9e4", "#dcd4f2", "#f6f2fd"]
CORAIL = ["#a85f5c", "#d98668", "#efa680", "#f8c8a0", "#fdeacb"]
SABLE = ["#d9b98c", "#ecd0a0", "#f6e2b8", "#fbeecd"]


def paint(cv, box, inside, tone, ramp):
    """Peint une forme : son aplat, puis un contour teinté, plus doux du côté
    de la lumière (en haut à gauche)."""
    x0, y0, x1, y1 = (int(v) for v in box)
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px, py = x + 0.5, y + 0.5
            if not inside(px, py):
                continue
            if not inside(px + 1, py) or not inside(px, py + 1):
                k = 0
            elif not inside(px - 1, py) or not inside(px, py - 1):
                k = 1
            else:
                k = tone(px, py)
            cv.put(x, y, h(ramp[k]))


def scallop(cv, x0, y0, r, turn, ramp, ribs=5):
    """Une coquille Saint-Jacques bombée, la charnière en (x0, y0) : un disque
    qui se resserre vers la charnière, un bord à peine festonné, des côtes en
    fines rayures qui s'effacent vers le haut du dôme."""
    ca, sa = math.cos(turn), math.sin(turn)
    open_ = math.radians(56)  # demi-ouverture de l'éventail

    def local(px, py):
        dx, dy = px - x0, py - y0
        return dx * ca + dy * sa, dx * sa - dy * ca  # à droite, vers le bord

    def inside(px, py):
        u, v = local(px, py)
        if abs(u) <= r * 0.32 and -r * 0.1 <= v <= r * 0.18:
            return True  # les deux oreilles de la charnière
        a = math.atan2(u, v)
        du, dv = u / 1.06, v - r * 1.0
        rim = r * (0.97 + 0.045 * math.cos(a / open_ * math.pi * ribs))
        return math.hypot(du, dv) <= rim and abs(a) <= open_ + 0.35 or (0 <= v <= r and abs(u) <= v * 1.05)

    def tone(px, py):
        u, v = local(px, py)
        a, d = math.atan2(u, v), math.hypot(u, v) / (2 * r)
        light = (-(px - x0) - (py - (y0 - r * ca))) / r  # 1 en haut à gauche
        groove = math.cos(a / open_ * math.pi * ribs) < -0.72
        if v < r * 0.16:
            return 1
        if groove and 0.25 < d < (0.9 if r > 6 else 0.8):
            return 1 if light < (0.35 if r > 10 else -0.5) else 2
        if r > 10 and 0.70 < d < 0.78:
            return 2  # une strie de croissance
        return 4 if light > 0.75 else 3 if light > (-0.35 if r > 10 else -0.9) else 2

    paint(cv, (x0 - 2.3 * r, y0 - 2.3 * r, x0 + 2.3 * r, y0 + 2.3 * r), inside, tone, ramp)


def snail(cv, x0, y0, r, ramp, flip=1):
    """Un escargot de mer : une coquille ronde, sa spirale, et l'ouverture
    évasée posée sur le sable."""
    def inside(px, py):
        dx, dy = (px - x0) * flip, py - y0
        lip = ((dx - r * 0.75) / (r * 0.75)) ** 2 + ((dy - r * 0.48) / (r * 0.5)) ** 2 <= 1
        return math.hypot(dx, dy) <= r or lip

    def tone(px, py):
        dx, dy = (px - x0) * flip, py - y0
        if ((dx - r * 0.95) / (r * 0.36)) ** 2 + ((dy - r * 0.5) / (r * 0.27)) ** 2 <= 1:
            return 0  # l'ouverture
        ex, ey = dx + r * 0.12, dy + r * 0.12  # le cœur de la spirale
        d = math.hypot(ex, ey) / r
        a = (math.atan2(ey, ex) / (2 * math.pi)) % 1.0
        # un tour et demi, qui s'ouvre vers le bord
        if any(abs(d - 0.44 * (a + n) - 0.10) < 0.075 for n in (0, 1)) and d < 0.8:
            return 1  # le sillon de la spirale
        light = (-(px - x0) - dy) / r
        return 4 if light > 0.7 else 3 if light > -0.35 else 2

    paint(cv, (x0 - 2 * r, y0 - 1.2 * r, x0 + 2 * r, y0 + 1.2 * r), inside, tone, ramp)


def sand(cv, cx, cy, rx, ry):
    """Le sable laissé par la vague : une galette basse au bord irrégulier."""
    def d(px, py):
        a = math.atan2((py - cy) / ry, (px - cx) / rx)
        return math.hypot((px - cx) / rx, (py - cy) / ry) / (1 + 0.035 * math.sin(3 * a + 1) + 0.02 * math.sin(5 * a))

    for y in range(int(cy - ry - 3), int(cy + ry + 4)):
        for x in range(int(cx - rx - 5), int(cx + rx + 6)):
            px, py = x + 0.5, y + 0.5
            if d(px, py) > 1:
                continue
            low = d(px, py + 1.5) > 1
            cv.put(x, y, h(SABLE[0 if low else 1 if d(px + 2, py + 2.5) > 1 else 3 if d(px + 5, py + 4) < 0.62 else 2]))


def pile():
    W, H = SIZE
    cv = Canvas(W, H)
    cx, cy = W / 2, H * 0.62
    shadow(cv, cx + 4, cy + 9, 36, 10)
    sand(cv, cx, cy + 6, 34, 10.5)
    # de l'arrière vers l'avant
    scallop(cv, cx - 10, cy + 1, 8.5, -0.6, LILAS, 4)
    scallop(cv, cx + 13, cy + 3, 8.5, 0.6, CREME, 4)
    scallop(cv, cx + 1, cy + 7, 11, -0.08, ROSE)
    snail(cv, cx - 17, cy + 6, 8, CORAIL, -1)
    scallop(cv, cx + 20, cy + 13, 5, 0.3, LILAS, 3)
    scallop(cv, cx + 8, cy + 15, 4.5, -0.2, CREME, 3)
    return cv.im


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--planche", type=Path)
    args = ap.parse_args()
    im = pile()
    im.save(RES / "debris_shells.png")
    print(f"debris_shells.png écrit dans {RES.relative_to(ROOT)}")
    if args.planche:
        # à côté des poissons, sur l'herbe et sur le sable
        fish = Image.open(RES / "debris_fish.png").convert("RGBA")
        sheet = Image.new("RGBA", (200, 128), (0xAE, 0xD3, 0x9E, 255))
        sheet.paste((0xEE, 0xDC, 0xB4, 255), (0, 64, 200, 128))
        for y in (4, 68):
            sheet.alpha_composite(im, (8, y))
            sheet.alpha_composite(fish, (108, y))
        sheet.resize((800, 512), Image.NEAREST).save(args.planche)


if __name__ == "__main__":
    main()
