# Journal des sprints

Ce qui a été livré, sprint par sprint, avec les détails techniques de l'époque, les valeurs proposées et les points à surveiller. On y cherche **pourquoi** une chose est faite ainsi. Pour savoir où en est le projet, lire la [passation](../HANDOFF.md) ; pour savoir comment marche le jeu, les [pages du jeu](../README.md).

## Les fichiers

| Période | Fichier |
|---|---|
| 14 au 16 décembre 2026 | [Sprints 10 à 15](sprints-10-a-15.md) : construction, monde vivant, vie des personnages, échelle, grande carte |
| 16 au 17 décembre | [Sprints 16 à 18](sprints-16-a-18.md) : la V1, l'audit de lisibilité, le confort |
| 18 au 19 décembre | [Sprints 19 à 21](sprints-19-a-21.md) : apocalypses, camp ennemi, sorcière de la forêt |
| 19 et 20 décembre | [Nouveau style et son](nouveau-style-et-son.md) : redessin complet, musique, écran titre, séisme, mode Cataclysme |
| 20 au 22 décembre | [Catastrophes et savoir](catastrophes-et-savoir.md) : tornade, météorites, eau, tsunami, bibliothèque, forge, charte de l'interface |
| 22 au 25 décembre | [Marine et Histoire](marine-et-histoire.md) : pêche, bateaux, marché, archers, mode Histoire, fluidité, sprint pilote |
| 25 et 26 décembre | [Sprints 24 à 26](sprints-24-a-26.md) : palissade, observatoire, monnaie, démarches, cours et impôts |
| 26 décembre | [Sprint 27](sprint-27.md) : la documentation |

Les sprints 5 à 9 (12 au 14 décembre) n'ont pas de récit : le détail est dans leurs tickets et leurs PR.

## Ajouter une entrée
À la fin de chaque sprint ou de chaque chantier hors sprint : un fichier `sprint-N.md` (ou le nom du chantier), une ligne dans les deux tableaux de cette page, et la mise à jour de la passation. L'entrée dit ce qui est livré, les valeurs 🟡 choisies par Claude, les points à surveiller et la suite. Un point qui reste vrai après le sprint va aussi dans la [passation](../HANDOFF.md#points-à-surveiller).

## Tous les sprints et chantiers

| Sprint | Contenu | État |
|---|---|---|
| 5 — Corrections du jeu en ligne | #33, #34, #35, #36, #63 | ✅ fusionné |
| 6 — Socle des personnages et combat | #37, #38, #39, #40, #61, #62 | ✅ fusionné |
| 7 — Récits et encyclopédie | #82, #83, #84 | ✅ fusionné |
| 8 — Le sanglier | #41, #42, #43, #52 | ✅ fusionné (PR #100) |
| 9 — Dégâts visibles | #44, #45 | ✅ fusionné (PR #101) |
| 10 — Construction et artisan | #53, #90, #70, #54, #55 | ✅ fusionné (PR #113) |
| 11 — Armée | #46, #47, #114, #115 | ✅ fusionné (PR #118) |
| 12 — Monde vivant | #57, #51, #58, #72, #97 | ✅ fusionné (PR #122) |
| 13 — La vie des personnages | #120, #121, #64, #65, #68, #66, #67, #71, #69, #89, #88 | ✅ fusionné (PR #123) |
| 14 — À l'échelle | #124, #125, #126, #136, #127, #128, #129 | ✅ fusionné (PR #138) |
| 15 — La grande carte | #130, #131, #132, #133, #135, #134 | ✅ fusionné (PR #139) |
| 16 — Une vraie partie (V1) | #56, #79, #145 | ✅ fusionné (PR #154) |
| Corrections après le sprint 16 | #141, #142, #144 (PR #143) ; #155, #156 (PR #157) | ✅ fusionné |
| 17 — Première partie (V1) | #146, #147, #148, #149, pillard | ✅ fusionné (PR #164) |
| **18 — Finitions V1** | #150, #151, #152, #153, entraide, retours du premier test (bords, double-clic, écran 2K, couleurs, ferme, métier, souches) | ✅ fusionné (PR #165) |
| **Audit de la V1 — lisibilité** | #166 à #179 (14 tickets, milestone 17) | ✅ fusionné (PR #180) |
| Session de test V1 | une partie de chaque mode par la partenaire du PO | ✅ retours traités au sprint 18 |
| **Confort** (après la V1) | #117, #119 (#159 déjà livré) | ✅ fusionné (PR #181) |
| **19 — Apocalypses** | #60, #74, #78 (la sorcière ; l'observatoire attend la recherche, #85) | ✅ fusionné (PR #182) |
| **20 — Le camp ennemi** | #80 (le mode Conquête) | ✅ fusionné (PR #185) |
| **21 — La sorcière de la forêt** | #183 (choisi par le PO le 19/12, avant la recherche) | ✅ fusionné (PR #186) |
| **Nouveau style (1) — personnages et animaux** | villageois (PR #190, fusionnée) ; artisan, soldat, sorcière, chevalier et animaux redessinés, échelle 1 (sans ticket, PR #191) | ✅ fusionné (PR #191) |
| **Nouveau style (2) — les bâtiments** | les 14 bâtiments et leurs états, à la taille de l'emprise, échelle 1 (sans ticket, PR #192) | ✅ fusionné (PR #192) |
| **Nouveau style (3) — l'environnement** | sol, arbres « sucettes » par taille, ressources, grotte, nuages, saisons, météo, nuit, ciel et minicarte en pastel, échelle 1 (sans ticket, PR #194) | ✅ fusionné (PR #194) |
| **Retouches de l'environnement** | « couleurs vives » adoucies pour garder les pastels (sans ticket) | ✅ fusionné (PR #195) ; dosage franc du 22/12 (PR #235, #238) |
| **Icônes d'action et têtes de loin** | icônes de la cible plutôt que de l'outil, têtes en médaillon au dézoom, humains et animaux (sans ticket) | ✅ fusionné (PR #198) |
| **Écran titre animé** | carte vivante survolée par une caméra de drone derrière le menu, premier point de la charte graphique (sans ticket) | ✅ fusionné (PR #202) |
| **Jumelles** | le bouton des inactifs devient des jumelles : retrouver ses personnages par métier (sans ticket) | ✅ fusionné (PR #202) |
| **Défense du village** | les soldats accourent quand un bâtiment est attaqué (décision 85) | ✅ fusionné (PR #202) |
| **Petits défauts d'interface** | #187 Échap ferme les Réglages, #188 fenêtre « Nouvelle partie » sans vide, #189 molette (pas un défaut du jeu) | ✅ fusionné (PR #202) |
| **Musique et bruitages 8 bits** | sons fabriqués par du code, musique qui suit la partie, 8 bruitages, volumes (#59, décision 86) | ✅ fusionné (PR #204) |
| **Érable roux et plumet** | une sixième espèce d'arbre aux quatre saisons ; un plumet rouge au chevalier dans son médaillon de loin (sans ticket) | ✅ fusionné (PR #203) |
| **Jumelles : le total, et survivants visibles dans les ruines** | chiffre des jumelles = tous les personnages ; ceux à l'abri dans un bâtiment en ruine errent sur son sol (demande du PO du 21/12, sans ticket) | livré (PR #221), ✅ fusionné (PR #233) |
| **La faille remplie d'eau : une gorge** | une faille qui touche la mer ou un lac se remplit et devient une gorge (demande du PO du 21/12, sans ticket) | livré (PR #222), ✅ fusionné (PR #233) |
| **La digue est un mur** | plus personne ne traverse une ligne de digues, même en escalier (sans ticket) | livré (PR #236), ✅ fusionné (PR #238) |
| **La charte dans toute l'interface** | les écrans de la partie habillés comme l'accueil : voile prune sur la carte, parchemin pour les fenêtres (décision 92, sans ticket) | livré (PR #231), ✅ fusionné (PR #233) |
| **Zoom et coucou sur le personnage choisi** | un clic ou un tap sur un seul personnage : la vue zoome sur lui, il fait coucou de la main (décision 93, sans ticket) | livré (PR #232), ✅ fusionné (PR #233) ; babil et dézoom centré (PR #234), ✅ fusionné (PR #238) ; plus rapides (PR #246), ✅ fusionné (PR #251) |
| **Des coups d'outils expressifs** | hache, marteau, épée et pioche : élan, traînée, impact et éclat de bande dessinée (décision 94, sans ticket) | livré (PR #237), ✅ fusionné (PR #238) |
| **Les dessins qui manquaient** | le chevalier fait coucou depuis sa selle ; le métal céleste porté et sa pastille ont leurs dessins, au lieu de ceux de l'or (22/12, sans ticket) | ✅ fusionné (PR #244) |
| **L'anneau de sélection affiné** | un trait d'or en pixel art, aux pixels de la même taille que ceux des dessins ; il épouse la coque des bateaux et tourne avec elle (retour du PO du 22/12, sans ticket) | livré (PR #250), ✅ fusionné (PR #251) |
| **L'or, la pierre et le marché** | rochers doublés et isolés loin de la ville (décision 100), marché simple (décision 101, sans ticket) | livré (PR #249), ✅ fusionné (PR #251) |
| 22 — Recherche et développement | #85 bibliothèque et techniques (PR #219) ; #86 forge (PR #220) ; #77 livré | livré, ✅ fusionné (PR #233) |
| **23 — Pêche et marine** | #223 bateaux et rive, #224 pêche à la ligne, #225 port de pêche et barque, #226 chantier naval et transport, #227 navire de guerre, #229 tempête et tsunami en mer, #228 deux îlots au large | livré (PR #245), ✅ fusionné (PR #251) |
| **Les archers** | #247 flèches en cloche communes, #248 l'archer (décision 102) | ✅ fusionné (PR #253) |
| **Le mode Histoire** | une ville déjà bâtie, et l'aventure d'Ewen, « le jeune guerrier », en dix quêtes (décisions 103 et 104) | ✅ fusionné (PR #257) |
| **Le raid par la mer** | #230 vagues en barques, port du camp ennemi (décision 105) ; tous les bateaux s'évitent (décision 106) | ✅ fusionné (PR #257) |
| **La flèche du tutoriel en rouge** | une flèche rouge bordée d'or, en pixel art, avec un reflet qui passe (demande du PO du 22/12, sans ticket) | ✅ fusionné (PR #257) |
| **La fluidité d'une grande ville** | #259 le mode Histoire saccadait sur le téléphone du PO : trois calculs allégés, rien ne change à l'écran | ✅ fusionné (PR #260) |
| **Mode Histoire : vue reculée et vitesse rapide** | #261 la vue montre Ewen et son but (décision 107), l'assaut passe seul au bâtiment suivant, plus d'arrêt d'une demi-seconde | ✅ fusionné (PR #262) |
| **Mode Histoire : le coucou d'Ewen** | #264 à chaque nouvelle quête, la vue revient sur Ewen, qui fait coucou, puis recule (décision 108) | ✅ fusionné (PR #265) |
| **Mode Histoire : Bao, le chiot d'Ewen** | #266 il suit Ewen partout, dans les récits aussi (décision 109) | ✅ fusionné (PR #265) |
| **Mode Histoire : bannières et victoire** | #267 la bannière n'est prise qu'à son pied, une musique à chaque quête réussie, Bao saute sur les gens (décision 110) | ✅ fusionné (PR #268) |
| **Mode Histoire : chapitre 2, quêtes 1 et 2** | #269 le retour de l'armée, l'arrivée de Kevin, le refus d'Ewen (décisions 111 et 112) | ✅ fusionné (PR #272) |
| **Mode Histoire : le monde ouvert** | #270 un lieu, une carte et une sauvegarde ; la carte du monde ; Port-Héron (décision 113) ; suite : les quêtes 3 à 11 (#269) | ✅ fusionné (PR #274) |
| **Mode Histoire : chapitre 2, quêtes 3 et 4** | #269 la digue sur la plage, le débarquement | ✅ fusionné (PR #275) |
| **Mode Histoire : chapitre 2, quêtes 5 à 8** | #269 Corentin à l'hôpital, l'îlot aux pierres (troisième lieu du monde), la ville pillée, la sorcière ; trois bulles de l'audit dans la quête 1 | ✅ fusionné (PR #280) |
| **Mode Histoire : Ewen devient plus fort** | huit niveaux gagnés avec les quêtes, trois au chapitre 1 (décisions 114 et 116) ; suite : les niveaux des chapitres suivants | ✅ fusionné (PR #279) |
| **Mode Histoire : chapitre 2, quêtes 9 à 11** | #269 le duel sur le second îlot, la digue en rond et le tsunami, « S'il te plaît » et le départ pour Port-Héron ; le chapitre 2 est complet ; suite : le chapitre 3 (#278) | ✅ fusionné (PR #281) |
| **Le vent et les chevaux** | les draps de l'hôpital et l'étendard de la caserne (village et pillards) flottent au vent, les deux chevaux de l'écurie hochent la tête, clignent des yeux et couchent l'oreille (demande du PO du 24/12, sans ticket) ; `BuildingMotion`, `make_motion.py`, `test_building_motion` | ✅ fusionné (PR #282) |
| **Sprint pilote** | #207 « Poser » et « Annuler » bien visibles au doigt, #285 limon fertile et #286 coquillages après un tsunami ; enchaînés par une tâche planifiée (#287, décision 117) | ✅ fusionné (PR #291) |
| **24 — Défendre et prévoir** | #193 la palissade du village et sa porte, #78 l'observatoire et son astronome, #48 la marche animée avec une charge (#292, décisions 118 et 119) | ✅ fusionné (PR #294) |
| **25 — Ranger et commercer** | #91 (première tâche) les dessins rangés par civilisation, #87 (première partie) la monnaie et le marchand de passage, #59 (en partie) les sons de la nature (#297, décision 120) | ✅ fusionné (PR #302) |
| **Les ruines et l'intellectuel** | #276 les dessins des ruines du peuple ancien et leur écriture ; l'intellectuel, qui étudie cent fois plus vite (décisions 121 et 122) | ✅ fusionné (PR #277) |
| **Poissons et courbes lisses** | les bancs de poissons en pixel art, les derniers traits lisses remplacés (sans ticket) | ✅ fusionné (PR #295) |
| **Mode Histoire : retouches** | la bannière sous un buisson (PR #293), un cadre de quête plus petit (PR #296), Ewen visible devant la forge (PR #305), le jeu qui se figeait à « Trois marées » (PR #306) | ✅ fusionné |
| **Sprint graphisme** | #298 les listes qui défilent au doigt, #299 les exercices d'entraînement, #300 les démarches (#301) | ✅ fusionné (PR #303) |
| **26 — Prix et impôts** | #87 (deuxième partie) le cours de l'offre et de la demande, les impôts (#314, décision 123) | ✅ fusionné (PR #315) |
| **27 — Documentation** | #307 à #312 : erreurs corrigées et contrôle automatique, passation courte et journal, architecture, fonctionnalités, mode Histoire, README et recette (#313) | [Sprint 27](sprint-27.md) |

La PR #98, doublon d'un correctif déjà dans `main`, a été fermée à la demande du PO.

## Le fil des choix, de la V1 au 22 décembre
La **V1** « Edge of Empire » est en ligne (sprint 18, PR #165), avec les corrections de l'audit de la V1 (PR #180, #166 à #179). La mesure F9 sur l'ordinateur du PO donne environ 50 images/s : on garde la carte de 192 × 192 ; pas de mesure sur téléphone pour l'instant ; l'horloge suit le temps réel (point 17 de l'audit). Après la V1, le PO a choisi un petit sprint **« Confort »** (#117, #119 ; fusionné, PR #181), puis le sprint 19, **« Apocalypses »** (#60, #74, #78 ; fusionné, PR #182), puis le sprint 20, **« Le camp ennemi »** (#80 : le mode Conquête ; fusionné, PR #185). Le PO a ensuite choisi la **sorcière de la forêt** (#183) comme sprint 21 (fusionné, PR #186), avant la recherche. Le même jour, il a choisi un **nouveau style graphique** (décors façon Pop'n TwinBee, personnages façon Chrono Trigger, [direction artistique](../12-direction-artistique.md)) : le villageois est redessiné (PR #190, fusionnée), puis tous les humains et les animaux (PR #191), puis tous les bâtiments (PR #192), puis l'environnement : sol, arbres, ressources, nuages, météo, ciel et minicarte (PR #194). Le même jour, la **musique et les bruitages en 8 bits**, fabriqués par du code (#59, décision 86, PR #204). Le 20/12, le PO a demandé de finir d'abord le mode Cataclysme (décision 89) : la tornade (#75, livrée), puis la pluie de météorites et le métal céleste (#77, livrés), puis l'eau sur la carte (#73, livrée le 21/12, décision 90 : la mer sur un bord et des lacs), puis le tsunami et la digue (#76, livrés le 21/12) : le mode Cataclysme est complet. Le 21/12 aussi, toute l'interface de la partie suit la charte graphique de l'accueil (décision 92). Le 21/12 encore, la recherche et développement : la bibliothèque et l'arbre des techniques (#85), puis la forge du métal céleste (#86) ; une PR par nouveauté (décision 91). Le soir du 21/12, à la demande du PO, les six PR ouvertes (#219 recherche, #220 forge, #221 jumelles, #222 gorge, #231 charte, #232 zoom et coucou) sont regroupées dans une seule PR de fusion (PR #233, fusionnée). Le 22/12, quatre retouches suivent : le babil et le dézoom du coucou (#234), un dosage franc des couleurs vives (#235), la digue devenue un mur (#236) et les coups d'outils expressifs (#237, décision 94), regroupées à leur tour dans une seule PR (PR #238, fusionnée). Le 22/12 enfin, le PO a lancé le **sprint 23, « Pêche et marine »** (décisions 97 et 98) : livré, avec les deux îlots (#228) auxquels il a dit oui le même jour (décision 99). Le soir du 22/12, le sprint 23 (#245), l'anneau de sélection (#250), le zoom plus rapide (#246) et l'or, la pierre et le marché (#249) sont regroupés dans une seule PR, essayée dans Chromium (voir « Le regroupement du soir du 22/12 » ; PR #251, fusionnée). Le même soir, les **archers** et leurs flèches en cloche (#247, #248, décision 102 ; PR #253, fusionnée), puis le **raid ennemi par la mer** (#230, décision 105).
