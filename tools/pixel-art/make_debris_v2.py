#!/usr/bin/env python3
"""Les débris du séisme, au nouveau style « Pop'n TwinBee »
(docs/12-direction-artistique.md) : ce que la faille rejette sur ses bords.

- le tas de bois : des rondins couchés, écorce prune, bouts clairs aux cernes ;
- le tas de pierres : des blocs lilas bas, quelques faces taillées ;
- le tas d'or : des blocs taupe rosé semés de pépites abricot.

Un tas est bas (moins d'un mètre) : on le voit par-dessus, on marche autour.
Dessiné à sa taille d'affichage, montré à l'échelle 1 (ResourceNode.DEBRIS).

    python3 -B tools/pixel-art/make_debris_v2.py [--planche APERCU.png]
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
_spec = importlib.util.spec_from_file_location("res_v2", _here / "make_resources_v2.py")
res = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(res)
h, Canvas, blobs, shadow, boulders = res.h, res.Canvas, res.blobs, res.shadow, res.boulders
BARK, LILAS, TAUPE, GOLD = res.BARK, res.LILAS, res.TAUPE, res.GOLD

SIZE = (84, 56)
# les bouts des rondins : le bois clair, ses cernes
WOOD_END = ["#b8846a", "#d8aa86", "#f0d2a8"]


def log(cv, x0, y0, length, r, angle):
    """Un rondin couché : un cylindre vu d'en haut, éclairé en haut à gauche,
    son bout tourné vers la caméra montre les cernes."""
    ca, sa = math.cos(angle), math.sin(angle)
    # le corps : des points à distance < r de l'axe, sur la longueur
    x_min, x_max = int(x0 - length - r - 2), int(x0 + length + r + 2)
    y_min, y_max = int(y0 - length * 0.5 - r - 2), int(y0 + length * 0.5 + r + 2)
    for y in range(y_min, y_max + 1):
        for x in range(x_min, x_max + 1):
            dx, dy = x + 0.5 - x0, (y + 0.5 - y0) * 2.0  # le sol est écrasé de moitié
            t = dx * ca + dy * sa
            n = -dx * sa + dy * ca
            if abs(t) > length or abs(n) > r * 2.0:
                continue
            v = -n / (r * 2.0)  # 1 en haut du rondin, -1 en bas
            k = 4 if v > 0.55 else 3 if v > 0.1 else 2 if v > -0.45 else 1 if v > -0.85 else 0
            cv.put(x, y, h(BARK[k]))
    # le bout, vers l'avant : une ellipse claire et un cerne
    ex, ey = x0 + ca * length, y0 + sa * length * 0.5
    for y in range(int(ey - r - 1), int(ey + r + 2)):
        for x in range(int(ex - r * 0.7 - 1), int(ex + r * 0.7 + 2)):
            d = ((x + 0.5 - ex) / (r * 0.7)) ** 2 + ((y + 0.5 - ey) / r) ** 2
            if d <= 1:
                cv.put(x, y, h(WOOD_END[0] if d > 0.7 else WOOD_END[2] if d > 0.25 else WOOD_END[1]))


def wood():
    W, H = SIZE
    cv = Canvas(W, H)
    cx, cy = W / 2, H * 0.62
    shadow(cv, cx + 4, cy + 8, 36, 10)
    # trois rondins au sol, deux par-dessus : de l'arrière vers l'avant
    for (dx, dy, length, r, a) in [(-8, -6, 20, 4.5, 0.35), (6, -2, 22, 5.0, 0.25), (-4, 4, 22, 5.0, 0.3),
                                   (0, -7, 18, 4.5, 0.3), (10, 2, 14, 4.0, -0.5)]:
        log(cv, cx + dx, cy + dy, length, r, a)
    return cv.im


def stones(kind):
    W, H = SIZE
    cv = Canvas(W, H)
    rng = random.Random(f"debris-{kind}")
    cx, cy = W / 2 - 2, H * 0.66
    ramp = LILAS if kind == "pierre" else TAUPE
    cl = boulders(rng, cx, cy, 18, 10, 6, 10, 0.35)
    bottom = max(y + ry for (_, y, _, ry) in cl)
    shadow(cv, cx + 5, bottom - 3, 36, 8)
    blobs(cv, cl, ramp, (cx, cy - 4), (30, 18))
    spots = [(x0 + rng.uniform(-rx, rx) * 0.4, y0 + rng.uniform(-ry, ry) * 0.35) for (x0, y0, rx, ry) in cl]
    if kind == "or":
        nuggets = [(x, y, rng.uniform(3.0, 4.5), rng.uniform(2.5, 3.5)) for (x, y) in spots + spots[:4]]
        blobs(cv, sorted(nuggets, key=lambda c: c[1]), GOLD, (cx, cy - 8), (30, 18))
    else:
        # des éclats taillés : de petits plats clairs
        for (x0, y0, rx, ry) in cl[-5:]:
            for y in range(int(y0 - ry * 0.7), int(y0 - ry * 0.3)):
                for x in range(int(x0 - rx * 0.5), int(x0 + rx * 0.3)):
                    if cv.px[x, y][3]:
                        cv.put(x, y, h(LILAS[4]))
    return cv.im


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--planche", type=Path)
    args = ap.parse_args()
    out = {"debris_wood.png": wood(), "debris_stone.png": stones("pierre"), "debris_gold.png": stones("or")}
    for name, im in out.items():
        im.save(RES / name)
    print(f"{len(out)} dessins écrits dans {RES.relative_to(ROOT)}")
    if args.planche:
        W = sum(im.width + 16 for im in out.values()) + 16
        sheet = Image.new("RGBA", (W, 80), (0xAE, 0xD3, 0x9E, 255))
        x = 16
        for im in out.values():
            sheet.alpha_composite(im, (x, 72 - im.height))
            x += im.width + 16
        sheet.resize((W * 4, 320), Image.NEAREST).save(args.planche)


if __name__ == "__main__":
    main()
