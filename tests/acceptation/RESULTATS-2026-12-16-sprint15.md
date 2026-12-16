# Résultats des tests d'acceptation — sprint 15 « La grande carte » — 16 décembre 2026

Version testée : branche `claude/project-thread-p2yi9f`, export Web Godot 4.3, Chromium desktop
1280 × 720 (rendu WebGL logiciel), souris et clavier, piloté par `tests/acceptation/pilote_chrome.js`.
Graine 777 tapée dans les réglages de l'écran titre, pour rejouer la même carte (Town Center en
104, 125 ; quatre grottes). Chargement en moins de 15 s, aucune erreur dans la console (seulement
les avertissements de performance du rendu logiciel). Captures dans `/mnt/project-files/recette-sprint15/`.
Chaque défaut trouvé a été corrigé pendant la recette, le jeu réexporté et le point revu
(voir « Défauts trouvés et corrigés »).

## Niveau A — tests automatiques : 1 260 / 1 260 ✅

Passe complète sur la version finale : **54 fichiers, 1 260 vérifications, 0 échec**, en passe
normale comme en passe lente (`--max-fps 20`). Fichiers du sprint :

| Fichier | Vérifications |
|---|---|
| big_map (#130) | 15 / 15 ✅ |
| pathfinding (#131) | 21 / 21 ✅ |
| map_gen (#132) | 21 / 21 ✅ |
| caves (#133) | 33 / 33 ✅ |
| camps (#135) | 22 / 22 ✅ |
| mini_map (#134) | 20 / 20 ✅ |
| narrator, encyclopedia, construction | ✅ (textes et menu revus pendant la recette) |

## Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| B1 Grande carte (#130 #132) | Pays de 576 m : forêts en massifs avec trouées, clairières, bosquets dans les prés, collines plus claires, groupes de rochers. De loin (`08-loin.png`), la vue montre forêts, prés, une grotte et ses rochers, les pastilles des sangliers ; la mini-carte situe la vue. Graine 777 rejouée deux fois : même carte. | ✅ |
| B2 Fluidité (#130) | F9 affiche « N images/s (objectif 60) ». Voir « Fluidité » plus bas : le rendu logiciel de la recette ne dit rien de vrai sur un vrai navigateur. Le narrateur « Le jeu peine… » s'affiche bien après 15 s sous 60 % (`31-fps-depart.png`). | ✅ (mesure réelle à faire, voir plus bas) |
| B3 Déplacements (#131) | Un villageois envoyé par la mini-carte vers l'ouest, au-delà de la forêt : il part, son point blanc avance sur la mini-carte (`22-ordre-minicarte.png`, `23-minicarte-trajet.png`). | ✅ |
| B4 Grottes (#133) | Clic sur la mini-carte : la vue se rend à la grotte la plus proche (`05-minicarte-grotte.png`). Colline de roche, entrée sombre, rochers de pierre autour, un sanglier couché devant l'entrée, les autres hors du cadre (`17-lair.png`). Après correction (point 1), le narrateur présente la grotte et sa meute. Trois villageois envoyés dedans : refus, toast « Une meute vit dans cette grotte » et narrateur (`19-grotte-refus.png`). Fiche de la grotte : « une meute de 3 sangliers », « 0 / 20 personnes », « Faire sortir (0) » grisé (`21-fiche-grotte.png`). L'abri dans une grotte libre n'a pas été joué (toutes les grottes de cette carte ont une meute) : couvert par `test_caves`. | ✅ |
| B5 Camps (#135) | Menu « Construire » : « Camp de bûcheron en bois · 100 bois » et « Camp de mineur en bois · 100 bois ». Camp de bûcheron posé au bord du bois, bâti par trois villageois en une trentaine de secondes (`13-chantier2.png`, `14-camp.png`). Clic droit sur un pin voisin : les bûcherons coupent et déposent au camp, 330 bois en 45 s (`15-recolte-camp.png`). Après correction (point 2), « Le chantier du camp de bûcheron est posé » (`35-chantier-du-camp.png`). | ✅ |
| B6 Mini-carte (#134) | En bas à droite, en losange, tournée comme la vue : prés, forêts, arbres, rochers, points blancs des villageois, rouges des sangliers, cadre blanc de la vue (`04-depart.png`). Clic : la vue s'y rend, dans les deux sens. Clic droit avec un villageois sélectionné : il y part. Touche M : cachée, puis remontrée. L'encadré du narrateur glisse à gauche pour ne pas la couvrir. Après correction (point 4), elle reste au-dessus de la barre d'aide sur deux lignes. | ✅ |

## Défauts trouvés et corrigés pendant la recette

1. **Une meute de grotte présentée comme une meute d'arbre.** En arrivant devant la grotte, le
   narrateur disait « Une meute de sangliers vit autour de cet arbre », puis présentait la
   grotte. Pour une meute de grotte, seul le texte de la grotte reste.
2. **« Le chantier de le camp de bûcheron ».** Les textes écrits « de {bâtiment} » donnaient « de
   le » au masculin (aussi « l'entretien de le Town Center »). Nouvelle valeur `{du_batiment}` :
   « du camp », « de la maison », « de l'écurie ».
3. **Menu « Construire » sous la barre d'aide.** Avec les deux camps, le menu en deux colonnes
   débordait sous la fiche d'un villageois seul et cachait le bouton Menu (`22-ordre-minicarte.png`).
   En deux colonnes, les bâtiments sans version pierre se rangent maintenant deux par ligne ; s'il
   ne tient toujours pas, le menu se met à droite de la fiche (`34-menu-a-cote.png`). Le défaut
   noté au sprint 14 (menu sous l'encadré du narrateur) disparaît du même coup.
4. **Mini-carte sur la barre d'aide.** Quand la ligne d'aide passe sur deux lignes (villageois
   sélectionnés), la mini-carte la chevauchait de quelques pixels. Elle remonte maintenant avec
   la barre.

## Fluidité

Le rendu de la recette est logiciel (pas de carte graphique) : il dit peu de chose de la vraie
fluidité. Mesures dans les mêmes conditions, vue de départ :

| Version | Images/s (F9) |
|---|---|
| `main` (sprint 14, carte de 96 m, la moitié de l'écran hors carte) | 27 |
| Sprint 15 (carte de 576 m, sol sur tout l'écran) | 14 à 16 (16 sans la mini-carte) |

Hors rendu, sans affichage, une image coûte autant aux scripts qu'au sprint 14 (environ 7 ms),
malgré 18 000 objets au lieu de 1 600 : l'index spatial, les personnages endormis hors de l'écran
et le vent limité à l'écran tiennent la charge. L'écart vient du rendu logiciel, qui peint tout
l'écran (sol, herbe, forêts) au lieu d'une moitié de carte. **À vérifier sur un vrai appareil :
F9 dans la partie, sur ordinateur et sur téléphone** (objectifs 60 et 30). Si le téléphone ne
suit pas, `resources/carte.cfg` permet de passer à 128 × 128 sans toucher au code.

## Reste à savoir

- Toutes les grottes de la graine 777 ont une meute (6 meutes, 4 grottes) : un joueur doit
  chasser une meute avant de trouver un abri. Faut-il des grottes libres dès le départ ?
- Les grands arbres au bord de la zone libre du départ passent devant le Town Center
  (`09-village.png`) : rien ne pousse à moins de 21 m de son centre, mais un chêne de 20 m le
  chevauche à l'image. La transparence le rend lisible ; à élargir si le PO le souhaite.
- Le jeu en ligne ne garde pas la graine d'une session à l'autre (choix du sprint) : la noter
  pour la rejouer.

## Non vérifié en jeu

Abri dans une grotte libre et « Faire sortir » avec des humains dedans ; camp de mineur en
usage ; camp détruit ; tap au doigt sur la mini-carte : couverts par `test_caves`, `test_camps`
et `test_mini_map`.

## Valeurs 🟡 à valider par le PO

- Carte : 192 × 192 tuiles ; forêts 27 % de la carte (82 % d'arbres dans un massif), collines
  12 %, 3 groupes d'or et 3 de pierre de 4 à 7 rochers pour 100 × 100 tuiles ; départ équitable
  (rien à moins de 21 m, un bois entre 27 et 45 m, or et pierre entre 36 et 60 m) ; 6 meutes,
  8 lapins, 6 cerfs.
- Grottes : une pour 100 × 100 tuiles, à 90 m au moins du Town Center, 6 à 10 rochers autour,
  20 places.
- Camps : 100 bois, 200 PV, 9 m de côté, 50 s de travail pour un villageois seul ; conseil du
  narrateur après 45 m de trajet.
- Fluidité : objectif 60 images/s sur ordinateur, 30 sur mobile ; avertissement après 15 s sous
  60 % de l'objectif.
- Mini-carte : 240 pixels de large à la souris, 300 au doigt.
