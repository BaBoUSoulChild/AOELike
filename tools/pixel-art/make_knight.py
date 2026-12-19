#!/usr/bin/env python3
"""Dessine les premières versions des images du chevalier (#47).

Le chevalier est à cheval : il n'y a pas de dessin de départ comme pour le
soldat. Ce script décrit le cheval et son cavalier en volumes simples
(ellipsoïdes et « gélules ») et les dessine en pixel art, vus d'en haut à la
façon du jeu (projection isométrique : le sol est écrasé de moitié), avec
quatre tons par matière et un contour sombre. Le même modèle donne toutes
les directions et toutes les poses :

- repos (knight.png, et une image par direction), marche (4 images) et coup d'épée (4 images) pour 5 directions
  (e, se, s, ne, n) ; le jeu retourne les 3 autres (UnitAnimations.MIRROR_5) ;
- mort (4 images, vue de profil) : le cheval bascule sur le flanc ;
- le portrait du bouton de production.

Le cheval porte un caparaçon blanc semé d'hermine, le cavalier une cotte
d'armes blanche, un heaume d'acier et un écu aux bandes du Gwenn ha Du.

Images de 96 × 100 (décision du PO), pieds du cheval en bas au centre.
Ce sont des ébauches : elles se retouchent ensuite dans l'atelier de dessin
(tools/pixel-editor) ; relancer ce script écrase les retouches.

Usage (depuis la racine du repo) :
    python3 -B tools/pixel-art/make_knight.py          # écrit dans assets/shared
    python3 -B tools/pixel-art/make_knight.py --out d  # écrit dans le dossier d

Dépendances : Pillow, numpy.

REMPLACÉ par make_knight_v2.py (nouveau style), gardé pour mémoire.
ATTENTION : ce script part des anciens dessins du villageois,
en grand. Depuis make_humans_v2.py, ces dessins
sont réduits à leur taille d'affichage : relancer ce script tel quel donnerait
des personnages trop petits. Ne pas le relancer avant de le passer au nouveau
style.
"""
import argparse
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
UNITS = ROOT / "assets/shared/units"
UI = ROOT / "assets/shared/ui"

FW, FH = 96, 100
GROUND = (48, 93)  # pieds du cheval dans l'image
DIRS = {"e": 0.0, "se": 45.0, "s": 90.0, "ne": -45.0, "n": -90.0}

# Quatre tons par matière, du plus clair au plus sombre.
PALETTES = {
    "coat": [(156, 102, 60), (126, 78, 44), (96, 58, 34), (66, 40, 24)],
    "hair": [(70, 48, 32), (52, 36, 24), (38, 26, 16), (26, 18, 12)],
    "cloth": [(246, 245, 240), (224, 222, 216), (188, 186, 180), (142, 140, 136)],
    "ermine": [(30, 30, 34), (24, 24, 28), (20, 20, 24), (16, 16, 20)],
    "steel": [(206, 210, 220), (162, 166, 178), (114, 118, 130), (72, 76, 88)],
    "skin": [(240, 199, 154), (217, 162, 115), (168, 112, 74), (120, 80, 50)],
    "leather": [(120, 80, 46), (94, 60, 34), (68, 42, 24), (46, 28, 16)],
    "hoof": [(70, 62, 56), (52, 46, 42), (40, 34, 30), (30, 26, 22)],
    "black": [(46, 46, 52), (34, 34, 40), (24, 24, 30), (16, 16, 20)],
}
OUTLINE = (24, 18, 14, 255)
SHADOW = (0, 0, 0, 70)
LIGHT = np.array([-0.45, -0.35, 0.82])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


# ---------------------------------------------------------------------------
# Volumes : chaque fonction rend des points de surface (modèle u, v, z), leurs
# normales, et le nom de la matière de chaque point.
# u : vers l'avant du cheval, v : vers sa gauche, z : vers le haut.
# ---------------------------------------------------------------------------
def ellipsoid(c, r, material, n=1.0):
    a, b, h = r
    k = max(8, int(max(a, b, h) * 5 * n))
    th, ph = np.meshgrid(np.linspace(0, 2 * math.pi, 2 * k, endpoint=False), np.linspace(-math.pi / 2, math.pi / 2, k))
    th, ph = th.ravel(), ph.ravel()
    x = np.cos(ph) * np.cos(th)
    y = np.cos(ph) * np.sin(th)
    z = np.sin(ph)
    pts = np.stack([c[0] + a * x, c[1] + b * y, c[2] + h * z], 1)
    nrm = np.stack([x / a, y / b, z / h], 1)
    nrm /= np.linalg.norm(nrm, axis=1, keepdims=True)
    return pts, nrm, material


def capsule(p0, p1, r0, r1, material):
    p0, p1 = np.array(p0, float), np.array(p1, float)
    d = p1 - p0
    length = max(1e-6, np.linalg.norm(d))
    axis = d / length
    ref = np.array([0.0, 0.0, 1.0]) if abs(axis[2]) < 0.9 else np.array([1.0, 0.0, 0.0])
    e1 = np.cross(axis, ref)
    e1 /= np.linalg.norm(e1)
    e2 = np.cross(axis, e1)
    nt = max(4, int(length * 3))
    na = max(10, int(max(r0, r1) * 9))
    t, a = np.meshgrid(np.linspace(0, 1, nt), np.linspace(0, 2 * math.pi, na, endpoint=False))
    t, a = t.ravel(), a.ravel()
    radial = np.outer(np.cos(a), e1) + np.outer(np.sin(a), e2)
    r = (r0 + (r1 - r0) * t)[:, None]
    pts = p0 + np.outer(t, d) + radial * r
    out = [(pts, radial, material)]
    for p, rr in ((p0, r0), (p1, r1)):
        out.append(ellipsoid(p, (rr, rr, rr), material))
    return out


def rot_u(p, ang):
    """Rotation autour de l'axe v (lever ou baisser un membre vers l'avant)."""
    u, v, z = p
    ca, sa = math.cos(ang), math.sin(ang)
    return (u * ca - z * sa, v, u * sa + z * ca)


def limb(hip, ang, l1, l2, bend, r0, r1, r2, material):
    """Une jambe : de la hanche au genou, puis au sabot."""
    knee = np.array(hip) + np.array(rot_u((0, 0, -l1), ang))
    hoof = knee + np.array(rot_u((0, 0, -l2), ang + bend))
    parts = capsule(hip, knee, r0, r1, material) + capsule(knee, hoof, r1, r2, material)
    parts.append(ellipsoid(hoof + np.array([0.3, 0, 0.3]), (r2 + 0.4, r2 + 0.3, 1.2), "hoof"))
    return parts


# ---------------------------------------------------------------------------
# Le cheval et son cavalier
# ---------------------------------------------------------------------------
def model(walk=None, attack=None):
    """Les volumes d'une pose. walk : image de marche (0 à 3) ; attack : image
    du coup d'épée (0 à 3) ; aucun des deux : le repos."""
    parts = []
    bob = 0.0
    swing = [0.0, 0.0, 0.0, 0.0]  # avant gauche, avant droite, arrière gauche, arrière droite
    if walk is not None:
        ph = walk / 4.0 * 2 * math.pi
        bob = 0.8 * abs(math.sin(ph))
        s = 0.42 * math.sin(ph)
        swing = [s, -s, -s, s]  # le pas en diagonale
    z0 = bob
    # corps couvert du caparaçon
    parts.append(ellipsoid((0, 0, 31 + z0), (19, 8, 9.5), "cape"))
    parts.append(ellipsoid((12, 0, 31.5 + z0), (9, 7.5, 9.5), "cape"))
    parts.append(ellipsoid((-12, 0, 32 + z0), (10, 8.2, 9.5), "cape"))
    # encolure, crinière, tête, oreilles
    parts += capsule((15, 0, 35 + z0), (24, 0, 50 + z0), 6.0, 4.2, "coat")
    parts += capsule((15, 0, 41 + z0), (22.5, 0, 54 + z0), 2.6, 2.0, "hair")
    parts += capsule((24, 0, 52 + z0), (33, 0, 44 + z0), 4.0, 2.8, "coat")
    for side in (-1.6, 1.6):
        parts += capsule((23.5, side, 55 + z0), (23, side, 59 + z0), 1.1, 0.6, "coat")
    # rênes
    parts += capsule((31, 0, 45.5 + z0), (8, 0, 45 + z0), 0.6, 0.6, "leather")
    # queue
    parts += capsule((-21, 0, 35 + z0), (-27, 0, 18 + z0), 2.8, 1.4, "hair")
    # jambes : les plus lointaines d'abord n'a pas d'importance (tampon de profondeur)
    for i, (u, v) in enumerate(((13, 4.5), (13, -4.5), (-13, 4.5), (-13, -4.5))):
        back = i >= 2
        parts += limb((u, v, 27 + z0), swing[i], 13, 12 + z0, (0.35 if back else -0.25) * abs(swing[i]) * 2,
                      3.6 if back else 3.2, 2.2, 1.8, "coat")
    # cavalier : jambes, buste, tête et heaume
    for side in (6.5, -6.5):
        parts += capsule((-2, side * 0.8, 42 + z0), (4, side, 35 + z0), 2.6, 2.2, "leather")
        parts += capsule((4, side, 35 + z0), (2, side, 27 + z0), 2.2, 2.0, "leather")
    parts += capsule((-2, 0, 43 + z0), (-2.5, 0, 56 + z0), 6.0, 5.4, "tabard")
    parts.append(ellipsoid((-2.5, 0, 62 + z0), (4.4, 4.2, 4.6), "head"))
    parts += capsule((-2.5, 0, 66 + z0), (-2.5, 0, 68 + z0), 1.2, 0.5, "steel")  # cimier
    # écu au bras gauche, aux bandes du Gwenn ha Du
    parts.append(ellipsoid((0, 7.6, 50 + z0), (4.6, 1.1, 6.0), "shield"))
    parts += capsule((-2.5, 5.5, 55 + z0), (0, 7, 50 + z0), 1.8, 1.6, "tabard")
    # bras droit et épée
    poses = {
        None: ((3, -8, 49), (7, -8.5, 47), (9, -8.5, 63)),
        0: ((-4, -8, 60), (-5, -8.5, 66), (-14, -8.5, 74)),
        1: ((2, -9, 58), (8, -9.5, 59), (22, -9.5, 63)),
        2: ((5, -9, 50), (11, -9.5, 46), (22, -9.5, 36)),
        3: ((3, -8, 49), (7, -8.5, 47), (9, -8.5, 63)),
    }
    elbow, hand, tip = poses[attack]
    elbow = (elbow[0], elbow[1], elbow[2] + z0)
    hand = (hand[0], hand[1], hand[2] + z0)
    tip = (tip[0], tip[1], tip[2] + z0)
    parts += capsule((-2.5, -5.5, 55 + z0), elbow, 2.0, 1.8, "tabard")
    parts += capsule(elbow, hand, 1.8, 1.6, "tabard")
    parts.append(ellipsoid(hand, (1.6, 1.6, 1.6), "leather"))
    h = np.array(hand, float)
    d = np.array(tip, float) - h
    d /= np.linalg.norm(d)
    guard_axis = np.array([0.0, 1.0, 0.0])
    parts += capsule(h - guard_axis * 2.6 + d * 1.5, h + guard_axis * 2.6 + d * 1.5, 0.7, 0.7, "leather")
    parts += capsule(h + d * 2.0, np.array(tip, float), 0.9, 0.5, "blade")
    return parts


def material_color(name, pts, shade):
    """Le nom de la matière d'un volume devient une palette, selon l'endroit."""
    n = len(pts)
    pal = np.empty((n,), dtype=object)
    if name == "cape":
        pal[:] = "cloth"
        # mouchetures d'hermine en quinconce, sur le haut du caparaçon
        u, v, z = pts[:, 0], pts[:, 1], pts[:, 2]
        cell_u = np.floor((u + 40) / 7.0)
        cell_z = np.floor(z / 6.0)
        off = np.where(cell_z % 2 == 0, 0.0, 3.5)
        du = np.abs(((u + 40 + off) % 7.0) - 3.5)
        dz = np.abs((z % 6.0) - 3.0)
        spot = (du < 0.9) & (dz < 0.9) & (z > 24)
        pal[spot] = "ermine"
        pal[z < 23.5] = "cloth"
    elif name == "tabard":
        pal[:] = "cloth"
        u, z = pts[:, 0], pts[:, 2]
        spot = (np.abs((z % 5.0) - 2.5) < 0.7) & (np.abs(((u + 40) % 5.0) - 2.5) < 0.7) & (pts[:, 0] > -2)
        pal[spot] = "ermine"
    elif name == "head":
        # le heaume couvre tout, sauf une fente du visage vers l'avant
        pal[:] = "steel"
        face = (pts[:, 0] > -1.2) & (np.abs(pts[:, 2] - pts[:, 2].mean() - 0.4) < 0.8)
        pal[face] = "black"
    elif name == "shield":
        z = pts[:, 2]
        pal[:] = np.where(np.floor(z / 1.6) % 2 == 0, "black", "cloth")
    elif name == "blade":
        pal[:] = "steel"
    else:
        pal[:] = name
    return pal


def render(parts, heading_deg, roll=0.0, scale=1.0, size=(FW, FH), ground=GROUND):
    """Dessine les volumes vus dans cette direction (angle à l'écran, 0 = est,
    sens horaire), roulés de roll radians sur le flanc (la mort)."""
    th = math.radians(heading_deg)
    phi = math.atan2(2.0 * math.sin(th), math.cos(th))
    f = np.array([math.cos(phi), math.sin(phi)])
    left = np.array([f[1], -f[0]])
    all_pts, all_nrm, all_pal = [], [], []
    for pts, nrm, name in parts:
        all_pts.append(pts)
        all_nrm.append(nrm)
        all_pal.append(material_color(name, pts, None))
    pts = np.concatenate(all_pts)
    nrm = np.concatenate(all_nrm)
    pal = np.concatenate(all_pal)
    if roll:
        cr, sr = math.cos(roll), math.sin(roll)
        v, z = pts[:, 1].copy(), pts[:, 2].copy()
        pts[:, 1], pts[:, 2] = v * cr - z * sr, v * sr + z * cr
        nv, nz = nrm[:, 1].copy(), nrm[:, 2].copy()
        nrm[:, 1], nrm[:, 2] = nv * cr - nz * sr, nv * sr + nz * cr
        pts[:, 2] -= pts[:, 2].min()
        # le corps tombé reste centré sur sa place
        pts[:, 1] -= (pts[:, 1].min() + pts[:, 1].max()) / 2.0 * math.sin(roll)
    g = np.outer(pts[:, 0], f) + np.outer(pts[:, 1], left)
    gn = np.outer(nrm[:, 0], f) + np.outer(nrm[:, 1], left)
    wn = np.stack([gn[:, 0], gn[:, 1], nrm[:, 2]], 1)
    lum = wn @ LIGHT
    shade = np.where(lum > 0.72, 0, np.where(lum > 0.38, 1, np.where(lum > 0.05, 2, 3)))
    sx = np.round(ground[0] + g[:, 0] * scale).astype(int)
    sy = np.round(ground[1] + (g[:, 1] * 0.5 - pts[:, 2]) * scale).astype(int)
    depth = g[:, 1]
    w, h = size
    ok = (sx >= 0) & (sx < w) & (sy >= 0) & (sy < h)
    sx, sy, depth, shade, pal = sx[ok], sy[ok], depth[ok], shade[ok], pal[ok]
    idx = sy * w + sx
    order = np.lexsort((depth, idx))
    idx_s = idx[order]
    last = np.r_[idx_s[1:] != idx_s[:-1], True]
    keep = order[last]
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    # ombre au sol
    sh = Image.new("RGBA", size, (0, 0, 0, 0))
    ext = 26 * scale
    ImageDraw.Draw(sh).ellipse([ground[0] - ext, ground[1] - ext * 0.32, ground[0] + ext, ground[1] + ext * 0.32], fill=SHADOW)
    img.alpha_composite(sh)
    px = img.load()
    zbuf = np.full((h, w), -1e9)
    for i in keep:
        x, y = int(sx[i]), int(sy[i])
        px[x, y] = PALETTES[pal[i]][int(shade[i])] + (255,)
        zbuf[y, x] = depth[i]
    # contour : extérieur, et là où la profondeur saute (un membre devant le corps)
    solid = zbuf > -1e8
    out = img.copy()
    opx = out.load()
    for y in range(h):
        for x in range(w):
            if solid[y, x]:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    qx, qy = x + dx, y + dy
                    if 0 <= qx < w and 0 <= qy < h and solid[qy, qx] and zbuf[qy, qx] - zbuf[y, x] > 3.0:
                        opx[x, y] = OUTLINE
                        break
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                qx, qy = x + dx, y + dy
                if 0 <= qx < w and 0 <= qy < h and solid[qy, qx]:
                    opx[x, y] = OUTLINE
                    break
    return out


def strip(frames):
    out = Image.new("RGBA", (FW * len(frames), FH), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        out.alpha_composite(f, (FW * i, 0))
    return out


def portrait(villager_portrait: Image.Image) -> Image.Image:
    """Le cadre du portrait du villageois, avec le cavalier et la tête du
    cheval dessinés deux fois plus gros."""
    out = villager_portrait.convert("RGBA").copy()
    px = out.load()
    for y in range(4, 60):
        bg = px[4, y]
        for x in range(4, 60):
            px[x, y] = bg
    big = render(model(), 45.0, scale=2.0, size=(192, 200), ground=(96, 186))
    box = big.getbbox()
    # le haut du cavalier et la tête du cheval
    top = box[1]
    crop = big.crop((96 - 24, top - 6, 96 + 32, top + 50))
    out.alpha_composite(crop, (4, 4))
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    units = args.out or UNITS
    ui = args.out or UI
    units.mkdir(parents=True, exist_ok=True)
    n = 0
    render(model(), 0.0).save(units / "knight.png")
    n += 1
    for d, ang in DIRS.items():
        render(model(), ang).save(units / f"knight_idle_{d}.png")
        n += 1
        strip([render(model(walk=i), ang) for i in range(4)]).save(units / f"knight_walk_{d}.png")
        strip([render(model(attack=i), ang) for i in range(4)]).save(units / f"knight_attack_{d}.png")
        n += 2
    strip([render(model(), 0.0, roll=r) for r in (0.0, 0.4, 0.8, 1.1)]).save(units / "knight_death.png")
    portrait(Image.open(UI / "portrait_villager.png")).save(ui / "portrait_knight.png")
    print(f"{n + 2} images écrites")


if __name__ == "__main__":
    main()
