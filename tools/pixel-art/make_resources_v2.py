#!/usr/bin/env python3
"""Rochers d'or, carrières de pierre et buissons de baies au nouveau style
« Pop'n TwinBee » (docs/12-direction-artistique.md).

Des formes rondes éclairées en haut à gauche, sans contour noir, comme les
arbres en sucette (make_trees_v2.py, dont ce script reprend les touffes) :
- le rocher d'or : des blocs taupe rosé semés de pépites dorées ; épuisé, les
  pépites ont laissé des trous prune ;
- la carrière de pierre : des blocs lilas aux faces taillées claires ;
  épuisée, des blocs plus bas et entaillés ;
- le buisson de baies : des touffes vert sombre et des baies framboise ;
  cueilli, il ne garde que ses feuilles.

Chaque dessin est fait à sa taille d'affichage, montré à l'échelle 1
(ResourceNode : SPRITE_SCALE × ROCK_SCALE et SPRITE_SCALE × BUSH_SCALE valent 1).

    python3 -B tools/pixel-art/make_resources_v2.py [--planche APERCU.png]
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

_spec = importlib.util.spec_from_file_location("trees", Path(__file__).with_name("make_trees_v2.py"))
trees = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(trees)
h, Canvas, blobs, shadow, scatter = trees.h, trees.Canvas, trees.blobs, trees.shadow, trees.scatter
branches, BARK = trees.branches, trees.BARK

ROCK_SIZE = (132, 126)   # le rocher d'avant (96 × 92) à son échelle d'affichage (× 1,368)
BUSH_SIZE = (64, 52)
# hauteur du tas : le rocher plein mesure 2,55 m (77 pixels), comme avant
ROCK_LIFT = {"or": 1.0, "pierre": 1.35}

TAUPE = ["#8f7a80", "#ad9aa8", "#c8b8c4", "#ddd0d8", "#efe6ea"]
LILAS = ["#6e6a96", "#8e88bd", "#aea8d8", "#cac6ea", "#e6e2f6"]
GOLD = ["#c4734f", "#e0945c", "#f1b874", "#f9d79a", "#fffbe8"]
LEAF = ["#4f6f6a", "#5f907a", "#7fb08a", "#a9cf9c", "#d4e8b8"]
BERRY = [h("#9a4a62"), h("#c65a72"), h("#f2a0b0")]
HOLE = [h("#7a5a72"), h("#9b6a7c")]


def boulders(rng, cx, cy, spread, n, r_min, r_max, lift=0.0):
    """Des blocs ronds serrés autour d'un centre, triés de l'arrière vers l'avant."""
    out = []
    for i in range(n):
        a = rng.uniform(0, 2 * math.pi)
        d = spread * math.sqrt(rng.random())
        r = rng.uniform(r_min, r_max)
        # un tas : les blocs du milieu sont posés plus haut
        out.append((cx + math.cos(a) * d * 1.3, cy + math.sin(a) * d * 0.6 - (spread - d) * lift, r, r * 0.82))
    return sorted(out, key=lambda c: c[1] + c[3])


def rock(kind, empty):
    W, H = ROCK_SIZE
    cv = Canvas(W, H)
    rng = random.Random(f"rocher-{kind}")
    cx, cy = W / 2 - 4, H * 0.62
    ramp = TAUPE if kind == "or" else LILAS
    scale = 0.75 if empty else 1.0
    many = kind == "pierre"
    cl = boulders(rng, cx, cy + (10 if empty else 0), 30, 15 if many else 11,
                  (14 if many else 19) * scale, (22 if many else 30) * scale, ROCK_LIFT[kind])
    if many:
        # un lit de blocs au pied du tas : rien ne flotte
        base_y = cy + (10 if empty else 0) + 4
        cl = sorted(cl + [(cx + dx, base_y + abs(dx) * -0.12, 17 * scale, 17 * scale * 0.82)
                          for dx in (-30, -12, 6, 24)], key=lambda c: c[1] + c[3])
    bottom = max(y + ry for (_, y, _, ry) in cl)
    shadow(cv, cx + 8, bottom - 6, 58, 12)
    blobs(cv, cl, ramp, (cx, cy), (50, 40))
    if kind == "pierre" and not empty:
        # faces taillées : des plats clairs sur le haut de quelques blocs
        for (x0, y0, rx, ry) in cl[-7:]:
            for y in range(int(y0 - ry * 0.75), int(y0 - ry * 0.3)):
                for x in range(int(x0 - rx * 0.55), int(x0 + rx * 0.35)):
                    d = ((x - x0 + rx * 0.1) / (rx * 0.5)) ** 2 + ((y - y0 + ry * 0.52) / (ry * 0.24)) ** 2
                    if d <= 1 and cv.px[x, y][3]:
                        cv.put(x, y, h(LILAS[4]) if d < 0.5 else h(LILAS[3]))
    spots = [(x0 + rng.uniform(-rx, rx) * 0.45, y0 + rng.uniform(-ry, ry) * 0.4) for (x0, y0, rx, ry) in cl]
    if kind == "or" and not empty:
        nuggets = [(x, y, rng.uniform(4.5, 7.5), rng.uniform(4.0, 6.0)) for (x, y) in spots + spots[:5]]
        blobs(cv, sorted(nuggets, key=lambda c: c[1]), GOLD, (cx, cy - 10), (50, 40))
    if empty:
        # le gisement est vide : des creux prune là où on a creusé
        for (x, y) in spots[:6]:
            for yy in range(int(y - 3), int(y + 3)):
                for xx in range(int(x - 5), int(x + 5)):
                    if ((xx - x) / 5) ** 2 + ((yy - y) / 3) ** 2 <= 1 and cv.px[xx, yy][3]:
                        cv.put(xx, yy, HOLE[0] if yy < y else HOLE[1])
    return cv.im


def bush(empty):
    W, H = BUSH_SIZE
    cv = Canvas(W, H)
    rng = random.Random("buisson")
    cx, cy = W / 2, H * 0.52
    shadow(cv, cx + 3, H - 8, 26, 6)
    cl = scatter(rng, 13, lambda x, y: ((x - cx) / 16) ** 2 + ((y - cy) / 10) ** 2 <= 1,
                 (cx - 26, cy - 18, cx + 26, cy + 18), 9, 12)
    blobs(cv, [(cx, cy + 3, 21, 13)] + cl, LEAF, (cx, cy), (26, 18))
    if not empty:
        for (x0, y0, rx, ry) in cl:
            x, y = int(x0 + rng.uniform(-3, 3)), int(y0 + rng.uniform(-2, 3))
            if cv.px[x, y][3] and cv.px[x + 1, y + 1][3]:
                cv.put(x, y, BERRY[2])
                cv.put(x + 1, y, BERRY[1])
                cv.put(x, y + 1, BERRY[1])
                cv.put(x + 1, y + 1, BERRY[0])
    return cv.im


def bush_winter(empty):
    """Le buisson en hiver : des rameaux nus en touffe ; plein, il garde
    quelques baies framboise accrochées (les baies d'hiver)."""
    W, H = BUSH_SIZE
    cv = Canvas(W, H)
    rng = random.Random("buisson-hiver")
    cx, foot = W / 2, H - 9
    shadow(cv, cx + 3, H - 8, 26, 6)
    ends = []
    for a in (2.4, 2.0, 1.75, 1.57, 1.4, 1.15, 0.75):
        branches(cv, cx + rng.uniform(-3, 3), foot, a, rng.uniform(13, 19), 1.6, 3, BARK, rng, ends)
    if not empty:
        for (x, y) in ends[::2]:
            x, y = int(x), int(y)
            if 1 <= x < W - 2 and 1 <= y < H - 2:
                cv.put(x, y, BERRY[2])
                cv.put(x + 1, y, BERRY[1])
                cv.put(x, y + 1, BERRY[1])
                cv.put(x + 1, y + 1, BERRY[0])
    return cv.im


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--planche", type=Path)
    args = ap.parse_args()
    out = {
        "gold_rock.png": rock("or", False), "gold_rock_empty.png": rock("or", True),
        "stone_rock.png": rock("pierre", False), "stone_rock_empty.png": rock("pierre", True),
        "berry_bush.png": bush(False), "berry_bush_empty.png": bush(True),
        "berry_bush_winter.png": bush_winter(False), "berry_bush_winter_empty.png": bush_winter(True),
    }
    for name, im in out.items():
        im.save(RES / name)
    print(f"{len(out)} dessins écrits dans {RES.relative_to(ROOT)}")
    if args.planche:
        W = sum(im.width + 16 for im in out.values()) + 16
        sheet = Image.new("RGBA", (W, 160), (0xAE, 0xD3, 0x9E, 255))
        x = 16
        for im in out.values():
            sheet.alpha_composite(im, (x, 150 - im.height))
            x += im.width + 16
        sheet.resize((W * 2, 320), Image.NEAREST).save(args.planche)


if __name__ == "__main__":
    main()
