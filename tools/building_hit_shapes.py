"""Zones de clic des bâtiments au nouveau style : la silhouette du dessin.

    python3 -B tools/building_hit_shapes.py

Jusqu'ici, la zone de clic d'un bâtiment était l'enveloppe convexe de son
dessin : derrière un grand toit pointu (ou un mât), elle débordait sur le
terrain vide, si bien qu'un clic à côté du toit sélectionnait le bâtiment,
et qu'un personnage posté là le rendait transparent pour rien.

Ce script suit plutôt la silhouette : pour chaque colonne de pixels, le
plus haut et le plus bas des pixels opaques (de tous les dessins qui
partagent la zone : intact, négligé, endommagé, en feu, version ennemie),
puis simplifie ce contour sans s'écarter de plus de EPSILON pixel. Le
polygone obtenu (pas forcément convexe) est réécrit en place dans le
script du bâtiment. tests/test_click_zones.gd vérifie qu'il couvre bien
tous les pixels opaques.

À relancer après avoir redessiné un bâtiment (make_<nom>_v2.py).
"""

import pathlib
import re
import sys

import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools/pixel-art"))
import art_paths  # noqa: E402  (où sont rangés les dessins)

B = art_paths.BUILDINGS
EPSILON = 1.4    # écart maximal du contour simplifié, en pixels du dessin (le
# test mesure depuis le centre des pixels, à 0,5 du bord : il reste sous sa
# tolérance d’un pixel)
PER_LINE = 5     # sommets par ligne dans le script


def states(*names, extra=("_damaged", "_burning")):
    out = []
    for n in names:
        out.append(B + n + ".png")
        out += [B + n + s + ".png" for s in extra]
    return out


# (script, constante, dessins)
SHAPES = [
    ("town_center", "HIT_SPRITE", states("town_center", extra=("_neglected", "_damaged", "_burning"))),
    ("town_center", "HIT_RUIN", [B + "town_center_ruin.png"]),
    ("house", "HIT_SPRITE", states("house", extra=("_neglected", "_damaged", "_burning"))),
    ("house", "HIT_RUIN", [B + "house_ruin.png"]),
    ("house", "HIT_STONE", states("house_stone", extra=("_neglected", "_damaged", "_burning"))),
    ("house", "HIT_STONE_RUIN", [B + "house_stone_ruin.png"]),
    ("barracks", "HIT_SPRITE", states("barracks", "enemy_barracks")),
    ("barracks", "HIT_RUIN", [B + "barracks_ruin.png", B + "enemy_barracks_ruin.png"]),
    ("barracks", "HIT_STONE", states("barracks_stone")),
    ("barracks", "HIT_STONE_RUIN", [B + "barracks_stone_ruin.png"]),
    ("stable", "HIT_SPRITE", states("stable", "enemy_stable")),
    ("stable", "HIT_RUIN", [B + "stable_ruin.png", B + "enemy_stable_ruin.png"]),
    ("stable", "HIT_STONE", states("stable_stone")),
    ("stable", "HIT_STONE_RUIN", [B + "stable_stone_ruin.png"]),
    ("hospital", "HIT_SPRITE", states("hospital")),
    ("hospital", "HIT_RUIN", [B + "hospital_ruin.png"]),
    ("camp", "HIT_SPRITE", states("lumber_camp", "mining_camp")),
    ("camp", "HIT_RUIN", [B + "lumber_camp_ruin.png", B + "mining_camp_ruin.png"]),
    ("shelter", "HIT_SPRITE", states("shelter")),
    ("shelter", "HIT_RUIN", [B + "shelter_ruin.png"]),
    ("witch_hut", "HIT_SPRITE", states("witch_hut")),
    ("witch_hut", "HIT_RUIN", [B + "witch_hut_ruin.png"]),
]


def read_vec(text, name):
    m = re.search(rf"const\s+{name}\s*:[^=]*=\s*Vector2\(\s*([-\d.]+)\s*,\s*([-\d.]+)\s*\)", text)
    return (float(m.group(1)), float(m.group(2))) if m else None


def node_offset(text, size):
    """Décalage pixel → coordonnées du nœud : -taille/2 + SPRITE_OFFSET, ou
    -ANCHOR quand le script donne CANVAS et ANCHOR."""
    anchor = read_vec(text, "ANCHOR")
    if anchor is not None:
        return (-anchor[0], -anchor[1])
    off = read_vec(text, "SPRITE_OFFSET")
    return (-size[0] / 2 + off[0], -size[1] / 2 + off[1])


def silhouette(paths):
    alpha = None
    for p in paths:
        a = np.array(Image.open(ROOT / p).convert("RGBA"))[..., 3] >= 128
        alpha = a if alpha is None else (alpha | a)
    cols = np.nonzero(alpha.any(axis=0))[0]
    x0, x1 = int(cols.min()), int(cols.max())
    top, bot = [], []
    last = None
    for x in range(x0, x1 + 1):
        ys = np.nonzero(alpha[:, x])[0]
        if len(ys) == 0:   # colonne vide au milieu : on reprend la voisine
            t, b = last
        else:
            t, b = int(ys.min()), int(ys.max()) + 1
        last = (t, b)
        top.append(t)
        bot.append(b)
    upper = []
    for i, x in enumerate(range(x0, x1 + 1)):
        upper += [(x, top[i]), (x + 1, top[i])]
    lower = []
    for i, x in reversed(list(enumerate(range(x0, x1 + 1)))):
        lower += [(x + 1, bot[i]), (x, bot[i])]
    # le contour simplifié doit couvrir tous les pixels (là où il est très
    # fin, le haut et le bas simplifiés pourraient se croiser) : sinon, on
    # simplifie moins
    eps = EPSILON
    while True:
        poly = simplify(upper, eps) + simplify(lower, eps)
        if eps < 0.3 or covers(poly, alpha):
            return poly, alpha.shape[::-1]
        eps *= 0.7


def covers(poly, alpha):
    """Vrai si tous les centres de pixels opaques sont dans le polygone, ou
    à moins d'un demi-pixel de son bord (règle pair-impair, comme Godot)."""
    ys, xs = np.nonzero(alpha)
    px, py = xs + 0.5, ys + 0.5
    inside = np.zeros(len(px), bool)
    n = len(poly)
    near = np.zeros(len(px), bool)
    for i in range(n):
        (x1, y1), (x2, y2) = poly[i], poly[(i + 1) % n]
        cond = (y1 > py) != (y2 > py)
        xin = x1 + (py - y1) * (x2 - x1) / ((y2 - y1) if y2 != y1 else 1e-9)
        inside ^= cond & (px < xin)
        dx, dy = x2 - x1, y2 - y1
        L = dx * dx + dy * dy
        t = np.clip(((px - x1) * dx + (py - y1) * dy) / (L if L else 1.0), 0, 1)
        near |= np.hypot(px - (x1 + t * dx), py - (y1 + t * dy)) < 0.6
    return bool(np.all(inside | near))


def simplify(chain, eps):
    """Douglas-Peucker sur une ligne ouverte."""
    if len(chain) <= 2:
        return list(chain)
    a, b = np.array(chain[0], float), np.array(chain[-1], float)
    pts = np.array(chain, float)
    d = b - a
    n = np.hypot(*d)
    if n == 0:
        dist = np.hypot(*(pts - a).T)
    else:
        dist = np.abs(d[0] * (pts[:, 1] - a[1]) - d[1] * (pts[:, 0] - a[0])) / n
    i = int(np.argmax(dist))
    if dist[i] <= eps:
        return [chain[0], chain[-1]]
    left = simplify(chain[: i + 1], eps)
    return left[:-1] + simplify(chain[i:], eps)


def gd_array(points):
    items = ["Vector2(%.1f, %.1f)" % p for p in points]
    lines = [", ".join(items[i:i + PER_LINE]) for i in range(0, len(items), PER_LINE)]
    return "[" + ",\n\t".join(lines) + "]"


def main():
    for script, const, paths in SHAPES:
        gd = ROOT / "scenes/entities" / (script + ".gd")
        text = gd.read_text(encoding="utf-8")
        poly, size = silhouette(paths)
        ox, oy = node_offset(text, size)
        # supprime les sommets en double consécutifs
        pts = []
        for x, y in poly:
            q = (x + ox, y + oy)
            if not pts or pts[-1] != q:
                pts.append(q)
        if pts[0] == pts[-1]:
            pts.pop()
        pat = re.compile(rf"const {const}: Array\[Vector2\] = \[.*?\]", re.S)
        if not pat.search(text):
            raise SystemExit(f"{const} introuvable dans {gd}")
        text = pat.sub(lambda m: f"const {const}: Array[Vector2] = {gd_array(pts)}", text, count=1)
        gd.write_text(text, encoding="utf-8")
        print(f"{script}.gd {const} : {len(pts)} sommets")


if __name__ == "__main__":
    main()
