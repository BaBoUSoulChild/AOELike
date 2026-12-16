#!/usr/bin/env python3
"""Génère l'atlas d'herbe sans couture : assets/shared/terrain/grass_atlas.png

Pourquoi un atlas plutôt que deux tuiles ?
    Deux tuiles dessinées séparément ont chacune leurs bords et leur centre :
    posées côte à côte, l'œil voit tout de suite le quadrillage en losanges.
    Ici on peint UN SEUL grand pré continu (motifs de couleur, touffes,
    fleurs, cailloux), puis on le découpe en losanges de 128x64. Deux tuiles
    voisines montrent donc exactement les pixels qui se suivent : aucun bord.

Le pré se répète tous les PERIOD tuiles dans les deux axes de la carte.
L'atlas contient PERIOD x PERIOD cases ; la tuile (tx, ty) utilise la case
(tx % PERIOD, ty % PERIOD), soit frame = (ty % PERIOD) * PERIOD + tx % PERIOD.

Usage (depuis la racine du repo) :
    python3 tools/terrain/generate_grass.py            # écrit l'atlas
    python3 tools/terrain/generate_grass.py --seed 7   # autre tirage
    python3 tools/terrain/generate_grass.py --preview apercu.png

Dépendances : numpy, Pillow.
"""

import argparse
import math
from pathlib import Path

import numpy as np
from PIL import Image

TILE_W = 128
TILE_H = 64
PERIOD = 8  # en tuiles ; doit rester synchro avec GrassGround.PERIOD (scenes/world/grass_ground.gd)
BLEED = 1   # pixels de recouvrement entre tuiles voisines (évite les fentes)

# Palette reprise des tuiles d'herbe dessinées pour le jeu (du plus sombre au
# plus clair) et la part de surface visée pour chacune.
GREENS = [(0x52, 0x7E, 0x30), (0x68, 0x98, 0x3F), (0x7F, 0xAE, 0x52), (0x9C, 0xC4, 0x6A)]
SHARES = [0.11, 0.39, 0.39, 0.11]

PEBBLE_LIGHT = (0xB0, 0xA8, 0x98)
PEBBLE_MID = (0x8A, 0x84, 0x78)
PEBBLE_DARK = (0x6E, 0x6A, 0x62)
PEBBLE_SHADOW = (0x5A, 0x56, 0x4E)
FLOWERS = [
    ((0xF0, 0xD0, 0x60), (0xD6, 0xA3, 0x3F)),  # bouton d'or
    ((0xC8, 0xA0, 0xE0), (0xF0, 0xD0, 0x60)),  # mauve
    ((0xF2, 0xEE, 0xDC), (0xF0, 0xD0, 0x60)),  # pâquerette
]

# Motifs : '#' = couleur de la touffe, '.' = transparent. Le bas du motif
# est la base de la touffe (posée au point d'ancrage).
TUFTS = [
    [".#..",
     ".#.#",
     "#.##"],
    ["..#..",
     "#.#.#",
     ".###."],
    ["#.#",
     "###"],
    [".#.",
     "#.#"],
]

# Densités par tuile (en moyenne).
TUFTS_PER_TILE = 4.0
FLOWERS_PER_TILE = 0.35
PEBBLES_PER_TILE = 0.45


def world_coords(width: int, height: int):
    """Coordonnées de tuile continues (A, B) au centre de chaque pixel monde.

    Écran -> carte isométrique : A = (X + 2Y) / 128, B = (2Y - X) / 128.
    La tuile (tx, ty) couvre A dans [tx-0.5, tx+0.5] et B dans [ty-0.5, ty+0.5].
    """
    xs = np.arange(width, dtype=np.float64) + 0.5
    ys = np.arange(height, dtype=np.float64) + 0.5
    x, y = np.meshgrid(xs, ys)
    a = (x + 2.0 * y) / TILE_W
    b = (2.0 * y - x) / TILE_W
    return a, b


def band_noise(a, b, rng, f_min: float, f_max: float, count: int):
    """Somme de cosinus aux fréquences entières : périodique de PERIOD tuiles.

    Les fréquences sont exprimées en cycles par PERIOD tuiles, mesurées au sol
    (axes A, B), donc les taches sont rondes au sol et aplaties 2:1 à l'écran.
    """
    choices = []
    r = int(math.ceil(f_max))
    for m in range(-r, r + 1):
        for n in range(0, r + 1):
            if n == 0 and m <= 0:
                continue  # (m, n) et (-m, -n) donnent la même onde
            if f_min <= math.hypot(m, n) <= f_max:
                choices.append((m, n))
    picks = rng.choice(len(choices), size=min(count, len(choices)), replace=False)
    out = np.zeros_like(a)
    for idx in picks:
        m, n = choices[idx]
        phase = rng.uniform(0.0, 2.0 * math.pi)
        out += np.cos(2.0 * math.pi * (m * a + n * b) / PERIOD + phase)
    return out / math.sqrt(len(picks))


def periodic_pixel_noise(rng, width: int, height: int):
    """Bruit pixel respectant la répétition du pré (décalage d'une période en A)."""
    half = height // 2
    top = rng.uniform(-1.0, 1.0, size=(half, width))
    bottom = np.roll(top, width // 2, axis=1)
    return np.vstack([top, bottom])


def stamp(canvas, x: int, y: int, pattern, colour):
    """Pose un motif ASCII dont le coin bas-gauche est en (x, y), avec répétition."""
    h, w = canvas.shape[:2]
    for row, line in enumerate(reversed(pattern)):
        for col, ch in enumerate(line):
            if ch == "#":
                put(canvas, x + col, y - row, colour, w, h)


def put(canvas, x: int, y: int, colour, w: int, h: int):
    """Écrit un pixel monde, ainsi que son jumeau décalé d'une période en A."""
    canvas[y % h, x % w] = colour
    canvas[(y + h // 2) % h, (x + w // 2) % w] = colour


def paint_world(seed: int):
    width = TILE_W * PERIOD   # répétition horizontale : (128 * PERIOD, 0)
    height = TILE_H * PERIOD  # répétition verticale : (0, 64 * PERIOD)
    rng = np.random.default_rng(seed)
    a, b = world_coords(width, height)

    # 1. Taches de couleur : grandes nappes + détails + grain pixel.
    field = (
        0.80 * band_noise(a, b, rng, 2.5, 5.0, 14)
        + 0.60 * band_noise(a, b, rng, 5.0, 11.0, 40)
        + 0.35 * band_noise(a, b, rng, 11.0, 24.0, 80)
        + 0.22 * periodic_pixel_noise(rng, width, height)
    )
    cuts = np.quantile(field, np.cumsum(SHARES)[:-1])
    level = np.digitize(field, cuts)  # 0 (sombre) .. 3 (clair)
    canvas = np.array(GREENS, dtype=np.uint8)[level]

    # Les décors sont tirés dans une demi-hauteur (domaine de base) puis
    # recopiés par put() : le pré reste exactement périodique.
    tiles = PERIOD * PERIOD
    half_h = height // 2

    # 2. Touffes d'herbe : claires sur le sombre, sombres sur le clair.
    for _ in range(int(TUFTS_PER_TILE * tiles)):
        x = int(rng.integers(0, width))
        y = int(rng.integers(0, half_h))
        lv = int(level[y, x])
        colour = GREENS[lv + 2] if lv <= 1 else GREENS[lv - 2]
        stamp(canvas, x, y, TUFTS[int(rng.integers(0, len(TUFTS)))], colour)

    # 3. Cailloux : 2x2 ou 2x1, éclairés en haut à gauche, ombre en bas à droite.
    for _ in range(int(PEBBLES_PER_TILE * tiles)):
        x = int(rng.integers(0, width))
        y = int(rng.integers(0, half_h))
        if rng.random() < 0.5:
            put(canvas, x, y, PEBBLE_LIGHT, width, height)
            put(canvas, x + 1, y, PEBBLE_MID, width, height)
            put(canvas, x, y + 1, PEBBLE_DARK, width, height)
            put(canvas, x + 1, y + 1, PEBBLE_SHADOW, width, height)
            put(canvas, x + 2, y + 1, GREENS[0], width, height)
        else:
            put(canvas, x, y, PEBBLE_MID, width, height)
            put(canvas, x + 1, y, PEBBLE_DARK, width, height)
            put(canvas, x + 1, y + 1, GREENS[0], width, height)

    # 4. Fleurs : petite croix de pétales autour d'un cœur.
    for _ in range(int(FLOWERS_PER_TILE * tiles)):
        x = int(rng.integers(0, width))
        y = int(rng.integers(0, half_h))
        petal, heart = FLOWERS[int(rng.integers(0, len(FLOWERS)))]
        put(canvas, x, y + 2, GREENS[0], width, height)  # tige / ombre
        for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
            put(canvas, x + dx, y + dy, petal, width, height)
        put(canvas, x, y, heart, width, height)

    return canvas


def diamond_mask():
    i = np.arange(TILE_W, dtype=np.float64) + 0.5 - TILE_W / 2
    j = np.arange(TILE_H, dtype=np.float64) + 0.5 - TILE_H / 2
    dx, dy = np.meshgrid(i, j)
    return np.abs(dx) + 2.0 * np.abs(dy) <= TILE_W / 2 + 2.0 * BLEED


def build_atlas(world):
    h, w = world.shape[:2]
    mask = diamond_mask()
    atlas = np.zeros((TILE_H * PERIOD, TILE_W * PERIOD, 4), dtype=np.uint8)
    cols = np.arange(TILE_W)
    rows = np.arange(TILE_H)
    for ty in range(PERIOD):
        for tx in range(PERIOD):
            # Coin haut-gauche de la tuile (tx, ty) dans le monde.
            left = (tx - ty) * (TILE_W // 2) - TILE_W // 2
            top = (tx + ty) * (TILE_H // 2) - TILE_H // 2
            cell = world[np.ix_((top + rows) % h, (left + cols) % w)]
            rgba = np.zeros((TILE_H, TILE_W, 4), dtype=np.uint8)
            rgba[..., :3] = cell
            rgba[..., 3] = np.where(mask, 255, 0)
            atlas[ty * TILE_H:(ty + 1) * TILE_H, tx * TILE_W:(tx + 1) * TILE_W] = rgba
    return atlas


def render_preview(atlas, tiles: int):
    """Assemble une carte tiles x tiles comme le jeu, pour vérifier à l'œil."""
    w = tiles * TILE_W + TILE_W
    h = tiles * TILE_H + TILE_H
    out = Image.new("RGBA", (w, h), (40, 40, 40, 255))
    img = Image.fromarray(atlas, "RGBA")
    for ty in range(tiles):
        for tx in range(tiles):
            c = (tx % PERIOD, ty % PERIOD)
            cell = img.crop((c[0] * TILE_W, c[1] * TILE_H, (c[0] + 1) * TILE_W, (c[1] + 1) * TILE_H))
            cx = (tx - ty) * (TILE_W // 2) + w // 2
            cy = (tx + ty) * (TILE_H // 2) + TILE_H // 2
            out.alpha_composite(cell, (cx - TILE_W // 2, cy - TILE_H // 2))
    return out


def main():
    root = Path(__file__).resolve().parents[2]
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--seed", type=int, default=2024)
    parser.add_argument("--out", type=Path, default=root / "assets/shared/terrain/grass_atlas.png")
    parser.add_argument("--preview", type=Path, help="écrit aussi un aperçu de carte assemblée")
    parser.add_argument("--preview-tiles", type=int, default=12)
    args = parser.parse_args()

    atlas = build_atlas(paint_world(args.seed))
    args.out.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(atlas, "RGBA").save(args.out, optimize=True)
    print(f"atlas écrit : {args.out} ({atlas.shape[1]}x{atlas.shape[0]}, {PERIOD}x{PERIOD} tuiles)")
    if args.preview:
        render_preview(atlas, args.preview_tiles).save(args.preview)
        print(f"aperçu écrit : {args.preview}")


if __name__ == "__main__":
    main()
