"""Le camp ennemi (#80) : la caserne et l'écurie des pillards, et la palissade.

Nouveau style : la caserne et l'écurie ennemies viennent désormais de
make_barracks_v2.py et make_stable_v2.py ; ce script n'écrit plus que la
palissade.

    python3 -B tools/pixel-art/make_enemy_camp.py [--sheet APERCU.png]

La caserne et l'écurie ennemies reprennent la géométrie de make_barracks.py
(mêmes toiles 440 × 420, même ancrage (220, 300), mêmes zones de clic et
mêmes foyers des flammes : barracks.gd et stable.gd s'en servent tels quels),
avec les couleurs des pillards :

- un chaume noirci, des colombages sombres, un torchis brun-rouge ;
- des volets et des tentures rouges (le rouge des pillards, factions.cfg) ;
- à la place du Gwenn ha Du, un étendard rouge frappé d'un crâne noir ;
- des pieux aiguisés devant la façade de la caserne.

Écrit dans assets/shared/buildings/ : enemy_barracks*.png et enemy_stable*.png
(intact, _damaged, _burning, _ruin), en bois seulement.

La palissade : un pieu par tuile (emprise d'une tuile, toile 160 × 160,
centre de la tuile en (80, 116), échelle 1). Chaque pieu se dessine vers ses
voisins de palissade : 16 dessins, un par combinaison de voisins (bit 1 :
voisin en x + 1, 2 : x − 1, 4 : y + 1, 8 : y − 1), rangés dans une planche
de 4 × 4 cases par état : palisade.png, palisade_damaged.png,
palisade_ruin.png (640 × 640). palisade.gd découpe la case de chaque pieu.

Premières versions, à retoucher dans l'atelier (tools/pixel-editor) ;
relancer ce script écrase les retouches.
"""

import math
import pathlib
import random
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import make_house as mh  # noqa: E402
import make_barracks as mb  # noqa: E402

OUT = mh.OUT

# Le rouge des pillards (resources/factions.cfg, c8322a) et ses nuances.
RED = (200, 50, 42, 255)
RED_DARK = (138, 30, 26, 255)
RED_LIGHT = (232, 96, 78, 255)
BONE = (226, 218, 196, 255)

# Les couleurs du camp : chaume noirci, bois sombre, torchis brun-rouge.
ENEMY_PALETTE = {
    "THATCH": (112, 92, 62, 255),
    "THATCH_LIGHT": (140, 116, 78, 255),
    "THATCH_DARK": (78, 62, 42, 255),
    "THATCH_SIDE": (92, 74, 50, 255),
    "RIDGE": (64, 48, 32, 255),
    "PLASTER": (158, 112, 92, 255),
    "PLASTER_SHADE": (126, 86, 70, 255),
    "TIMBER": (52, 34, 22, 255),
    "TIMBER_SHADE": (38, 24, 16, 255),
    "DOOR": (72, 46, 28, 255),
    "DOOR_DARK": (50, 32, 20, 255),
    "SHUTTER": RED_DARK,
}


def use_enemy_palette() -> dict:
    """Met les couleurs du camp dans make_house ; rend les anciennes."""
    old = {k: getattr(mh, k) for k in ENEMY_PALETTE}
    for k, v in ENEMY_PALETTE.items():
        setattr(mh, k, v)
    mb.STALL_DOOR = (70, 40, 26, 255)
    return old


def banner(img) -> None:
    """Mât et étendard rouge au crâne, au coin avant gauche (là où la caserne
    du village porte le Gwenn ha Du)."""
    d = ImageDraw.Draw(img)
    x, y = mh.P(mh.A0 + 0.02, mh.B1 + 0.06, 0)
    top = y - 150
    d.rectangle([x - 1, top, x + 1, y], fill=mb.POLE, outline=mh.OUTLINE)
    # traverse et étendard qui pend, à pointes en bas
    d.line([(x - 2, top + 3), (x + 40, top + 3)], fill=mb.POLE, width=2)
    fx0, fx1, fy0, fy1 = x + 2, x + 38, top + 5, top + 48
    d.polygon([(fx0, fy0), (fx1, fy0), (fx1, fy1), (fx1 - 9, fy1 - 7), (fx0 + 18, fy1),
               (fx0 + 9, fy1 - 7), (fx0, fy1)], fill=RED, outline=mh.OUTLINE)
    d.line([(fx0 + 1, fy0 + 1), (fx0 + 1, fy1 - 2)], fill=RED_LIGHT)
    d.line([(fx1 - 1, fy0 + 1), (fx1 - 1, fy1 - 2)], fill=RED_DARK)
    # le crâne
    cx, cy = (fx0 + fx1) // 2, fy0 + 17
    d.ellipse([cx - 7, cy - 8, cx + 7, cy + 4], fill=mh.OUTLINE)
    d.rectangle([cx - 4, cy + 3, cx + 4, cy + 7], fill=mh.OUTLINE)
    d.rectangle([cx - 4, cy - 3, cx - 2, cy - 1], fill=RED)
    d.rectangle([cx + 2, cy - 3, cx + 4, cy - 1], fill=RED)
    d.point([(cx - 2, cy + 6), (cx, cy + 6), (cx + 2, cy + 6)], fill=RED)
    # os croisés
    d.line([(cx - 10, cy + 10), (cx + 10, cy + 18)], fill=mh.OUTLINE, width=2)
    d.line([(cx + 10, cy + 10), (cx - 10, cy + 18)], fill=mh.OUTLINE, width=2)


def drapes(img, b_face: float) -> None:
    """Tentures rouges pendues sous l'avant-toit, sur la façade (b = B1)."""
    d = ImageDraw.Draw(img)
    for a in (0.18, 0.50, 0.82):
        z1 = mh.Z_WALL - 2
        z0 = z1 - 22
        pts = [mh.P(a - 0.035, b_face, z1), mh.P(a + 0.035, b_face, z1),
               mh.P(a + 0.035, b_face, z0 + 5), mh.P(a, b_face, z0), mh.P(a - 0.035, b_face, z0 + 5)]
        mh.poly(d, pts, RED)
        d.line([mh.P(a - 0.03, b_face, z1 - 2), mh.P(a - 0.03, b_face, z0 + 6)], fill=RED_LIGHT)


def stakes(img) -> None:
    """Pieux aiguisés plantés de biais devant la façade de la caserne."""
    d = ImageDraw.Draw(img)
    for i in range(6):
        a = 0.14 + i * 0.13
        x, y = mh.P(a, mh.B1 + 0.10, 0)
        tip = (x - 9, y - 26)
        d.line([(x, y), tip], fill=mb.POLE, width=3)
        d.line([(x + 1, y), (tip[0] + 1, tip[1])], fill=mh.OUTLINE)
        d.polygon([tip, (tip[0] + 3, tip[1] + 2), (tip[0] - 2, tip[1] - 5)], fill=BONE, outline=mh.OUTLINE)


def decorate(kind: str, img, ruined: bool) -> None:
    if ruined:
        return
    drapes(img, mh.B1)
    if kind == "barracks":
        banner(img)
        mb.rack(img)
        stakes(img)
    else:
        mb.stalls(img)
        mb.hay(img, random.Random(47))
        banner(img)


def buildings():
    """Les dessins de la caserne et de l'écurie ennemies, par bâtiment."""
    old = use_enemy_palette()
    out = {}
    try:
        for kind in mb.BUILDINGS:
            mb.configure(kind)
            mh.STONE = False
            images = mh.states()
            for i, im in enumerate(images):
                decorate(kind, im, i == 3)
            out[kind] = images
    finally:
        for k, v in old.items():
            setattr(mh, k, v)
    return out


# --- La palissade ---------------------------------------------------------------
CELL = 160
ANCHOR = (80, 116)
# demi-tuile au sol, en pixels d'écran : la tuile voisine en x + 1 est à
# (64, 32), en y + 1 à (−64, 32)
DIRS = {1: (32, 16), 2: (-32, -16), 4: (-32, 16), 8: (32, -16)}
WOOD = (122, 86, 52, 255)
WOOD_LIGHT = (156, 116, 72, 255)
WOOD_DARK = (84, 58, 34, 255)
ROPE = (60, 44, 28, 255)
STAKE_H = 70     # 2,3 m à 30 pixels par mètre
STAKE_W = 6
STEP = 6.5       # écart entre deux pieux, en pixels le long du segment


def stake_points(mask: int):
    """Les pieds des pieux d'une case : du centre vers chaque voisin."""
    pts = []
    dirs = [v for k, v in DIRS.items() if mask & k] or [DIRS[1], DIRS[2]]
    for dx, dy in dirs:
        length = math.hypot(dx, dy)
        n = max(1, int(length / STEP))
        for i in range(n + 1):
            t = i / n
            pts.append((ANCHOR[0] + dx * t, ANCHOR[1] + dy * t))
    # le centre une seule fois, puis de l'arrière vers l'avant
    uniq = {}
    for p in pts:
        uniq[(round(p[0]), round(p[1]))] = p
    return sorted(uniq.values(), key=lambda p: (p[1], p[0]))


def draw_stake(d, x, y, h, lean=0.0, broken=False):
    x0 = round(x - STAKE_W / 2)
    top = round(y - h)
    shift = round(lean * h)
    body = [(x0, y), (x0 + STAKE_W, y), (x0 + STAKE_W + shift, top), (x0 + shift, top)]
    d.polygon(body, fill=WOOD, outline=mh.OUTLINE)
    d.line([(x0 + 1, y - 1), (x0 + 1 + shift, top + 1)], fill=WOOD_LIGHT)
    d.line([(x0 + STAKE_W - 1, y - 1), (x0 + STAKE_W - 1 + shift, top + 1)], fill=WOOD_DARK)
    if broken:
        d.polygon([(x0 + shift, top), (x0 + STAKE_W + shift, top), (x0 + 3 + shift, top + 3)],
                  fill=WOOD_LIGHT, outline=mh.OUTLINE)
    else:
        d.polygon([(x0 + shift, top), (x0 + STAKE_W + shift, top), (x0 + STAKE_W / 2 + shift, top - 8)],
                  fill=WOOD_LIGHT, outline=mh.OUTLINE)


def palisade_cell(mask: int, state: str, rng) -> Image.Image:
    img = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    pts = stake_points(mask)
    # ombre au sol, vers la droite
    shade = Image.new("RGBA", img.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shade)
    for x, y in pts:
        sd.ellipse([x - 2, y - 2, x + 12, y + 4], fill=mh.SHADOW)
    img.alpha_composite(shade)
    if state == "ruin":
        for x, y in pts:
            if rng.random() < 0.7:
                draw_stake(d, x, y, rng.randint(8, 20), broken=True)
        # deux pieux couchés
        for _ in range(2):
            x, y = pts[rng.randrange(len(pts))]
            ang = rng.uniform(-0.4, 0.4)
            ln = rng.randint(34, 50)
            x1, y1 = x + math.cos(ang) * ln, y + 4 + math.sin(ang) * ln * 0.5
            d.line([(x, y + 4), (x1, y1)], fill=mh.OUTLINE, width=6)
            d.line([(x, y + 4), (x1, y1)], fill=WOOD, width=4)
        return img
    tops = []
    for x, y in pts:
        h = STAKE_H + rng.randint(-5, 5)
        lean = 0.0
        broken = False
        if state == "damaged":
            r = rng.random()
            if r < 0.25:
                continue  # arraché
            if r < 0.5:
                h = rng.randint(24, 44)
                broken = True
            elif r < 0.65:
                lean = rng.choice((-0.18, 0.18))
        draw_stake(d, x, y, h, lean, broken)
        tops.append((x, y, h))
    # deux liens de corde à travers les pieux encore debout
    for frac in (0.3, 0.7):
        line = [(x, y - h * frac) for x, y, h in tops if h > 40]
        if len(line) > 1:
            d.line(line, fill=ROPE, width=2)
    # un fanion rouge sur les coins
    corner = bool(mask & 3) and bool(mask & 12)
    if corner and state == "intact":
        x, y = ANCHOR
        top = y - STAKE_H - 14
        d.line([(x, y - STAKE_H + 6), (x, top)], fill=mh.OUTLINE, width=2)
        d.polygon([(x + 1, top), (x + 18, top + 5), (x + 1, top + 10)], fill=RED, outline=mh.OUTLINE)
    return img


def palisade_sheets():
    """Les trois planches (intact, endommagé, ruine) de 4 × 4 cases."""
    out = []
    for state in ("intact", "damaged", "ruin"):
        sheet = Image.new("RGBA", (CELL * 4, CELL * 4), (0, 0, 0, 0))
        for mask in range(16):
            rng = random.Random(800 + mask * 7 + len(state))
            cell = palisade_cell(mask, state, rng)
            sheet.alpha_composite(cell, ((mask % 4) * CELL, (mask // 4) * CELL))
        out.append(sheet)
    return out


def main() -> None:
    drawn = buildings()
    for kind, images in drawn.items():
        if kind in ("barracks", "stable"):  # make_barracks_v2.py, make_stable_v2.py
            continue
        for im, suffix in zip(images, ("", "_damaged", "_burning", "_ruin")):
            im.save(OUT / f"enemy_{kind}{suffix}.png")
    sheets = palisade_sheets()
    for sheet, suffix in zip(sheets, ("", "_damaged", "_ruin")):
        sheet.save(OUT / f"palisade{suffix}.png")
    if "--sheet" in sys.argv:
        out = pathlib.Path(sys.argv[sys.argv.index("--sheet") + 1])
        w, h = mh.W, mh.H
        preview = Image.new("RGBA", (w * 4, h * 2 + CELL * 4), (88, 138, 60, 255))
        for row, images in enumerate(drawn.values()):
            for i, im in enumerate(images):
                preview.alpha_composite(im, (w * i, h * row))
        for i, sheet in enumerate(sheets):
            preview.alpha_composite(sheet.resize((CELL * 2, CELL * 2)), (i * CELL * 2, h * 2))
        preview.save(out)
    print("ok")


if __name__ == "__main__":
    main()
