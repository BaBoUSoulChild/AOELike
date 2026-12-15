"""États de dégâts du Town Center (#45), tirés de son dessin (town_center.png).

    python3 tools/pixel-art/make_town_center_damage.py [--sheet APERCU.png]

Écrit dans assets/shared/buildings/ :
- town_center_damaged.png : tuiles arrachées sur le toit, fissures dans les murs ;
- town_center_burning.png : trous plus grands, suie autour (le jeu ajoute
  les flammes par-dessus, aux places FIRE_SPOTS) ;
- town_center_ruin.png : il ne reste que le soubassement de pierre et le bas
  des murs, noircis, avec des gravats et des poutres calcinées ;
- fire.png : les flammes, une bande de 4 images (FIRE_FRAME × 4), en boucle.

Les trois états gardent la taille et l'ancrage de town_center.png (220 × 250).
Premières versions, à retoucher dans l'atelier (tools/pixel-editor) ;
relancer ce script écrase les retouches.
"""

import math
import pathlib
import random
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets/shared/buildings"

ROOF = {(154, 64, 42), (192, 88, 58), (110, 42, 30), (132, 52, 36), (168, 74, 48), (90, 34, 24), (58, 22, 16)}
PLASTER = {(212, 192, 154), (168, 148, 110)}
STONE = {(110, 106, 98), (156, 149, 138), (201, 194, 180), (179, 171, 156), (94, 90, 84), (138, 132, 122), (60, 58, 52)}
OUTLINE = (30, 22, 16, 255)
HOLE = (42, 26, 18, 255)
HOLE_EDGE = (90, 34, 24, 255)
RAFTER = (106, 66, 34, 255)
LOOSE_TILE = (192, 88, 58, 255)
CHAR = (42, 32, 24, 255)
FLOOR = [(60, 58, 52, 255), (48, 40, 32, 255), (74, 66, 58, 255)]
RUBBLE = [(110, 106, 98, 255), (156, 149, 138, 255), (154, 64, 42, 255), (94, 90, 84, 255), (132, 52, 36, 255)]
SHADOW = (30, 24, 18, 95)

## Trous du toit (centre x, y en pixels du dessin, demi-largeur) : les
## flammes de l'état « en feu » sortent des trois premiers (FIRE_SPOTS du jeu).
HOLES = [(62, 104, 11), (152, 112, 10), (112, 136, 9), (182, 122, 7), (126, 50, 6)]
FIRE_SPOTS = HOLES[:3]
## Fissures (départ x, y, longueur, direction générale en degrés).
CRACKS = [(40, 126, 18, 80), (88, 148, 16, 100), (160, 154, 18, 70), (196, 138, 14, 110),
          (60, 174, 14, 60), (150, 188, 16, 120), (30, 163, 12, 90), (120, 172, 14, 80),
          (178, 176, 12, 100)]
CRACK_LIGHT = (232, 216, 184, 255)
FIRE_FRAME = (20, 28)


def rgb(c):
    return c[:3]


def holes(img, rng, grow=0):
    """Tuiles arrachées : un trou irrégulier (plusieurs ovales), deux chevrons
    dans le sens de la pente, un bord de tuiles cassées, des tuiles tombées."""
    px = img.load()
    w, h = img.size
    for cx, cy, r in HOLES:
        r += grow
        blobs = [(cx, cy, r, r * 0.55)] + [
            (cx + rng.randint(-r // 2, r // 2), cy + rng.randint(-2, 2), r * rng.uniform(0.5, 0.8), r * 0.4)
            for _ in range(2)]
        slope = -0.5 if cx < 110 else 0.5  # les chevrons descendent la pente du toit

        def depth(x, y):
            return min(((x - bx) / bw) ** 2 + ((y - by) / bh) ** 2 for bx, by, bw, bh in blobs)

        for y in range(int(cy - r), int(cy + r + 1)):
            for x in range(int(cx - 2 * r), int(cx + 2 * r + 1)):
                if not (0 <= x < w and 0 <= y < h) or rgb(px[x, y]) not in ROOF:
                    continue
                d = depth(x, y) + rng.uniform(-0.15, 0.15)
                if d <= 0.85:
                    # deux chevrons parallèles à la pente
                    k = (y - cy) - slope * (x - cx)
                    px[x, y] = RAFTER if abs(abs(k) - r * 0.3) < 0.6 else HOLE
                elif d <= 1.3:
                    px[x, y] = HOLE_EDGE
        # quelques tuiles tombées sous le trou
        for _ in range(4):
            x = cx + rng.randint(-r, r)
            y = int(cy + r * 0.55 + rng.randint(2, 6))
            if 0 <= x < w - 1 and 0 <= y < h and rgb(px[x, y]) in ROOF:
                px[x, y] = LOOSE_TILE
                px[x + 1, y] = HOLE_EDGE


def cracks(img, rng):
    """Fissures : une ligne sombre qui descend en zigzag, avec une branche, et
    un liseré clair à côté pour qu'elle se lise sur le crépi."""
    px = img.load()
    w, h = img.size

    def walk(x, y, a, length, branch):
        for i in range(length):
            ix, iy = int(round(x)), int(round(y))
            if 0 <= ix < w - 1 and 0 <= iy < h and (rgb(px[ix, iy]) in PLASTER or rgb(px[ix, iy]) in STONE):
                px[ix, iy] = OUTLINE
                if rgb(px[ix + 1, iy]) in PLASTER:
                    px[ix + 1, iy] = CRACK_LIGHT
            if branch and i == length // 2:
                walk(x, y, a + rng.choice((-0.9, 0.9)), length // 2, False)
            a += rng.uniform(-0.7, 0.7)
            x += math.cos(a)
            y += abs(math.sin(a)) + 0.2  # une fissure descend

    for x0, y0, length, angle in CRACKS:
        walk(float(x0), float(y0), math.radians(angle), length, True)


def soot(img, radius=11):
    px = img.load()
    w, h = img.size
    for cx, cy, r in HOLES:
        for y in range(cy - radius, cy + radius + 1):
            for x in range(cx - radius - 4, cx + radius + 5):
                if 0 <= x < w and 0 <= y < h and px[x, y][3] == 255:
                    d = math.hypot((x - cx) / 1.4, (y - cy))
                    if d < radius:
                        k = 0.55 + 0.45 * d / radius
                        c = px[x, y]
                        px[x, y] = (int(c[0] * k), int(c[1] * k), int(c[2] * k), 255)


def ruin(tc, rng):
    w, h = tc.size
    src = tc.load()
    out = Image.new("RGBA", tc.size, (0, 0, 0, 0))
    px = out.load()
    bottom = {}
    for x in range(w):
        ys = [y for y in range(h) if src[x, y][3] == 255]
        if ys:
            bottom[x] = max(ys)
    # hauteur gardée, colonne par colonne : le soubassement et le bas des murs,
    # ébréchés (bruit lissé)
    noise = [rng.uniform(0, 1) for _ in range(w // 6 + 3)]
    keep = {}
    for x in bottom:
        t = x / 6.0
        i = int(t)
        f = t - i
        n = noise[i] * (1 - f) + noise[i + 1] * f
        keep[x] = 30 + int(n * 16) + rng.randint(0, 2)
    # le sol intérieur, vu par-dessus les murs : le losange de l'emprise,
    # remonté à la hauteur la plus basse des murs ; les murs passent devant
    lift = 30
    L, B, R, T = (6, 162 - lift), (110, 215 - lift), (214, 160 - lift), (110, 107 - lift)
    cx, cy = (L[0] + R[0]) / 2, (T[1] + B[1]) / 2
    hx, hy = (R[0] - L[0]) / 2, (B[1] - T[1]) / 2
    for y in range(T[1], B[1] + 1):
        for x in range(L[0], R[0] + 1):
            if abs(x - cx) / hx + abs(y - cy) / hy <= 1.0:
                r = rng.random()
                px[x, y] = FLOOR[0] if r < 0.82 else (FLOOR[1] if r < 0.94 else FLOOR[2])
    # murs du fond, bas et ébréchés, le long des deux bords du haut
    for (ax, ay), (bx, by) in ((L, T), (T, R)):
        steps = int(abs(bx - ax))
        for i in range(steps + 1):
            x = int(ax + (bx - ax) * i / steps)
            y = int(ay + (by - ay) * i / steps)
            hgt = 4 + int(6 * (0.5 + 0.5 * math.sin(i * 0.37))) + rng.randint(0, 1)
            for k in range(hgt):
                px[x, y - k] = OUTLINE if k == hgt - 1 else ((138, 132, 122, 255) if k > hgt - 3 else (94, 90, 84, 255))
    # tas de gravats : pierres claires dessus, sombres dessous, contour en bas
    for hx0, hy0, rw, rh in ((70, 140, 14, 7), (140, 126, 16, 8), (112, 160, 12, 6), (176, 146, 10, 5), (92, 112, 11, 5)):
        for y in range(hy0 - rh - 1, hy0 + rh + 2):
            for x in range(hx0 - rw - 1, hx0 + rw + 2):
                d = ((x - hx0) / rw) ** 2 + ((y - hy0) / rh) ** 2 + rng.uniform(-0.12, 0.12)
                if d <= 1.0:
                    up = (y - hy0) / rh
                    pal = [(138, 132, 122, 255), (110, 106, 98, 255), (132, 52, 36, 255)] if up < -0.2 else (
                        [(110, 106, 98, 255), (94, 90, 84, 255), (110, 42, 30, 255)] if up < 0.4
                        else [(74, 70, 64, 255), (60, 58, 52, 255)])
                    px[x, y] = rng.choice(pal)
                elif d <= 1.25 and y > hy0:
                    px[x, y] = OUTLINE
    # poutres calcinées encore debout
    for x, y, hgt in ((48, 134, 22), (150, 120, 17), (110, 100, 26), (180, 136, 12)):
        for k in range(hgt):
            for dx in (0, 1):
                px[x + dx, y - k] = CHAR if k < hgt - 1 else OUTLINE
            px[x - 1, y - k] = OUTLINE
            px[x + 2, y - k] = OUTLINE
    for x, yb in bottom.items():
        for y in range(yb - keep[x], yb + 1):
            c = src[x, y]
            if c[3] != 255:
                continue
            if rgb(c) in PLASTER or rgb(c) in ROOF:
                c = (int(c[0] * 0.55), int(c[1] * 0.5), int(c[2] * 0.45), 255)  # noirci
            px[x, y] = c
        top = yb - keep[x]
        if px[x, top][3] == 255:
            px[x, top] = OUTLINE
    # gravats au pied des murs
    for _ in range(70):
        x = rng.randint(8, 212)
        if x not in bottom:
            continue
        y = bottom[x] + rng.randint(-2, 4)
        if 0 <= y < h and px[x, y][3] == 0:
            px[x, y] = rng.choice(RUBBLE)
    # ombre réduite : seulement près de ce qui reste
    opaque = {(x, y) for x in range(w) for y in range(h) if px[x, y][3] == 255}
    near = set()
    for x, y in opaque:
        for dy in range(0, 9):
            for dx in range(0, 9):
                near.add((x + dx, y + dy))
    for x in range(w):
        for y in range(h):
            if src[x, y] == SHADOW and px[x, y][3] == 0 and (x, y) in near:
                px[x, y] = SHADOW
    return out


def flames(rng):
    fw, fh = FIRE_FRAME
    strip = Image.new("RGBA", (fw * 4, fh), (0, 0, 0, 0))
    px = strip.load()
    colors = [(150, 30, 10, 255), (214, 70, 20, 255), (244, 140, 32, 255), (255, 214, 90, 255), (255, 246, 200, 255)]
    for f in range(4):
        phase = f * math.pi / 2
        for y in range(fh):
            v = 1.0 - y / (fh - 1)  # 0 en bas, 1 en haut
            for x in range(fw):
                u = (x - fw / 2 + 0.5) / (fw / 2)
                # trois langues qui ondulent
                tongue = max(
                    0.0,
                    1.0 - abs(u - 0.35 * math.sin(phase + v * 4.0)) * (1.2 + v * 2.2),
                )
                side = max(
                    0.0,
                    0.8 - abs(u - 0.55 + 0.15 * math.sin(phase * 1.3 + v * 5.0)) * (2.4 + v * 3.0),
                    0.8 - abs(u + 0.55 + 0.15 * math.cos(phase * 1.1 + v * 5.0)) * (2.4 + v * 3.0),
                )
                heat = max(tongue, side) * (1.15 - v * 0.95) + rng.uniform(-0.06, 0.06)
                if heat > 0.18:
                    level = min(4, int((heat - 0.18) / 0.17))
                    px[f * fw + x, y] = colors[level]
    return strip


def main():
    rng = random.Random(45)
    tc = Image.open(OUT / "town_center.png").convert("RGBA")

    damaged = tc.copy()
    holes(damaged, rng)
    cracks(damaged, rng)
    damaged.save(OUT / "town_center_damaged.png")

    burning = tc.copy()
    holes(burning, rng, grow=3)
    cracks(burning, rng)
    soot(burning)
    burning.save(OUT / "town_center_burning.png")

    ruined = ruin(tc, rng)
    ruined.save(OUT / "town_center_ruin.png")

    fire = flames(rng)
    fire.save(OUT / "fire.png")

    if "--sheet" in sys.argv:
        out = pathlib.Path(sys.argv[sys.argv.index("--sheet") + 1])
        sheet = Image.new("RGBA", (220 * 4, 250), (88, 138, 60, 255))
        for i, im in enumerate([tc, damaged, burning, ruined]):
            sheet.alpha_composite(im, (220 * i, 0))
        fw, fh = FIRE_FRAME
        for k, (cx, cy, _r) in enumerate(FIRE_SPOTS):
            frame = fire.crop((fw * (k % 4), 0, fw * (k % 4) + fw, fh))
            sheet.alpha_composite(frame, (440 + cx - fw // 2, cy - fh + 4))
        for f in range(4):
            sheet.alpha_composite(fire.crop((fw * f, 0, fw * f + fw, fh)), (660 + 10 + f * (fw + 4), 6))
        sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST).save(out)
    print("ok")


if __name__ == "__main__":
    main()
