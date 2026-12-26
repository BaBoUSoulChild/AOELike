#!/usr/bin/env python3
"""Équilibrage du marché (#87, sprint 26) : le cours, les impôts et le krach,
simulés sur des centaines de parties.

Il lit les mêmes réglages que le jeu (resources/marchand.cfg, batiments.cfg,
vagues.cfg, classes.cfg, vie.cfg) et reproduit les règles de scripts/trade.gd et
scripts/taxes.gd (classe Market). Le village, lui, est un modèle simplifié :
des villageois qui récoltent, un joueur plus ou moins appliqué qui bâtit une
caserne et entraîne des soldats, et des vagues résolues par un rapport de
forces. Il sert à comparer des règles entre elles, pas à prédire une partie.

Lancer depuis la racine du dépôt (moins d'une minute) :
  python3 -B tools/balance/market.py
Il écrit dans tools/balance/resultats/ : marche.md et marche_*.png
"""

import math
import os
import random
import statistics
from concurrent.futures import ProcessPoolExecutor

from PIL import Image, ImageDraw

import simulate as base

ROOT, OUT = base.ROOT, base.OUT


def cfg(name):
    return base.read_cfg(os.path.join(ROOT, "resources", name + ".cfg"))


SHOP = cfg("marchand")
MARKET = cfg("batiments")["marche"]
WAVES = cfg("vagues")
RES = ["bois", "pierre", "nourriture", "or"]


def ceil5(x):
    return max(5, math.ceil(x / 5.0 - 0.0001) * 5)


class Market:
    """Les règles de Trade. `over` remplace des réglages, pour comparer."""

    def __init__(self, **over):
        self.r = dict(SHOP["cours"], **SHOP.get("krach", {}))
        self.r.update({"hausse": MARKET["hausse"], "baisse": MARKET["baisse"],
                       "prix_bois": MARKET["prix_bois"], "prix_nourriture": MARKET["prix_nourriture"]})
        self.r.update(over)
        self.gap = dict.fromkeys(RES, 0.0)
        self.panic = 0.0
        self.crash = False
        self.crashes = 0

    def rarity(self, res, stock, pop):
        normal = self.r["besoin_" + res] + self.r["besoin_habitant_" + res] * pop
        return max(self.r["rarete_min"], (2.0 * normal / (normal + max(0.0, stock))) ** self.r["elasticite"])

    def index(self, res, stock, pop):
        return self.rarity(res, stock, pop) * (1 + self.gap[res]) * (1 + self.r.get("peur_" + res, 0.0) * self.panic)

    def price(self, res, stocks, pop):
        return ceil5(self.r["prix_" + res] * self.index("or", stocks["or"], pop) / self.index(res, stocks[res], pop))

    def push(self, res, by):
        self.gap[res] = min(self.r["ecart_max"], max(self.r["ecart_min"], self.gap[res] + by))

    def trade(self, res):
        self.push(res, -self.r["vente"])
        self.push("or", self.r["hausse"])

    def shock(self, force):
        self.panic += (1.0 - self.panic) * min(1.0, max(0.0, force))
        self._watch()

    def relief(self):
        self.panic *= self.r.get("soulagement", 1.0)
        self._watch()

    def _watch(self):
        if not self.crash and self.panic >= self.r.get("seuil", 2.0):
            self.crash = True
            self.crashes += 1
        elif self.crash and self.panic < self.r.get("fin", 0.0):
            self.crash = False

    def advance(self, dt, war=False):
        for res in RES:
            self.gap[res] *= 0.5 ** (dt / self.r["baisse"])
        half = self.r.get("accalmie", 90.0) * (self.r.get("guerre", 1.0) if war else 1.0)
        self.panic *= 0.5 ** (dt / half)
        self._watch()


class OldMarket(Market):
    """Le marché du sprint 25 : +15 % du prix de base par achat, un cran de moins toutes les 2 minutes."""

    def __init__(self, **over):
        super().__init__(prix_bois=100, prix_nourriture=80)
        self.level, self.cooling = 0, 0.0

    def price(self, res, stocks, pop):
        return ceil5(self.r["prix_" + res] * (1 + 0.15 * self.level))

    def trade(self, res):
        self.level += 1

    def shock(self, force):
        pass

    def advance(self, dt, war=False):
        self.cooling = self.cooling + dt if self.level else 0.0
        while self.level and self.cooling >= 120.0:
            self.cooling -= 120.0
            self.level -= 1


# --- Une partie de Survie -----------------------------------------------------------
STRENGTH = {"pillard": 1.0, "archer": 1.5, "chevalier": 3.0}
SOLDIER = 2.0
PLAYERS = {"débutante": 0.10, "moyenne": 0.25, "appliquée": 0.7}
STEP = 5.0


def play(make, skill, level, seed, near_gold=True, trace=None, minutes=60):
    """Une partie. Rend les mesures ; trace reçoit (t, panique, prix bois, prix nourriture)."""
    rng = random.Random(seed)
    m = make()
    eff = skill * rng.uniform(0.8, 1.2)
    rate = base.harvest_per_minute(25)[0] / 60.0 * eff
    s = {"bois": 200.0, "nourriture": 200.0, "or": 0.0, "pierre": 0.0}
    vein = (float(NEAR_GOLD) if near_gold else 0.0)
    pop, places, soldiers, barracks = 3, 10, 0, None
    spent = {"bois": 0, "nourriture": 0}
    bought = 0
    wave_cfg = WAVES[level]
    waves = [wave_cfg["premiere"] + i * wave_cfg["intervalle"] for i in range(len(wave_cfg["vagues"]))]
    fight, kills, hit = 0.0, 0, 0.0
    ready, crash_time, lost, first = [], 0.0, 0, None
    train = 0.0
    warned = set()
    t = 0.0
    while t < min(minutes * 60.0, waves[-1] + 300.0):
        t += STEP
        workers = max(0, pop - soldiers)
        if fight > 0:
            workers *= 0.4
        s["bois"] += workers * 0.5 * rate * STEP
        s["nourriture"] += workers * 0.45 * rate * STEP
        dug = min(vein, workers * 0.05 * rate * STEP) if t > 180 else 0.0
        vein -= dug
        s["or"] += dug
        # la vie du village
        if pop < places and pop < 50 and s["nourriture"] >= 50 and rng.random() < 0.25 + eff:
            s["nourriture"] -= 50
            pop += 1
        if pop >= places - 1 and places < 50 and s["bois"] >= 30:
            s["bois"] -= 30
            places += 5
        if t % 1800 < STEP:
            s["nourriture"] = max(0.0, s["nourriture"] - 10 * pop)
        if barracks is None and s["bois"] >= 225 and s["or"] >= 50:
            s["bois"] -= 225
            s["or"] -= 50
            barracks = t
        # l'armée voulue : de quoi battre la prochaine vague, avec une marge
        coming = next((i for i, w in enumerate(waves) if w > t - 60), None)
        want = 0
        if coming is not None:
            want = math.ceil(1.3 * sum(STRENGTH[c] * n for c, n in wave_cfg["vagues"][coming].items()) / SOLDIER)
        train = max(0.0, train - STEP)
        if barracks and soldiers < want and train <= 0 and pop < 50 and s["nourriture"] >= 40 and s["or"] >= 20:
            s["nourriture"] -= 40
            s["or"] -= 20
            soldiers += 1
            pop += 1
            train = 10.0
        # le marché, bâti à la troisième minute : l'or qui manque, pas plus
        goal = 50 if barracks is None else 20 * max(0, want - soldiers)
        if t > 180 and s["or"] < goal:
            offers = [(m.price(r, s, pop) / float(b), r) for r, b in (("bois", 100), ("nourriture", 80))
                      if s[r] - m.price(r, s, pop) >= (0 if r == "bois" else 40)]
            if offers:
                res = min(offers)[1]
                p = m.price(res, s, pop)
                s[res] -= p
                spent[res] += p
                m.trade(res)
                s["or"] += 20
                bought += 20
                first = first or p
        # le reste part en bâtiments
        if s["bois"] > 400:
            s["bois"] -= (s["bois"] - 400) * 0.02
        if s["nourriture"] > 600:
            s["nourriture"] -= (s["nourriture"] - 600) * 0.01
        # les vagues
        for i, w in enumerate(waves):
            if i not in warned and t >= w - WAVES["general"]["annonce"]:
                warned.add(i)
                m.shock(m.r.get("annonce", 0.0))
            if w <= t < w + STEP:
                force = sum(STRENGTH[c] * n for c, n in wave_cfg["vagues"][i].items()) * rng.uniform(0.85, 1.15)
                ready.append(min(1.5, SOLDIER * soldiers / force))
                m.shock(m.r.get("arrivee", 0.0))
                fight = 60.0 if soldiers * SOLDIER >= force else 150.0
                ratio = min(1.0, force / max(0.1, SOLDIER * soldiers))
                kills = min(soldiers, round(soldiers * 0.5 * ratio * rng.random()))
                kills_v = 0 if ratio < 1.0 else rng.randint(1, 3)
                soldiers -= kills
                pop -= kills
                pop = max(3, pop - kills_v)
                lost += kills + kills_v
                for _ in range(kills + kills_v):
                    m.shock(min(m.r.get("mort_max", 0.0), m.r.get("mort", 0.0) / max(1, pop)))
                if ratio >= 1.0 and rng.random() < 0.6:
                    m.shock(m.r.get("batiment", 0.0))
        if fight > 0:
            fight -= STEP
            hit += STEP
            if hit >= 10.0:
                hit = 0.0
                m.shock(m.r.get("coup", 0.0))
            if fight <= 0:
                m.relief()
        m.advance(STEP, fight > 0)
        crash_time += STEP if m.crash else 0.0
        if trace is not None:
            trace.append((t, m.panic, m.price("bois", s, pop), m.price("nourriture", s, pop), m.crash))
    return {"premier": first, "caserne": barracks or t, "or": bought, "cout": (spent["bois"] / 100.0 + spent["nourriture"] / 80.0)
            / max(1.0, bought / 20.0), "pret": statistics.mean(ready), "pires": min(ready), "pertes": lost,
            "krach": crash_time / t, "krachs": m.crashes, "vagues": len(ready)}


# --- Le départ : le petit groupe de rochers proche (carte.cfg) -----------------------
NEAR_GOLD = base.CARTE["depart"]["gisement_rochers"] * base.CARTE["gisements"]["quantite"]

RULES = {}


def _job(a):
    rule, who, level, seed, near = a
    return play(RULES[rule], PLAYERS[who], level, seed, near)


def compare(rules, whos, levels, n, near=True):
    global RULES
    RULES = rules
    keys = [(r, w, l) for r in rules for w in whos for l in levels]
    jobs = [(r, w, l, s, near) for r, w, l in keys for s in range(n)]
    with ProcessPoolExecutor() as pool:
        res = list(pool.map(_job, jobs, chunksize=20))
    return {k: res[i * n:(i + 1) * n] for i, k in enumerate(keys)}


def mean(rows, key):
    return statistics.mean(r[key] for r in rows)


# --- Les courbes -------------------------------------------------------------------
INK, GRID, PAPER = (60, 47, 69), (226, 216, 200), (250, 243, 228)
COLORS = [(140, 95, 92), (67, 115, 86), (217, 98, 90)]
NAMED = {"Or": (214, 150, 30)}


def draw_lines(path, title, series, unit, ymax=None, shade=()):
    """series : [(nom, [(minute, valeur)…])…] ; shade : [(début, fin)…] en minutes."""
    w, h, left, top, bottom = 900, 420, 64, 70, 44
    im = Image.new("RGB", (w, h), PAPER)
    d = ImageDraw.Draw(im)
    small, big = base.font(14), base.font(18)
    xmax = max(p[0] for _, pts in series for p in pts)
    ymax = ymax or max(p[1] for _, pts in series for p in pts) * 1.1
    xy = lambda x, y: (left + x / xmax * (w - left - 20), h - bottom - min(y, ymax) / ymax * (h - top - bottom))
    for a, b in shade:
        d.rectangle([xy(a, ymax), xy(b, 0)], fill=(246, 214, 200))
    for k in range(6):
        y = ymax * k / 5
        d.line([xy(0, y), xy(xmax, y)], fill=GRID)
        d.text((8, xy(0, y)[1] - 9), "%g%s" % (round(y), unit), fill=INK, font=small)
    for m in range(0, int(xmax) + 1, 5):
        d.text((xy(m, 0)[0] - 8, h - bottom + 8), "%d" % m, fill=INK, font=small)
    d.text((w - 160, h - 20), "minutes de jeu", fill=INK, font=small)
    d.text((left, 10), title, fill=INK, font=big)
    x = left
    for (name, pts), color in zip(series, COLORS):
        color = NAMED.get(name, color)
        d.line([xy(*p) for p in pts], fill=color, width=3)
        d.rectangle([x, 44, x + 14, 52], fill=color)
        d.text((x + 20, 38), name, fill=INK, font=small)
        x += 50 + d.textlength(name, font=small)
    im.save(path)


def spans(trace):
    out, start = [], None
    for row in trace:
        if row[4] and start is None:
            start = row[0] / 60.0
        if not row[4] and start is not None:
            out.append((start, row[0] / 60.0))
            start = None
    return out + ([(start, trace[-1][0] / 60.0)] if start is not None else [])


# --- Le rapport ----------------------------------------------------------------------
LEVELS = ["facile", "normale", "difficile"]
QUIET = dict.fromkeys(["peur_" + r for r in RES], 0.0)
REPORT_RULES = {
    "sprint 25": OldMarket,
    "sprint 26, première version": lambda: Market(prix_bois=100, prix_nourriture=80, ecart_max=2.0, **QUIET),
    "sprint 26, prix corrigés, sans krach": lambda: Market(**QUIET),
    "sprint 26, prix corrigés et krach": Market,
}


def fr(x, n=0):
    return ("%.*f" % (n, x)).replace(".", ",")


def main(n=300):
    L = ["# Équilibrage du marché (#87, sprint 26)", "",
         "Fichier produit par `python3 -B tools/balance/market.py`, à partir de `resources/marchand.cfg`, `batiments.cfg` et "
         "`vagues.cfg`. Survie, %d parties par case, les mêmes tirages pour toutes les règles. Le village est un modèle "
         "simplifié : ces chiffres comparent des règles, ils ne prédisent pas une partie." % n, ""]
    worst = compare(REPORT_RULES, PLAYERS, LEVELS, n, False)
    usual = compare(REPORT_RULES, PLAYERS, LEVELS, n, True)

    L += ["## Le premier lot d'or et la caserne", "",
          "Sans le petit gisement du départ, le cas le plus dur : tout l'or vient du marché. La première vague arrive à 10:00.", "",
          "| Règle | Joueur | Premier lot | Caserne payée à |", "|---|---|---|---|"]
    clock = lambda s: "%d:%02d" % (s // 60, s % 60)
    for r in REPORT_RULES:
        for w in PLAYERS:
            rows = worst[(r, w, "normale")]
            L.append("| %s | %s | %s | %s |" % (r, w, fr(mean([x for x in rows if x["premier"]], "premier")), clock(mean(rows, "caserne"))))

    L += ["", "## Le prix moyen d'un lot sur toute la partie", "",
          "1 : le premier lot du sprint 25 (100 bois ou 80 nourriture). Entre parenthèses, l'armée face aux vagues : 1, juste assez forte.", "",
          "| Règle | Joueur | " + " | ".join(l.capitalize() for l in LEVELS) + " |", "|---|---|---|---|---|"]
    for r in REPORT_RULES:
        for w in PLAYERS:
            L.append("| %s | %s | " % (r, w) + " | ".join("%s (%s)" % (
                fr(mean(usual[(r, w, l)], "cout"), 2), fr(mean(usual[(r, w, l)], "pret"), 2)) for l in LEVELS) + " |")

    last = "sprint 26, prix corrigés et krach"
    L += ["", "## Le krach", "", "| Joueur | Difficulté | Parties sans krach | Krachs par partie | Part du temps en krach |", "|---|---|---|---|---|"]
    for w in PLAYERS:
        for l in LEVELS:
            rows = usual[(last, w, l)]
            L.append("| %s | %s | %d %% | %s | %s %% |" % (w, l, round(100 * sum(x["krachs"] == 0 for x in rows) / n),
                                                          fr(mean(rows, "krachs"), 1), fr(100 * mean(rows, "krach"))))

    # une attaque qui tourne mal, seule, dans un village au cours normal
    m, calm, t = Market(), dict(bois=500, pierre=260, nourriture=500, **{"or": 260}), 0.0
    pop, idx, back, deep = 20, {r: [] for r in RES}, None, 0.0
    news = {60: ["annonce"], 120: ["arrivee"], 130: ["coup"], 140: ["coup", "mort"], 150: ["coup"], 160: ["mort"], 170: ["coup", "batiment"],
            180: ["mort"], 190: ["mort", "batiment"]}
    while t < 900:
        for key in news.get(int(t), []):
            m.shock(min(m.r["mort_max"], m.r["mort"] / pop) if key == "mort" else m.r[key])
        if t == 240:
            m.relief()
        deep = max(deep, m.panic)
        for r in RES:
            idx[r].append((t / 60.0, 100.0 * m.index(r, calm[r], pop), m.crash))
        if t > 240 and back is None and m.index("bois", 500, pop) > 0.95:
            back = t
        m.advance(10, 120 <= t < 240)
        t += 10
    crash = [p[0] for p in idx["bois"] if p[2]]
    draw_lines(os.path.join(OUT, "marche_krach.png"), "Une attaque qui tourne mal : quatre morts, deux bâtiments perdus",
               [(name, [p[:2] for p in idx[r]]) for name, r in (("Bois et pierre", "bois"), ("Nourriture", "nourriture"), ("Or", "or"))], " %", 200, [(crash[0], crash[-1])] if crash else [])
    L += ["", "Une attaque qui tourne mal, village de 20 habitants, quatre morts et deux bâtiments perdus "
          "([courbe](marche_krach.png), le krach en rose) : la peur monte à %s, le bois tombe à %s %% et l'or grimpe à %s %%. Le krach dure "
          "%s minutes, et le bois retrouve 95 %% de son cours %s minutes après la fin du combat." % (
              fr(deep, 2), fr(min(p[1] for p in idx["bois"])), fr(max(p[1] for p in idx["or"])),
              fr(crash[-1] - crash[0], 1) if crash else "0", fr((back - 240) / 60.0, 1)),
          "", "Au pire (peur à 1), un lot d'or coûte %s fois plus de bois, mais seulement %s fois plus de nourriture : un village attaqué "
          "garde toujours de quoi payer ses soldats." % (fr((1 + m.r["peur_or"]) / (1 + m.r["peur_bois"]), 1),
                                                       fr((1 + m.r["peur_or"]) / (1 + m.r["peur_nourriture"]), 1))]

    trace = []
    play(Market, PLAYERS["débutante"], "difficile", 7, True, trace)
    draw_lines(os.path.join(OUT, "marche_partie.png"), "Une partie difficile d'une débutante : le prix de 20 or",
               [("en bois", [(r[0] / 60, r[2]) for r in trace]), ("en nourriture", [(r[0] / 60, r[3]) for r in trace]),
                ("peur (sur 100)", [(r[0] / 60, 100 * r[1]) for r in trace])], "", 300, spans(trace))
    L += ["", "[Une partie difficile](marche_partie.png) d'une débutante, du début à la fin."]

    # les impôts : ce qu'ils rapportent, ce qu'ils coûtent
    mood = cfg("vie")["humeur"]
    tax = SHOP["impots"]
    gold = mean([x for l in LEVELS for x in usual[(last, "moyenne", l)]], "or")
    L += ["", "## Les impôts", "",
          "Pièces perçues sur les lots d'or d'une partie moyenne (%s or achetés), et humeur d'un habitant : reposé et nourri, puis avec un souci "
          "(la faim ou l'épuisement), puis les deux. Mécontent sous 35, il peut faire grève." % fr(gold), "",
          "| Taux | Pièces | Sans souci | Un souci | Deux soucis |", "|---|---|---|---|---|"]
    for rate in range(0, int(tax["max"]) + 1, int(tax["pas"])):
        d = rate - tax["normal"]
        e = mood["impots_lourds"] * d / (tax["max"] - tax["normal"]) if d > 0 else -mood["impots_legers"] * d / tax["normal"]
        cells = [70 + e + k for k in (0, mood["faim"], mood["faim"] + mood["epuisement"])]
        L.append("| %d %% | %s | " % (rate, fr(gold / tax["or_par_piece"] * rate / 100.0, 1)) + " | ".join(
            fr(c) + (" (mécontent)" if c < 35 else "") for c in cells) + " |")

    L += ["", "## Peut-on s'enrichir sans rien produire ?", "",
          "Ni le marché ni le marchand n'acceptent d'or : l'or acheté n'en rapporte jamais d'autre. La seule boucle passe par les "
          "pièces et la pierre, chez le marchand, et chaque affaire ne s'y fait qu'une fois par passage : acheter de la pierre pendant un "
          "krach pour la revendre au passage suivant est un bon coup, pas une fortune."]
    with open(os.path.join(OUT, "marche.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(L) + "\n")


if __name__ == "__main__":
    main()
