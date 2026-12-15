"""L'artisan (#54), tiré des dessins du villageois en changeant les couleurs.

    python3 -B tools/pixel-art/make_artisan.py [--sheet APERCU.png]

Écrit, dans assets/shared/units/ :
- artisan.png (repos), artisan_walk_<dir>.png et artisan_attack_<dir>.png
  (8 directions), artisan_death.png, artisan_carry_<ressource>.png ;
et assets/shared/ui/portrait_artisan.png.

Sa tenue se reconnaît au premier coup d'œil : une chemise bleu ardoise au-
dessus de la ceinture, un tablier de cuir fauve en dessous, un outil au fer
sombre (le geste reste celui du villageois). Même taille, même ancrage et
mêmes bandes d'images que le villageois : le jeu les lit avec les mêmes
réglages. Premières versions, à retoucher dans l'atelier ; relancer ce script
écrase les retouches.
"""

import pathlib
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
UNITS = ROOT / "assets/shared/units"
UI = ROOT / "assets/shared/ui"

FRAME_W = 64
# La tunique verte du villageois, du plus clair au plus sombre.
TUNIC = [(182, 216, 138), (148, 192, 104), (110, 154, 78), (76, 110, 58), (38, 56, 28)]
# Au-dessus de la ceinture : une chemise de lin bleu ardoise.
SHIRT = [(170, 190, 214), (128, 152, 184), (92, 114, 148), (62, 80, 110), (30, 40, 58)]
# En dessous : le tablier de cuir fauve.
APRON = [(226, 172, 112), (196, 136, 78), (160, 102, 54), (116, 70, 34), (60, 36, 18)]
# La ceinture (repère de la taille) et la boucle.
BELT = {(85, 51, 26), (214, 163, 63)}
# Le fer de la hache devient le fer sombre d'un marteau de charpentier.
IRON = {
    (228, 228, 232): (150, 150, 158),
    (176, 176, 176): (112, 112, 120),
    (122, 122, 130): (82, 82, 92),
}
DIRS = ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
CARRY = ["wood", "gold", "stone", "meat", "berries"]


def belt_row(px, x0, h):
    """La ligne de la ceinture dans cette image (celle qui en a le plus)."""
    best, best_n = None, 0
    # la taille est entre les lignes 44 et 62 (les cheveux ont le même brun)
    for y in range(44, min(h, 63)):
        n = sum(1 for x in range(x0, x0 + FRAME_W) if px[x, y][3] and px[x, y][:3] in BELT)
        if n > best_n:
            best, best_n = y, n
    return best


def recolor(src, dst, split=True):
    im = Image.open(src).convert("RGBA")
    px = im.load()
    w, h = im.size
    for x0 in range(0, w, FRAME_W):
        belt = belt_row(px, x0, h) if split else None
        for y in range(h):
            for x in range(x0, min(x0 + FRAME_W, w)):
                r, g, b, a = px[x, y]
                if not a:
                    continue
                rgb = (r, g, b)
                if rgb in TUNIC:
                    i = TUNIC.index(rgb)
                    table = APRON if belt is not None and y > belt else SHIRT
                    px[x, y] = table[i] + (a,)
                elif rgb in IRON:
                    px[x, y] = IRON[rgb] + (a,)
    im.save(dst)
    return im


def main():
    made = []
    made.append(recolor(UNITS / "villager.png", UNITS / "artisan.png"))
    for d in DIRS:
        made.append(recolor(UNITS / f"villager_walk_{d}.png", UNITS / f"artisan_walk_{d}.png"))
        made.append(recolor(UNITS / f"villager_attack_{d}.png", UNITS / f"artisan_attack_{d}.png"))
    # couché de profil : pas de ceinture horizontale, toute la tunique en chemise
    made.append(recolor(UNITS / "villager_death.png", UNITS / "artisan_death.png", split=False))
    for c in CARRY:
        made.append(recolor(UNITS / f"villager_carry_{c}.png", UNITS / f"artisan_carry_{c}.png"))
    # le portrait ne montre que les épaules : la chemise
    recolor(UI / "portrait_villager.png", UI / "portrait_artisan.png", split=False)
    if "--sheet" in sys.argv:
        out = sys.argv[sys.argv.index("--sheet") + 1]
        width = max(im.width for im in made)
        sheet = Image.new("RGBA", (width, sum(im.height for im in made)), (200, 200, 200, 255))
        y = 0
        for im in made:
            sheet.alpha_composite(im, (0, y))
            y += im.height
        sheet.save(out)


if __name__ == "__main__":
    main()
