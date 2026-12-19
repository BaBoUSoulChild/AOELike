"""La pierre (#70), tirée des dessins de l'or en changeant les couleurs.

    python3 tools/pixel-art/make_stone.py [--sheet APERCU.png]

Écrit :
- assets/shared/resources/stone_rock.png : la carrière, un rocher de granit
  gris aux blocs clairs (tiré de gold_rock.png) ;
- assets/shared/resources/stone_rock_empty.png : la carrière épuisée ;
- assets/shared/units/villager_carry_stone.png : le villageois qui porte
  des pierres (tiré de villager_carry_gold.png) ;
- assets/shared/ui/icon_stone.png : l'icône du bandeau (tirée de icon_gold.png).

Même taille et même ancrage que les dessins de l'or. Premières versions, à
retoucher dans l'atelier ; relancer ce script écrase les retouches.

ATTENTION (nouveau style) : ce script part des anciens dessins du villageois,
en grand. Depuis make_villager_v2.py et bake_villager_scale.py, ces dessins
sont réduits à leur taille d'affichage : relancer ce script tel quel donnerait
des personnages trop petits. Ne pas le relancer avant de le passer au nouveau
style.

NOUVEAU STYLE : la carrière, le rocher et le buisson sont maintenant dessinés
par make_resources_v2.py (plus grands, montrés à l'échelle 1) ; ce script les
écraserait par les anciens.
"""

import pathlib
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
RES = ROOT / "assets/shared/resources"
UNITS = ROOT / "assets/shared/units"
UI = ROOT / "assets/shared/ui"

# Le rocher brun devient du granit gris-bleu.
ROCK = {
    (92, 80, 70): (96, 98, 104),
    (82, 70, 56): (80, 82, 88),
    (160, 144, 126): (158, 160, 164),
    (133, 117, 101): (128, 130, 136),
    (176, 160, 144): (178, 180, 184),
    (51, 41, 31): (50, 50, 56),
    (120, 106, 90): (114, 116, 122),
    (42, 36, 30): (40, 40, 46),
    (74, 64, 56): (72, 74, 80),
    (58, 50, 42): (58, 58, 64),
}
# Les pépites d'or deviennent des blocs de pierre taillée, plus clairs.
NUGGET = {
    (240, 200, 64): (200, 200, 196),
    (184, 138, 32): (150, 150, 148),
    (255, 240, 160): (232, 232, 226),
    (90, 62, 10): (70, 70, 72),
    (240, 208, 96): (210, 210, 204),
    (160, 122, 40): (128, 128, 128),
    (214, 163, 63): (176, 176, 172),
}


def recolor(src, table):
    im = Image.open(src).convert("RGBA")
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a and (r, g, b) in table:
                px[x, y] = table[(r, g, b)] + (a,)
    return im


def main() -> None:
    both = {**ROCK, **NUGGET}
    rock = recolor(RES / "gold_rock.png", both)
    rock.save(RES / "stone_rock.png")
    empty = recolor(RES / "gold_rock_empty.png", ROCK)
    empty.save(RES / "stone_rock_empty.png")
    carry = recolor(UNITS / "villager_carry_gold.png", NUGGET)
    carry.save(UNITS / "villager_carry_stone.png")
    icon = recolor(UI / "icon_gold.png", NUGGET)
    icon.save(UI / "icon_stone.png")
    if "--sheet" in sys.argv:
        out = pathlib.Path(sys.argv[sys.argv.index("--sheet") + 1])
        sheet = Image.new("RGBA", (96 * 2 + 64 * 2 + 30, 96), (88, 138, 60, 255))
        x = 0
        for im in (rock, empty, carry, icon):
            sheet.alpha_composite(im, (x, 0))
            x += im.width + 10
        sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST).save(out)
    print("ok")


if __name__ == "__main__":
    main()
