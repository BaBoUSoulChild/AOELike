#!/usr/bin/env python3
"""La neige de l'hiver sur le décor (nouveau style, choix du PO du 19/12) :
pour chaque dessin, une couche « _snow.png » de même taille, posée par-dessus
dans le jeu et plus ou moins visible selon la neige (ResourceNode.SNOW_MATERIAL).

La neige se pose sur le haut des formes : un pixel opaque dont un des pixels
au-dessus, à moins de `epaisseur` lignes, est vide ; et sur les faces les
plus éclairées (le tiers le plus clair du dessin), là où elle tient : le haut
de chaque bloc d'un rocher, le dessus de la grotte. Elle est lilas très pâle
(rampe Brume), éclairée à gauche, avec un bord bas irrégulier. Pas de noir.

    python3 -B tools/pixel-art/make_snow_caps.py
"""

import random
from pathlib import Path

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
SNOW = [(0xd2, 0xc4, 0xdc), (0xe8, 0xde, 0xf0), (0xf8, 0xf2, 0xfa)]

# dessin : épaisseur de la neige au bord, en pixels, et part du dessin assez
# claire pour la garder (0,32 : le tiers le plus clair)
TARGETS = {
    "assets/shared/resources/gold_rock.png": (5, 0.32),
    "assets/shared/resources/gold_rock_empty.png": (5, 0.32),
    "assets/shared/resources/stone_rock.png": (5, 0.25),
    "assets/shared/resources/stone_rock_empty.png": (5, 0.25),
    "assets/shared/resources/berry_bush_winter.png": (2, 0.0),
    "assets/shared/resources/berry_bush_winter_empty.png": (2, 0.0),
    "assets/shared/world/cave.png": (9, 0.12),
}


def cap(src: Path, depth: int, share: float) -> Image.Image:
    im = Image.open(src).convert("RGBA")
    W, H = im.size
    a = im.getchannel("A").load()
    out = Image.new("RGBA", (W, H))
    px = out.load()
    rng = random.Random(src.name)
    # le bord bas de la neige ondule d'une colonne à l'autre
    wobble = [0] * W
    v = 0
    for x in range(W):
        v = max(-1, min(1, v + rng.choice((-1, 0, 0, 1))))
        wobble[x] = v
    opaque = [[a[x, y] == 255 for x in range(W)] for y in range(H)]
    rgb = im.load()
    lum = [[sum(rgb[x, y][:3]) if opaque[y][x] else -1 for x in range(W)] for y in range(H)]
    vals = sorted(v for row in lum for v in row if v >= 0)
    bright = vals[min(len(vals) - 1, int(len(vals) * (1.0 - share)))] if vals and share > 0 else 10 ** 9
    for x in range(W):
        d = max(1, depth + wobble[x])
        for y in range(H):
            if not opaque[y][x]:
                continue
            # distance au vide au-dessus
            k = 1
            while k <= d and y - k >= 0 and opaque[y - k][x]:
                k += 1
            if k > d:
                # loin du bord : la neige tient sur les faces claires
                if lum[y][x] < bright or lum[y - 1][x] < bright * 0.97:
                    continue
                t = 0.3
            else:
                t = (k - 1) / d
            lit = (x / W) < 0.55
            c = SNOW[2] if (t < 0.5 and lit) else SNOW[1] if t < 0.8 or lit else SNOW[0]
            px[x, y] = c + (255,)
    if W * H > 200000:
        # un grand dessin : on lisse le bord des plaques, sans pixels isolés
        mask = out.getchannel("A").filter(ImageFilter.ModeFilter(5))
        solid = Image.new("RGBA", (W, H), SNOW[1] + (255,))
        out = Image.composite(out, solid, out.getchannel("A"))
        out.putalpha(Image.composite(mask, Image.new("L", (W, H)), im.getchannel("A").point(lambda v: 255 if v == 255 else 0)))
    return out


def main():
    for rel, (depth, share) in TARGETS.items():
        src = ROOT / rel
        dst = src.with_name(src.stem + "_snow.png")
        cap(src, depth, share).save(dst)
        print(dst.relative_to(ROOT))


if __name__ == "__main__":
    main()
