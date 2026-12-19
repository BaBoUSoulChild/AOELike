"""La caserne (#46) et l'écurie (#47), en bois et en pierre (#70), avec leurs
états de dégâts (#45).

Nouveau style : la caserne et l'écurie viennent désormais de
make_barracks_v2.py et make_stable_v2.py ; ce script n'écrit plus rien
(make_enemy_camp.py reprend encore sa géométrie).

    python3 -B tools/pixel-art/make_barracks.py [--sheet APERCU.png]

Les deux bâtiments reprennent la maison bretonne de make_house.py (mêmes
murs à colombages ou de granit, même chaume ou ardoise, mêmes dégâts et même
ruine), sur une emprise de deux tuiles, et s'en distinguent :

- la caserne : une longue salle haute, un mât portant le Gwenn ha Du (le
  drapeau breton, bandes noires et blanches) et un râtelier de lances
  contre le pignon ;
- l'écurie : plus basse et plus longue, de grandes portes d'écurie ouvertes
  sur la façade, des bottes de foin devant le pignon.

Écrit dans assets/shared/buildings/ : barracks*.png et stable*.png (pour
chacun : intact, _damaged, _burning, _ruin, et la version _stone). Toile
440 × 420, ancrage (220, 300) au centre de l'emprise, deux tuiles = 424 × 212
pixels, affichée à l'échelle 0,6 comme la maison. Premières versions, à
retoucher dans l'atelier (tools/pixel-editor) ; relancer ce script écrase
les retouches.
"""

import pathlib
import random
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import make_house as mh  # noqa: E402

OUT = mh.OUT

# Une emprise de deux tuiles : tout est deux fois plus grand au sol.
GEOMETRY = {
    "W": 440, "H": 420, "ANCHOR": (220, 300), "HW": 212, "HH": 106,
}
BUILDINGS = {
    # la caserne : longue salle haute
    "barracks": {
        "A0": 0.10, "A1": 0.90, "B0": 0.24, "B1": 0.76,
        "RA0": 0.05, "RA1": 0.95, "RB0": 0.17, "RB1": 0.83,
        "Z_FOOT": 9, "Z_WALL": 50, "Z_EAVE": 44, "Z_RIDGE": 118,
        "HOLES": [(0.36, 0.68, 14), (0.70, 0.62, 12), (0.52, 0.74, 9)],
    },
    # l'écurie : plus basse, plus longue
    "stable": {
        "A0": 0.06, "A1": 0.94, "B0": 0.28, "B1": 0.74,
        "RA0": 0.02, "RA1": 0.98, "RB0": 0.20, "RB1": 0.82,
        "Z_FOOT": 7, "Z_WALL": 40, "Z_EAVE": 34, "Z_RIDGE": 92,
        "HOLES": [(0.30, 0.68, 13), (0.66, 0.62, 12), (0.50, 0.74, 9)],
    },
}

BLACK = (24, 22, 24, 255)
WHITE = (236, 234, 226, 255)
POLE = (92, 60, 34, 255)
SPEAR = (176, 180, 190, 255)
HAY = (214, 180, 90, 255)
HAY_DARK = (164, 128, 56, 255)
HAY_LIGHT = (238, 214, 130, 255)
STALL = (34, 26, 20, 255)
STALL_DOOR = (104, 66, 36, 255)


def configure(kind: str) -> None:
    for k, v in GEOMETRY.items():
        setattr(mh, k, v)
    for k, v in BUILDINGS[kind].items():
        setattr(mh, k, v)


def flag(img) -> None:
    """Mât et Gwenn ha Du, au coin avant gauche (devant le toit)."""
    d = ImageDraw.Draw(img)
    x, y = mh.P(mh.A0 + 0.02, mh.B1 + 0.06, 0)
    top = y - 150
    d.rectangle([x - 1, top, x + 1, y], fill=POLE, outline=mh.OUTLINE)
    fx, fy = x + 2, top + 2
    fw, fh = 46, 30
    stripes = 9
    for i in range(stripes):
        y0 = fy + i * fh // stripes
        y1 = fy + (i + 1) * fh // stripes - 1
        d.rectangle([fx, y0, fx + fw, y1], fill=BLACK if i % 2 == 0 else WHITE)
    # canton blanc semé d'hermines
    d.rectangle([fx, fy, fx + 20, fy + 4 * fh // stripes], fill=WHITE)
    for cx, cy in ((fx + 4, fy + 3), (fx + 11, fy + 3), (fx + 17, fy + 3), (fx + 7, fy + 8), (fx + 14, fy + 8)):
        d.point([(cx, cy), (cx, cy + 1), (cx - 1, cy + 1), (cx + 1, cy + 1)], fill=BLACK)
    d.rectangle([fx, fy, fx + fw, fy + fh - 1], outline=mh.OUTLINE)


def rack(img) -> None:
    """Râtelier de lances contre le pignon (a = A1)."""
    d = ImageDraw.Draw(img)
    for i in range(5):
        b = 0.34 + i * 0.07
        x, y = mh.P(mh.A1 + 0.03, b, 0)
        d.line([(x, y), (x + 3, y - 52)], fill=POLE, width=2)
        d.polygon([(x + 2, y - 52), (x + 5, y - 52), (x + 4, y - 60)], fill=SPEAR, outline=mh.OUTLINE)
    x0, y0 = mh.P(mh.A1 + 0.03, 0.32, 30)
    x1, y1 = mh.P(mh.A1 + 0.03, 0.66, 30)
    d.line([(x0, y0), (x1, y1)], fill=mh.TIMBER, width=3)


def stalls(img) -> None:
    """Portes d'écurie ouvertes sur la façade (b = B1)."""
    d = ImageDraw.Draw(img)
    for a in (0.20, 0.42, 0.78):
        a0, a1 = a, a + 0.12
        z1 = mh.Z_FOOT + 15
        mh.poly(d, [mh.P(a0, mh.B1, mh.Z_FOOT), mh.P(a1, mh.B1, mh.Z_FOOT),
                    mh.P(a1, mh.B1, z1), mh.P(a0, mh.B1, z1)], STALL)
        # demi-porte basse, ouverte vers l'extérieur
        mh.poly(d, [mh.P(a0, mh.B1, mh.Z_FOOT), mh.P(a0, mh.B1 + 0.06, mh.Z_FOOT),
                    mh.P(a0, mh.B1 + 0.06, mh.Z_FOOT + 14), mh.P(a0, mh.B1, mh.Z_FOOT + 14)], STALL_DOOR)
        d.line([mh.P(a0, mh.B1, z1), mh.P(a1, mh.B1, z1)], fill=mh.TIMBER, width=2)


def hay(img, rng) -> None:
    """Bottes de foin devant le pignon."""
    px = img.load()
    for a, b, rw, rh in ((mh.A1 + 0.05, 0.40, 13, 8), (mh.A1 + 0.05, 0.56, 12, 7), (mh.A1 + 0.04, 0.48, 11, 6)):
        cx, cy = mh.P(a, b, 8)
        for y in range(cy - rh - 1, cy + rh + 2):
            for x in range(cx - rw - 1, cx + rw + 2):
                if not (0 <= x < mh.W and 0 <= y < mh.H):
                    continue
                dd = ((x - cx) / rw) ** 2 + ((y - cy) / rh) ** 2
                if dd <= 1.0:
                    r = rng.random()
                    px[x, y] = HAY_DARK if r < 0.2 or (y - cy) > rh * 0.5 else (HAY_LIGHT if r < 0.35 else HAY)
                elif dd <= 1.25:
                    px[x, y] = mh.OUTLINE


def decorate(kind: str, img, ruined: bool) -> None:
    if ruined:
        return
    if kind == "barracks":
        flag(img)
        rack(img)
    else:
        stalls(img)
        hay(img, random.Random(47))


def main() -> None:
    sheets = []
    for kind in ():  # make_barracks_v2.py et make_stable_v2.py
        configure(kind)
        for stone, suffix0 in ((False, ""), (True, "_stone")):
            mh.STONE = stone
            images = mh.states()
            for i, (im, suffix) in enumerate(zip(images, ("", "_damaged", "_burning", "_ruin"))):
                decorate(kind, im, i == 3)
                im.save(OUT / f"{kind}{suffix0}{suffix}.png")
            sheets.append(images)
        print(kind, "foyers des flammes :", mh.fire_spots())
    if "--sheet" in sys.argv:
        out = pathlib.Path(sys.argv[sys.argv.index("--sheet") + 1])
        w, h = mh.W, mh.H
        sheet = Image.new("RGBA", (w * 4, h * len(sheets)), (88, 138, 60, 255))
        for row, images in enumerate(sheets):
            for i, im in enumerate(images):
                sheet.alpha_composite(im, (w * i, h * row))
        sheet.save(out)
    print("ok")


if __name__ == "__main__":
    main()
