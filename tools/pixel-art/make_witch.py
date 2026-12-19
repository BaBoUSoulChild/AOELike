#!/usr/bin/env python3
"""Dessine les premières versions des images de la sorcière (#78).

La sorcière part des dessins du villageois (repos, marche, attaque, mort,
charges, portrait), recolorés pour qu'on la reconnaisse au premier coup
d'œil :

- la tunique verte devient une robe violet sombre ;
- un chapeau pointu, un peu tordu, coiffe la tête ;
- le fer de la hache devient la pierre verte qui luit au bout de son bâton.

Ce sont des ébauches : elles se retouchent ensuite dans l'atelier de dessin
(tools/pixel-editor), comme les autres dessins.

Usage (depuis la racine du repo) :
    python3 -B tools/pixel-art/make_witch.py          # écrit dans assets/shared
    python3 -B tools/pixel-art/make_witch.py --out d  # écrit dans le dossier d

Dépendance : Pillow.

REMPLACÉ par make_humans_v2.py (nouveau style), gardé pour mémoire.
ATTENTION : ce script part des anciens dessins du villageois,
en grand. Depuis make_humans_v2.py, ces dessins
sont réduits à leur taille d'affichage : relancer ce script tel quel donnerait
des personnages trop petits. Ne pas le relancer avant de le passer au nouveau
style.
"""
import argparse
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
UNITS = ROOT / "assets/shared/units"
UI = ROOT / "assets/shared/ui"
FW = 64  # largeur d'une image dans les bandes
DIRS = ["e", "se", "s", "sw", "w", "nw", "n", "ne"]

# Tunique du villageois -> robe violet sombre (même ombrage)
TUNIC = [(38, 56, 28), (76, 110, 58), (110, 154, 78), (148, 192, 104), (182, 216, 138)]
ROBE = [(26, 16, 36), (52, 32, 70), (78, 50, 102), (106, 72, 134), (138, 104, 164)]
# Fer de la hache -> pierre verte du bâton
AXE_GREYS = {(58, 58, 66), (122, 122, 130), (176, 176, 176), (228, 228, 232)}
ORB_DARK = (40, 96, 44)
ORB_MID = (96, 196, 88)
ORB_LIGHT = (200, 248, 170)
# La peau et les cheveux du villageois : où est la tête
HEAD = {(217, 162, 115), (168, 112, 74), (240, 199, 154), (85, 51, 26), (51, 32, 15), (94, 58, 36)}
HAT = (30, 20, 40)
HAT_MID = (56, 38, 74)
HAT_BAND = (150, 120, 60)


def recolor(img: Image.Image, hat: bool = True, orb: bool = True, portrait: bool = False) -> Image.Image:
    img = img.convert("RGBA")
    out = img.copy()
    px = out.load()
    w, h = img.size
    step = FW if w % FW == 0 else w
    for x0 in range(0, w, step):
        fw = min(step, w - x0)
        for x in range(x0, x0 + fw):
            for y in range(h):
                r, g, b, a = px[x, y]
                if a > 0 and (r, g, b) in TUNIC:
                    px[x, y] = ROBE[TUNIC.index((r, g, b))] + (a,)
        if orb:
            _orb(px, x0, fw, h)
        if hat:
            _hat(px, x0, fw, h, portrait)
    return out


def _bbox(px, x0, fw, h):
    xs, ys = [], []
    for x in range(x0, x0 + fw):
        for y in range(h):
            if px[x, y][3] > 0:
                xs.append(x)
                ys.append(y)
    if not xs:
        return None
    return min(xs), min(ys), max(xs), max(ys)


def _hat(px, x0: int, fw: int, h: int, portrait: bool) -> None:
    """Un chapeau pointu sur la tête : le haut de la silhouette."""
    box = _bbox(px, x0, fw, h)
    if box is None:
        return
    left, top, right, bottom = box
    if not portrait and (right - left) > (bottom - top):
        return  # couché (fin de la chute) : pas de chapeau
    # la tête : le plus grand amas de peau et de cheveux (pas la main levée,
    # ni le bâton)
    head = _head(px, x0, fw, h)
    if head is None:
        return
    top = min(q[1] for q in head)
    row = [q[0] for q in head if q[1] < top + 5]
    cx = round(sum(row) / len(row))
    scale = 3 if portrait else 1
    brim_y = top + 2 * scale
    half = 7 * scale
    # le bord du chapeau
    for x in range(cx - half, cx + half + 1):
        for dy in range(0, 2 * scale):
            y = brim_y + dy
            if x0 <= x < x0 + fw and 0 <= y < h:
                px[x, y] = (HAT if dy == 2 * scale - 1 or abs(x - cx) == half else HAT_MID) + (255,)
    # le cône, tordu vers la droite au bout
    height = 12 * scale
    for i in range(height):
        y = brim_y - 1 - i
        k = 1.0 - i / height
        hw = max(0, round(4.5 * scale * k))
        bend = round(3 * scale * (i / height) ** 2)
        for x in range(cx - hw + bend, cx + hw + bend + 1):
            if x0 <= x < x0 + fw and 0 <= y < h:
                edge = x in (cx - hw + bend, cx + hw + bend)
                band = i in range(scale, 3 * scale)
                px[x, y] = (HAT if edge else (HAT_BAND if band else HAT_MID)) + (255,)


def _head(px, x0: int, fw: int, h: int):
    seen = set()
    best = None
    for x in range(x0, x0 + fw):
        for y in range(h):
            if (x, y) in seen or px[x, y][3] == 0 or px[x, y][:3] not in HEAD:
                continue
            blob, todo = [], [(x, y)]
            seen.add((x, y))
            while todo:
                q0 = todo.pop()
                blob.append(q0)
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        q = (q0[0] + dx, q0[1] + dy)
                        if (x0 <= q[0] < x0 + fw and 0 <= q[1] < h and q not in seen
                                and px[q][3] > 0 and px[q][:3] in HEAD):
                            seen.add(q)
                            todo.append(q)
            if best is None or len(blob) > len(best):
                best = blob
    return best


def _orb(px, x0: int, fw: int, h: int) -> None:
    """Remplace chaque fer de hache (amas gris) par une pierre verte."""
    seen = set()
    for x in range(x0, x0 + fw):
        for y in range(h):
            if (x, y) in seen or px[x, y][3] == 0 or px[x, y][:3] not in AXE_GREYS:
                continue
            blob, todo = [], [(x, y)]
            seen.add((x, y))
            while todo:
                p = todo.pop()
                blob.append(p)
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        q = (p[0] + dx, p[1] + dy)
                        if (x0 <= q[0] < x0 + fw and 0 <= q[1] < h and q not in seen
                                and px[q][3] > 0 and px[q][:3] in AXE_GREYS):
                            seen.add(q)
                            todo.append(q)
            if len(blob) < 6:
                continue
            for p in blob:
                px[p] = (0, 0, 0, 0)
            cx = round(sum(p[0] for p in blob) / len(blob))
            cy = round(sum(p[1] for p in blob) / len(blob))
            for dx in range(-3, 4):
                for dy in range(-3, 4):
                    d2 = dx * dx + dy * dy
                    q = (cx + dx, cy + dy)
                    if d2 > 10 or not (x0 <= q[0] < x0 + fw and 0 <= q[1] < h):
                        continue
                    col = ORB_DARK if d2 > 6 else (ORB_LIGHT if (dx, dy) in ((-1, -1), (0, -1)) else ORB_MID)
                    px[q] = col + (255,)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    units = args.out or UNITS
    ui = args.out or UI
    units.mkdir(parents=True, exist_ok=True)
    jobs = [("villager.png", "witch.png", True)]
    jobs += [(f"villager_walk_{d}.png", f"witch_walk_{d}.png", True) for d in DIRS]
    jobs += [(f"villager_attack_{d}.png", f"witch_attack_{d}.png", True) for d in DIRS]
    jobs += [("villager_death.png", "witch_death.png", True)]
    jobs += [(f"villager_carry_{r}.png", f"witch_carry_{r}.png", False)
             for r in ["wood", "gold", "stone", "meat", "berries"]]
    for src, dst, orb in jobs:
        recolor(Image.open(UNITS / src), True, orb).save(units / dst)
    recolor(Image.open(UI / "portrait_villager.png"), True, False, portrait=True).save(ui / "portrait_witch.png")
    print(f"{len(jobs) + 1} images écrites")


if __name__ == "__main__":
    main()
