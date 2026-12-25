#!/usr/bin/env python3
"""Fabrique la musique et les bruitages du jeu à partir de partitions.py.

  python3 -B tools/music/build.py             tout
  python3 -B tools/music/build.py --ambiance  les sons de la nature seulement

Écrit :
  - assets/shared/audio/musique/<section>.ogg
  - assets/shared/audio/bruitages/<nom>.ogg
  - assets/shared/audio/ambiance/<nom>.ogg (ambiances.py ; leurs réglages
    s'écrivent à la main dans resources/ambiance_sonore.cfg)
  - resources/musique.cfg (tempo, durée d'une mesure, boucle, suite), que lit
    le chef d'orchestre du jeu (scripts/music.gd).
Demande numpy et ffmpeg (encodeur libvorbis).
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
import wave

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ambiances import BOUCLES, CRIS  # noqa: E402
from chiptune import SR, master  # noqa: E402
from partitions import BRUITAGES, SECTIONS  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MUSIC_DIR = "assets/shared/audio/musique"
SFX_DIR = "assets/shared/audio/bruitages"
AMBIENCE_DIR = "assets/shared/audio/ambiance"


def write_ogg(sig: np.ndarray, rel_path: str) -> None:
    pcm = (np.clip(sig, -1, 1) * 32000).astype(np.int16)
    path = os.path.join(ROOT, rel_path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, "son.wav")
        with wave.open(wav, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav,
                        "-c:a", "libvorbis", "-q:a", "4", path], check=True)


def build_ambience() -> None:
    for nom, make in {**BOUCLES, **CRIS}.items():
        write_ogg(master(make() / 0.6), f"{AMBIENCE_DIR}/{nom}.ogg")
    print(f"{len(BOUCLES)} boucles et {len(CRIS)} cris de la nature")


def main() -> None:
    if "--ambiance" in sys.argv[1:]:
        build_ambience()
        return
    lines = [
        "; Musique du jeu, fabriquée par tools/music/build.py à partir de",
        "; tools/music/partitions.py : ne pas modifier à la main.",
        "; mesure : durée d'une mesure en secondes (les changements « à la",
        "; mesure » attendent la fin de la mesure en cours) ; suite : la section",
        "; qui suit une phrase jouée une fois (« calme » = paix ou nuit).",
        "",
    ]
    for nom, sec in SECTIONS.items():
        rel = f"{MUSIC_DIR}/{nom}.ogg"
        write_ogg(sec.rendre(), rel)
        lines += [f"[{nom}]", f'fichier="res://{rel}"', f"tempo={sec.tempo:g}",
                  f"mesure={sec.mesure:.6f}", f"longueur={sec.longueur():.6f}",
                  f"boucle={'true' if sec.boucle else 'false'}", f'suite="{sec.suite}"', ""]
        print(f"{nom:10s} {sec.longueur():6.2f} s  {'boucle' if sec.boucle else '-> ' + (sec.suite or 'silence')}")
    lines.append("[bruitages]")
    for nom, make in BRUITAGES.items():
        rel = f"{SFX_DIR}/{nom}.ogg"
        write_ogg(master(make() / 0.6), rel)
        lines.append(f'{nom}="res://{rel}"')
    lines.append("")
    with open(os.path.join(ROOT, "resources", "musique.cfg"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print(f"{len(BRUITAGES)} bruitages")
    build_ambience()


if __name__ == "__main__":
    main()
