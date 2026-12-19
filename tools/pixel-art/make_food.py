#!/usr/bin/env python3
"""Dessine les ébauches de la nourriture (#52).

- icon_food.png (64 × 64) : l'icône du bandeau, un jambon et son os ;
- villager_carry_meat.png (64 × 92) : le villageois qui rapporte de la
  viande. Il part du villageois qui porte l'or : le sac est effacé (on
  remet le corps du villageois au repos), puis un jambon est posé dans ses
  mains.

Le jambon est un petit modèle en volume, dessiné par le moteur de
make_boar.py : même lumière, mêmes contours que le sanglier.

Ce sont des ébauches : elles se retouchent dans l'atelier (tools/pixel-editor).

Usage (depuis la racine du repo) :
    python3 tools/pixel-art/make_food.py           # écrit dans assets/shared
    python3 tools/pixel-art/make_food.py --out d   # écrit dans le dossier d

Dépendances : Pillow, numpy.

ATTENTION (nouveau style) : ce script part des anciens dessins du villageois,
en grand. Depuis make_villager_v2.py et bake_villager_scale.py, ces dessins
sont réduits à leur taille d'affichage : relancer ce script tel quel donnerait
des personnages trop petits. Ne pas le relancer avant de le passer au nouveau
style.
"""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image

from make_boar import Part, render, rot_y, rot_z

ROOT = Path(__file__).resolve().parents[2]
UNITS = ROOT / "assets/shared/units"

PALETTE = {
    "meat": [(98, 36, 30), (146, 58, 44), (184, 86, 62), (212, 120, 88)],
    "fat":  [(176, 150, 136), (222, 200, 186), (244, 230, 220)],
    "bone": [(172, 162, 136), (220, 212, 188), (246, 240, 222)],
}


def ham(scale: float, tilt: float = 0.0) -> list:
    """Un jambon : la chair à gauche, l'os qui dépasse à droite ; tilt relève
    l'os (en degrés)."""
    parts = [
        Part((-5, 0, 0), (15, 11, 10), "meat", "meat", rot_y(8)),
        Part((-18.5, 0, 1), (2.2, 9.6, 8.6), "fat", "meat", rot_y(8)),
        Part((14, 0, 0), (8, 2.4, 2.4), "bone", "bone"),
        Part((22, 2.4, 0), (3.0, 3.0, 3.0), "bone", "bone"),
        Part((22, -2.4, 0), (3.0, 3.0, 3.0), "bone", "bone"),
    ]
    return [p.moved(rot_y(-tilt)).scaled(scale) for p in parts]


def icon() -> Image.Image:
    return render(ham(1.3, tilt=28.0), yaw=-24.0, shadow=None, size=(64, 64), anchor=(29.0, 34.0),
                  palette=PALETTE)


def carry() -> Image.Image:
    """Le villageois qui porte l'or, le sac remplacé par un jambon."""
    gold = Image.open(UNITS / "villager_carry_gold.png").convert("RGBA")
    idle = Image.open(UNITS / "villager.png").convert("RGBA")
    out = gold.copy()
    g, i = np.array(gold), np.array(idle)
    # le sac et ses pièces : ce qui diffère du villageois au repos, autour
    # de la taille (les bras et la hache, eux, sont ailleurs)
    sack = np.zeros(g.shape[:2], dtype=bool)
    sack[40:66, 20:44] = True
    changed = np.any(g != i, axis=-1) & sack
    arr = np.array(out)
    arr[changed] = i[changed]
    out = Image.fromarray(arr, "RGBA")
    meat = render(ham(0.55, tilt=10.0), yaw=-20.0, shadow=None, size=(64, 92), anchor=(31.0, 55.0),
                  palette=PALETTE)
    out.alpha_composite(meat)
    return out


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--out", default=str(ROOT / "assets/shared"))
    args = ap.parse_args()
    out = Path(args.out)
    (out / "ui").mkdir(parents=True, exist_ok=True)
    (out / "units").mkdir(parents=True, exist_ok=True)
    icon().save(out / "ui/icon_food.png")
    carry().save(out / "units/villager_carry_meat.png")
    print("icon_food.png, villager_carry_meat.png")


if __name__ == "__main__":
    main()
