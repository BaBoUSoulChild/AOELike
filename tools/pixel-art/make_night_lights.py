"""Fenêtres éclairées la nuit (#57) : la lumière des fenêtres du Town Center.

    python3 -B tools/pixel-art/make_night_lights.py

Écrit assets/shared/buildings/town_center_lights.png, de la taille du Town
Center (220 × 250) : seulement les vitres, en jaune chaud, sur fond
transparent. Le jeu la pose sur le Town Center et l'allume au crépuscule.

Les vitres sont trouvées dans town_center.png : des blocs de pixels très
sombres, à peu près rectangulaires, de la taille d'une fenêtre. Relancer le
script après une retouche du Town Center dans l'atelier.
"""

import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
BUILDINGS = ROOT / "assets/shared/buildings"
GLOW = (255, 214, 120, 255)
GLOW_EDGE = (240, 160, 70, 255)


def dark(p):
    return p[3] > 0 and max(p[:3]) <= 44


def windows(im):
    """Les blocs sombres de 3 à 260 pixels, remplissant au moins 60 % de leur cadre."""
    w, h = im.size
    px = im.load()
    seen = set()
    found = []
    for y in range(h):
        for x in range(w):
            if (x, y) in seen or not dark(px[x, y]):
                continue
            stack = [(x, y)]
            blob = []
            seen.add((x, y))
            while stack:
                cx, cy = stack.pop()
                blob.append((cx, cy))
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = cx + dx, cy + dy
                    if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen and dark(px[nx, ny]):
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            xs = [p[0] for p in blob]
            ys = [p[1] for p in blob]
            bw, bh = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
            if 3 <= len(blob) <= 260 and bw >= 1 and bh >= 3 and len(blob) >= 0.6 * bw * bh:
                found.append(blob)
    return found


def make():
    tc = Image.open(BUILDINGS / "town_center.png").convert("RGBA")
    out = Image.new("RGBA", tc.size, (0, 0, 0, 0))
    po = out.load()
    for blob in windows(tc):
        pts = set(blob)
        for (x, y) in blob:
            edge = any((x + dx, y + dy) not in pts for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            po[x, y] = GLOW_EDGE if edge else GLOW
    return out


if __name__ == "__main__":
    make().save(BUILDINGS / "town_center_lights.png")
    print("écrit assets/shared/buildings/town_center_lights.png")
