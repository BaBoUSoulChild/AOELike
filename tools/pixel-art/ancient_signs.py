"""L'écriture en images du peuple ancien (mode Histoire).

Chaque signe est un petit dessin de 13 × 13 pixels, écrit à la main dans une
grille : `#` est un trait gravé. Un signe symétrique n'écrit que sa moitié
gauche (7 colonnes, la dernière est l'axe).

La grammaire, pour que l'écriture se déchiffre vraiment :

- une phrase est une colonne, lue de BAS EN HAUT ;
- un losange au-dessus d'un signe : « céleste » (`pierre*`) ;
- un trait brisé dessous : « n'est plus » (`maison!`) ;
- le signe écrit deux fois : « beaucoup » (`personne+`) ;
- les nombres : un point vaut 1, une barre 10, un cercle 100, un cercle
  pointé 1000 (`n1000`, `n3`...).

make_ancient_ruins.py les grave dans la pierre.
"""

import numpy as np
from PIL import Image, ImageDraw

SIZE = 13

_HALF = {
    "personne": """
.....##
.....#.
.....##
......#
..#####
.#....#
......#
......#
.....#.
.....#.
....#..
....#..
...##..""",
    "enfant": """
...####
.##....
#......
#......
#.....#
#....##
#.....#
#...###
#.....#
#.....#
#....#.
#...#..
##.....""",
    "maison": """
.......
.....##
...##..
..#....
.#.....
.#.....
#......
#...###
#...#..
#...#..
#...#..
#...#..
#####..""",
    "feu": """
......#
......#
.....##
.....#.
....##.
..#.#..
.##.#..
.#.#..#
##....#
#....##
#....#.
.#...#.
..####.""",
    "ciel": """
....###
..##...
.#.....
#......
#..#..#
#.###..
#..#...
#.....#
#....##
#.....#
#......
#......
##.....""",
    "soleil": """
......#
.#....#
..#....
....###
...#...
..#....
###...#
..#....
...#...
....###
..#....
.#....#
......#""",
    "etoile": """
......#
......#
......#
.....##
.....#.
...##..
###....
...##..
.....#.
.....##
......#
......#
......#""",
    "pierre": """
.......
....###
...#...
..#....
.#.....
.######
.#....#
.#....#
.#....#
.#....#
..#...#
...#..#
....###""",
    "monter": """
......#
.....#.
....#..
...#..#
..#..#.
.#..#..
#..#..#
..#..#.
.#..#..
#..#..#
..#...#
.#....#
#.....#""",
    "oeil": """
.......
......#
..#...#
...#...
....###
..##...
.#...##
#...#.#
.#...##
..##...
....###
.......
.......""",
    "bouclier": """
###...#
#..####
#......
#......
#...###
#...#..
#...#.#
#...#..
#...###
.#.....
..#....
...##..
.....##""",
    "demon": """
#......
##.....
#.#....
#..####
.#.....
.#.#...
.#.##..
.#.....
.#....#
.#.####
..#.#.#
...#...
....###""",
    "annee": """
...####
..#...#
.#....#
#.....#
#...###
#...#..
#####.#
#...#..
#...###
#.....#
.#....#
..#...#
...####""",
    "paix": """
.##....
.##....
.......
..#...#
..#..#.
..###..
..#....
..#....
..#....
.#.#...
.#.#...
#...#..
#...#..""",
    "lumiere": """
#....##
.#...#.
.....##
......#
##.####
...#..#
......#
.....##
##...#.
.....#.
.#..#..
#...#..
...##..""",
    "porte": """
#######
#......
#######
.#.#...
.#.#...
.#.#...
.#.#..#
.#.#...
.#.#...
.#.#...
.#.#...
.#.#...
####...""",
}

_FULL = {
    "boue": """
.............
.............
.............
.#..#...#..#.
.............
...##....##..
###..####..##
.............
..#...#...#..
.............
...##....##..
###..####..##
.............""",
    "eau": """
.............
.##....##....
#..#..#..#..#
....##....##.
.............
.##....##....
#..#..#..#..#
....##....##.
.............
.##....##....
#..#..#..#..#
....##....##.
.............""",
    "tomber": """
..........#.#
.........#.#.
........#.#.#
.......#.#.#.
......#.#.#..
.....#.#.#...
..###...#....
.#...#.#.....
#.....#......
#.....#......
#.....#......
.#...#.......
..###........""",
    "main": """
.....#.......
..#.#.#.#....
.#.##.##.#...
.#.##.##.#...
.#.##.##.#...
.#.##.##.#...
.#.......#.##
.#.......##.#
.#.........#.
.#........#..
..#......#...
...#....#....
...######....""",
    "bouche": """
..........#..
.........#..#
.####...#..#.
#....#..#..#.
#.....#.#..#.
#.##..#.#..#.
#.....#..#..#
#....#....#..
#...#........
#....#.......
#.....#......
#....#.......
.####........""",
    "roue": """
.....###.....
.##..#.#..##.
.#.###.###.#.
..##.....##..
..#..###..#..
###.#...#.###
#...#.#.#...#
###.#...#.###
..#..###..#..
..##.....##..
.#.###.###.#.
.##..#.#..##.
.....###.....""",
    "lame": """
......#......
.....#.#.....
.....#.#.....
.....#.#.....
.....#.#.....
.....#.#.....
.....#.#.....
.....#.#.....
.#...#.#...#.
..#########..
......#......
......#......
.....###.....""",
    "revenir": """
...######....
..#......#...
.#........#..
#...####...#.
#..#....#..#.
#..#..#..#.#.
#..#..#..#.#.
#...##...#.#.
.#......#..#.
..#....#..#..
...####..#...
.......##....
...####......""",
    # Le héros : une clé dressée, dont les trois dents (la boue, les hommes
    # et le ciel) font un E majuscule. La petite version, dans le texte ; la
    # grande est EMBLEM (`heros^`).
    "heros": """
############.
..#######....
..###........
..##.........
..##..#......
#########....
..##..#......
..##.........
..###........
..#######....
############.
.####........
.####........""",
}

MEANING = {
    "personne": "personne", "enfant": "enfant", "maison": "maison", "boue": "boue, terre",
    "eau": "eau", "feu": "feu", "ciel": "ciel", "soleil": "soleil", "etoile": "étoile",
    "pierre": "pierre", "tomber": "tomber", "monter": "monter", "main": "donner, faire",
    "oeil": "voir, savoir", "bouche": "parler", "roue": "machine", "lame": "lame, guerre",
    "bouclier": "protéger", "demon": "démon", "annee": "année", "revenir": "revenir",
    "paix": "paix", "lumiere": "lumière, énergie", "porte": "porte", "heros": "le héros « E »",
}

_DIAMOND = ["..#..", ".#.#.", "#...#", ".#.#.", "..#.."]
_BROKEN = ["####....####.", "...#.....#..."]


def _parse(text, mirror):
    rows = text.strip("\n").split("\n")
    width = 7 if mirror else SIZE
    if len(rows) != SIZE or any(len(r) != width for r in rows):
        raise ValueError([(i, len(r)) for i, r in enumerate(rows) if len(r) != width] or len(rows))
    if mirror:
        rows = [r + r[-2::-1] for r in rows]
    return np.array([[c == "#" for c in r] for r in rows])


SIGNS = {}
for _table, _mirror in ((_HALF, True), (_FULL, False)):
    for _name, _text in _table.items():
        try:
            SIGNS[_name] = _parse(_text, _mirror)
        except ValueError as err:
            raise ValueError("signe %s : %s" % (_name, err)) from None


def _emblem():
    """Le grand « E » du héros, d'après un croquis du PO (23/12) : une clé
    dressée, 28 × 52 pixels, pleine, aux motifs laissés en creux. Une barre et
    trois dents en pointes font un E majuscule : en haut le ciel (une étoile),
    au milieu les hommes, plus courte et à trois pointes, en bas la boue (des
    vagues). Chaque dent traverse la barre et dépasse à gauche en ergots. La
    barre se prolonge vers le bas en un long manche, plus épais, qui porte une
    pierre céleste."""
    w, h, k = 28, 52, 8
    big = Image.new("L", (w * k, h * k), 0)
    d = ImageDraw.Draw(big)

    def poly(*pts):
        d.polygon([(px * k, py * k) for px, py in pts], fill=255)
    poly((5, 0), (9, 0), (9, 34), (5, 34))                          # la barre
    poly((8, 0), (28, 0), (28, 1), (8, 8))                          # le ciel
    poly((8, 14), (13, 14), (19, 10.5), (17, 15), (22.5, 17), (17, 19), (19, 23.5), (13, 20), (8, 20))   # les hommes
    poly((8, 26), (28, 33), (28, 34), (8, 34))                      # la boue
    poly((4, 34), (10, 34), (10, 51), (9, 52), (5, 52), (4, 51))    # le manche
    out = np.array(big.resize((w, h), Image.BOX)) >= 118
    for row, x0 in ((0, 0), (7, 2), (14, 2), (19, 2), (26, 2), (33, 0)):   # les ergots
        out[row, x0:6] = True

    def carve(rows, px, py):
        for dy, r in enumerate(rows):
            for dx, c in enumerate(r):
                if c == "#":
                    out[py + dy, px + dx] = False
    carve([".#.", "###", ".#."], 9, 2)
    carve(["#"], 14, 3)
    carve([".#.", "###", ".#.", "#.#"], 10, 15)
    carve([".#...#..", "#.#.#.#."], 8, 30)
    carve(["..##..", ".####.", ".####.", "..##.."], 4, 37)    # la pierre céleste
    for py in (43, 46):
        carve(["..##..", ".#..#."], 4, py)
    return out


EMBLEM = _emblem()


def number(n):
    """Un nombre : milliers (cercles pointés), centaines (cercles), dizaines
    (barres), unités (points), côte à côte."""
    ring = np.array([[c == "#" for c in r] for r in
                     (".###.", "#...#", "#...#", "#...#", ".###.")])
    parts = []
    for value, kind in ((1000, "k"), (100, "c"), (10, "d"), (1, "u")):
        for _ in range(n // value % 10):
            m = np.zeros((7, {"k": 7, "c": 5, "d": 2, "u": 2}[kind]), bool)
            if kind == "k":
                m[:] = np.array([[c == "#" for c in r] for r in
                                 ("..###..", ".#...#.", "#..#..#", "#.###.#", "#..#..#", ".#...#.", "..###..")])
            elif kind == "c":
                m[1:6] = ring
            elif kind == "d":
                m[:] = True
            else:
                m[3:5] = True
            parts += [m, np.zeros((7, 2), bool)]
    return np.concatenate(parts[:-1], axis=1)


def sign(word):
    """Le dessin (tableau de booléens) d'un mot : nom, puis ses marques."""
    if word[0] == "n" and word[1:].isdigit():
        return number(int(word[1:]))
    name = word.rstrip("*!+^")
    marks = word[len(name):]
    m = EMBLEM if "^" in marks else SIGNS[name]
    if "+" in marks:
        m = np.concatenate([m, np.zeros((SIZE, 1), bool), m], axis=1)
    w = m.shape[1]
    if "*" in marks:
        top = np.zeros((6, w), bool)
        top[:5, w // 2 - 2:w // 2 + 3] = [[c == "#" for c in r] for r in _DIAMOND]
        m = np.concatenate([top, m])
    if "!" in marks:
        low = np.zeros((4, w), bool)
        x = (w - SIZE) // 2
        low[2:, x:x + SIZE] = [[c == "#" for c in r] for r in _BROKEN]
        m = np.concatenate([m, low])
    return m


def column(words, gap=4):
    """Une phrase en colonne (le premier mot en bas). Rend le dessin et la
    ligne du haut et du bas de chaque mot, dans l'ordre de lecture."""
    signs = [sign(w) for w in words]
    w = max(s.shape[1] for s in signs)
    h = sum(s.shape[0] for s in signs) + gap * (len(signs) - 1)
    out = np.zeros((h, w), bool)
    spans = []
    y = h
    for s in signs:
        y -= s.shape[0]
        x = (w - s.shape[1]) // 2
        out[y:y + s.shape[0], x:x + s.shape[1]] = s
        spans.append((y, y + s.shape[0]))
        y -= gap
    return out, spans
