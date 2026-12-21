# Recette du tsunami et de la digue — 21 décembre 2026

Ticket : #76 (décision 89 : le dernier cataclysme du mode Cataclysme), après l'eau sur la carte (#73).

Recette en jeu par un script de capture (Godot sous écran virtuel, 1280 × 720) : carte de 192 × 192, graine 777, mode Cataclysme, une maison, des villageois et une ligne de 10 digues sur la côte. Captures dans `/mnt/project-files/recette-tsunami/`.

## Niveau A
92 fichiers, 2 466 vérifications, vertes en passe normale et en passe lente (`--max-fps 20`). Nouveau : `test_tsunami` (37 vérifications).

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Signes | La mer se retire, le sable mouillé apparaît le long de la côte (`02-la-mer-se-retire.png`) | ✅ |
| B2 La vague | L'eau envahit la terre avec une crête d'écume ; elle passe sous les bâtiments et les personnages (`03-la-vague.png`, `04-inonde.png`) | ✅ |
| B3 Dégâts | Joué par `test_tsunami` : bâtiments abîmés (bois plus que pierre), habitants emportés et blessés, rien à l'abri | ✅ niveau A |
| B4 Digues | Force 2 : toast « 10 digues ont tenu », l'eau s'arrête devant ; force 4 : elles cèdent (niveau A) | ✅ |
| B5 Après | La boue reste puis sèche ; toasts du bilan et du bois flotté et des poissons, tas visibles sur la plage (`05-apres.png`, `06-plage.png`) | ✅ |
| B6 Sauvegarde | Joué par `test_tsunami` : le tsunami reprend là où il en était | ✅ niveau A |

## Défauts
Trouvés et corrigés pendant la recette (dans le commit du ticket) :
- L'eau fuyait entre deux digues en diagonale : la vague avance désormais par les côtés des tuiles.
- Le panneau Cataclysme restait en attente après la fin : un tsunami qui part n'est plus compté.
- Le premier dessin de l'eau, tuile par tuile, faisait un damier : l'eau passe maintenant par le shader du sol, comme la mer.
- Un toast « La digue est en feu » : la digue ne brûle plus.

## Points à surveiller
- Les villageois paraissent bleutés sur certaines captures : c'est leur silhouette derrière les arbres.
- Pas joué dans le navigateur : à faire par le PO dans la version en ligne.
