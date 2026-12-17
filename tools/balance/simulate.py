#!/usr/bin/env python3
"""Outil d'équilibrage (#67) : simule l'évolution des personnages sur une
longue partie, sans jouer pendant des heures.

Il lit les mêmes réglages que le jeu :
  resources/vie.cfg      âge, expérience, fatigue, santé, entraînement
  resources/classes.cfg  valeurs de départ des classes
et reproduit les règles de scripts/life.gd minute par minute de jeu.

Lancer depuis la racine du dépôt :
  python3 -B tools/balance/simulate.py
Il écrit dans tools/balance/resultats/ :
  resultats.md     le tableau des scénarios et les repères du PO, puis les
                   trajets de récolte (#129)
  <scenario>.png   les courbes de chaque scénario

Il ne demande que Python 3 et Pillow (déjà utilisé par les outils de dessin).
"""

import json
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "tools", "balance", "resultats")

# Le calendrier du jeu (scripts/game_clock.gd) : un mois = 3 journées de
# 10 minutes = 30 minutes de jeu en vitesse normale.
MONTH_MINUTES = 30.0
DAYS_PER_MONTH = 3
# Vitesses de jeu (scripts/settings.gd) : un mois dure 15 min en rapide,
# 30 en normale, 60 en lente (temps réel).
SPEEDS = {"rapide": 2.0, "normale": 1.0, "lente": 0.5}


# --- Lecture des fichiers de réglages (format ConfigFile de Godot) ----------------
def read_cfg(path):
    """Sections → clés → valeurs. Les valeurs suivent la syntaxe de Godot,
    proche du JSON : nombres, "textes", [listes], {dictionnaires}."""
    data, section = {}, None
    with open(path, encoding="utf-8") as f:
        for raw in f:
            line = raw.strip()
            if not line or line.startswith(";"):
                continue
            if line.startswith("[") and line.endswith("]"):
                section = line[1:-1]
                data[section] = {}
                continue
            if "=" not in line or section is None:
                continue
            key, value = line.split("=", 1)
            value = value.strip()
            # commentaire en fin de ligne, hors des guillemets
            if ";" in value and not value.startswith('"'):
                value = value.split(";", 1)[0].strip()
            try:
                data[section][key.strip()] = json.loads(value)
            except ValueError:
                data[section][key.strip()] = value.strip('"')
    return data


VIE = read_cfg(os.path.join(ROOT, "resources", "vie.cfg"))
CLASSES = read_cfg(os.path.join(ROOT, "resources", "classes.cfg"))
DISTANCES = read_cfg(os.path.join(ROOT, "resources", "distances.cfg"))
ECHELLE = read_cfg(os.path.join(ROOT, "resources", "echelle.cfg"))
CARTE = read_cfg(os.path.join(ROOT, "resources", "carte.cfg"))
BATIMENTS = read_cfg(os.path.join(ROOT, "resources", "batiments.cfg"))


def v(section, key, default=0.0):
    return VIE.get(section, {}).get(key, default)


# --- Un personnage, comme Life (scripts/life.gd) ---------------------------------
class Character:
    KEYS = ["attaque", "defense", "construction", "intelligence", "recolte", "endurance"]

    def __init__(self, class_id, potential, lifespan, fitness, rng):
        sheet = CLASSES[class_id]
        self.base = {k: float(sheet.get(k, 0.0)) for k in self.KEYS}
        self.stats = dict(self.base)
        self.potential = potential
        self.lifespan = lifespan
        self.fitness = fitness
        self.fatigue = 0.0
        self.age = 0.0
        self.aging_steps = 0
        self.practice = {}
        self.month_minutes = 0.0
        self.hp_ratio = 1.0
        self.fed = True
        self.hunger = 0
        self.resting = False
        self.train_timer = 0.0
        self.dead_at = None
        self.rng = rng

    # fatigue (#65)
    def fatigue_rate(self, activity, rest):
        rate = float(v("fatigue", activity, 0.0))
        if rate > 0:
            return rate * v("fatigue", "endurance_reference", 5.0) / max(0.5, self.stats["endurance"])
        return rate * rest * self.recovery()

    # santé (#68)
    def suffering(self):
        return (self.hp_ratio < v("souffrance", "blesse", 0.5)
                or self.fatigue > v("souffrance", "epuise", 80.0)
                or self.fitness < v("sante", "mauvaise", 30.0))

    def recovery(self):
        f = 1.0
        if self.fitness >= v("sante", "bonne", 70.0):
            f *= v("sante", "repos_bonne_sante", 1.2)
        if self.suffering():
            f *= v("souffrance", "recuperation", 0.5)
        return f

    def health_rate(self, activity):
        rate = 0.0
        if activity == "repos":
            rate += v("sante", "repos", 8.0)
        elif activity == "entrainement":
            rate += v("entrainement", "sante_souffrance" if self.suffering() else "sante_forme", 0.0)
        rate += v("sante", "nourri", 3.0) if self.fed else -v("sante", "faim", 5.0) * max(1, self.hunger)
        if self.age >= v("sante", "age_debut", 6.0):
            rate -= v("sante", "age", 2.0)
        if self.suffering():
            rate -= v("sante", "souffrance_par_jour", 2.0) * DAYS_PER_MONTH
        return rate

    def effective_lifespan(self):
        top = v("sante", "tres_bonne", 80.0)
        bonus = min(1.0, max(0.0, (self.fitness - top) / max(1.0, 100.0 - top)))
        return self.lifespan + v("sante", "vie_bonus", 2.0) * bonus

    def train(self):
        gain, cap = v("entrainement", "gain", 0.01), 1.0 + v("entrainement", "plafond", 0.25)
        for k in ("attaque", "defense"):
            b, now = self.base[k], self.stats[k]
            self.stats[k] = max(now, min(now + gain * b, b * cap))

    def end_month(self):
        p = self.potential
        self.stats["intelligence"] += p * self.base["intelligence"]
        for activity, minutes in self.practice.items():
            share = min(1.0, minutes / MONTH_MINUTES)
            for k in v("experience", activity, []):
                self.stats[k] += p * share * self.base[k]
        self.practice = {}

    def grow_older(self):
        loss = v("age", "vieillissement_perte", 0.05)
        if self.fitness > v("sante", "tres_bonne", 80.0):
            loss *= 0.5
        floor = v("age", "vieillissement_plancher", 0.5)
        for k in ("attaque", "defense"):
            self.stats[k] = max(self.base[k] * floor, self.stats[k] - loss * self.base[k])

    def minute(self, wanted, rest_place):
        """Une minute de jeu. wanted : l'activité voulue ; rest_place :
        l'efficacité du repos là où il est."""
        if self.fatigue >= 100.0:
            self.resting = True
        if self.resting and self.fatigue <= v("fatigue", "reprise", 50.0):
            self.resting = False
        activity = "repos" if self.resting else wanted
        self.fatigue = min(100.0, max(0.0, self.fatigue + self.fatigue_rate(activity, rest_place)))
        self.fitness = min(100.0, max(0.0, self.fitness + self.health_rate(activity) / MONTH_MINUTES))
        if activity == "entrainement":
            self.train_timer += 60.0
            while self.train_timer >= v("entrainement", "periode", 30.0):
                self.train_timer -= v("entrainement", "periode", 30.0)
                if self.suffering():
                    if self.rng.random() < v("entrainement", "risque", 0.3):
                        self.hp_ratio = max(0.05, self.hp_ratio - v("entrainement", "blessure", 0.05))
                else:
                    self.train()
        else:
            self.train_timer = 0.0
        self.practice[activity] = self.practice.get(activity, 0.0) + 1.0
        if activity != "repos":
            self.practice["effort"] = self.practice.get("effort", 0.0) + 1.0
        self.age += 1.0 / MONTH_MINUTES
        self.month_minutes += 1.0
        if self.month_minutes >= MONTH_MINUTES:
            self.month_minutes = 0.0
            self.end_month()
        period = v("age", "vieillissement_periode", 6.0)
        while int(self.age // period) > self.aging_steps:
            self.aging_steps += 1
            self.grow_older()
        if self.age >= self.effective_lifespan():
            self.dead_at = self.age
        return activity


# --- Les scénarios ------------------------------------------------------------------
def cycle(*parts):
    """Un emploi du temps qui se répète : [(activité, minutes), …]."""
    out = []
    for activity, minutes in parts:
        out += [activity] * minutes
    return out


WORKER = cycle(("recolte", 8), ("marche", 3), ("recolte", 8), ("marche", 3), ("repos", 2))
BUILDER = cycle(("construction", 12), ("marche", 2), ("repos", 2))
SCENARIOS = [
    # (identifiant, titre, classe, potentiel, emploi du temps, minutes d'entraînement par mois, PV)
    ("villageois_jamais", "Un villageois qui ne s'entraîne jamais", "villageois", 0.04, WORKER, 0, 1.0),
    ("villageois_un_peu", "Un villageois qui s'entraîne 5 minutes par mois", "villageois", 0.04, WORKER, 5, 1.0),
    ("soldat_souvent", "Un soldat qui s'entraîne 10 minutes par mois", "soldat", 0.04, WORKER, 10, 1.0),
    ("potentiel_0", "Potentiel 0", "villageois", 0.0, WORKER, 0, 1.0),
    ("potentiel_005", "Potentiel 0,05", "villageois", 0.05, WORKER, 0, 1.0),
    ("potentiel_010", "Potentiel 0,10", "villageois", 0.10, WORKER, 0, 1.0),
    ("soldat_batisseur", "Un soldat qui construit beaucoup (potentiel 0,10)", "soldat", 0.10, BUILDER, 0, 1.0),
    ("blesse_entraine", "Un blessé (40 % de PV) qui s'entraîne quand même", "villageois", 0.04, WORKER, 10, 0.4),
    ("armee_debut", "Une armée du début de partie : quand la renouveler ?", "soldat", 0.04, WORKER, 0, 1.0),
]
LIFESPAN = 10.0      # le milieu de 8 à 12 mois
FITNESS = 80.0       # le milieu de 70 à 90
REST_PLACE = 1.0     # près du Town Center


def simulate(scenario, months=14.0, seed=1):
    sid, title, class_id, potential, schedule, train_min, hp = scenario
    rng = random.Random(seed)
    c = Character(class_id, potential, LIFESPAN, FITNESS, rng)
    c.hp_ratio = hp
    rows, exhausted, minutes = [], 0, 0
    total = int(months * MONTH_MINUTES)
    for m in range(total):
        in_month = m % int(MONTH_MINUTES)
        wanted = "entrainement" if in_month < train_min else schedule[m % len(schedule)]
        c.minute(wanted, REST_PLACE)
        minutes += 1
        if c.fatigue > v("souffrance", "epuise", 80.0):
            exhausted += 1
        if m % 10 == 0:
            rows.append({"mois": c.age, **{k: c.stats[k] / c.base[k] * 100 if c.base[k] else 100.0 for k in c.KEYS},
                         "sante": c.fitness, "fatigue": c.fatigue})
        if c.dead_at is not None:
            break
    return c, rows, exhausted / max(1, minutes)


# --- Les courbes (Pillow) -----------------------------------------------------------
COLORS = {"attaque": (220, 70, 60), "defense": (90, 120, 220), "intelligence": (150, 90, 200),
          "construction": (230, 150, 40), "recolte": (60, 160, 80), "sante": (230, 80, 150),
          "fatigue": (120, 120, 120)}
LABELS = {"attaque": "Attaque", "defense": "Défense", "intelligence": "Intelligence",
          "construction": "Construction", "recolte": "Récolte", "sante": "Santé", "fatigue": "Fatigue"}


def font(size):
    for path in ("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
                 "/usr/share/fonts/TTF/DejaVuSans.ttf", "C:/Windows/Fonts/arial.ttf",
                 "/System/Library/Fonts/Supplemental/Arial.ttf"):
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def chart(path, title, rows, keys):
    W, H, L, R, T, B = 900, 460, 60, 170, 50, 50
    img = Image.new("RGB", (W, H), (250, 248, 240))
    d = ImageDraw.Draw(img)
    f, ft = font(13), font(17)
    d.text((L, 14), title, fill=(30, 30, 30), font=ft)
    top = max(130.0, max(max(r[k] for k in keys) for r in rows))
    months = max(1.0, rows[-1]["mois"])
    def xy(m, val):
        return (L + (W - L - R) * m / months, H - B - (H - T - B) * val / top)
    for val in range(0, int(top) + 1, 20):
        y = xy(0, val)[1]
        d.line([(L, y), (W - R, y)], fill=(220, 215, 200))
        d.text((L - 40, y - 8), "%d %%" % val, fill=(90, 90, 90), font=f)
    for m in range(0, int(months) + 1, 2):
        x = xy(m, 0)[0]
        d.text((x - 6, H - B + 6), str(m), fill=(90, 90, 90), font=f)
    d.text(((W - R) / 2, H - 22), "mois de jeu (30 min en vitesse normale)", fill=(90, 90, 90), font=f)
    y100 = xy(0, 100)[1]
    d.line([(L, y100), (W - R, y100)], fill=(150, 150, 150), width=2)
    for i, k in enumerate(keys):
        pts = [xy(r["mois"], r[k]) for r in rows]
        d.line(pts, fill=COLORS[k], width=3)
        d.rectangle([W - R + 15, T + i * 24, W - R + 35, T + i * 24 + 12], fill=COLORS[k])
        d.text((W - R + 42, T + i * 24 - 2), LABELS[k], fill=(30, 30, 30), font=f)
    img.save(path)


# --- Le rapport ---------------------------------------------------------------------
def pct(x):
    return ("%+.0f %%" % (x - 100)).replace("+-", "−").replace("-", "−")


# --- Trajets de récolte (#129) ---------------------------------------------------
def gd_const(script, name):
    """Valeur d'une constante ou d'une variable exportée d'un script GDScript."""
    import re
    with open(os.path.join(ROOT, script), encoding="utf-8") as f:
        m = re.search(r"(?:const|var) %s\s*:\s*\w+\s*=\s*([-\d.]+)" % name, f.read())
    return float(m.group(1))


def harvest_per_minute(distance_m, sheet="villageois"):
    """Ressource rapportée par minute par un villageois qui récolte à
    distance_m mètres du bord du Town Center : il remplit sa charge à
    sa cadence, puis fait l'aller-retour à sa vitesse (la même dans toutes les
    directions, #124)."""
    per_hit = float(CLASSES[sheet]["recolte"])
    speed = float(CLASSES[sheet]["vitesse"])
    interval = gd_const("scenes/entities/human.gd", "collect_interval")
    carry = gd_const("scenes/entities/human.gd", "carry_capacity")
    hits = -(-carry // per_hit)
    work = hits * interval
    trip = 2.0 * distance_m / speed
    return carry * 60.0 / (work + trip), work, trip


def trips_section():
    tile = float(ECHELLE["echelle"]["metres_par_tuile"])
    tc_half = gd_const("scenes/entities/town_center.gd", "FOOTPRINT_TILES") * tile / 2.0
    free = gd_const("scenes/game/game.gd", "TC_FREE_RADIUS") * tile
    d = DISTANCES["depart"]
    lines = ["", "## Trajets de récolte (#129)", "",
             "Un villageois récolte %g par coup toutes les %g s, porte %g, marche à %g m/s dans toutes les directions. "
             "Le Town Center fait %g m de côté : ses dépôts sont au bord, à %g m de son centre." % (
                 CLASSES["villageois"]["recolte"], gd_const("scenes/entities/human.gd", "collect_interval"),
                 gd_const("scenes/entities/human.gd", "carry_capacity"), CLASSES["villageois"]["vitesse"],
                 2 * tc_half, tc_half), "",
             "| Distance du bord du Town Center | Remplir sa charge | Aller-retour | Rapporté par minute |",
             "|---|---|---|---|"]
    for dist in [3, 6, 9, 12, 15, 21, 30, 45, 60, 90]:
        rate, work, trip = harvest_per_minute(dist)
        lines.append("| %g m | %.1f s | %.1f s | %.0f |" % (dist, work, trip, rate))
    near_rate = harvest_per_minute(free - tc_half)[0]
    berry_rate = harvest_per_minute(d["baies_max"] - tc_half)[0]
    lines += ["", "Au départ (resources/distances.cfg) : rien ne pousse à moins de %g m du centre du Town Center, "
              "soit %g m de son bord (%.0f par minute pour l'arbre le plus proche) ; les baies sont entre %g et %g m du centre "
              "(%.0f par minute au plus loin) ; les meutes à %g m au moins, le gibier à %g m au moins." % (
                  free, free - tc_half, near_rate, d["baies_min"], d["baies_max"], berry_rate,
                  d["repaire_min"], d["gibier_min"]),
              "", "Sur la grande carte (sprint 15), une ressource à 90 m rapporte quatre fois moins qu'à 15 m : "
              "les camps de récolte (#135) servent à raccourcir ces trajets."]
    return lines


# --- Les premières minutes (#148) ---------------------------------------------------
def opening(cost, start, minutes=12, step=1.0):
    """Les premières minutes d'une partie, joueuse appliquée : le Town Center
    produit sans arrêt quand il le peut ; chaque nouveau villageois va à la
    ressource qui paie le prochain (nourriture ou bois) ; baies au plus loin
    du bosquet, bois au plus près du bois du départ équitable ; une
    maison est posée dès qu'il ne reste qu'une place, bâtie par un
    villageois en travail/construction secondes. Rend, minute par minute :
    villageois, nourriture, bois, secondes où le Town Center attend faute de
    ressources (alors qu'il a de la place)."""
    tile = float(ECHELLE["echelle"]["metres_par_tuile"])
    tc_half = gd_const("scenes/entities/town_center.gd", "FOOTPRINT_TILES") * tile / 2.0
    # le bois du départ équitable (carte.cfg, en tuiles du centre), au plus près
    wood_m = float(CARTE["depart"]["bois_min"]) * tile
    food_rate = harvest_per_minute(DISTANCES["depart"]["baies_max"] - tc_half)[0] / 60.0
    wood_rate = harvest_per_minute(wood_m - tc_half)[0] / 60.0
    duration = float(CLASSES["villageois"]["duree_production"])
    house = BATIMENTS["maison"]
    house_cost = int(house["cout"].get("bois", 0)) if isinstance(house.get("cout"), dict) else 30
    house_time = float(house.get("travail", 60)) / float(CLASSES["villageois"]["construction"])
    stock = {"nourriture": float(start["nourriture"]), "bois": float(start["bois"])}
    workers = {"nourriture": 0, "bois": 3}
    places, pop, building = 10, 3, 0.0
    queue_left, waited, t = 0.0, 0.0, 0.0
    rows = []
    def pay_res():
        return next(iter(cost))
    while t < minutes * 60.0:
        t += step
        for r in workers:
            stock[r] += workers[r] * (food_rate if r == "nourriture" else wood_rate) * step
        if building > 0.0:
            building -= step
            if building <= 0.0:
                places += int(house.get("places", 5))
                workers["bois"] += 1
        if pop >= places - 1 and building <= 0.0 and places < 50 and stock["bois"] >= house_cost:
            stock["bois"] -= house_cost
            building = house_time
            workers["bois"] -= 1
        if queue_left > 0.0:
            queue_left -= step
            if queue_left <= 0.0:
                pop += 1
                # le nouveau va à la ressource qui paie les villageois, un sur
                # deux (l'autre au bois, pour les maisons)
                need = pay_res() if workers[pay_res()] <= workers["bois" if pay_res() != "bois" else "nourriture"] else "bois"
                if pay_res() == "bois":
                    need = "bois"
                workers[need] += 1
        if queue_left <= 0.0:
            if pop < places and all(stock[r] >= v for r, v in cost.items()):
                for r, v in cost.items():
                    stock[r] -= v
                queue_left = duration
            elif pop < places:
                waited += step  # de la place, mais pas de quoi payer
        if abs(t % 60.0) < step / 2.0:
            rows.append((int(t // 60), pop, stock["nourriture"], stock["bois"], waited))
    return rows


def opening_section():
    new_cost = CLASSES["villageois"]["cout_production"]
    new_start = CARTE["reserves"]
    lines = ["", "## Les premières minutes (#148)", "",
             "Une joueuse appliquée : le Town Center produit sans arrêt quand il le peut, chaque nouveau villageois va "
             "à la ressource qui paie le suivant, une maison est posée dès qu'il ne reste qu'une place. "
             "Avant le sprint 17 : villageois à 50 bois, départ à 100 bois et 0 nourriture. "
             "Depuis (#148, décision du PO) : villageois à %s, départ à %s nourriture et %s bois "
             "(`resources/classes.cfg`, `resources/carte.cfg`). Le village mange aussi, au début de chaque mois "
             "(30 min) : rien pendant ces 12 minutes." % (
                 " et ".join("%s %s" % (v, k) for k, v in new_cost.items()), new_start["nourriture"], new_start["bois"]), "",
             "| Minute | Villageois avant | Villageois depuis | Nourriture depuis | Bois depuis | Attente du Town Center avant | depuis |",
             "|---|---|---|---|---|---|---|"]
    old = opening({"bois": 50}, {"nourriture": 0, "bois": 100})
    new = opening(new_cost, new_start)
    for (m, p0, f0, w0, a0), (_, p1, f1, w1, a1) in zip(old, new):
        if m in (1, 2, 3, 4, 5, 6, 8, 10, 12):
            lines.append("| %d | %d | %d | %.0f | %.0f | %.0f s | %.0f s |" % (m, p0, p1, f1, w1, a0, a1))
    def at_start(cost, start):
        n = min(int(start[r] // v) for r, v in cost.items())
        left = {r: start[r] - n * cost.get(r, 0) for r in ("nourriture", "bois")}
        return n, left
    n0, left0 = at_start({"bois": 50}, {"nourriture": 0, "bois": 100})
    n1, left1 = at_start(new_cost, new_start)
    lines += ["", "À la première seconde : avant, %d villageois commandés vident le bois (reste %d bois, %d nourriture "
              "sans usage) ; depuis, %d villageois commandés, et il reste %d bois, de quoi poser %d maisons." % (
                  n0, left0["bois"], left0["nourriture"], n1, left1["bois"], left1["bois"] // 30),
              "", "Pour une joueuse appliquée, le modèle de récolte de cet outil (trajets ci-dessus, sans fatigue ni "
              "détour) est si rapide que les deux règles se rejoignent dès la première minute : c'est la population "
              "(les maisons) qui limite ensuite, pas les ressources. L'effet de #148 porte donc sur le tout début, "
              "et sur une joueuse débutante : la nourriture a un usage dès le départ, le bois reste pour les "
              "bâtiments, et le Town Center ne reste plus bloqué faute de bois. La recette du sprint 17 le vérifie en jeu."]
    return lines


# --- Le pillard (sprint 17) ---------------------------------------------------------
def fighter(class_id, rng):
    """Un combattant tiré comme en jeu : chaque valeur à ±10 % de sa fiche."""
    c = CLASSES[class_id]
    vary = lambda x: float(x) * rng.uniform(0.9, 1.1)
    cad = float(c["cadence"])
    return {"pv": vary(c["pv"]), "atk": vary(c["attaque"]), "def": vary(c["defense"]), "cad": cad,
            "t": rng.uniform(0.0, cad)}


def duel(side_a, side_b, seed, step=0.05):
    """Deux groupes au corps à corps, chacun frappe le premier debout d'en
    face (dégâts = attaque − défense, au moins 1). Rend les survivants de A."""
    rng = random.Random(seed)
    a = [fighter(k, rng) for k in side_a]
    b = [fighter(k, rng) for k in side_b]
    t = 0.0
    while a and b and t < 300.0:
        t += step
        for us, them in ((a, b), (b, a)):
            for u in us:
                u["t"] -= step
                if u["t"] <= 0.0 and them:
                    them[0]["pv"] -= max(1.0, u["atk"] - them[0]["def"])
                    u["t"] += u["cad"]
        a = [u for u in a if u["pv"] > 0.0]
        b = [u for u in b if u["pv"] > 0.0]
    return len(a)


def raider_section(n=400):
    lines = ["", "## Le pillard (sprint 17)", "",
             "Combats simulés %d fois, chaque combattant tiré à ±10 %% de sa fiche (`resources/classes.cfg`), "
             "tous à l'attaque dès le début (sur ordre : un villageois peureux fuirait). Le pillard des vagues "
             "(choix du PO du 17/12) : %s PV, attaque %s, défense %s, un coup toutes les %s s." % (
                 n, CLASSES["pillard"]["pv"], CLASSES["pillard"]["attaque"], CLASSES["pillard"]["defense"],
                 CLASSES["pillard"]["cadence"]), "",
             "| Combat | Le village gagne | Survivants du village (moyenne) |", "|---|---|---|"]
    cases = [("1 villageois contre 1 pillard", ["villageois"], ["pillard"]),
             ("2 villageois contre 1 pillard", ["villageois"] * 2, ["pillard"]),
             ("3 villageois contre 1 pillard", ["villageois"] * 3, ["pillard"]),
             ("3 villageois contre 1 soldat (les vagues d'avant)", ["villageois"] * 3, ["soldat"]),
             ("1 soldat contre 1 pillard", ["soldat"], ["pillard"]),
             ("1 soldat contre 2 pillards", ["soldat"], ["pillard"] * 2),
             ("2 soldats contre 3 pillards", ["soldat"] * 2, ["pillard"] * 3)]
    for label, a, b in cases:
        res = [duel(a, b, seed) for seed in range(n)]
        wins = sum(1 for r in res if r > 0)
        lines.append("| %s | %.0f %% | %.1f |" % (label, 100.0 * wins / n, sum(res) / n))
    return lines


def main():
    os.makedirs(OUT, exist_ok=True)
    results = {}
    lines = ["# Équilibrage : l'évolution des personnages (#67)", "",
             "Fichier produit par `python3 -B tools/balance/simulate.py`, à partir de `resources/vie.cfg` "
             "et `resources/classes.cfg`. Personnage type : espérance de vie %g mois, santé de départ %g %%, "
             "repos près du Town Center, toujours nourri." % (LIFESPAN, FITNESS), "",
             "| Scénario | Mort à (mois) | Attaque | Défense | Intelligence | Construction | Récolte | Santé finale | Temps épuisé (> 80 %) |",
             "|---|---|---|---|---|---|---|---|---|"]
    for sc in SCENARIOS:
        c, rows, tired = simulate(sc)
        results[sc[0]] = (c, rows, tired)
        last = rows[-1]
        lines.append("| %s | %.1f | %s | %s | %s | %s | %s | %.0f %% | %.0f %% |" % (
            sc[1], c.dead_at or c.age, pct(last["attaque"]), pct(last["defense"]), pct(last["intelligence"]),
            pct(last["construction"]), pct(last["recolte"]), c.fitness, tired * 100))
        keys = ["attaque", "defense", "intelligence", "sante", "fatigue"]
        if sc[0] == "soldat_batisseur":
            keys = ["attaque", "construction", "intelligence", "sante", "fatigue"]
        chart(os.path.join(OUT, sc[0] + ".png"), sc[1], rows, keys)
    # Les durées réelles aux trois vitesses
    lines += ["", "## Combien de temps vit un personnage, en temps réel", "",
              "| Vitesse | Un mois | 8 mois | 10 mois | 12 mois |", "|---|---|---|---|---|"]
    for name, scale in SPEEDS.items():
        month = MONTH_MINUTES / scale
        lines.append("| %s | %g min | %.1f h | %.1f h | %.1f h |" % (name, month, 8 * month / 60, 10 * month / 60, 12 * month / 60))
    # Les repères du PO
    def at(sid, month, key):
        rows = results[sid][1]
        best = min(rows, key=lambda r: abs(r["mois"] - month))
        return best[key]
    never = at("villageois_jamais", 9, "attaque")
    some = at("villageois_un_peu", 9, "attaque")
    gifted = at("potentiel_010", 4, "intelligence")
    plain = at("potentiel_0", 4, "intelligence")
    tired = results["villageois_jamais"][2] * 100
    lines += ["", "## Les repères", "",
              "| Repère | Mesure | Verdict |", "|---|---|---|",
              "| L'entraînement compense le vieillissement sans le dépasser largement | à 9 mois, attaque %s sans entraînement, %s avec 5 min par mois | %s |" % (
                  pct(never), pct(some), "✅" if 95 <= some <= 110 else "⚠️ à régler"),
              "| Un personnage très doué devient nettement meilleur en une partie (2 h = 4 mois), sans écraser les autres | intelligence à 4 mois : %s (potentiel 0,10) contre %s (potentiel 0) | %s |" % (
                  pct(gifted), pct(plain), "✅" if 120 <= gifted <= 160 else "⚠️ à régler"),
              "| Un personnage qui travaille normalement n'est jamais épuisé plus de 10 %% du temps | %.0f %% du temps au-dessus de 80 %% de fatigue | %s |" % (
                  tired, "✅" if tired <= 10 else "⚠️ à régler"),
              "", "Les courbes sont dans ce dossier, une image par scénario (100 % = valeur de départ)."]
    lines += trips_section()
    lines += opening_section()
    lines += raider_section()
    with open(os.path.join(OUT, "resultats.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    sys.exit(main())
