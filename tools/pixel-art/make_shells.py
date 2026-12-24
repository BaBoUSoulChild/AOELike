#!/usr/bin/env python3
"""Les coquillages du tsunami (#286), au nouveau style « Pop'n TwinBee »
(docs/12-direction-artistique.md) : un tas de coquilles Saint-Jacques roses,
crème et lilas, et deux bulots en spirale, que la vague a laissés sur la plage.
Ils se ramassent comme un tas de débris (de la nourriture).

Pas de bleu et des éventails ronds : de loin, on ne les confond pas avec les
poissons (make_fish.py). Même format que les débris du séisme
(make_debris_v2.py, 84 × 56), montré à l'échelle 1.

    python3 -B tools/pixel-art/make_shells.py [--planche APERCU.png]
"""

import argparse
import importlib.util
import math
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "assets/shared/resources"

_here = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("debris_v2", _here / "make_debris_v2.py")
deb = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(deb)
h, Canvas, shadow = deb.h, deb.Canvas, deb.shadow

SIZE = deb.SIZE
# contour, sillon, moyen, clair, lumière : l'ombre vire au prune, jamais au noir
ROSE = ["#9a5a74", "#d07f92", "#eba3a6", "#f7c6be", "#fdeade"]
CREME = ["#9c7468", "#d3a583", "#ecc9a0", "#f8e2c0", "#fffaea"]
LILAS = ["#6e6a96", "#9a90c4", "#bdb2e0", "#d8d0f0", "#f4f0fc"]


def scallop(cv, x0, y0, r, turn, ramp):
    """Une coquille en éventail : la charnière en (x0, y0), des côtes qui
    s'ouvrent en rayons, un bord festonné, éclairée en haut à gauche."""
    ribs = 7
    half = math.radians(72)

    def edge(a):
        return r * (0.93 + 0.07 * math.cos(a / half * math.pi * ribs))

    def inside(px, py):
        dx, dy = px - x0, (py - y0) / 0.86  # posée presque à plat, vue d'en haut
        d = math.hypot(dx, dy)
        a = math.atan2(dx, -dy) - turn
        a = (a + math.pi) % (2 * math.pi) - math.pi
        # l'éventail, et le petit talon de la charnière
        return (abs(a) <= half and d <= edge(a)) or d <= r * 0.2, a, d

    for y in range(int(y0 - r - 2), int(y0 + r + 3)):
        for x in range(int(x0 - r - 2), int(x0 + r + 3)):
            px, py = x + 0.5, y + 0.5
            ok, a, d = inside(px, py)
            if not ok:
                continue
            if not all(inside(px + i, py + j)[0] for i, j in [(1, 0), (-1, 0), (0, 1), (0, -1)]):
                cv.put(x, y, h(ramp[0]))
                continue
            rib = math.cos(a / half * math.pi * ribs)
            light = -0.55 * (px - x0) / r - 0.55 * (py - y0 + r * 0.45) / r
            v = 0.5 * rib + light + 0.25 * d / r
            cv.put(x, y, h(ramp[4 if v > 0.72 else 3 if v > 0.25 else 2 if v > -0.3 else 1]))


def whelk(cv, x0, y0, length, r, turn, ramp):
    """Un bulot couché : un cône à tours renflés, de l'ouverture à la pointe."""
    ca, sa = math.cos(turn), math.sin(turn)
    turns = 4

    def inside(px, py):
        dx, dy = px - x0, py - y0
        t = (dx * ca + dy * sa) / length  # 0 à l'ouverture, 1 à la pointe
        n = -dx * sa + dy * ca
        if t < -0.22 or t > 1.0:
            return False, t, n
        w = r * (1.0 - t) if t >= 0 else r * math.sqrt(max(0.0, 1.0 - (t / 0.22) ** 2))
        bulge = 1.0 + 0.16 * math.sin(max(0.0, t) * turns * 2 * math.pi)
        return abs(n) <= w * bulge + 0.4, t, n / max(0.5, w)

    for y in range(int(y0 - length - r), int(y0 + length + r) + 1):
        for x in range(int(x0 - length - r), int(x0 + length + r) + 1):
            px, py = x + 0.5, y + 0.5
            ok, t, n = inside(px, py)
            if not ok:
                continue
            if not all(inside(px + i, py + j)[0] for i, j in [(1, 0), (-1, 0), (0, 1), (0, -1)]):
                cv.put(x, y, h(ramp[0]))
                continue
            # le côté du haut est à la lumière, quel que soit son sens
            up = -n if ca >= 0 else n
            groove = t > 0.05 and (t * turns + 0.18 * n) % 1.0 < 0.22
            cv.put(x, y, h(ramp[1] if groove or up < -0.55 else ramp[4] if up > 0.45 else ramp[3] if up > -0.1 else ramp[2]))


def pile():
    W, H = SIZE
    cv = Canvas(W, H)
    cx, cy = W / 2, H * 0.62
    shadow(cv, cx + 3, cy + 8, 35, 10)
    # de l'arrière vers l'avant
    scallop(cv, cx - 13, cy + 1, 15, -0.35, LILAS)
    scallop(cv, cx + 13, cy + 1, 15, 0.4, CREME)
    scallop(cv, cx, cy + 3, 18, 0.0, ROSE)
    whelk(cv, cx - 14, cy + 7, 17, 6.0, math.pi - 0.25, CREME)
    whelk(cv, cx + 16, cy + 8, 15, 5.5, 0.2, ROSE)
    scallop(cv, cx + 1, cy + 14, 10, 0.15, CREME)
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
