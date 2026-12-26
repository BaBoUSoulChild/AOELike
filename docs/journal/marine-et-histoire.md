# Journal du 22 au 25 décembre : pêche, marine, archers, mode Histoire

Ce journal raconte ce qui a été livré à l'époque : un chiffre ou un nom de fichier peut avoir changé depuis. L'état du jour est dans la [passation](../HANDOFF.md) et dans les [pages du jeu](../README.md). Retour au [journal](README.md).

## Sprint 23 : Pêche et marine (22/12, décisions 97 et 98)
Ordre suivi : #223, #224, #225, #226, #227, #229, puis #228 (oui du PO le 22/12, décision 99).

### Ce qui est livré
- **#223 Socle** : `Marine` (`scripts/marine.gd`, un seul par partie, `Marine.current`) tient les plans d'eau, les ports, les bateaux, les ordres et la fiche (`scenes/ui/boat_panel.gd`). `Boat extends Unit` (`scenes/entities/boat.gd`), fiches dans `classes.cfg` (`famille = "bateau"`). `PathGrid.sea` est la grille inverse de `PathGrid.current`. `Port extends Building` : `side` (le côté de l'eau), `quay`, `berths`. Clé `rive = true` dans `batiments.cfg` ; `Marine.site_side()` dit si une place convient, `snap_site()` cale le fantôme.
- **#224 Pêche à la ligne** : `Shoal extends ResourceNode` (`scripts/shoal.gd`, `carte.cfg [bancs]`), dans une couche « Bancs » sous les personnages ; geste `UnitAnimations.FISH` (`make_humans_v2.py`, outil `rod`), `FishingLine` trace le fil depuis `Villager.ROD_TIPS` (à recopier si les poses changent, affiché par `--coups`).
- **#225 Barque** : `FishingBoat` (banc, filet, port, et recommence). **#226 Chantier naval** : technique `construction_navale`, réparation à quai (`Marine._repair`). **#227 Navire de guerre** : `WarShip`, l'attaque est multipliée par les soldats à bord ; les volées sont tracées par `_draw`.
- **#229** : `Marine._storm` (`meteo.cfg [mer]`), `Marine.tsunami_struck` (`apocalypses.cfg [tsunami]`), bateaux posés sur le sable aux signes. Un bateau de la côte qui survit est jeté à terre (`Marine._throw_ashore`, `Boat.strand`) ; ses occupants le repoussent (`Boat.push_to_sea`, `remise_a_l_eau` dans `classes.cfg`).
- **#228 Îlots** : `MapGen._choose_islands` / `_raise_islands` (`carte.cfg [ilots]`), `MapGen.on_island`. `PathGrid.find_lands` / `sundered` dit si la mer sépare deux points ; `Unit.is_cut_off` arrête qui voudrait traverser. La sauvegarde garde `ilots` ; sans la clé, la carte est tirée sans îlots. 500 d'or sur chacun (`or` × `or_quantite`, oui du PO le 22/12), indépendant du réglage des gisements du pays.
- **Dessins** : `make_boats.py` et `make_ports.py` ; `make_snow_v2.py` rejoue ce dernier. Zones de clic et foyers des ports affichés par le script, à recopier dans `Port.LOOKS`.
- **Récits** : narrateur, bulles et 7 articles sous le thème « La pêche et la mer ».
- **Menu « Construire »** : lignes resserrées quand il ne tient plus à l'écran.
- Tests : `test_boats`, `test_fishing`, `test_ships`, `test_marine_storms` ; aides communes dans `tests/marine_test.gd` (carte de 128 × 128, graine 777).

### Valeurs proposées (🟡, à régler en jouant)
Toutes celles des tickets, dans les fichiers cités. Choix de Claude à confirmer : voir « Pêche et marine » dans les questions ouvertes de `docs/11`.

- Recette : images et film dans `/mnt/project-files/recette-marine/` ; scénarios B dans `PLAN.md` ; résultats dans `RESULTATS-2026-12-22-sprint23.md`. Corrigé à la recette : les soldats à bord quittaient le navire pour défendre un bâtiment (`Human.can_attack` est faux à bord).

### Points à surveiller
- L'ennemi vient par la mer depuis le 22/12 (#230, « Le raid par la mer » plus bas).
- Les îlots ne sont que sur la grande carte ; les tests de la marine jouent sur 128 × 128, sans eux (`test_islands` joue sur 192 × 192).
- Idées posées dans la backlog à la demande du PO : flèches en cloche (#247), archers (#248).
- Les bateaux, les ports, la pêche et le marché sont dans l'atelier de dessin (22/12) ; les bateaux n'ont pas de tête en vue de loin (`LodLayer`), ils restent dessinés.
- Joué dans Chromium (port, barques, ligne, tsunami, sauvegarde) ; le chantier naval et ses navires ne l'ont pas été, le téléphone non plus.

## L'anneau de sélection (22/12)
- Retour du PO, capture d'un navire à l'appui : l'anneau est grossier à côté du dessin. C'était une petite image agrandie (jusqu'à 7 fois sous un bateau).
- Premier essai, un trait lissé : refusé par le PO (« ne pas casser la règle d'or du pixel art »). **Règle** : le crantage se voit à l'œil nu, et les pixels ont la taille de ceux des dessins ; jamais de trait lissé ni d'image agrandie.
- `SelectionRing` (`scenes/entities/selection_ring.gd` et `.gdshader`) calcule l'anneau pixel par pixel à sa vraie taille : trois tons d'or de la charte, bordure prune d'un pixel. Épaisseur de l'or 🟡 : `THIN` 3 pixels sous un personnage, `THICK` 5 sous un bateau ou un bâtiment. Il se resserre à l'apparition (0,18 s), même en pause, et ne calcule plus rien une fois posé.
- Tailles : `Unit.RING_RADIUS`, `Knight.RING_SCALE`, `Building.RING_RADIUS` (par tuile), `Boat.RING_BEAM` et `RING_MARGIN` (la coque vient de `coque`, `classes.cfg`). Les deux images et leur script ont disparu, de l'atelier aussi.
- Le rouge d'une cible, l'effacement après un ordre au doigt et la couleur gardée la nuit n'ont pas changé.
- Tests : `test_selection_ring`. Images et film : `/mnt/project-files/anneau-selection/`.

## Les poissons en pixel art (25/12)
- Retour du PO, capture de « Partir en mer » à l'appui : les poissons, un losange et un triangle tracés par le jeu, ne respectaient pas le style. Même règle que pour l'anneau : des dessins à l'échelle 1, jamais tournés.
- `make_shoal.py` écrit `fish_swim.png`, `fish_swim_small.png`, `fish_jump.png` et `fish_caught.png` (`assets/shared/fx/`), ajoutés à l'atelier. `Shoal.direction_row` choisit la ligne de la planche ; `Shoal.FLAT` doit rester égal à `FLAT` du script. Le banc tourne un peu plus large qu'avant, pour que les poissons se chevauchent moins ; la zone de clic n'a pas changé.
- Lot à part (un seul commit, qu'on peut annuler sans toucher aux poissons) : `Foam` (`scripts/foam.gd`) dessine les ronds des bancs, du bouchon, des bateaux arrêtés ou qui coulent, et le sillage ; le bouchon est posé sur des pixels entiers.
- Tests : `test_fishing`. Images et film : `/mnt/project-files/poissons-pixel-art/`.

## La chasse aux courbes lisses (25/12)
- Demande du PO : le fil de pêche se voyait lisse. **Règle** : plus de `draw_circle`, `draw_arc`, `draw_line`, `draw_polyline`, `draw_polygon` ni `Line2D` ; on passe par `Pixels` (`scripts/pixels.gd`) : `line`, `path`, `disc`, `ring`, `fill`, sur la grille du monde, en cases de 1 pixel (personnages) ou 2 (sol, eau, catastrophes). `test_pixels` échoue si un nouveau tracé lisse apparaît ; ses exceptions sont dans `ALLOWED`.
- Repris : fil et bouchon, flèches enflammées, failles et fissures, tornade, météorites et cratères, colonnes de fumée, poussières, lucioles, pluie, lueur du métal céleste, tracé de la digue, emprise d'un chantier, contour de la grotte, bannière et cercle « Objectif », médaillons de loin et pastilles d'action ; dans l'interface, visage d'humeur, cadran, mini-carte, marées, route de la carte du monde.
- **Faille** : ouverte, elle est peinte une fois dans une image (`Cracks._bake`, environ 35 ms sur la machine de test) au lieu de seize couches découpées à chaque image. Les 0,8 s de l'ouverture gardent l'ancien dessin. L'eau y avance dix fois par seconde.
- `Disc` a disparu, remplacé par `Pixels` (images de disques gardées, une par taille).
- Restent lisses, exprès : les polices et les coins ronds des panneaux et des bulles (la charte, § 12.7), les zones du débogage. Un dessin que le jeu penche (bateau sur la vague, arbre qui tombe) a encore ses pixels de travers.
- Images et film : `/mnt/project-files/courbes-lisses/`.

## L'or, la pierre et le marché (22/12, décisions 100 et 101)
- Constat (120 cartes, avant) : 3 200 or et 4 500 pierre par carte ; une ville, les recherches, 20 combattants et 3 navires demandent 2 165 or, 3 585 avec la forge et la moitié de l'armée à remplacer. Rien ne renouvelait l'or.
- Rochers à 100 (`carte.cfg [gisements] quantite`), filons du séisme compris. `MapGen._deposit_spot` : 120 m au moins (`distance_min`), loin du camp ennemi (`distance_camp`) ; `_fair_start` : 3 rochers de chaque vers 50 m. Ils ne sont plus retirés sous l'interface du départ, car ils sont comptés. Sur une petite carte, la distance est réduite (30 % du côté).
- Le départ reste jouable : trois villageois rapportent 110 or (de quoi finir une caserne et former 3 soldats) en moins d'une minute, et les 300 en moins de 2 minutes (4 cartes).
- Une partie enregistrée avant garde ses rochers et leurs quantités (vérifié avec une vraie sauvegarde de l'ancienne version).
- Marché : `Market`, `Trade` (cours commun, sauvegardé sous « marche »), boutons dans `BuildingPanel`, récits `marche_finie` et `echange`, article `marche`. L'atelier pixel art est à republier.
- Le menu « Construire » (19 lignes avec le marché) débordait de l'écran en 960 × 540 : lignes plus basses quand la place manque (`BuildMenu.set_compact`, le même code que la PR 245 ; avec les ports, 23 lignes tiennent).
- 🟡 Toutes les valeurs du marché ; 3 rochers au départ ; 120 m.

## Le regroupement du soir du 22/12 (PR #246, #245, #250, #249)
Les quatre PR intégrées dans cet ordre sur une branche partie de `main`. Les PR #245 (îlots) et #249 (gisements, marché) changeaient toutes deux la génération de la carte ; ensemble, trois tests tombaient :
- `MapGen._fair_start` : avec le tirage décalé par les îlots, un rocher du petit groupe du départ poussait à moins de `gisement_min` (42 m). `_grow_cluster(c, n, kind, lo, hi)` garde désormais l'amas dans l'anneau.
- `test_islands` : le départ équitable compte 3 rochers de chaque (décision 100), plus 4.
- `test_zoom_on_select` : avec le port, le chantier naval et le marché (20 lignes), le menu « Construire » passe sur deux colonnes sur l'écran des tests (960 × 960) et cachait le villageois du test au rectangle ; la vue glissait pour le montrer (`test_reveal_selection`, comportement voulu). Le villageois est posé plus à droite.
- Recette dans Chromium (export Web, 1280 × 720, Village paisible, carte de 192 × 192) : les deux îlots et les gisements isolés sur la mini-carte ; le chantier naval grisé au menu, infobulle « Il faut d'abord découvrir « Construction navale » » ; marché bâti (175 bois), échange de 80 nourriture contre 20 or, prix suivant 95, baisse dans 2 min ; un îlot visité (or, pierre, arbres) ; pas d'erreur du jeu dans la console. Le chantier naval bâti, le transport et le navire de guerre avec son anneau : captures du moteur sous Xvfb (pas dans le navigateur, faute de temps de jeu pour découvrir la technique). Images : `/mnt/project-files/regroupement-22-12/`.
- 🟡 À surveiller : sur un écran de 720 pixels de haut ou moins, le menu « Construire » est long (20 lignes) ; il tient en deux colonnes ou à côté de la fiche, mais couvre une bonne part de la vue.

## Les archers (#247, #248, 22/12, décision 102)

### Ce qui est livré
- **La volée** (`Volley`, `scripts/volley.gd`) : départ, cible, hauteurs, nombre de flèches, dégâts à l'arrivée. Sortie de `WarShip`, qui s'en sert avec les mêmes chiffres (`fire = true`). Un nœud trié par profondeur : chaque flèche (`Volley.Shaft`) est posée au point du sol qu'elle survole et dessinée plus haut. Un tireur de plus : `Volley.make(...)`, régler, `launch(parent)`.
- **L'archer** (`Archer`, `scenes/entities/archer.gd`, fiche `[archer]`) : `portee` suffit à `Unit` pour s'arrêter à distance ; la classe ajoute le tir, le couteau au contact, les cibles de l'autre côté de l'eau si elles sont à portée, et les bâtiments visés de loin.
- Navire de guerre : `equipage = ["soldat", "archer"]`, `tir_archer = 1.5` ; le pont montre des soldats, des archers ou les deux (`WarShip._look_state`, `make_boats.py`). Forge, jumelles, vue de loin, encyclopédie, narrateur, bulles, bruitages `arc` et `fleche`.
- Ennemis : des archers dans `vagues.cfg` et `camp_ennemi.cfg` (Normale et Difficile, à la place de pillards) ; le mode Facile, validé par le PO, n'a pas changé.

### Valeurs 🟡 (choix de Claude, à valider en jouant)
50 nourriture et 40 bois, 12 s ; 30 PV, attaque 5, 18 m, 1,8 s ; couteau 40 % ; 1,5 soldat à bord ; doses des vagues et du camp.

### Points à surveiller
- L'archer se paie sans or : si les armées d'archers dominent, monter le bois ou la cadence.
- Une flèche en l'air n'est pas enregistrée : après une reprise, l'archer tire la suivante.
- La palissade du joueur (#193) donnerait aux archers un poste de tir en bois.
- Atelier pixel art régénéré (`tools/pixel-editor/build.py`) : à republier après la fusion.
- Tests : `test_volley`, `test_archer`, `test_archer_sea`. Images et film : `/mnt/project-files/archers/`.

## Le mode Histoire (22/12, décisions 103 et 104)
Demande du PO : montrer tout le jeu à sa conjointe, en une fois ; tester une première version au plus tôt.
- `resources/histoire.cfg` : la carte (graine 344), la place de chaque bâtiment, les troupes, les bateaux, les métiers, les réserves, Ewen (`[heros]`), les consignes et les répliques des quêtes. Changer la graine oblige à revoir toutes les places.
- `scripts/story_village.gd` (`StoryVillage`) : pose la ville au départ, terminée, sans payer. Il ne sert plus ensuite : c'est une partie ordinaire, que la sauvegarde sait déjà garder.
- `scenes/entities/hero.gd` (`Hero extends Soldier`) : Ewen. `Health.floor_hp = 1` (il ne meurt pas), pas de fatigue ni de vieillesse, exempté de « pas son métier », jamais à la retraite. Dessin : `ewen` dans `make_humans_v2.py`, `make_far_heads.py` et `make_boats.py` ; blason et bannière : `make_crest.py`. Sauvegardé avec `"heros": true`.
- `scenes/ui/story_guide.gd` (`StoryGuide extends Tutorial`) : les quêtes. Chacune avance par moments (`phase()`), avec une consigne et une flèche (`_goal`) par moment ; `ASK_HERO` : Ewen n'est pas sélectionné alors qu'il le faut. `sends_to()` : au doigt, un tap sur le but est un ordre. `_run_help` : ceux qu'il aide lui parlent et l'imitent. `next()` donne ce qu'il faut à la quête suivante quand on passe. `Tutorial` a gagné des points d'appui (`texts()`, `tale_prefix()`, `lets_tell()`, `progress_note()`, `step_title()`).
- Ajouter une quête : son nom dans `etapes`, sa section (titre, une consigne par moment à la souris et au doigt, répliques), son récit `[narrateur.histoire_<quête>]`, puis `_is_busy`, `phase`, `_goal`, `is_step_done` et, s'il le faut, `_enter_step` et `next` dans `StoryGuide`.
- `Game.MODE_STORY`, `Game.pop_limit` (120 en Histoire, `POP_LIMIT` ailleurs), `Game.select_army()`. `pop_capacity()` ne compte plus que les maisons du joueur, la ville ennemie ayant les siennes (`EnemyCamp.houses`).
- Sauvegarde : `histoire` = la quête en cours, −1 si l'histoire est quittée.
- À surveiller : les grands arbres cachent les impacts ; ceux qui couvrent le métal tombent (`_open_way`).
- `Marine.boat_at(point, true)` : pour embarquer, de deux bateaux sous le doigt, celui qui a de la place.
- La suite (#255) : embarquer vers un îlot, tsunami et digue, marché.

## Le raid par la mer (#230, 22/12, décision 105)

### Ce qui est livré
- **Survie** : les vagues dont le rang est dans `mer` (`resources/vagues.cfg`) arrivent en barques. Compositions et calendrier inchangés. Sans mer sur la carte, elles viennent par la terre.
- **Où** (`scripts/sea_raid.gd`, `SeaRaid`) : une plage libre d'où l'on rejoint la Maison commune à pied, près d'un port du joueur sur la mer s'il en a un, sinon la côte la plus proche du village. `SeaRaid.launch` suffit pour lancer un raid d'ailleurs (mode Histoire, par exemple).
- **La barque** (`scenes/entities/raid_boat.gd`, `RaidBoat`, fille de `Boat`) : 6 ennemis, pas d'arme ; elle débarque son monde et repart vide, intouchable. Coulée au large, tout le monde se noie ; près de la rive, on finit à la nage.
- **Conquête** : le camp a un port sur la côte (`EnemyCamp`), sans gardes ; les attaques de rang `mer` (`resources/camp_ennemi.cfg`) en partent. Détruit, tout vient à pied. Il ne compte pas pour la victoire.
- Annonce, toasts, signal sur la mini-carte, récits, article d'encyclopédie, bilan de fin (« Barques ennemies coulées »), sauvegarde. Une partie de Conquête enregistrée avant n'a pas de port ennemi.
- Dessins : la barque (5 vues, 4 temps de rame, pleine et vide), le port des pillards (2 vues et leurs états).

### Les bateaux s'évitent (décision 106)
`Helm` (`scripts/helm.gd`), un barreur par bateau (`Boat.helm`), pour tous les camps : `Boat._move_towards` lui confie chaque pas. Une coque est une gélule (demi-longueur `coque` / 2, largeur `RING_BEAM`). Il essaie onze caps et l'attente, note le risque de chacun sur 4 s, et refuse tout pas qui mettrait une coque dans une autre. Bloqué, il demande aux bateaux arrêtés de son camp de se ranger, puis tente un détour ; près d'un but encombré, il prend la place libre voisine (`free_place`). Deux bateaux superposés (vieille sauvegarde) s'écartent. Une grande voile peut toujours cacher un bateau qui passe derrière : c'est la perspective. Test : `test_boat_traffic`.

### Valeurs 🟡 (choix de Claude, à valider en jouant)
Barque : 300 PV, 2,8 m/s. Elle paraît à 75 m de sa plage, jamais à moins de 40 m de la Maison commune, de 18 à 45 m d'un port. Vagues par la mer : 3 et 5 en Facile ; 3, 5, 7, 9 en Normale ; 3, 5, 6, 8, 10 en Difficile. Attaques du camp par la mer : 3 et 5 en Facile, 2, 4, 6 en Normale, 2 et 4 en Difficile, puis une sur deux. Port ennemi à 110 m au moins du village.

### Points à surveiller
- Le mode Facile, validé par le PO, garde ses compositions, mais deux vagues sur cinq y viennent maintenant par la mer.
- Un seul navire de guerre plein coulait tout un raid en 6 secondes avec 160 PV : d'où les 300 PV.
- Les navires de guerre ennemis n'existent pas : les barques ne se défendent pas.
- Pas joué dans le navigateur ni sur téléphone. Atelier pixel art régénéré : à republier après la fusion.
- Tests : `test_sea_raid`, `test_enemy_port`, `test_boat_traffic`. Images et film : `/mnt/project-files/raid-par-la-mer/`.

## Les ruines du peuple ancien (#276, 23/12, dessins validés le 25/12)

Demande du PO du 23/12 : des ruines, une écriture en images que les savants devront apprendre, un peuple en avance grâce aux pierres célestes. Seuls les dessins et une musique (« mystere ») sont faits : [direction artistique](../12-direction-artistique.md#les-ruines-du-peuple-ancien-2312-validées-le-2512). Rien n'est branché dans le jeu. Reste à faire : poser la première ruine au chapitre 3 (à moitié cachée par la forêt, étonnement et questions, sans explication), puis le déchiffrage par les savants dans son propre chapitre, quand le scénario sera validé.

### L'intellectuel (25/12, dessin validé, valeurs 🟡)
Demande du PO du 25/12, en réponse aux dessins des ruines : c'est lui qui apprendra la langue ancienne. Classe `intellectuel` (`Scholar`), [fiche complète](../03-humains.md#lintellectuel--2512-décision-121). `Game.scholar_chance()` décide à la sortie de tout bâtiment qui produit ; `UnitStats.knowledge()` compte sa recherche (100 villageois) ; laissé sans rien à faire, il s'isole (`Scholar._update_solitude`, `Game._lonely_spot`). **À surveiller** : avec lui, une technique de 1 500 de savoir prend 4 secondes ; la clé `interdits` de `classes.cfg` et `Human.can_do()` disent ce qu'un humain ne sait pas faire du tout. Test : `test_scholar` ; les autres tests n'en voient jamais naître (`wants_scholars`). Reste à faire : son apparition et le déchiffrage dans l'Histoire.

## La fluidité d'une grande ville (#259, 22/12)

Le PO a vu des saccades sur son téléphone en mode Histoire. Dans son Chrome (Radeon 780M, 1902 × 1061), 7 images par seconde quand le processeur tourne au ralenti. Ce n'est pas la carte graphique : c'est le calcul, et il pèse d'autant plus que le processeur est lent.

### Ce qui coûtait, et ce qui a changé
- **Qui est caché derrière quoi** (`find_covers`, #128, #168), dix fois par seconde : 26 ms pour les 80 personnages de la ville, 1,8 ms maintenant. Les zones de clic à l'échelle sont calculées une fois (`Building.scaled_polygon`, `ResourceNode._tree_shape`) : **ne pas modifier le tableau rendu**. Chaque personnage ne regarde que les bâtiments de sa colonne et les arbres de son carré, puis un rectangle avant le contour exact. La liste des arbres d'un carré sert tant que `SpatialGrid.version` ne change pas.
- **Les arbres hors de l'écran** : le moteur les triait tous à chaque image. `OffscreenCuller` (`scenes/world/offscreen_culler.gd`) les cache case par case auprès du serveur de rendu ; `visible` ne change pas, le jeu ne voit aucune différence. Coupé avec `sleep_offscreen`, comme le reste du sommeil hors de l'écran.
- **Les bancs de poissons** hors de l'écran ne sont plus retracés à chaque image.

### Mesures
Export Web, Chromium, première quête, calcul par image (médiane) : 64 ms avant, 22 ms après ; processeur ralenti trois fois : 203 ms avant, 72 ms après.

### Points à surveiller
- À mesurer de nouveau sur le téléphone et l'ordinateur du PO une fois en ligne (F9 sur ordinateur). Le rendu graphique du téléphone n'est pas mesuré ici.
- Un dessin de ressource qui dépasserait son pied de plus de 700 pixels disparaîtrait au bord de l'écran (`OffscreenCuller.MARGIN`).
- Test : `test_offscreen` compare le calcul rapide au calcul complet et vérifie que tout ce qui touche l'écran est dessiné.

### La suite : la vitesse rapide (#261, 23/12)
Sur le téléphone du PO, le jeu allait en vitesse normale et saccadait en vitesse rapide. Même rendu, mêmes règles ; ce qui coûtait :
- **Un arrêt d'une demi-seconde, toutes les 20 secondes de jeu** (donc deux fois plus souvent en vitesse rapide ; 1,6 s avec un processeur trois fois plus lent) : l'oiseau qui cherche un arbre où se poser comparait des milliers d'arbres à chaque habitant. `Ambience._calm_tree` en tire quarante au sort.
- **Les chemins** (`PathGrid.line_clear`) : jusqu'à 70 ms d'un coup au départ d'un long trajet. Chaque case n'est regardée qu'en y entrant : quatre fois plus rapide, même réponse (`test_pathfinding`).
- **Les disques** : `draw_circle` envoie un polygone à la carte graphique à chaque dessin. Les pastilles d'action et les particules utilisent une image toute faite (`Disc`, `scripts/disc.gd`) ; la mini-carte ne redessine ses bâtiments que s'ils changent. Environ 210 envois par image avant, 3 après. **Pour un dessin refait à chaque image, préférer une texture à `draw_circle` ou `draw_colored_polygon`.**
- **Les personnages** : `_separate` regarde la distance d'abord ; la fiche ne repose ses couleurs que si elles changent ; le cadran ne se redessine que quand l'astre bouge.

Export Web, Chromium, première quête, processeur ralenti trois fois, calcul moyen par image (et pire image) : vitesse normale 84 ms (1 853) avant, 64 ms (154) après ; vitesse rapide 119 ms (1 864) avant, 72 ms (152) après ; vitesse rapide et vue reculée 93 ms avant, 77 ms après. Détail : `tests/acceptation/RESULTATS-2026-12-23-vitesse-rapide.md`. Reste un à-coup d'environ un dixième de seconde par minute (0,4 s processeur ralenti) : la sauvegarde.

La vue du mode Histoire (`StoryGuide`, « La vue d'ensemble ») : `_plan_wide` choisit le zoom et la place du milieu à l'écran pour qu'Ewen et son but soient hors des panneaux (`Tutorial._covers`) ; `_run_march` suit ; `_run_zoom` fait glisser le zoom et note celui du joueur (`_own_zoom`). À surveiller : au doigt, sur un petit écran très chargé, il peut ne pas rester de place pour les deux ; la vue montre alors le but.

**Le coucou à chaque quête (#264, décision 108).** `_enter_step` appelle `_greet_player` : la vue se pose de près (`CLOSE_ZOOM`), `_run_hello` fait saluer Ewen après `HELLO_DELAY`, puis la vue recule autour de lui (`WIDE_NEAR`) au moins `HELLO_BACK` secondes, et `_travel` part vers le but. `_hero_center` place Ewen et sa bulle hors des panneaux, aussi pour « Où est Ewen ? ». Les durées de la vue (`_glide_wait`, `_close`, `_hold`, `_hello`, le zoom) sont en **secondes réelles** : en vitesse rapide, on a le même temps pour voir le coucou.

**Bao, le chiot d'Ewen (#266, décision 109).** `Puppy` (`scenes/entities/puppy.gd`) est un simple `Node2D`, pas une `Unit` : ni population, ni cible, ni sélection, ni sauvegarde. `StoryGuide._call_puppy` le crée et le rattache à Ewen ; `puppy()` le donne aux tests. Il retient les pas d'Ewen et les suit, donc il ne traverse rien ; si Ewen change de place d'un coup, il cherche son chemin (`PathGrid.find_path`), et de trop loin il reparaît à côté de lui. En barque, il est dessiné par-dessus le bateau (`BOW` : sa place à la proue par direction). Dessins : `tools/pixel-art/make_bao.py` ; jappement : `jappe()` dans `tools/music/partitions.py` ; textes : `resources/histoire.cfg` et `[narrateur.histoire_…]` de `resources/recits.cfg` (l'encadré n'affiche que les premières phrases, 150 caractères : Bao doit y être). Pas de silhouette quand un bâtiment le cache.

**Les bannières (#267).** `FLAG_TILES` (0,6) dit quand Ewen est arrivé ; à l'entraînement, il peut ensuite s'écarter jusqu'à `STAY_TILES`. `StoryGuide.order_spot` ramène au pied de la bannière un ordre donné sur son tissu. `Music.quest_done` joue la section « quete » quand une quête est réussie, pas quand on la passe.

**Bao joue (décision 110).** `Puppy._play` : Ewen arrêté, il bondit sur `_nearest()` (groupe des unités, humains seulement), mord (`_bite`, 1 %, plancher d'un point de vie) et revient à sa place. Le coup vient du chiot, qui n'est pas une `Unit` : ni fuite, ni riposte, ni musique de combat. Un personnage mordu ne guérit pas tant que cela dure (`guerison_calme`).

**Le chapitre 2 (#269, décisions 111 à 113).** Le texte des onze quêtes, avec leurs dialogues, est le document « Trois coups de corne », lié au ticket #269. En jeu : `retour`, `kevin`, `digue`, `debarquement`, `porte_banniere`, `embarquement`, `camp_vide`, `pillage`, `sorciere`, `duel`, `digue_ronde` et `sil_te_plait` : le chapitre est complet.
- `StoryScene` (`scenes/ui/story_scene.gd`) joue une liste de répliques de `resources/histoire.cfg` : `["kevin", "Non."]`, ou un geste `["*", "corne"]`. Les gestes sont dans `StoryGuide._gesture`, qui rend de quoi savoir s'ils sont finis ; `_hurry` les finit d'un coup (tap, « Passer la scène »). Un nouveau geste doit donc avoir ses deux côtés.
- `Extra` : un figurant, qui marche où on l'envoie ; `HeronLanding` : les navires et la colonne, sur une route droite entre l'hôpital et la bibliothèque (`[kevin]`). Changer la ville oblige à revoir ces places.
- `StoryGuide._cast` choisit et renomme Nolwenn, Tanguy et Soizic : le nom, la classe et le sexe les désignent (un autre habitant peut porter le même prénom).
- `StoryGuide.stays_out` : qui l'alarme laisse dehors. `Puppy._feel` : ce que Bao sent ; `Puppy.act` impose une humeur le temps d'un geste.
- `Game.end_game(…, keep)` : l'écran « À suivre… » garde la sauvegarde, avec `histoire` = le nombre de quêtes. Quand la quête suivante sera ajoutée à `etapes`, ces parties y reprendront.
- `DikeLine` : le tracé de la digue ; il lit l'état sur la carte, donc une partie reprise en plein chantier continue. `StoryGuide.takes_order` exécute le tap sur le tracé avant l'ordre habituel.
- `HeronAssault` : le débarquement. Ses barques (`HeronBoat`) sont de vraies cibles, dans `Marine.raid_boats`, mais ne s'enregistrent pas ; ses lances sont des figurants, mais elles percent la digue (`breaches`) et volent de la pierre (`stolen`). `hold_fire` arrête le combat, `retreat` fait tout repartir ; `settle` et `finish_retreat` sont les raccourcis de la scène passée. `HeronCamp` : le camp de l'îlot.
- `Puppy.pacing` : Bao suit Kevin de l'autre côté du mur ; `Puppy.fetch` : il va chercher quelque chose et le rapporte.
- Une partie enregistrée après la quête 2 reprend d'elle-même à la quête 3.
- **Depuis la quête 5, une quête est une classe** : `StoryQuest` (`scenes/ui/quests/`), créée par `StoryQuest.of` à l'entrée de l'étape. `StoryGuide` garde le cadre, la flèche, la vue et les scènes, et lui demande le reste (`enter`, `leave`, `run`, `phase`, `goal`, `gesture`, `is_done`…). Les quêtes d'avant sont encore dans les `match current()` de `StoryGuide`. Une nouvelle quête : sa classe, son nom dans `StoryQuest.of` et dans `etapes`, sa section de `histoire.cfg`, son récit.
- `lieu = "ilot"` dans la section d'une quête la fait jouer ailleurs : `next` s'efface et ouvre la carte du monde ; `resume` la reprend à l'arrivée.
- `StoryGuide.mark` / `has_mark` : ce qui n'arrive qu'une fois (`ilot_pris`, `ville_pillee`), gardé par la sauvegarde avec ce que le narrateur a déjà dit. Tant que `ville_pillee` est posé, `_cast("tanguy")` ne rend personne, jusqu'à `tanguy_retrouve`, posé par la quête 9 (`SkyIslet.find_tanguy`). `lames_volees` : le guide est parti avec les six lames ; `forget` l'efface quand le duel recommence.
- `HeronIslet` (le camp vu de près), `WitchCabin`, `StoryGuide.corentin` : reposés à chaque ouverture du lieu, jamais enregistrés. `StoryScene.cut` : un fondu au noir pendant une scène.
- L'îlot n'a pas de Maison commune (`maison = false`) : elle existe, cachée et hors de `_buildings`, car le reste du jeu compte sur elle.
- L'épée d'Ewen ne brille que portée (`GearGlow`, sur `Human.wear`) : ni la forge, ni les scènes ne la montrent posée ou dans la main d'un autre. Le chapitre 3 s'appuie dessus. Un soldat équipé à la forge par le joueur a sa propre lueur.
- `SkyIslet` (`StoryGuide.sky_islet`) : le second îlot et ses figurants, gardés de la quête 9 à la quête 10 ; `clear` lance la vague si elle attendait encore. Tanguy et les soldats y sont de vrais habitants : `soldiers` en amène trois si l'on y arrive sans eux.
- La quête 9 se joue sur la carte de la ville, sans voyage. Les deux gardes sont des `HeronBoat` au mouillage (`moored`) ; à la moitié de leur vie elles amènent leur voile, sans jamais couler (`floor_hp`). Le duel est une mise en scène (`QuestDuel._run_fight`) : Kevin est un figurant avec un compteur de vie, l'attaque d'Ewen compte pour de vrai.
- `Tsunami.gentle` : la vague de l'histoire. Elle abîme (40 % de la vie restante au plus) mais ne blesse personne, ne coule aucun bateau et ne fait céder aucune digue ; la mer se retire de tous les côtés des îlots. Elle s'enregistre (`douce`).
- `DikeLine.setup(jeu, section)` : le tracé vient de la section donnée ; sans la clé `porte`, il n'a pas de porte (la digue en rond, `[digue_ronde]`).
- `StoryQuest.cut` : un geste fait dans le noir, une seule fois, même coupé court ou passé. `seconds_left` : le compte à rebours `{temps}` d'une consigne. `shows_flag`, `stays_out` : la bannière et l'alarme, quête par quête.
- `StoryGuide.goes_to_flag` : un ordre sur la bannière y mène Ewen quoi qu'il y ait à son pied. Avant, un buisson de baies (leur place dépend de la taille de l'écran) prenait l'ordre et bloquait la quête 12 sur le téléphone du PO. `reach_of` : si l'on a bâti dessus, s'arrêter devant suffit.
- À la fin de la quête 11, Ewen est rendu à la ville (l'écran « À suivre… ») : le chapitre 3 (#278) doit s'ouvrir à Port-Héron, avec Kevin, Tanguy et Bao.

**Les niveaux d'Ewen (décisions 114 et 116).** Dans `[heros]` de `resources/histoire.cfg`, `niveaux` donne ses points de vie et son attaque à chaque niveau, et `progres` le niveau atteint au début d'une quête. `Hero.grow` le pose (fiche, points de vie, `Life.base`), `StoryGuide._grow_hero` l'appelle au début de chaque quête et à la reprise : la quête en cours décide, pas la sauvegarde. `Hero.level` se déduit des points de vie. Un nouveau chapitre ajoute sa quête à `progres` ; le niveau 4 vient avec la dernière quête du chapitre 2 (`sil_te_plait`), le 5 à la fin du chapitre 3.

**Le monde ouvert (#270, décision 113).** `StoryWorld` (`scripts/story_world.gd`) lit `resources/monde.cfg` et dit où est Ewen (`here`). Un lieu est une partie entière : voyager, c'est enregistrer, puis recharger la scène de jeu ailleurs.
- `SaveGame.place_path(id)` : un fichier par lieu quitté, à côté de `partie.json`, qui reste la partie en cours. `depart` range le lieu, ouvre l'autre (ou le crée), y pose les voyageurs et les données de `SHARED`. `apply` lit d'abord le commun, puis le lieu. `delete` efface tout.
- `Game.travel` → `leave_scene` (que les tests remplacent) → `_arrive` : les voyageurs débarquent près du port (`landing_spots`).
- `StoryVillage` bâtit n'importe quel lieu depuis son fichier (`resources/histoire.cfg`, `resources/port_heron.cfg`). Pour ajouter un lieu : une section dans `monde.cfg`, son fichier, son point sur la carte, son récit `[narrateur.lieu_…]`.
- Une quête qui se passe ailleurs porte la clé `lieu` : la carte du monde montre où elle attend.
- `_story_index` répare les parties enregistrées par la PR #272 après « À suivre… », qui avaient oublié la quête attendue.

## Le cadre de la quête, plus petit (25/12)
Demande du PO, sur téléphone : le bandeau prenait trop de place ; la taille du blason lui convient.
- `StoryGuide._shrink_frame` range le cadre du tutoriel autrement : blason à gauche, titre et consigne à côté, boutons dessous. 340 pixels de large au plus (652 avant, au débarquement), textes en 13 et 15, boutons de 26 pixels de haut (23 avant).
- « Passer cette quête » et « Quitter l'histoire » passent derrière « ⋯ » (`more_button`), rangés de nouveau à chaque quête.
- Même cadre à la souris et au doigt : l'interface garde les mêmes proportions sur tous les écrans, et la capture du PO montrait le jeu en mode souris sur son téléphone (cause non trouvée).
- Le tutoriel garde son cadre. Test : `test_story_bandeau`.

## Les listes au doigt (#298, sprint graphisme #301, 25/12)
Retour du PO sur téléphone : dans le menu des recherches, le doigt déplaçait la carte au lieu de faire défiler la liste. Trois défauts se cumulaient.
- `IsoCamera` écoute le doigt avant l'interface. Elle demande maintenant si un élément de `ui_layer` couvre ce point (`_covered`, remplace `ui_blockers`) : un doigt posé sur un panneau ou un bouton ne prend plus la carte. La molette sur une liste ne zoome plus la carte (`_over_list`).
- Le guide de l'histoire ramenait la liste sur « Forge du métal céleste » quatre fois par seconde : une seule fois à l'ouverture (`_listed`). Le bouton hors de la liste, plus de cadre doré.
- Un bouton dans une liste doit être en `MOUSE_FILTER_PASS`, sinon le doigt posé dessus ne fait rien défiler ; la chronique aussi. `RichTextLabel` ne défile pas au doigt dans Godot 4.3 : l'encyclopédie le fait elle-même (`_drag_text`).
- Le menu des recherches prend le voile prune de la charte et s'arrête avant le cadre de la quête. Le bouton « Plein écran » dit le vrai état.
- Test : `test_touch_lists` ; essai au doigt dans Chromium, téléphone simulé.

## Ewen superposé devant la forge (25/12)
Retour du PO, capture à l'appui : après l'épée du ciel, Ewen se confondait avec un artisan, la clôture du champ voisin et le métal de la cour.
- **La forge** : on y arrivait par la pointe de la cour, qui tombe dans le champ d'à côté dans la ville d'Ewen. `Forge.door()` est maintenant devant le côté droit (`DOOR`) ; la pointe ne sert que si ce côté est bouché. `Forge.pickup_spot` place celui qui vient s'équiper à côté de ceux déjà arrêtés là.
- **Les champs, dans tous les modes** : une ferme se triait à son centre, comme un bâtiment ; sa terre cachait donc ceux qui marchaient dans sa moitié haute. `Farm._soil` (dessin et anneau) se trie au coin du fond, et la clôture est redessinée par tronçons à la hauteur de son pied (`farm_fence.png`, tiré par `make_farm_v2.py`). Un champ n'empêche plus de sélectionner ceux qui y sont.
- En chantier, la ferme se trie toujours à son centre. Test : `test_story_forge`.

## Sprint pilote (#287, 24/12)
Trois tickets enchaînés par une tâche planifiée, réunis dans la branche `claude/sprint-pilote` ; une seule PR finale vers `main`, que le PO essaie et fusionne (décision 117). Chaque ticket a eu sa PR vers cette branche (#288, #289, #290), relue par un autre passage que celui qui l'a écrite. Recette : [RESULTATS-2026-12-24-sprint-pilote](../../tests/acceptation/RESULTATS-2026-12-24-sprint-pilote.md).

### Ce qui est livré
- **#207, « Poser » et « Annuler » au doigt** : `Charte.style_action_button` (couleur pleine, contour crème, gris si désactivé), `Game._layout_place_buttons` (en bas au centre, au-dessus de la barre d'aide, à gauche de la mini-carte). Pendant la pose, `_update_place_buttons` passe à chaque image : au doigt, il revoit si l'emplacement est libre et grise « Poser ». Les deux boutons sont des obstacles pour le narrateur (qui passe en haut) et pour la flèche du tutoriel. Test : `test_place_buttons`. Capture : [au téléphone](../captures/poser-annuler.png).
- **#285, limon fertile après un tsunami** : `Game._leave_silt` (appelé par `tsunami_ebb`) enrichit les fermes du village dont une tuile est dans `Tsunami.flooded` et qui tiennent debout (`Farm.enrich`, `silt_left` en secondes) ; `ResourceNode.collect` ajoute `Farm.silt_extra` à la moisson sans le retirer du champ, dans la limite de ce que le villageois peut porter. Bilan `limon`, récit `tsunami_limon`, ligne « Limon fertile » de `BuildingPanel`, clé `limon` de la ferme dans la sauvegarde (absente : pas de limon). Valeurs 🟡 : `limon_bonus = 0.5`, `limon_mois = 2.0` (`resources/apocalypses.cfg`). Tests : `test_silt`.
- **#286, coquillages après un tsunami** : `tsunami_ebb` pose aussi des tas de coquillages, `ResourceNode.shells` (un tas de débris de nourriture avec son dessin, `debris_shells.png`, `make_shells.py`). Bilan `coquillages`, clé `coquillages` de la ressource dans la sauvegarde (absente : pas un coquillage). Valeurs 🟡 : `coquillages = 1.0`, `coquillages_par_magnitude = 0.5`, `coquillages_quantite = 20`. Quatre défauts des tas de poissons, corrigés pour les deux : ils disparaissaient au rechargement d'une partie et leur tuile restait prise une fois ramassés (`ResourceNode.holds_tile`) ; on les découpait au couteau et on rapportait un jambon (`is_beached` : à la main, dans le panier du pêcheur) ; de loin, ils n'avaient pas d'icône. L'ordre et la question « pas son métier » parlent de la plage, plus de viande (`bulles.ordre_plage`, `task_words`). Tests : `test_shells`.

### Points à surveiller
- Les 60 pixels sont ceux du jeu (écran de 960 × 540) : sur un petit téléphone en paysage, les boutons font environ 43 points. À juger par le PO sur son téléphone. Téléphone tenu debout, ils sont petits, comme toute l'interface.
- Le limon s'use aussi en hiver, quand rien ne pousse : un tsunami au début de l'hiver ne profite pas aux fermes.
- Les poissons et les coquillages ramassés portent l'icône et le panier du pêcheur : pas de dessin de panier propre aux coquillages.

### Suite
Le PO dit s'il garde cette façon de travailler (#287). Prochain chantier de l'Histoire : le chapitre 3 (#278).
