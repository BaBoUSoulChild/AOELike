"""Ajoute à assets/fonts/symboles.ttf une « espace insécable » vide en U+E000.

Sur le web, Godot n'a pas les règles de coupure de ligne d'ICU : il coupe à
toute espace, même insécable (U+00A0, U+202F). Un caractère de la zone privée
(U+E000) n'est pas une espace pour lui : il ne coupe pas, et le glyphe vide
ci-dessous l'affiche comme une espace fine. L'encyclopédie s'en sert dans les
guillemets et devant « : ; ? ! » (recette du sprint 13).

Usage : python3 tools/fonts/espace_insecable.py  (sans effet si déjà fait)
"""
from pathlib import Path

from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

FONT = Path(__file__).resolve().parents[2] / "assets" / "fonts" / "symboles.ttf"
CODEPOINT = 0xE000
NAME = "uniE000"
WIDTH_EM = 0.2  # une espace fine, un peu moins large qu'une espace ordinaire


def main() -> None:
    font = TTFont(FONT)
    cmap = font.getBestCmap()
    if CODEPOINT in cmap:
        print("déjà présente")
        return
    width = round(font["head"].unitsPerEm * WIDTH_EM)
    order = font.getGlyphOrder() + [NAME]
    font.setGlyphOrder(order)
    font["glyf"][NAME] = TTGlyphPen(None).glyph()
    font["hmtx"][NAME] = (width, 0)
    for table in font["cmap"].tables:
        if table.isUnicode():
            table.cmap[CODEPOINT] = NAME
    font["maxp"].numGlyphs = len(order)
    font.save(FONT)
    print("ajoutée, largeur", width)


if __name__ == "__main__":
    main()
