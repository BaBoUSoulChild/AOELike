#!/usr/bin/env python3
"""Dessine les premières versions des images du soldat (#46).

Le soldat part des dessins du villageois (repos, marche, attaque, mort,
charges, portrait), transformés pour qu'on le reconnaisse au premier coup
d'œil :

- la tunique verte devient une cotte d'armes aux couleurs bretonnes : blanc
  semé de mouchetures d'hermine noires (pas de mouchetures de dos) ;
- les cheveux deviennent un casque d'acier et son camail (cotte de mailles
  sur la nuque) ;
- la hache devient une épée : la lame part de la main vers l'ancien fer,
  une garde sombre à la main, une courte poignée, et le reste du manche
  disparaît.

Ce sont des ébauches : elles se retouchent ensuite dans l'atelier de dessin
(tools/pixel-editor), comme les autres dessins.

Usage (depuis la racine du repo) :
    python3 -B tools/pixel-art/make_soldier.py          # écrit dans assets/shared
    python3 -B tools/pixel-art/make_soldier.py --out d  # écrit dans le dossier d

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
BACK = {"n", "nw", "ne"}  # vues de dos : pas de mouchetures

# Tunique du villageois -> cotte d'armes blanche (même ombrage)
TUNIC = [(38, 56, 28), (76, 110, 58), (110, 154, 78), (148, 192, 104), (182, 216, 138)]
TABARD = [(70, 68, 66), (150, 148, 144), (198, 196, 190), (228, 226, 220), (246, 245, 240)]
ERMINE = (22, 22, 26)
# Cheveux -> acier du casque
HAIR = [(51, 32, 15), (85, 51, 26), (122, 74, 34), (160, 106, 50)]
STEEL = [(44, 46, 54), (92, 96, 108), (140, 144, 156), (188, 192, 202)]
# Manche et fer de la hache
HAFT = {(74, 47, 28), (94, 58, 36)}
AXE_GREYS = {(58, 58, 66), (122, 122, 130), (176, 176, 176), (228, 228, 232)}
SKIN = {(217, 162, 115), (240, 199, 154), (168, 112, 74), (154, 90, 58)}
BLADE = (214, 218, 226)
BLADE_EDGE = (120, 124, 136)
GUARD = (60, 48, 30)
GRIP = (52, 34, 20)
# Contours sombres (ceux du fer disparaissent avec lui)
OUTLINE = {(32, 23, 17), (32, 21, 14), (42, 32, 24), (46, 38, 24), (42, 26, 16)}


def _frames(w: int):
    """Les débuts des images d'une bande (une seule image si la largeur n'est
    pas un multiple de 64)."""
    if w % FW == 0:
        return [(x0, FW) for x0 in range(0, w, FW)]
    return [(0, w)]


def _blobs(px, x0, fw, h, colors):
    """Amas de pixels voisins dont la couleur est dans colors."""
    seen = set()
    out = []
    for x in range(x0, x0 + fw):
        for y in range(h):
            if (x, y) in seen or px[x, y][3] == 0 or px[x, y][:3] not in colors:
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
                                and px[q][3] > 0 and px[q][:3] in colors):
                            seen.add(q)
                            todo.append(q)
            out.append(blob)
    return out


def _fill_hole(px, p, x0, fw, h, banned):
    """Bouche un pixel retiré avec la couleur d'un voisin (ou le vide)."""
    for r in (1, 2):
        for dx in range(-r, r + 1):
            for dy in range(-r, r + 1):
                q = (p[0] + dx, p[1] + dy)
                if x0 <= q[0] < x0 + fw and 0 <= q[1] < h:
                    c = px[q]
                    if c[3] > 0 and c[:3] not in banned:
                        return c
    return (0, 0, 0, 0)


def _sword(px, x0, fw, h) -> None:
    """La hache devient une épée, dans chaque image."""
    weapon = HAFT | AXE_GREYS
    for blob in _blobs(px, x0, fw, h, weapon):
        heads = [p for p in blob if px[p][:3] in AXE_GREYS]
        hafts = [p for p in blob if px[p][:3] in HAFT]
        if len(heads) < 6 or len(hafts) < 4:
            continue
        hx = sum(p[0] for p in heads) / len(heads)
        hy = sum(p[1] for p in heads) / len(heads)
        # la main : la peau qui touche le manche
        hand = [(x, y) for x, y in ((p[0] + dx, p[1] + dy) for p in hafts for dx in (-1, 0, 1) for dy in (-1, 0, 1))
                if x0 <= x < x0 + fw and 0 <= y < h and px[x, y][3] > 0 and px[x, y][:3] in SKIN]
        far = max(hafts, key=lambda p: (p[0] - hx) ** 2 + (p[1] - hy) ** 2)
        ax, ay = far[0] - hx, far[1] - hy
        norm = max(1e-6, (ax * ax + ay * ay) ** 0.5)
        ax, ay = ax / norm, ay / norm
        if hand:
            t_hand = sum((x - hx) * ax + (y - hy) * ay for x, y in hand) / len(hand)
        else:
            t_hand = norm * 0.55
        # retire le fer, le manche et leur contour, puis redessine l'épée
        # le long de l'axe
        gone = set(blob)
        changed = True
        while changed:
            changed = False
            for x in range(x0, x0 + fw):
                for y in range(h):
                    if (x, y) in gone or px[x, y][3] == 0 or px[x, y][:3] not in OUTLINE:
                        continue
                    near = [(x + dx, y + dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)]
                    if not any(q in gone for q in near):
                        continue
                    side = [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
                    if not any(x0 <= q[0] < x0 + fw and 0 <= q[1] < h and q not in gone
                               and px[q][3] > 0 and px[q][:3] not in OUTLINE for q in side):
                        gone.add((x, y))
                        changed = True
        saved = {p: px[p] for p in gone}
        for p in gone:
            px[p] = (0, 0, 0, 0)
        for p in blob:
            side = [(p[0] + 1, p[1]), (p[0] - 1, p[1]), (p[0], p[1] + 1), (p[0], p[1] - 1)]
            body = sum(1 for q in side if x0 <= q[0] < x0 + fw and 0 <= q[1] < h and px[q][3] > 0)
            if body >= 2:
                px[p] = _fill_hole(px, p, x0, fw, h, weapon | OUTLINE)
        del saved
        # une lame de 16 pixels au plus, qui part toujours de la main
        tip = max(-3.0, t_hand - 16.0)
        t = tip
        while t <= t_hand + 3.0:
            x = round(hx + ax * t)
            y = round(hy + ay * t)
            if x0 <= x < x0 + fw and 0 <= y < h:
                if t < t_hand - 2.0:
                    px[x, y] = BLADE + (255,)
                    # tranchant d'un côté, pour l'épaisseur
                    ex, ey = round(x - ay), round(y + ax)
                    if x0 <= ex < x0 + fw and 0 <= ey < h and t > tip + 1.0:
                        px[ex, ey] = BLADE_EDGE + (255,)
                elif t < t_hand - 0.5:
                    for k in (-2, -1, 0, 1, 2):
                        gx, gy = round(x - ay * k), round(y + ax * k)
                        if x0 <= gx < x0 + fw and 0 <= gy < h:
                            px[gx, gy] = GUARD + (255,)
                elif px[x, y][:3] not in SKIN:
                    px[x, y] = GRIP + (255,)
            t += 0.5


def recolor(img: Image.Image, ermine: bool, sword: bool) -> Image.Image:
    img = img.convert("RGBA")
    out = img.copy()
    px = out.load()
    w, h = img.size
    for x0, fw in _frames(w):
        tunic = [(x, y) for x in range(x0, x0 + fw) for y in range(h)
                 if px[x, y][3] > 0 and px[x, y][:3] in TUNIC]
        for x, y in tunic:
            r, g, b, a = px[x, y]
            px[x, y] = TABARD[TUNIC.index((r, g, b))] + (a,)
        if ermine and tunic:
            # mouchetures d'hermine : un petit motif en quinconce sur le devant
            xs = [p[0] for p in tunic]
            ys = [p[1] for p in tunic]
            cx = (min(xs) + max(xs)) // 2
            top = min(ys) + 4
            spots = {(cx + dx, top + dy) for dx, dy in ((-4, 2), (3, 2), (0, 7), (-4, 12), (3, 12))}
            for sx, sy in spots:
                for qx, qy in ((sx, sy), (sx, sy + 1), (sx - 1, sy + 1), (sx + 1, sy + 1)):
                    if (qx, qy) in tunic and px[qx, qy][:3] in TABARD[2:]:
                        px[qx, qy] = ERMINE + (255,)
        for x in range(x0, x0 + fw):
            for y in range(h):
                c = px[x, y]
                if c[3] > 0 and c[:3] in HAIR:
                    px[x, y] = STEEL[HAIR.index(c[:3])] + (c[3],)
        if sword:
            _sword(px, x0, fw, h)
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    units = args.out or UNITS
    ui = args.out or UI
    units.mkdir(parents=True, exist_ok=True)
    jobs = [("villager.png", "soldier.png", True, True)]
    jobs += [(f"villager_walk_{d}.png", f"soldier_walk_{d}.png", d not in BACK, True) for d in DIRS]
    jobs += [(f"villager_attack_{d}.png", f"soldier_attack_{d}.png", d not in BACK, True) for d in DIRS]
    jobs += [("villager_death.png", "soldier_death.png", True, True)]
    jobs += [(f"villager_carry_{r}.png", f"soldier_carry_{r}.png", True, False)
             for r in ["wood", "gold", "stone", "meat", "berries"]]
    for src, dst, ermine, sword in jobs:
        recolor(Image.open(UNITS / src), ermine, sword).save(units / dst)
    recolor(Image.open(UI / "portrait_villager.png"), True, False).save(ui / "portrait_soldier.png")
    print(f"{len(jobs) + 1} images écrites")


if __name__ == "__main__":
    main()
