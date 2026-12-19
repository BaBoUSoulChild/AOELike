# Recette du nouveau style (1) — les personnages et les animaux, 19 décembre 2026

## Niveau A
Après `godot --headless --path . --import` (les images régénérées doivent être réimportées) :
- Passe normale : 82 fichiers, 2 026 vérifications, toutes vertes.
- Passe lente (`--max-fps 20`) : 82 fichiers, 2 026 vérifications, toutes vertes (après la correction de tolérance de `test_births`).

## Scénarios B (captures du jeu, Godot 4.3 sous xvfb)
| Scénario | Résultat | Capture |
|---|---|---|
| B1 Début de partie, zoom 1 | ✅ Les 3 villageois au nouveau style, à la même taille qu'avant devant la Maison commune | `01-repos-zoom1.png` |
| B1 Début de partie, zoom 2 | ✅ Pixels nets et réguliers (échelle 1), contour teinté, ombre douce | `02-repos-zoom2.png` |
| B2 Marche | ✅ Marche animée vers le sud-est, visage stable d'une image à l'autre | `03-marche-zoom2.png` |
| B2 Les 8 directions | ✅ Planche des bandes de marche | `04-planche-8-directions.png` |
| B3 Récolte, coup de hache, charges, mort | ✅ Au nouveau style (planche), et par les tests (`harvest`, `combat`…) | `05-planche-personnages.png` |
| B4 Artisan, soldat, pillard, sorcière | ✅ Même taille que le villageois ; tablier et marteau, casque et épée, chapeau et bâton | `05-planche-personnages.png`, `06-personnages-en-jeu.png` |
| B5 Chevaliers en marche, 6 directions | ✅ Cheval bai et cavalier au nouveau style, caparaçon bleu du joueur, sabots sur le sol ; 2,47 m à l'écran (`test_scale`) | `07-planche-chevalier.png`, `08-chevalier-en-jeu.png` |
| B6 Animaux côte à côte | ✅ Sanglier, marcassin rayé, cerf qui broute, faon tacheté, lapin et lapereau ; tailles vérifiées par `test_scale` (lapin 0,33 m, cerf 1,8 m) | `09-planche-animaux.png`, `10-animaux-en-jeu.png` |

Captures dans `/mnt/project-files/recette-nouveau-style/`.

## Écarts connus
- L'objet change de main en miroir (ouest, sud-ouest, nord-ouest).
- Le repos du chevalier est une seule image.
- Maison commune, maisons et arbres encore à l'ancien style, à des échelles non entières (confiés à d'autres fils).
- Les petits grandissent à une échelle non entière (60 % à 100 %).
