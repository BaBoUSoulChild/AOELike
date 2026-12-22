# Recette du mode Histoire, première version — 22 décembre 2026

Ticket #254 (décision 103).

## Niveau A
109 fichiers, 3 024 vérifications, vertes dans les deux passes (normale et `--max-fps 20`). Nouveau : `test_story`, qui joue les six missions.

## Niveau B
Export Web joué dans Chromium, jusqu'à l'écran de fin, au doigt puis à la souris.

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Départ | La ville, l'armée au nord, les bateaux à quai et en pêche ; tout le monde travaille | ✅ |
| B2 À la souris (1280 × 720) | Les six missions jusqu'à « Fin de l'histoire », 5 minutes de jeu | ✅ |
| B3 Au doigt (915 × 412, écran tactile simulé) | Les six missions jusqu'à « Fin de l'histoire », 6 minutes de jeu | ✅ |
| B4 Reprise | Page rechargée à la mission 4, « Continuer » : même mission, mêmes habitants | ✅ |

## Défauts trouvés et corrigés
- Les boutons de mode, trop larges à trois par ligne, débordaient de l'écran titre.
- Les maisons ennemies comptaient dans les places du village.
- La mine d'or et la carrière étaient vides au bout d'une minute : leurs rochers sont plus riches dans ce mode.
- Le feuillage cachait le métal tombé du ciel : les arbres qui le couvrent tombent, et la vue s'y rend.
- La fiche et le menu « Construire » couvraient le but à montrer : ils se réduisent pendant ces missions.
- La flèche restait au bord de l'écran quand le but était un bâtiment lointain : la vue y va.
- « encore 4 min environ » pour une recherche qui en prend moins d'une.
- L'armée marchait une minute hors de la vue : elle part du nord de la ville et la vue la suit.

## Points à surveiller
- Pas joué sur un vrai téléphone ; la fluidité n'est pas mesurée par ce rendu logiciel.
- L'assaut est facile (34 combattants contre 8 gardes) : voulu pour une démonstration.
- Avec « Continuer » à l'écran titre, le menu remplit toute la hauteur en 1280 × 720.
