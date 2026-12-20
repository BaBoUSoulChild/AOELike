"""Moteur chiptune d'Edge of Empire : une console 8 bits imitée en numpy.

Quatre voix seulement, comme sur les consoles des années 80 :
  - carre1   : la mélodie (onde carrée, rapport cyclique 12,5 / 25 / 50 %)
  - carre2   : l'accompagnement (arpèges d'accords)
  - triangle : la basse (triangle en 16 marches)
  - bruit    : la batterie et les bruitages (registre à décalage 15 bits)

La musique s'écrit en texte (voir partitions.py) :
  - les mélodies en notation ABC simplifiée (une voix, monophonique) ;
  - les accords, un par mesure de 4 temps (« Dm C Dm Am ») ;
  - la batterie en grilles de 16 pas (« k...s...k.k.s... »).

Ce module ne contient que le moteur ; les morceaux sont dans partitions.py
et l'export vers le jeu dans build.py.
"""
from __future__ import annotations

import re
from dataclasses import dataclass, field

import numpy as np

## Fréquence d'échantillonnage des fichiers du jeu : 22 050 Hz suffit pour
## des ondes carrées et allège la version web.
SR = 22050


# --------------------------------------------------------------------------
# Notation
# --------------------------------------------------------------------------
_NOTE = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
_ABC_TOKEN = re.compile(r"([\^_=]*)([A-Ga-gz])([',]*)(\d*)(/\d*)?")


def parse_abc(text: str) -> list[tuple[int | None, float]]:
    """Sous-ensemble d'ABC. « C » = do 4 (midi 60), « c » = do 5, ' et , changent
    d'octave, ^ dièse, _ bémol, z silence. La durée compte en croches :
    « D2 » = noire, « D/ » = double croche. Les barres « | » sont décoratives.
    Une altération ne vaut que pour sa note (pas jusqu'à la fin de la mesure)."""
    notes = []
    for acc, letter, octs, num, frac in _ABC_TOKEN.findall(text.replace("|", " ")):
        dur = float(num) if num else 1.0
        if frac:
            dur /= float(frac[1:]) if len(frac) > 1 else 2.0
        if letter == "z":
            notes.append((None, dur))
            continue
        midi = 60 + _NOTE[letter.upper()] + (12 if letter.islower() else 0)
        midi += 12 * octs.count("'") - 12 * octs.count(",")
        midi += acc.count("^") - acc.count("_")
        notes.append((midi, dur))
    return notes


def parse_chord(name: str) -> list[int]:
    """« Dm », « Bb », « F#m », « G7 », « Ddim » -> notes midi à l'octave 3."""
    m = re.fullmatch(r"([A-G])([b#]?)(m|dim)?(7?)", name)
    if not m:
        raise ValueError(f"accord inconnu : {name}")
    root = 48 + _NOTE[m.group(1)] + {"b": -1, "#": 1, "": 0}[m.group(2)]
    kind = m.group(3) or ""
    third = 4 if kind == "" else 3
    fifth = 6 if kind == "dim" else 7
    tones = [root, root + third, root + fifth]
    if m.group(4):
        tones.append(root + 10)
    return tones


def hz(midi: float) -> float:
    return 440.0 * 2 ** ((midi - 69) / 12)


# --------------------------------------------------------------------------
# Signaux
# --------------------------------------------------------------------------
def _lfsr_table() -> np.ndarray:
    """La séquence du générateur de bruit : un registre de 15 bits rebouclé."""
    reg, out = 1, np.empty(32767, dtype=np.float32)
    for i in range(32767):
        bit = (reg ^ (reg >> 1)) & 1
        reg = (reg >> 1) | (bit << 14)
        out[i] = 1.0 if reg & 1 else -1.0
    return out


LFSR = _lfsr_table()


def envelope(n: int, start: float = 1.0, end: float = 0.0, release: int = 60) -> np.ndarray:
    """Enveloppe linéaire, quantifiée en 16 niveaux comme un registre de volume 4 bits."""
    env = np.linspace(start, end, n, dtype=np.float32)
    env = np.round(env * 15) / 15
    r = min(release, n)
    if r > 0:
        env[-r:] *= np.linspace(1, 0, r)
    return env


def osc_pulse(freq, n: int, duty: float) -> np.ndarray:
    f = np.broadcast_to(np.asarray(freq, dtype=np.float64), (n,))
    phase = np.cumsum(f) / SR % 1.0
    # On retire la composante continue (moyenne 2*duty-1), sinon chaque note « cogne ».
    return (np.where(phase < duty, 1.0, -1.0) - (2 * duty - 1)).astype(np.float32)


def osc_triangle(freq, n: int) -> np.ndarray:
    f = np.broadcast_to(np.asarray(freq, dtype=np.float64), (n,))
    phase = np.cumsum(f) / SR % 1.0
    tri = np.abs(phase * 2 - 1) * 2 - 1
    return (np.round(tri * 7.5) / 7.5).astype(np.float32)  # 16 marches


def osc_noise(rate: float, n: int, offset: int = 0) -> np.ndarray:
    idx = (offset + np.arange(n) * rate / SR).astype(np.int64) % len(LFSR)
    return LFSR[idx]


# --------------------------------------------------------------------------
# Instruments
# --------------------------------------------------------------------------
def inst_lead(midi, secs, duty=0.25, vol=0.5):
    n = max(1, int(secs * SR))
    t = np.arange(n) / SR
    vib = 1 + 0.007 * np.sin(2 * np.pi * 5.5 * t) * (t > 0.15)
    return osc_pulse(hz(midi) * vib, n, duty) * envelope(n, 1.0, 0.6) * vol


def inst_arp(midi, secs, duty=0.125, vol=0.18):
    n = max(1, int(secs * SR))
    return osc_pulse(hz(midi), n, duty) * envelope(n, 1.0, 0.3, 30) * vol


def inst_bass(midi, secs, vol=0.5):
    n = max(1, int(secs * SR))
    return osc_triangle(hz(midi), n) * envelope(n, 1.0, 1.0, 100) * vol


def drum(kind: str) -> np.ndarray:
    if kind == "k":  # grosse caisse : triangle qui plonge + souffle
        n = int(0.16 * SR)
        f = np.linspace(160, 45, n)
        return osc_triangle(f, n) * envelope(n, 1, 0) * 0.8 + osc_noise(4000, n) * envelope(n, 0.4, 0) * 0.15
    if kind == "s":  # caisse claire
        n = int(0.14 * SR)
        return osc_noise(9000, n) * envelope(n, 1, 0) * 0.32
    if kind == "h":  # charleston
        n = int(0.04 * SR)
        return osc_noise(30000, n) * envelope(n, 1, 0) * 0.14
    if kind == "c":  # clap électronique : trois éclats de bruit serrés, puis la traîne
        n = int(0.16 * SR)
        env = np.zeros(n, dtype=np.float32)
        for start in (0.0, 0.011, 0.022):
            i = int(start * SR)
            m = int(0.012 * SR)
            env[i:i + m] = np.maximum(env[i:i + m], np.linspace(1.0, 0.3, m))
        tail = int(0.034 * SR)
        env[tail:] = np.maximum(env[tail:], envelope(n - tail, 0.7, 0, 30))
        return osc_noise(14000, n, 777) * env * 0.3
    if kind == "t":  # tambour grave (tension)
        n = int(0.3 * SR)
        f = np.linspace(110, 70, n)
        return osc_triangle(f, n) * envelope(n, 1, 0) * 0.7
    raise ValueError(f"frappe inconnue : {kind}")


# --------------------------------------------------------------------------
# Sections
# --------------------------------------------------------------------------
@dataclass
class Section:
    """Un morceau que le jeu peut lancer : une boucle (paix, combat…) ou une
    phrase jouée une fois (alerte, victoire), suivie d'une autre section."""
    nom: str
    tempo: float                      # noires par minute
    melodie: str                      # ABC simplifié, durées en croches
    accords: str                      # un accord par mesure de 4 temps
    basse: str = "racine"             # racine | galop | bourdon | aucune
    arpege: bool = True
    ## Grilles de 16 pas, une par mesure (elles tournent). Plusieurs couches
    ## dans une même mesure se séparent par « + » : « k...c...+h.h.h.h. ».
    batterie: list[str] = field(default_factory=list)
    duty: float = 0.25
    volume_melodie: float = 0.5
    boucle: bool = True
    ## Pour une phrase jouée une fois : la section qui la suit (« calme » =
    ## paix ou nuit, selon l'heure ; vide = silence).
    suite: str = ""

    @property
    def croche(self) -> float:
        return 60.0 / self.tempo / 2

    @property
    def mesure(self) -> float:
        return self.croche * 8

    def longueur(self) -> float:
        """Durée d'un passage, arrondie à la mesure entière."""
        mel = sum(d for _, d in parse_abc(self.melodie)) * self.croche
        n_acc = len(self.accords.split())
        mesures = max(int(np.ceil(mel / self.mesure - 1e-9)), n_acc)
        return mesures * self.mesure

    def events(self, passages: int = 1):
        """Les notes de « passages » passages : (temps, voix, note, durée)."""
        mel = parse_abc(self.melodie)
        chords = [parse_chord(c) for c in self.accords.split()]
        longueur = self.longueur()
        evts = []
        for p in range(passages):
            debut = p * longueur
            t = debut
            for midi, d in mel:
                if midi is not None:
                    evts.append((t, "lead", midi, d * self.croche * 0.95))
                t += d * self.croche
            n_mes = int(round(longueur / self.mesure))
            for i in range(n_mes):
                ch = chords[i % len(chords)]
                t0 = debut + i * self.mesure
                dc = self.croche / 2
                if self.arpege:
                    motif = [0, 1, 2, 1]
                    for k in range(16):
                        evts.append((t0 + k * dc, "arp", ch[motif[k % 4]] + 12, dc * 0.9))
                if self.basse == "racine":
                    for k, deg in enumerate([0, 2, 0, 2]):
                        evts.append((t0 + k * 2 * self.croche, "bass", ch[deg] - 12, self.croche * 1.8))
                elif self.basse == "galop":
                    for k, off in enumerate([0, 0, 12, 0, 0, 0, 7, 0]):
                        evts.append((t0 + k * self.croche, "bass", ch[0] - 12 + off, self.croche * 0.85))
                elif self.basse == "bourdon":
                    evts.append((t0, "bass", ch[0] - 12, self.mesure))
                if self.batterie:
                    for grille in self.batterie[i % len(self.batterie)].split("+"):
                        for k, c in enumerate(grille.strip()):
                            if c != ".":
                                evts.append((t0 + k * dc, "drum", c, 0))
        return evts

    def render_events(self, evts, n: int) -> np.ndarray:
        out = np.zeros(n + SR * 2, dtype=np.float32)
        for t, voix, note, d in evts:
            if voix == "lead":
                sig = inst_lead(note, d, self.duty, self.volume_melodie)
            elif voix == "arp":
                sig = inst_arp(note, d)
            elif voix == "bass":
                sig = inst_bass(note, d)
            else:
                sig = drum(note)
            i = int(t * SR)
            out[i:i + len(sig)] += sig
        return out

    def rendre(self) -> np.ndarray:
        """Le signal prêt pour le jeu. Une boucle est rendue deux fois, et l'on
        garde le second passage : les notes qui débordent du premier y
        retombent au début, et la boucle se raccorde sans couture."""
        L = int(round(self.longueur() * SR))
        if self.boucle:
            sig = self.render_events(self.events(2), 2 * L)[L:2 * L]
        else:
            sig = self.render_events(self.events(1), L)[: L + SR // 2]
        return master(sig)


def master(sig: np.ndarray) -> np.ndarray:
    """Filtre de sortie très doux, puis saturation douce pour rester sous 1."""
    sig = np.convolve(sig, np.ones(3) / 3, mode="same")
    return np.tanh(sig * 0.6).astype(np.float32)
