# Recette des archers — 22 décembre 2026

Tickets : #247 (flèches en cloche) et #248 (archers), décision 102.

Recette en jeu par un script de capture (Godot sous écran virtuel, 1280 × 720) : carte de 128 × 128, graine 777. Images et film dans `/mnt/project-files/archers/`.

## Niveau A
108 fichiers, 2 975 vérifications, dans les deux passes (normale et `--max-fps 20`), toutes vertes. Une garde ajoutée ensuite dans `archer.gd` : `test_archer`, `test_archer_sea` et `test_enemy_camp` rejoués à 20 images par seconde, verts. Nouveaux : `test_volley`, `test_archer`, `test_archer_sea` ; `test_ships` n'a pas été touché et reste vert.

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Production | Bouton, prix, file, sortie de la caserne, narrateur, jumelles : joués par `test_archer` et `test_binoculars` | ✅ niveau A |
| B2 Tir | Il bande, lâche, la flèche part de l'arc et vole en cloche ; le pillard ne perd de la vie qu'à l'arrivée ; cinq directions filmées | ✅ |
| B3 Au contact | Le pillard arrive sur lui : il sort son couteau | ✅ |
| B4 Digue | Cinq archers derrière une digue, six pillards devant : les flèches passent par-dessus | ✅ |
| B5 Plage et navire | Trois archers ennemis sur la plage et un navire armé de quatre archers se tirent dessus par-dessus l'eau ; on voit les archers sur le pont | ✅ |

## Défauts
Trouvés et corrigés pendant la recette :
- Le pont du navire montrait des soldats quel que soit l'équipage : deux dessins de plus (tous archers, moitié-moitié).
- La fiche de la caserne ennemie annonçait des archers en Facile, où il n'en vient pas.

## Points à surveiller
- Pas joué dans le navigateur ni sur téléphone.
- L'équilibre (prix sans or, dose des archers ennemis) est à juger en jouant.
