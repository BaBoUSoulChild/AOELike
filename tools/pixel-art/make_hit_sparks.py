"""L'éclat d'un coup d'outil, façon bande dessinée (demande du PO, 21/12) :
une étoile à l'impact, des traits de choc, puis des étincelles qui
scintillent en s'écartant.

    python3 -B tools/pixel-art/make_hit_sparks.py [--sheet APERCU.png]

Écrit dans assets/shared/fx/ : hit_<outil>.png (axe : miel ; hammer, et pour la
pioche : orange ; sword : bleu glacé ; sickle : paille, plus petit, avec des
brins qui volent ; berry : quelques étincelles roses, sans étoile ; knife : corail, tout petit ; arrow : miel clair, petit), des bandes de 6 images de 64 × 64,
montrées à l'échelle 1 par scripts/hit_spark.gd. Pas de noir : le contour
est la teinte sombre de l'éclat (direction artistique, § 12.2).
"""

import math
import pathlib
import random
import sys

from PIL import Image, ImageDraw

OUT = pathlib.Path(__file__).resolve().parents[2] / "assets" / "shared" / "fx"
SIZE = 64
FRAMES = 6
## Du contour au cœur.
COLORS = {
    'axe': ('#a8623c', '#f5b83d', '#ffe27a', '#fffbe0'),
    'hammer': ('#a84a3c', '#f58a3d', '#ffc85a', '#fff6d0'),
    'sword': ('#4a5fa8', '#5ab0f0', '#a8e4ff', '#f4fdff'),
    'sickle': ('#94733a', '#e0bc40', '#fbea88', '#fffde0'),
    'berry': ('#a8425a', '#f08aa0', '#ffc4cc', '#fff4f0'),
    'knife': ('#a8503c', '#f0946a', '#ffd0a0', '#fff6e8'),
    'arrow': ('#a8623c', '#f0b060', '#ffe6a8', '#fffbe8'),
}
## Taille de l'étoile et des traits (0 : aucun).
BANG = {'sickle': 0.62, 'berry': 0.0, 'knife': 0.32, 'arrow': 0.42}


def rgba(c, a=255):
    return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) + (a,)


def star(draw, r_out, r_in, points, turn, color, rnd):
    """Une étoile aux branches inégales, comme un « bang » de bande dessinée."""
    c = SIZE / 2
    pts = []
    for k in range(points * 2):
        a = turn + math.pi * k / points
        r = r_out * rnd[k // 2] if k % 2 == 0 else r_in
        pts.append((c + r * math.cos(a), c + r * math.sin(a)))
    draw.polygon(pts, fill=color)


def sparkle(px, x, y, r, edge, core):
    """Une étincelle à quatre branches."""
    x, y = round(x), round(y)
    for d in range(-r, r + 1):
        for a, b in ((x + d, y), (x, y + d)):
            if 0 <= a < SIZE and 0 <= b < SIZE:
                px[a, b] = core if abs(d) < max(1, r) else edge
    if r >= 3:
        for a, b in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
            px[x + a, y + b] = edge


def frame(kind, f):
    dark, mid, light, core = (rgba(c) for c in COLORS[kind])
    im = Image.new('RGBA', (SIZE, SIZE))
    draw = ImageDraw.Draw(im)
    rnd = random.Random(kind)
    arms = [rnd.uniform(0.72, 1.0) for _ in range(8)]
    turn = rnd.uniform(0, 0.5)
    c = SIZE / 2
    # l'étoile : elle éclate, puis se creuse et disparaît
    bang = BANG.get(kind, 1.0)
    r = [10, 16, 14, 0, 0, 0][f] * bang
    if r:
        star(draw, r + 2.5, r * 0.5 + 2.0, 8, turn, dark, arms)
        star(draw, r, r * 0.5, 8, turn, mid, arms)
        star(draw, r * 0.78, r * 0.38, 8, turn, light, arms)
        if f < 2:
            star(draw, r * 0.52, r * 0.28, 8, turn, core, arms)
    # les traits de choc, entre les branches
    span = [None, (18, 24), (20, 27), (24, 29), None, None][f]
    if span and bang == 1.0:
        for k in range(8):
            a = turn + math.pi * (2 * k + 1) / 8
            for w, col in ((3, dark), (1, light)):
                if w == 3 and f == 3:
                    continue
                draw.line([(c + s * math.cos(a), c + s * math.sin(a)) for s in span], fill=col, width=w)
    # les étincelles : elles s'écartent, retombent un peu et clignotent
    px = im.load()
    if kind == 'sickle' and f >= 1:            # les brins de paille, qui tournent
        t = f / (FRAMES - 1)
        for k in range(6):
            a = math.pi * (1.0 + (k + 0.5) / 6)
            x, y = c + 24 * t * math.cos(a), c + 26 * t * math.sin(a) + 22 * t * t
            turn = a + f * 0.9
            dx, dy = 3 * math.cos(turn), 3 * math.sin(turn)
            draw.line([(x - dx, y - dy), (x + dx, y + dy)], fill=dark if k % 3 == 0 else mid)
    if f >= 1:
        t = f / (FRAMES - 1)
        for k in range(7):
            a = 2 * math.pi * k / 7 + rnd.uniform(-0.3, 0.3)
            far = rnd.uniform(18, 27) * (0.65 if bang < 1 else 1.0)
            d = far * (1 - (1 - t) ** 2)
            size = [0, 2, 3, 3, 2, 1][f] - (1 if (k + f) % 2 else 0)
            if size <= 0:
                continue
            x, y = c + d * math.cos(a), c + d * math.sin(a) + 5 * t * t
            sparkle(px, min(59, max(4, x)), min(59, max(4, y)), size, mid, core)
    return im


def strip(kind):
    out = Image.new('RGBA', (SIZE * FRAMES, SIZE))
    for f in range(FRAMES):
        out.paste(frame(kind, f), (SIZE * f, 0))
    return out


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    strips = [strip(k) for k in COLORS]
    for k, st in zip(COLORS, strips):
        st.save(OUT / f"hit_{k}.png")
    if "--sheet" in sys.argv:
        sheet = Image.new('RGBA', (SIZE * FRAMES, SIZE * len(strips)), (140, 190, 120, 255))
        for i, st in enumerate(strips):
            sheet.alpha_composite(st, (0, SIZE * i))
        sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
