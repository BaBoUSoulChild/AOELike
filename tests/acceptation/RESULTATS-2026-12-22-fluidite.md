# Recette de la fluidité d'une grande ville — 22 décembre 2026

Ticket #259 : saccades sur le téléphone du PO en mode Histoire.

## Niveau A
113 fichiers, 3 176 vérifications, vertes dans les deux passes (normale et `--max-fps 20`). `test_offscreen` compare le calcul rapide « qui est caché derrière quoi » au calcul complet, sur 12 placements au hasard des habitants, puis vérifie à quatre zooms que tout ce qui touche l'écran est dessiné.

## Niveau B
Export Web, Chromium, 960 × 540, première quête, avant et après sur la même machine.

| Scénario | Avant | Après |
|---|---|---|
| B1 Calcul par image, processeur normal (médiane) | 64 ms | 22 ms |
| B1 Calcul par image, processeur ralenti trois fois (médiane) | 203 ms | 72 ms |
| B2 La vue glisse de la ville à la forêt, puis vers le bas | — | ✅ arbres complets à chaque arrêt, rien ne manque |

Dans le Chrome du PO, version en ligne avant correction (AMD Radeon 780M, 1902 × 1061) : 7 images par seconde dans l'histoire, 13 dans sa partie de Conquête, 30 sur l'écran titre. Son processeur tournait au ralenti à ce moment-là ; d'habitude, le PO trouve le jeu fluide.

## Points à surveiller
- B3 reste à faire une fois en ligne : le téléphone et l'ordinateur du PO.
- Le rendu logiciel de la recette ne mesure pas la carte graphique du téléphone.
