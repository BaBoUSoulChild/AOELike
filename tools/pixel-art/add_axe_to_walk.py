#!/usr/bin/env python3
"""Met la hache du villageois au repos dans sa main sur les 32 images de marche.

Les bandes de marche (assets/shared/units/villager_walk_*.png) ont été dessinées
sans outil, alors que le sprite au repos tient une hache. Ce script reprend les
pixels de cette hache et la place dans la main, image par image :
- vues de face, de dos et de trois quarts : hache dressée le long du corps,
  fer à hauteur d'épaule (en miroir pour les directions tournées vers la gauche) ;
- vues de profil (est, ouest) : la main passe devant le corps, la hache pend
  donc au bout du bras, fer vers le bas.
Le poing reste dessiné devant le manche. Le script est idempotent : le relancer
repeint les mêmes pixels. À relancer si les bandes de marche sont régénérées.

Usage (depuis la racine du repo) :
    python3 tools/pixel-art/add_axe_to_walk.py          # modifie les PNG en place
    python3 tools/pixel-art/add_axe_to_walk.py --out d  # écrit dans le dossier d

Dépendance : Pillow.

ATTENTION (nouveau style) : ce script part des anciens dessins du villageois,
en grand. Depuis make_villager_v2.py et bake_villager_scale.py, ces dessins
sont réduits à leur taille d'affichage : relancer ce script tel quel donnerait
des personnages trop petits. Ne pas le relancer avant de le passer au nouveau
style.
"""
import argparse
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
parser = argparse.ArgumentParser(description="Ajoute la hache aux images de marche du villageois.")
parser.add_argument("--out", type=Path, help="dossier de sortie (par défaut : en place)")
args = parser.parse_args()
units = ROOT / "assets/shared/units"
out = args.out or units
out.mkdir(parents=True, exist_ok=True)
SKIN = {(217, 162, 115), (240, 199, 154), (168, 112, 74)}
AXE_COLOURS = {(58, 58, 66), (74, 47, 28), (228, 228, 232), (176, 176, 176), (122, 122, 130)}
SHAFT = (74, 47, 28)

# 1. Hache du sprite au repos, relative au centre de la prise (poing).
idle = Image.open(units / "villager.png").convert("RGBA"); ip = idle.load()
GX, GY = 14, 44
axe = {}
for y in range(16, 62):
    for x in range(6, 20):
        c = ip[x, y]
        if c[3] and c[:3] in AXE_COLOURS:
            axe[(x - GX, y - GY)] = c[:3]
for y, xs in ((41, (13, 14)), (42, (13, 14)), (43, (13, 14)), (44, (12, 13)), (45, (12, 13)), (46, (12, 13))):
    for x in xs:
        axe[(x - GX, y - GY)] = SHAFT  # manche caché par le poing au repos

# Directions tournées vers la droite : main gauche de l'écran, hache comme au
# repos. Vers la gauche : main droite de l'écran, hache en miroir.
LEFT_HAND = {"e", "se", "s", "ne"}
# Vues de profil : la main passe devant le corps, la hache dressée cacherait le
# visage. Elle pend donc au bout du bras, fer vers le bas, tranchant vers l'avant.
SIDE = {"e": -1, "w": 1}

def hands(px, f):
    pts = [(x - f * 64, y) for x in range(f * 64, f * 64 + 64) for y in range(48, 75)
           if px[x, y][3] and px[x, y][:3] in SKIN]
    xs = sorted({p[0] for p in pts}); clusters = []; cur = []
    for x in xs:
        if cur and x - cur[-1] > 2:
            clusters.append(cur); cur = []
        cur.append(x)
    if cur: clusters.append(cur)
    res = []
    for c in clusters:
        cp = [p for p in pts if c[0] <= p[0] <= c[-1]]
        res.append(((c[0] + c[-1]) / 2.0, (min(p[1] for p in cp) + max(p[1] for p in cp)) / 2.0))
    return res

for d in ["e", "se", "s", "sw", "w", "nw", "n", "ne"]:
    im = Image.open(units / f"villager_walk_{d}.png").convert("RGBA"); px = im.load()
    for f in range(4):
        hs = hands(px, f)
        hx, hy = (min(hs) if d in LEFT_HAND else max(hs))
        gx = int(round(hx)) ; gy = int(round(hy))
        for (dx, dy), col in axe.items():
            if d in SIDE:
                if dy > 1:
                    continue  # le bout du manche sous le poing disparaît
                x = gx + SIDE[d] * dx
                y = gy - dy
            else:
                x = gx + dx if d in LEFT_HAND else gx - dx  # miroir autour de la prise
                y = gy + dy
            if not (0 <= x < 64 and 0 <= y < 92):
                continue
            X = f * 64 + x
            cur = px[X, y]
            if cur[3] and cur[:3] in SKIN:
                continue  # le poing reste devant le manche
            px[X, y] = col + (255,)
    im.save(out / f"villager_walk_{d}.png")
print(f"hache ajoutée aux 8 bandes de marche ({len(axe)} pixels) -> {out}")
