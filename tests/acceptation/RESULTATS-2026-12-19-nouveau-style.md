# Recette du nouveau style (1) — le villageois, 19 décembre 2026

## Niveau A
- Passe normale : 82 fichiers, 2 025 vérifications, toutes vertes.
- Passe lente (`--max-fps 20`) : 82 fichiers, 2 026 vérifications, toutes vertes.

## Scénarios B (captures du jeu, Godot 4.3 sous xvfb)
| Scénario | Résultat | Capture |
|---|---|---|
| B1 Début de partie, zoom 1 | ✅ Les 3 villageois au nouveau style, à la même taille qu'avant devant la Maison commune | `01-repos-zoom1.png` |
| B1 Début de partie, zoom 2 | ✅ Pixels nets et réguliers (échelle 1), contour teinté, ombre douce | `02-repos-zoom2.png` |
| B2 Marche | ✅ Marche animée vers le sud-est, visage stable d'une image à l'autre | `03-marche-zoom2.png` |
| B2 Les 8 directions | ✅ Planche des bandes de marche | `04-planche-8-directions.png` |
| B3 Récolte, coup de hache, mort | ✅ par les tests (`harvest`, `combat`…) ; dessins anciens réduits une fois, même taille qu'avant | — |
| B4 Artisan, soldat, sorcière | ✅ Inchangés (échelle 0,7 gardée) | — |

Captures dans `/mnt/project-files/recette-nouveau-style/`.

## Écarts connus
- Coup de hache, charges et mort à l'ancien style (prochaine étape).
- Hache dans l'autre main en miroir ; tenue tête en bas de profil.
- Maison commune, maisons et arbres encore à des échelles non entières.
