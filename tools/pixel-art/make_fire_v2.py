"""Les flammes d'un bâtiment en feu, au nouveau style (Pop'n TwinBee).

    python3 -B tools/pixel-art/make_fire_v2.py [--sheet APERCU.png]

Des flammes de dessin animé, rondes et douces : trois langues qui dansent,
du rose-orangé au bord jusqu'au crème au cœur, cernées d'un brun rosé
(jamais de noir), avec une bouffée de fumée lilas pâle qui monte et
s'efface. Lumière en haut à gauche, comme le décor.

Écrit assets/shared/buildings/fire.png : une bande de FRAMES images de
FW × FH, montrée à l'échelle 1 (scenes/entities/flames.gd). Le pied de la
flamme est à la ligne FOOT de chaque image : il se pose sur le foyer (les
FIRE_SPOTS des bâtiments, dans les trous des toits).
"""

import art_paths
import math
import pathlib
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import twinbee as tb  # noqa: E402
from twinbee import COL  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.BUILDINGS

FRAMES = 6
K = 1.35            # taille des flammes (1 : 48 × 80)
FW, FH = 64, 104
FOOT = 97            # ligne du pied de la flamme

# du bord vers le cœur
EDGE = COL["automne"][0]
LAYERS = [COL["automne"][1], COL["automne"][2], COL["automne"][3], COL["automne"][4], COL["sable"][4]]
SMOKE = [COL["brume"][1], COL["brume"][2], COL["brume"][3]]


def tongue(X, Y, cx, base, r, h, sway, phase):
    """Champ (> 0 dedans) d'une langue de feu : une goutte posée sur sa base,
    pointe à h pixels au-dessus, qui ondule."""
    # t : 0 au centre de la boule, 1 à la pointe
    cy = base - r
    t = np.clip((cy - Y) / max(1.0, h - r), 0.0, 1.0)
    off = sway * (t ** 1.6) * math.sin(phase) + 0.25 * sway * np.sin(phase * 2 + t * 4.0) * t
    dx = X - (cx + off)
    below = Y >= cy
    # sous le centre : un disque ; au-dessus : une largeur qui s'amincit
    disk = r - np.sqrt(dx * dx + (Y - cy) ** 2)
    width = r * (1.0 - t) ** 0.7
    upper = width - np.abs(dx)
    upper = np.where(t >= 1.0, -1.0, upper)
    return np.where(below, disk, np.maximum(upper, disk))


def frame(f):
    a = np.zeros((FH, FW, 4), np.uint8)
    Y, X = np.mgrid[0:FH, 0:FW].astype(float) + 0.5
    ph = 2 * math.pi * f / FRAMES
    # bouffée de fumée : monte et pâlit pendant la boucle
    k = f / FRAMES
    sy = FOOT - K * (44 + 24 * k)
    sx = FW / 2 + K * (5 + 4 * math.sin(ph))
    sr = K * (5 + 4 * k)
    smoke = np.zeros((FH, FW), bool)
    shade = np.zeros((FH, FW), bool)
    for dx, dy, rr in ((-0.55, 0.25, 0.7), (0.5, 0.3, 0.65), (0.0, -0.3, 0.8)):
        cx, cy, r = sx + dx * sr, sy + dy * sr, rr * sr
        d = np.hypot(X - cx, Y - cy)
        smoke |= d < r
        shade |= (d < r) & (np.hypot(X - cx + r * 0.35, Y - cy + r * 0.35) > r)
    col = SMOKE[1] if k < 0.6 else SMOKE[2]
    a[smoke] = col
    a[smoke & shade] = SMOKE[0] if k < 0.6 else SMOKE[1]
    if k > 0.75:  # elle s'effiloche : un pixel sur deux
        a[smoke & (((X.astype(int) + Y.astype(int)) % 2) == 0)] = 0
    # trois langues
    fields = [
        tongue(X, Y, FW / 2, FOOT, K * 12.0, K * (44 + 5 * math.sin(ph)), K * 7.0, ph),
        tongue(X, Y, FW / 2 - K * 10, FOOT, K * 8.0, K * (27 + 4 * math.sin(ph + 2.1)), K * 5.0, ph + 2.1),
        tongue(X, Y, FW / 2 + K * 10, FOOT, K * 8.0, K * (31 + 4 * math.sin(ph + 4.2)), K * 5.0, ph + 4.2),
    ]
    field = np.maximum.reduce(fields)
    inside = field > 0
    a[inside] = LAYERS[0]
    # couches intérieures : le champ rétréci ; le cœur penche vers le bas
    lift = np.clip((FOOT - Y) / (K * 50.0), 0, 1)
    for i, c in enumerate(LAYERS[1:], 1):
        m = field - K * (2.2 * i + 3.0 * lift * i) > 0
        a[m] = c
    # reflet en haut à gauche de la grande langue
    hi = inside & (fields[0] > 1.5) & (fields[0] < 3.4) & (X < FW / 2 - 1) & (Y < FOOT - K * 14)
    a[hi] = LAYERS[3]
    # étincelles
    for i in range(3):
        t = (k + i / 3.0) % 1.0
        ex = int(FW / 2 + K * 14 * math.sin(i * 2.4 + ph * 0.5))
        ey = int(FOOT - K * (30 + 34 * t))
        if 0 <= ex < FW and 0 <= ey < FH and a[ey, ex, 3] == 0:
            a[ey, ex] = LAYERS[3] if t < 0.6 else LAYERS[2]
    # contour : brun rosé autour du feu, la fumée garde le sien
    op = a[..., 3] > 0
    fire = inside
    pad = np.pad(op, 1)
    edge = op & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    a[edge & fire] = EDGE
    a[edge & ~fire & (a[..., 3] > 0)] = SMOKE[0]
    return a


def main():
    strip = Image.new("RGBA", (FW * FRAMES, FH), (0, 0, 0, 0))
    for f in range(FRAMES):
        strip.paste(Image.fromarray(frame(f), "RGBA"), (FW * f, 0))
    strip.save(OUT / "fire.png")
    print("fire.png : %d images de %d × %d, pied à la ligne %d" % (FRAMES, FW, FH, FOOT))
    print("SPRITE_OFFSET = Vector2(0.0, %.1f)" % (FH / 2 - FOOT))
    if "--sheet" in sys.argv:
        out = sys.argv[sys.argv.index("--sheet") + 1]
        bg = Image.new("RGBA", strip.size, (206, 214, 180, 255))
        bg.alpha_composite(strip)
        bg.resize((bg.width * 4, bg.height * 4), Image.NEAREST).save(out)


if __name__ == "__main__":
    main()
