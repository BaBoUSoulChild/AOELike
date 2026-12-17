# Résultats des tests d'acceptation — sprint 18 « Finitions V1 » — 17 décembre 2026

Version testée : branche `claude/project-thread-l248ig`, export Web Godot 4.3 (sans threads),
Chromium desktop 1280 × 720 (rendu WebGL logiciel, 7 à 14 images/s : la fluidité n'est pas
mesurable ici), souris et clavier, piloté par `tests/acceptation/pilote_chrome.js` (nouvelle
commande `reload`, qui recharge la page en gardant la sauvegarde). Une partie de Survie (départ,
narrateur, une minute de jeu, rechargement, « Continuer », vagues avec F10), une partie de Village
paisible (départ, deux mois avec F8). Captures dans le dossier `recette-sprint18` des fichiers du
projet. Chaque défaut trouvé a été corrigé, le point rejoué et revu.

## Niveau A — tests automatiques : 1 770 / 1 770 ✅

Passe complète sur la version finale : **77 fichiers, 1 770 vérifications, 0 échec**, en
passe normale comme en passe lente (`--max-fps 20` : 1 769, une vérification n'y a pas lieu). Fichiers du sprint :

| Fichier | Ce qu'il vérifie |
|---|---|
| narrator_place | l'encadré compact en 1280 × 720, 1920 × 1080 et au téléphone (844 × 390) : jamais sur une fiche, le menu, la mini-carte ; en haut si le bas est pris ; en attente si rien n'est libre |
| narrator, encyclopedia | « En savoir plus » déplie, puis ouvre l'article ; narration « Réduite » par défaut |
| big_map | le jeu qui peine : la phrase dans l'affichage F9, plus dans le narrateur |
| action_icons | une icône par activité, taille constante, au-dessus du point de vue de loin, réglage |
| save | aller-retour complet (réserves, bâtiments, humains, chantiers, animaux, vagues), écran titre, confirmation, ancienne version, enregistrement toutes les minutes |
| entraide | les courageux à moins de 10 m aident sans ordre ; trois villageois battent le pillard 4 fois sur 4 |
| edge_scroll | les quatre bords et les coins, rien au doigt, hors de la fenêtre ou réglage coupé |
| ui_scale | la taille de l'interface (1280 × 720, Full HD, 2K, 4K à 150 %, téléphone, Grande, Petite) et la passe des couleurs |
| farm | une ferme terminée met ses bâtisseurs à moissonner, sans déranger les autres |
| off_class | un ordre hors du métier : la question, « Non », « Oui, quand même », le groupe mêlé, le chantier, le déplacement sans question |
| build_on_stumps | une maison posée sur une souche ; la souche disparaît |
| crowd | le double-clic : la même classe seulement, à l'écran seulement (un soldat à côté, un villageois au loin) |
| tutorial, tutorial_screen | la flèche jamais sous l'encadré du narrateur (la vue se recadre au plus deux fois) |

## Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| B1 Narrateur (#150) | En Survie, mini-carte cachée puis montrée : encadré compact de trois lignes au plus, ✕ en haut à droite, « Ouvrir l'article → » (`01-narrateur-compact.png`). Plus tard « Un sentier se dessine… » en bas au centre, à côté de la mini-carte sans la toucher, « En savoir plus → » (`02-narrateur-evite-minicarte.png`). Le jeu qui peine ne parle plus dans le narrateur : la phrase s'ajoute à l'affichage F9. | ✅ |
| B2 Lisibilité (#151) | La partie commence au zoom 0,7 : le Town Center occupe une bonne moitié de l'écran (`03-icone-panier.png`). Icône du panier au-dessus d'une cueilleuse. « Icônes d'action » dans le menu de la partie. | ✅ (zoom à valider) |
| B3 Sauvegarde (#152) | Une minute de Survie, page rechargée : « Continuer » au-dessus des modes, « Partie en cours : Survie · Mois 1 · An 1 · 3 habitants » (`04-titre-continuer.png`). « Continuer » : toast « Partie reprise : Mois 1 · An 1 », mêmes réserves (200 / 0 / 0 / 200), mêmes trois villageois aux mêmes places, compte à rebours de la vague repris (`05-partie-reprise.png`). « Jouer » : fenêtre « Nouvelle partie » qui rappelle la partie en cours, « Annuler » la garde (`06-nouvelle-partie.png`). « Quitter la partie » enregistre aussi. | ✅ |
| B4 Entraide | F10 : vagues 1 et 2 arrivées, pillard loin des villageois (à 7 à 14 images/s, le combat n'a pas pu être suivi de près). L'entraide est couverte au niveau A (`test_entraide`, 4 victoires sur 4 sans ordre). | ✅ (niveau A) |
| B5 Finitions (#153) | Écran titre « Edge of Empire », « Pensé pour l'ordinateur · téléphone et tablette en bêta », tout tient en 720 px. Console du navigateur : plus d'erreur du service worker (l'export n'utilise plus les threads). Village paisible : objectif « 3/20 habitants · 0/3 maisons · 0/1 ferme », deux mois passés avec F8, narrateur du nouveau mois en bas (`09-village-paisible.png`). | ✅ |
| B6 Bords de l'écran | Souris contre le bord gauche trois secondes : la vue glisse vers la gauche, le cadre de la mini-carte suit (`07-avant-bord.png`, `08-bord-gauche.png`). La souris revenue au centre, la vue s'arrête. | ✅ |
| B8 Écran 2K | Navigateur en 2560 × 1440 : l'écran titre au centre, à une taille raisonnable (`17-2k-titre.png`) ; en partie, fiche du Town Center, boutons et bandeau à ×1,78 au lieu de ×2,67, plus de carte visible (`18-2k-jeu.png`). | ✅ |
| B9 Couleurs | Même vue, « Couleurs : D'origine » puis « Vives » : herbe, toits et baies plus vifs, interface inchangée (`14-couleurs-avant-apres.png`, `15-couleurs-d-origine.png`, `16-couleurs-vives.png`). Réglages de l'écran titre : la liste défile, les aides passent à la ligne, « Fermer » en bas (`19-reglages.png`). | ✅ |

Le double-clic, la ferme qui se met au travail, l'ordre hors du métier et les souches (retours de la session de test, arrivés après la recette) sont couverts au niveau A (`test_crowd`, `test_farm`, `test_off_class`, `test_build_on_stumps`).

## Défauts trouvés et corrigés

1. **Écran titre trop haut avec « Continuer ».** Les deux lignes de plus poussaient la rangée du bas contre le bord (`10-titre-avant-correctif.png`). L'écran se resserre quand une partie est en cours.
2. **La fenêtre « Nouvelle partie » ne passait pas à la ligne** : le texte sortait de l'écran (`11-nouvelle-partie-avant-correctif.png`). Il passe à la ligne, dans une fenêtre de 520 px.
3. **Les réglages de l'écran titre débordaient** de l'écran, une fois les nouveaux réglages ajoutés (aides sur une seule ligne, panneau trop haut). Ils défilent dans un panneau de 680 px, les aides passent à la ligne.
4. **L'affichage F9 couvrait le bouton « Carte ▾ »** et le haut de la mini-carte, avec la phrase « Le jeu peine… » (`12-f9-avant-correctif.png`). Il est au centre, sous l'objectif, et ne prend plus les clics.
5. **Test de sauvegarde instable en passe lente** : les tests lancés en parallèle écrivaient tous dans le même fichier. Chaque processus de test a maintenant son propre fichier, et la partie du joueur n'est jamais touchée.

## À noter (pas corrigé, pour le PO)

- Le zoom de départ 0,7 rapproche beaucoup la vue : le Town Center remplit la moitié de l'écran en 1280 × 720. À juger sur un vrai écran.
- La partie reprise recentre la vue sur le Town Center (la position de la caméra n'est pas enregistrée).
- Le bouton « Menu », en bas à gauche, touche presque le bas de l'écran : en le visant, la souris peut faire défiler la vue vers le bas. Si c'est gênant, la zone sensible (8 px) peut se réduire, ou le réglage se couper.

## Hors périmètre

La fluidité (rendu logiciel ici : à mesurer sur l'ordinateur et le téléphone du PO avec F9). Une
partie de Survie et une de Village paisible jouées jusqu'au bout (couvertes par `test_waves` et
`test_peaceful`). Le téléphone (bêta).
