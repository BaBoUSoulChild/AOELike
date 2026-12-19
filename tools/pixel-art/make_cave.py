"""La grotte (#133) : une colline rocheuse de 10 × 8 tuiles, vue de
l'extérieur, avec une entrée de 2 tuiles sur sa face avant.

    python3 -B tools/pixel-art/make_cave.py [--sheet APERCU.png]

Écrit assets/shared/world/cave.png. La colline est un relief (un dôme
irrégulier de 8 m au plus) dessiné point par point, de l'arrière vers
l'avant, éclairé d'en haut à gauche comme les autres dessins du jeu : granit
gris, mousse sur le dessus, quelques touffes au pied. L'entrée est une
ouverture sombre au milieu de la face qui regarde le bas de l'écran (le côté
y = 8 de l'emprise).

Ancrage : le point (ANCHOR_X, ANCHOR_Y) de l'image est le centre de
l'emprise au sol (scenes/entities/cave.gd, ANCHOR). Première version, à
retoucher dans l'atelier ; relancer ce script écrase les retouches.
"""

import argparse
import math
import pathlib

import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets/shared/world/cave.png"

TILE_W, TILE_H = 128, 64
W, D = 10, 8            # emprise, en tuiles (x, y)
PX_PER_M = 30.0          # hauteur à l'écran d'un mètre (resources/echelle.cfg)
HEIGHT_M = 8.0           # hauteur du sommet
MOUTH = (4.0, 6.0)       # l'entrée : de x = 4 à x = 6 sur la face y = D
STEP = 1.0 / 64.0        # finesse du relief, en tuiles
SEED = 133

# l'image : le losange de l'emprise et la hauteur au-dessus
IMG_W = (W + D) * TILE_W // 2 + 8
TOP = int(HEIGHT_M * PX_PER_M) + 24
IMG_H = (W + D) * TILE_H // 2 + TOP + 8
# position à l'écran du coin (0, 0) de l'emprise dans l'image
ORIGIN_X = D * TILE_W // 2 + 4
ORIGIN_Y = TOP


def screen(u, v):
    """Coordonnées d'emprise (en tuiles, coin en (0, 0)) vers l'image."""
    return ORIGIN_X + (u - v) * TILE_W / 2, ORIGIN_Y + (u + v) * TILE_H / 2


ANCHOR_X, ANCHOR_Y = (int(round(c)) for c in screen(W / 2, D / 2))


def value_noise(shape, scale, rng):
    """Bruit doux : une grille grossière agrandie par interpolation."""
    gh, gw = int(shape[0] / scale) + 2, int(shape[1] / scale) + 2
    g = rng.random((gh, gw))
    ys = np.linspace(0, gh - 1.001, shape[0])
    xs = np.linspace(0, gw - 1.001, shape[1])
    y0, x0 = ys.astype(int), xs.astype(int)
    fy, fx = (ys - y0)[:, None], (xs - x0)[None, :]
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    a = g[y0][:, x0]
    b = g[y0][:, x0 + 1]
    c = g[y0 + 1][:, x0]
    d = g[y0 + 1][:, x0 + 1]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def build():
    rng = np.random.default_rng(SEED)
    us = np.arange(0, W + 1e-6, STEP)
    vs = np.arange(0, D + 1e-6, STEP)
    U, V = np.meshgrid(us, vs)
    # un dôme irrégulier, aux flancs raides : 1 au centre, 0 sur le bord
    nu, nv = (U - W / 2) / (W / 2), (V - D / 2) / (D / 2)
    r = np.sqrt(nu * nu + nv * nv)
    bumps = value_noise(U.shape, 48, rng) * 0.6 + value_noise(U.shape, 20, rng) * 0.15
    wobble = 0.82 + 0.25 * value_noise(U.shape, 60, rng)
    body = np.clip((wobble - r) / 0.35, 0.0, 1.0)
    body = body * body * (3 - 2 * body)
    top = np.clip(1.0 - r * 0.7, 0.0, 1.0)
    h = HEIGHT_M * body * (0.55 + 0.45 * top) * (0.8 + 0.4 * bumps)
    # l'entrée : une arche sombre dans la face avant (côté y = D)
    mouth_c = (MOUTH[0] + MOUTH[1]) / 2
    mouth_half = (MOUTH[1] - MOUTH[0]) / 2
    arch_h = HEIGHT_M * 0.42
    front = V > D * 0.55
    across = np.abs(U - mouth_c) / mouth_half
    in_mouth = front & (across < 1.0) & (h < arch_h * np.sqrt(np.clip(1.0 - across * across, 0.0, 1.0)) + 0.4) & (h > 0.15)
    depth = np.clip(1.0 - across, 0.0, 1.0)
    # éclairage venu de la gauche, comme le Town Center : la face avant gauche
    # est claire, la face avant droite dans l'ombre
    dhdu = np.gradient(h, STEP, axis=1)
    dhdv = np.gradient(h, STEP, axis=0)
    light = np.array([-0.45, 0.6, 1.0])
    light /= np.linalg.norm(light)
    n = np.stack([-dhdu / 3.0, -dhdv / 3.0, np.ones_like(h)], axis=-1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    shade = np.clip(n @ light, 0.0, 1.0)

    grain = value_noise(U.shape, 2.5, rng)
    cracks = value_noise(U.shape, 1.2, rng)
    moss = value_noise(U.shape, 10, rng)

    # nouveau style (docs/12-direction-artistique.md) : roche taupe rosé et
    # lilas, mousse vert tendre, aucun noir ; de grands aplats, peu de grain
    granite = [np.array(c) for c in [(0x8f, 0x7a, 0x80), (0xad, 0x9a, 0xa8), (0xc8, 0xb8, 0xc4),
                                     (0xdd, 0xd0, 0xd8), (0xef, 0xe6, 0xea)]]
    moss_cols = [np.array(c) for c in [(0x7f, 0xb0, 0x8a), (0xa9, 0xcf, 0x9c), (0xd4, 0xe8, 0xb8)]]

    level = np.clip(shade * 0.92 + grain * 0.08 - 0.12, 0.0, 0.999)
    idx = (level * len(granite)).astype(int)
    col = np.zeros(U.shape + (3,), dtype=np.float32)
    for i, c in enumerate(granite):
        col[idx == i] = c
    # fissures : un peu plus sombres
    col[cracks > 0.8] = col[cracks > 0.8] * 0.82 + np.array([0x7a, 0x4a, 0x5a]) * 0.18
    # mousse sur les replats du dessus
    flat = (n[..., 2] > 0.93) & (h > HEIGHT_M * 0.35) & (moss > 0.45)
    midx = np.clip(((shade + moss * 0.3) * len(moss_cols)).astype(int), 0, len(moss_cols) - 1)
    for i, c in enumerate(moss_cols):
        col[flat & (midx == i)] = c
    # le pied : herbe et terre mêlées
    foot = h < 0.6
    col[foot & (grain > 0.5)] = (0x9c, 0xc7, 0x93)
    col[foot & (grain <= 0.5)] = (0xd9, 0xa9, 0x82)
    # l'entrée : un prune profond au fond (jamais noir), plus clair sur les bords
    dark = np.array([0x5e, 0x4a, 0x6a])
    mix = np.clip(0.55 + depth * 0.6, 0.0, 1.0)[..., None]
    col = np.where(in_mouth[..., None], col * (1 - mix) + dark * mix, col)
    visible_pt = h > 0.12

    # projection, de l'arrière vers l'avant : le plus proche de l'écran gagne
    sx, sy = screen(U, V)
    sy = sy - h * PX_PER_M
    keep = visible_pt.ravel()
    order = np.argsort((U + V).ravel()[keep], kind="stable")
    px = np.round(sx.ravel()[keep][order]).astype(int)
    py = np.round(sy.ravel()[keep][order]).astype(int)
    c = col.reshape(-1, 3)[keep][order]
    img = np.zeros((IMG_H, IMG_W, 4), dtype=np.uint8)
    for dx in (0, 1):
        for dy in (0, 1, 2):
            x = np.clip(px + dx, 0, IMG_W - 1)
            y = np.clip(py + dy, 0, IMG_H - 1)
            img[y, x, :3] = c.astype(np.uint8)
            img[y, x, 3] = 255
    # nouveau style : montrée à l'échelle 1, pixel pour pixel ; un filtre de
    # mode efface les rayures de la projection et laisse des aplats
    # (calculée à demi-taille pour ne laisser aucun trou, puis agrandie)
    from PIL import ImageFilter
    small = Image.fromarray(img).resize((IMG_W // 2, IMG_H // 2), Image.NEAREST)
    big = np.asarray(small.resize((IMG_W // 2 * 2, IMG_H // 2 * 2), Image.NEAREST)).copy()
    big[big[..., 3] == 0, :3] = (0x8f, 0x7a, 0x80)
    rgb = Image.fromarray(big[..., :3]).filter(ImageFilter.ModeFilter(5))
    out = Image.fromarray(np.dstack([np.asarray(rgb), big[..., 3]]))
    # contour prune d'un pixel autour de la silhouette
    a = np.asarray(out)[..., 3] > 0
    ring = np.zeros_like(a)
    ring[1:, :] |= a[:-1, :]
    ring[:-1, :] |= a[1:, :]
    ring[:, 1:] |= a[:, :-1]
    ring[:, :-1] |= a[:, 1:]
    ring &= ~a
    arr = np.asarray(out).copy()
    arr[ring] = (0x8f, 0x7a, 0x80, 255)
    return Image.fromarray(arr)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sheet", help="aperçu agrandi ×2")
    args = ap.parse_args()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img = build()
    img.save(OUT)
    print(f"{OUT.relative_to(ROOT)} : {img.size[0]} × {img.size[1]}, ancrage ({ANCHOR_X}, {ANCHOR_Y})")
    if args.sheet:
        img.resize((img.size[0] * 2, img.size[1] * 2), Image.NEAREST).save(args.sheet)


if __name__ == "__main__":
    main()
