#!/usr/bin/env python3
"""Génère la texture de bruit du sol : assets/shared/terrain/ground_noise.png

Elle sert au dessin du sol par-dessus l'herbe (#58, #97) : plaques de neige
qui s'étendent, flaques, herbe jaunie, bords irréguliers des sentiers.
Elle se répète sans couture (bruit filtré dans l'espace des fréquences).

Canaux :
- rouge : grandes taches (une trentaine de pixels) ;
- vert : grain fin (quelques pixels) ;
- bleu : taches moyennes, décalées des rouges.

Usage (depuis la racine du repo) :
    python3 tools/terrain/generate_ground_noise.py

Dépendances : numpy, Pillow.
"""

from pathlib import Path

import numpy as np
from PIL import Image

SIZE = 256
OUT = Path(__file__).resolve().parent.parent.parent / "assets/shared/terrain/ground_noise.png"


def periodic_noise(rng, size, wavelength):
    """Bruit sans couture : du bruit blanc filtré autour d'une longueur d'onde."""
    white = rng.standard_normal((size, size))
    f = np.fft.fft2(white)
    fx = np.fft.fftfreq(size)[:, None]
    fy = np.fft.fftfreq(size)[None, :]
    r = np.sqrt(fx * fx + fy * fy)
    target = 1.0 / wavelength
    filt = np.exp(-((r - target) ** 2) / (2 * (target * 0.6) ** 2)) + np.exp(-(r ** 2) / (2 * (target * 0.5) ** 2))
    out = np.real(np.fft.ifft2(f * filt))
    out -= out.min()
    out /= out.max()
    # répartition uniforme : un seuil à 0,3 couvre 30 % de la surface
    ranks = out.ravel().argsort().argsort().reshape(out.shape)
    return ranks / (size * size - 1)


def main():
    rng = np.random.default_rng(97)
    r = periodic_noise(rng, SIZE, 40.0)
    g = periodic_noise(rng, SIZE, 5.0)
    b = periodic_noise(rng, SIZE, 18.0)
    img = np.stack([r, g, b], axis=-1)
    Image.fromarray((img * 255).astype(np.uint8), "RGB").save(OUT)
    print("écrit", OUT.relative_to(OUT.parent.parent.parent.parent))


if __name__ == "__main__":
    main()
