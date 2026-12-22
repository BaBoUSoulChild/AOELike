# Recette du mode Histoire, l'aventure d'Ewen — 22 décembre 2026

Décision 104 : le fil de l'histoire devient l'aventure d'Ewen, « le jeune guerrier ». Remplace les six missions de la [première version](RESULTATS-2026-12-22-histoire.md).

## Niveau A
109 fichiers, 3 087 vérifications, vertes dans les deux passes (normale et `--max-fps 20`). `test_story` joue les dix quêtes par des taps, jusqu'à l'écran de fin.

## Niveau B
Export Web joué dans Chromium.

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Départ | La vue s'ouvre sur Ewen, son nom au-dessus de lui, puis recule sur la ville ; la bannière au lionceau ; cadre « 1 / 10 » | ✅ |
| B2 À la souris (1280 × 720) | Les dix quêtes ; l'assaut et l'écran de fin rejoués par un script de vrais clics, hors navigateur | ✅ |
| B3 Au doigt (915 × 412, écran tactile simulé) | Les dix quêtes jusqu'à « Fin de l'histoire », 30 minutes de jeu avec les pauses et les reprises | ✅ |
| B4 Reprise | Page rechargée aux quêtes 3 et 7, « Continuer » : même quête, Ewen sélectionné | ✅ |
| B5 Ewen désélectionné | La flèche le montre, « Où est Ewen ? » le reprend, la vue repart vers le but | ✅ |

## Défauts trouvés et corrigés
- Au doigt, toucher la bibliothèque ou la forge les sélectionnait au lieu d'y envoyer Ewen ; de même, un mineur devant le rocher prenait le tap. Ce que montre la flèche passe maintenant en premier.
- Une barque pleine qui passait devant la barque vide prenait l'ordre d'embarquer.
- Retour du PO : les boutons ne se comprenaient pas (« Ewen », « Montrer », « Passer ») et l'animal du blason se reconnaissait mal ; libellés plus parlants, lionceau plus cartoon et plus grand.
- La flèche cachait le blason de la bannière.
- La nuit tombait dès la quatrième quête : les heures passent plus lentement.
- Ewen, plus rapide, partait seul devant à l'assaut : il prend d'abord la tête de l'armée, puis marche à son pas.
- La forge se posait sur un champ : sa place est fixée, et contrôlée par le test.
- « Mettre à la retraite » était proposé pour Ewen.

## Points à surveiller
- Pas joué sur un vrai téléphone ; la fluidité n'est pas mesurée par ce rendu logiciel.
- L'assaut reste facile, et Ewen ne peut pas mourir : voulu pour une démonstration.
