"""Les morceaux et les bruitages d'Edge of Empire.

C'est ici qu'on compose. Une mélodie s'écrit en ABC simplifié :
  - « C » = do du milieu, « c » = l'octave au-dessus ; ' et , montent ou
    descendent encore d'une octave ;
  - ^ dièse, _ bémol, z silence ;
  - le chiffre est la durée en croches : D2 = noire, D4 = blanche, D/ = double croche ;
  - les barres « | » ne servent qu'à la lecture.
Les accords se donnent un par mesure de 4 temps : « Dm C Dm Am ».
La batterie : 16 pas par mesure, k grosse caisse, s caisse claire,
h charleston, c clap électronique, t tambour grave, « . » rien ; plusieurs
couches dans la même mesure se séparent par « + ».

Après une modification : python3 -B tools/music/build.py
"""
from __future__ import annotations

import numpy as np

from chiptune import (SR, Section, envelope, hz, osc_noise, osc_pulse,
                      osc_triangle)

# Le thème du village. Ré dorien : le si naturel de la mesure 6 (accord de
# sol majeur) donne la couleur médiévale.
THEME = ("D2 A2 G F E D | C2 D E F2 E2 | D2 A2 B c d B | A4 z4 |"
         "d2 c B A2 G F | G2 A B c2 B A | G F E D C2 E2 | D6 z2")
THEME_ACCORDS = "Dm C Dm Am Dm G C Dm"

SECTIONS: dict[str, Section] = {
    # L'écran titre (demande du PO du 20/12) : le thème en suspens, sans la
    # basse ni la batterie ; restent la mélodie et les arpèges.
    "titre": Section(
        "titre", tempo=96, duty=0.25, basse="aucune",
        melodie=THEME, accords=THEME_ACCORDS,
    ),
    # Le village au travail : le même thème, avec la basse, la grosse caisse,
    # le charleston en croches et le clap électronique sur les temps 2 et 4
    # (demande du PO du 20/12).
    "paix": Section(
        "paix", tempo=96, duty=0.25,
        melodie=THEME, accords=THEME_ACCORDS,
        batterie=["k...c...k...c...+h.h.h.h.h.h.h.h.",
                  "k...c...k.k.c...+h.h.h.h.h.h.hhh."],
    ),
    # La nuit : plus lent, sans batterie, une berceuse dans la même gamme.
    "nuit": Section(
        "nuit", tempo=76, duty=0.5, volume_melodie=0.38, basse="bourdon",
        melodie="A4 G2 F2 | E4 D4 | F2 G2 A2 c2 | B8 |"
                "A4 G2 F2 | E2 F2 G4 | F2 E2 D2 C2 | D8",
        accords="Dm Am F G Dm C C Dm",
    ),
    # Une vague est annoncée : la sirène d'une mesure, coupe la musique net.
    "alerte": Section(
        "alerte", tempo=150, duty=0.5, arpege=False, basse="bourdon", boucle=False,
        melodie="a/ ^g/ a/ ^g/ a/ ^g/ a/ ^g/ a/ ^g/ a/ ^g/ a/ ^g/ a/ ^g/",
        accords="A",
        batterie=["k.k.k.k.k.k.k.k."],
        suite="tension",
    ),
    # L'attente de la vague : ré phrygien (mi bémol), tambour grave.
    "tension": Section(
        "tension", tempo=120, duty=0.125, volume_melodie=0.4, basse="galop",
        melodie="D2 z2 D2 z2 | _E2 z2 D2 z2 | D2 z2 D2 F2 | _E4 z4",
        accords="Dm Dm Dm Eb",
        arpege=False,
        batterie=["t.......t.......", "t.......t...t..."],
    ),
    # Le séisme (demande du PO du 20/12 : « une musique qui montre l'alerte
    # de la situation ») : ré phrygien et le triton (sol dièse), le tambour
    # grave qui roule, les arpèges qui s'affolent. Il prend la suite de la
    # sirène et de la tension des signes, au moment du choc.
    "seisme": Section(
        "seisme", tempo=132, duty=0.125, basse="galop",
        melodie="D2 z D _E2 z D | D2 z D ^G2 A2 | d2 z d _e2 z d | ^c4 d2 z2",
        accords="Dm Eb Dm A",
        batterie=["t.t.t...t.t.t.s.", "t.t.t...t.ttsss."],
    ),
    # Le combat. Ré mineur harmonique : si bémol, puis le do dièse de l'accord de la.
    "combat": Section(
        "combat", tempo=150, duty=0.125, basse="galop",
        melodie="d2 d c d2 A2 | _B2 _B A _B2 F2 | G2 A _B c2 _B A | A2 ^c2 e2 ^c2",
        accords="Dm Bb C A",
        batterie=["k...s...k.k.s...", "k...s...k.k.s.ss"],
    ),
    # Fanfare de victoire, ré majeur, une seule fois, puis le calme revient.
    "victoire": Section(
        "victoire", tempo=150, duty=0.5, boucle=False, basse="bourdon",
        melodie="D ^F A d2 A d2 | ^f8",
        accords="D D",
        batterie=["k...k...k.k.k.k.", "k..............."],
        suite="calme",
    ),
    # Une quête du mode Histoire est réussie (demandes du PO du 23/12) : un
    # début vif et médiéval, en croches et doubles croches, comme une danse
    # au tambourin (ré mixolydien, le do naturel) ; puis le calme, qui tranche
    # avec la musique de fond : la note la plus aiguë, tenue. Mélodie
    # originale, dans l'esprit des fins de combat des jeux au tour par tour.
    "quete": Section(
        "quete", tempo=126, duty=0.5, volume_melodie=0.42, boucle=False, basse="bourdon", arpege=False,
        melodie="A d/ e/ ^f d g/ ^f/ e c d | e2 a6",
        accords="D D",
        batterie=["t...t.t.t...t.t.", "t..............."],
        suite="calme",
    ),
    # La première ruine du peuple ancien (demande du PO du 23/12) : l'étonnement
    # et les questions, sans menace. Fa lydien (le si naturel qui ne retombe
    # pas), des phrases qui montent et s'arrêtent en l'air, beaucoup de
    # silence, une basse tenue, pas de batterie.
    "mystere": Section(
        "mystere", tempo=80, duty=0.5, volume_melodie=0.34, basse="bourdon",
        melodie="F2 c2 B4 | A2 G2 d4 | z2 A2 B2 e2 | d6 z2 |"
                "F2 c2 B4 | e2 d2 B2 G2 | A2 B2 c2 e2 | b4 z4",
        accords="F G Em G F Em F G",
    ),
    # La défaite : une phrase qui descend, puis le silence.
    "defaite": Section(
        "defaite", tempo=70, duty=0.5, boucle=False, basse="bourdon", arpege=False,
        melodie="A2 G2 F2 E2 | ^C4 D4 | z8",
        accords="Gm A Dm",
    ),
}


# --------------------------------------------------------------------------
# Bruitages, faits avec les mêmes quatre voix que la musique
# --------------------------------------------------------------------------
def _n(secs: float) -> int:
    return int(secs * SR)


def hache() -> np.ndarray:
    """Coup sourd et éclat de bois."""
    n = _n(0.11)
    thump = osc_triangle(np.linspace(220, 70, n), n) * envelope(n, 1, 0) * 0.6
    crack = osc_noise(12000, n) * envelope(n, 1, 0) * 0.35
    return thump + crack


def pioche() -> np.ndarray:
    """Le fer sur la pierre : plus aigu et plus sec que la hache."""
    n = _n(0.09)
    tink = osc_pulse(np.linspace(1900, 1500, n), n, 0.25) * envelope(n, 1, 0) * 0.22
    return tink + osc_noise(20000, n) * envelope(n, 1, 0) * 0.3


def marteau() -> np.ndarray:
    """Le tac du chantier."""
    n = _n(0.06)
    return osc_pulse(1250, n, 0.5) * envelope(n, 1, 0) * 0.28 + osc_noise(20000, n) * envelope(n, 0.6, 0) * 0.2


def piece() -> np.ndarray:
    """Le « ding » de console : quelqu'un vient au monde au village."""
    a, b = _n(0.07), _n(0.28)
    return np.concatenate([osc_pulse(hz(83), a, 0.5) * 0.25,
                           osc_pulse(hz(88), b, 0.5) * envelope(b, 1, 0) * 0.25])


def decouverte() -> np.ndarray:
    """Une découverte à la bibliothèque (#85) : un arpège qui monte, do mi sol do."""
    notes = [hz(72), hz(76), hz(79)]
    parts = []
    for f in notes:
        n = _n(0.09)
        parts.append(osc_pulse(f, n, 0.25) * envelope(n, 1, 0.4) * 0.22)
    n = _n(0.45)
    parts.append((osc_pulse(hz(84), n, 0.25) * 0.2 + osc_triangle(hz(60), n) * 0.25) * envelope(n, 1, 0))
    return np.concatenate(parts).astype(np.float32)


def enclume() -> np.ndarray:
    """La forge (#86) : deux coups de marteau sur l'enclume, qui tintent."""
    parts = []
    for k in range(2):
        n = _n(0.22)
        ring = (osc_pulse(1760, n, 0.125) * 0.16 + osc_triangle(2640, n) * 0.12) * envelope(n, 1, 0)
        parts.append(ring + osc_noise(16000, n) * envelope(n, 0.15, 0) * 0.25)
    parts.append(np.zeros(_n(0.05), np.float32))
    return np.concatenate(parts).astype(np.float32)


def epee() -> np.ndarray:
    """Le choc de l'acier."""
    n = _n(0.18)
    ring = osc_pulse(np.linspace(2400, 1700, n), n, 0.125) * envelope(n, 1, 0) * 0.22
    return ring + osc_noise(20000, n) * envelope(n, 1, 0) * 0.3


def arc() -> np.ndarray:
    """La corde d'un arc qui claque, puis le souffle de la flèche (#248)."""
    n = _n(0.26)
    twang = osc_triangle(np.linspace(330, 185, n), n) * envelope(n, 0.45, 0) * 0.42
    snap = osc_pulse(np.linspace(900, 420, n), n, 0.25) * envelope(n, 0.12, 0) * 0.16
    rush = osc_noise(9000, n) * envelope(n, 1, 0) * 0.1
    return (twang + snap + rush).astype(np.float32)


def fleche() -> np.ndarray:
    """La flèche qui se plante : un « toc » mat et bref."""
    n = _n(0.09)
    return (osc_triangle(np.linspace(420, 150, n), n) * envelope(n, 0.8, 0) * 0.5
            + osc_noise(14000, n) * envelope(n, 0.3, 0) * 0.22).astype(np.float32)


def coup() -> np.ndarray:
    """Un coup qui porte : sourd, sans métal (bêtes, bâtiments)."""
    n = _n(0.12)
    return osc_triangle(np.linspace(140, 50, n), n) * envelope(n, 1, 0) * 0.7 + osc_noise(3000, n) * envelope(n, 0.5, 0) * 0.25


def foudre() -> np.ndarray:
    """Craquement puis grondement."""
    n = _n(1.6)
    crack = osc_noise(20000, n) * envelope(n, 1, 0) ** 6 * 0.6
    rumble = osc_noise(1000, n, 999) * envelope(n, 0.9, 0) * 0.45
    return crack + rumble


def ecroulement() -> np.ndarray:
    """Un bâtiment s'effondre : grondement qui descend."""
    n = _n(1.2)
    rumble = osc_noise(np.linspace(2500, 400, n).mean(), n, 4321) * envelope(n, 1, 0) * 0.5
    fall = osc_triangle(np.linspace(90, 35, n), n) * envelope(n, 1, 0) * 0.5
    return rumble + fall


def _secousses(n: int, seed: int) -> np.ndarray:
    """Le sol qui tremble : un volume qui bat irrégulièrement, de 4 à 11 fois
    par seconde, comme des secousses."""
    rng = np.random.default_rng(seed)
    t = np.arange(n) / SR
    wob = np.zeros(n)
    for f in (4.3, 6.1, 8.7, 11.2):
        wob += np.sin(2 * np.pi * f * t + rng.uniform(0, 6.28))
    return (0.55 + 0.45 * np.clip(wob / 2.2, -1, 1)).astype(np.float32)


def grondement() -> np.ndarray:
    """Le séisme (demande du PO du 20/12) : un grondement grave qui monte,
    secoue le sol quatre secondes, puis s'éteint. Plus ou moins fort selon la
    magnitude, sourd pour les signes et les répliques (le jeu règle le volume)."""
    n = _n(4.5)
    t = np.arange(n) / SR
    env = np.minimum(1.0, t / 0.4) * np.clip((4.5 - t) / 1.8, 0, 1)
    env = np.round(env * 15) / 15
    roar = osc_noise(420, n, 77) * 0.55 + osc_noise(900, n, 4242) * 0.25
    sub = osc_triangle(42 + 6 * np.sin(2 * np.pi * 0.7 * t), n) * 0.6
    return (roar + sub) * env * _secousses(n, 3)


def fracas() -> np.ndarray:
    """La faille avale ce qui est sur son chemin : un craquement, puis les
    pierres et les poutres qui roulent dans le trou."""
    n = _n(1.8)
    rng = np.random.default_rng(11)
    crack = osc_noise(20000, n) * envelope(n, 1, 0) ** 5 * 0.6
    fall = osc_triangle(np.linspace(110, 30, n), n) * envelope(n, 1, 0) * 0.5
    rubble = np.zeros(n, dtype=np.float32)
    for _ in range(26):
        at = int(rng.uniform(0.05, 1.5) * SR)
        m = _n(rng.uniform(0.03, 0.09))
        m = min(m, n - at)
        rubble[at:at + m] += osc_noise(rng.choice([3000, 6000, 12000]), m, int(rng.integers(0, 9999))) \
            * envelope(m, 1, 0) * rng.uniform(0.15, 0.4) * (1 - at / n)
    return crack + fall + rubble


def tourbillon() -> np.ndarray:
    """La tornade : le vent qui hurle en tournant, un sifflement qui monte et
    descend, et le grondement sourd de ce qu'elle arrache. Quatre secondes qui
    bouclent sans couture (le jeu le rejoue tant qu'elle est là)."""
    loop = 4.0
    n, fade = _n(loop), _n(0.5)
    m = n + fade
    t = np.arange(m) / SR
    # des modulations qui reviennent pile au bout de la boucle
    swirl = 0.5 + 0.5 * np.sin(2 * np.pi * 3 / loop * t)
    gust = 0.6 + 0.4 * np.sin(2 * np.pi * 1 / loop * t + 0.8)
    roar = (osc_noise(900, m, 31) * 0.45 + osc_noise(2600, m, 517) * 0.25) * (0.7 + 0.3 * swirl)
    whistle = osc_pulse(620 + 260 * swirl + 90 * np.sin(2 * np.pi * 7 / loop * t), m, 0.125) * 0.07 * gust
    sub = osc_triangle(48 + 8 * swirl, m) * 0.35
    sig = (roar + whistle + sub) * gust
    # la fin se fond dans le début : la boucle ne claque pas
    x = np.linspace(0.0, 1.0, fade)
    out = sig[:n].copy()
    out[:fade] = sig[n:] * (1 - x) + sig[:fade] * x
    return out.astype(np.float32)


def meteorite() -> np.ndarray:
    """La pluie de météorites (#77) : le sifflement d'une météorite qui tombe
    (0,7 s, du plus aigu au plus grave), puis l'impact : un choc sourd, un
    éclat, et les mottes de terre qui retombent."""
    fall, boom = _n(0.7), _n(1.3)
    t = np.arange(fall) / SR
    whistle = osc_pulse(np.linspace(1800, 420, fall), fall, 0.25) * (0.05 + 0.12 * t / 0.7)
    hiss = osc_noise(6000, fall, 91) * (0.03 + 0.15 * t / 0.7)
    head = whistle + hiss
    rng = np.random.default_rng(23)
    thump = osc_triangle(np.linspace(120, 28, boom), boom) * envelope(boom, 1, 0) ** 1.5 * 0.9
    crack = osc_noise(16000, boom, 7) * envelope(boom, 1, 0) ** 6 * 0.6
    rumble = osc_noise(700, boom, 333) * envelope(boom, 0.8, 0) * 0.4
    clods = np.zeros(boom, dtype=np.float32)
    for _ in range(14):
        at = int(rng.uniform(0.25, 1.1) * SR)
        m = min(_n(rng.uniform(0.02, 0.05)), boom - at)
        clods[at:at + m] += osc_noise(4000, m, int(rng.integers(0, 9999))) * envelope(m, 1, 0) * rng.uniform(0.1, 0.25)
    return np.concatenate([head, thump + crack + rumble + clods]).astype(np.float32)


def vague() -> np.ndarray:
    """Le tsunami (#76) : le grondement de l'eau qui monte, la vague qui
    s'abat dans un fracas d'écume, puis le ressac qui s'éloigne en raclant
    les galets."""
    n = _n(5.0)
    t = np.arange(n) / SR
    # l'eau qui monte, puis s'abat (à 1,6 s), puis se retire
    rise = np.clip(t / 1.6, 0, 1) ** 2
    crash_env = np.where(t < 1.6, rise, np.clip(1.0 - (t - 1.6) / 3.4, 0, 1) ** 1.3)
    crash_env = np.round(crash_env * 15) / 15
    roar = osc_noise(600, n, 61) * 0.5 + osc_noise(2400, n, 707) * 0.35
    foam = osc_noise(9000, n, 13) * np.clip((t - 1.5) / 0.2, 0, 1) * np.clip(1.0 - (t - 1.6) / 1.2, 0, 1) * 0.5
    sub = osc_triangle(40 + 10 * rise, n) * 0.55
    # le ressac : des galets qui roulent, de plus en plus rares
    rng = np.random.default_rng(5)
    pebbles = np.zeros(n, dtype=np.float32)
    for _ in range(40):
        at = int(rng.uniform(2.2, 4.8) * SR)
        m = min(_n(rng.uniform(0.01, 0.03)), n - at)
        pebbles[at:at + m] += osc_noise(rng.choice([5000, 8000]), m, int(rng.integers(0, 9999))) \
            * envelope(m, 1, 0) * rng.uniform(0.05, 0.15) * (1 - (at / SR - 2.2) / 2.6)
    return ((roar + sub) * crash_env + foam + pebbles).astype(np.float32)


## Le coucou (demande du PO, 22/12) : une syllabe à chaque image du geste
## de la main (Villager.WAVE_FPS = 6 images par seconde).
BABIL_SYLLABE = 1.0 / 6.0
BABIL_SYLLABES = 8


def babil() -> np.ndarray:
    """Le coucou : il « parle » d'une petite voix aiguë, une syllabe par
    image du geste de la main, comme dans les jeux où l'on babille au lieu
    de parler. Chaque syllabe glisse un peu en hauteur ; la phrase monte à
    la fin, comme un « coucou ! » joyeux."""
    rng = np.random.default_rng(22)
    step = _n(BABIL_SYLLABE)
    n = step * BABIL_SYLLABES
    out = np.zeros(n, dtype=np.float32)
    # hauteurs (notes MIDI) : une petite mélodie de voix, la fin qui monte
    notes = [83, 86, 81, 84, 79, 83, 86, 91]
    for i, note in enumerate(notes[:BABIL_SYLLABES]):
        m = int(step * rng.uniform(0.62, 0.78))  # la syllabe, puis un souffle
        start = hz(note + rng.uniform(-0.4, 0.4))
        end = start * (1.12 if i == BABIL_SYLLABES - 1 else rng.uniform(0.9, 1.06))
        freq = np.linspace(start, end, m)
        # un léger vibrato de voix
        t = np.arange(m) / SR
        freq = freq * (1 + 0.025 * np.sin(2 * np.pi * 28 * t))
        voice = osc_pulse(freq, m, 0.25) * 0.16 + osc_triangle(freq, m) * 0.12
        # attaque douce, fin vite éteinte : des syllabes bien détachées
        env = np.minimum(1.0, np.arange(m) / max(1, _n(0.012))) * envelope(m, 1.0, 0.25)
        out[i * step:i * step + m] += (voice * env).astype(np.float32)
    return out


def jappe() -> np.ndarray:
    """Bao, le chiot d'Ewen : deux petits « ouaf » clairs. La voix monte d'un
    coup puis retombe, avec un peu de souffle à l'attaque."""
    out = np.zeros(_n(0.42), dtype=np.float32)
    for at, note in ((0.0, 74), (0.2, 77)):
        n = _n(0.13)
        x = np.linspace(0, 1, n)
        freq = hz(note) * (0.8 + 0.45 * np.sin(np.pi * np.minimum(1.0, x * 1.25)) ** 0.7)
        voice = osc_pulse(freq, n, 0.35) * 0.2 + osc_triangle(freq * 0.5, n) * 0.22
        breath = osc_noise(5200, n) * envelope(n, 0.3, 0) * 0.1
        start = _n(at)
        out[start:start + n] += ((voice + breath) * envelope(n, 0.8, 0)).astype(np.float32)
    return out


def corne() -> np.ndarray:
    """La corne de mer des Hérons : un seul long souffle grave, qui monte
    d'un ton puis s'éteint, comme dans la brume."""
    n = _n(2.6)
    x = np.linspace(0, 1, n)
    rise = np.minimum(1.0, x * 9.0)
    freq = hz(45) * (0.94 + 0.06 * rise) * (1.0 + 0.004 * np.sin(2 * np.pi * 5.0 * 2.6 * x) * rise)
    body = osc_pulse(freq, n, 0.4) * 0.16 + osc_triangle(freq, n) * 0.4 + osc_triangle(freq * 1.5, n) * 0.12
    shape = np.minimum(1.0, x * 12.0) * np.minimum(1.0, (1.0 - x) * 3.2)
    breath = osc_noise(1400, n) * 0.04
    return ((body + breath) * shape).astype(np.float32)


def grognement() -> np.ndarray:
    """Bao grogne : une voix basse et râpeuse, qui roule et enfle."""
    n = _n(1.1)
    x = np.linspace(0, 1, n)
    freq = hz(43) * (0.92 + 0.12 * np.sin(np.pi * x))
    roll = 0.55 + 0.45 * np.sin(2 * np.pi * 27.0 * 1.1 * x)
    voice = osc_pulse(freq, n, 0.22) * 0.34 + osc_triangle(freq * 2.0, n) * 0.14 + osc_noise(900, n) * 0.1
    return (voice * roll * np.sin(np.pi * x) ** 0.6).astype(np.float32)


BRUITAGES = {
    "hache": hache, "pioche": pioche, "marteau": marteau, "piece": piece,
    "epee": epee, "coup": coup, "foudre": foudre, "ecroulement": ecroulement,
    "grondement": grondement, "fracas": fracas, "tourbillon": tourbillon,
    "meteorite": meteorite, "vague": vague, "decouverte": decouverte,
    "enclume": enclume, "babil": babil, "arc": arc, "fleche": fleche,
    "jappe": jappe, "corne": corne, "grognement": grognement,
}
