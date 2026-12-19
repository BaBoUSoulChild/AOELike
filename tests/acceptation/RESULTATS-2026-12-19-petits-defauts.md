# Recette des petits défauts d'interface — 19 décembre 2026

Tickets : #187 (Échap et les Réglages), #188 (vide dans « Nouvelle partie »), #189 (molette).

## Niveau A
84 fichiers, 2 122 vérifications vertes avant la documentation. `test_title_windows` (11 vérifications) : Échap ferme les Réglages, aussi depuis la case de la graine ; la fenêtre « Nouvelle partie » a la hauteur de son contenu, reste au centre, est lisible, se ferme avec Échap ; Échap ferme l'encyclopédie de l'écran titre ; la molette rapproche et éloigne la carte.

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| #189 Molette dans l'encyclopédie | Version en ligne, Chromium 1280 × 720 piloté par Playwright, six crans de vraie molette sur l'article « Apprendre à jouer » : le texte défile (`molette-encyclopedie-en-ligne.png`) | ✅ sans correction |
| #189 Molette sur la carte | Version en ligne, partie Survie, quatre crans vers le haut au centre de l'écran : la vue se rapproche de la Maison commune (`molette-zoom-avant.png`, `molette-zoom-apres.png`) | ✅ sans correction |
| #188 « Nouvelle partie » | Capture du jeu à 1280 × 720 : la fenêtre a la hauteur de son texte, texte prune sur parchemin (`nouvelle-partie-avant.png`, `nouvelle-partie-apres.png`) | ✅ après correction |

Captures dans `/mnt/project-files/petits-defauts-interface/`.

## Conclusion sur #189
La molette marche : le pilotage à distance du test du 19/12 n'envoyait pas de vrais événements de molette au jeu. Rien à corriger ; un test automatique garde le zoom à la molette.

## Défauts
Trouvé et corrigé pendant la recette (commit #188) :
- Avec la charte de l'écran titre, le texte prune de la fenêtre « Nouvelle partie » tombait sur le fond gris par défaut des fenêtres, presque illisible.

## Points à surveiller
- À revoir sur la version en ligne après fusion : Échap sur les Réglages et la fenêtre « Nouvelle partie » (il faut une partie enregistrée pour la voir).
