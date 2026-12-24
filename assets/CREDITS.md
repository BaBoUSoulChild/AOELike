# Crédits des assets

Tous les dessins, musiques et bruitages du jeu sont faits maison, par des scripts rangés dans
`tools/`. Seules les polices viennent d'ailleurs. Pour changer un asset, modifier son script puis le
relancer depuis la racine du dépôt, ou retoucher le dessin dans l'atelier (`tools/pixel-editor/`).

## Dessins — `assets/shared/`

| Dossier | Contenu | Scripts |
|---|---|---|
| `terrain/` | herbe, texture du sol | `tools/terrain/` |
| `units/` | humains, animaux, personnages du mode Histoire | `tools/pixel-art/` |
| `buildings/` | bâtiments, chantiers, dégâts, neige | `tools/pixel-art/` |
| `boats/` | barques et navires | `tools/pixel-art/` |
| `resources/` | arbres, rochers, baies, débris | `tools/pixel-art/` |
| `world/` | grotte | `tools/pixel-art/` |
| `ambience/` | nuages, oiseaux, papillons, feuilles, touffes d'herbe | `tools/pixel-art/` |
| `fx/` | flèche, éclats des coups | `tools/pixel-art/` |
| `ui/` | icônes, portraits, têtes de la vue de loin, carte du monde | `tools/pixel-art/` |

## Musique et bruitages — `assets/shared/audio/`

`musique/` et `bruitages/` : composés pour le jeu dans `tools/music/partitions.py`, joués par le moteur
8 bits `tools/music/chiptune.py` et exportés par `tools/music/build.py`.

## Polices — `assets/fonts/`

- `CinzelDecorative-Bold.ttf` (Natanael Gama) et `Philosopher-Regular.ttf`, `Philosopher-Bold.ttf` (Jovanny Lemonad) : SIL Open Font License 1.1 (`LICENCE-Cinzel-OFL.txt`, `LICENCE-Philosopher-OFL.txt`), tirées de google/fonts. Utilisées par la charte graphique de l'interface (`scripts/charte.gd`).
- `symboles.ttf` : tirée de DejaVu Sans (`LICENCE-DejaVu.txt`).

## Licence

- Dessins : CC0 1.0 Universal — http://creativecommons.org/publicdomain/zero/1.0/
- Polices : leurs propres licences, ci-dessus.
- Musique et bruitages : tous droits réservés. Pas de réutilisation hors du jeu sans l'accord du
  propriétaire du projet.
