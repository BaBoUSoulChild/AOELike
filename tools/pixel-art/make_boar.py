#!/usr/bin/env python3
"""Dessine les ébauches du sanglier (#41).

Le sanglier est modélisé en volume : une vingtaine d'ellipsoïdes (corps,
garrot, crinière, tête, groin, défenses, oreilles, pattes, sabots, queue).
Chaque image est calculée en lançant un rayon par pixel, vu de trois quarts
comme le reste du jeu (caméra à 30° au-dessus du sol). La lumière vient du
haut à gauche ; chaque matière a 2 à 4 teintes, sans dégradé. Un contour
sombre entoure la silhouette et sépare les pièces qui se chevauchent. Le
grain du pelage est attaché au corps : il ne bouge pas d'une image à l'autre.

Les 5 directions dessinées (est, sud-est, sud, nord-est, nord) viennent du
même modèle, tourné : elles se ressemblent forcément. Le jeu obtient les 3
autres par effet miroir.

Images de 64 × 48, le point au sol (sous le ventre) en (32, 35) :
- boar_idle_<dir>.png    repos, 2 images (respiration) ;
- boar_walk_<dir>.png    marche, 4 images (pas alterné) ;
- boar_attack_<dir>.png  attaque, 4 images : recul, charge tête basse,
                         coup de boutoir, garde (la dernière sert aussi
                         entre deux coups) ;
- boar_hurt_<dir>.png    coup reçu, 2 images ;
- boar_death_<dir>.png   mort, 4 images : il titube, bascule, tombe sur le
                         flanc ; la dernière reste affichée ;
- boar_carcass_<dir>.png la carcasse, ressource de nourriture (#52) ;
- boar_carcass_eaten_<dir>.png la carcasse entamée (à moitié récoltée).

Ce sont des ébauches : elles se retouchent ensuite dans l'atelier de dessin
(tools/pixel-editor), comme les autres dessins.

Usage (depuis la racine du repo) :
    python3 tools/pixel-art/make_boar.py             # écrit dans assets/ (rangement : resources/dessins.cfg)
    python3 tools/pixel-art/make_boar.py --out d     # écrit dans le dossier d
    python3 tools/pixel-art/make_boar.py --sheet f   # planche agrandie, pour relire

Dépendances : Pillow, numpy.

REMPLACÉ pour les dessins du jeu par make_animals_v2.py (nouveau style), qui
reprend ce modèle ; gardé pour mémoire et pour make_food.py. Ne pas le
relancer : il écraserait les dessins au nouveau style.
"""
import art_paths
import argparse
import math
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
FW, FH = 64, 48            # taille d'une image
ANCHOR = (32.0, 35.0)      # point au sol, sous le ventre
ELEVATION = math.radians(30.0)
# Directions dessinées, dans l'ordre attendu par le jeu (UnitAnimations) :
# angle au sol vers lequel il regarde (0 = droite de l'écran, 90 = au fond).
DIRS = [("e", 0.0), ("se", -45.0), ("s", -90.0), ("ne", 45.0), ("n", 90.0)]
MODEL_SCALE = 0.92         # le modèle est décrit un peu plus grand que l'image
MODEL_SHIFT = -5.0         # recule le modèle : la tête dépasse plus que la queue

# Palette : de la teinte la plus sombre à la plus claire.
PALETTE = {
    "fur":   [(58, 45, 36), (88, 69, 53), (116, 92, 70), (142, 116, 88)],
    "dark":  [(30, 23, 19), (46, 36, 29), (66, 51, 41), (84, 66, 52)],
    "mane":  [(20, 15, 12), (34, 26, 21), (50, 39, 31)],
    "ear":   [(30, 23, 19), (52, 40, 32), (74, 57, 45)],
    "snout": [(112, 80, 72), (150, 108, 98), (182, 138, 124)],
    "tusk":  [(172, 162, 136), (220, 212, 188), (246, 240, 222)],
    "hoof":  [(26, 20, 16), (44, 36, 30)],
    "eye":   [(12, 9, 7), (12, 9, 7)],
    "meat":  [(104, 28, 24), (150, 44, 36), (186, 70, 58)],
}
GRAINY = {"fur", "dark", "mane"}       # matières au pelage grenu
OUTLINE = (24, 17, 13)
SHADOW = (32, 23, 17, 89)      # l'ombre des villageois
LIGHT = np.array([-0.55, -0.4, 0.75])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


# --- Rotations ----------------------------------------------------------------
def rot_x(deg: float) -> np.ndarray:
    """Roulis : l'axe du corps. Positif : le dos part vers la gauche (+y)."""
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    return np.array([[1, 0, 0], [0, c, s], [0, -s, c]], dtype=float)


def rot_y(deg: float) -> np.ndarray:
    """Tangage. Positif : le nez (+x) plonge vers le sol."""
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]], dtype=float)


def rot_z(deg: float) -> np.ndarray:
    """Lacet : vers où il regarde, au sol."""
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]], dtype=float)


class Part:
    """Un ellipsoïde : centre, rayons, orientation, matière, pièce."""

    def __init__(self, center, radii, mat, group, rot=None):
        self.center = np.array(center, dtype=float)
        self.radii = np.array(radii, dtype=float)
        self.rot = np.eye(3) if rot is None else rot
        self.mat = mat
        self.group = group

    def scaled(self, k: float) -> "Part":
        """Le même ellipsoïde, k fois plus grand (autour de l'origine)."""
        return Part(self.center * k, self.radii * k, self.mat, self.group, self.rot)

    def moved(self, rot: np.ndarray, pivot=(0, 0, 0), shift=(0, 0, 0)) -> "Part":
        pivot = np.array(pivot, dtype=float)
        return Part(rot @ (self.center - pivot) + pivot + np.array(shift, dtype=float),
                    self.radii, self.mat, self.group, rot @ self.rot)


# --- Le modèle ----------------------------------------------------------------
def boar(pose: dict) -> list:
    """Le sanglier dans une pose. Repère : il regarde vers +x, sa gauche est
    +y, le haut +z ; l'origine est au sol, sous le ventre."""
    breathe = pose.get("breathe", 0.0)
    dx, dz = pose.get("dx", 0.0), pose.get("dz", 0.0)
    head_pitch = pose.get("head", 0.0)
    legs = pose.get("legs", {})
    parts = []

    # tronc : la croupe, le garrot (plus haut et plus sombre), la crinière
    # noire sur l'échine
    swell = 1.0 + 0.05 * breathe
    parts.append(Part((-8, 0, 16.5), (12.5, 8.2 * swell, 8.6 * swell), "fur", "body"))
    parts.append(Part((5, 0, 18), (12.5, 8.8 * swell, 10.2 * swell), "fur", "body"))
    parts.append(Part((9, 0, 18.5), (6.5, 8.4 * swell, 9.6 * swell), "dark", "body"))
    parts.append(Part((0, 0, 26 + breathe * 0.4), (19, 2.2, 3.4), "mane", "body", rot_y(-8)))
    parts.append(Part((-20.5, 0, 15), (0.9, 0.9, 4.2), "mane", "tail", rot_y(-25)))

    # tête, autour de la nuque : massive, en coin, plus sombre que le corps
    neck = np.array([13.0, 0.0, 17.5])
    head = [
        Part((6.5, 0, -2), (9, 6.6, 7.2), "dark", "head", rot_y(20)),
        Part((14.5, 0, -6.5), (6.2, 4.0, 3.8), "dark", "head", rot_y(20)),
        Part((20.4, 0, -8.8), (1.2, 3.4, 3.1), "snout", "head", rot_y(20)),
        Part((16.5, 4.0, -9.0), (1.0, 1.0, 3.2), "tusk", "tusk", rot_y(-40)),
        Part((16.5, -4.0, -9.0), (1.0, 1.0, 3.2), "tusk", "tusk", rot_y(-40)),
        Part((1.0, 4.6, 6.2), (2.2, 1.4, 4.4), "ear", "ear", rot_y(-25) @ rot_x(-28)),
        Part((1.0, -4.6, 6.2), (2.2, 1.4, 4.4), "ear", "ear", rot_y(-25) @ rot_x(28)),
        Part((9.0, 5.6, 1.2), (1.1, 1.1, 1.1), "eye", "eye"),
        Part((9.0, -5.6, 1.2), (1.1, 1.1, 1.1), "eye", "eye"),
    ]
    hrot = rot_y(head_pitch)
    for p in head:
        parts.append(Part(hrot @ p.center + neck, p.radii, p.mat, p.group, hrot @ p.rot))

    # pattes : courtes, sombres, sabot noir
    hips = {"fl": (11, 4.6), "fr": (11, -4.6), "hl": (-12, 4.6), "hr": (-12, -4.6)}
    for leg, (hx, hy) in hips.items():
        hip = np.array([hx, hy, 12.0])
        r = rot_y(-legs.get(leg, 0.0))
        for off, radii, mat in [(-4.5, (3.0, 2.5, 5.4), "dark"),
                                (-8.4, (1.8, 1.7, 3.6), "dark"),
                                (-11.3, (2.0, 1.9, 1.3), "hoof")]:
            parts.append(Part(r @ np.array([0, 0, off]) + hip, radii, mat, "leg_" + leg, r))

    # carcasse : la chair à vif sur le flanc ; entamée, les côtes apparaissent
    if pose.get("meat"):
        parts.append(Part((-3, -8.2, 16), (7, 1.4, 4.5), "meat", "meat"))
    if pose.get("eaten"):
        parts.append(Part((-2, -7.6, 16.5), (12, 2.0, 7.5), "meat", "meat"))
        for rx in (-9, -5, -1, 3):
            parts.append(Part((rx, -8.4, 16.5), (0.9, 1.2, 6.0), "tusk", "rib", rot_y(-12)))

    moved = [p.moved(np.eye(3), shift=(dx + MODEL_SHIFT, 0, dz)) for p in parts]

    # mort : il bascule sur le flanc gauche, autour du bord de son ventre
    roll = pose.get("roll", 0.0)
    if roll:
        pivot = (0.0, 8.5, 0.0)
        r = rot_x(roll)
        moved = [p.moved(r, pivot) for p in moved]
        # recentré : le corps reste au-dessus du point au sol
        a = math.radians(roll)
        back = 8.0 * (1 - math.cos(a)) + 15.0 * math.sin(a)
        moved = [p.moved(np.eye(3), shift=(0, -back * 0.6, 0)) for p in moved]
    return [p.scaled(MODEL_SCALE) for p in moved]


# --- Le rendu -----------------------------------------------------------------
def render(parts: list, yaw: float, shadow=(20.0, 10.0), size=(FW, FH), anchor=ANCHOR,
           palette=None) -> Image.Image:
    """Image du modèle vu de trois quarts. shadow : rayons de l'ombre au sol
    (None : pas d'ombre). Sert aussi à make_food.py (icône, viande portée)."""
    palette = palette or PALETTE
    fw, fh = size
    se, ce = math.sin(ELEVATION), math.cos(ELEVATION)
    ex = np.array([1.0, 0.0, 0.0])            # droite de l'écran
    ey = np.array([0.0, -se, -ce])            # bas de l'écran
    view = np.array([0.0, ce, -se])           # regard de la caméra
    ys, xs = np.mgrid[0:fh, 0:fw]
    sx = xs + 0.5 - anchor[0]
    sy = ys + 0.5 - anchor[1]
    origin = sx[..., None] * ex + sy[..., None] * ey - 200.0 * view

    yaw_rot = rot_z(yaw)
    depth = np.full((fh, fw), np.inf)
    part_idx = np.full((fh, fw), -1)
    normal = np.zeros((fh, fw, 3))
    grain = np.zeros((fh, fw))
    for i, p in enumerate(parts):
        c = yaw_rot @ p.center
        rot = yaw_rot @ p.rot
        o = ((origin - c) @ rot) / p.radii
        d = (view @ rot) / p.radii
        a = d @ d
        b = 2.0 * (o @ d)
        cc = np.einsum("ijk,ijk->ij", o, o) - 1.0
        disc = b * b - 4 * a * cc
        hit = disc >= 0
        t = np.where(hit, (-b - np.sqrt(np.maximum(disc, 0))) / (2 * a), np.inf)
        closer = hit & (t < depth)
        if not closer.any():
            continue
        depth[closer] = t[closer]
        part_idx[closer] = i
        local = o + np.where(hit, t, 0.0)[..., None] * d   # sur la sphère unité
        n = (local / p.radii) @ rot.T
        n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-9
        normal[closer] = n[closer]
        # grain du pelage, attaché au corps
        cell = np.floor(local * p.radii * 0.75)
        h = np.sin(cell @ np.array([12.9898, 78.233, 37.719]) + i * 3.1) * 43758.5453
        grain[closer] = (h - np.floor(h))[closer]

    img = np.zeros((fh, fw, 4), dtype=np.uint8)
    body = part_idx >= 0

    # ombre au sol, sous le corps
    if shadow:
        t0 = -origin[..., 2] / view[2]
        ground = origin + t0[..., None] * view
        g = ground @ yaw_rot                   # au sol, dans son repère
        in_shadow = (g[..., 0] / shadow[0]) ** 2 + (g[..., 1] / shadow[1]) ** 2 <= 1.0
        img[in_shadow & ~body] = SHADOW

    # teintes : lumière, pelage grenu
    lam = np.clip(normal @ LIGHT, 0.0, 1.0)
    for y, x in zip(*np.nonzero(body)):
        p = parts[part_idx[y, x]]
        tones = palette[p.mat]
        k = len(tones)
        tone = min(k - 1, int(lam[y, x] ** 0.85 * k))
        if p.mat in GRAINY:
            if grain[y, x] < 0.16:
                tone = max(0, tone - 1)
            elif grain[y, x] > 0.94:
                tone = min(k - 1, tone + 1)
        img[y, x] = (*tones[tone], 255)

    # trait entre deux pièces qui se chevauchent : sur la plus éloignée
    for y, x in zip(*np.nonzero(body)):
        p = parts[part_idx[y, x]]
        for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= ny < fh and 0 <= nx < fw and part_idx[ny, nx] >= 0:
                q = parts[part_idx[ny, nx]]
                if q.group != p.group and depth[ny, nx] < depth[y, x] - 3.0 \
                        and p.mat not in ("eye",):
                    img[y, x] = (*palette[p.mat][0], 255)
                    break

    # contour extérieur
    out = img.copy()
    for y in range(fh):
        for x in range(fw):
            if body[y, x]:
                continue
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < fh and 0 <= nx < fw and body[ny, nx]:
                    out[y, x] = (*OUTLINE, 255)
                    break
    return Image.fromarray(out, "RGBA")


def strip(poses: list, yaw: float) -> Image.Image:
    sheet = Image.new("RGBA", (FW * len(poses), FH))
    for i, pose in enumerate(poses):
        sheet.paste(render(boar(pose), yaw), (i * FW, 0))
    return sheet


# --- Les animations -----------------------------------------------------------
def walk_pose(i: int) -> dict:
    """Pas alterné : chaque patte est décalée d'un quart de cycle."""
    p = i * math.pi / 2
    swing = 24.0
    return {"legs": {"fl": swing * math.sin(p), "hl": swing * math.sin(p + math.pi / 2),
                     "fr": swing * math.sin(p + math.pi), "hr": swing * math.sin(p + 3 * math.pi / 2)},
            "dz": 0.6 if i % 2 else 0.0, "head": 2.0 if i % 2 else 0.0}


DEATH_END = {"roll": 90.0, "head": 12.0, "legs": {"fl": 18, "fr": 10, "hl": -14, "hr": -6}}
ANIMS = {
    "idle": [{}, {"breathe": 1.0, "head": 2.0}],
    "walk": [walk_pose(i) for i in range(4)],
    "attack": [
        {"dx": -2.5, "head": -12.0, "legs": {"fl": 12, "fr": 8, "hl": -6, "hr": -4}},
        {"dx": 1.5, "head": 16.0, "dz": 0.5, "legs": {"fl": -14, "fr": -8, "hl": -26, "hr": -20}},
        {"dx": 1.5, "dz": 1.0, "head": -24.0, "legs": {"fl": 8, "fr": 14, "hl": -22, "hr": -28}},
        {"head": 10.0, "legs": {"fl": 6, "fr": -4, "hl": -6, "hr": 4}},
    ],
    "hurt": [
        {"dx": -2.0, "head": -18.0, "legs": {"fl": 16, "fr": 12, "hl": -8, "hr": -10}},
        {"dx": -1.0, "head": -8.0, "legs": {"fl": 8, "fr": 6, "hl": -4, "hr": -5}},
    ],
    "death": [
        {"dz": -1.0, "head": 22.0, "roll": 12.0, "legs": {"fl": 14, "fr": -6, "hl": -4, "hr": 6}},
        {"head": 16.0, "roll": 45.0, "legs": {"fl": 18, "fr": 4, "hl": -10, "hr": 0}},
        {"head": 14.0, "roll": 78.0, "legs": {"fl": 22, "fr": 12, "hl": -16, "hr": -8}},
        DEATH_END,
    ],
    "carcass": [dict(DEATH_END, meat=True)],
    "carcass_eaten": [dict(DEATH_END, eaten=True)],
}


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--out", default=art_paths.UNITS)
    ap.add_argument("--sheet", help="planche agrandie de toutes les images (PNG)")
    args = ap.parse_args()
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    rows = []
    for anim, poses in ANIMS.items():
        for d, yaw in DIRS:
            img = strip(poses, yaw)
            img.save(out / f"boar_{anim}_{d}.png")
            rows.append(img)
        print(f"boar_{anim}_*.png : {len(poses)} image(s) × {len(DIRS)} directions")
    if args.sheet:
        width = max(r.width for r in rows)
        sheet = Image.new("RGBA", (width, FH * len(rows)), (88, 128, 66, 255))
        for i, r in enumerate(rows):
            sheet.alpha_composite(r, (0, i * FH))
        sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST).save(args.sheet)


if __name__ == "__main__":
    main()
