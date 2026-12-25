#!/usr/bin/env python3
"""Dessins « négligés » des bâtiments (#55), tirés de leur dessin intact.

Sous 50 % d'entretien, un bâtiment a l'air négligé : couleurs passées, mousse
sur le toit et au pied des murs, planches ou pierres disjointes. Ce script
écrit, à la même taille et au même ancrage que le dessin d'origine :

- (plus rien : la Maison commune et la maison ont leur dessin négligé dans
  make_town_center_v2.py et make_house_v2.py, au nouveau style)

Premières versions, à retoucher dans l'atelier (tools/pixel-editor) ;
relancer ce script écrase les retouches.

Usage (depuis la racine du repo) :
    python3 tools/pixel-art/make_neglected.py [--out DOSSIER]

Dépendance : Pillow.
"""
import art_paths
import argparse
import random
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
BUILDINGS = art_paths.BUILDINGS
NAMES = []  # la Maison commune et la maison : make_town_center_v2.py, make_house_v2.py
MOSS = [(74, 96, 46), (96, 122, 58), (58, 78, 38), (118, 140, 70)]
GAP = (34, 26, 20)
FADE = 0.25      # part de gris mêlée aux couleurs
DARKEN = 0.88    # assombrissement léger


def _is_outline(p) -> bool:
    return p[0] + p[1] + p[2] < 110


def neglect(img: Image.Image, seed: int) -> Image.Image:
    img = img.convert("RGBA")
    out = img.copy()
    px = out.load()
    w, h = img.size
    rng = random.Random(seed)
    opaque = [(x, y) for y in range(h) for x in range(w) if px[x, y][3] > 200]
    if not opaque:
        return out
    top = min(y for _, y in opaque)
    bottom = max(y for _, y in opaque)
    # couleurs passées
    for x, y in opaque:
        r, g, b, a = px[x, y]
        grey = (r + g + b) / 3.0
        r = (r * (1 - FADE) + grey * FADE) * DARKEN
        g = (g * (1 - FADE) + grey * FADE) * DARKEN
        b = (b * (1 - FADE) + grey * FADE) * DARKEN
        px[x, y] = (int(r), int(g), int(b), a)
    # mousse : des taches sur le haut (toit) et au pied des murs
    candidates = [(x, y) for x, y in opaque if not _is_outline(px[x, y])]
    upper = [p for p in candidates if p[1] < top + (bottom - top) * 0.45]
    lower = [p for p in candidates if p[1] > top + (bottom - top) * 0.72]
    for pool, count in ((upper, 22), (lower, 14)):
        for _ in range(count if pool else 0):
            cx, cy = rng.choice(pool)
            radius = rng.choice([1, 2, 2, 3])
            for dx in range(-radius, radius + 1):
                for dy in range(-radius, radius + 1):
                    if dx * dx + dy * dy > radius * radius + rng.randint(0, 1):
                        continue
                    q = (cx + dx, cy + dy)
                    if 0 <= q[0] < w and 0 <= q[1] < h and px[q][3] > 200 and not _is_outline(px[q]):
                        px[q] = rng.choice(MOSS) + (255,)
    # planches ou pierres disjointes : de courts traits sombres sur les murs
    walls = [p for p in candidates if top + (bottom - top) * 0.45 <= p[1] <= top + (bottom - top) * 0.8]
    for _ in range(16 if walls else 0):
        x, y = rng.choice(walls)
        for dx in range(rng.randint(2, 4)):
            q = (x + dx, y)
            if q[0] < w and px[q][3] > 200:
                px[q] = GAP + (255,)
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=BUILDINGS)
    args = ap.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    for i, name in enumerate(NAMES):
        neglect(Image.open(BUILDINGS / f"{name}.png"), 55 + i).save(args.out / f"{name}_neglected.png")
    print(f"{len(NAMES)} dessins négligés écrits")


if __name__ == "__main__":
    main()
