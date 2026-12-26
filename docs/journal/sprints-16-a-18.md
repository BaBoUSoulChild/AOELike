# Journal des sprints 16 à 18 : la V1, son audit et le confort

Ce journal raconte ce qui a été livré à l'époque : un chiffre ou un nom de fichier peut avoir changé depuis. L'état du jour est dans la [passation](../HANDOFF.md) et dans les [pages du jeu](../README.md). Retour au [journal](README.md).

## Sprint 16 : Une vraie partie (V1)
Décision du PO du 16/12 (bilan avant la V1, Claude Doc « Bilan checkpoint : Edge of Empire avant une V1 ») : une première partie de 30 à 45 minutes qu'une joueuse débutante comprend seule, gagne et termine, sur ordinateur (téléphone en bêta). Les sprints 16 à 18 y mènent ; les apocalypses passent après (sprint 19).

### Ordre retenu (un commit par ticket)
1. **#56 Faction ennemie : socle** — camps génériques (aucune règle écrite pour « l'ennemi » seul), couleur de camp, attaque des bâtiments par les personnages, vigilance des soldats et chevaliers, alerte « attaqué ».
2. **#79 Vagues d'attaque** — mode Survie : calendrier dans `resources/vagues.cfg`, apparition au bord de la carte, toast d'alerte, marche sur le village, 5 vagues en Facile (10 en Normale), victoire et défaite.
3. **#145 Village paisible** — choix du mode à l'écran titre, objectif affiché avec sa progression, écran de fin commun aux deux modes (durée, bilan, « Rejouer cette carte », « Écran titre »).
4. Recette dans Chrome, rapport, puis la PR du sprint.

### Ce qui est livré
- **#56 Faction ennemie : socle** : `Factions` (`resources/factions.cfg` : nom, couleur, `degats_batiments` 0,25, `vigilance` 0,5 s) ; couleur de camp par shader (`scenes/entities/team_color.gdshader`), portée par les classes `couleur_de_camp` (soldat, chevalier) : joueur bleu (décision 55), pillards rouges. `Building.faction` et signal `attacked` ; `Unit` : état `SIEGING`, `attack_building`, `can_siege` (jamais la faune), `vigilant` (classes.cfg), `raid(goal)` (assaut), `enemy_in_sight`, `nearest_enemy_building`, `has_life` (faux pour les pillards : ni âge, ni faim, ni fatigue) ; refuge seulement chez les siens. `game.spawn_foe`, `foes()`, alerte « … est attaqué » (20 s par bâtiment), mini-carte à la couleur du camp, bâtiments transparents devant un ennemi caché. Récit `batiment_attaque`, article `ennemis.md` (thème « L'ennemi »).
- **#79 Vagues** : `Waves` (`resources/vagues.cfg` : difficultés, première vague, intervalle, compositions), `Raids` (`scripts/raids.gd` : annonce 60 s avant, côté tiré par `map_rng("vagues")`, apparition à 3 tuiles d'une pointe, assaut sur le Town Center, vague repoussée, `all_repelled`). `game` : `mode`, `difficulty`, `raids`, objectif en haut au centre (`goal_text`, Timer 0,25 s), `end_game`, `summary_lines`, `tally` ; défaite quand le Town Center tombe (modes avec but). `EndScreen` (`scenes/ui/end_screen.gd`). Difficulté dans les réglages de l'écran titre (`Settings.difficulty`). F10 : vague suivante. Récits `vague_annoncee`, `vague_arrivee`, `vague_repoussee`, `victoire`, `defaite` ; article `vagues.md`.
- **#145 Village paisible** : `GameModes` (`resources/modes.cfg` : noms, phrases, objectif 20 / 3 / 1), boutons de mode sur l'écran titre (`main.gd` : `mode_buttons`, `mode_help`, `Settings.mode`), `peaceful_count`, `_check_peaceful` ; récits `objectif_paisible` (20 s après le départ), `objectif_partie` ; article `modes-de-jeu.md`.
- Tests : `test_enemy` (36), `test_waves` (40), `test_peaceful` (23) ; `base_test.wants_mode()` vaut « libre » par défaut (ni vagues, ni objectif, ni fin).
- Recette dans Chrome : `tests/acceptation/RESULTATS-2026-12-16-sprint16.md`, 6 défauts corrigés ; captures dans `/mnt/project-files/recette-sprint16/`.

### Valeurs du sprint 16
- 🔵 Validées par le PO le 16/12 (décisions 59 à 61) : Facile 5 vagues (10 min, puis toutes les 5 min ; 1, 2, 3 soldats, 3 + 1 chevalier, 4 + 2 chevaliers) ; dégâts sur un bâtiment ×0,25 ; objectif paisible 20 habitants, 3 maisons, 1 ferme.
- 🟡 Proposées : Normale et Difficile (`vagues.cfg`), annonce 60 s, alerte de bâtiment toutes les 20 s, vigilance 0,5 s.
- Point à surveiller (recette) : un soldat seul bat trois villageois ; à revoir avec #148 et #149 après la session de test.

### Décisions du PO pour la V1 (16/12)
- V1 avant les apocalypses ; deux modes : Survie (5 vagues en Facile) et Village paisible.
- Villageois payé 50 nourriture, départ à 200 nourriture et 200 bois : ticket #148, au sprint 17 (pas dans ce sprint).
- Pas de mode Découverte : âge, fatigue, humeur et usure restent inchangés en V1.
- V1 sur ordinateur d'abord, téléphone en bêta.

## Après le sprint 16 : corrections fusionnées (PR #143 et #157)
Travail mené en dehors des sprints, dans des fils de correction ; tout est sur `main`.
- **#141 Sélection au travers** (PR #143) : un personnage vu au travers d'un arbre ou d'un bâtiment transparent se sélectionne ; un tap sur le bâtiment à côté des personnages sélectionnés prend le bâtiment ; un dessin opaque cache toujours. Tests : `test_pick_behind`.
- **#142 Personnage à l'abri** (PR #143) : `Unit.can_be_picked()` (vivant et visible) ; au repos dans une maison, à l'abri au Town Center ou dans une grotte, ni clic, ni tap, ni rectangle, ni double-clic, ni « Tous à l'écran » ne le prennent. Tests : `test_pick_behind`.
- **#144 La caméra montre la sélection** (PR #143) : une sélection cachée par sa fiche ou le menu « Construire » est ramenée dans le tiers droit de l'écran par un glissement horizontal (`_focus_camera`, `IsoCamera`) ; rien si elle est visible, si le joueur reprend la caméra, ou en multi-sélection. Tests : `test_reveal_selection`.
- **#155 Entretien depuis la fiche** (PR #157) : bouton « Entretenir (3 bois) » de `BuildingPanel` dès qu'il manque 1 % ; le plus proche des humains libres y va, un artisan d'abord ; grisé « Entretien en cours ». Le clic droit et le tap n'entretiennent plus un bâtiment intact ; un bâtiment blessé se répare toujours (les PV, puis l'entretien). Sans matériaux, refus immédiat (« Il faut du bois pour entretenir la maison », ou « pour réparer »), `Costs` met les matériaux en mots. Tests : 8 vérifications de plus dans `test_upkeep`.
- **#156 Sortie des personnages produits** (PR #157) : `Game.spawn_tile()` cherche une tuile libre et praticable devant le bâtiment, à 48 pixels au moins des autres personnages ; au doigt, un tap sur le sélectionné passe au suivant quand d'autres des siens sont sous le doigt. Tests : `test_spawn_front` (5).
- Décisions correspondantes : registre `docs/11`, décisions 62 à 64.

## Sprint 17 : Première partie (V1)
Lancé le 17/12 (« go » du PO). Tickets dans l'ordre de la feuille de route, un commit par ticket, plus le pillard (décision 69), la recette et la documentation.

### Ordre retenu (un commit par ticket)
1. **#146 Pause** — P, Échap, le bouton « Pause » et le menu arrêtent le jeu.
2. **#147 Villageois inactifs** — un bouton au bout du bandeau des ressources, la touche virgule.
3. **#148 Départ** — villageois payé 50 nourriture, départ à 200 nourriture et 200 bois.
4. **Le pillard** — classe des vagues, plus faible que le soldat du village (choix du PO du 17/12).
5. **#149 Tutoriel** — « Apprendre à jouer », six étapes guidées.
6. Recette dans Chrome (corrections dans un commit à part), documentation, PR du sprint.

### Ce qui est livré
- **#146 Pause** : `PauseBanner` (`scenes/ui/pause_banner.gd`, toujours actif, écoute P et Échap), `game.set_paused`, `toggle_pause`, `is_paused`, bouton « Pause » / « ▶ Reprendre » à droite de « Menu ». Le menu ouvert met en pause ; l'encyclopédie et la chronique restent lisibles. Le bandeau passe par-dessus les fiches et le tutoriel, s'efface derrière l'encyclopédie et la chronique. Tests : `test_pause` (46).
- **#147 Villageois inactifs** : `Unit.is_idle()`, `game.idle_villagers`, `idle_count`, `select_next_idle` ; villageois et artisans sans ordre depuis 2 s ; bouton portrait + nombre, grisé à 0 ; touche virgule ; récit `villageois_inactif` (passé 30 s). Tests : `test_idle` (24).
- **#148 Départ** : `classes.cfg` (villageois 50 nourriture), `carte.cfg` section `[reserves]` (200 bois, 200 nourriture, 0 or, 0 pierre) lue par `Carte.starting_stock` ; `game.villager_cost()` ; textes et articles. `tools/balance/simulate.py` : section « Les premières minutes ». Tests : `test_start_stock` (27) et mises à jour de plusieurs tests.
- **Le pillard** : `[pillard]` dans `classes.cfg` (40 PV, attaque 4, défense 1, un coup toutes les 1,5 s, vigilant, toujours courageux), `Raider extends Soldier` (`scenes/entities/raider.gd`), `vagues.cfg` envoie des pillards au lieu de soldats. `simulate.py` : section « Le pillard ». Tests : `test_raider` (12).
- **#149 Tutoriel** : mode `tutoriel` lancé par « Apprendre à jouer » (rangée sous « Jouer », phrase dorée au premier lancement, `Settings.tutorial_requested` / `tutorial_offered`) ; `resources/tutoriel.cfg` (étapes, textes, 70 or offerts, phrase « Il manque encore … ») ; `Tutorial` (`scenes/ui/tutorial.gd`) et `TutorialPointer` (`scenes/ui/tutorial_pointer.gd`) ; sans meutes, gibier, arrivées d'animaux ni vagues ; le narrateur ne dit que les étapes ; écran de fin, « Rejouer cette carte » relance le tutoriel (`game.prepare_replay`). Article `tutoriel.md`. Tests : `test_tutorial`, `test_tutorial_quit`, `test_tutorial_screen` (écran 1280 × 720).
- Recette dans Chrome : `tests/acceptation/RESULTATS-2026-12-17-sprint17.md`, 8 défauts corrigés (écran titre trop haut, symbole ⏸ absent de la police web, cadre et flèche du tutoriel cachés ou ambigus, caserne trop chère sans explication, lapins pendant le tutoriel, bandeau de pause sous les panneaux, « Rejouer » lançait une Survie) ; captures dans `/mnt/project-files/recette-sprint17/`.

### Valeurs du sprint 17
- 🔵 Validées par le PO : départ 200 nourriture et 200 bois, villageois 50 nourriture (décision 67) ; pillard 40 / 4 / 1, un coup toutes les 1,5 s (décision 69, 17/12).
- 🟡 Proposées : inactif après 2 s, récit après 30 s ; 70 or offerts dans le tutoriel ; ordre et textes des six étapes.

### Points à surveiller (recette du sprint 17)
- ~~Le village ne se défend pas tout seul~~ : tranché au sprint 18, l'entraide (décision 70).
- Les toasts, poussés sous le cadre du tutoriel, peuvent couvrir le haut de la mini-carte.

## Sprint 18 : Finitions V1 (la V1)
Lancé le 17/12 (« go » du PO). Un commit par ticket, plus l'entraide (décision 70, choisie par le PO sur proposition), les premiers retours de la session de test (défilement par les bords, double-clic, taille de l'interface sur un écran 2K, couleurs, ferme, ordre hors du métier, souches), la recette et la documentation.

### Ce qui est livré
- **#150 Narrateur discret** : `NarratorBox` réécrit (`scenes/ui/narrator_box.gd`) : encadré de 440 px au plus, police 14, résumé de 150 caractères sur trois lignes au plus (`summary_of`) ; « En savoir plus → » déplie, puis « Ouvrir l'article → » ; ✕. Placement recalculé à chaque image (`fit`) : bande du bas entre les `blockers` (fiches, menu Construire, mini-carte, barres, cadre du tutoriel), sinon en haut sous l'objectif, sinon en attente (caché, minuterie figée). Narration « Réduite » par défaut. Le jeu qui peine ne passe plus par le narrateur : la phrase s'ajoute à l'affichage F9. Le tutoriel recadre la vue (deux fois au plus) si un panneau tombe sur la flèche. Tests : `test_narrator_place` (34), mises à jour de `test_encyclopedia`, `test_big_map`.
- **#151 Lisibilité** : zoom de départ 0,7 ; `Human.activity()` et `ActionIcons` (`scenes/world/action_icons.gd`) : hache, panier, pioche, marteau, repos, épée, taille constante à l'écran, au-dessus du point de la vue de loin ; dessins générés par `tools/pixel-art/make_action_icons.py` (`assets/shared/ui/action_*.png`, aussi dans l'atelier) ; réglage `Settings.action_icons`. Article `icones-d-action.md`. Tests : `test_action_icons` (16).
- **#152 Sauvegarde** : `SaveGame` (`scripts/save_game.gd`, `user://partie.json`, version 1) : réserves, ressources par tuile, bâtiments et chantiers, humains (fiche, PV, âge, fatigue, tâche), animaux, vagues, calendrier. Enregistrement toutes les 60 s, en quittant la partie, en fermant ou en cachant l'onglet (navigateur) ; effacée à la fin de la partie. Écran titre : « Continuer » et le résumé de la partie ; « Jouer » demande avant d'écraser. Les tests écrivent dans un fichier par processus (`SaveGame.path`). Article `sauvegarde.md`. Tests : `test_save` (31).
- **Entraide** (décision 70) : `Game.call_for_help` : quand un ennemi frappe un villageois, les courageux libres à 10 m ou moins (`distances.cfg`, `entraide`) le frappent ; les peureux et ceux qui ont un ordre de déplacement continuent. Bulle et narrateur. Tests : `test_entraide` (10).
- **#153 Finitions** : titre « Edge of Empire » (écran titre et `project.godot`), « Pensé pour l'ordinateur · téléphone et tablette en bêta » ; « Bien commencer » réécrit ; export web sans threads (`thread_support=false`), plus de service worker dans `deploy.yml`.
- **Défilement par les bords** (décision 71) : `Game.edge_scroll_dir` : la souris à 8 px d'un bord fait glisser la caméra de ce côté, à la vitesse du clavier ; rien au doigt ni hors de la fenêtre ; réglage `Settings.edge_scroll` (« Défilement par les bords » dans le menu, « Bords de l'écran » dans les réglages). Tests : `test_edge_scroll` (13).
- **Double-clic** (décision 72) : seulement les personnages de la classe de celui qu'on touche, visibles à l'écran (`view_rect`). Tests : 3 vérifications de plus dans `test_crowd`.
- **Taille de l'interface** (décision 73) : `UiScale` (`scripts/ui_scale.gd`) règle `content_scale_factor` : au-delà de 1280 × 720, l'interface grossit moins vite que l'écran (« Moyenne » : au plus 810 pixels de jeu en hauteur ; ×1,78 en 2K au lieu de ×2,67), calcul en pixels CSS (`devicePixelRatio`) pour les téléphones ; réglage « Interface » (Grande, Moyenne, Petite) à l'écran titre. Tests : `test_ui_scale`.
- **Couleurs vives** (décision 74) : passe `scenes/world/color_grade.gdshader` sur le monde (calque « Couleurs », sous l'interface) : saturation ×1,25, contraste ×1,08, adoucie au nouveau style, puis renforcée le 22/12 (vibrance 0,6, saturation ×1,1, contraste ×1,06, voir « Retouches de l'environnement ») ; réglage « Couleurs » (Vives, D'origine). Les réglages de l'écran titre défilent dans un panneau de 680 px, aides à la ligne.
- **Ferme** (décision 75) : ses bâtisseurs se mettent à moissonner dès qu'elle est terminée ; narrateur et article disent comment en envoyer d'autres. Tests : 2 vérifications de plus dans `test_farm`.
- **Ordre hors du métier** (décision 76) : `Game.order_task_at`, `off_class`, `_ask_off_class` : un clic droit qui donne une tâche hors du métier (clé `taches` de `classes.cfg`, nouvelle tâche « recolter », métier du villageois) demande « Oui, quand même » ou « Non » ; dans un groupe mêlé, ceux dont c'est le métier partent tout de suite. Tests : `test_off_class` (13), mises à jour de `test_class_tasks`, `test_multi_select`.
- **Bâtir sur les souches** (décision 77) : un arbre abattu, un gisement vide ou un buisson vidé libère sa tuile ; un chantier posé dessus efface la souche (`_clear_stumps`). Tests : `test_build_on_stumps` (5).
- Recette dans Chrome : `tests/acceptation/RESULTATS-2026-12-17-sprint18.md`, 5 défauts corrigés (écran titre trop haut avec « Continuer », fenêtre « Nouvelle partie » sans retour à la ligne, réglages de l'écran titre qui débordaient, affichage F9 sur le bouton « Carte », test de sauvegarde instable en parallèle) ; captures dans `/mnt/project-files/recette-sprint18/`. Le pilote a les commandes `reload` et `viewport`.

- Tests : 77 fichiers, 1 770 vérifications, vertes en passe normale et en passe lente (`--max-fps 20`). Chaque processus de test écrit sa sauvegarde dans son propre fichier (`SaveGame.path`).

### Valeurs du sprint 18
- 🔵 Validées par le PO : entraide à 10 m (décision 70, 17/12) ; défilement par les bords (décision 71) et double-clic sur la même classe à l'écran (décision 72), demandés après les premiers essais.
- 🟡 Proposées : zoom de départ 0,7 ; encadré du narrateur 440 px, trois lignes, 150 caractères ; enregistrement toutes les 60 s ; zone des bords 8 px, vitesse du clavier ; interface « Moyenne » (810 pixels de jeu en hauteur au plus) ; couleurs saturation ×1,25 et contraste ×1,08.

### Points à surveiller
- Neige de l'hiver : `Game.snow_level` (0 à 1, la plus forte de la neige de saison, clé `neige` de `climats.cfg`, et de `Weather.snow_cover`) est la source unique ; les toits la lisent par `Building.roof_snow`, le décor (buissons, rochers, grotte) doit la lire aussi.
- La fluidité sur l'ordinateur et le téléphone du PO (F9) : si l'ordinateur passe sous 30 images/s, la carte passera en 128 × 128 (`resources/carte.cfg`).
- La partie reprise recentre la vue sur la Maison commune (la caméra n'est pas enregistrée).
- Le bouton « Menu » touche presque le bas de l'écran : la souris qui le vise peut faire défiler la vue.
- L'atelier pixel art (artefact) doit être republié avec les icônes d'action (`tools/pixel-editor/index.html`).

## Audit de la V1 — lisibilité (après le sprint 18)
Le 17/12, le PO a demandé un regard extérieur sur la V1 en ligne : Claude l'a jouée dans le Chrome du PO comme un nouveau joueur (écran titre, tutoriel, Survie) et a rendu 18 constats, puis une solution détaillée par constat (`/mnt/project-files/audit-v1-en-ligne/AUDIT.md` et `SOLUTIONS.md`, captures). Le PO a tout validé sauf les boutons + et − de zoom (« on zoome à la molette ou au pincement ») : décision 79. Un ticket par solution (#166 à #179, milestone « Audit de la V1 — lisibilité »), un commit par ticket, dans l'ordre ci-dessous.

### Ce qui est livré
- **#166 Zoom de départ et clic** : `START_ZOOM` 0,45 (le village et ses abords) ; à la souris, un personnage se prend à 24 pixels d'écran près (`MOUSE_MIN_PX`, `Unit.touch_test`), même dézoomé. Tests : `test_action_icons`.
- **#167 Départ sans grand arbre** : `MapGen._narrow_start_trees` : à 11 tuiles ou moins de la Maison commune (`carte.cfg [depart] zone_sans_grand_arbre`), un saule devient bouleau et un grand arbre devient adulte. Tests : `test_map_gen`.
- **#169 Tutoriel plus court** : 100 bois en plus (`tutoriel.cfg`, `bois`), chantiers ×3 (`chantier`), avancement dans le cadre (« Chantier : 40 % », `avancement`) ; la consigne de la maison demande « un autre villageois ». `Tutorial.bonus_wood`, `build_factor`, `site_progress`. Tests : `test_tutorial`.
- **#170 Toasts du tutoriel** : `ToastStack.max_visible` (3 pendant le tutoriel) et `yield_rect` : un toast sur la flèche passe à 12 % d'opacité et laisse passer les clics ; les textes `narrateur.tutoriel_*` se remplacent (`remplace` dans `recits.cfg`). Tests : `test_notifications`, `test_tutorial`.
- **#171 Glissement de caméra** : `Game.glide_camera` (0,6 s, interrompu si le joueur reprend la caméra) pour la touche virgule, les clics sur un toast et le tutoriel ; `camera_goal()` donne la destination. La mini-carte reste instantanée. Tests : `test_idle` (et attentes dans les tests du tutoriel et des toasts).
- **#172 Baies signalées** : `Game._announce_berries` : le premier texte du narrateur (`{baies}` de `debut`) et un toast disent la direction (`direction_text`, 8 directions) ; `MiniMap.ping` fait clignoter un cercle doré 5 s. Pas en tutoriel. Tests : `test_berries`.
- **#173 Fiche courte** : PV, tâche en mots (`SelectionPanel.task_text`), humeur ; « Détails ▸ » pour le reste ; `Settings.sheet_detailed` (gardé, courte par défaut). Tests : `test_unit_stats`.
- **#174 Fondations en mots** : « simples » sous 50 %, « solides » au-dessus, pourcentage dans la bulle ; bouton « Reprendre les fondations » caché sans artisan. Tests : `test_upkeep`.
- **#175 Date avec le jour** : `GameClock.day_date_text` (« Jour 2 · Mois 1 · An 1 ») dans le bandeau ; l'âge en jours le premier mois. Tests : `test_clock`, `test_climate`, `test_age`.
- **#178 Bouton principal** : « Jouer » plein et doré, « Apprendre à jouer » encadré ; l'inverse au tout premier lancement (`Main._style_main`). Tests : `test_tutorial_quit`.
- **#179 Bandeau sombre** : fond à 75 % sous la barre des ressources et les boutons du haut et du bas (`Game.hud_box`, `_darken_button`).
- **#177 Écran de chargement** : `web/shell.html` (d'après `full-size.html` de Godot 4.3) : fond #14141e, titre, phrase, barre dorée, en français, sans logo Godot ; `export_presets.cfg` (`html/custom_html_shell`), `boot_splash` sans image. Vérifié par un export local et une capture Playwright.
- **#168 Silhouette** : `scenes/entities/silhouette.gdshader` ; un personnage caché par un arbre ou un bâtiment est redessiné par-dessus en couleur unie (bleu ou rouge, 60 %, `Unit.set_silhouette`) ; `Game.find_covers` enregistre tous les couverts de chaque humain. Tests : `test_far_view`.
- **#176 Maison commune** : « Town Center » devient « Maison commune » (féminin) dans les textes du jeu, l'encyclopédie, la documentation et le README ; le code garde `TownCenter` et l'article `town-center`. Les rapports de recette passés ne changent pas.
- Recette dans Chrome : `tests/acceptation/RESULTATS-2026-12-17-audit-v1.md`, sans défaut ; captures dans `/mnt/project-files/recette-audit-v1/`.
- Tests : 77 fichiers, 1 795 vérifications, vertes en passe normale et en passe lente (`--max-fps 20`).

### Valeurs de l'audit
- 🔵 Validées par le PO (décision 79, 17/12) : zoom de départ 0,45 ; tout le reste de l'audit, dont le nom « Maison commune » (décision 78).
- 🟡 Proposées, à régler en jouant : 24 px de clic, zone de 11 tuiles sans grand arbre, tutoriel +100 bois et chantiers ×3, 3 toasts et 12 % d'opacité, glissement 0,6 s, ping de 5 s, silhouette à 60 %, seuil des fondations à 50 %, fond du bandeau à 75 %.

### Points à surveiller
- **Point 17 de l'audit** : l'horloge a semblé plus lente que le temps réel. Pas de ticket : le PO chronomètre d'abord le tutoriel (un mois = 30 minutes en vitesse normale).
- Les boutons + et − de zoom ne sont pas faits (refusés par le PO).
- La silhouette ajoute un dessin par personnage caché : surveiller la fluidité (F9) avec beaucoup d'habitants en forêt.

## Confort (après la V1)
Choix du PO du 17/12 (décision 80) : d'abord un petit sprint de confort, puis le sprint 19 « Apocalypses ». Le sprint n'a pas de numéro, pour ne pas décaler la feuille de route (#50). Un commit par ticket.
### Ce qui est livré
- **#117 Prénoms dans les toasts** : `Game.arrival_text` (« Nouvelle artisane : Nolwenn », avec le portrait, villageois compris) et `Game.death_text` (« Erwan est mort », « … de vieillesse »). Les toasts de souffrance et d'attaque gardent la classe. Tests mis à jour (`notifications`, `health`, `age`, `artisan`, `soldier`, `knight`).
- **#159 Fiche réduite au doigt** : déjà livrée par un fil précédent (commit « #159 », `test_fold_panels`) ; le ticket est seulement resté ouvert.
- **#119 Guérison et hôpital** :
  - Guérison : `Life.healing_per_second(boost, cared)` en PV par seconde (`vie.cfg [sante]` : `guerison` 6 PV/min, `guerison_repos` ×2, `guerison_hopital` ×5, `guerison_calme` 10 s, `guerison_min` 50 %) ; `Unit.healing_rate()`, `healing_boost()` (inactif, au repos, ou à `distances.cfg [village] guerison` = 18 m de `Unit.care_point`, le centre de la Maison commune), `calm_time` remis à zéro par chaque coup, `is_healing()`, signal `healed` pour un grand blessé remis sur pied (narrateur `gueri`, bulle `gueri`). La fiche affiche « PV 18 / 40 · guérit » ou « · blessé ».
  - Hôpital : `Hospital extends Building` (`scenes/entities/hospital.gd`), `[hopital]` dans `batiments.cfg` (300 bois et 200 or, 500 PV, travail 500, emprise 4, bois seulement, `patients` 4). `Human.go_hospital`, `enter_hospital`, `leave_hospital`, `_check_hospital` (entrée à la porte, sortie une fois guéri ou si l'hôpital tombe) ; `Game.order_hospital` (clic droit : les blessés seulement, refus « plein » ou « personne n'est blessé »), `discharge_patients` (bouton « Faire sortir les patients » de `BuildingPanel`, ligne « Patients »). Sauvegarde : clé `hopital` du personnage. `Building.the_name` élide le h muet (« l'hôpital »).
  - Dessins `hospital*.png` (560 × 460) tirés par `tools/pixel-art/make_hospital.py`, qui affiche aussi la zone de clic. Pas encore dans l'atelier (comme les camps : il faudrait des constantes d'ancrage dans `hospital.gd`).
  - Récits `hopital_finie`, `hopital_entree`, `gueri`, `gueri_hopital`, bulles `ordre_hopital`, `gueri` ; articles `guerison.md` et `hopital.md`.
  - Tests : `test_healing` (32 vérifications).
- Recette : `tests/acceptation/RESULTATS-2026-12-17-confort.md`, sans défaut ; captures dans `/mnt/project-files/recette-confort/`.
- Tests : 78 fichiers, 1 828 vérifications, vertes en passe normale et en passe lente.
### Valeurs proposées (🟡, à régler en jouant)
- Guérison 6 PV par minute (un PV toutes les 10 s), ×2 au repos ou à 18 m de la Maison commune, ×5 à l'hôpital, 10 s sans coup reçu.
- Hôpital : 300 bois et 200 or, 500 PV, travail 500, 4 × 4 tuiles (le ticket proposait 2 tuiles, avant les vraies proportions), 4 patients.
### Reste à faire
- La Médecine (+50 % proposé, et l'hôpital avec) attend la bibliothèque (#85, sprint 21).
- Fermer #117, #119 et #159 sur GitHub, et le rangement des tickets livrés et des jalons, quand le PO le valide.
