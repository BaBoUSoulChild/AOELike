# Recette du sprint pilote (#207, #285, #286, 24/12)

| Contrôle | Résultat |
|---|---|
| Batterie complète, sur les trois tickets réunis et `main` à jour | 127 fichiers, tout est vert : 3 674 vérifications en normal, 3 675 à 20 images par seconde |
| `test_place_buttons` : les boutons de pose au doigt | 24 sur 24 |
| `test_silt` : le limon fertile | 21 sur 21 |
| `test_shells` : les coquillages | 19 sur 19 |
| Anciennes sauvegardes, sans limon ni coquillages | se chargent (`test_silt`, `test_shells`) |
| Liens de la documentation | valides |

## À l'œil, sur les images des tests
- « ✓ Poser » en vert et « ✕ Annuler » en rouge se repèrent tout de suite en 844 × 390, 960 × 540 et 1280 × 720 ; rien ne les couvre ; sur une place refusée, « Poser » est gris.
- La fiche de la ferme inondée dit « Limon fertile : +50 % » et le temps qui reste ; le toast fait le compte.
- Les coquillages, sur leur galette de sable, se distinguent bien des poissons gris-bleu. Redessinés le 24/12 au soir après le retour du PO (« un peu moche ») : des formes rondes au lieu des éventails raides et dentelés.

## Pas vérifié
- Le jeu n'a pas été joué dans un navigateur ni sur un vrai téléphone : c'est l'étape B3, pour le PO, en ligne.
- Téléphone tenu debout (390 × 844) : les boutons sont bien placés, mais petits, comme toute l'interface dans ce sens.
