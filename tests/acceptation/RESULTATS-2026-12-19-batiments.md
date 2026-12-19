# Recette du nouveau style (2) — les bâtiments, 19 décembre 2026

## Niveau A
- Passe normale (`tests/run_parallel.sh`) : 82 fichiers, 2 066 vérifications, toutes vertes.
- Tests ciblés relancés après chaque bâtiment : click_zones, building_damage, town_center_depth, house, farm, construction, upkeep, pick_behind, stone, pathfinding, apocalypses, soldier, training, knight, enemy_camp, tutorial, camps, healing, witch, encyclopedia.

## Scénarios B (captures du jeu, Godot 4.3 sous xvfb, 1920 × 1080)
| Scénario | Résultat | Capture |
|---|---|---|
| B1 Maison commune au départ, zoom 1 | ✅ Pixels nets (échelle 1), toit rose, aucun noir, villageois à l'échelle réelle | `01-maison-commune-jeu-proche.png` |
| B1 La nuit | ✅ Les vitres s'allument | `01-maison-commune-jeu-nuit.png` |
| B2 Maison bois et pierre | ✅ | `02-maison-jeu.png` |
| B2 Ferme (4 stades) | ✅ | `03-ferme-jeu.png`, `03-ferme-jeu-etats.png` |
| B2 Abri | ✅ | `05-abri-jeu.png` |
| B2 Caserne et écurie, bois et pierre | ✅ | `06-caserne-jeu.png`, `07-ecurie-jeu.png` |
| B2 Camps, hôpital, hutte | ✅ | `08-camps-jeu.png`, `09-hopital-jeu.png`, `10-hutte-sorciere-jeu.png` |
| B3 Dégâts (endommagé, en feu, ruine, négligé) | ✅ Flammes dans les trous du toit | `01-maison-commune-jeu-en_feu.png`, `01-maison-commune-jeu-ruine.png`, `02-maison-jeu-etats.png` |
| B4 Chantier, fondations puis échafaudage | ✅ À la taille de l'emprise | `04-chantier-jeu.png`, `04-chantier-jeu-etats.png` |
| B5 Camp ennemi (Conquête) | ✅ Toits prune, pieux, étendards rouille | `11-palissade-jeu.png`, `12-caserne-ennemie-jeu.png`, `13-ecurie-ennemie-jeu.png` |

Planches et captures dans `/mnt/project-files/style-twinbee/batiments/`.

## Écarts connus
- Flammes encore à l'ancien style, petites à l'échelle 1.
- Couleurs plus saturées en jeu que sur les planches (teinte d'ambiance de jour).
- Zones de clic en enveloppe convexe : un peu de terrain vide derrière les grands toits.
- Barres de vie d'un chantier à la hauteur du bâtiment terminé.

## Retouches du même jour : flammes et zones de clic
| Scénario | Résultat | Capture |
|---|---|---|
| Flammes au nouveau style, Maison commune en feu (zoom 1 et vue d'ensemble) | ✅ Langues rondes rose-orangé à crème, fumée lilas, pas de noir, à la taille des trous du toit | `14-flammes-jeu.png`, `14-flammes-jeu-vue.png`, `14-flammes-planche.png` |
| Zones de clic à la silhouette | ✅ Le vide à côté des toits pointus n'est plus pris (vérification ajoutée à `test_click_zones`) | `14-zones-de-clic-avant-apres.png` |

## Neige sur les toits en hiver
| Scénario | Résultat | Capture |
|---|---|---|
| Printemps puis un mois dans l'hiver, village complet (Maison commune, maisons bois et pierre, caserne, écurie, hôpital, camp, abri) | ✅ Tous les toits blancs lilas, festons au bord, tuiles visibles en dessous ; date « Hiver » | `15-neige-jeu-avant-apres.png`, `15-neige-jeu.png` |
| Planche de tous les bâtiments enneigés | ✅ Y compris versions en pierre et ennemies, tertre de l'abri et chaume de la hutte | `15-neige-planche.png` |
| Retour du printemps (`test_climate`) | ✅ La neige de saison disparaît, seule reste la neige tombée qui fond | — |
