"""Les têtes de la vue de loin (#128, retouchées le 19/12/2026).

    python3 -B tools/pixel-art/make_far_heads.py [--sheet APERCU.png]

Quand on dézoome, chaque personnage n'est plus qu'un point. Le PO a demandé
de montrer sa tête à la place : le jeu pose ce petit buste sur un médaillon à
la couleur du camp (LodLayer). Les animaux aussi : la tête de profil du
sanglier, du cerf et du lapin, et de leurs petits.

Le buste est celui du dessin en jeu, vu de face, au repos, mais sans l'outil
(hache, marteau, épée, bâton) : les mêmes lignes que make_humans_v2.py et
make_knight_v2.py, rejouées sans outil, puis la tête et le haut des épaules
découpés. On reconnaît ainsi chacun à sa coiffe et à ses habits : cheveux
roux et tunique verte du villageois, tunique bleue de l'artisan, lunettes rondes de l'intellectuel, casque du
soldat, capuchon vert à plume de l'archer, chapeau de la sorcière ; le chevalier garde la tête de son cheval
sous lui et porte un plumet rouge sur son casque (demande du PO du 19/12 :
sans lui, il ressemblait trop au soldat). Le dessin garde son contour coloré, jamais noir.

Sortie : assets/ (idem) far_<qui>.png (humains et animaux)
"""
import art_paths
import pathlib
import sys

from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import make_humans_v2 as hm  # noqa: E402

OUT = art_paths.UI
## Lignes gardées du dessin à pied (64 × 92) : du haut du chapeau au haut
## des épaules.
TOP, NECK = 30, 71
## Lignes gardées du chevalier (96 × 100) : son casque, ses épaules et le
## haut de la tête du cheval.
KNIGHT_TOP, KNIGHT_NECK = 20, 55


def _no_tool(g):
    """L'outil n'est pas dessiné : la tête doit rester dégagée."""


def _trim(im):
    return im.crop(im.getbbox())


def _bust(im, top, bottom):
    """Du haut de la coiffe jusqu'aux épaules, sans l'ombre portée."""
    return _trim(im.crop((0, top, im.width, bottom)))


def walker(who):
    hm.use(who)
    keep = hm.tool_front
    hm.tool_front = _no_tool
    holding, hm.HOLDING = hm.HOLDING, False
    im = hm.render(hm.frame('s', 0))
    hm.tool_front, hm.HOLDING = keep, holding
    return _bust(im, TOP, NECK)


## Le plumet du chevalier (demande du PO du 19/12) : une touffe de plumes
## rouges plantée au sommet du casque dans une douille dorée, qui s'arque vers
## l'arrière et dépasse au-dessus du médaillon, comme le chapeau de la
## sorcière. Contour rouge sombre, jamais noir ; lumière en haut à gauche.
PLUME = [
    "........oooo......",
    "......ooHHLLoo....",
    ".....oHHLLLMMMoo..",
    "....oHLLMMMMMMDDo.",
    "....oLLMMDooDDMDDo",
    "...oLLMMDo..oDoDo.",
    "...oLMMDo....o.o..",
    "....ogGgo.........",
]
## Coin haut-gauche du motif dans l'image du médaillon : la douille (dernière
## ligne) se pose sur la pointe du casque.
PLUME_AT = (9, 0)
PLUME_COLORS = {'o': '#8a3a48', 'D': '#b8464e', 'M': '#d8606a', 'L': '#ee8f8c',
                'H': '#f8c0b4', 'g': '#b88a48', 'G': '#e8c070'}


def plume(im):
    """Plante le plumet sur le casque du chevalier, dans son médaillon."""
    px = im.load()
    x0, y0 = PLUME_AT
    for j, row in enumerate(PLUME):
        for i, c in enumerate(row):
            if c != '.':
                px[x0 + i, y0 + j] = _rgb(PLUME_COLORS[c])
    return im


def _rgb(s):
    return (int(s[1:3], 16), int(s[3:5], 16), int(s[5:7], 16), 255)


def knight():
    """Le cavalier et la tête de son cheval, vus de face, sans l'épée."""
    import make_knight_v2 as kn
    keep = hm.tool_front
    hm.tool_front = _no_tool
    im = hm.render(kn.knight_frame('s', 0, 'idle'))
    hm.tool_front = keep
    return _bust(im, KNIGHT_TOP, KNIGHT_NECK)


## Le médaillon : toutes les images ont la même taille, le centre du
## médaillon au même pixel (LodLayer.MEDAL_CENTER, MEDAL_RADIUS).
W, H = 28, 38
CENTER = (14, 26)
RADIUS = 11


def medal(bust):
    """Pose le buste dans l'image du médaillon : les épaules en bas du
    cercle, rognées par lui ; la coiffe peut dépasser en haut."""
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cx, cy = CENTER
    x0 = cx - bust.width // 2
    y0 = cy + RADIUS - bust.height
    im.alpha_composite(bust, (x0, y0))
    px = im.load()
    for y in range(H):
        for x in range(W):
            inside = (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= RADIUS ** 2
            if y >= cy and not inside:
                px[x, y] = (0, 0, 0, 0)
    return im


## Les animaux (demande du PO du 19/12) : la tête de profil, tirée de la
## première image du repos, centrée dans le médaillon ; le cou et le corps
## sont rognés par le cercle, les bois du cerf et les oreilles dépassent.
## (dessin, largeur d'une image, centre de la tête dans l'image)
ANIMALS = {
    'boar': ('boar_idle_e', 64, (45, 23)),
    'boarlet': ('boarlet_idle_e', 64, (45, 23)),
    'deer': ('deer_idle', 80, (59, 24)),
    'fawn': ('fawn_idle', 80, (59, 24)),
    'rabbit': ('rabbit_idle', 16, (8, 9)),
    'kit': ('kit_idle', 16, (8, 9)),
}
## Le lapin entier (16 × 14) serait un point dans le médaillon : il y est
## montré × 2 (une échelle entière, les pixels restent nets).
DOUBLED = ('rabbit', 'kit')


def animal(name):
    sheet, fw, (hx_, hy_) = ANIMALS[name]
    src = Image.open(hm.OUT / f"{sheet}.png").convert("RGBA")
    src = src.crop((0, 0, fw, src.height))
    if name in DOUBLED:
        src = src.resize((src.width * 2, src.height * 2), Image.NEAREST)
        hx_, hy_ = hx_ * 2, hy_ * 2
    # sans l'ombre portée (prune, transparente) : seulement les pixels pleins
    px = src.load()
    for y in range(src.height):
        for x in range(src.width):
            if px[x, y][3] < 255:
                px[x, y] = (0, 0, 0, 0)
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cx, cy = CENTER
    im.alpha_composite(src, (cx - hx_, cy - hy_)) if cx - hx_ >= 0 and cy - hy_ >= 0 else \
        im.alpha_composite(src.crop((max(0, hx_ - cx), max(0, hy_ - cy), src.width, src.height)),
                           (max(0, cx - hx_), max(0, cy - hy_)))
    out = im.load()
    for y in range(H):
        for x in range(W):
            inside = (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= RADIUS ** 2
            # au-dessus du cercle, seuls les bois et les oreilles, près de la tête
            above = y < cy - RADIUS + 2 and abs(x + 0.5 - cx) < 8
            if not inside and not above:
                out[x, y] = (0, 0, 0, 0)
    return im


def heads():
    out = {who: walker(who) for who in ('villager', 'artisan', 'scholar', 'soldier', 'archer', 'witch', 'ewen')}
    out['knight'] = knight()
    made = {who: medal(b) for who, b in out.items()}
    made['knight'] = plume(made['knight'])
    for name in ANIMALS:
        made[name] = animal(name)
    return made


def main():
    made = heads()
    for who, im in made.items():
        im.save(OUT / f"far_{who}.png")
        print("écrit", OUT / f"far_{who}.png", im.size)
    if "--sheet" in sys.argv:
        k = 8
        w = sum(im.width + 4 for im in made.values())
        h = max(im.height for im in made.values())
        sheet = Image.new("RGBA", (w, h), (169, 207, 156, 255))
        from PIL import ImageDraw
        d = ImageDraw.Draw(sheet)
        x = 0
        for i, im in enumerate(made.values()):
            cx, cy = x + CENTER[0], CENTER[1]
            ring = [(90, 150, 230, 255)] * 5 + [(220, 80, 70, 255)] * 2 + [(184, 140, 77, 255)] * 4
            ring = ring[i % len(ring)] if i != 2 else (220, 80, 70, 255)
            d.ellipse([cx - RADIUS - 1.5, cy - RADIUS - 1.5, cx + RADIUS + 0.5, cy + RADIUS + 0.5], fill=ring)
            d.ellipse([cx - RADIUS, cy - RADIUS, cx + RADIUS - 1, cy + RADIUS - 1], fill=(250, 243, 228, 255))
            sheet.alpha_composite(im, (x, h - im.height))
            x += im.width + 4
        sheet.resize((w * k, h * k), Image.NEAREST).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
