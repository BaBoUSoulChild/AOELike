"""Où sont rangés les dessins (#91), pour tous les scripts de dessin.

Les rayons sont écrits dans resources/dessins.cfg, que le jeu lit aussi
(scripts/art.gd). Un script ne connaît que la famille et le nom du fichier :

    from art_paths import UNITS
    image.save(UNITS / "villager_walk_e.png")
    # -> assets/civilizations/bretons/units/villager/villager_walk_e.png
"""

import configparser
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ASSETS = ROOT / "assets"
_HEAD = re.compile(r"^(?:portrait|far)_(.+)$")


def _load():
    parser = configparser.ConfigParser(comment_prefixes=(";",))
    parser.optionxform = str
    parser.read(ROOT / "resources/dessins.cfg", encoding="utf-8")
    return {s: {k: v.strip('"') for k, v in parser[s].items()} for s in parser.sections()}


RULES = _load()


def _match(kind, stem):
    """Le dossier annoncé par le plus long début de nom, ou None."""
    found = [k for k in RULES[kind] if k != "defaut" and (stem == k or stem.startswith(k + "_"))]
    return RULES[kind][max(found, key=len)] if found else None


def folder(kind, name):
    """Le dossier, sous assets/, du dessin « name » de la famille « kind »."""
    stem = name.split(".")[0]
    hit = _match(kind, stem)
    head = _HEAD.match(stem) if kind == "ui" else None
    if hit is None and head:
        hit = _match("units", head[1]) or _match("boats", head[1])
    return hit or RULES[kind]["defaut"]


class Family:
    """Une famille de dessins, qui s'emploie comme un dossier."""

    def __init__(self, kind):
        self.kind = kind

    def __truediv__(self, name):
        path = ASSETS / folder(self.kind, str(name)) / str(name)
        path.parent.mkdir(parents=True, exist_ok=True)
        return path

    def __add__(self, name):
        """Le chemin depuis la racine du dépôt, en texte (atelier, zones de clic)."""
        return f"assets/{folder(self.kind, name)}/{name}"

    def mkdir(self, **_options):
        """Rien à faire : le dossier est créé avec le dessin."""

    def glob(self, pattern):
        """Les dessins de la famille, dans tous leurs dossiers."""
        folders = sorted(set(RULES[self.kind].values()))
        return [p for f in folders for p in (ASSETS / f).glob(pattern)]


UNITS = Family("units")
BOATS = Family("boats")
BUILDINGS = Family("buildings")
RESOURCES = Family("resources")
UI = Family("ui")
