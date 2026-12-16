"""Les arbres au fil des saisons (#72) : feuilles d'automne, arbres nus en hiver.

    python3 -B tools/pixel-art/make_seasonal_trees.py

Part des dessins de l'arbre (tree.png, tree_notched.png, tree_leaning.png,
tree_falling.png) et écrit à côté, dans assets/shared/resources/ :
- <dessin>_autumn.png : le feuillage passe du vert au roux, couleur par
  couleur (même palette, mêmes ombres) ;
- <dessin>_winter.png : l'arbre nu. Le feuillage est effacé, puis des
  branches partent du haut du tronc vers l'emplacement de l'ancien feuillage.

La souche ne change pas. Premières versions, à retoucher dans l'atelier
(tools/pixel-editor) : relancer ce script écrase les retouches.
"""

import math
import pathlib
import random

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
RES = ROOT / "assets/shared/resources"
NAMES = ["tree", "tree_notched", "tree_leaning", "tree_falling"]

# Feuillage de l'arbre (make_tree_stages.py), du contour au plus clair
LEAVES = [(28, 42, 18), (44, 66, 32), (65, 96, 47), (95, 132, 70), (134, 173, 94), (180, 211, 138)]
AUTUMN = [(58, 30, 14), (112, 48, 20), (164, 76, 28), (206, 118, 40), (232, 164, 62), (248, 210, 122)]
TRUNK = [(116, 83, 47), (82, 54, 32), (46, 28, 16), (154, 118, 80)]
BARK_DARK = (46, 28, 16, 255)
BARK = (82, 54, 32, 255)
BARK_LIGHT = (116, 83, 47, 255)


def autumn(im):
    out = im.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            p = px[x, y]
            if p[3] and p[:3] in LEAVES:
                px[x, y] = AUTUMN[LEAVES.index(p[:3])] + (p[3],)
    return out


def winter(im, seed):
    rng = random.Random(seed)
    out = im.copy()
    px = out.load()
    leaves = []
    trunk = []
    for y in range(out.height):
        for x in range(out.width):
            p = px[x, y]
            if p[3] and p[:3] in LEAVES:
                leaves.append((x, y))
                px[x, y] = (0, 0, 0, 0)
            elif p[3] == 255 and p[:3] in TRUNK:
                trunk.append((x, y))
    if not trunk or not leaves:
        return out
    cx = sum(x for x, _ in leaves) / len(leaves)
    cy = sum(y for _, y in leaves) / len(leaves)
    # le tronc visible commence sous l'ancien feuillage : on le prolonge
    # jusqu'au cœur de la couronne, en s'affinant
    # tronc principal : la tache d'écorce qui touche le pied de l'arbre
    pool = set(trunk)
    seed_px = max(trunk, key=lambda p: p[1])
    below, todo = set([seed_px]), [seed_px]
    while todo:
        x, y = todo.pop()
        for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if n in pool and n not in below:
                below.add(n)
                todo.append(n)
    row_y = min(y for _, y in below)
    row = [x for x, y in below if y <= row_y + 1]
    tx, half = (min(row) + max(row)) / 2.0, max(1.0, (max(row) - min(row)) / 2.0)
    start = (tx + (cx - tx) * 0.5, cy + (row_y - cy) * 0.35)
    steps = int(row_y - start[1]) + 1
    for i in range(steps + 1):
        t = i / max(1, steps)
        y = int(round(row_y - (row_y - start[1]) * t))
        x0 = tx + (start[0] - tx) * t
        w = half * (1.0 - 0.45 * t)
        for xi in range(int(round(x0 - w)), int(round(x0 + w)) + 1):
            if 0 <= xi < out.width and 0 <= y < out.height:
                edge = xi <= int(round(x0 - w))
                px[xi, y] = BARK_DARK if edge else (BARK_LIGHT if xi > x0 + w * 0.4 else BARK)
    # cibles : les bords du feuillage, à 75 % du chemin, en éventail
    targets = []
    for k in range(7):
        a = math.radians(-160 + k * (140 / 6)) + rng.uniform(-0.08, 0.08)
        best = None
        for (x, y) in leaves:
            ang = math.atan2(y - cy, x - cx)
            if abs((ang - a + math.pi) % (2 * math.pi) - math.pi) < 0.12:
                d = math.hypot(x - cx, y - cy)
                if best is None or d > best[0]:
                    best = (d, x, y)
        if best:
            _, x, y = best
            targets.append((cx + (x - cx) * 0.78, cy + (y - cy) * 0.78))

    def line(a, b, width, color):
        n = int(max(abs(b[0] - a[0]), abs(b[1] - a[1])) * 2) + 1
        for i in range(n + 1):
            t = i / n
            x = a[0] + (b[0] - a[0]) * t
            y = a[1] + (b[1] - a[1]) * t
            for k in range(width):
                xi, yi = int(round(x + k)), int(round(y))
                if 0 <= xi < out.width and 0 <= yi < out.height:
                    px[xi, yi] = color
            # contour sombre à gauche
            xo = int(round(x)) - 1
            if 0 <= xo < out.width and 0 <= int(round(y)) < out.height and px[xo, int(round(y))][3] == 0:
                px[xo, int(round(y))] = BARK_DARK

    for (gx, gy) in targets:
        mid = (start[0] + (gx - start[0]) * 0.5 + rng.uniform(-2, 2), start[1] + (gy - start[1]) * 0.5)
        line(start, mid, 2, BARK)
        line(mid, (gx, gy), 1, BARK_LIGHT)
        # une brindille de chaque côté
        for side in (-1, 1):
            if rng.random() < 0.7:
                f = rng.uniform(0.55, 0.8)
                base = (mid[0] + (gx - mid[0]) * f, mid[1] + (gy - mid[1]) * f)
                twig = (base[0] + side * rng.uniform(4, 8), base[1] - rng.uniform(3, 7))
                line(base, twig, 1, BARK_LIGHT)
    return out


if __name__ == "__main__":
    for i, name in enumerate(NAMES):
        src = Image.open(RES / f"{name}.png").convert("RGBA")
        autumn(src).save(RES / f"{name}_autumn.png")
        winter(src, 72 + i).save(RES / f"{name}_winter.png")
        print("écrit", f"assets/shared/resources/{name}_autumn.png", f"{name}_winter.png")
