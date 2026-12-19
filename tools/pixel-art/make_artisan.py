#!/usr/bin/env python3
"""Dessine les premières versions des images de l'artisan (#54).

L'artisan part des dessins du villageois (repos, marche, attaque, mort,
charges, portrait), recolorés pour qu'on le reconnaisse au premier coup d'œil :

- la tunique verte devient une chemise bleu-gris ;
- un tablier de cuir couvre le devant (pas de dos : vues N, NE, NO) ;
- le fer de la hache devient une tête de marteau.

Ce sont des ébauches : elles se retouchent ensuite dans l'atelier de dessin
(tools/pixel-editor), comme les autres dessins.

Usage (depuis la racine du repo) :
    python3 tools/pixel-art/make_artisan.py          # écrit dans assets/shared
    python3 tools/pixel-art/make_artisan.py --out d  # écrit dans le dossier d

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
BACK = {"n", "nw", "ne"}  # vues de dos : pas de tablier

# Tunique du villageois -> chemise bleu-gris / tablier de cuir (même ombrage)
TUNIC = [(38, 56, 28), (76, 110, 58), (110, 154, 78), (148, 192, 104), (182, 216, 138)]
SHIRT = [(28, 36, 56), (58, 76, 110), (86, 108, 146), (120, 142, 180), (158, 178, 210)]
LEATHER = [(50, 30, 16), (104, 62, 32), (140, 88, 46), (170, 114, 62), (196, 144, 88)]
# Fer de la hache -> tête de marteau
AXE_GREYS = {(58, 58, 66), (122, 122, 130), (176, 176, 176), (228, 228, 232)}
HAMMER_DARK = (36, 36, 42)
HAMMER_MID = (96, 96, 106)
HAMMER_LIGHT = (158, 158, 168)


def recolor(img: Image.Image, apron: bool, hammer: bool, apron_top: float = 0.3) -> Image.Image:
    img = img.convert("RGBA")
    out = img.copy()
    px = out.load()
    w, h = img.size
    for x0 in range(0, w, FW if w % FW == 0 else w):
        fw = min(FW, w - x0) if w % FW == 0 else w
        tunic = [(x, y) for x in range(x0, x0 + fw) for y in range(h)
                 if px[x, y][3] > 0 and px[x, y][:3] in TUNIC]
        band = None
        if apron and tunic:
            xs = [p[0] for p in tunic]
            ys = [p[1] for p in tunic]
            cx = (min(xs) + max(xs)) / 2.0
            half = (max(xs) - min(xs)) * 0.28
            top = min(ys) + (max(ys) - min(ys)) * apron_top
            band = (cx - half, cx + half, top)
        for x, y in tunic:
            r, g, b, a = px[x, y]
            i = TUNIC.index((r, g, b))
            inside = band is not None and band[0] <= x <= band[1] and y >= band[2]
            px[x, y] = (LEATHER if inside else SHIRT)[i] + (a,)
        if hammer:
            _hammer(px, x0, fw, h)
    return out


def _hammer(px, x0: int, fw: int, h: int) -> None:
    """Remplace chaque fer de hache (amas gris) par une tête de marteau."""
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
                for dy in range(-2, 3):
                    q = (cx + dx, cy + dy)
                    if not (x0 <= q[0] < x0 + fw and 0 <= q[1] < h):
                        continue
                    edge = abs(dx) == 3 or abs(dy) == 2
                    col = HAMMER_DARK if edge else (HAMMER_LIGHT if dy == -1 else HAMMER_MID)
                    px[q] = col + (255,)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    units = args.out or UNITS
    ui = args.out or UI
    units.mkdir(parents=True, exist_ok=True)
    jobs = [("villager.png", "artisan.png", True, True)]
    jobs += [(f"villager_walk_{d}.png", f"artisan_walk_{d}.png", d not in BACK, True) for d in DIRS]
    jobs += [(f"villager_attack_{d}.png", f"artisan_attack_{d}.png", d not in BACK, True) for d in DIRS]
    jobs += [("villager_death.png", "artisan_death.png", True, True)]
    jobs += [(f"villager_carry_{r}.png", f"artisan_carry_{r}.png", True, False)
             for r in ["wood", "gold", "stone", "meat", "berries"]]
    for src, dst, apron, hammer in jobs:
        recolor(Image.open(UNITS / src), apron, hammer).save(units / dst)
    recolor(Image.open(UI / "portrait_villager.png"), True, False, 0.15).save(ui / "portrait_artisan.png")
    print(f"{len(jobs) + 1} images écrites")


if __name__ == "__main__":
    main()
