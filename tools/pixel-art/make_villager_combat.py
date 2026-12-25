#!/usr/bin/env python3
"""Dessine les premières versions des images de combat du villageois (#40).

- Attaque : 8 bandes de 4 images (256×92), une par direction :
  hache levée, coup porté, fin du geste, retour. Le bras qui tient la hache
  est redessiné à chaque image ; l'autre bras et le corps viennent de la
  première image de marche de la même direction.
- Mort : 1 bande de 4 images vue de profil (regard à droite, retournée par le
  jeu quand le villageois regarde à gauche) : il recule, bascule en arrière,
  puis reste allongé, la hache tombée devant lui.

Les corps sont pris dans les bandes de marche telles qu'elles étaient avant
l'ajout de la hache (commit 1d8f21a, voir add_axe_to_walk.py) : la hache y est
redessinée en mouvement. Il faut donc l'historique git complet.

Ce sont des ébauches : elles se retouchent ensuite dans l'atelier de dessin
(tools/pixel-editor), comme les autres dessins.

Usage (depuis la racine du repo) :
    python3 tools/pixel-art/make_villager_combat.py          # écrit dans assets/ (rangement : resources/dessins.cfg)
    python3 tools/pixel-art/make_villager_combat.py --out d  # écrit dans le dossier d

Dépendance : Pillow.

ATTENTION (nouveau style) : ce script part des anciens dessins du villageois,
en grand. Depuis make_humans_v2.py, ces dessins
sont réduits à leur taille d'affichage : relancer ce script tel quel donnerait
des personnages trop petits. Ne pas le relancer avant de le passer au nouveau
style.
"""
import art_paths
import argparse
import io
import math
import subprocess
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
BEFORE_AXE = "1d8f21a^"  # bandes de marche sans hache
FW, FH = 64, 92  # taille d'une image
DIRS = ["e", "se", "s", "sw", "w", "nw", "n", "ne"]

# Palette (celle des dessins existants)
OUTLINE = (38, 56, 28)        # contour de la tunique
SLEEVE_LIGHT = (148, 192, 104)
SLEEVE = (110, 154, 78)
SLEEVE_DARK = (76, 110, 58)
SKIN_LIGHT = (240, 199, 154)
SKIN = (217, 162, 115)
SKIN_DARK = (168, 112, 74)
SKIN_LINE = (94, 58, 36)
SHAFT = (74, 47, 28)
IRON_LINE = (58, 58, 66)
IRON_DARK = (122, 122, 130)
IRON = (176, 176, 176)
IRON_EDGE = (228, 228, 232)
SKINS = {SKIN_LIGHT, SKIN, SKIN_DARK, SKIN_LINE}
SHADOW = (30, 24, 18, 90)

# Directions tournées vers la gauche de l'écran : la hache passe dans la main
# droite de l'écran (comme pour la marche, voir add_axe_to_walk.py).
FACING = {  # direction du regard au sol (x vers la droite, y vers le joueur)
    "e": (1, 0), "se": (1, 1), "s": (0, 1), "sw": (-1, 1),
    "w": (-1, 0), "nw": (-1, -1), "n": (0, -1), "ne": (1, -1),
}
LEFT_HAND = {"e", "se", "s", "ne"}
PROFILE = {"e", "w"}
SHOULDER_Y = 41
ARM = 15          # épaule -> poing
SHAFT_BACK = 3    # bout du manche qui dépasse sous le poing
SHAFT_FRONT = 21  # poing -> fer
# Les 4 temps du coup : (angle du bras, angle du manche), en degrés, comptés
# depuis l'avant vers le haut dans le plan du geste. La dernière image est
# aussi la garde, tenue entre deux coups.
SWING = [(115, 130), (15, -15), (-40, -75), (45, 100)]
# Le geste vise devant le milieu du corps, pas devant l'épaule : le plan du
# coup est un peu tourné vers l'intérieur.
INWARD = 0.4


def git_png(path: str) -> Image.Image:
    data = subprocess.run(["git", "show", f"{BEFORE_AXE}:{path}"], cwd=ROOT,
                          check=True, capture_output=True).stdout
    return Image.open(io.BytesIO(data)).convert("RGBA")


def body_frame(d: str) -> Image.Image:
    """Première image de marche (pieds posés), sans hache."""
    return git_png(f"assets/civilizations/bretons/units/villager/villager_walk_{d}.png").crop((0, 0, FW, FH))


def hand_centre(im: Image.Image, left: bool) -> tuple[float, float]:
    px = im.load()
    pts = [(x, y) for x in range(FW) for y in range(48, 75)
           if px[x, y][3] == 255 and px[x, y][:3] in SKINS]
    side = [p for p in pts if (p[0] < 32) == left] or pts
    xs = [p[0] for p in side]
    ys = [p[1] for p in side]
    return (min(xs) + max(xs)) / 2.0, (min(ys) + max(ys)) / 2.0


def remove_arm(im: Image.Image, d: str, left: bool) -> None:
    """Efface le bras qui tenait la hache (la manche, ou la main de profil)."""
    px = im.load()
    if d in PROFILE:
        # la main passe devant la tunique : on repeint la tunique par-dessus
        hx, hy = hand_centre(im, left)
        for y in range(int(hy) - 3, int(hy) + 4):
            for x in range(int(hx) - 4, int(hx) + 5):
                if px[x, y][3] == 255 and px[x, y][:3] in SKINS:
                    px[x, y] = px[x, int(hy) - 4]
        return
    # vues de face, de dos et de trois quarts : la manche est la colonne
    # extérieure de la tunique ; le bord du torse reçoit un contour
    xs, edge = (range(16, 21), 21) if left else (range(42, 47), 41)
    for y in range(39, 60):
        for x in xs:
            px[x, y] = (0, 0, 0, 0)
        px[edge, y] = OUTLINE + (255,)


class Layer:
    """Pixels d'un élément (bras ou hache), dessinés devant ou derrière le corps."""

    def __init__(self) -> None:
        self.px: dict[tuple[int, int], tuple] = {}

    def put(self, x: int, y: int, col: tuple, over: bool = True) -> None:
        if 0 <= x < FW and 0 <= y < FH and (over or (x, y) not in self.px):
            self.px[(x, y)] = col

    def draw_on(self, im: Image.Image, under: bool = False) -> None:
        p = im.load()
        for (x, y), col in self.px.items():
            if not under or p[x, y][3] == 0:
                p[x, y] = col + (255,)


def seg_dist(px: float, py: float, a, b) -> tuple[float, float]:
    """Distance au segment [a, b] et position le long (0..1)."""
    ax, ay = a
    bx, by = b
    vx, vy = bx - ax, by - ay
    ll = vx * vx + vy * vy
    t = 0.0 if ll == 0 else max(0.0, min(1.0, ((px - ax) * vx + (py - ay) * vy) / ll))
    cx, cy = ax + t * vx, ay + t * vy
    return math.hypot(px - cx, py - cy), t


def draw_arm(layer: Layer, shoulder, hand) -> None:
    # manche : 4 pixels d'épaisseur, contour sombre, côté haut-gauche éclairé
    vx, vy = hand[0] - shoulder[0], hand[1] - shoulder[1]
    n = math.hypot(vx, vy) or 1.0
    nx, ny = -vy / n, vx / n
    if nx + ny > 0:
        nx, ny = -nx, -ny  # normale tournée vers la lumière (haut-gauche)
    for y in range(FH):
        for x in range(FW):
            dist, _ = seg_dist(x, y, shoulder, hand)
            if dist <= 1.6:
                side = (x - shoulder[0]) * nx + (y - shoulder[1]) * ny
                col = SLEEVE_LIGHT if side > 0.5 else SLEEVE if side > -0.6 else SLEEVE_DARK
                layer.put(x, y, col)
            elif dist <= 2.6:
                layer.put(x, y, OUTLINE, over=False)
    # poing
    hx, hy = round(hand[0]), round(hand[1])
    fist = {(-1, -1): SKIN_LIGHT, (0, -1): SKIN_LIGHT, (1, -1): SKIN,
            (-1, 0): SKIN_LIGHT, (0, 0): SKIN, (1, 0): SKIN_DARK,
            (-1, 1): SKIN, (0, 1): SKIN_DARK, (1, 1): SKIN_DARK}
    for (dx, dy), col in fist.items():
        layer.put(hx + dx, hy + dy, col)
    for dx in range(-2, 3):
        for dy in range(-2, 3):
            if max(abs(dx), abs(dy)) == 2 and abs(dx) + abs(dy) < 4:
                layer.put(hx + dx, hy + dy, SKIN_LINE, over=False)


def draw_axe(layer: Layer, pommel, tip, blade_side) -> None:
    """Manche de 2 pixels, fer à un seul tranchant du côté blade_side."""
    ux, uy = tip[0] - pommel[0], tip[1] - pommel[1]
    ln = math.hypot(ux, uy) or 1.0
    ux, uy = ux / ln, uy / ln
    px_, py_ = -uy, ux  # perpendiculaire à l'écran
    if px_ * blade_side[0] + py_ * blade_side[1] < 0:
        px_, py_ = -px_, -py_
    head: dict[tuple[int, int], tuple] = {}
    for y in range(FH):
        for x in range(FW):
            rx, ry = x - tip[0], y - tip[1]
            a = rx * ux + ry * uy        # le long du manche (0 = bout)
            p = rx * px_ + ry * py_      # vers le tranchant
            # lame : un éventail qui s'élargit vers le tranchant
            if -9.5 <= a <= 0.5 and 0.5 <= p <= 7.5 and abs(a + 4.5) <= 1.6 + 0.55 * p:
                head[(x, y)] = IRON_EDGE if p > 6.3 else IRON if p > 2.2 else IRON_DARK
            # ergot de l'autre côté
            elif -6 <= a <= -2 and -2.6 <= p <= -0.5:
                head[(x, y)] = IRON_DARK
    # manche (sous le fer)
    for y in range(FH):
        for x in range(FW):
            dist, _ = seg_dist(x, y, pommel, tip)
            if dist <= 0.95 and (x, y) not in head:
                layer.put(x, y, SHAFT)
    for (x, y), col in head.items():
        layer.put(x, y, col)
    for (x, y) in list(head):
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (x + dx, y + dy)
            if q not in head:
                layer.put(q[0], q[1], IRON_LINE, over=False)


def project(fx: float, fy: float, angle: float, length: float) -> tuple[float, float, float]:
    """Vecteur de longueur donnée dans le plan du geste -> (dx, dy écran, profondeur)."""
    c, s = math.cos(math.radians(angle)), math.sin(math.radians(angle))
    gx, gy, z = c * fx * length, c * fy * length, s * length
    return gx, 0.5 * gy - z, gy


def attack_strip(d: str) -> Image.Image:
    base = body_frame(d)
    left = d in LEFT_HAND
    hx, _ = hand_centre(base, left)
    remove_arm(base, d, left)
    fx, fy = FACING[d]
    n = math.hypot(fx, fy)
    fx, fy = fx / n, fy / n
    # vers l'intérieur : vers le milieu du corps (de profil, le bras est du
    # côté du joueur, le milieu est donc « derrière »)
    ix, iy = (0, -1) if d in PROFILE else ((1, 0) if left else (-1, 0))
    fx, fy = fx + INWARD * ix, fy + INWARD * iy
    n = math.hypot(fx, fy)
    fx, fy = fx / n, fy / n
    shoulder = (hx, SHOULDER_Y) if d in PROFILE else ((18.5, SHOULDER_Y) if left else (44.5, SHOULDER_Y))
    strip = Image.new("RGBA", (FW * 4, FH))
    for f, (arm_a, shaft_a) in enumerate(SWING):
        adx, ady, adepth = project(fx, fy, arm_a, ARM)
        hand = (shoulder[0] + adx, shoulder[1] + ady)
        sdx, sdy, sdepth = project(fx, fy, shaft_a, 1.0)
        pommel = (hand[0] - sdx * SHAFT_BACK, hand[1] - sdy * SHAFT_BACK)
        tip = (hand[0] + sdx * SHAFT_FRONT, hand[1] + sdy * SHAFT_FRONT)
        # tranchant tourné vers le sens du coup (vers l'avant et le bas)
        bdx, bdy, _ = project(fx, fy, shaft_a - 90, 1.0)
        if abs(bdx) + abs(bdy) < 0.3:
            bdx, bdy = (fx or (1 if left else -1)), 1
        arm, axe = Layer(), Layer()
        draw_arm(arm, shoulder, hand)
        draw_axe(axe, pommel, tip, (bdx, bdy))
        # profondeur : de profil, le bras est du côté du joueur ; sinon un
        # geste vers l'arrière (dos au joueur) passe derrière le corps
        near = 6 if d in PROFILE else 0
        frame = Image.new("RGBA", (FW, FH))
        behind = [(axe, near + adepth + sdepth * SHAFT_FRONT * 0.5), (arm, near + adepth * 0.5)]
        for layer, depth in behind:
            if depth < -1:
                layer.draw_on(frame)
        frame.alpha_composite(base)
        for layer, depth in sorted(behind, key=lambda e: e[1]):
            if depth >= -1:
                layer.draw_on(frame)
        # le poing passe devant le manche
        if adepth + near >= -1:
            fist = Layer()
            draw_arm(fist, hand, hand)
            fist.draw_on(frame)
        strip.paste(frame, (f * FW, 0))
    return strip


def shadow(width: int) -> Image.Image:
    im = Image.new("RGBA", (FW, FH))
    p = im.load()
    cx, cy, rx, ry = 31.5, 84.5, width / 2.0, 5.0
    for y in range(78, FH):
        for x in range(FW):
            if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                p[x, y] = SHADOW
    return im


def death_strip() -> Image.Image:
    base = body_frame("e")
    p = base.load()
    for y in range(FH):
        for x in range(FW):
            if 0 < p[x, y][3] < 255:
                p[x, y] = (0, 0, 0, 0)  # l'ombre est redessinée à part
    # centre de bascule entre les pieds ; des coordonnées entières gardent
    # l'image allongée (90°) nette, sans pixel décalé
    feet = (32, 80)
    # (bascule en degrés, glissement x, glissement y, largeur de l'ombre)
    steps = [(14, 2, 0, 34), (42, 11, 0, 40), (70, 22, -3, 52), (90, 30, -3, 60)]
    # hache, lâchée puis posée au sol devant lui : (fer, angle du manche)
    axes = [((48, 58), 60), ((52, 76), 30), ((50, 86), 10), ((46, 88), 0)]
    strip = Image.new("RGBA", (FW * 4, FH))
    for f, ((rot, dx, dy, sw), (tip, ang)) in enumerate(zip(steps, axes)):
        frame = shadow(sw)
        axe = Layer()
        a = math.radians(ang)
        ux, uy = math.cos(a), -math.sin(a)
        pommel = (tip[0] - ux * (SHAFT_FRONT + SHAFT_BACK), tip[1] - uy * (SHAFT_FRONT + SHAFT_BACK))
        draw_axe(axe, pommel, tip, (0, -1) if ang < 45 else (1, 0))
        body = base.rotate(rot, resample=Image.Resampling.NEAREST, center=feet,
                           translate=(dx, dy))
        frame.alpha_composite(body)
        axe.draw_on(frame)  # au sol, devant le corps
        strip.paste(frame, (f * FW, 0))
    return strip


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", type=Path, default=art_paths.UNITS)
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    for d in DIRS:
        attack_strip(d).save(args.out / f"villager_attack_{d}.png")
    death_strip().save(args.out / "villager_death.png")
    print(f"8 bandes d'attaque et 1 bande de mort -> {args.out}")


if __name__ == "__main__":
    main()
