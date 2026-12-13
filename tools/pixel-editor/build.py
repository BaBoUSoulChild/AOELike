"""Génère tools/pixel-editor/index.html à partir de template.html.

Les dimensions, l'échelle et l'ancrage de chaque sprite sont lus directement
dans les PNG de assets/ et dans les scripts GDScript, pour que l'éditeur reste
fidèle au jeu. À relancer après chaque changement de sprite ou de constante :

    python3 tools/pixel-editor/build.py
"""

import base64
import json
import pathlib
import re
import struct

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent

# clé: (libellé, png, script, constante d'échelle, constante d'offset)
SPRITES = {
    "villager": ("Villageois", "assets/shared/units/villager.png",
                 "scenes/entities/villager.gd", "SPRITE_SCALE", "SPRITE_OFFSET"),
    "tree": ("Arbre (bois)", "assets/shared/resources/tree.png",
             "scripts/resource_node.gd", "SPRITE_SCALE", "OFFSET_WOOD"),
    "gold": ("Rocher d'or", "assets/shared/resources/gold_rock.png",
             "scripts/resource_node.gd", "SPRITE_SCALE", "OFFSET_GOLD"),
    "town_center": ("Town Center", "assets/shared/buildings/town_center.png",
                    "scenes/entities/town_center.gd", "SPRITE_SCALE", "SPRITE_OFFSET"),
}


def png_size(data: bytes) -> tuple[int, int]:
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("pas un PNG")
    return struct.unpack(">II", data[16:24])


def read_const(script: str, name: str) -> str:
    text = (ROOT / script).read_text(encoding="utf-8")
    m = re.search(rf"const\s+{name}\s*:[^=]*=\s*(.+)", text)
    if not m:
        raise ValueError(f"{name} introuvable dans {script}")
    return m.group(1).strip()


def parse_vector2(expr: str) -> tuple[float, float]:
    m = re.match(r"Vector2\(\s*([-\d.]+)\s*,\s*([-\d.]+)\s*\)", expr)
    if not m:
        raise ValueError(f"Vector2 illisible : {expr}")
    return float(m.group(1)), float(m.group(2))


def main() -> None:
    config = {}
    for key, (label, png, script, scale_name, offset_name) in SPRITES.items():
        data = (ROOT / png).read_bytes()
        w, h = png_size(data)
        ox, oy = parse_vector2(read_const(script, offset_name))
        config[key] = {
            "label": label,
            "filename": pathlib.Path(png).name,
            "w": w, "h": h,
            "scale": float(read_const(script, scale_name)),
            "offsetX": ox, "offsetY": oy,
            "ref": "data:image/png;base64," + base64.b64encode(data).decode("ascii"),
        }

    payload = json.dumps(config, ensure_ascii=False).replace("<", "\\u003c")
    template = (HERE / "template.html").read_text(encoding="utf-8")
    marker = "/*__SPRITES_JSON__*/null"
    if marker not in template:
        raise ValueError("marqueur absent de template.html")
    out = HERE / "index.html"
    out.write_text(template.replace(marker, payload), encoding="utf-8")
    print(f"{out.relative_to(ROOT)} généré ({len(config)} sprites)")


if __name__ == "__main__":
    main()
