"""Le décor vivant (#51) : nuages, touffes d'herbe, oiseaux, papillons,
feuilles et scintillement.

    python3 -B tools/pixel-art/make_living_world.py

Écrit dans assets/shared/ambience/ :
- cloud_1.png, cloud_2.png (128 × 48) : les petits nuages au-dessus de la carte ;
- tuft_1.png à tuft_3.png (16 × 12) : les touffes d'herbe qui ondulent au vent ;
- bird_fly.png (4 images de 16 × 12) : l'oiseau qui vole, ailes en haut,
  au milieu, en bas, au milieu ;
- bird_perched.png (2 images de 12 × 10) : l'oiseau posé, tête droite puis
  tête baissée ;
- bird_shadow.png (12 × 5) : son ombre au sol ;
- butterfly.png (2 images de 8 × 6, sur 3 lignes : jaune, blanc, bleu) ;
- leaf.png (2 images de 6 × 5 : verte, rousse) : la feuille qui tombe ;
- glint.png (7 × 7) : l'étincelle qui scintille sur les rochers d'or.

Premières versions, à retoucher dans l'atelier (tools/pixel-editor) :
relancer ce script écrase les retouches.
"""

import math
import pathlib
import random

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets/shared/ambience"

OUTLINE = (40, 30, 24, 255)
# Nouveau style (docs/12-direction-artistique.md) : verts de la prairie pastel
# (tools/terrain/generate_grass.py), nuages lilas pâle (rampe « Brume »).
GREENS = [(0x8C, 0xBD, 0x8B, 255), (0x9C, 0xC7, 0x93, 255), (0xC2, 0xE0, 0xAD, 255), (0xD4, 0xE8, 0xB8, 255)]
CLOUD_LIGHT = (0xF8, 0xF2, 0xFA, 255)
CLOUD_MID = (0xE8, 0xDE, 0xF0, 255)
CLOUD_SHADE = (0xD2, 0xC4, 0xDC, 255)
BIRD_DARK = (46, 40, 44, 255)
BIRD_MID = (82, 72, 70, 255)
BIRD_BELLY = (150, 128, 110, 255)
BEAK = (220, 170, 60, 255)
SHADOW = (0, 0, 0, 90)
LEAF_GREEN = ((0x7F, 0xB0, 0x8A, 255), (0x5F, 0x90, 0x7A, 255))
LEAF_AUTUMN = ((0xF1, 0xB8, 0x74, 255), (0xC4, 0x73, 0x4F, 255))
GLINT = (0xFF, 0xFB, 0xE8, 255)
GLINT_EDGE = (0xF9, 0xD7, 0x9A, 255)
BUTTERFLIES = [
    ((250, 214, 70, 255), (200, 150, 30, 255)),
    ((248, 246, 236, 255), (190, 186, 176, 255)),
    ((110, 160, 240, 255), (60, 100, 190, 255)),
]


def cloud(seed, w=128, h=48):
    """Un nuage en bosses rondes : clair en haut, ombré en bas. Nouveau
    style : dessiné à sa taille d'affichage (le jeu le montre à l'échelle 1)."""
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    rng = random.Random(seed)
    blobs = []
    x = 18
    while x < w - 18:
        k = h / 48
        r = rng.uniform(12, 19) * k
        blobs.append((x, h - 14 * k - rng.uniform(0, 10) * k, r))
        x += rng.uniform(13, 20) * k
    for y in range(h):
        for x in range(w):
            inside = None
            for (cx, cy, r) in blobs:
                d = math.hypot((x + 0.5 - cx), (y + 0.5 - cy) * 1.15)
                if d <= r and y < h - 6 * h / 48:
                    inside = (cx, cy, r, d)
                    break
            if inside is None:
                continue
            cx, cy, r, d = inside
            dy = (y + 0.5 - cy) / r
            if y >= h - 12 * h / 48 or dy > 0.45:
                px[x, y] = CLOUD_SHADE
            elif dy > -0.1:
                px[x, y] = CLOUD_MID
            else:
                px[x, y] = CLOUD_LIGHT
    return im


def tuft(seed):
    w, h = 16, 12
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    rng = random.Random(seed)
    for blade in range(6):
        x0 = rng.randint(3, 12)
        lean = rng.uniform(-0.45, 0.45)
        length = rng.randint(6, 11)
        col = GREENS[rng.randint(0, 3)]
        for t in range(length):
            x = int(round(x0 + lean * t))
            y = h - 1 - t
            if 0 <= x < w and 0 <= y < h:
                px[x, y] = GREENS[0] if t < 2 else col
    return im


def bird_frame(wing):
    """wing : 0 ailes en haut, 1 au milieu, 2 en bas."""
    w, h = 16, 12
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    # corps (vu de côté, tourné vers la droite)
    for x in range(5, 12):
        px[x, 6] = BIRD_DARK
        px[x, 7] = BIRD_BELLY if 6 <= x <= 10 else BIRD_DARK
    px[12, 6] = BIRD_DARK
    px[13, 6] = BEAK
    px[4, 6] = BIRD_DARK
    px[3, 5] = BIRD_DARK  # queue
    px[3, 7] = BIRD_DARK
    if wing == 0:
        pts = [(8, 5), (7, 4), (7, 3), (6, 2), (6, 1), (9, 4), (9, 3), (10, 2)]
    elif wing == 1:
        pts = [(7, 5), (8, 5), (6, 5), (9, 5), (5, 5), (10, 5)]
    else:
        pts = [(8, 8), (7, 9), (7, 10), (6, 11), (9, 9), (9, 10)]
    for (x, y) in pts:
        px[x, y] = BIRD_MID
    return im


def bird_perched(head_down):
    w, h = 12, 10
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    for y in range(3, 8):
        for x in range(3, 8):
            if (x - 5) ** 2 / 6.5 + (y - 5.5) ** 2 / 4.5 <= 1.0:
                px[x, y] = BIRD_BELLY if x >= 5 and y >= 5 else BIRD_MID
    hx, hy = (8, 4) if head_down else (8, 2)
    for (x, y) in ((hx - 1, hy), (hx, hy), (hx - 1, hy + 1), (hx, hy + 1)):
        px[x, y] = BIRD_DARK
    px[hx + 1, hy + 1] = BEAK
    px[2, 6] = BIRD_DARK
    px[1, 7] = BIRD_DARK
    px[5, 8] = OUTLINE
    px[6, 8] = OUTLINE
    return im


def strip(frames):
    w = sum(f.width for f in frames)
    h = max(f.height for f in frames)
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    x = 0
    for f in frames:
        im.alpha_composite(f, (x, 0))
        x += f.width
    return im


def butterflies():
    w, h = 8, 6
    im = Image.new("RGBA", (w * 2, h * 3), (0, 0, 0, 0))
    px = im.load()
    for row, (light, dark) in enumerate(BUTTERFLIES):
        oy = row * h
        # image 0 : ailes ouvertes
        for (x, y) in ((1, 1), (2, 1), (1, 2), (2, 2), (5, 1), (6, 1), (5, 2), (6, 2), (2, 3), (5, 3)):
            px[x, oy + y] = light
        for (x, y) in ((1, 3), (6, 3)):
            px[x, oy + y] = dark
        for y in (1, 2, 3, 4):
            px[3, oy + y] = OUTLINE
            px[4, oy + y] = OUTLINE if y < 4 else (0, 0, 0, 0)
        # image 1 : ailes fermées (vues par la tranche)
        for (x, y) in ((w + 3, 1), (w + 4, 1), (w + 3, 2), (w + 4, 2)):
            px[x, oy + y] = light
        for y in (2, 3, 4):
            px[w + 3, oy + y] = OUTLINE if y > 2 else px[w + 3, oy + y]
        px[w + 4, oy + 3] = dark
    return im


def leaves():
    w, h = 6, 5
    im = Image.new("RGBA", (w * 2, h), (0, 0, 0, 0))
    px = im.load()
    for i, (light, dark) in enumerate((LEAF_GREEN, LEAF_AUTUMN)):
        ox = i * w
        for (x, y) in ((1, 2), (2, 1), (3, 1), (2, 2), (3, 2), (4, 2), (2, 3), (3, 3)):
            px[ox + x, y] = light
        px[ox + 0, 3] = dark
        px[ox + 1, 3] = dark
        px[ox + 4, 1] = dark
    return im


def glint():
    im = Image.new("RGBA", (7, 7), (0, 0, 0, 0))
    px = im.load()
    for t in range(7):
        px[3, t] = GLINT_EDGE if t in (0, 6) else GLINT
        px[t, 3] = GLINT_EDGE if t in (0, 6) else GLINT
    px[2, 2] = GLINT_EDGE
    px[4, 4] = GLINT_EDGE
    px[2, 4] = GLINT_EDGE
    px[4, 2] = GLINT_EDGE
    return im


def bird_shadow():
    im = Image.new("RGBA", (12, 5), (0, 0, 0, 0))
    px = im.load()
    for y in range(5):
        for x in range(12):
            if ((x + 0.5 - 6) / 6) ** 2 + ((y + 0.5 - 2.5) / 2.5) ** 2 <= 1.0:
                px[x, y] = SHADOW
    return im


def make():
    return {
        "cloud_1": cloud(3, 216, 80),
        "cloud_2": cloud(11, 256, 92),
        "tuft_1": tuft(1),
        "tuft_2": tuft(2),
        "tuft_3": tuft(5),
        "bird_fly": strip([bird_frame(0), bird_frame(1), bird_frame(2), bird_frame(1)]),
        "bird_perched": strip([bird_perched(False), bird_perched(True)]),
        "bird_shadow": bird_shadow(),
        "butterfly": butterflies(),
        "leaf": leaves(),
        "glint": glint(),
    }


# Le décor redessiné au nouveau style ; les oiseaux et les papillons (des
# animaux) suivent leur propre redessin : passer --tout pour les réécrire.
DECOR = ["cloud_1", "cloud_2", "tuft_1", "tuft_2", "tuft_3", "leaf", "glint"]

if __name__ == "__main__":
    import sys
    OUT.mkdir(parents=True, exist_ok=True)
    for name, im in make().items():
        if "--tout" not in sys.argv and name not in DECOR:
            continue
        im.save(OUT / f"{name}.png")
        print("écrit", f"assets/shared/ambience/{name}.png")
