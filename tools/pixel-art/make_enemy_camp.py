"""Le camp ennemi (#80) : la caserne et l'écurie des pillards.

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

La palissade est dessinée à part, au nouveau style :
tools/pixel-art/make_palisade_v2.py.

Premières versions, à retoucher dans l'atelier (tools/pixel-editor) ;
relancer ce script écrase les retouches.
"""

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


def main() -> None:
    drawn = buildings()
    for kind, images in drawn.items():
        if kind in ("barracks", "stable"):  # make_barracks_v2.py, make_stable_v2.py
            continue
        for im, suffix in zip(images, ("", "_damaged", "_burning", "_ruin")):
            im.save(OUT / f"enemy_{kind}{suffix}.png")
    if "--sheet" in sys.argv:
        out = pathlib.Path(sys.argv[sys.argv.index("--sheet") + 1])
        w, h = mh.W, mh.H
        preview = Image.new("RGBA", (w * 4, h * 2), (88, 138, 60, 255))
        for row, images in enumerate(drawn.values()):
            for i, im in enumerate(images):
                preview.alpha_composite(im, (w * i, h * row))
        preview.save(out)
    print("ok")


if __name__ == "__main__":
    main()
