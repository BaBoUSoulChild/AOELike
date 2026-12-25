# Recette : la digue et le débarquement (#269, quêtes 3 et 4, 23/12)

| Contrôle | Résultat |
|---|---|
| `test_story_digue` : la digue d'un tap, le chantier, l'îlot, les archers, les barques, Kevin au mur, Corentin, la bannière, reprise, quête passée | 65 sur 65, de 12 à 60 images par seconde |
| `test_story` : les dix quêtes du chapitre 1 | 171 sur 171 |
| `test_story_kevin` : les quêtes 1 et 2 du chapitre 2 | 53 sur 53 |
| `test_world` : la carte du monde, les parties d'avant | 43 sur 43 |
| Voisins : digue, raids en mer, archers, navires, bateaux, tsunami, sauvegarde, encyclopédie, narrateur, camp ennemi, écran titre, charte, musique, pause, tutoriel | tous verts |
| B2, film des deux quêtes en 1280 × 720 et images | lisible, du tracé à la bannière |

Défauts trouvés et corrigés pendant la recette :
- les deux derniers tronçons n'étaient jamais bâtis : l'équipe s'arrêtait, trop loin d'eux ;
- des villageois restaient du côté de la plage pendant l'assaut ;
- une partie reprise au début d'une quête à scène provoquait une erreur ;
- des pêcheurs des autres quais coupaient par le sable pendant l'assaut (trouvé par les tests de GitHub) ;
- Tanguy, parti travailler loin, parlait hors champ devant le mur : il est appelé dès l'aube.

Un peu plus dur (demande du PO, 23/12) : mesuré deux fois chacun, trois brèches et 240 à 320 pierres volées avec les seuls archers, trois brèches et 160 pierres avec le navire de guerre.

À faire en ligne (B3) : le PO, sur son téléphone.
