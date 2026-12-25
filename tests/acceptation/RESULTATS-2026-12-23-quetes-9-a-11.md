# Recette : le duel, la vague et le départ (#269, quêtes 9 à 11, 23/12)

| Contrôle | Résultat |
|---|---|
| `test_story_duel` : la traversée, les deux gardes, Tanguy, le duel | 32 sur 32, à 12, 20 et 60 images par seconde |
| `test_story_vague` : la digue en rond, le tsunami | 19 sur 19, à 12, 20 et 60 images par seconde |
| `test_story_depart` : « S'il te plaît », le marché, le départ | 17 sur 17 |
| `test_story_sauter` : quêtes passées, reprises à bord, au chantier et sur le quai | 14 sur 14 |
| `test_story_quitter` : l'histoire quittée, la mer au loin | 5 sur 5 |
| Les quêtes d'avant : `test_story_fumee`, `test_story_digue`, `test_story_kevin`, `test_story_passer` | 85 sur 85, 65 sur 65, 54 sur 54, 13 sur 13 |
| Voisins : tsunamis, digues, îlots, bateaux, tempêtes, pillards en mer, apocalypses, sauvegarde, encyclopédie, narrateur | tous verts |
| B2, film des trois quêtes en 1280 × 720 et images | lisible, du port au départ |

Mesuré : chaque navire de garde s'écarte en 10 à 14 secondes ; le duel dure 18 secondes ; la digue en rond est bâtie en 65 à 70 secondes de jeu, et le compte à rebours de 180 secondes en montre alors encore environ 145.

Défauts trouvés et corrigés pendant la recette :
- relancer une partie juste après la fin du chapitre fermait le jeu : le navire de Kevin, retiré de la carte, restait sélectionné ;
- avec le niveau 3 d'Ewen (PR #279), le duel durait 40 secondes : ses forces sont réglées de nouveau ;
- à l'alarme, un bâtisseur debout sur un tronçon quittait l'îlot pour s'abriter en ville ;
- la mer ne se retirait pas derrière l'îlot, et le navire de guerre n'était pas échoué sur le sable ;
- des arbres cachaient l'îlot, et les Hérons cachaient Bao ;
- la lueur de la forge, au nord, n'était pas dans l'image ;
- le mineur parlait sans portrait.

À faire en ligne (B3) : le PO, sur son téléphone.
