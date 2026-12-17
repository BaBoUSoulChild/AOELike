"""Icônes d'action au-dessus des villageois (#151) : hache, panier, pioche,
marteau, repos (zzz), épée. 14 × 14 pixels, contour sombre, dessinées à la main
en grilles de caractères ; le jeu les pose sur une pastille sombre, à la même
taille à l'écran quel que soit le zoom.

Lancer : python3 -B tools/pixel-art/make_action_icons.py
Sortie : assets/shared/ui/action_<nom>.png
"""
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "shared" / "ui"

PALETTE = {
    ".": None,
    "k": (28, 20, 16, 255),     # contour
    "w": (150, 98, 52, 255),    # manche de bois
    "W": (196, 138, 78, 255),   # bois clair
    "s": (150, 160, 172, 255),  # acier
    "S": (220, 228, 236, 255),  # acier clair
    "b": (196, 150, 82, 255),   # osier
    "B": (232, 192, 120, 255),  # osier clair
    "r": (200, 40, 60, 255),    # baies
    "R": (250, 110, 120, 255),  # baies claires
    "z": (170, 205, 255, 255),  # repos
    "Z": (240, 248, 255, 255),
    "g": (220, 180, 60, 255),   # garde dorée
}

ICONS = {
    "hache": [
        "...kkk........",
        "..kSSSk.......",
        ".kSSSssk......",
        "kSSSsssskk....",
        "kSSssskWWk....",
        "kSssssk.kwk...",
        ".kssskk..kwk..",
        "..kkk.....kwk.",
        "...........kwk",
        "............kk",
        "..............",
        "..............",
        "..............",
        "..............",
    ],
    "panier": [
        "..............",
        "...kkkkkkkk...",
        "..k........k..",
        "..k..kk.kk.k..",
        ".kkkkRrkRrkkk.",
        "kBBkrrkkrrkBBk",
        "kbBBkkBBkkBBbk",
        "kbbBBbbBBbbBbk",
        ".kbbbBBbbbBbk.",
        ".kbBbbbBBbbbk.",
        "..kbbBbbbBbk..",
        "..kkkkkkkkkk..",
        "..............",
        "..............",
    ],
    "pioche": [
        "..............",
        "..kkkkk.......",
        ".kSSSsskk.....",
        "kSk..kWsskk...",
        "kk...kwk.ksk..",
        ".....kwk..kSk.",
        ".....kwk...kk.",
        ".....kwk......",
        ".....kwk......",
        ".....kwk......",
        ".....kwk......",
        ".....kwk......",
        "......k.......",
        "..............",
    ],
    "marteau": [
        "..............",
        "..kkkkkkkk....",
        ".kSSSSSssk....",
        ".kSsssssssk...",
        ".kkkkWwkkkk...",
        ".....kwk......",
        ".....kwk......",
        ".....kwk......",
        ".....kwk......",
        ".....kwk......",
        ".....kWk......",
        ".....kwk......",
        "......k.......",
        "..............",
    ],
    "repos": [
        "......kkkkkkk.",
        "......kZZZZZk.",
        "......kkkkZZk.",
        ".........kZk..",
        "........kZkkk.",
        "........kZZZZk",
        "kkkkkkk.kkkkkk",
        "kzzzzzk.......",
        "kkkkzzk.......",
        "...kzzk.......",
        "..kzzk........",
        ".kzzkkkk......",
        "kzzzzzzk......",
        "kkkkkkkk......",
    ],
    "epee": [
        "..........kkk.",
        ".........kSSk.",
        "........kSsk..",
        ".......kSsk...",
        "......kSsk....",
        ".....kSsk.....",
        "..k.kSsk......",
        "..kgkssk......",
        "...kggk.......",
        "...kwgkk......",
        "..kwk.kgk.....",
        ".kwk...k......",
        ".kk...........",
        "..............",
    ],
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, rows in ICONS.items():
        assert len(rows) == 14 and all(len(r) == 14 for r in rows), name
        img = Image.new("RGBA", (14, 14), (0, 0, 0, 0))
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                c = PALETTE[ch]
                if c is not None:
                    img.putpixel((x, y), c)
        img.save(OUT / f"action_{name}.png")
        print("écrit", OUT / f"action_{name}.png")


if __name__ == "__main__":
    main()
