# Recette du sprint 23, « Pêche et marine » — 22 décembre 2026

Tickets : #223 à #229 (décisions 97, 98 et 99).

Recette en jeu par un script de capture (Godot sous écran virtuel, 1280 × 720) : carte de 128 × 128, graine 777 ; 192 × 192 pour les îlots. Images et film dans `/mnt/project-files/recette-marine/`.

## Niveau A
103 fichiers, 2 865 vérifications, dans les deux passes (normale et `--max-fps 20`), sur la branche où `main` a été fusionnée. Un seul échec dans ces passes : `test_action_icons` attendait treize icônes, il y en a quatorze depuis la fusion (poisson et métal céleste) ; corrigé, ce fichier seul a été rejoué, vert dans les deux passes. Nouveaux : `test_boats`, `test_fishing`, `test_ships`, `test_marine_storms`, `test_islands`.

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Pose sur la rive | Les deux ports sur la plage, le quai dans l'eau, en bois et en pierre (`01a`, `01b`) ; les refus par `test_boats` | ✅ |
| B2 Pêche à la ligne | Trois habitants pêchent, fil, bouchon et icône poisson (`02`) | ✅ |
| B3 Barque | Le pêcheur monte, filet au large, retour au port (`03`, film) | ✅ |
| B4 Transport | Les passagers se voient à bord et débarquent sur un ordre à terre (`04`, film) ; la limite de 8 par `test_ships` | ✅ |
| B5 Navire de guerre | Quatre soldats à bord, volées sur les pillards de la côte (`05`, film) ; réparation par `test_ships` | ✅ |
| B6 Tsunami | Bateaux posés sur le sable, ports ruinés à la force 3, bateaux près de la côte coulés (`06`, film) ; tempête et large par `test_marine_storms` | ✅ |
| B6b Bateaux à terre | Barques jetées sur la plage par la vague, remises à l'eau par leur équipage (`09`) ; forces et délais par `test_marine_storms` | ✅ |
| B7 Sauvegarde | Jouée par `test_boats` | ✅ niveau A |
| B8 Îlots | Un transport débarque cinq habitants, camp de mineur bâti, or extrait sur le premier ; métal céleste sur le deuxième (`11`, `12`, `ilots.mp4`) ; ordre à pied refusé, tsunami et sauvegarde par `test_islands` | ✅ |

## Dans le navigateur
Export Web joué dans Chromium (1280 × 720, mode Cataclysme, carte de 576 m de côté) : pose du port (rouge loin de l'eau et en pleine eau, accepté sur la plage), production de deux barques, montée à bord, filet (+40 nourriture au port), pêche à la ligne, tsunami de force 2 (les deux barques à terre, puis remises à l'eau, l'une par son pêcheur, l'autre par un habitant envoyé à bord), partie quittée et reprise après rechargement de la page. Pas d'erreur du jeu dans la console ; les avertissements WebGL « Framebuffer is incomplete » y sont aussi avec `main`. Le chantier naval et ses navires n'ont pas été joués dans le navigateur.

## Défauts
Trouvés et corrigés pendant la recette :
- Les bancs de poissons étaient cachés sous la mer : ils ont leur couche, sous les personnages.
- Le menu « Construire », avec quatre lignes de plus, débordait de l'écran : ses lignes se resserrent.
- Les poissons nageaient sur le sable quand la mer se retirait : le banc est caché.
- Les soldats, vigilants, sautaient à terre pour défendre un bâtiment attaqué et laissaient leur navire vide : à bord, ils se battent avec lui.
- À quai d'un grand chantier naval, un navire était compté trop loin de la rive : à quai, la distance est nulle.
- L'aide disait « un barque de pêche » ; une barque posée sur le sable gardait son filet à l'eau.

## Points à surveiller
- L'ennemi ne vient pas encore par la mer (#230) : le navire de guerre sert peu.
- Pas joué sur téléphone ; les îlots n'ont pas été joués dans le navigateur.
