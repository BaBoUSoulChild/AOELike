#!/usr/bin/env python3
"""La carte du monde du mode Histoire (#270) : la terre d'Ewen au sud-ouest,
la grande mer, Port-Héron et sa vase au nord-est, et des îles dans la brume
pour la suite. Un fond peint de 480 × 270, montré à l'échelle 2 ; les noms, la
route et le navire sont dessinés par le jeu (scenes/ui/world_map.gd), aux
places de resources/monde.cfg.

    python3 -B tools/pixel-art/make_world_map.py [--sheet /tmp/carte.png]
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "shared" / "ui"
W, H = 480, 270
SEED = 270

SEA = [(103, 141, 190), (121, 162, 204), (142, 180, 214), (163, 196, 222)]
FOAM = (232, 242, 248)
SAND = (243, 220, 170)
GRASS = [(127, 176, 138), (150, 200, 140), (178, 218, 150)]
COLD = [(120, 136, 140), (143, 160, 158), (168, 182, 174)]
MUD = [(134, 112, 104), (156, 134, 120)]
PRUNE = (90, 66, 80)


def noise(cells, rng):
    """Un bruit doux : une petite grille, agrandie en bicubique."""
    small = (rng.random((cells * H // W + 2, cells)) * 255).astype(np.uint8)
    return np.asarray(Image.fromarray(small).resize((W, H), Image.BICUBIC), np.float32) / 255.0


class Canvas:
    def __init__(self):
        self.a = np.zeros((H, W, 3), np.uint8)

    def dot(self, x, y, c):
        if 0 <= x < W and 0 <= y < H:
            self.a[int(y), int(x)] = c

    def rows(self, x, y, art, colors):
        """Un petit dessin écrit lettre par lettre ; '.' : rien."""
        for dy, line in enumerate(art):
            for dx, ch in enumerate(line):
                if ch != '.':
                    self.dot(x + dx, y + dy, colors[ch])


HOUSE = [
    "...kkk...",
    "..krrRk..",
    ".krrrRRk.",
    "krrrrRRRk",
    ".kwwwsSk.",
    ".kwdwswk.",
    ".kwdwssk.",
    "..kkkkk..",
]
HALL = [
    ".....kkk.....",
    "....krrRk....",
    "...krrrRRk...",
    "..krrrrRRRk..",
    ".krrrrrRRRRk.",
    "krrrrrrRRRRRk",
    ".kwwwwwsssSk.",
    ".kwbwbwsbsbk.",
    ".kwwdwwsssSk.",
    ".kwwdwwsssSk.",
    "..kkkkkkkkk..",
]
TREE = [
    "..kkk..",
    ".kGGgk.",
    "kGGggdk",
    "kGggddk",
    ".kgddk.",
    "..ktk..",
    "..ktk..",
]
RUIN = [
    "k...k..k.",
    "ws.kwk.wk",
    "wsskwsswk",
    "kwswwsSsk",
    ".kkkkkkk.",
]
WAVE = ["..ff....ff..", ".f..f..f..f.", "f....ff....f"]


def palette(roof, dark, wall=(250, 240, 220), shade=(216, 196, 190)):
    return {'k': PRUNE, 'r': roof, 'R': dark, 'w': wall, 's': shade, 'S': tuple(int(v * .88) for v in shade),
            'd': (140, 95, 92), 'b': (121, 162, 204)}


def paint():
    rng = np.random.default_rng(SEED)
    y, x = np.mgrid[0:H, 0:W].astype(np.float32)
    wob = (noise(14, rng) - .5) * 46 + (noise(40, rng) - .5) * 18
    fine = noise(120, rng)
    c = Canvas()
    # la mer, plus claire près des côtes
    warm = 118 - np.hypot((x - 40) * .72, (y - 262) * .92) + wob            # la terre d'Ewen
    cold = 96 - np.hypot((x - 456) * .78, (y - 8) * 1.0) + wob              # celle de Port-Héron
    isle = np.maximum(15 - np.hypot(x - 196, (y - 224) * 1.35), 11 - np.hypot(x - 232, (y - 196) * 1.35)) + wob * .12
    land = np.maximum(np.maximum(warm, isle), cold)
    depth = np.clip((-land) / 26, 0, 3).astype(int)
    sea = np.array(SEA, np.uint8)[3 - depth]
    band = (fine > .62) & (depth > 1)
    sea[band] = SEA[1]
    c.a[:] = sea
    c.a[(land > -3) & (land <= 0)] = FOAM
    # les terres
    for field, ramp, shore in ((np.maximum(warm, isle), GRASS, SAND), (cold, COLD, MUD[1])):
        on = field > 0
        level = np.clip(field / 34 + (fine - .5) * 1.1, 0, 2).astype(int)
        c.a[on] = np.array(ramp, np.uint8)[level][on]
        c.a[on & (field < 4)] = shore
    # la vase de Port-Héron : large, avec des flaques
    wide = (cold > 0) & (cold < 17)
    c.a[wide] = MUD[0]
    c.a[wide & (fine > .5)] = MUD[1]
    c.a[wide & (fine > .74)] = SEA[2]
    # un liseré sombre sous les côtes
    edge = (land > 0) & (np.roll(land, -1, 0) <= 0)
    c.a[edge] = (np.array(c.a[edge], np.float32) * .78).astype(np.uint8)
    # des vagues dessinées, loin des terres
    for _ in range(26):
        wx, wy = int(rng.integers(10, W - 24)), int(rng.integers(10, H - 14))
        if land[wy, wx] < -22 and land[wy, min(W - 1, wx + 12)] < -22:
            c.rows(wx, wy, WAVE, {'f': SEA[3]})
    # les forêts
    green = {'k': (70, 96, 92), 'G': (190, 226, 158), 'g': (134, 190, 138), 'd': (95, 144, 122), 't': (140, 95, 92)}
    pine = {'k': (78, 88, 100), 'G': (168, 186, 184), 'g': (126, 148, 152), 'd': (100, 118, 128), 't': (110, 88, 92)}
    spots = sorted(((int(rng.integers(0, H - 8)), int(rng.integers(0, W - 8))) for _ in range(420)))
    for ty, tx in spots:
        clear = min(np.hypot(tx - 80, ty - 210), np.hypot(tx - 404, ty - 46), np.hypot(tx - 40, ty - 158) + 12)
        if clear < 36:
            continue
        if warm[ty + 6, tx + 3] > 9:
            c.rows(tx, ty, TREE, green)
        elif cold[ty + 6, tx + 3] > 24:
            c.rows(tx, ty, TREE, pine)
    # la ville d'Ewen
    lilac, pink = palette((184, 176, 230), (146, 138, 200)), palette((240, 160, 165), (206, 122, 138))
    for hx, hy in ((58, 192), (74, 188), (92, 192), (52, 206), (100, 205), (62, 220), (88, 220)):
        c.rows(hx, hy, HOUSE, lilac)
    c.rows(74, 201, HALL, pink)
    # les ruines des pillards, au nord
    c.rows(34, 154, RUIN, palette(PRUNE, PRUNE, (190, 176, 180), (150, 134, 146)))
    c.rows(46, 158, RUIN, palette(PRUNE, PRUNE, (190, 176, 180), (150, 134, 146)))
    # Port-Héron : des toits d'ardoise serrés, au bord de la vase
    slate = palette((132, 144, 164), (100, 112, 136), (232, 228, 222), (196, 192, 196))
    for hx, hy in ((386, 34), (400, 28), (418, 32), (382, 48), (420, 48), (392, 60), (410, 62)):
        c.rows(hx, hy, HOUSE, slate)
    c.rows(398, 41, HALL, slate)
    # des îles dans la brume, pour plus tard
    for mx, my, r in ((370, 210, 30), (170, 52, 24), (300, 246, 18)):
        d = np.hypot(x - mx, (y - my) * 1.6) + (fine - .5) * 16 + wob * .3
        fog = d < r
        mix = np.clip((r - d) / r, 0, 1)[..., None] * .75
        tint = np.array((214, 208, 226), np.float32)
        c.a[fog] = (c.a[fog] * (1 - mix[fog]) + tint * mix[fog]).astype(np.uint8)
    return Image.fromarray(c.a)


def main():
    img = paint()
    img.save(OUT / "carte_monde.png")
    if "--sheet" in sys.argv:
        img.resize((W * 2, H * 2), Image.NEAREST).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
