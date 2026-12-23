# Recette de la vue reculée et de la vitesse rapide — 23 décembre 2026

Ticket #261 : la vue du mode Histoire recule, l'assaut passe seul au bâtiment suivant, et le jeu saccade moins en vitesse rapide.

## Niveau A
113 fichiers, 3 188 vérifications, vertes dans les deux passes (normale et `--max-fps 20`).

## Niveau B1 : calcul par image
Export Web, Chromium, 960 × 540, première quête, 20 secondes par mesure, avant (version en ligne, PR 260) et après, sur la même machine. En millisecondes : moyenne, puis pire image.

| Scénario | Avant, moyenne | Après, moyenne | Avant, pire | Après, pire |
|---|---|---|---|---|
| Processeur normal, vitesse normale | 24 | 18 | 583 | 27 |
| Processeur normal, vitesse rapide | 29 | 21 | 592 | 52 |
| Processeur normal, vue reculée | 23 | 19 | 120 | 117 |
| Processeur normal, vue reculée, vitesse rapide | 25 | 23 | 34 | 34 |
| Processeur ralenti 3 fois, vitesse normale | 84 | 64 | 1 853 | 154 |
| Processeur ralenti 3 fois, vitesse rapide | 119 | 72 | 1 864 | 152 |
| Processeur ralenti 3 fois, vue reculée | 79 | 65 | 413 | 372 |
| Processeur ralenti 3 fois, vue reculée, vitesse rapide | 93 | 77 | 123 | 111 |

Envois de formes à la carte graphique, en vitesse rapide : environ 210 par image avant, 3 après.

## Niveau B2 : à l'œil
- Pastilles d'action, bannière et mini-carte : même aspect.
- Quêtes 1 à 4 : la vue cadre Ewen et son but en route ; quêtes 2 et 3, au départ, Ewen est trop loin : la vue montre le but, puis suit Ewen dès qu'il part.
- « Où est Ewen ? » : de près, puis la vue recule en quelques secondes.

## Points à surveiller
- B3 reste à faire une fois en ligne : le téléphone du PO, en vitesse rapide.
- L'à-coup qui reste (vue reculée, 117 ms) est probablement la sauvegarde, une fois par minute : elle prend 80 ms à elle seule.
- Le rendu logiciel de la recette ne mesure pas la carte graphique du téléphone.
