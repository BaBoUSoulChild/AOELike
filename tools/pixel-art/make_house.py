"""La maison bretonne (#90), en bois et en pierre (#70), avec ses états de
dégâts (#45).

Nouveau style : la maison et ses états viennent désormais de
make_house_v2.py ; ce script n'écrit plus rien (make_barracks.py s'en
sert encore comme bibliothèque), --sheet montre l'ancien dessin.

    python3 tools/pixel-art/make_house.py [--sheet APERCU.png]

Écrit dans assets/shared/buildings/ :
- house.png : soubassement de granit, murs à colombages (torchis clair et
  poutres sombres), toit de chaume, cheminée de pierre au pignon ;
- house_damaged.png : chaume arraché (trous où l'on voit les chevrons),
  torchis fissuré ;
- house_burning.png : trous plus grands, suie (le jeu ajoute les flammes
  par-dessus, aux places FIRE_SPOTS de scenes/entities/house.gd) ;
- house_ruin.png : le soubassement noirci, des poteaux calcinés, du chaume
  brûlé et des pierres ;
- house_stone.png, house_stone_damaged.png, house_stone_burning.png,
  house_stone_ruin.png : la version en pierre (#70), murs de granit et toit
  d'ardoise ; sa ruine garde le bas des murs.

Même toile et même ancrage que le chantier (220 × 220, ancrage (110, 160),
une tuile = 212 × 106 pixels, affichée à l'échelle 0,6). Premières versions,
à retoucher dans l'atelier (tools/pixel-editor) ; relancer ce script écrase
les retouches.
"""

import math
import pathlib
import random
import sys

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets/shared/buildings"

W, H = 220, 220
ANCHOR = (110, 160)
HW, HH = 106, 53

OUTLINE = (30, 22, 16, 255)
GRANITE = (150, 146, 140, 255)
GRANITE_LIGHT = (190, 186, 178, 255)
GRANITE_DARK = (104, 100, 96, 255)
MORTAR = (70, 66, 60, 255)
PLASTER = (222, 206, 170, 255)
PLASTER_SHADE = (184, 166, 128, 255)
TIMBER = (86, 54, 30, 255)
TIMBER_SHADE = (62, 38, 22, 255)
DOOR = (110, 70, 38, 255)
DOOR_DARK = (78, 48, 26, 255)
WINDOW = (40, 34, 30, 255)
SHUTTER = (70, 104, 92, 255)
THATCH = (196, 156, 84, 255)
THATCH_LIGHT = (222, 186, 110, 255)
THATCH_DARK = (150, 112, 56, 255)
THATCH_SIDE = (166, 126, 66, 255)
RIDGE = (120, 92, 52, 255)
HOLE = (42, 26, 18, 255)
RAFTER = (106, 66, 34, 255)
CHAR = (42, 32, 24, 255)
CRACK = (120, 104, 80, 255)
SHADOW = (30, 24, 18, 95)
FLOOR = [(60, 56, 50, 255), (48, 40, 32, 255), (74, 66, 58, 255)]
BURNT_THATCH = [(70, 52, 30, 255), (52, 40, 26, 255), (96, 72, 40, 255)]
# Version pierre (#70) : toit d'ardoise.
SLATE = (74, 82, 96, 255)
SLATE_LIGHT = (104, 114, 130, 255)
SLATE_DARK = (52, 58, 70, 255)
SLATE_SIDE = (60, 66, 78, 255)
SLATE_RIDGE = (140, 136, 128, 255)
SLATE_RUBBLE = [(74, 82, 96, 255), (52, 58, 70, 255), (104, 114, 130, 255)]

## Le matériau du dessin en cours (main() le change).
STONE = False


def roof_colors():
    """(pan, clair, sombre, épaisseur, faîtage) selon le matériau."""
    if STONE:
        return SLATE, SLATE_LIGHT, SLATE_DARK, SLATE_SIDE, SLATE_RIDGE
    return THATCH, THATCH_LIGHT, THATCH_DARK, THATCH_SIDE, RIDGE

# La maison sur son emprise (a le long du bord droit, b le long du bord gauche).
A0, A1 = 0.16, 0.86       # murs
B0, B1 = 0.26, 0.74
Z_FOOT, Z_WALL = 7, 36    # soubassement, haut des murs
Z_RIDGE = 76              # faîtage
RA0, RA1 = 0.10, 0.92     # débord du toit
RB0, RB1 = 0.18, 0.82
Z_EAVE = 30
MID = 0.5

## Trous du chaume (a, b sur le pan avant) ; les flammes sortent des deux
## premiers.
HOLES = [(0.40, 0.66, 9), (0.72, 0.60, 8), (0.56, 0.74, 6)]


def P(a, b, z=0.0):
    top = (ANCHOR[0], ANCHOR[1] - HH)
    return (round(top[0] + a * HW - b * HW), round(top[1] + a * HH + b * HH - z))


def roof_z(b):
    """Hauteur du toit au-dessus de la ligne b (pan avant ou arrière)."""
    if b >= MID:
        return Z_RIDGE - (Z_RIDGE - Z_EAVE) * (b - MID) / (RB1 - MID)
    return Z_RIDGE - (Z_RIDGE - Z_EAVE) * (MID - b) / (MID - RB0)


def poly(d, pts, fill, outline=OUTLINE):
    d.polygon(pts, fill=fill, outline=outline)


def lerp(p, q, t):
    return (p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)


def shadow(img):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.polygon([P(A0 + 0.06, B0 - 0.02), P(RA1 + 0.06, B0 - 0.02), P(RA1 + 0.06, RB1 + 0.02), P(A0 + 0.06, RB1 + 0.02)],
              fill=SHADOW)
    img.alpha_composite(layer)


def granite_face(img, face, rng):
    """Pierres de granit sur une face (quadrilatère p0 p1 p2 p3, p0-p1 en bas)."""
    d = ImageDraw.Draw(img)
    poly(d, face, GRANITE)
    p0, p1, p2, p3 = face
    n = 7
    for i in range(1, n):
        u = (i + rng.uniform(-0.2, 0.2)) / n
        d.line([lerp(p0, p1, u), lerp(p3, p2, u)], fill=MORTAR)
    for i in range(n):
        u = (i + 0.3 + rng.uniform(0, 0.4)) / n
        q = lerp(lerp(p0, p1, u), lerp(p3, p2, u), 0.3)
        d.point([q], fill=GRANITE_LIGHT)


def masonry(img, face, rng, rows):
    """Mur de granit appareillé (#70) : des rangées de pierres aux joints
    décalés, quelques pierres plus claires ou plus sombres."""
    d = ImageDraw.Draw(img)
    poly(d, face, GRANITE)
    p0, p1, p2, p3 = face
    for r in range(rows):
        t0, t1 = r / rows, (r + 1) / rows
        n = 6
        cuts = [0.0] + sorted((i + (0.5 if r % 2 else 0.0) + rng.uniform(-0.2, 0.2)) / n
                              for i in range(1, n)) + [1.0]
        for u0, u1 in zip(cuts, cuts[1:]):
            if not 0.0 <= u0 < u1 <= 1.0:
                continue
            q = [lerp(lerp(p0, p1, u), lerp(p3, p2, u), t) for u, t in ((u0, t0), (u1, t0), (u1, t1), (u0, t1))]
            tone = rng.random()
            fill = GRANITE_LIGHT if tone < 0.18 else (GRANITE_DARK if tone > 0.88 else GRANITE)
            d.polygon(q, fill=fill, outline=MORTAR)
    d.polygon(face, outline=OUTLINE)


def timber_face(img, d, a_or_b, fixed, s0, s1, z0, z1, along_a, door=None, window=None):
    """Mur à colombages : torchis, poteaux, sablière, écharpes en diagonale.
    along_a : la face suit l'axe a (b fixé) ; sinon elle suit l'axe b."""
    def pt(s, z):
        return P(s, fixed, z) if along_a else P(fixed, s, z)

    plaster = PLASTER if along_a else PLASTER_SHADE
    poly(d, [pt(s0, z0), pt(s1, z0), pt(s1, z1), pt(s0, z1)], plaster)
    # poteaux
    posts = [s0 + (s1 - s0) * k / 5 for k in range(6)]
    for s in posts:
        d.line([pt(s, z0), pt(s, z1)], fill=TIMBER, width=2)
    # sablières haute et basse, lisse au milieu
    for z in (z0 + 1, z1 - 1, (z0 + z1) // 2):
        d.line([pt(s0, z), pt(s1, z)], fill=TIMBER, width=2 if z != (z0 + z1) // 2 else 1)
    # écharpes
    for k in (0, 4):
        sa, sb = posts[k], posts[k + 1]
        d.line([pt(sa, (z0 + z1) // 2), pt(sb, z1 - 1)], fill=TIMBER_SHADE, width=1)
    if door:
        da, db, dz = door
        poly(d, [pt(da, z0), pt(db, z0), pt(db, dz), pt(da, dz)], DOOR)
        d.line([pt((da + db) / 2, z0), pt((da + db) / 2, dz)], fill=DOOR_DARK)
        d.line([pt(da, dz), pt(db, dz)], fill=TIMBER, width=2)
        d.point([pt(db - 0.015, (z0 + dz) / 2)], fill=(200, 180, 120, 255))
    if window:
        wa, wb, wz0, wz1 = window
        poly(d, [pt(wa, wz0), pt(wb, wz0), pt(wb, wz1), pt(wa, wz1)], WINDOW)
        d.line([pt((wa + wb) / 2, wz0), pt((wa + wb) / 2, wz1)], fill=TIMBER)
        w = (wb - wa) * 0.55
        poly(d, [pt(wa - w, wz0), pt(wa, wz0), pt(wa, wz1), pt(wa - w, wz1)], SHUTTER)
        poly(d, [pt(wb, wz0), pt(wb + w, wz0), pt(wb + w, wz1), pt(wb, wz1)], SHUTTER)


def openings(d, fixed, along_a, door=None, window=None):
    """Porte et fenêtre d'un mur de pierre, sous un linteau de granit clair."""
    def pt(s, z):
        return P(s, fixed, z) if along_a else P(fixed, s, z)

    if door:
        da, db, dz = door
        poly(d, [pt(da, Z_FOOT), pt(db, Z_FOOT), pt(db, dz), pt(da, dz)], DOOR)
        d.line([pt((da + db) / 2, Z_FOOT), pt((da + db) / 2, dz)], fill=DOOR_DARK)
        d.line([pt(da - 0.01, dz + 1), pt(db + 0.01, dz + 1)], fill=GRANITE_LIGHT, width=3)
    if window:
        wa, wb, wz0, wz1 = window
        poly(d, [pt(wa, wz0), pt(wb, wz0), pt(wb, wz1), pt(wa, wz1)], WINDOW)
        d.line([pt((wa + wb) / 2, wz0), pt((wa + wb) / 2, wz1)], fill=TIMBER)
        d.line([pt(wa - 0.01, wz1 + 1), pt(wb + 0.01, wz1 + 1)], fill=GRANITE_LIGHT, width=2)
        w = (wb - wa) * 0.55
        poly(d, [pt(wa - w, wz0), pt(wa, wz0), pt(wa, wz1), pt(wa - w, wz1)], SHUTTER)
        poly(d, [pt(wb, wz0), pt(wb + w, wz0), pt(wb + w, wz1), pt(wb, wz1)], SHUTTER)


def gable(img, d):
    """Pignon (a = A1) : soubassement, mur à colombages, triangle sous le toit.
    En pierre : tout en granit, avec sa fenêtre."""
    if STONE:
        tri = [P(A1, B0, Z_WALL), P(A1, B1, Z_WALL), P(A1, MID, Z_RIDGE - 4)]
        poly(ImageDraw.Draw(img), tri, GRANITE_DARK)
        d = ImageDraw.Draw(img)
        for z in range(Z_WALL + 7, Z_RIDGE - 6, 7):
            d.line([P(A1, B0 + (z - Z_WALL) / (Z_RIDGE - Z_WALL) * (MID - B0) + 0.02, z),
                    P(A1, B1 - (z - Z_WALL) / (Z_RIDGE - Z_WALL) * (B1 - MID) - 0.02, z)], fill=MORTAR)
        openings(d, A1, False, window=(0.44, 0.56, 16, 27))
        return
    timber_face(img, d, None, A1, B0, B1, Z_FOOT, Z_WALL, False, window=(0.44, 0.56, 16, 27))
    tri = [P(A1, B0, Z_WALL), P(A1, B1, Z_WALL), P(A1, MID, Z_RIDGE - 4)]
    poly(d, tri, PLASTER_SHADE)
    d.line([P(A1, MID, Z_WALL), P(A1, MID, Z_RIDGE - 5)], fill=TIMBER, width=2)
    d.line([P(A1, 0.38, Z_WALL), P(A1, MID, Z_RIDGE - 14)], fill=TIMBER_SHADE)
    d.line([P(A1, 0.62, Z_WALL), P(A1, MID, Z_RIDGE - 14)], fill=TIMBER_SHADE)


def thatch_texture(img, pts, rng, dark_rows=True):
    """Brins de chaume : petits traits dans le sens de la pente."""
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    mp = m.load()
    px = img.load()
    _fill, light, dark, _side, _ridge = roof_colors()
    for y in range(H):
        for x in range(W):
            if mp[x, y] and px[x, y][3] == 255:
                if STONE:
                    # ardoises : rangées décalées, quelques plaques plus claires
                    if (y + x // 2) % 5 == 0:
                        px[x, y] = dark
                    elif (x + 3 * ((y + x // 2) // 5)) % 9 == 0:
                        px[x, y] = dark
                    elif rng.random() < 0.08:
                        px[x, y] = light
                    continue
                r = rng.random()
                if r < 0.16:
                    px[x, y] = dark
                elif r < 0.30:
                    px[x, y] = light
                if dark_rows and y % 7 == 0 and rng.random() < 0.6:
                    px[x, y] = dark
    return mp


def roof(img, rng):
    d = ImageDraw.Draw(img)
    fill, _light, dark, side, ridge = roof_colors()
    t = 3 if STONE else 5  # l'ardoise est plus mince que le chaume
    # pan avant (vers b = 1), le seul bien visible, et son épaisseur au bord
    front = [P(RA0, MID, Z_RIDGE), P(RA1, MID, Z_RIDGE), P(RA1, RB1, Z_EAVE), P(RA0, RB1, Z_EAVE)]
    poly(d, front, fill)
    mask = thatch_texture(img, front, rng)
    # épaisseur : bord bas et bord du pignon
    poly(d, [P(RA0, RB1, Z_EAVE), P(RA1, RB1, Z_EAVE), P(RA1, RB1, Z_EAVE - t), P(RA0, RB1, Z_EAVE - t)], side)
    poly(d, [P(RA1, MID, Z_RIDGE), P(RA1, RB1, Z_EAVE), P(RA1, RB1, Z_EAVE - t), P(RA1, MID, Z_RIDGE - t)], side)
    # bout du pan arrière, au-dessus du pignon : son débord et son épaisseur
    poly(d, [P(A1, MID, Z_RIDGE), P(RA1, MID, Z_RIDGE), P(RA1, RB0, Z_EAVE), P(A1, RB0, Z_EAVE)], dark)
    poly(d, [P(RA1, MID, Z_RIDGE), P(RA1, RB0, Z_EAVE), P(RA1, RB0, Z_EAVE - t), P(RA1, MID, Z_RIDGE - t)], side)
    # faîtage
    d.line([P(RA0, MID, Z_RIDGE + 1), P(RA1, MID, Z_RIDGE + 1)], fill=ridge, width=3)
    d.line([P(RA0, MID, Z_RIDGE + 3), P(RA1, MID, Z_RIDGE + 3)], fill=OUTLINE)
    return front, mask


def chimney(d, rng):
    a0, a1, b0, b1 = 0.20, 0.28, 0.44, 0.54
    z0, z1 = Z_RIDGE - 20, Z_RIDGE + 16
    poly(d, [P(a0, b1, z0), P(a1, b1, z0), P(a1, b1, z1), P(a0, b1, z1)], GRANITE)
    poly(d, [P(a1, b0, z0), P(a1, b1, z0), P(a1, b1, z1), P(a1, b0, z1)], GRANITE_DARK)
    poly(d, [P(a0, b0, z1), P(a1, b0, z1), P(a1, b1, z1), P(a0, b1, z1)], GRANITE_LIGHT)
    for z in range(z0 + 6, z1, 6):
        d.line([P(a0, b1, z), P(a1, b1, z)], fill=MORTAR)
        d.line([P(a1, b0, z), P(a1, b1, z)], fill=MORTAR)
    d.point([P((a0 + a1) / 2, (b0 + b1) / 2, z1)], fill=OUTLINE)


def house(rng):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    shadow(img)
    d = ImageDraw.Draw(img)
    poly(d, [P(RA0, MID, Z_RIDGE), P(RA1, MID, Z_RIDGE), P(RA1, RB0, Z_EAVE), P(RA0, RB0, Z_EAVE)], roof_colors()[2])
    # soubassement de granit (faces visibles : b = B1 et a = A1) ; en pierre,
    # tout le mur
    if STONE:
        masonry(img, [P(A0, B1, 0), P(A1, B1, 0), P(A1, B1, Z_WALL), P(A0, B1, Z_WALL)], rng, 5)
        masonry(img, [P(A1, B1, 0), P(A1, B0, 0), P(A1, B0, Z_WALL), P(A1, B1, Z_WALL)], rng, 5)
    else:
        granite_face(img, [P(A0, B1, 0), P(A1, B1, 0), P(A1, B1, Z_FOOT), P(A0, B1, Z_FOOT)], rng)
        granite_face(img, [P(A1, B1, 0), P(A1, B0, 0), P(A1, B0, Z_FOOT), P(A1, B1, Z_FOOT)], rng)
    d = ImageDraw.Draw(img)
    if STONE:
        openings(d, B1, True, door=(0.56, 0.68, 30), window=(0.28, 0.38, 17, 28))
    else:
        timber_face(img, d, None, B1, A0, A1, Z_FOOT, Z_WALL, True,
                    door=(0.56, 0.68, 30), window=(0.28, 0.38, 17, 28))
    gable(img, d)
    front, mask = roof(img, rng)
    chimney(ImageDraw.Draw(img), rng)
    return img, front, mask


def roof_holes(img, mask, rng, grow=0):
    px = img.load()
    for a, b, r in HOLES:
        cx, cy = P(a, b, roof_z(b))
        r += grow
        blobs = [(cx, cy, r, r * 0.6)] + [
            (cx + rng.randint(-r // 2, r // 2), cy + rng.randint(-2, 2), r * rng.uniform(0.5, 0.8), r * 0.45)
            for _ in range(2)]
        for y in range(cy - r, cy + r + 1):
            for x in range(cx - 2 * r, cx + 2 * r + 1):
                if not (0 <= x < W and 0 <= y < H) or not mask[x, y]:
                    continue
                dd = min(((x - bx) / bw) ** 2 + ((y - by) / bh) ** 2 for bx, by, bw, bh in blobs)
                dd += rng.uniform(-0.15, 0.15)
                if dd <= 0.85:
                    # chevrons dans le sens de la pente (vers le bas à gauche)
                    k = (x - cx) + 2 * (y - cy)
                    px[x, y] = RAFTER if abs(k) % 9 < 2 else HOLE
                elif dd <= 1.2:
                    px[x, y] = roof_colors()[2]
        # brins (ou éclats d'ardoise) tombés sous le trou
        for _ in range(6 + grow):
            x = cx + rng.randint(-r, r)
            y = cy + r + rng.randint(0, 4)
            if 0 <= x < W and 0 <= y < H and mask[x, y]:
                px[x, y] = roof_colors()[1]


def cracks(img, rng, n=6):
    px = img.load()
    for _ in range(n):
        a = rng.uniform(A0 + 0.04, A1 - 0.04)
        x, y = P(a, B1, rng.uniform(Z_FOOT + 4, Z_WALL - 6))
        ang = math.radians(rng.uniform(60, 120))
        for _ in range(rng.randint(5, 9)):
            if 0 <= x < W and 0 <= y < H and px[x, y][:3] in (PLASTER[:3], PLASTER_SHADE[:3]):
                px[x, y] = CRACK
            elif STONE and 0 <= x < W and 0 <= y < H and px[x, y][:3] in (GRANITE[:3], GRANITE_LIGHT[:3]):
                px[x, y] = OUTLINE
            ang += rng.uniform(-0.6, 0.6)
            x += round(math.cos(ang))
            y += 1


def soot(img, mask):
    px = img.load()
    for a, b, r in HOLES:
        cx, cy = P(a, b, roof_z(b))
        rad = r + 8
        for y in range(cy - rad, cy + rad + 1):
            for x in range(cx - rad - 4, cx + rad + 5):
                if 0 <= x < W and 0 <= y < H and px[x, y][3] == 255:
                    dd = math.hypot((x - cx) / 1.4, y - cy)
                    if dd < rad:
                        k = 0.5 + 0.5 * dd / rad
                        c = px[x, y]
                        px[x, y] = (int(c[0] * k), int(c[1] * k), int(c[2] * k), 255)


def ruin(rng):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(layer).polygon([P(A0 + 0.04, B0), P(A1 + 0.05, B0), P(A1 + 0.05, B1 + 0.03), P(A0 + 0.04, B1 + 0.03)],
                                   fill=SHADOW)
    img.alpha_composite(layer)
    d = ImageDraw.Draw(img)
    px = img.load()
    # sol intérieur noirci
    floor = [P(A0, B0, Z_FOOT), P(A1, B0, Z_FOOT), P(A1, B1, Z_FOOT), P(A0, B1, Z_FOOT)]
    poly(d, floor, FLOOR[0])
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).polygon(floor, fill=255)
    mp = m.load()
    for y in range(H):
        for x in range(W):
            if mp[x, y] and rng.random() < 0.3:
                px[x, y] = rng.choice(FLOOR)
    # murets du fond (b = B0, a = A0), bas et ébréchés
    for (p, q) in ((P(A0, B1, Z_FOOT), P(A0, B0, Z_FOOT)), (P(A0, B0, Z_FOOT), P(A1, B0, Z_FOOT))):
        steps = int(abs(q[0] - p[0])) or 1
        for i in range(steps + 1):
            x = int(p[0] + (q[0] - p[0]) * i / steps)
            y = int(p[1] + (q[1] - p[1]) * i / steps)
            hgt = 2 + int(4 * (0.5 + 0.5 * math.sin(i * 0.5))) + rng.randint(0, 1)
            for k in range(hgt):
                px[x, y - k] = OUTLINE if k == hgt - 1 else (GRANITE if k > hgt - 3 else GRANITE_DARK)
    # tas de chaume brûlé et de pierres
    for (a, b, rw, rh) in ((0.40, 0.50, 16, 7), (0.70, 0.42, 13, 6), (0.58, 0.66, 11, 5)):
        hx0, hy0 = P(a, b, Z_FOOT)
        for y in range(hy0 - rh - 1, hy0 + rh + 2):
            for x in range(hx0 - rw - 1, hx0 + rw + 2):
                dd = ((x - hx0) / rw) ** 2 + ((y - hy0) / rh) ** 2 + rng.uniform(-0.12, 0.12)
                if dd <= 1.0:
                    up = (y - hy0) / rh
                    top_pal = SLATE_RUBBLE if STONE else BURNT_THATCH
                    pal = top_pal if up < 0.2 else [GRANITE_DARK, (74, 70, 64, 255), CHAR]
                    px[x, y] = rng.choice(pal)
                elif dd <= 1.25 and y > hy0:
                    px[x, y] = OUTLINE
    # poteaux calcinés encore debout
    d = ImageDraw.Draw(img)
    for a, b, hgt in ((A0 + 0.02, B1, 20), (A1, B1, 14), (A1, B0 + 0.02, 24), ((A0 + A1) / 2, B1, 9)):
        x, y = P(a, b, Z_FOOT)
        d.rectangle([x - 1, y - hgt, x + 1, y], fill=CHAR, outline=OUTLINE)
    # soubassement de devant, noirci et ébréché ; en pierre, le bas des murs
    z = Z_FOOT + 9 if STONE else Z_FOOT
    for face in ([P(A0, B1, 0), P(A1, B1, 0), P(A1, B1, z), P(A0, B1, z)],
                 [P(A1, B1, 0), P(A1, B0, 0), P(A1, B0, z), P(A1, B1, z)]):
        if STONE:
            masonry(img, face, rng, 2)
        else:
            granite_face(img, face, rng)
    px = img.load()
    for y in range(H):
        for x in range(W):
            c = px[x, y]
            if c[3] == 255 and c[:3] in (GRANITE[:3], GRANITE_LIGHT[:3]) and rng.random() < 0.45:
                px[x, y] = (int(c[0] * 0.6), int(c[1] * 0.58), int(c[2] * 0.55), 255)
    # pierres tombées devant
    for _ in range(40):
        a = rng.uniform(A0, A1 + 0.04)
        x, y = P(a, B1 + rng.uniform(0.0, 0.06), 0)
        if 0 <= x < W and 0 <= y < H and px[x, y][3] == 0:
            px[x, y] = rng.choice([GRANITE_DARK, GRANITE, CHAR])
    return img


def fire_spots():
    """Foyers des flammes, en pixels du dessin (pour house.gd)."""
    return [P(a, b, roof_z(b)) for a, b, _r in HOLES[:2]]


def states():
    """Les quatre dessins (intact, endommagé, en feu, ruine) du matériau en cours."""
    base, _front, _mask = house(random.Random(90))
    damaged, _f, mask_d = house(random.Random(90))
    rng = random.Random(91)
    roof_holes(damaged, mask_d, rng)
    cracks(damaged, rng)
    burning, _f, mask_b = house(random.Random(90))
    rng = random.Random(92)
    roof_holes(burning, mask_b, rng, grow=3)
    cracks(burning, rng, n=9)
    soot(burning, mask_b)
    ruined = ruin(random.Random(93))
    return [base, damaged, burning, ruined]


def main() -> None:
    global STONE
    sheets = []
    for stone, prefix in ((False, "house"), (True, "house_stone")):
        STONE = stone
        images = states()
        sheets.append(images)
    print("foyers des flammes :", fire_spots())
    if "--sheet" in sys.argv:
        out = pathlib.Path(sys.argv[sys.argv.index("--sheet") + 1])
        sheet = Image.new("RGBA", (W * 4, H * 2), (88, 138, 60, 255))
        for row, images in enumerate(sheets):
            for i, im in enumerate(images):
                sheet.alpha_composite(im, (W * i, H * row))
        sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST).save(out)
    print("ok")


if __name__ == "__main__":
    main()
