"""Passage du villageois à l'échelle 1 (nouveau style) : réduisait une fois
pour toutes les anciens dessins du villageois (coup de hache, charges, mort),
comme le jeu les réduisait à l'affichage (× 0,7). Depuis, make_villager_v2.py
les redessine tous : ce script ne sert plus qu'à vérifier qu'aucun dessin du
villageois n'est resté en grand.

    python3 -B tools/pixel-art/bake_villager_scale.py

Même réduction que make_villager_v2.py : pieds à la ligne 89, axe vertical au
milieu de chaque image de 64 × 92. Un dessin déjà réduit (dont la plus grande image
fait moins de 66 pixels de haut ; avant réduction, 71 au moins) est laissé tel quel : on peut relancer le script sans risque.
"""

import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]
UNITS = ROOT / "assets" / "shared" / "units"
K = 0.7
FRAME_W, FRAME_H = 64, 92
FEET_Y = 89
DIRS = ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
FILES = ([f"villager_attack_{d}.png" for d in DIRS]
         + [f"villager_carry_{r}.png" for r in ("wood", "gold", "stone", "meat", "berries")]
         + ["villager_death.png"])


def shrink(frame: Image.Image) -> Image.Image:
    src = frame.load()
    out = Image.new("RGBA", (FRAME_W, FRAME_H))
    px = out.load()
    cx = FRAME_W / 2
    for y in range(FRAME_H):
        for x in range(FRAME_W):
            sx = round(cx + (x + 0.5 - cx) / K - 0.5)
            sy = round(FEET_Y + (y - FEET_Y) / K)
            if 0 <= sx < FRAME_W and 0 <= sy < FRAME_H:
                px[x, y] = src[sx, sy]
    return out


def main() -> None:
    for name in FILES:
        path = UNITS / name
        im = Image.open(path).convert("RGBA")
        frames = im.width // FRAME_W
        heights = [im.crop((i * FRAME_W, 0, (i + 1) * FRAME_W, FRAME_H)).getbbox() for i in range(frames)]
        if max(b[3] - b[1] for b in heights if b) < 66:
            print(f"{name} : déjà à l'échelle 1")
            continue
        out = Image.new("RGBA", im.size)
        for i in range(frames):
            box = (i * FRAME_W, 0, (i + 1) * FRAME_W, FRAME_H)
            out.paste(shrink(im.crop(box)), box[:2])
        out.save(path)
        print(f"{name} : réduit")


if __name__ == "__main__":
    main()
