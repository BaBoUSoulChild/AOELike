# Crédits assets — Sprint 3 (placeholders)

Ces assets remplacent les losanges colorés du Sprint 2. Ce sont des
placeholders en attendant les packs pixel art dédiés à chaque civilisation
(voir `CONTRIBUTING_ART.md`).

## Terrain — `assets/shared/terrain/`

- `grass_atlas.png` : herbe pixel art maison (prairie pastel du nouveau style), générée par
  `tools/terrain/generate_grass.py` (un pré continu découpé en 8x8 losanges
  qui se raccordent sans couture). Aucune attribution requise. Pour changer
  le motif, modifier le script puis le relancer depuis la racine du repo.

## Ressources, bâtiments, unités — `assets/shared/resources/`, `buildings/`, `units/`

- arbres (`tree_<espèce>_<taille>.png`), `gold_rock.png`, `town_center.png`, `villager.png` :
  pixel art généré par script (Pillow), dessins maison — aucune
  attribution requise. À remplacer par des assets communautaires conformes
  à `CONTRIBUTING_ART.md`.

## Polices — `assets/fonts/`

- `CinzelDecorative-Bold.ttf` (Natanael Gama) et `Philosopher-Regular.ttf`, `Philosopher-Bold.ttf` (Jovanny Lemonad) : SIL Open Font License 1.1 (`LICENCE-Cinzel-OFL.txt`, `LICENCE-Philosopher-OFL.txt`), tirées de google/fonts. Utilisées par la charte graphique de l'interface (`scripts/charte.gd`).
- `symboles.ttf` : tirée de DejaVu Sans (`LICENCE-DejaVu.txt`).

## Licence

CC0 1.0 Universal — http://creativecommons.org/publicdomain/zero/1.0/
