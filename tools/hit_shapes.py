"""Calcule les zones de clic des sprites (enveloppe convexe des pixels opaques).

Le jeu teste les clics sur ces polygones, exprimés dans les coordonnées du
nœud (échelle et décalage du sprite compris). À relancer après un changement
d'arbre, de rocher d'or ou de Town Center, puis recopier les constantes
affichées dans les scripts indiqués :

    python3 tools/hit_shapes.py

Le test `tests/test_click_zones.gd` vérifie que chaque polygone couvre
toujours tous les pixels opaques de son sprite.
"""

import pathlib
import re

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent

# (constante, script, PNG ou liste de PNG de même taille, constante d'échelle,
# constante de décalage). Avec plusieurs PNG, la zone les couvre tous : l'arbre
# garde la même zone à toutes ses étapes de coupe (#44).
SHAPES = [
    ("HIT_WOOD", "scripts/resource_node.gd", [
        "assets/shared/resources/tree.png",
        "assets/shared/resources/tree_notched.png",
        "assets/shared/resources/tree_leaning.png",
    ], "SPRITE_SCALE", "OFFSET_WOOD"),
    ("HIT_GOLD", "scripts/resource_node.gd", "assets/shared/resources/gold_rock.png", "SPRITE_SCALE", "OFFSET_GOLD"),
    ("HIT_BERRY", "scripts/resource_node.gd", [
        "assets/shared/resources/berry_bush.png",
        "assets/shared/resources/berry_bush_empty.png",
    ], "SPRITE_SCALE", "OFFSET_BERRY"),
    ("HIT_SPRITE", "scenes/entities/town_center.gd", "assets/shared/buildings/town_center.png", "SPRITE_SCALE", "SPRITE_OFFSET"),
    ("HIT_RUIN", "scenes/entities/town_center.gd", "assets/shared/buildings/town_center_ruin.png", "SPRITE_SCALE", "SPRITE_OFFSET"),
    # chantier d'une tuile (#53)
    ("HIT_FOUNDATION", "scenes/entities/building.gd", "assets/shared/buildings/site_foundation.png", "SITE_SCALE", "SITE_OFFSET"),
    ("HIT_SCAFFOLD", "scenes/entities/building.gd", "assets/shared/buildings/site_scaffold.png", "SITE_SCALE", "SITE_OFFSET"),
    ("HIT_SPRITE", "scenes/entities/house.gd", [
        "assets/shared/buildings/house.png",
        "assets/shared/buildings/house_damaged.png",
        "assets/shared/buildings/house_burning.png",
    ], "SPRITE_SCALE", "SPRITE_OFFSET"),
    ("HIT_RUIN", "scenes/entities/house.gd", "assets/shared/buildings/house_ruin.png", "SPRITE_SCALE", "SPRITE_OFFSET"),
    ("HIT_STONE", "scenes/entities/house.gd", [
        "assets/shared/buildings/house_stone.png",
        "assets/shared/buildings/house_stone_damaged.png",
        "assets/shared/buildings/house_stone_burning.png",
    ], "SPRITE_SCALE", "SPRITE_OFFSET"),
    ("HIT_STONE_RUIN", "scenes/entities/house.gd", "assets/shared/buildings/house_stone_ruin.png", "SPRITE_SCALE", "SPRITE_OFFSET"),
    # caserne (#46)
    ("HIT_SPRITE", "scenes/entities/barracks.gd", [
        "assets/shared/buildings/barracks.png",
        "assets/shared/buildings/barracks_damaged.png",
        "assets/shared/buildings/barracks_burning.png",
    ], "SPRITE_SCALE", "SPRITE_OFFSET"),
    ("HIT_RUIN", "scenes/entities/barracks.gd", "assets/shared/buildings/barracks_ruin.png", "SPRITE_SCALE", "SPRITE_OFFSET"),
    ("HIT_STONE", "scenes/entities/barracks.gd", [
        "assets/shared/buildings/barracks_stone.png",
        "assets/shared/buildings/barracks_stone_damaged.png",
        "assets/shared/buildings/barracks_stone_burning.png",
    ], "SPRITE_SCALE", "SPRITE_OFFSET"),
    ("HIT_STONE_RUIN", "scenes/entities/barracks.gd", "assets/shared/buildings/barracks_stone_ruin.png", "SPRITE_SCALE", "SPRITE_OFFSET"),
    # écurie (#47)
    ("HIT_SPRITE", "scenes/entities/stable.gd", [
        "assets/shared/buildings/stable.png",
        "assets/shared/buildings/stable_damaged.png",
        "assets/shared/buildings/stable_burning.png",
    ], "SPRITE_SCALE", "SPRITE_OFFSET"),
    ("HIT_RUIN", "scenes/entities/stable.gd", "assets/shared/buildings/stable_ruin.png", "SPRITE_SCALE", "SPRITE_OFFSET"),
    ("HIT_STONE", "scenes/entities/stable.gd", [
        "assets/shared/buildings/stable_stone.png",
        "assets/shared/buildings/stable_stone_damaged.png",
        "assets/shared/buildings/stable_stone_burning.png",
    ], "SPRITE_SCALE", "SPRITE_OFFSET"),
    ("HIT_STONE_RUIN", "scenes/entities/stable.gd", "assets/shared/buildings/stable_stone_ruin.png", "SPRITE_SCALE", "SPRITE_OFFSET"),
]
ALPHA_MIN = 128  # un pixel compte comme opaque à partir de cette opacité
EPSILON = 1.0    # tolérance de simplification, en pixels du sprite


def read_const(script: str, name: str) -> str:
    text = (ROOT / script).read_text(encoding="utf-8")
    m = re.search(rf"const\s+{name}\s*:[^=]*=\s*(.+)", text)
    if not m:
        raise ValueError(f"{name} introuvable dans {script}")
    return m.group(1).strip()


def convex_hull(points):
    pts = sorted(set(points))
    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lower, upper = [], []
    for p in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) <= 0:
            lower.pop()
        lower.append(p)
    for p in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) <= 0:
            upper.pop()
        upper.append(p)
    return lower[:-1] + upper[:-1]


def simplify(hull, eps):
    """Retire les sommets presque alignés : l'écart reste sous eps pixels."""
    pts = list(hull)
    changed = True
    while changed and len(pts) > 4:
        changed = False
        for i in range(len(pts)):
            a, b, c = pts[i - 1], pts[i], pts[(i + 1) % len(pts)]
            ab = ((c[0] - a[0]) ** 2 + (c[1] - a[1]) ** 2) ** 0.5
            area2 = abs((b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]))
            if ab > 0 and area2 / ab < eps:
                del pts[i]
                changed = True
                break
    return pts


def main() -> None:
    for const, script, png, scale_name, offset_name in SHAPES:
        scale = float(read_const(script, scale_name))
        ox, oy = [float(v) for v in re.match(r"Vector2\(\s*([-\d.]+)\s*,\s*([-\d.]+)\s*\)", read_const(script, offset_name)).groups()]
        corners = []
        for path in ([png] if isinstance(png, str) else png):
            im = Image.open(ROOT / path).convert("RGBA")
            w, h = im.size
            for y in range(h):
                for x in range(w):
                    if im.getpixel((x, y))[3] >= ALPHA_MIN:
                        corners += [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)]
        hull = simplify(convex_hull(corners), EPSILON)
        node = [((x - w / 2 + ox) * scale, (y - h / 2 + oy) * scale) for x, y in hull]
        body = ", ".join(f"Vector2({x:.1f}, {y:.1f})" for x, y in node)
        print(f"# {script}\nconst {const}: Array[Vector2] = [{body}]\n")


if __name__ == "__main__":
    main()
