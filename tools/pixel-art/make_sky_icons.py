"""Icônes du ciel (#57, #58) : le soleil, la lune et les temps de la météo.

    python3 -B tools/pixel-art/make_sky_icons.py

Écrit dans assets/shared/ui/ des icônes de 32 × 32 :
- sky_sun.png, sky_moon.png : l'astre qui avance sur le cadran de l'horloge ;
- weather_<temps>.png : l'icône du temps actuel, à côté de l'horloge
  (clear, cloudy, wind, fog, rain, storm, snow, heat).

Premières versions, à retoucher dans l'atelier (tools/pixel-editor) :
relancer ce script écrase les retouches.
"""

import art_paths
import math
import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
UI = art_paths.UI
S = 32

# Nouveau style (docs/12-direction-artistique.md) : palette « Pop'n soir »,
# contour prune au lieu de brun noir.
OUTLINE = (0x5E, 0x3C, 0x4C, 255)
SUN = (0xF1, 0xB8, 0x74, 255)
SUN_LIGHT = (0xF9, 0xD7, 0x9A, 255)
SUN_DARK = (0xE0, 0x94, 0x5C, 255)
MOON = (0xF8, 0xF2, 0xFA, 255)
MOON_DARK = (0xB2, 0xA2, 0xC4, 255)
CLOUD = (0xF8, 0xF2, 0xFA, 255)
CLOUD_DARK = (0xD2, 0xC4, 0xDC, 255)
STORM_CLOUD = (0xAE, 0xA8, 0xD8, 255)
STORM_DARK = (0x8E, 0x88, 0xBD, 255)
RAIN = (0x79, 0xA2, 0xCC, 255)
BOLT = (0xF9, 0xD7, 0x9A, 255)
SNOW = (0xF8, 0xF2, 0xFA, 255)
WIND = (0xCF, 0xE2, 0xEC, 255)
HEAT = (0xE0, 0x94, 0x5C, 255)


def blank():
    return Image.new("RGBA", (S, S), (0, 0, 0, 0))


def disc(im, cx, cy, r, fill, edge=OUTLINE):
    px = im.load()
    for y in range(S):
        for x in range(S):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            if d <= r:
                px[x, y] = edge if d > r - 1.2 else fill


def shade_disc(im, cx, cy, r, light, dark):
    """Reflet clair en haut à gauche, ombre en bas à droite, dans le disque."""
    px = im.load()
    for y in range(S):
        for x in range(S):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            if d <= r - 1.2:
                dx, dy = x + 0.5 - cx, y + 0.5 - cy
                if dx + dy < -r * 0.6:
                    px[x, y] = light
                elif dx + dy > r * 0.7:
                    px[x, y] = dark


def sun(im, cx=16, cy=16, r=7, rays=True):
    if rays:
        px = im.load()
        for k in range(8):
            a = k * math.pi / 4
            for t in range(r + 2, r + 6):
                x = int(round(cx - 0.5 + math.cos(a) * t))
                y = int(round(cy - 0.5 + math.sin(a) * t))
                if 0 <= x < S and 0 <= y < S:
                    px[x, y] = SUN_DARK if t == r + 5 else SUN
    disc(im, cx, cy, r, SUN)
    shade_disc(im, cx, cy, r, SUN_LIGHT, SUN_DARK)


def moon(im):
    disc(im, 16, 16, 10, MOON)
    px = im.load()
    # croissant : on creuse un disque décalé
    for y in range(S):
        for x in range(S):
            if math.hypot(x + 0.5 - 21, y + 0.5 - 12) <= 8.5:
                px[x, y] = (0, 0, 0, 0)
    # contour du creux
    for y in range(S):
        for x in range(S):
            if px[x, y][3] and px[x, y] != OUTLINE:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < S and 0 <= ny < S and px[nx, ny][3] == 0:
                        px[x, y] = OUTLINE
                        break
    for (x, y) in ((10, 14), (11, 19), (13, 22), (8, 18)):
        if px[x, y] == MOON:
            px[x, y] = MOON_DARK


def cloud(im, ox=0, oy=0, fill=CLOUD, dark=CLOUD_DARK):
    """Un nuage : trois bosses et une base plate."""
    parts = [(11, 18, 6), (18, 15, 7), (24, 19, 5)]
    px = im.load()
    inside = set()
    for y in range(S):
        for x in range(S):
            for cx, cy, r in parts:
                if math.hypot(x + 0.5 - cx - ox, y + 0.5 - cy - oy) <= r and y <= 23 + oy:
                    inside.add((x, y))
    for (x, y) in inside:
        edge = any((x + dx, y + dy) not in inside for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if edge:
            px[x, y] = OUTLINE
        elif y >= 20 + oy:
            px[x, y] = dark
        else:
            px[x, y] = fill


def drops(im, color, cells, length=3):
    px = im.load()
    for (x, y) in cells:
        for t in range(length):
            if 0 <= x - t // 2 < S and 0 <= y + t < S:
                px[x - t // 2, y + t] = color


def make():
    out = {}
    im = blank(); sun(im); out["sky_sun"] = im
    im = blank(); moon(im); out["sky_moon"] = im
    im = blank(); sun(im); out["weather_clear"] = im
    im = blank(); sun(im, 11, 11, 6, rays=True); cloud(im, 2, 2); out["weather_cloudy"] = im
    im = blank()
    px = im.load()
    for row, (x0, x1) in ((9, (4, 24)), (16, (8, 29)), (23, (3, 20))):
        for x in range(x0, x1):
            px[x, row] = WIND
            px[x, row + 1] = OUTLINE if x % 7 == 0 else CLOUD_DARK
        px[x1, row - 1] = WIND
        px[x1 + 1, row - 2] = WIND
    out["weather_wind"] = im
    im = blank()
    px = im.load()
    for i, row in enumerate((8, 13, 18, 23)):
        for x in range(3 + (i % 2) * 3, 29 - (i % 2) * 2):
            px[x, row] = (0xE8, 0xDE, 0xF0, 255)
            px[x, row + 1] = (0xD2, 0xC4, 0xDC, 255)
    out["weather_fog"] = im
    im = blank(); cloud(im, 0, -5); drops(im, RAIN, [(9, 21), (15, 23), (21, 21), (12, 27), (19, 27)]); out["weather_rain"] = im
    im = blank(); cloud(im, 0, -5, STORM_CLOUD, STORM_DARK)
    px = im.load()
    for (x, y) in ((17, 19), (16, 20), (15, 21), (14, 22), (15, 22), (16, 22), (17, 22), (16, 23), (15, 24), (14, 25), (13, 26)):
        px[x, y] = BOLT
    drops(im, RAIN, [(8, 21), (23, 21), (21, 26)])
    out["weather_storm"] = im
    im = blank(); cloud(im, 0, -5)
    px = im.load()
    for (x, y) in ((9, 22), (16, 25), (23, 22), (12, 28), (20, 28)):
        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
            px[x + dx, y + dy] = SNOW if (dx, dy) != (0, 0) else CLOUD_DARK
    out["weather_snow"] = im
    im = blank(); sun(im, 16, 12, 6, rays=True)
    px = im.load()
    for row in (22, 26):
        for x in range(5, 28):
            y = row + int(round(math.sin(x * 0.8) * 1.2))
            px[x, y] = HEAT
    out["weather_heat"] = im
    return out


if __name__ == "__main__":
    for name, im in make().items():
        im.save(UI / f"{name}.png")
        print("écrit", f"assets/shared/ui/{name}.png")
