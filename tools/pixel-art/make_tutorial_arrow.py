"""La flèche du tutoriel (et des missions de l'Histoire) : rouge laqué, bordure
d'or de la charte, contour prune d'un pixel.

Une planche de FRAMES images côte à côte : la première au repos, les suivantes
où un reflet descend le long de la flèche. Dessin à sa taille d'affichage, montré
à l'échelle 1, sans lissage (docs/12-direction-artistique.md).

    python3 -B tools/pixel-art/make_tutorial_arrow.py
"""
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets/shared/ui/tutorial_arrow.png"
W, H = 39, 46
FRAMES = 8
MID = W // 2

PRUNE = (60, 47, 69, 255)       # Charte.VOILE
GOLD = [(251, 231, 176, 255), (241, 200, 116, 255), (196, 147, 79, 255)]  # OR_CLAIR, OR, OR_SOMBRE
RED = [(244, 138, 122, 255), (222, 72, 72, 255), (184, 44, 62, 255), (138, 32, 58, 255)]
SHINE = (255, 226, 208, 255)

HEAD_TOP = 18   # le haut des ailerons


def half_width(y: int) -> int:
    """Demi-largeur de la flèche à cette ligne (la pointe est en bas)."""
    if y < HEAD_TOP + 4:
        # la hampe, un peu évasée vers le haut comme une bannière
        return 9 if y < 4 else 8 if y < 11 else 7
    # la tête, au bord légèrement bombé
    t = (H - 1 - y) / (H - 1 - (HEAD_TOP + 4))
    return round(18 * t ** 0.86) + 1


def silhouette() -> set[tuple[int, int]]:
    cells: set[tuple[int, int]] = set()
    for y in range(H):
        w = half_width(y)
        for x in range(W):
            d = abs(x - MID)
            # le haut fendu en queue d'aronde
            if d <= w and y >= 6 - d * 0.7:
                cells.add((x, y))
            # les ailerons remontent de part et d'autre de la hampe
            if HEAD_TOP <= y < HEAD_TOP + 4 and 19 - d <= y - HEAD_TOP + 4 and d <= MID:
                cells.add((x, y))
    return cells


def erode(cells: set[tuple[int, int]]) -> set[tuple[int, int]]:
    return {(x, y) for x, y in cells
            if all(n in cells for n in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)))}


def frame(shine: int | None) -> Image.Image:
    img = Image.new("RGBA", (W, H))
    shape = silhouette()
    gold = erode(shape)
    red = erode(erode(gold))
    for x, y in shape:
        if (x, y) not in gold:
            c = PRUNE
        elif (x, y) not in red:
            # la lumière vient d'en haut à gauche
            lit = (x - 1, y) not in gold or (x, y - 1) not in gold
            c = GOLD[0] if lit and x <= MID else GOLD[2] if x > MID and not lit else GOLD[1]
        else:
            # deux pans, séparés par l'arête du milieu
            c = RED[1] if x < MID else RED[0] if x == MID else RED[2]
            if x < MID and ((x - 1, y) not in red or (x, y - 1) not in red):
                c = RED[0]
            elif x > MID and ((x + 1, y) not in red or (x, y + 1) not in red):
                c = RED[3]
            if shine is not None and 0 <= y + (x - MID) // 2 - shine < 4:
                c = SHINE if x <= MID else RED[0]
        img.putpixel((x, y), c)
    return img


def main() -> None:
    sheet = Image.new("RGBA", (W * FRAMES, H))
    for i in range(FRAMES):
        sheet.paste(frame(None if i == 0 else -4 + i * 6), (i * W, 0))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(OUT)


if __name__ == "__main__":
    main()
