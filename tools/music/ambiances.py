"""Les sons de la nature (#59) : boucles et petits cris, en 8 bits.

Mêmes voix que la musique (chiptune.py) : le bruit pour le vent et la pluie,
le carré et le triangle pour les bêtes. Les boucles se raccordent sans
« clic » : la fin est fondue dans le début.
"""
from __future__ import annotations

import numpy as np

from chiptune import SR, envelope, osc_noise, osc_pulse, osc_triangle


def _n(secs: float) -> int:
    return int(secs * SR)


def _smooth(sig: np.ndarray, width: int) -> np.ndarray:
    """Un filtre passe-bas simple : la moyenne sur « width » échantillons."""
    return np.convolve(sig, np.ones(width) / width, mode="same").astype(np.float32)


def _loop(sig: np.ndarray, fade: float) -> np.ndarray:
    """Fond la fin du son dans son début : la boucle ne s'entend pas. Le son
    rendu est plus court de « fade » secondes."""
    m = _n(fade)
    out = sig[:-m].copy()
    ramp = np.linspace(0.0, 1.0, m, dtype=np.float32)
    # à puissance constante : les deux souffles ne se ressemblent pas
    out[:m] = out[:m] * np.sqrt(ramp) + sig[-m:] * np.sqrt(1.0 - ramp)
    return out


def _add(sig: np.ndarray, at: float, note: np.ndarray) -> None:
    i = _n(at)
    m = min(len(note), len(sig) - i)
    if m > 0:
        sig[i:i + m] += note[:m]


# --------------------------------------------------------------------------
# Les boucles
# --------------------------------------------------------------------------
def vent() -> np.ndarray:
    """Le vent : un souffle grave qui enfle et retombe, et un sifflement
    léger au plus fort des rafales."""
    length, fade = 12.0, 1.5
    n = _n(length + fade)
    t = np.arange(n) / SR
    # les rafales reviennent un nombre entier de fois par boucle
    gust = 0.55 + 0.3 * np.sin(2 * np.pi * t / length * 2) + 0.15 * np.sin(2 * np.pi * t / length * 5 + 1.0)
    low = _smooth(osc_noise(5000, n, 311), 24)
    high = _smooth(osc_noise(14000, n, 4021), 5)
    return _loop((low * 1.5 * gust + high * 0.22 * gust ** 3).astype(np.float32), fade)


def pluie() -> np.ndarray:
    """La pluie : un rideau de bruit fin et régulier, et des gouttes plus
    grosses qui tombent au hasard."""
    length, fade = 8.0, 1.0
    n = _n(length + fade)
    sig = _smooth(osc_noise(20000, n, 97), 3) * 0.3 + _smooth(osc_noise(9000, n, 1501), 8) * 0.25
    rng = np.random.default_rng(59)
    for _ in range(170):
        m = _n(rng.uniform(0.008, 0.02))
        f = rng.uniform(900, 2600)
        drop = osc_triangle(np.linspace(f, f * 0.6, m), m) * envelope(m, 1, 0, 20) * rng.uniform(0.05, 0.22)
        _add(sig, rng.uniform(0.0, length + fade - 0.03), drop)
    return _loop(sig.astype(np.float32), fade)


def grillons() -> np.ndarray:
    """La nuit : deux grillons qui se répondent, « cri-cri-cri », et un
    troisième au loin. Les silences comptent autant que les cris."""
    length = 9.0
    sig = np.zeros(_n(length), dtype=np.float32)

    def chirp(at: float, freq: float, vol: float, pulses: int) -> None:
        for i in range(pulses):
            m = _n(0.026)
            _add(sig, at + i * 0.045, osc_pulse(freq, m, 0.5) * envelope(m, 1, 0.2, 150) * vol)

    rng = np.random.default_rng(12)
    for period, start, freq, vol, pulses in ((0.75, 0.10, 4100.0, 0.20, 3), (1.125, 0.55, 3650.0, 0.13, 4),
                                             (1.5, 0.95, 4500.0, 0.06, 3)):
        for k in range(int(length / period)):
            if rng.random() < 0.85:
                chirp(start + k * period, freq * rng.uniform(0.99, 1.01), vol, pulses)
    return sig


# --------------------------------------------------------------------------
# Les petits cris, joués de temps en temps
# --------------------------------------------------------------------------
def _sweep(freqs: list[float], secs: float, vol: float) -> np.ndarray:
    """Une note qui glisse d'une hauteur à l'autre, au triangle, avec un
    peu de carré pour le grain."""
    n = _n(secs)
    f = np.interp(np.linspace(0, len(freqs) - 1, n), np.arange(len(freqs)), freqs)
    env = np.round(np.sin(np.linspace(0, np.pi, n)) ** 0.6 * 15) / 15
    return ((osc_triangle(f, n) * 0.85 + osc_pulse(f, n, 0.5) * 0.12) * env * vol).astype(np.float32)


def _phrase(length: float, notes: list[tuple[float, list[float], float, float]]) -> np.ndarray:
    sig = np.zeros(_n(length), dtype=np.float32)
    for at, freqs, secs, vol in notes:
        _add(sig, at, _sweep(freqs, secs, vol))
    return sig


def oiseau_mesange() -> np.ndarray:
    """La mésange : deux notes, haute puis basse, trois fois."""
    notes = []
    for i in range(3):
        notes.append((i * 0.34, [3500, 3650, 3550], 0.12, 0.5))
        notes.append((i * 0.34 + 0.15, [2700, 2650], 0.14, 0.42))
    return _phrase(1.1, notes)


def oiseau_merle() -> np.ndarray:
    """Le merle : une phrase flûtée, lente, qui finit en trille."""
    notes = [(0.0, [1900, 2100, 2050], 0.22, 0.5), (0.26, [2500, 2350], 0.16, 0.45),
             (0.46, [2050, 2450, 2200], 0.26, 0.5)]
    notes += [(0.78 + i * 0.06, [3000 + 250 * (i % 2)] * 2, 0.05, 0.28 - i * 0.03) for i in range(6)]
    return _phrase(1.25, notes)


def oiseau_moineau() -> np.ndarray:
    """Le moineau : des « tchip » courts, sans ordre."""
    return _phrase(1.0, [(at, [3000 + d, 4300 + d, 3200 + d], 0.07, 0.42)
                         for at, d in ((0.0, 0), (0.13, 250), (0.42, -200), (0.55, 100), (0.8, 300))])


def oiseau_coucou() -> np.ndarray:
    """Le coucou, au loin : une tierce qui descend, deux fois."""
    notes = []
    for i in range(2):
        notes += [(i * 0.95, [784, 790], 0.2, 0.5), (i * 0.95 + 0.32, [622, 618], 0.3, 0.5)]
    return _phrase(1.7, notes)


def hibou() -> np.ndarray:
    """La nuit, le hibou : « hou… hou-hou »."""
    return _phrase(2.0, [(0.0, [370, 400, 380], 0.38, 0.6), (0.75, [390, 400], 0.16, 0.45),
                         (1.0, [400, 405, 350], 0.6, 0.6)])


BOUCLES = {"vent": vent, "pluie": pluie, "grillons": grillons}
CRIS = {"mesange": oiseau_mesange, "merle": oiseau_merle, "moineau": oiseau_moineau,
        "coucou": oiseau_coucou, "hibou": hibou}
