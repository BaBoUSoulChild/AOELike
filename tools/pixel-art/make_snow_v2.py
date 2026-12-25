"""La neige sur les toits, pour l'hiver (nouveau style).

Rejoue les scripts make_*_v2.py des bâtiments avec twinbee.SNOW vrai : leurs
toits sortent couverts de neige (twinbee.snow_cover). Pour chaque dessin, on
garde seulement les pixels qui changent par rapport au dessin normal du
dépôt, et on les écrit à côté sous le nom <dessin>_snow.png. Le jeu pose
cette couche par-dessus le bâtiment, en fondu, quand l'hiver s'installe
(Building.roof_snow).

Les dessins en feu et les ruines n'ont pas de neige : le feu la fait fondre
et une ruine n'a plus de toit.

    python3 tools/pixel-art/make_snow_v2.py [--sheet planche.png]
"""

import art_paths
import importlib
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import twinbee as tb  # noqa: E402

ROOT = HERE.parents[1]
OUT = art_paths.BUILDINGS
SCRIPTS = ["make_town_center_v2", "make_house_v2", "make_barracks_v2", "make_stable_v2",
           "make_hospital_v2", "make_camps_v2", "make_shelter_v2", "make_witch_hut_v2",
           "make_ports"]
SKIP = ("_burning", "_ruin", "_lights")


def render(name, snow, where):
    tb.SNOW = snow
    mod = importlib.import_module(name)
    # les scripts s'empruntent des fonctions d'écriture (l'écurie écrit par
    # celles de la caserne) : on redirige la sortie de tous
    for m in list(sys.modules.values()):
        if getattr(m, "__name__", "").startswith("make_") and hasattr(m, "OUT"):
            m.OUT = Path(where)
    argv, sys.argv = sys.argv, [name]
    try:
        mod.main()
    finally:
        sys.argv = argv
        tb.SNOW = False


def main():
    made = []
    for name in SCRIPTS:
        with tempfile.TemporaryDirectory() as plain, tempfile.TemporaryDirectory() as snowy:
            render(name, False, plain)
            render(name, True, snowy)
            for f in sorted(Path(snowy).glob("*.png")):
                if any(k in f.stem for k in SKIP):
                    continue
                a = np.array(Image.open(Path(plain) / f.name).convert("RGBA"))
                b = np.array(Image.open(f).convert("RGBA"))
                diff = np.any(a != b, axis=2)
                if not diff.any():
                    continue
                layer = np.zeros_like(b)
                layer[diff] = b[diff]
                out = OUT / (f.stem + "_snow.png")
                Image.fromarray(layer).save(out)
                made.append((f.name, out))
                print("%s : %d pixels de neige" % (out.name, diff.sum()))
    if "--sheet" in sys.argv:
        imgs = []
        labels = []
        for base, snow in made:
            if "_damaged" in base or "_neglected" in base:
                continue
            im = Image.open(OUT / base).convert("RGBA")
            im.alpha_composite(Image.open(snow).convert("RGBA"))
            imgs.append(im)
            labels.append(Path(base).stem)
        tb.sheet(imgs, labels).save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
