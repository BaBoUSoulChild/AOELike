# Recette du raid par la mer — 22 décembre 2026

Ticket : #230, décision 103.

Recette en jeu par un script de capture (Godot sous écran virtuel, 1280 × 720), carte de 192 × 192. Images et film dans `/mnt/project-files/raid-par-la-mer/`. Pour le film, la vague est grossie (deux barques pleines) et le navire de guerre cesse de tirer après la première barque coulée, afin de montrer aussi un débarquement.

## Niveau A
111 fichiers, un peu plus de 3 000 vérifications, dans les deux passes (normale et `--max-fps 20`), toutes vertes. Nouveaux : `test_sea_raid`, `test_enemy_port` et `test_boat_traffic`.

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Annonce | « Une vague ennemie approche par la mer, à l'est : dans 1 min », la plage désignée | ✅ |
| B2 Interception | Le navire de guerre coule une barque au large : 6 noyés, toast et récit | ✅ |
| B3 Débarquement | L'autre touche la plage près du port, 6 ennemis descendent, elle repart avec un seul rameur ; soldats et archers repoussent la vague | ✅ |
| B4 Conquête | Le port des pillards sur la côte, une barque de 6 ennemis en part | ✅ |
| B5 Évitement | Après le retour du PO : les bateaux se contournent en mer, se rangent au port et le raid contourne un navire (`evitement/`) | ✅ |
| B4 Port détruit | Les attaques suivantes viennent à pied : joué par `test_enemy_port` | ✅ niveau A |

Sur 12 cartes de Conquête tirées au hasard : le port ennemi a toujours trouvé sa place (de 161 à 212 m du village), les barques aussi leur plage.

## Défauts
Vu par le PO sur le premier film et corrigé : les bateaux se passaient au travers.

Trouvés et corrigés pendant la recette :
- Un seul navire de guerre coulait tout le raid en 6 secondes : la barque passe de 160 à 300 PV.
- Deux barques d'un même raid se chevauchaient : elles s'écartent davantage.
- Le jeu s'arrêtait un cinquième de seconde au choix de la plage : il ne regarde plus que la côte.
- Les textes annonçaient « des barques » même quand il n'y en a qu'une (jusqu'à 6 ennemis) : tournures neutres.

## Points à surveiller
- Pas joué dans le navigateur ni sur téléphone.
- L'équilibre (solidité des barques, nombre de vagues par la mer, surtout en Facile) est à juger en jouant.
- Vu en passant, sans rapport : le narrateur dit « Le village fait la fête pour la vague est repoussée ! ».
