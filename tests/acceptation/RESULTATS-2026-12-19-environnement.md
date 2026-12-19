# Recette du nouveau style (3) — l'environnement, 19 décembre 2026

Branche fusionnée avec celles des bâtiments et des personnages : les tests portent sur les trois ensemble.

## Niveau A
- Passe normale (`tests/run_parallel.sh`) : 82 fichiers, 2 063 vérifications, toutes vertes.
- Passe lente (`--max-fps 20`) : 82 fichiers, 2 064 vérifications, toutes vertes. Le test du balancement des arbres supposait un arbre à l'écran au départ : la vue se pose maintenant sur l'arbre observé.
- Tests ciblés relancés après chaque lot : trees, tree_cut, climate, weather, mini_map, click_zones, scale, harvest, stone, caves, game_start, encyclopedia.

## Scénarios B (captures du jeu, Godot 4.3 sous xvfb, 1920 × 1080)
| Scénario | Résultat | Capture |
|---|---|---|
| B1 Prairie au départ, zoom 1 et de loin | ✅ Aplats pastel, touffes claires, aucun noir ; bord de carte en brume lilas | `01-sol-jeu.png`, `01-sol-jeu-proche.png` |
| B2 Forêt, 5 espèces × 3 tailles | ✅ Pixels nets à l'échelle 1, pied au sol, ombres claires | `02-arbres-jeu.png` |
| B2 Coupe d'un arbre | ✅ par les tests (`tree_cut`) : penché, puis chute entière et souche | — |
| B3 Or, pierre, baies, grotte | ✅ Rochers de 2,55 m posés au sol, récolteurs autour ; grotte pastel, bouche prune | `03-ressources-jeu.png`, `03b-rochers-jeu.png` |
| B4 Saisons, météo, nuit | ✅ Automne, hiver, pluie, neige, brouillard, canicule, orage, nuit | `05-meteo-jeu.png` |
| B5 Horloge et minicarte | ✅ Soleil, lune, icônes et minicarte pastel | `06-07-ciel-minicarte.png` |

Planches et captures dans `/mnt/project-files/style-twinbee/environnement/`.

## Écarts connus
- Le réglage « couleurs vives » avive les pastels en jeu (saturation × 1,25) : à revoir avec le PO.
- L'entaille du chêne a disparu : toutes les espèces penchent puis tombent entières.
- Pas d'eau en jeu (#73).
