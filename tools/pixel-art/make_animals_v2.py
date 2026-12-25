"""Les animaux au nouveau style (docs/12-direction-artistique.md) : le
sanglier et son marcassin, le lapin et son lapereau, le cerf et son faon.

    python3 -B tools/pixel-art/make_animals_v2.py [--sheet planche.png]

Chaque animal est un modèle en volumes (des ellipsoïdes), comme l'ancien
sanglier (make_boar.py, dont on reprend le repère et les rotations) : un
rayon par pixel, vu de trois quarts (caméra à 30° au-dessus du sol). Le rendu
suit les règles du nouveau style :
- dessiné à sa taille d'affichage, montré à l'échelle 1 (pixels réguliers) ;
- des teintes douces, sans noir : les ombres vont vers le prune ;
- des aplats (trois ou quatre teintes par matière, pas de grain) ;
- un contour coloré (la teinte sombre voisine, un peu plus claire côté
  lumière), comme les humains ;
- une ombre ronde, prune et transparente, au sol.

Le sanglier a 5 directions dessinées (e, se, s, ne, n), le jeu retourne les
3 autres ; le lapin et le cerf sont de profil, tournés vers la droite.

Écrit dans assets/ (rangement : resources/dessins.cfg) :
- boar_<activité>_<d>.png (64 × 48, point au sol en (32, 33)) : idle (2),
  walk (4), attack (4), hurt (2), death (4), carcass et carcass_eaten (1) ;
  boarlet_<activité>_<d>.png, le marcassin roux rayé de beige (décision du
  PO, question 18) ;
- rabbit_<activité>.png (16 × 14, sol en y = 13) et kit_ : idle (2), walk (4,
  il bondit), death (3), carcass, carcass_eaten (lapin seulement) ;
- deer_<activité>.png (80 × 60, sol en y = 56) et fawn_ (tacheté de blanc).
Relancer ce script écrase les retouches faites dans l'atelier.
"""

import art_paths
import math
import pathlib
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import make_boar as mb  # noqa: E402  (repère, rotations, modèle du sanglier)

Part, rot_x, rot_y, rot_z = mb.Part, mb.rot_x, mb.rot_y, mb.rot_z
ROOT = pathlib.Path(__file__).resolve().parents[2]
UNITS = art_paths.UNITS
ELEVATION = math.radians(30.0)
LIGHT = np.array([-0.55, -0.4, 0.75])
LIGHT = LIGHT / np.linalg.norm(LIGHT)
SHADOW = (70, 40, 70, 70)          # l'ombre des humains : prune, transparente
EYE = (42, 34, 64)
GLINT = (255, 255, 255)

# --- Palette « Pop'n soir » : de l'ombre à la lumière --------------------------
PAL = {
    # sanglier : brun prune, la tête et les pattes plus sombres
    "fur":   [(98, 62, 68), (132, 88, 80), (166, 120, 96), (196, 154, 118)],
    "dark":  [(78, 50, 62), (104, 68, 72), (134, 92, 84), (162, 120, 100)],
    "mane":  [(66, 42, 60), (88, 58, 70), (112, 78, 82)],
    "ear":   [(78, 50, 62), (110, 74, 78), (140, 100, 92)],
    "snout": [(178, 112, 116), (214, 148, 142), (238, 184, 168)],
    "tusk":  [(204, 186, 170), (238, 228, 208), (252, 248, 236)],
    "hoof":  [(70, 46, 62), (96, 66, 76)],
    "eye":   [EYE, EYE],
    "meat":  [(160, 64, 78), (204, 96, 98), (236, 142, 126)],
    # lapin : gris-brun doux, ventre et queue crème
    "rfur":  [(118, 94, 104), (152, 126, 126), (186, 160, 148), (214, 194, 174)],
    "rpale": [(196, 182, 180), (228, 218, 206), (248, 242, 230)],
    "rear":  [(152, 126, 126), (220, 160, 160)],
    # cerf : caramel, ventre clair, croupe blanche, bois crème
    "dfur":  [(138, 82, 76), (176, 112, 86), (210, 146, 104), (234, 184, 134)],
    "dpale": [(196, 158, 136), (226, 196, 164), (244, 222, 192)],
    "dwhite": [(204, 194, 200), (236, 230, 226), (250, 246, 240)],
    "dmuz":  [(96, 62, 72), (126, 86, 86), (156, 116, 104)],
    "antler": [(148, 118, 112), (196, 170, 142), (228, 210, 178)],
}
YOUNG = {
    # marcassin : roux clair, rayé de beige
    "boarlet": {"fur": [(150, 84, 62), (186, 116, 78), (214, 148, 100), (236, 180, 130)],
                "dark": [(130, 74, 62), (166, 104, 76), (196, 136, 96), (222, 168, 122)],
                "mane": [(120, 70, 62), (150, 94, 74), (180, 122, 92)],
                "stripe": [(214, 182, 140), (236, 212, 168), (248, 232, 196), (252, 242, 214)]},
    # lapereau : la robe du lapin, plus claire
    "kit": {"rfur": [(140, 116, 122), (176, 150, 146), (208, 184, 168), (230, 214, 194)]},
    # faon : la robe du cerf, tachetée de blanc
    "fawn": {"spot": [(226, 214, 206), (244, 236, 226), (252, 248, 240), (252, 248, 240)]},
}


# --- Le rendu ------------------------------------------------------------------
def render(parts, yaw, size, anchor, shadow, pal, stripes=None, spots=None, glint=True):
    """Le modèle vu de trois quarts, à sa taille d'affichage.
    stripes / spots : matières rayées (marcassin) ou tachetées (faon)."""
    fw, fh = size
    se, ce = math.sin(ELEVATION), math.cos(ELEVATION)
    ex = np.array([1.0, 0.0, 0.0])
    ey = np.array([0.0, -se, -ce])
    view = np.array([0.0, ce, -se])
    ys, xs = np.mgrid[0:fh, 0:fw]
    sx = xs + 0.5 - anchor[0]
    sy = ys + 0.5 - anchor[1]
    origin = sx[..., None] * ex + sy[..., None] * ey - 200.0 * view
    yaw_rot = rot_z(yaw)
    depth = np.full((fh, fw), np.inf)
    idx = np.full((fh, fw), -1)
    normal = np.zeros((fh, fw, 3))
    local_pt = np.zeros((fh, fw, 3))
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
        idx[closer] = i
        local = o + np.where(hit, t, 0.0)[..., None] * d
        n = (local / p.radii) @ rot.T
        n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-9
        normal[closer] = n[closer]
        local_pt[closer] = (local * p.radii)[closer]
    body = idx >= 0
    lam = np.clip(normal @ LIGHT, 0.0, 1.0)
    rgb = {}
    for y, x in zip(*np.nonzero(body)):
        p = parts[idx[y, x]]
        mat = p.mat
        lp = local_pt[y, x]
        if stripes and mat in stripes and abs(math.sin(lp[2] * 1.3)) > 0.82:
            mat = "stripe"
        if spots and mat in spots and lp[2] > 0:
            h = math.sin(math.floor(lp[0] / 2.2) * 12.99 + math.floor(lp[1] / 2.2) * 78.2) * 43758.5
            if h - math.floor(h) < 0.22:
                mat = "spot"
        tones = pal[mat]
        tone = min(len(tones) - 1, int(lam[y, x] ** 0.85 * len(tones)))
        rgb[(x, y)] = tones[tone]
    # trait entre deux pièces qui se chevauchent : sur la plus éloignée
    for (x, y), col in list(rgb.items()):
        p = parts[idx[y, x]]
        if p.mat == "eye":
            continue
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if (nx, ny) in rgb:
                q = parts[idx[ny, nx]]
                if q.group != p.group and depth[ny, nx] < depth[y, x] - 3.0:
                    rgb[(x, y)] = pal[p.mat][0]
                    break
    # l'œil : un reflet blanc quand il est assez grand
    eyes = [(x, y) for (x, y) in rgb if parts[idx[y, x]].mat == "eye"]
    if glint and len(eyes) >= 3:
        for grp in _groups(eyes):
            if len(grp) >= 3:
                rgb[min(grp, key=lambda q: (q[1], q[0]))] = GLINT
    im = Image.new("RGBA", (fw, fh))
    px = im.load()
    for (x, y), c in rgb.items():
        px[x, y] = (*c, 255)
    # contour coloré : la teinte voisine la plus sombre, plus claire côté lumière
    src = im.copy()
    s = src.load()
    def at(x, y):
        return s[x, y] if 0 <= x < fw and 0 <= y < fh else (0, 0, 0, 0)
    for y in range(fh):
        for x in range(fw):
            if s[x, y][3]:
                continue
            n = [at(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if at(x + a, y + b)[3]]
            if not n:
                continue
            c = min(n, key=lambda c: sum(c[:3]))
            lit = (at(x + 1, y)[3] or at(x, y + 1)[3]) and not (at(x - 1, y)[3] or at(x, y - 1)[3])
            f = 0.62 if lit else 0.45
            px[x, y] = (int(c[0] * f + 10), int(c[1] * f * 0.85), int(c[2] * f + 22), 255)
    if shadow:
        t0 = -origin[..., 2] / view[2]
        ground = origin + t0[..., None] * view
        g = ground @ yaw_rot
        under = (g[..., 0] / shadow[0]) ** 2 + (g[..., 1] / shadow[1]) ** 2 <= 1.0
        sh = Image.new("RGBA", (fw, fh))
        sp = sh.load()
        for y, x in zip(*np.nonzero(under)):
            sp[x, y] = SHADOW
        sh.alpha_composite(im)
        im = sh
    return im


def _groups(points):
    out = []
    for p in sorted(points):
        for g in out:
            if any(abs(p[0] - q[0]) <= 1 and abs(p[1] - q[1]) <= 1 for q in g):
                g.append(p)
                break
        else:
            out.append([p])
    return out


def seg(a, b, r, mat, group):
    """Un ellipsoïde long de a à b (rayon r) : un os de patte, un andouiller."""
    a, b = np.array(a, float), np.array(b, float)
    mid, v = (a + b) / 2, b - a
    length = np.linalg.norm(v) / 2 + r * 0.5
    z = v / (np.linalg.norm(v) + 1e-9)
    x = np.cross([0.0, 1.0, 0.0], z)
    if np.linalg.norm(x) < 1e-6:
        x = np.array([1.0, 0.0, 0.0])
    x /= np.linalg.norm(x)
    y = np.cross(z, x)
    return Part(mid, (r, r, length), mat, group, np.column_stack([x, y, z]))


def turned(parts, rot, pivot, groups):
    """Tourne les pièces de ces groupes autour d'un pivot (tête, cou)."""
    return [p.moved(rot, pivot) if p.group in groups else p for p in parts]


def rolled(parts, roll, side):
    """Il bascule sur le flanc, le dos vers nous (roulis autour du bord du
    ventre), puis reposé au sol : son point le plus bas touche le sol."""
    if not roll:
        return parts
    out = [p.moved(rot_x(-roll), (0.0, -side, 0.0)) for p in parts]
    low = min(p.center[2] - math.sqrt(sum((p.rot[2, k] * p.radii[k]) ** 2 for k in range(3)))
              for p in out if roll < 50 or not p.group.startswith("leg"))   # couché : le corps au sol
    mid = np.mean([p.center[1] for p in out if p.group == "body"])
    return [p.moved(np.eye(3), shift=(0, -mid, -low)) for p in out]


# --- Le sanglier -------------------------------------------------------------
BOAR_K = 0.8                        # l'ancien modèle était affiché × 0,8
BOAR_SIZE, BOAR_ANCHOR = (64, 48), (32.0, 33.0)
BOAR_DIRS = [("e", 0.0), ("se", -45.0), ("s", -90.0), ("ne", 45.0), ("n", 90.0)]


def boar(pose):
    # un groin un peu plus rond et des yeux plus grands : plus doux
    parts = mb.boar(pose)
    out = []
    for p in parts:
        if p.mat == "eye":
            p = Part(p.center, p.radii * 1.5, p.mat, p.group, p.rot)
        elif p.mat == "snout":
            p = Part(p.center, p.radii * np.array([1.3, 1.1, 1.1]), p.mat, p.group, p.rot)
        out.append(p.scaled(BOAR_K))
    return out


def boar_strip(anim, yaw, young=False):
    poses = mb.ANIMS[anim]
    pal = dict(PAL, **(YOUNG["boarlet"] if young else {}))
    sheet = Image.new("RGBA", (BOAR_SIZE[0] * len(poses), BOAR_SIZE[1]))
    for i, pose in enumerate(poses):
        sheet.paste(render(boar(pose), yaw, BOAR_SIZE, BOAR_ANCHOR, (16.0, 8.0), pal,
                           stripes={"fur"} if young else None), (i * BOAR_SIZE[0], 0))
    return sheet


# --- Le lapin --------------------------------------------------------------------
RABBIT_SIZE, RABBIT_ANCHOR = (16, 14), (8.0, 13.0)


def rabbit(pose):
    """Repère du sanglier : il regarde vers +x, origine au sol sous le ventre."""
    head_down = pose.get("graze", 0.0)
    lift, stretch = pose.get("lift", 0.0), pose.get("stretch", 0.0)
    p = [
        Part((-0.8, 0, 3.0 + lift), (3.4 + stretch, 2.4, 2.4), "rfur", "body", rot_y(-6 * stretch)),
        Part((-2.0, 0, 2.6 + lift), (2.4, 2.5, 2.3), "rfur", "body"),
        Part((-0.4, 0, 2.0 + lift), (2.6, 1.8, 1.2), "rpale", "body"),
        Part((-4.4, 0, 3.6 + lift), (1.1, 1.1, 1.1), "rpale", "tail"),
        Part((2.4, 0, 5.0 + lift), (1.9, 1.7, 1.7), "rfur", "head"),
        Part((3.9, 0, 4.6 + lift), (0.6, 0.6, 0.6), "rear", "head"),
        Part((3.0, 1.2, 5.4 + lift), (0.55, 0.55, 0.55), "eye", "head"),
        Part((3.0, -1.2, 5.4 + lift), (0.55, 0.55, 0.55), "eye", "head"),
        Part((1.6, 0.6, 7.8 + lift), (0.6, 0.5, 2.0), "rear", "ear", rot_y(-18 - 12 * stretch)),
        Part((1.2, -0.6, 7.8 + lift), (0.6, 0.5, 2.0), "rfur", "ear", rot_y(-14 - 12 * stretch)),
    ]
    fx = 1.6 + 1.4 * stretch
    hx = -2.0 - 1.6 * stretch
    for y in (0.9, -0.9):
        p.append(Part((fx, y, 0.9 + lift * 0.7), (0.8, 0.6, 1.0), "rfur", "leg"))
        p.append(Part((hx, y * 1.4, 0.8 + lift * 0.4), (1.8, 0.7, 0.8), "rfur", "leg"))
    if head_down:
        p = turned(p, rot_y(head_down), (1.4, 0.0, 4.0 + lift), {"head", "ear"})
    if pose.get("meat"):
        p.append(Part((-0.8, 2.3, 3.0), (2.0, 0.5, 1.3), "meat", "meat"))
    if pose.get("eaten"):
        p.append(Part((-0.8, 2.1, 3.0), (3.0, 0.6, 1.8), "meat", "meat"))
        p.append(Part((-0.8, 2.5, 3.0), (2.2, 0.4, 0.4), "tusk", "rib"))
    return rolled(p, pose.get("roll", 0.0), 2.2)


RABBIT_ANIMS = {
    "idle": [{}, {"graze": 40.0}],
    "walk": [{"stretch": 0.0}, {"lift": 1.0, "stretch": 0.6}, {"lift": 2.0, "stretch": 0.8},
             {"lift": 0.6, "stretch": 0.2}],
    "death": [{"roll": 30.0}, {"roll": 65.0}, {"roll": 90.0}],
    "carcass": [{"roll": 90.0, "meat": True}],
    "carcass_eaten": [{"roll": 90.0, "eaten": True}],
}


# --- Le cerf ------------------------------------------------------------------
DEER_SIZE, DEER_ANCHOR = (80, 60), (40.0, 56.0)
DEER_K = 1.12                       # 1,75 m au sommet des bois (#127)


def deer(pose, young=False):
    graze = pose.get("graze", 0.0)
    legs = pose.get("legs", {})
    dz = pose.get("dz", 0.0)
    z = 21.0 + dz
    p = [
        Part((0, 0, z), (11.5, 5.2, 5.6), "dfur", "body"),
        Part((8.5, 0, z + 0.5), (5.5, 5.0, 6.4), "dfur", "body"),
        Part((-9.0, 0, z + 0.4), (4.8, 5.0, 5.6), "dfur", "body"),
        Part((-1, 0, z - 3.5), (9.5, 4.2, 2.6), "dpale", "body"),
        Part((-12.6, 0, z + 1.0), (1.4, 3.6, 3.6), "dwhite", "body"),
        Part((-13.4, 0, z + 4.2), (1.1, 1.3, 2.0), "dfur", "tail", rot_y(-30)),
        seg((11.5, 0, z + 3), (15.5, 0, z + 13), 2.8, "dfur", "neck"),
        Part((17.0, 0, z + 15.0), (3.8, 2.6, 2.7), "dfur", "head", rot_y(22)),
        Part((20.0, 0, z + 13.4), (2.2, 1.8, 1.7), "dmuz", "head", rot_y(22)),
        Part((17.8, 2.1, z + 16.0), (0.9, 0.9, 0.9), "eye", "head"),
        Part((17.8, -2.1, z + 16.0), (0.9, 0.9, 0.9), "eye", "head"),
        Part((14.6, 2.8, z + 17.6), (1.0, 2.3, 1.1), "dfur", "ear", rot_x(-25)),
        Part((14.6, -2.8, z + 17.6), (1.0, 2.3, 1.1), "dfur", "ear", rot_x(25)),
    ]
    if not young:      # les bois : un merrain et trois andouillers de chaque côté
        for s in (1, -1):
            base = (15.4, 1.2 * s, z + 17.5)
            top = (13.0, 3.6 * s, z + 28.0)
            mid = (14.6, 2.3 * s, z + 22.5)
            p += [seg(base, mid, 0.75, "antler", "antler"), seg(mid, top, 0.7, "antler", "antler"),
                  seg(mid, (18.0, 2.6 * s, z + 25.0), 0.6, "antler", "antler"),
                  seg((13.9, 2.9 * s, z + 25.0), (16.2, 3.4 * s, z + 28.2), 0.55, "antler", "antler"),
                  seg((15.0, 1.7 * s, z + 19.5), (18.2, 1.9 * s, z + 20.4), 0.55, "antler", "antler")]
    for leg, (lx, ly) in {"fl": (8.5, 2.6), "fr": (8.5, -2.6), "hl": (-9.0, 2.6), "hr": (-9.0, -2.6)}.items():
        hip = np.array([lx, ly, z - 2.0])
        r = rot_y(-legs.get(leg, 0.0))
        knee = hip + r @ np.array([0.0, 0.0, -8.5])
        foot = knee + rot_y(-legs.get(leg, 0.0) * 0.4) @ np.array([0.0, 0.0, -(z - 2.0 - 8.5 - 1.0)])
        p += [seg(hip + np.array([0, 0, 2.5]), knee, 2.1 if lx > 0 else 2.6, "dfur", "leg_" + leg),
              seg(knee, foot, 1.1, "dfur", "leg_" + leg),
              Part(foot + np.array([0.3, 0, -0.2]), (1.2, 1.0, 1.0), "dmuz", "leg_" + leg)]
    if graze:
        p = turned(p, rot_y(graze), (11.0, 0.0, z + 2.0), {"neck", "head", "ear", "antler"})
    if pose.get("meat"):
        p.append(Part((-1, 5.2, z), (6.0, 1.0, 3.6), "meat", "meat"))
    if pose.get("eaten"):
        p.append(Part((-1, 4.9, z), (9.0, 1.2, 4.8), "meat", "meat"))
        for rx in (-6, -3, 0, 3):
            p.append(Part((rx, 5.6, z), (0.7, 0.8, 4.0), "tusk", "rib", rot_y(-12)))
    return [q.scaled(DEER_K) for q in rolled(p, pose.get("roll", 0.0), 5.5)]


def _trot(i):
    ph = i * math.pi / 2
    sw = 22.0
    return {"legs": {"fl": sw * math.sin(ph), "hr": sw * math.sin(ph), "fr": -sw * math.sin(ph),
                     "hl": -sw * math.sin(ph)}, "dz": 0.8 if i % 2 else 0.0}


## Couché sur le flanc, le dos vers nous, les pattes repliées sous le ventre.
DEER_DOWN = {"roll": 85.0, "graze": 25.0, "legs": {"fl": 75, "fr": 65, "hl": 70, "hr": 55}}
DEER_ANIMS = {
    "idle": [{}, {"graze": 115.0}],
    "walk": [_trot(i) for i in range(4)],
    "death": [{"roll": 25.0, "legs": {"fl": 10, "fr": -6}},
              {"roll": 55.0, "legs": {"fl": 70, "fr": 60, "hl": 65, "hr": 50}},
              DEER_DOWN],
    "carcass": [dict(DEER_DOWN, meat=True)],
    "carcass_eaten": [dict(DEER_DOWN, eaten=True)],
}


def side_strip(model, anims, anim, size, anchor, shadow, pal, **kw):
    poses = anims[anim]
    sheet = Image.new("RGBA", (size[0] * len(poses), size[1]))
    for i, pose in enumerate(poses):
        sheet.paste(render(model(pose), 0.0, size, anchor, shadow, pal, **kw), (i * size[0], 0))
    return sheet


def main():
    sheet = []
    for anim in mb.ANIMS:
        for d, yaw in BOAR_DIRS:
            st = boar_strip(anim, yaw)
            st.save(UNITS / f"boar_{anim}_{d}.png")
            sheet.append(st)
            if anim in ("idle", "walk", "attack", "hurt", "death"):
                yst = boar_strip(anim, yaw, young=True)
                yst.save(UNITS / f"boarlet_{anim}_{d}.png")
                if d == "e":
                    sheet.append(yst)
    for anim in RABBIT_ANIMS:
        st = side_strip(rabbit, RABBIT_ANIMS, anim, RABBIT_SIZE, RABBIT_ANCHOR, (4.5, 2.5), PAL, glint=False)
        st.save(UNITS / f"rabbit_{anim}.png")
        sheet.append(st)
        if anim in ("idle", "walk", "death"):
            kst = side_strip(rabbit, RABBIT_ANIMS, anim, RABBIT_SIZE, RABBIT_ANCHOR, (4.5, 2.5),
                             dict(PAL, **YOUNG["kit"]), glint=False)
            kst.save(UNITS / f"kit_{anim}.png")
            sheet.append(kst)
    for anim in DEER_ANIMS:
        st = side_strip(deer, DEER_ANIMS, anim, DEER_SIZE, DEER_ANCHOR, (14.0, 6.0), PAL)
        st.save(UNITS / f"deer_{anim}.png")
        sheet.append(st)
        if anim in ("idle", "walk", "death"):
            fst = side_strip(lambda pose: deer(pose, young=True), DEER_ANIMS, anim, DEER_SIZE, DEER_ANCHOR,
                             (14.0, 6.0), dict(PAL, **YOUNG["fawn"]), spots={"dfur"})
            fst.save(UNITS / f"fawn_{anim}.png")
            sheet.append(fst)
    if "--sheet" in sys.argv:
        w = max(s.width for s in sheet)
        h = sum(s.height + 4 for s in sheet)
        out = Image.new("RGBA", (w, h), (246, 220, 170, 255))
        y = 0
        for s in sheet:
            out.alpha_composite(s, (0, y))
            y += s.height + 4
        out.resize((w * 3, h * 3), Image.NEAREST).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
