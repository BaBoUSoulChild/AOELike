# Résultats des tests d'acceptation — sprint 17 « La première partie » — 17 décembre 2026

Version testée : branche `claude/project-thread-t71qx8`, export Web Godot 4.3, Chromium desktop
1280 × 720 (rendu WebGL logiciel), souris et clavier, piloté par `tests/acceptation/pilote_chrome.js`.
Le tutoriel joué en entier deux fois (jusqu'à l'écran de victoire, puis les trois premières étapes
sur la version finale), une partie de Survie jusqu'à la première vague (F10). Captures choisies
dans le dossier `recette-sprint17` des fichiers du projet.
Chaque défaut trouvé a été corrigé pendant la recette, le point rejoué et revu
(voir « Défauts trouvés et corrigés »).

## Niveau A — tests automatiques : 1 629 / 1 629 ✅

Passe complète sur la version finale : **69 fichiers, 1 629 vérifications, 0 échec**, en passe
normale comme en passe lente (`--max-fps 20`). Fichiers du sprint :

| Fichier | Ce qu'il vérifie |
|---|---|
| pause | P, Échap, le bouton, le menu ; rien ne bouge ; encyclopédie et chronique ; bandeau par-dessus les fiches |
| idle | le compte des inactifs, le bouton grisé, la touche virgule, le narrateur |
| start_stock | 200 bois et 200 nourriture, le villageois à 50 nourriture |
| raider | la fiche du pillard ; trois villageois et un soldat le battent |
| tutorial, tutorial_quit | les six étapes, la flèche, le cadre, « Il manque encore … », « Passer », « Quitter », le narrateur, « Rejouer » |
| tutorial_screen | la flèche sur un écran de navigateur 1280 × 720, fiche et menu ouverts |
| waves, encyclopedia, narrator | vagues de pillards, articles et textes |

## Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| B1 Pause (#146) | P en pleine partie : bandeau « Pause » en haut au centre, « P ou Échap : reprendre · L'encyclopédie et la chronique restent ouvertes », bouton « ▶ Reprendre » en bas (`10-pause.png`). Échap relance. Le menu ouvert met en pause, le cadre du tutoriel s'efface derrière lui. Le bandeau passait d'abord sous la fiche et le menu Construire (point 7). | ✅ |
| B2 Villageois inactifs (#147) | Portrait et « 3 » au bout du bandeau des ressources au départ, grisé à « 0 » quand tous travaillent. Touche virgule : Tifenn, puis Gwenola, puis Katell sélectionnées tour à tour, la vue centrée sur chacune (`11-touche-virgule.png`). Narrateur « Un villageois n'a plus rien à faire… touche virgule ». | ✅ |
| B3 Départ (#148) | Survie : 200 bois, 0 pierre, 0 or, 200 nourriture (`12-survie-depart.png`). Town Center : « Produire villageois (50 nourriture) » ; la nourriture baisse, pas le bois (`03-tuto-villageois.png`). | ✅ |
| B4 Pillard | F10 : « La vague 1 sur 5 arrive par l'est », narrateur « …avec 1 pillard » (`13-vague-pillard.png`). Le pillard frappe un villageois ; ordre d'attaque donné quelques secondes plus tard aux trois : il en tue deux, la troisième, peureuse, se réfugie dans le Town Center (`14-pillard-combat.png`, `15-pillard-fin.png`). Mesuré ensuite dans le jeu (24 combats, `test_raider` refait à la main) : trois villageois envoyés dessus au premier coup gagnent 8 fois sur 8 (2 survivants en moyenne), envoyés avant 8 sur 8 (2,25) ; sans ordre, 0 sur 8 : les villageois ne viennent pas en aide à celui qu'on attaque. La valeur choisie par le PO tient ; la réaction du village, elle, est à discuter (voir « À noter »). | ✅ (avec remarque) |
| B5 Tutoriel (#149) | Écran titre : « Apprendre à jouer », « Encyclopédie », « Réglages » sous « Jouer » (`01-titre.png`), phrase dorée au premier lancement. Six étapes jouées à la souris : la flèche sur un villageois, puis sur un buisson (`02-tuto-baies.png`), le Town Center et le cadre doré sur « Produire villageois » (`03-tuto-villageois.png`), un arbre (`04-tuto-arbre.png`), « Maison en bois » (`05-tuto-maison.png`), « Il manque encore 55 bois » (`06-tuto-il-manque-du-bois.png`), « Caserne en bois » (`07-tuto-caserne.png`), la caserne puis « Produire soldat » (`08-tuto-soldat.png`), écran « Victoire ! » en 9 minutes, « Mode : Apprendre à jouer » (`09-tuto-victoire.png`). Chaque étape se valide toute seule, toast « Étape réussie : … ». Le narrateur ne parle que des étapes. | ✅ |

## Défauts trouvés et corrigés

1. **Écran titre trop haut.** Le bouton « Apprendre à jouer » et sa phrase poussaient « Réglages » hors des 720 px. Une rangée sous « Jouer » : « Apprendre à jouer », « Encyclopédie », « Réglages ».
2. **Le symbole ⏸ absent de la police web** (un carré vide). Le bouton et le bandeau disent « Pause ».
3. **Le cadre du tutoriel caché** sous la fiche et le menu Construire, et sur l'horloge. Il est en haut à droite, sous l'horloge, par-dessus les panneaux ; les toasts passent dessous ; il s'efface derrière l'encyclopédie, la chronique, le menu et l'écran de fin.
4. **La flèche du tutoriel ambiguë ou cachée.** Elle montrait le vide transparent au-dessus d'un buisson (l'arbre voisin), une cime sous le narrateur, un buisson sous le bouton « Carte ▾ » ou derrière le feuillage d'un arbre, le Town Center sous le menu. Elle se pose maintenant au milieu de la zone cliquable (un clic droit sous la pointe vise bien la ressource, même au plus haut du rebond), jamais sous l'interface ni sur un toast ; s'il le faut, la vue se déplace une fois pour poser la cible dans un coin libre.
5. **La caserne trop chère sans explication.** Après la maison il reste 170 bois, la caserne en coûte 225 : le bouton était grisé et le cadre doré l'entourait quand même. La consigne dit « Il manque encore 55 bois : attendez que vos villageois en rapportent, ou envoyez-en d'autres récolter. » et la flèche montre un arbre ; la phrase s'en va dès qu'il y a assez de bois.
6. **Des lapins pendant le tutoriel** (toast « Des lapins arrivent par le bord de la carte » à la tombée de la nuit). Pas d'arrivées d'animaux pendant le tutoriel.
7. **Le bandeau « Pause » sous les panneaux**, presque invisible fiche et menu ouverts. Il passe par-dessus les fiches, le menu Construire et le cadre du tutoriel, et s'efface derrière l'encyclopédie et la chronique.
8. **« Rejouer cette carte » à la fin du tutoriel** lançait une partie de Survie. Il relance le tutoriel sur la même carte.

## À noter (pas corrigé, pour le PO)

- **Le village ne se défend pas tout seul.** Un pillard qui frappe un villageois n'attire pas les autres : ils continuent leur travail ou, peureux, vont s'abriter. Sans ordre de la joueuse, le pillard les tue un par un (0 victoire sur 8). Avec un ordre au premier coup, les trois gagnent toujours. C'est le comportement d'avant le sprint ; une piste : les villageois courageux tout proches viennent en aide. À décider pour un prochain sprint.
- Les toasts, poussés sous le cadre du tutoriel, recouvrent parfois le haut de la mini-carte pendant leurs 30 secondes.
- La cueillette paraît très rapide au début (« +30 nourriture déposée » plusieurs fois en une minute) : à surveiller avec le nouveau départ à 200 nourriture.

## Hors périmètre

Le tutoriel au doigt (V1 sur ordinateur, téléphone en bêta ; consignes et flèches au doigt vérifiées par `test_tutorial`). Une partie de Survie jouée jusqu'au bout (couverte par `test_waves`).
