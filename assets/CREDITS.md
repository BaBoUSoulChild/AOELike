# Crédits des assets

Tous les dessins, musiques et bruitages du jeu sont faits maison, par des scripts rangés dans
`tools/`. Seules les polices viennent d'ailleurs. Pour changer un asset, modifier son script puis le
relancer depuis la racine du dépôt, ou retoucher le dessin dans l'atelier (`tools/pixel-editor/`).

## Dessins

Tous faits pour le jeu, par les scripts de `tools/pixel-art/` (l'herbe et le sol : `tools/terrain/`).

| Dossier | Contenu |
|---|---|
| `civilizations/bretons/units/` | humains, un dossier par métier, avec portrait et tête de la vue de loin |
| `civilizations/bretons/buildings/` | bâtiments, dégâts, neige, animations |
| `civilizations/bretons/boats/` | barques et navires |
| `story/` | personnages, lieux et objets du mode Histoire |
| `shared/animals/` | sanglier, cerf, lapin et leurs petits |
| `shared/buildings/` | chantiers, flammes |
| `shared/resources/` | arbres, rochers, baies, débris |
| `shared/terrain/`, `shared/world/` | herbe, texture du sol, grotte |
| `shared/ambience/` | nuages, oiseaux, papillons, feuilles, touffes d'herbe |
| `shared/fx/` | flèche, éclats des coups, poissons |
| `shared/ui/` | icônes |

## Musique et bruitages — `assets/shared/audio/`

`musique/` et `bruitages/` (`tools/music/partitions.py`), `ambiance/` (oiseaux, grillons, pluie, vent :
`tools/music/ambiances.py`) : composés pour le jeu, joués par le moteur
8 bits `tools/music/chiptune.py` et exportés par `tools/music/build.py`.

## Polices — `assets/fonts/`

- `CinzelDecorative-Bold.ttf` (Natanael Gama) et `Philosopher-Regular.ttf`, `Philosopher-Bold.ttf` (Jovanny Lemonad) : SIL Open Font License 1.1 (`LICENCE-Cinzel-OFL.txt`, `LICENCE-Philosopher-OFL.txt`), tirées de google/fonts. Utilisées par la charte graphique de l'interface (`scripts/charte.gd`).
- `symboles.ttf` : tirée de DejaVu Sans (`LICENCE-DejaVu.txt`).

## Licence

- Dessins : CC0 1.0 Universal — http://creativecommons.org/publicdomain/zero/1.0/
- Polices : leurs propres licences, ci-dessus.
- Musique et bruitages : tous droits réservés. Pas de réutilisation hors du jeu sans l'accord du
  propriétaire du projet.
