#!/usr/bin/env python3
"""Contrôle de la documentation (#307).

Il compare les pages du dépôt au dépôt lui-même et signale :
- un lien vers un fichier ou un titre qui n'existe pas ;
- un fichier cité entre accents graves (`make_house_v2.py`) qui n'existe plus ;
- un article de l'encyclopédie absent du sommaire, ou un lien vers un article
  inconnu ;
- un prix, des PV ou une valeur de fiche qui ne sont pas ceux du jeu
  (resources/batiments.cfg et classes.cfg) ;
- un script du jeu qui n'a pas sa place dans la page d'architecture.

Le journal des sprints (docs/journal/) et les comptes rendus de recette
(tests/acceptation/RESULTATS-*) racontent le passé : leurs liens sont vérifiés,
mais pas les fichiers qu'ils citent.

Lancer depuis n'importe où, sans rien installer :
  python3 -B tools/docs/check_docs.py
Il sort avec le code 1 s'il trouve une erreur.
"""

from __future__ import annotations

import re
import sys
from collections.abc import Iterator
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ENCYCLOPEDIA = "resources/encyclopedie"
JOURNAL = "docs/journal"
PAST = (JOURNAL, "tests/acceptation/RESULTATS")
ARCHITECTURE = "docs/14-architecture.md"
IGNORED_DIRS = {".git", ".godot", "build", "node_modules"}
CITED_SUFFIXES = "gd|cfg|py|tscn|png|sh|gdshader|md|yml|ogg|html|json"
RESOURCES = "bois|pierre|or|nourriture|métal céleste"
# Les fichiers cités qui ne sont pas dans le dépôt, et c'est normal : la
# sauvegarde et les réglages du joueur.
OUTSIDE_FILES = {"partie.json", "reglages.cfg"}
# « NOM.png », « site_scaffold_N.png », « AAAA-MM.html » : un modèle de nom.
NAME_PATTERN = re.compile(r"NOM|AAAA|_N\.")

# Un titre de docs/05 : les fiches de batiments.cfg qu'il décrit.
BUILDING_SECTIONS: dict[str, list[str]] = {
    "Caserne": ["caserne"],
    "Écurie": ["ecurie"],
    "Bibliothèque": ["bibliotheque"],
    "Forge": ["forge"],
    "Marché": ["marche"],
    "Observatoire": ["observatoire"],
    "Abri": ["abri"],
    "Palissade": ["palissade", "porte_palissade"],
    "Digue": ["digue", "porte_digue"],
    "Maison": ["maison"],
    "Ferme": ["ferme"],
    "Camps de récolte": ["camp_bucheron", "camp_mineur"],
    "Port de pêche": ["port_peche"],
    "Chantier naval": ["chantier_naval"],
    "Hôpital": ["hopital"],
    "Hutte de sorcière": ["hutte_sorciere"],
}
STAT_COLUMNS = ["pv", "attaque", "defense", "construction", "intelligence", "recolte",
                "endurance", "vitesse"]
STAT_WORDS = {"attaque": "attaque", "défense": "defense", "construction": "construction",
              "intelligence": "intelligence", "récolte": "recolte", "endurance": "endurance"}

Cost = dict[str, int]
Sheets = dict[str, dict[str, str]]


@dataclass
class Page:
    """Une page Markdown, ses lignes et les ancres de ses titres."""

    path: str
    lines: list[str]
    anchors: set[str] = field(default_factory=set)

    @classmethod
    def read(cls, file: Path) -> Page:
        page = cls(file.relative_to(ROOT).as_posix(), file.read_text(encoding="utf-8").split("\n"))
        seen: dict[str, int] = {}
        for _, line in page.prose():
            if re.match(r"#{1,6} ", line):
                slug = github_slug(line.lstrip("#"))
                count = seen.get(slug, 0)
                seen[slug] = count + 1
                page.anchors.add(f"{slug}-{count}" if count else slug)
        return page

    def prose(self) -> Iterator[tuple[int, str]]:
        """Les lignes numérotées, sans les blocs de code."""
        fenced = False
        for number, line in enumerate(self.lines, 1):
            if line.lstrip().startswith("```"):
                fenced = not fenced
            elif not fenced:
                yield number, line


class Report:
    def __init__(self) -> None:
        self.errors: list[str] = []
        self.checked: dict[str, int] = {}

    def check(self, kind: str, ok: bool, where: str, message: str) -> None:
        self.checked[kind] = self.checked.get(kind, 0) + 1
        if not ok:
            self.errors.append(f"{where} : {message}")


def github_slug(title: str) -> str:
    """L'ancre que GitHub donne à un titre."""
    title = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", title.strip().lower())
    return re.sub(r"[^\w\- ]", "", title).replace(" ", "-")


def read_sheets(name: str) -> Sheets:
    """Les sections d'un fichier de réglages, valeurs en texte, sans commentaire."""
    sheets: Sheets = {}
    section: dict[str, str] = {}
    for line in (ROOT / "resources" / name).read_text(encoding="utf-8").split("\n"):
        if head := re.match(r"\[(.+)\]\s*$", line):
            section = sheets.setdefault(head[1], {})
        elif entry := re.match(r"(\w+)\s*=\s*(.*?)\s*(?:;.*)?$", line):
            section[entry[1]] = entry[2]
    return sheets


def cost_of(sheet: dict[str, str], key: str = "cout") -> Cost:
    return {name: int(value) for name, value in re.findall(r'"(\w+)": (\d+)', sheet.get(key, ""))}


def stone_cost(wood: Cost) -> Cost:
    """La règle de la version pierre (#70), celle de BuildingCatalog.stone_cost."""

    def round5(x: float) -> int:
        return int(x / 5 + 0.5) * 5

    total = wood.get("bois", 0) * 1.25
    share = round5(total / 3)
    return {**wood, "bois": share, "pierre": round5(total - share)}


def building_values(sheet: dict[str, str]) -> tuple[list[Cost], list[float]]:
    """Les prix et les PV possibles d'un bâtiment, en bois et en pierre."""
    materials = re.findall(r"\w+", sheet.get("materiaux", "bois pierre"))
    cost, hp = cost_of(sheet), float(sheet["pv"])
    if materials == ["pierre"]:
        return [cost], [hp]
    costs, hps = [cost], [hp]
    if "pierre" in materials:
        costs.append(cost_of(sheet, "cout_pierre") or stone_cost(cost))
        hps.append(hp * 1.5)
    return costs, hps


def costs_in(text: str) -> list[Cost]:
    """« 95 bois, 185 pierre et 50 or » → {"bois": 95, "pierre": 185, "or": 50}."""
    part = rf"\d+ (?:{RESOURCES})\b"
    found = []
    for phrase in re.findall(rf"{part}(?:(?:, | et ){part})*", text):
        found.append({name.replace("métal céleste", "metal"): int(value)
                      for value, name in re.findall(rf"(\d+) ({RESOURCES})\b", phrase)})
    return found


def cells(line: str) -> list[str]:
    return [cell.strip() for cell in line.strip().strip("|").split("|")]


def first_number(cell: str) -> float | None:
    match = re.match(r"\**(\d+(?:,\d+)?)", cell)
    return float(match[1].replace(",", ".")) if match else None


def by_name(sheets: Sheets) -> dict[str, str]:
    names = {}
    for key, sheet in sheets.items():
        for label in ("nom", "nom_feminin"):
            if label in sheet:
                names.setdefault(sheet[label].strip('"').lower(), key)
    return names


# --- Les contrôles -------------------------------------------------------------


def check_links(pages: dict[str, Page], report: Report) -> None:
    for page in pages.values():
        if page.path.startswith(ENCYCLOPEDIA):
            continue
        for number, line in page.prose():
            for url in re.findall(r"\]\(([^)\s]+)\)", line):
                if re.match(r"[a-z]+:", url):
                    continue
                path, _, anchor = url.partition("#")
                target = page.path
                if path:
                    file = (ROOT / page.path).parent / path
                    if not file.exists():
                        report.check("liens", False, f"{page.path}:{number}", f"lien mort « {url} »")
                        continue
                    target = file.resolve().relative_to(ROOT).as_posix()
                ok = not anchor or target not in pages or anchor in pages[target].anchors
                report.check("liens", ok, f"{page.path}:{number}", f"titre introuvable « {url} »")


def check_cited_files(pages: dict[str, Page], files: list[str], report: Report) -> None:
    names = {Path(f).name for f in files}
    for page in pages.values():
        if page.path.startswith((ENCYCLOPEDIA, *PAST)):
            continue
        for number, line in page.prose():
            for cited in re.findall(rf"`(?:res://)?([\w./-]+\.(?:{CITED_SUFFIXES}))`", line):
                name = Path(cited).name
                if name.startswith("_") or cited.startswith("/") or cited in OUTSIDE_FILES or NAME_PATTERN.search(name):
                    continue
                if "/" in cited:
                    beside = ((ROOT / page.path).parent / cited).exists()
                    ok = beside or any(f == cited or f.endswith("/" + cited) for f in files)
                else:
                    ok = name in names
                report.check("fichiers cités", ok, f"{page.path}:{number}", f"fichier introuvable « {cited} »")


def check_encyclopedia(pages: dict[str, Page], report: Report) -> None:
    summary = (ROOT / ENCYCLOPEDIA / "sommaire.cfg").read_text(encoding="utf-8")
    listed = [a for block in re.findall(r"^articles = \[(.*?)\]", summary, re.M | re.S)
              for a in re.findall(r'"([^"]+)"', block)]
    articles = {Path(p).stem for p in pages if p.startswith(ENCYCLOPEDIA)}
    for article in sorted(articles | set(listed)):
        ok = article in articles and listed.count(article) == 1
        report.check("articles", ok, f"{ENCYCLOPEDIA}/sommaire.cfg",
                     f"l'article « {article} » doit avoir un fichier et une seule place au sommaire")
    for page in pages.values():
        if page.path.startswith(ENCYCLOPEDIA):
            for number, line in page.prose():
                for url in re.findall(r"(?<!!)\[[^\]]*\]\(([^)\s]+)\)", line):
                    report.check("articles", url in articles, f"{page.path}:{number}", f"article inconnu « {url} »")


def check_buildings(page: Page, report: Report) -> None:
    sheets = read_sheets("batiments.cfg")
    names = by_name(sheets)
    section: list[str] = []
    in_table = False
    priced: set[str] = set()
    for number, line in page.prose():
        where = f"{page.path}:{number}"
        if line.startswith("#"):
            title = re.sub(r" \(.*", "", line.lstrip("# ")).strip()
            section = BUILDING_SECTIONS.get(title, [])
            in_table = title == "Coûts et points de vie"
            continue
        if not line.startswith("|"):
            continue
        row = cells(line)
        if in_table and len(row) == 5:
            label = re.sub(r" \(.*|, par tuile", "", row[0]).lower()
            for name in label.split(", "):
                key = names.get(name) or {"hutte de sorcière": "hutte_sorciere"}.get(name)
                if key is None:
                    continue
                costs, hps = building_values(sheets[key])
                for cost in costs_in(row[1]) + costs_in(row[3]):
                    report.check("prix et PV", cost in costs, where, f"{name} : prix {cost}, le jeu dit {costs}")
                for hp in filter(None, (first_number(row[2]), first_number(row[4]))):
                    report.check("prix et PV", hp in hps, where, f"{name} : {hp:g} PV, le jeu dit {hps}")
        elif section and re.match(r"(Coût|Construction$|Points de vie$|PV)", row[0]):
            values = [building_values(sheets[key]) for key in section]
            text = " ".join(row[1:])
            for cost in costs_in(text):
                priced.update(section)
                ok = any(cost in costs for costs, _ in values)
                report.check("prix et PV", ok, where, f"{section[0]} : prix {cost}, le jeu dit {[v[0] for v in values]}")
            for hp in re.findall(r"(\d+) PV", text):
                ok = any(float(hp) in hps for _, hps in values)
                report.check("prix et PV", ok, where, f"{section[0]} : {hp} PV, le jeu dit {[v[1] for v in values]}")
    for keys in BUILDING_SECTIONS.values():
        if sheets[keys[0]].get("constructible") != "false":
            report.check("prix et PV", keys[0] in priced, page.path, f"aucun prix trouvé pour « {keys[0]} »")


def check_class_table(page: Page, report: Report) -> None:
    """Le tableau « Classe, PV, Attaque… » de docs/02."""
    sheets = read_sheets("classes.cfg")
    names = by_name(sheets)
    in_table = False
    for number, line in page.prose():
        if not line.startswith("|"):
            in_table = False
            continue
        row = cells(line)
        if row[0] == "Classe":
            in_table = True
            continue
        key = names.get(re.sub(r" \(.*", "", row[0]).lower())
        if not in_table or key is None:
            continue
        sheet = sheets[key]
        for column, cell in zip(STAT_COLUMNS, row[1:]):
            value = first_number(cell)
            if value is None or column not in sheet:
                continue
            report.check("fiches", value == float(sheet[column]), f"{page.path}:{number}",
                         f"{row[0]} : {column} {value:g}, le jeu dit {sheet[column]}")


def check_class_sections(page: Page, report: Report) -> None:
    """Les lignes « Valeurs de départ » et « Production » de docs/03 et 04."""
    sheets = read_sheets("classes.cfg")
    names = by_name(sheets)
    key: str | None = None
    for number, line in page.prose():
        where = f"{page.path}:{number}"
        if line.startswith("#"):
            title = re.sub(r"^[\d.]+ |^L'", "", line.lstrip("# ")).lower()
            key = next((names[n] for n in names if re.match(rf"{n}\b", title)), key)
            continue
        if key is None or not line.startswith("|"):
            continue
        row = cells(line)
        if row[0] == "Valeurs de départ":
            stats = re.findall(r"(\d+) (PV)", row[1]) + [
                (value, STAT_WORDS[word]) for word, value in re.findall(rf"({'|'.join(STAT_WORDS)}) (\d+)", row[1])]
            for value, stat in stats:
                report.check("fiches", float(value) == float(sheets[key][stat.lower()]), where,
                             f"{key} : {stat} {value}, le jeu dit {sheets[key][stat.lower()]}")
        elif row[0] == "Production" and costs_in(row[1]):
            expected = cost_of(sheets[key], "cout_production")
            for cost in costs_in(row[1]):
                report.check("prix et PV", cost == expected, where, f"{key} : prix {cost}, le jeu dit {expected}")


def check_production_costs(pages: dict[str, Page], report: Report) -> None:
    """« Produire soldat (40 nourriture et 20 or) » et « Villageois : 50 nourriture »."""
    sheets = {k: s for k, s in read_sheets("classes.cfg").items() if "cout_production" in s}
    names = "|".join(sheets)
    for page in pages.values():
        if page.path.startswith(JOURNAL):
            continue
        for number, line in page.prose():
            quotes = re.findall(rf"[Pp]roduire ({names}) \(([^)]+)\)", line)
            if line.startswith("| Produit |"):
                quotes += [(n.lower(), c) for n, c in re.findall(rf"(?i)({names}) : ([^;,]+)", line)]
            for name, text in quotes:
                for cost in costs_in(text):
                    expected = cost_of(sheets[name], "cout_production")
                    report.check("prix et PV", cost == expected, f"{page.path}:{number}",
                                 f"{name} : prix {cost}, le jeu dit {expected}")


def check_architecture(pages: dict[str, Page], files: list[str], report: Report) -> None:
    page = pages.get(ARCHITECTURE)
    if page is None:
        report.check("scripts situés", False, ARCHITECTURE, "la page manque")
        return
    text = "\n".join(page.lines)
    for file in files:
        name = Path(file).name
        if file.startswith(("scripts/", "scenes/")) and file.endswith(".gd"):
            report.check("scripts situés", f"`{name}`" in text, ARCHITECTURE, f"le script « {file} » n'y est pas")
        elif file.startswith("resources/") and file.endswith(".cfg") and not file.startswith(ENCYCLOPEDIA):
            report.check("scripts situés", f"`{name}`" in text, ARCHITECTURE, f"le réglage « {file} » n'y est pas")


def main() -> int:
    files = sorted(p.relative_to(ROOT).as_posix() for p in ROOT.rglob("*")
                   if p.is_file() and not IGNORED_DIRS & set(p.relative_to(ROOT).parts))
    pages = {f: Page.read(ROOT / f) for f in files if f.endswith(".md")}
    report = Report()
    check_links(pages, report)
    check_cited_files(pages, files, report)
    check_encyclopedia(pages, report)
    check_buildings(pages["docs/05-batiments.md"], report)
    check_class_table(pages["docs/02-caracteristiques.md"], report)
    for path in ("docs/03-humains.md", "docs/04-animaux.md"):
        check_class_sections(pages[path], report)
    check_production_costs(pages, report)
    check_architecture(pages, files, report)
    for error in report.errors:
        print(f"ERREUR {error}")
    summary = ", ".join(f"{count} {kind}" for kind, count in report.checked.items())
    print(f"Contrôlé : {summary}.")
    print(f"{len(report.errors)} erreur(s)." if report.errors else "La documentation est cohérente avec le jeu.")
    return 1 if report.errors else 0


if __name__ == "__main__":
    sys.exit(main())
