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
.###.........
##.##........
.###.........
.############
.############
.###.........
.###.........
.##########..
.##########..
.###.........
.###.........
.############
.############""",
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
    """Le grand « E » du héros : une clé, 25 × 39 pixels, pleine, aux motifs
    laissés en creux. Une barre et trois dents font un E majuscule : en haut
    le ciel (des étoiles), au milieu les hommes, en bas la boue (des vagues).
    Au-dessus, le manche, celui qui les relie : un anneau qui tient une pierre
    céleste. Il est plus petit que la lettre, pour que le E se lise d'abord."""
    w, h, top = 25, 39, 11
    y, x = np.mgrid[0:h, 0:w]
    out = (x >= 1) & (x <= 7) & (y >= top)           # la barre
    for row, end in ((0, 24), (11, 21), (22, 24)):   # les dents
        t = top + row
        out |= (y >= t) & (y <= t + 5) & (x >= 1) & (x <= end)
        out[t, end] = out[t + 5, end] = False
        if row < 22:                                 # l'entaille d'une clé
            out[t + 5, end - 5:end - 3] = False
        else:
            out[t, end - 5:end - 3] = False
    ring = (x - 4) ** 2 + (y - 5) ** 2               # l'anneau du manche
    out |= ring <= 27
    out[ring <= 10] = False
    out |= np.abs(x - 4) + np.abs(y - 5) <= 1        # la pierre céleste
    out |= (y == 10) & (x >= 2) & (x <= 6)

    def carve(rows, px, py):
        for dy, r in enumerate(rows):
            for dx, c in enumerate(r):
                if c == "#":
                    out[py + dy, px + dx] = False
    for px in (9, 14, 19):
        carve([".#.", "###", ".#."], px, top + 1)
    for px in (9, 14):
        carve([".#.", "###", "#.#"], px, top + 12)
    carve([".#...#...#...", "#.#.#.#.#.#.#"], 9, top + 24)
    for py in (6, 17):                               # la barre : on monte
        carve(["..#..", ".#.#.", "#...#"], 2, top + py + 1)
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
