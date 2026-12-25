#!/usr/bin/env python3
"""Les poissons échoués du tsunami (#76), au nouveau style « Pop'n TwinBee »
(docs/12-direction-artistique.md) : un tas de poissons argentés et quelques
coquillages roses, que la vague a laissés sur la plage. Ils se ramassent
comme un tas de débris (de la nourriture).

Même format que les débris du séisme (make_debris_v2.py, 84 × 56), montré à
l'échelle 1.

    python3 -B tools/pixel-art/make_fish.py [--planche APERCU.png]
"""

import art_paths
import argparse
import importlib.util
import math
import random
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
# rampe Eau, vers le prune dans l'ombre (pas de noir)
FISH = ["#5d6690", "#7088b0", "#98b4d2", "#c4d8e8", "#eef4f8"]
SHELL = ["#c87890", "#e8a0a8", "#f6cccc"]
EYE = "#4a4060"


def fish(cv, x0, y0, length, angle):
    """Un poisson couché : un corps en fuseau éclairé en haut, une queue en
    éventail, un œil."""
    ca, sa = math.cos(angle), math.sin(angle)
    r = length * 0.32
    for y in range(int(y0 - length), int(y0 + length) + 1):
        for x in range(int(x0 - length - 6), int(x0 + length + 6)):
            dx, dy = x + 0.5 - x0, (y + 0.5 - y0) * 2.0
            t = dx * ca + dy * sa
            n = -dx * sa + dy * ca
            if t < -length - 5 or t > length:
                continue
            if t >= -length:
                w = r * math.sqrt(max(0.0, 1.0 - (t / length) ** 2))
                if abs(n) > w * 2.0:
                    continue
                v = -n / (w * 2.0 + 0.01)
                k = 4 if v > 0.6 else 3 if v > 0.15 else 2 if v > -0.4 else 1 if v > -0.8 else 0
                cv.put(x, y, h(FISH[k]))
            else:
                # la queue : un éventail qui s'ouvre vers l'arrière
                s = (-length - t) / 5.0
                if abs(n) <= (0.6 + s * 1.6) * r * 1.4:
                    cv.put(x, y, h(FISH[1] if n > 0 else FISH[2]))
    ex, ey = x0 + ca * length * 0.6, y0 + sa * length * 0.3 - 1
    cv.put(int(ex), int(ey), h(EYE))


def shell(cv, x0, y0, r):
    for y in range(int(y0 - r), int(y0 + r) + 1):
        for x in range(int(x0 - r * 1.3), int(x0 + r * 1.3) + 1):
            d = ((x + 0.5 - x0) / (r * 1.3)) ** 2 + ((y + 0.5 - y0) / r) ** 2
            if d <= 1:
                stripe = int((x - x0) * 1.2) % 2 == 0
                cv.put(x, y, h(SHELL[2] if y < y0 - r * 0.3 else (SHELL[1] if stripe else SHELL[0])))


def pile():
    W, H = SIZE
    cv = Canvas(W, H)
    rng = random.Random("poissons")
    cx, cy = W / 2, H * 0.62
    shadow(cv, cx + 4, cy + 8, 34, 9)
    for (dx, dy, length, a) in [(-10, -5, 11, 0.3), (8, -6, 10, -0.4), (-2, 0, 12, 0.15),
                                (12, 3, 9, 0.6), (-12, 5, 9, -0.2)]:
        fish(cv, cx + dx, cy + dy, length, a)
    for _ in range(3):
        shell(cv, cx + rng.uniform(-22, 22), cy + rng.uniform(4, 10), rng.uniform(2.0, 3.0))
    return cv.im


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--planche", type=Path)
    args = ap.parse_args()
    im = pile()
    im.save(RES / "debris_fish.png")
    print(f"debris_fish.png écrit dans {RES.relative_to(ROOT)}")
    if args.planche:
        sheet = Image.new("RGBA", (im.width + 32, 80), (0xAE, 0xD3, 0x9E, 255))
        sheet.alpha_composite(im, (16, 72 - im.height))
        sheet.resize((sheet.width * 4, 320), Image.NEAREST).save(args.planche)


if __name__ == "__main__":
    main()
