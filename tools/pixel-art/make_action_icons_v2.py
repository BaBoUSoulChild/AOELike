"""Icônes d'action au nouveau style (#151, retouchées le 19/12/2026).

    python3 -B tools/pixel-art/make_action_icons_v2.py [--sheet APERCU.png]

Au-dessus de chaque humain du joueur, une pastille dit ce qu'il fait. Le PO
a demandé de montrer ce qu'il vise plutôt que son outil : des planches pour
le bois, des briques de pierre, des pépites d'or, des blocs de métal céleste, le panier de baies (gardé), un poisson d'argent,
une gerbe de blé pour la ferme, une cuisse de gibier pour la chasse, la
charpente d'une maison pour un chantier, une maison rapiécée pour la
réparation et l'entretien, un écu fendu pour le combat, un mur en feu pour
l'assaut d'un bâtiment, un mannequin de paille pour l'entraînement, et
« zzz » sous un croissant de lune pour le repos.

Chaque icône fait 18 × 18 pixels : un dessin de 16 × 16 écrit lettre par
lettre (une lettre par couleur, dans les rampes de la palette « Pop'n soir »,
docs/12-direction-artistique.md), entouré d'un contour coloré calculé comme
celui des personnages (la teinte sombre de la couleur voisine, plus claire en
haut et à gauche, jamais du noir). Le jeu les montre à l'échelle 1, sur une
pastille crème.

Sortie : assets/shared/ui/action_<nom>.png
"""
import sys
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "shared" / "ui"
SIZE = 18


def hx(s):
    return tuple(int(s[i:i + 2], 16) for i in (1, 3, 5)) + (255,)


PALETTE = {
    # bois (rampe « bois » des bâtiments) et bois de bout
    "q": "#6b4c5a", "d": "#8c5f5c", "m": "#ad7663", "l": "#c9946f", "L": "#e2b789",
    "e": "#f1d29a", "E": "#fbecc6",
    # pierre (rampe « pierre »)
    "u": "#7d7088", "T": "#9d90a4", "t": "#bdb0bc", "s": "#d8cdd2", "S": "#efe8e6",
    # or
    "p": "#a8702c", "O": "#d49a2a", "o": "#f0c040", "g": "#fbe27a", "G": "#fff6c8",
    # métal céleste (rampe de make_celestial_metal.py et des paniers)
    "0": "#34588e", "1": "#4a78b4", "2": "#74aee0", "3": "#a4d8f4", "4": "#d4f2ff",
    # baies et feuilles
    "x": "#b8405a", "r": "#e86a7a", "R": "#ffb0b8", "V": "#5f907a", "v": "#a9cf9c",
    # poisson (rampe « eau »)
    "5": "#eef8fb", "6": "#4a4468", "7": "#8fbfe0", "8": "#5f8fc8", "9": "#c4e2f0",
    # osier (rampe « automne »)
    "N": "#9a5a5a", "n": "#c4734f", "B": "#e0945c", "b": "#f1b874",
    # blé
    "H": "#b8863a", "h": "#dcae52", "Y": "#f1d27a", "y": "#fbecb0",
    # viande
    "z": "#a0424a", "A": "#cf6a5e", "a": "#ee9a86",
    # toit rose et mur crème
    "J": "#9b6a7c", "j": "#c98d98", "K": "#e3aeb0", "k": "#f2cbc4",
    "f": "#d6c6b4", "C": "#ece0cc", "c": "#faf3e4",
    # écu rouge
    "X": "#8a3040", "I": "#c04a50", "i": "#e07a70",
    # flammes
    "W": "#e86a4a", "Q": "#f8a050", "P": "#ffd880", "F": "#fff4c8",
    # lilas (repos)
    "#": "#8e88bd", "M": "#aea8d8", "Z": "#e6e2f6",
}
PALETTE = {k: hx(v) for k, v in PALETTE.items()}

ICONS = {
    # des planches empilées, le bois de bout à gauche
    "bois": [
        "................",
        "................",
        "......ELLLLLLLL.",
        ".....EeLLLLLLLLL",
        ".....emllllmllld",
        ".....Eeddddddddq",
        "...ELLLLLLLLLL..",
        "..EeLLLLLLLLLLL.",
        "..emlllmllllmld.",
        "..Eedddddddddddq",
        "ELLLLLLLLLLLL...",
        "EeLLLLLLLLLLLL..",
        "emllllmlllllmd..",
        "Eeddddddddddddq.",
        "................",
        "................",
    ],
    # trois briques de pierre taillée, montées comme un bout de mur
    "pierre": [
        "................",
        "................",
        "....SSSSSSSS....",
        "....SsssssssT...",
        "....SsssssstT...",
        "....SttttttTT...",
        "....TTTTTTTTu...",
        "SSSSSSSSSSSSSSS.",
        "SsssssssSsssssT.",
        "SssssstTSssssstT",
        "SsstttTTSsstttTT",
        "SttttTTTStttTTTT",
        "TTTTTTTuTTTTTTTu",
        ".uuuuuuu.uuuuuu.",
        "................",
        "................",
    ],
    # trois pépites d'or, une étincelle
    "or": [
        "...........G....",
        "..........GGG...",
        "...........G....",
        "......ggo.......",
        ".....gGgoo......",
        ".....gggooO.....",
        ".....ooooOOp....",
        "..ggo.OOOOp.ggo.",
        ".gGgoo.ppp.gGgoo",
        ".gggooO...gggooO",
        ".ooooOOp..ooooOp",
        "..OOOOp....OOOp.",
        "...ppp......pp..",
        "................",
        "................",
        "................",
    ],
    # des blocs de métal céleste taillés à facettes, une étincelle
    "metal": [
        "............4...",
        "...........444..",
        ".....44.....4...",
        "....4433........",
        "...444332.......",
        "...4433221......",
        "..44332211......",
        "..433322110.....",
        "..333221110.44..",
        "..3322211104433.",
        ".442221110443321",
        "4433211110433221",
        "4332210.03322110",
        "33221100.2221100",
        ".111100...11100.",
        "................",
    ],
    # le panier de baies, gardé et redessiné
    "baies": [
        "................",
        "....nnnnnnnn....",
        "...n........n...",
        "..n...vV.....n..",
        "..n.RrrRrrvV.n..",
        ".nRrrrxrrRrrxn..",
        "bbbrxxRrxxrxbbbn",
        "nbBbbBbbBbbBbbBN",
        ".nbBbbBbbBbbBbN.",
        ".nBbbBbbBbbBbBN.",
        "..nbBbbBbbBbbN..",
        "..nBbbBbbBbbBN..",
        "...nnnnnnnnnN...",
        "................",
        "................",
        "................",
    ],
    # un poisson d'argent, la queue à droite
    "poisson": [
        "................",
        "................",
        "................",
        ".....7778.......",
        "....777778...8..",
        "..999777788.88..",
        ".99995555778888.",
        "9699555555777888",
        "9999555555577888",
        ".99995555778888.",
        "..999777788.88..",
        "....777778...8..",
        ".....7778.......",
        "................",
        "................",
        "................",
    ],
    # une gerbe de blé liée d'un ruban rose
    "ble": [
        "......y.y.......",
        "...y.yYyYy.y....",
        "..yYyYhYhYyYy...",
        "..YhYhYhYhYhY...",
        "...hYhYhYhYh....",
        "....H.Y.Y.H.....",
        ".....HYhYH......",
        "......YhY.......",
        ".....kKKKj......",
        ".....jjjjJ......",
        "......YhY.......",
        ".....YhYhH......",
        "....YhY.hYH.....",
        "...YhY...hYH....",
        "..HhH.....HhH...",
        "................",
    ],
    # une cuisse de gibier
    "viande": [
        "................",
        "................",
        "....aaaa........",
        "..aaaaaaaa......",
        ".aaaaaaaaaA.....",
        ".aaaaaaaAAAA....",
        "aaaaaaaAAAAA....",
        "aaaaaaAAAAAz....",
        "aaaaaAAAAAzz....",
        ".AaAAAAAAzzSs...",
        ".AAAAAAzzz.sSs..",
        "..zAAzzzz...sSSs",
        "...zzzz......SsS",
        ".............ssT",
        "..............T.",
        "................",
    ],
    # la charpente d'une maison en poutres, sur un soubassement de pierre
    "chantier": [
        ".......LL.......",
        "......LlmL......",
        ".....Ll..mL.....",
        "....Ll....mL....",
        "...Ll......mL...",
        "..LlLLLLLLLLmL..",
        ".LlmmmmmmmmmmmL.",
        "..Lm.L....L.mL..",
        "..lm..L..L..md..",
        "..lm...LL...md..",
        "..lm...LL...md..",
        "..lm..L..L..md..",
        "..lm.L....L.md..",
        ".SSSSSSSSSSSSSs.",
        ".sstsstsstssstT.",
        "................",
    ],
    # une maison au toit rose, une planche clouée en travers
    "reparation": [
        "................",
        ".......kk.......",
        "......kKKj......",
        ".....kKKKKj.....",
        "....kKKKKKKj....",
        "...kKKKKKKKKj...",
        "..kKKKKKKKKKKj..",
        ".jjjjjjjjjjjjjJ.",
        "..cCCCCCCCCCCf..",
        "..LLCCCCCCCCCf..",
        "..muLLCCCCCCCf..",
        "..cmmLLLCCCCCf..",
        "..cCCmmLLLCCCf..",
        "..cCCCCmmLLuLL..",
        "..fffffffmmmmd..",
        "................",
    ],
    # un écu rouge fendu, bordé d'or
    "ennemi": [
        "................",
        ".gggggggggggggo.",
        ".gIiiiiiFiiiiIo.",
        ".gIiiiiiiFiiIIo.",
        ".gIiiiiiFiiiIIo.",
        ".gIiiiiFiiiIIIo.",
        ".gIiiiiiFiiIIIo.",
        "..gIiiiiFiIIIo..",
        "..gIiiiFiiIIIo..",
        "...gIiiiFIIIo...",
        "...gIIiiFIIXo...",
        "....gIIFIIXo....",
        ".....gIFIXo.....",
        "......gFXo......",
        ".......go.......",
        "................",
    ],
    # un mur de pierre qui brûle
    "siege": [
        ".......F........",
        "......FP...Q....",
        "...Q..PPQ..QQ...",
        "..QQ.QPFPQ.QPQ..",
        "..QPQQPFFPQQPQ..",
        ".WQPPQPFFPPQPPW.",
        ".WQPFPPFFFPFPQW.",
        "..WQPFFFFFFPQW..",
        "SSSWWQQQQQQWWSSS",
        "SsssssTSsssssssT",
        "SssssTTSssssssTT",
        "TTTTTTuTTTTTTTTu",
        "sssTSssssssTSsss",
        "ssTTSssssssTSssT",
        "uuuuTuuuuuuuTuuu",
        "................",
    ],
    # un mannequin de paille sur son poteau, une cible rose sur le ventre
    "entrainement": [
        "......yYYh......",
        ".....yYYYYh.....",
        ".....YYhYYh.....",
        ".....hYYYhH.....",
        "......hHHH......",
        ".yYYYYYhYYYYhH..",
        ".hHhhhYYhhHhHH..",
        "......YKKKY.....",
        ".....YKjkjKh....",
        ".....YKkJkKh....",
        ".....YKjkjKh....",
        "......hKKKh.....",
        ".......lm.......",
        ".......lm.......",
        ".....LLlmdd.....",
        "................",
    ],
    # « zzz » lilas sous un croissant de lune
    "repos": [
        "..........yyy...",
        ".........yYY....",
        "........yY......",
        "........yY......",
        "........yYh.....",
        ".........yYhh...",
        "...........hh...",
        "................",
        "ZZZZZZ..........",
        "....Z#..........",
        "...Z#...........",
        "..Z#............",
        ".Z#......ZZZZ...",
        "ZZZZZZ.....Z#...",
        "######....Z#....",
        ".........ZZZZ...",
    ],
}


def outline(img):
    """Contour coloré autour du dessin : la teinte sombre de la couleur
    voisine, un peu plus claire en haut et à gauche (comme les personnages)."""
    src = img.copy()
    s, px = src.load(), img.load()
    w, h = img.size

    def at(x, y):
        return s[x, y] if 0 <= x < w and 0 <= y < h else (0, 0, 0, 0)

    for y in range(h):
        for x in range(w):
            if s[x, y][3]:
                continue
            n = [at(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if at(x + a, y + b)[3]]
            if not n:
                continue
            c = min(n, key=lambda c: sum(c[:3]))
            lit = (at(x + 1, y)[3] or at(x, y + 1)[3]) and not (at(x - 1, y)[3] or at(x, y - 1)[3])
            f = 0.62 if lit else 0.45
            px[x, y] = (int(c[0] * f + 10), int(c[1] * f * 0.85), int(c[2] * f + 22), 255)
    return img


def icon(name):
    rows = ICONS[name]
    assert len(rows) == 16 and all(len(r) == 16 for r in rows), name
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                img.putpixel((x + 1, y + 1), PALETTE[ch])
    return outline(img)


def sheet(path):
    """Planche d'aperçu : chaque icône × 6 sur sa pastille crème."""
    from PIL import ImageDraw
    k, cell = 6, 30
    out = Image.new("RGBA", (cell * k * len(ICONS), cell * k), hx("#a9cf9c"))
    for i, name in enumerate(ICONS):
        tile = Image.new("RGBA", (cell, cell), (0, 0, 0, 0))
        d = ImageDraw.Draw(tile)
        d.ellipse([1, 1, cell - 2, cell - 2], fill=hx("#ad7663"))
        d.ellipse([3, 3, cell - 4, cell - 4], fill=hx("#faf3e4"))
        tile.alpha_composite(icon(name), ((cell - SIZE) // 2, (cell - SIZE) // 2))
        out.alpha_composite(tile.resize((cell * k, cell * k), Image.NEAREST), (i * cell * k, 0))
    out.save(path)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name in ICONS:
        icon(name).save(OUT / f"action_{name}.png")
        print("écrit", OUT / f"action_{name}.png")
    if "--sheet" in sys.argv:
        sheet(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
