# Recette du sprint 26 (#87, 26/12)

| Contrôle | Résultat |
|---|---|
| Batterie complète, vitesse normale | 141 fichiers, 4 006 vérifications, aucun échec |
| Batterie complète, à 20 images par seconde | 141 fichiers, 4 005 vérifications, aucun échec |
| `test_market` : rareté, écart, demi-vie, bornes, courbe, sauvegarde, reprise d'un cours du sprint 25 | 35 sur 35 |
| `test_taxes` : réglage, part du trésor, prix du marchand, humeur, sauvegarde, fiche qui tient dans l'écran | 26 sur 26 |
| Liens de la documentation | valides |

Après ces deux passes, trois retouches (le bandeau, un texte du narrateur, une infobulle) : seuls les huit fichiers concernés ont été relancés, dont le nouveau `test_treasury_bar`, tous verts. La batterie complète repasse sur la PR.

## Dans Chromium (export Web)
Une partie enregistrée par le code du sprint 25, avec deux achats d'or au marché, a été placée dans le navigateur.

| Étape | Résultat |
|---|---|
| Écran titre | « Continuer » la propose |
| Reprise | la partie s'ouvre ; l'or est à 147 % : peu de réserves, et les deux achats d'avant |
| Un lot d'or contre de la nourriture | +20 or, −115 nourriture ; les cours et les boutons changent |
| Impôts à 30 % | « + » se grise, le visage du bandeau passe au jaune |
| Page rechargée, « Continuer » | mêmes impôts, mêmes pièces, le cours reprend où il en était |
| Erreurs du jeu dans la console | aucune |

## Trouvé et corrigé
- Le bandeau des réserves passait sous « Encyclopédie » dès qu'on avait du métal et des pièces, et cachait le chiffre des jumelles (défaut du sprint 25). Il se serre, et la consommation de nourriture s'écrit « −30 » au lieu de « −30/mois » quand les six compteurs sont là.
- Le narrateur disait que le lot suivant coûterait plus cher ; avec de petites réserves, il peut coûter un peu moins. Le texte ne le promet plus.

## Pas joué dans le navigateur
Les affaires avec le marchand (couvertes par les tests), et le tout au doigt, sur un vrai téléphone : au PO.
