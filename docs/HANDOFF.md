# Passation du projet AOELike

Document de reprise pour la suite du développement (nouveau système de projet Claude Code). Il résume l'état des sprints, les décisions du PO, le travail en cours et les conventions. La référence détaillée du jeu reste le dossier `docs/` (voir [README](README.md)) ; la feuille de route est le ticket #50.

État au 26 décembre 2026 (dernier travail : le [sprint 26](#sprint-26--prix-et-impôts-314-2612), #87, après le [sprint 25](#sprint-25--ranger-et-commercer-297-2512), #91, #87 et #59, après le [sprint 24](#sprint-24--défendre-et-prévoir-292-2512), #193, #78 et #48, et le [sprint pilote](#sprint-pilote-287-2412), #207, #285 et #286) : la **V1** « Edge of Empire » est en ligne (sprint 18, PR #165), avec les corrections de l'audit de la V1 (PR #180, #166 à #179). La mesure F9 sur l'ordinateur du PO donne environ 50 images/s : on garde la carte de 192 × 192 ; pas de mesure sur téléphone pour l'instant ; l'horloge suit le temps réel (point 17 de l'audit). Après la V1, le PO a choisi un petit sprint **« Confort »** (#117, #119 ; fusionné, PR #181), puis le sprint 19, **« Apocalypses »** (#60, #74, #78 ; fusionné, PR #182), puis le sprint 20, **« Le camp ennemi »** (#80 : le mode Conquête ; fusionné, PR #185). Le PO a ensuite choisi la **sorcière de la forêt** (#183) comme sprint 21 (fusionné, PR #186), avant la recherche. Le même jour, il a choisi un **nouveau style graphique** (décors façon Pop'n TwinBee, personnages façon Chrono Trigger, [direction artistique](12-direction-artistique.md)) : le villageois est redessiné (PR #190, fusionnée), puis tous les humains et les animaux (PR #191, à fusionner par le PO), puis tous les bâtiments (PR #192, à fusionner après la #191), puis l'environnement : sol, arbres, ressources, nuages, météo, ciel et minicarte (PR #194, à fusionner après la #192). Le même jour, la **musique et les bruitages en 8 bits**, fabriqués par du code (#59, décision 86, PR à fusionner). Le 20/12, le PO a demandé de finir d'abord le mode Cataclysme (décision 89) : la tornade (#75, livrée), puis la pluie de météorites et le métal céleste (#77, livrés), puis l'eau sur la carte (#73, livrée le 21/12, décision 90 : la mer sur un bord et des lacs), puis le tsunami et la digue (#76, livrés le 21/12) : le mode Cataclysme est complet. Le 21/12 aussi, toute l'interface de la partie suit la charte graphique de l'accueil (décision 92). Le 21/12 encore, la recherche et développement : la bibliothèque et l'arbre des techniques (#85), puis la forge du métal céleste (#86) ; une PR par nouveauté (décision 91). Le soir du 21/12, à la demande du PO, les six PR ouvertes (#219 recherche, #220 forge, #221 jumelles, #222 gorge, #231 charte, #232 zoom et coucou) sont regroupées dans une seule PR de fusion (PR #233, fusionnée). Le 22/12, quatre retouches suivent : le babil et le dézoom du coucou (#234), un dosage franc des couleurs vives (#235), la digue devenue un mur (#236) et les coups d'outils expressifs (#237, décision 94), regroupées à leur tour dans une seule PR (PR #238, fusionnée). Le 22/12 enfin, le PO a lancé le **sprint 23, « Pêche et marine »** (décisions 97 et 98) : livré, avec les deux îlots (#228) auxquels il a dit oui le même jour (décision 99). Le soir du 22/12, le sprint 23 (#245), l'anneau de sélection (#250), le zoom plus rapide (#246) et l'or, la pierre et le marché (#249) sont regroupés dans une seule PR, essayée dans Chromium (voir « Le regroupement du soir du 22/12 » ; PR #251, fusionnée). Le même soir, les **archers** et leurs flèches en cloche (#247, #248, décision 102 ; PR #253, fusionnée), puis le **raid ennemi par la mer** (#230, décision 103).

## 1. Le projet en bref
- RTS isométrique dans l'esprit d'Age of Empires II, en **Godot 4.3** (GDScript, rendu GL Compatibility), jouable dans le navigateur.
- Chaque fusion sur `main` déploie le jeu sur GitHub Pages.
- Le **PO** est un ancien BA/PM, pas développeur. Il parle **français** : toutes les réponses, la doc, les textes du jeu et les messages de commit sont en français.
- Claude fait tout le développement. Le PO relit, teste le jeu déployé et décide.
- Cadre : Moyen Âge, civilisation **bretonne** d'abord (prénoms bretons), Vikings et Japon féodal plus tard (#91).

## 2. État des sprints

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
| **Nouveau style (1) — personnages et animaux** | villageois (PR #190, fusionnée) ; artisan, soldat, sorcière, chevalier et animaux redessinés, échelle 1 (sans ticket, PR #191) | livré, PR #191 à fusionner |
| **Nouveau style (2) — les bâtiments** | les 14 bâtiments et leurs états, à la taille de l'emprise, échelle 1 (sans ticket, PR #192) | livré, PR #192 à fusionner après la #191 |
| **Nouveau style (3) — l'environnement** | sol, arbres « sucettes » par taille, ressources, grotte, nuages, saisons, météo, nuit, ciel et minicarte en pastel, échelle 1 (sans ticket, PR #194) | ✅ fusionné (PR #194) |
| **Retouches de l'environnement** | « couleurs vives » adoucies pour garder les pastels (sans ticket) | livré ; dosage franc du 22/12 (PR #235), ✅ fusionné (PR #238) |
| **Icônes d'action et têtes de loin** | icônes de la cible plutôt que de l'outil, têtes en médaillon au dézoom, humains et animaux (sans ticket) | livré, PR à fusionner |
| **Écran titre animé** | carte vivante survolée par une caméra de drone derrière le menu, premier point de la charte graphique (sans ticket) | livré, PR 202 (regroupe 199, 200, 201) |
| **Jumelles** | le bouton des inactifs devient des jumelles : retrouver ses personnages par métier (sans ticket) | livré, PR 202 (regroupe 199) |
| **Défense du village** | les soldats accourent quand un bâtiment est attaqué (décision 85) | livré, PR 202 (regroupe 200) |
| **Petits défauts d'interface** | #187 Échap ferme les Réglages, #188 fenêtre « Nouvelle partie » sans vide, #189 molette (pas un défaut du jeu) | livré, PR 202 |
| **Musique et bruitages 8 bits** | sons fabriqués par du code, musique qui suit la partie, 8 bruitages, volumes (#59, décision 86) | livré, PR à fusionner |
| **Érable roux et plumet** | une sixième espèce d'arbre aux quatre saisons ; un plumet rouge au chevalier dans son médaillon de loin (sans ticket) | livré, PR à fusionner |
| **Jumelles : le total, et survivants visibles dans les ruines** | chiffre des jumelles = tous les personnages ; ceux à l'abri dans un bâtiment en ruine errent sur son sol (demande du PO du 21/12, sans ticket) | livré (PR #221), ✅ fusionné (PR #233) |
| **La faille remplie d'eau : une gorge** | une faille qui touche la mer ou un lac se remplit et devient une gorge (demande du PO du 21/12, sans ticket) | livré (PR #222), ✅ fusionné (PR #233) |
| **La digue est un mur** | plus personne ne traverse une ligne de digues, même en escalier (sans ticket) | livré (PR #236), ✅ fusionné (PR #238) |
| **La charte dans toute l'interface** | les écrans de la partie habillés comme l'accueil : voile prune sur la carte, parchemin pour les fenêtres (décision 92, sans ticket) | livré (PR #231), ✅ fusionné (PR #233) |
| **Zoom et coucou sur le personnage choisi** | un clic ou un tap sur un seul personnage : la vue zoome sur lui, il fait coucou de la main (décision 93, sans ticket) | livré (PR #232), ✅ fusionné (PR #233) ; babil et dézoom centré (PR #234), ✅ fusionné (PR #238) ; plus rapides (PR #246), regroupement du soir du 22/12 |
| **Des coups d'outils expressifs** | hache, marteau, épée et pioche : élan, traînée, impact et éclat de bande dessinée (décision 94, sans ticket) | livré (PR #237), ✅ fusionné (PR #238) |
| **Les dessins qui manquaient** | le chevalier fait coucou depuis sa selle ; le métal céleste porté et sa pastille ont leurs dessins, au lieu de ceux de l'or (22/12, sans ticket) | ✅ fusionné (PR #244) |
| **L'anneau de sélection affiné** | un trait d'or en pixel art, aux pixels de la même taille que ceux des dessins ; il épouse la coque des bateaux et tourne avec elle (retour du PO du 22/12, sans ticket) | livré (PR #250), regroupement du soir du 22/12 |
| **L'or, la pierre et le marché** | rochers doublés et isolés loin de la ville (décision 100), marché simple (décision 101, sans ticket) | livré (PR #249), regroupement du soir du 22/12 |
| 22 — Recherche et développement | #85 bibliothèque et techniques (PR #219) ; #86 forge (PR #220) ; #77 livré | livré, ✅ fusionné (PR #233) |
| **23 — Pêche et marine** | #223 bateaux et rive, #224 pêche à la ligne, #225 port de pêche et barque, #226 chantier naval et transport, #227 navire de guerre, #229 tempête et tsunami en mer, #228 deux îlots au large | livré (PR #245), regroupement du soir du 22/12 |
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
| **Sprint pilote** | #207 « Poser » et « Annuler » bien visibles au doigt, #285 limon fertile et #286 coquillages après un tsunami ; enchaînés par une tâche planifiée (#287, décision 117) | 🟡 livré (PR #288, #289, #290 dans la branche du sprint), ✅ fusionné (PR #291) |
| **24 — Défendre et prévoir** | #193 la palissade du village et sa porte, #78 l'observatoire et son astronome, #48 la marche animée avec une charge (#292, décisions 118 et 119) | ✅ fusionné (PR #294) |
| **25 — Ranger et commercer** | #91 (première tâche) les dessins rangés par civilisation, #87 (première partie) la monnaie et le marchand de passage, #59 (en partie) les sons de la nature (#297, décision 120) | ✅ fusionné (PR #302) |
| **26 — Prix et impôts** | #87 (deuxième partie) le cours de l'offre et de la demande, les impôts (#314, décision 123) | 🟡 livré, PR à essayer et à fusionner par le PO |
| Backlog | #49, #59 (suite : voix, apocalypses), #81, #87 (suite : attaque du marchand, autres villages, grands projets), #91 (suite : Vikings et Japon), #93, #94 | — |

La PR #98 (doublon d'un correctif déjà dans `main`) a été fermée à la demande du PO.

Les tickets #146 à #149 ont été fermés au lancement du sprint 18. #150 à #153 sont livrés par la PR du sprint 18 : à fermer à sa fusion. Les tickets #141, #142, #144, #145, #155, #156 (et ceux des sprints précédents restés ouverts, comme #56 et #79) sont livrés mais encore ouverts sur GitHub : à fermer quand le PO le souhaite.

## 3. Sprint 10 : construction et artisan (terminé)

### Ordre retenu (pour que le jeu reste jouable après chaque ticket)
1. **#53 Construction** — la maison sert de premier bâtiment constructible, affichée en bloc de couleur tant qu'elle n'est pas dessinée.
2. **#90 Maison** — dessin bois + états de dégâts, +5 places de population, plafond 50.
3. **#70 Pierre** — nouvelle ressource (carrières, récolte, compteur, icône), choix bois ou pierre à la pose, maison en pierre.
4. **#54 Artisan** — classe `Artisan extends Human`, production au Town Center, répare 10× plus vite, sprites.
5. **#55 Usure et entretien** — fondations, jauge d'entretien, coefficient de destruction, effondrement.
6. PR du sprint 10.

### #53 : terminé (commit `#53 Construction de bâtiments`)
- `resources/batiments.cfg` (catalogue modifiable par le PO : coût, PV, travail, emprise, couleur) et `scripts/building_catalog.gd`.
- `scripts/costs.gd` : prix en dictionnaire `{"bois": 30}`, mis en mots (« 225 bois et 50 or »).
- `scenes/entities/building.gd` : base commune `Building` (emprise, PV, sélection, zone de clic, états de dégâts, réparation multi-ressources, file de production générique, chantier en 3 étapes, travail par bâtisseur, qualité des fondations, remboursement à l'annulation, bloc de couleur sans dessin). `TownCenter` en hérite.
- `classes.cfg` : `cout_production`, `duree_production`, `places`, lus par `UnitStats.production_*` ; `game.villager_cost_wood()` remplace l'ancienne constante.
- `Human` : états `GOING_TO_BUILD` / `BUILDING`, `go_build`, `stop_build`, signal `build_tick`, `build_work` (expérience future, #64).
- `game.gd` : liste `_buildings`, réserves (`stock`, `can_afford`, `pay`, `refund`), menu Construire, fantôme de placement, `place_building`, fin de chantier, `cancel_site`, clic droit générique, F4 sur le bâtiment sélectionné.
- UI : `build_menu.gd`, `building_panel.gd`, `placement_ghost.gd`. Le panneau du bâtiment ne s'affiche que si aucun villageois n'est sélectionné.
- Textes (narrateur, bulles), article d'encyclopédie `construction.md`, dessins du chantier (`make_construction_site.py`), atelier republié, docs 02/03/05/09 en 🟢.
- Tests : `tests/test_construction.gd` (30 vérifications) ; suite complète verte dans les deux passes.
- La maison se construit mais ne donne pas encore de places : c'est #90.

### #90 : terminé (commit `#90 Maison : population`)
- `House extends Building` (`scenes/entities/house.gd`) : dessin breton en bois et ses états de dégâts, tirés par `tools/pixel-art/make_house.py` ; `BuildingCatalog.instantiate(id)` choisit la classe.
- Places : clé `places` dans `batiments.cfg` (maison 5), `TownCenter.PLACES` 10, `Building.get_places()` (terminé et debout), `game.pop_capacity()` plafonnée à `POP_LIMIT` 50.
- Production : refus « Population maximum : construisez une maison » (ou « … atteinte (50) ») ; une unité prête sans place attend dans la file (`Building.room_check`).
- Textes : narrateur `maison_finie`, `places_perdues`, `population_max` réécrit, `batiment_detruit` remplace endommagé/en feu ; bulle `maison_finie` ; article `maison.md`, `population.md` réécrit.
- Tests : `tests/test_house.gd` (20 vérifications), zones de clic de la maison.
- 🟡 Un Town Center en ruine ne donne plus de places.

### #70 : terminé (commit `#70 Pierre et choix bois ou pierre`)
- `ResourceNode.Type.STONE` (ajouté à la fin de l'enum), 8 carrières (`game.STONE_COUNT`), `_stone`, compteur du bandeau entre bois et or, toast « +30 pierre déposée », bulle `ordre_pierre`, narrateur `pierre_epuisee`, article `pierre.md`.
- Dessins tirés de ceux de l'or par `tools/pixel-art/make_stone.py` (recoloration) ; maison en pierre (granit, ardoise) dans `make_house.py`.
- Matériau : `Building.build_material` (« material » est déjà une propriété de Godot), `BuildingCatalog.cost/max_hp/work(id, material)`, `stone_cost()` (la règle), `materials(id)`, clés optionnelles `materiaux` et `cout_pierre` dans `batiments.cfg`.
- Menu : un bouton par bâtiment et par matériau ; `build_requested(type_id, material)` ; `start_placement` et `place_building` prennent le matériau ; ligne « Matériau » dans la fiche.
- Tests : `tests/test_stone.gd` (21 vérifications).
- Les résistances (usure #55, attaques #56, cataclysmes #74-#76) restent à faire dans leurs tickets.

### #54 : terminé (commit `#54 Artisan`)
- `Artisan extends Human` (`scenes/entities/artisan.gd`) : ses dessins, tirés de ceux du villageois par `tools/pixel-art/make_artisan.py` (chemise bleue, tablier de cuir, marteau). Toutes ses compétences viennent de sa fiche (`classes.cfg` : construction 10 → réparation 5 PV/s, travail 10/s, maîtrise 80 %).
- `classes.cfg` : prix 50 bois et 25 or, 8 s, 1 place.
- `game.gd` : `_villagers` et la sélection sont des `Array[Human]` ; `_make_human(class_id)` ; bouton « Produire artisan » (`_artisan_button`, sa barre et sa pastille), production générique ; toast « Nouvel artisan / Nouvelle artisane » ; narrateur `artisan_produit` ; l'aide nomme la sélection (`_selection_name()`).
- Article `artisan.md` ; réparation et construction le citent.
- Tests : `tests/test_artisan.gd` (25 vérifications).

### #55 : terminé (commit `#55 Usure et entretien`)
- Règles et réglages dans `scripts/upkeep.gd` (`Upkeep`) : usure selon la composition et les fondations, coefficient de destruction, seuils, effondrement, coût, vitesse, reprise.
- `Building` : `upkeep`, `wears` (réglé par `game.wear` ; les tests l'éteignent par défaut via `wants_wear()`), `wear()`, `maintain()`, `collapse()`, `destruction_coefficient()` appliqué dans `take_damage`, dessin négligé (`_neglected_texture()`), reprise des fondations (`start_rework`, travail via `add_work`, signaux `upkeep_threat`, `collapse_warning`, `collapsed`, `rework_finished`).
- `Human` : `maintain_rate()`, `can_rework()` (artisan) ; le même ordre que la réparation entretient une fois les PV remontés.
- `game.gd` : `_maintain_tick`, alertes, effondrement (blessures, file remboursée), `rework_foundations()` et bouton de la fiche (`BuildingPanel` : lignes Entretien et Dégâts subis).
- Dessins négligés (`make_neglected.py`), récits `entretien`, `entretien_sans_materiaux`, `menace_effondrement`, `effondrement`, `reprise_fondations`, bulles `ordre_entretien`, `entretien_fini`, article `entretien.md`.
- Tests : `tests/test_upkeep.gd` (37 vérifications).
- Météo (#58) : l'usure suit `Conditions.wear` (orage ×1,5, neige ×1,25), depuis le sprint 12.

### Valeurs proposées dans le sprint 10 (toutes validées par le PO le 15/12 : docs/11, décisions 25 à 31)
- Travail de la maison : 60 (un villageois seul en 1 min, l'artisan en 6 s) ; version pierre ×1,5.
- Maîtrise d'un bâtisseur = (construction + intelligence) × 5 % → villageois 25 %, artisan 80 %, soldat 20 %, chevalier 30 % (colle aux repères du PO).
- Version pierre (#70) : total = 1,25 × bois ; bois = arrondi à 5 de total/3 ; pierre = arrondi à 5 (au plus proche, demi vers le haut) du reste. Retrouve tous les chiffres de `docs/05`.
- Échafaudage à partir de 50 % du travail ; un chantier démarre à 1 PV.
- Usure (#55) : un mois = 30 minutes de jeu tant que le calendrier n'existe pas ; sous 25 %, −5 % de PV par minute ; alerte 5 s avant l'effondrement ; entretien 0,1 %/s par point de construction ; reprise des fondations = moitié du travail du chantier.

## Sprint 12 : Monde vivant (un commit par ticket)
- **#57 Le temps qui passe** : `GameClock` (journée 10 min, mois 3 journées = 30 min, saison 3 mois), `Conditions` (nuit, lumière, froid, vitesse, récolte, vue, usure, fatigue, activité animale, abris), lumière par `CanvasModulate`, horloge en haut à droite (`ClockDisplay`), menu de la partie (`GameMenu` : vitesse lente/normale/rapide = `Engine.time_scale` 0,5/1/2, ambiance), lucioles, fenêtres du Town Center éclairées. F6 moment suivant, F8 +1 mois.
- **#51 Le monde vivant** : `Ambience` (ombres de nuages, nuages, vent dans les arbres et l'herbe, oiseaux en vol et posés, papillons, fumée, poussière, copeaux, scintillement, feuilles), petit gibier chassable (`SmallGame` : lapins, cerfs). F9 images par seconde.
- **#58 La météo** : `Weather` + `resources/meteo.cfg` (8 temps, voisins, durées, effets, foudre), sol par shader (`GroundOverlay` : neige, flaques, herbe jaunie), `WeatherFX` (pluie, neige, brouillard, chaleur, éclairs). F7 temps suivant.
- **#72 Climat et saisons** : `Climate` + `resources/climats.cfg` (tempéré jouable, 4 autres « bientôt »), choix à l'écran titre (`Settings.climate`), saison avec la date, météo/froid/décor par saison, arbres roux et nus (`make_seasonal_trees.py`), changement progressif pendant le premier mois.
- **#97 Sentiers** : `Trails` (passages par tuile, image d'un pixel par tuile lue par le shader du sol), repousse mensuelle.
- Tests : `test_clock`, `test_living_world`, `test_weather`, `test_climate`, `test_trails` ; drapeaux de `base_test` : `wants_ambience`, `wants_small_game`, `wants_weather` (faux par défaut), climat tempéré et vitesse normale forcés.

### Valeurs proposées dans le sprint 12 (🟡, à valider par le PO)
- Ombres des objets fixes (elles ne tournent pas avec le soleil) ; froid de la nuit −10 % de force à plus de 3 tuiles d'un bâtiment.
- Gibier : 4 lapins (25 de nourriture), 3 cerfs (80) ; fuite à 2 tuiles, sur 3 tuiles.
- Météo : durées, fréquences, effets et foudre de `meteo.cfg` (pluie −10 %, neige −20 % et froid, orage usure ×1,5, brouillard vue −40 %, canicule récolte −10 %).
- Saisons du tempéré : fréquences, froid (été sans froid, hiver froid le jour), teintes de l'herbe dans `climats.cfg` ; décor qui change pendant le premier mois.
- Sentiers : humains et animaux comptés. Seuils 10 / 33 / 83, repousse d'un état par mois et marche +10 % sur un sentier : décidés par le PO (question 45).

## Sprint 13 : La vie des personnages (un commit par ticket)
- **#120 / #121 Sélection au doigt** : taper un des siens le sélectionne, taper ailleurs donne l'ordre ; bouton ✕ ; appui long = mode « Multi-sélection » (`MultiSelectBar`), Ctrl+clic et Maj+rectangle à la souris.
- **#64 Âge et expérience** : `Life` (une par personnage, humains et animaux) et `LifeRules` qui lit `resources/vie.cfg`. Espérance 8 à 12 mois, vieillissement, apprentissage par la pratique, étoiles du potentiel. F8 fait vieillir d'un mois.
- **#65 Fatigue** : jauge 0 à 100 par activité, repos selon le lieu (maison ×2), malus au-delà de 50 et 80 %, état `RESTING`. Décision du 16/12 après l'outil d'équilibrage : récolte 3, marche 1 par minute.
- **#68 Santé et alimentation** : forme physique, repas mensuel (`game.eating`), souffrance « ! », guérison au repos.
- **#66 Entraînement** : bouton « S'entraîner », +1 % d'attaque et de défense par période, plafond +25 %.
- **#67 Outil d'équilibrage** : `tools/balance/simulate.py` (lit `vie.cfg` et `classes.cfg`), résultats dans `tools/balance/resultats/`. Reste signalé : l'entraînement donne +25 % en 9 mois avec seulement 5 min par mois.
- **#71 Fermes** : `Farm extends Building` (on marche à travers), champ de 300 nourriture (`ResourceNode.farm`), chaume à ressemer pour 30 bois, rien en hiver tempéré, baies ×1,25 l'été (`climats.cfg` : `cultures`, `baies`).
- **#69 Naissances et arrivées** : `Wildlife` (`scripts/wildlife.gd`) ; petits (`Animal.growth`, dessins `boarlet_*`, `fawn_*`, `kit_*`, au nouveau style par `make_animals_v2.py`), arrivées par le bord la nuit, plafond 40. Drapeau de test `wants_renewal()`.
- **#89 Retraite** : trop vieux = rendement ×0,25 (`Human.work_efficiency`), bouton « Mettre à la retraite », remplaçant au prix normal, « Renouveler les anciens » et case automatique au Town Center.
- **#88 Humeur** : états (faim, épuisement, froid, maladie, surmenage, chaleur), fierté et fête, les 8 scénarios (rendement, refus, grève, départ, fête, deuil, contagion), visage du village dans le bandeau.
- Encyclopédie : espaces insécables dans les guillemets (le « » » seul en début de ligne, recette du sprint 12).
- Tests : `test_tap_select`, `test_multi_select`, `test_age`, `test_fatigue`, `test_fitness`, `test_training`, `test_farm`, `test_births`, `test_retirement`, `test_mood_effects` ; drapeaux `wants_gauges()` et `wants_renewal()` (faux par défaut).

### Valeurs proposées dans le sprint 13 (🟡, à valider par le PO)
- Ferme : 300 nourriture par champ, 30 bois pour ressemer, travail 40.
- Faune : meute de 6 au plus, 10 lapins, 8 cerfs, plafond 40, 15 % de chance d'arrivée par nuit (50 % si la faune a fondu de moitié). Lapins et cerfs : un petit par couple et par mois.
- Humeur : seuils (très content 75, refus sous 20, grève à 50 % du village, fin sous 30 %, départ après un mois), poids des états, contagion 20 % plafonnée à 15 points.

## Sprint 14 : À l'échelle (un commit par ticket)
Décision du PO du 16/12 : vraies proportions maintenant (sprints 14 et 15), « réalisme lisible » ; tuile de 3 m, 30 pixels par mètre au zoom 1 (un humain de 1,65 m garde ses 50 pixels). Proposition : Claude Doc « Proposition : vraies proportions et grande carte » ; images dans `/mnt/project-files/echelle-reelle/`.
- **#124 Échelle** : `Echelle` (`scripts/echelle.gd`, `resources/echelle.cfg`) ; vitesses en m/s et vues en mètres dans `classes.cfg` ; marche isotrope (aussi vite vers le bas que vers la droite) ; carte des tests fixe (`test_map_size()`, 32 × 32).
- **#125 Bâtiments** : emprises réelles (Town Center 6 × 6, maison 3, caserne et écurie 5, ferme 8) ; `Building.look_scale()` agrandit les dessins d'avant en attendant l'habillage.
- **#126 Arbres** : `TreeSizes` (`resources/arbres.cfg`) : jeune 7 m, adulte 14 m, grand 20 m. Tap : une petite ressource passe avant un feuillage. Zone libre de 2 tuiles autour du Town Center. Contournement des bâtiments corrigé (un personnage qui longe un mur ne le traverse plus).
- **#136 Espèces d'arbres** (demande du PO) : sapin, pin parasol, bouleau, saule pleureur en trois saisons (`tools/pixel-art/make_tree_species.py`), en bosquets ; le chêne garde ses étapes de coupe ; zone de clic calculée sur les dessins. Le chêne agrandi paraît grossier : à redessiner avec l'habillage.
- **#127 Animaux et ressources** : lapin 30 cm, cerf 1,75 m, chevalier 2,4 m, rochers 2,5 m (`ROCK_SCALE`), buissons 1,2 m (`BUSH_SCALE`) ; au doigt, un animal se touche dans un carré de 44 pixels d'écran.
- **#128 Caméra et lisibilité** : zoom 0,2 à 2,5 multiplicatif ; vue de loin (`LodLayer`) sous 0,3 (0,45 avant la recette) ; arbres et bâtiments transparents devant les siens (le clic reste au premier plan).
- **#129 Distances** : toutes en mètres dans `resources/distances.cfg` (`Distances`) ; trajets de récolte dans `tools/balance/simulate.py`.
- **Recette dans Chrome** (`tests/acceptation/RESULTATS-2026-12-16-sprint14.md`) : 5 défauts corrigés (zoom de départ 0,5, narrateur et chronique avec les espaces insécables, nombre et unité insécables, vue de loin sous 0,3, ligne d'aide qui passe à la ligne).
- Tests : `test_scale`, `test_trees`, `test_far_view` ; aides `free_site()`, `park_others()`, `clear_resources_at()`, drapeau `wants_tree_sizes()` (faux : jeunes chênes). Plusieurs tests rendus robustes aux grands arbres et à la carte de 32 × 32.

### Valeurs proposées dans le sprint 14 (🟡, à valider par le PO)
- Arbres : parts des tailles (50 / 40 / 10 %) et des espèces (chêne 30, sapin 25, bouleau 20, pin 15, saule 10 %), bosquets (4 tuiles, 7 fois sur 10).
- Distances de `distances.cfg` (reprises des valeurs en tuiles d'avant, converties).
- Le jeu démarre au zoom 0,5 (recette : au zoom 1, le Town Center remplissait l'écran) ; les tests gardent le zoom 1 (`game.start_zoom`).

## Sprint 15 : La grande carte (un commit par ticket)
Ordre suivi : #130, #131, #132, #133, #135, #134, puis la recette.
- **#130 Sol et performances** : herbe en un seul bloc (`GrassGround`, `scenes/world/grass.gdshader`) ; index spatial (`SpatialGrid`, cases de 8 tuiles) pour les ressources (`ResourceNode.index`) et les personnages (`Unit.crowd`) ; personnages hors de l'écran endormis (`sleep_offscreen`, animation seulement à l'écran) ; vent et touffes seulement à l'écran, pas de vent sous le zoom 0,35 ; F9 : images par seconde et objectif (60 sur ordinateur, 30 sur mobile) ; narrateur « fluidité » après 15 s sous 60 % de l'objectif.
- **#131 Recherche de chemin** : `PathGrid` (AStarGrid2D, cases de 1,5 m, pas de diagonale entre deux obstacles), chemins lissés et gardés en cache ; arbres, rochers et bâtiments bouchent leurs cases (une ferme se traverse) ; un chemin partagé par un groupe ; refus « Impossible d'y aller » ; grand détour et ordre lointain dits par une bulle. Repli `direct_walk` pour les animaux coincés.
- **#132 Génération** : `MapGen` (`scripts/map_gen.gd`, réglages `resources/carte.cfg` lus par `Carte`) : 192 × 192 tuiles, forêts en massifs, clairières, bosquets, collines, gisements groupés, départ équitable, tout relié au village ; graine affichée dans le menu (« Rejouer cette carte ») et réglable sur l'écran titre ; chaque étape a son tirage (`map_rng`). Les tests gardent l'ancienne carte semée au hasard (`wants_landscape()` faux) et une graine fixe.
- **#133 Grottes** : `Cave` (`scenes/entities/cave.gd`, dessin `make_cave.py`), 10 × 8 tuiles, entrée de 2 tuiles ; une pour 100 × 100 tuiles, loin du village, anneau de pierre, entrée toujours reliée (`MapGen._place_caves`, `_link_caves`, tirage à part) ; les premières meutes y vivent (`BoarPack.setup_in_cave`) ; abri de 20 humains refusé tant qu'une meute y vit ; fiche (`CavePanel`) avec « Faire sortir ».
- **#135 Camps de récolte** : `Camp` (`scenes/entities/camp.gd`, dessins `make_camps.py` à la bonne taille) ; clé `depot` dans `batiments.cfg` ; `Building.accepts()` et `Building.nearest_depot()` ; les récolteurs vont au dépôt le plus proche qui accepte leur charge ; conseil du narrateur après un trajet de plus de 45 m sans camp.
- **#134 Mini-carte** : `MiniMap` (`scenes/ui/mini_map.gd`) en bas à droite ; fond tiré du plan, mis à jour quand une ressource disparaît ; bâtiments, personnages et cadre de la vue 5 fois par seconde ; clic ou toucher pour y aller, clic droit pour envoyer la sélection ; plus grande au doigt ; bouton « Carte » ou touche M. La caméra ignore un doigt posé dessus (`IsoCamera.ui_blockers`).
- **Recette dans Chrome** (`tests/acceptation/RESULTATS-2026-12-16-sprint15.md`) : 4 défauts corrigés (meute de grotte présentée comme une meute d'arbre, « Le chantier de le camp », menu « Construire » qui débordait sous la barre d'aide, mini-carte sous la barre d'aide sur deux lignes).
- Tests : `test_big_map`, `test_pathfinding`, `test_map_gen`, `test_caves`, `test_camps`, `test_mini_map` ; aide `move_resource()` (l'index spatial suit tout de suite).

### Valeurs du sprint 15 (🔵, validées par le PO le 16/12)
- Carte : 192 × 192 tuiles ; forêts 27 % (82 % d'arbres dans un massif), collines 12 %, 3 groupes d'or et 3 de pierre de 4 à 7 rochers pour 100 × 100 tuiles ; départ équitable (rien à moins de 21 m, un bois entre 27 et 45 m, or et pierre entre 36 et 60 m) ; faune 6 meutes, 8 lapins, 6 cerfs.
- Grottes : une pour 100 × 100 tuiles, à 30 tuiles au moins du Town Center et 40 l'une de l'autre, 6 à 10 rochers autour, 20 places.
- Camps : 100 bois, 200 PV, emprise de 3 tuiles, 50 de travail ; conseil après 45 m de trajet.
- Déplacements : grand détour au-delà de 1,5 fois la ligne droite (et 12 m de plus), ordre lointain à 60 m.
- Fluidité : objectif 60 images/s sur ordinateur, 30 sur mobile ; avertissement après 15 s sous 60 % de l'objectif.
- Mini-carte : 240 pixels de large à la souris, 300 au doigt.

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

## Sprint 19 : Apocalypses
Choix du PO du 17/12 (« C puis A », décision 80) : après le sprint Confort. Un commit par ticket, dans l'ordre #60, #74, #78, plus un commit de corrections de la recette.
### Ce qui est livré
- **#60 Socle commun** :
  - `resources/apocalypses.cfg` : `[frequence]` (rares 40 à 60 min, normales 25 à 40, fréquentes 12 à 20, `defaut` « rare », `premiere` 20 min), `[zone] village` 120 m, `[signes]` (`avance` 10 s, `animaux` 60 m), `[alarme] distance` 150 m, `[abri] places` 15.
  - `Apocalypses` (`scripts/apocalypses.gd`, nœud enfant de la partie) : tire le moment, le type (`KINDS`, seulement `seisme`), l'épicentre et la magnitude ; signaux `forecast` (la prévision), `signs` (10 s avant), `struck`, `false_alarm`. La prévision passe par `seer` (une fonction qui rend `{nom, avance, fausses}` ou `{}`) : elle annonce toute vraie apocalypse, et ajoute des fausses alertes au taux p/(1−p) pour que p alertes sur 10 soient fausses. `trigger()` (touche F2 de mise au point, tests), `add_aftershock()`, `to_dict`/`load_dict` (clé `apocalypses` de la sauvegarde, avec le réglage de la partie).
  - Réglage « Apocalypses » de l'écran titre (`Settings.apocalypses`, gardé) ; seulement en Survie et Village paisible (`Game.has_goal()`). `Game.apocalypse_frequency` le force (les tests : `wants_apocalypses()` rend « jamais » par défaut).
  - Bouton « Alarme » / « Fin d'alerte » après « Pause » (`Game.sound_alarm`, `end_alarm`) : chacun court à l'abri le plus proche qui a de la place, sinon à la Maison commune, et reprend sa tâche à la fin, sauf s'il a reçu un autre ordre entre-temps (`Human.go_refuge`, `end_alarm`, `_check_refuge`).
  - L'abri : `Shelter extends Building` (`scenes/entities/shelter.gd`), `[abri]` dans `batiments.cfg` (100 bois, 300 PV, travail 100, emprise 3, bois), dessins `shelter*.png` tirés par `tools/pixel-art/make_shelter.py`.
  - Secousse de la caméra : `IsoCamera.shake(force, secondes)` (classe nommée depuis ce sprint).
  - Récits `alarme`, `prevision`, `signes`, `signes_seisme`, `fausse_alerte`, `abri_finie` ; articles `apocalypses.md`, `abri.md` (nouveau thème « Les apocalypses »).
  - Tests : `test_apocalypses` (37 vérifications).
- **#74 Séisme** (`Game._earthquake`, réglages `[seisme]` et `[renfort]` d'`apocalypses.cfg`) :
  - Dégâts : `Game.quake_damage(e, b)` = PV max × `degats` (10 %) × magnitude × (1 − distance / rayon) × `Building.quake_factor()` (bois 0,6, pierre 1, renfort 0,5, × coefficient de destruction de l'entretien). Un bâtiment qui n'y survit pas appelle `collapse()` : il blesse ceux qui sont tout près.
  - `Unit.stun(secondes)` : immobile et vacillant (`stun_left`), sauf à l'abri ; `etourdi` 1 s par point de magnitude.
  - `ResourceNode.knock()` : l'arbre penche (étape « penché »), il garde son bois ; sauvegardé (`penche`).
  - Fissures : `Cracks` (`scenes/world/cracks.gd`), qui s'effacent en 2 min ; `Game.open_veins` ouvre des filons d'or et de pierre le long des fissures (0,5 par point de magnitude).
  - Une ou deux répliques (magnitude − 2) entre 60 et 180 s après.
  - « Renforcer contre les séismes » (fiche du bâtiment, seulement quand les apocalypses sont actives et qu'il y a un artisan) : `Game.reinforce_foundations`, `Building.start_reinforce` (même mécanique que la reprise des fondations, `rework_kind` « renfort »), prix `Building.reinforce_cost` (20 % du prix, moitié bois moitié pierre, 10 de chaque au moins), travail 25 %. Sauvegardé (`renfort`, `reprise_type`).
  - Récits `seisme`, `replique` ; article `seisme.md`.
  - Tests : `test_earthquake` (35 vérifications).
- **#78 Sorcière** (l'observatoire reste pour la recherche, #85) :
  - `WitchHut extends Building` (`[hutte_sorciere]` : 75 bois, 150 PV, travail 100, emprise 2, bois, produit `sorciere`) ; dessins `witch_hut*.png` par `tools/pixel-art/make_witch_hut.py`.
  - Classe `sorciere` (`classes.cfg` : 50 or, 1 place, intelligence 12) ; `Witch extends Human`, toujours une femme ; dessins `witch*.png` et `portrait_witch.png` recolorés par `tools/pixel-art/make_witch.py`.
  - Une sorcière par hutte : `Game.witch_huts()`, `witches_wanted()`, refus « Chaque hutte loge une seule sorcière ».
  - `Game.seer_info()` : la meilleure sorcière vivante ; `avance` 600 s (une journée de jeu), `Witch.false_rate()` = 0,4 − 0,03 par point d'intelligence gagné − 0,01 par mois au village, plancher 0,15 (`[sorciere]` d'`apocalypses.cfg`). Une sorcière qui arrive annonce aussitôt ce qui vient dans la journée.
  - Récits `hutte_sorciere_finie`, `sorciere_produit` ; article `sorciere.md` ; l'aide dit « une sorcière ».
  - Tests : `test_witch` (25 vérifications : rappel de 100 %, délai, taux de fausses alertes).
- Recette : `tests/acceptation/RESULTATS-2026-12-18-sprint19.md` ; deux défauts trouvés et corrigés (le bouton « Alarme » passait au-dessus de l'encyclopédie ; le narrateur racontait l'alarme comme une fuite de « peureux »). Captures dans `/mnt/project-files/recette-sprint19/`.
- Tests : 81 fichiers, 1 924 vérifications, vertes en passe normale et en passe lente.
### Valeurs proposées (🟡, à régler en jouant)
- Abri : 15 places ; alarme : abri à 150 m au plus.
- Séisme : magnitude 2 à 5, 24 m de rayon par point, 10 % des PV par point à l'épicentre ; bois ×0,6, renfort ×0,5 ; 1 s d'équilibre perdu par point ; 8 % des arbres par point ; un filon tous les deux points ; une ou deux répliques ; fissures 2 min.
- Renfort : 20 % du prix (10 bois et 10 pierre au moins), 25 % du travail.
- Sorcière : intelligence 12, 10 s de production ; −3 points de fausses alertes par point d'intelligence, −1 par mois, plancher 15 %.
### Points à surveiller
- La Maison commune est en pierre : un fort séisme tout près peut lui enlever la moitié de ses PV ; mal entretenue, elle peut s'effondrer (et en Survie, la partie est perdue).
- Aucun son pour le grondement (le jeu n'a pas encore de sons).
- La hutte et l'abri ne sont pas dans l'atelier de dessin (comme l'hôpital et les camps).
- Les personnages à l'abri pendant une sauvegarde ressortent au chargement (l'alerte n'est pas gardée).
### Reste à faire
- L'observatoire (#78, deuxième partie) attend la technique « Astronomie » (#85, sprint 22) ; les autres apocalypses du catalogue (#60, docs/08) suivront.
- ~~Nouveau principe de la sorcière~~ : livré au sprint 21 (#183, voir plus bas). Le principe voulu par le PO (18/12) : elle ne se produit plus ; c'est une entité indépendante qui vit dans la forêt, comme la faune. Elle amadoue les personnages qui passent près d'elle, s'approche du village à son gré pour « crier à l'apocalypse », et cherche à renverser le village en manipulant les esprits. Questions ouvertes dans #183 (ses prévisions restent-elles vraies, effets sur les personnages, sort de la hutte).
- Fermer #60, #74 et la partie sorcière de #78 sur GitHub, et ranger les tickets livrés et les jalons, quand le PO le valide.

## Sprint 20 : Le camp ennemi
Lancé le 18/12 (« Go la suite » du PO), selon la feuille de route (#50). Un commit pour #80, un commit de corrections de la recette, puis la documentation. La refonte de la sorcière reste au backlog (consigne du PO).
### Ce qui est livré
- **#80 Camp ennemi** : un troisième mode de jeu, **« Conquête »** (`modes.cfg` `[conquete]`, `GameModes.CONQUEST`, bouton entre « Survie » et « Village paisible » à l'écran titre). On gagne en détruisant la caserne et l'écurie ennemies, on perd si la Maison commune tombe. Pas de vagues de Survie dans ce mode : c'est le camp qui attaque.
  - `resources/camp_ennemi.cfg` : `[general]` (distance, annonce, relève, laisse, quel bâtiment forme quelle classe) et une section par difficulté (gardes, première attaque, intervalle, compositions des attaques ; la dernière revient jusqu'à la chute du camp).
  - `EnemyCamp` (`scripts/enemy_camp.gd`, nœud enfant de la partie) : emplacement vers le coin le plus éloigné de la Maison commune (`site_for`), plan de 17 × 13 tuiles (caserne, écurie, palissade à deux portes de 3 tuiles tournées vers le village, postes de garde), calendrier des attaques (signaux `warned`, `launched`, `repelled`, `producer_lost`, `fallen`), sortie par la porte du bâtiment qui forme la classe, gardes qui reprennent leur poste et ne poursuivent pas au-delà de la laisse, relève par la caserne tant qu'elle est debout. `F10` (mise au point) avance aussi l'attaque suivante.
  - `MapGen` réserve l'emplacement du camp (`camp_top`, `camp_size`) : rien n'y pousse, et les grands arbres sont éclaircis devant ses portes.
  - Bâtiments ennemis : `Building.faction` (adjectif « ennemi(e) » dans `factions.cfg`, `Building.is_own()`), dessins aux couleurs de l'ennemi pour la caserne et l'écurie (`TEX_ENEMY`), `Palisade extends Building` (`[palissade]` dans `batiments.cfg`, 120 PV, `constructible=false` : absente du menu « Construire » ; un pan détruit laisse passer). Dessins par `tools/pixel-art/make_enemy_camp.py`, entrés dans l'atelier.
  - Le joueur : clic droit (ou appui) sur un bâtiment ennemi = ordre d'assaut (`Game.order_siege`, bulle « ordre_assaut ») ; la fiche d'un bâtiment ennemi dit ce qu'il forme et quand part la prochaine attaque, sans bouton ; l'objectif en haut au centre tient sur deux lignes (« Conquête : 2 bâtiments à abattre », puis « attaque dans 4:12 · 3 assaillants ») ; toast et minicarte au départ (« Le camp ennemi est au nord »), toast une minute avant chaque attaque. Les bâtiments ennemis ne comptent ni dans l'entretien, ni dans les abris, ni dans les alertes « attaqué ».
  - Sauvegarde : clé `camp` (temps, attaque suivante, annonce, PV de chaque bâtiment et pan, gardes, assaillants en route) ; les bâtiments ennemis ne sont pas dans la liste du joueur.
  - Récits `objectif_conquete`, `camp_prepare`, `camp_attaque`, `camp_attaque_repoussee`, `camp_batiment_detruit` ; article `camp-ennemi.md` (thème « Les ennemis ») ; `modes-de-jeu.md` et `ennemis.md` relus.
  - Tests : `test_enemy_camp` (81 vérifications), `test_peaceful` (trois modes).
- Recette : `tests/acceptation/RESULTATS-2026-12-18-sprint20.md` ; un défaut trouvé et corrigé (l'objectif passait sur trois lignes dans le navigateur). Captures dans `/mnt/project-files/recette-sprint20/`.
- Tests : 82 fichiers, 2 005 vérifications, vertes en passe normale et en passe lente.
### Valeurs proposées (🟡, à régler en jouant)
- Camp à 210 m de la Maison commune ; attaque annoncée 60 s avant ; garde remplacé en 90 s ; laisse des gardes 24 m.
- Facile : 3 gardes, première attaque à 10 min, puis toutes les 5 min, de 1 pillard à 4 pillards et 2 chevaliers. Normale : 4 gardes, 9 min puis 4 min 30, jusqu'à 6 pillards et 3 chevaliers. Difficile : 6 gardes, 8 min puis 4 min, jusqu'à 8 pillards et 4 chevaliers.
- Palissade : 120 PV par pan (10 bois, pour le jour où le joueur pourra en bâtir).
### Points à surveiller
- Le PO n'a pas encore joué une Conquête entière : la difficulté (le rythme des attaques, la solidité de la caserne et de l'écurie) est à régler en jouant.
- Un grand arbre peut encore cacher une partie du camp vu de face (la silhouette des personnages reste visible).
- Le camp n'a pas d'économie ni de technique : il ne s'améliore pas avec le temps, seules les compositions grossissent.
- L'atelier de dessin a de nouveaux dessins (caserne et écurie ennemies, palissade) : l'artefact « Atelier pixel art — AOELike » est à republier depuis `tools/pixel-editor/index.html` après la fusion.
### Reste à faire
- Fermer #80 sur GitHub quand le PO le valide.
- ~~Sprint 21 : recherche~~ : le PO a choisi d'abord la sorcière de la forêt (#183) ; la recherche devient le sprint 22.

## Sprint 21 : La sorcière de la forêt
Choix du PO du 19/12 (carte de décision après la fusion du sprint 20 : « Nouvelle sorcière (#183) », plutôt que la recherche ou le réglage de la Conquête). Ses réponses aux trois questions ouvertes de #183 : « Oui pour les 3 » (les propositions : prédictions vraies et fausses, effets sur les amadoués, retrait de la hutte et de la sorcière produites), avec trois précisions : l'emprise dépend de l'intelligence ; elle apparaît au milieu d'une forêt et peut venir jusqu'au centre du village au contact des gens ; on peut la chasser ou casser sa hutte, elle cherche alors une autre forêt plus loin pour recommencer (décision 82). Un commit pour #183 (avec la correction de la recette), puis la documentation.
### Ce qui est livré
- **#183 Sorcière de la forêt** :
  - `ForestWitch` (`scripts/forest_witch.gd`, nœud enfant de la partie, créé avec les apocalypses quand elles sont actives) : états `ABSENT`, `HOME`, `VISIT`, `FLEE` ; `find_site` (la forêt la plus dense, par carrés de 6 × 6 tuiles, à `distance` m au moins, plus loin à chaque fois) ; `clearing` (une clairière autour de la hutte) ; `place` (la hutte, camp sauvage, et elle devant) ; visites au village (`start_visit`, de personne en personne) ; `spread_charm` (l'emprise, chaque seconde) ; `chase` (un coup, ou la hutte cassée : elle s'enfuit, disparaît, sa hutte tombe en ruine, puis elle revient plus loin) ; `seer_info` (la prévision, seulement quand elle est au village) ; `to_dict` / `load_dict` (clé `sorciere` de la sauvegarde). Touche F5 (mise au point) : elle s'installe tout de suite, ou part au village.
  - `resources/sorciere.cfg` : `[foret]`, `[visite]`, `[emprise]`, `[prophetie]` (la section `[sorciere]` d'`apocalypses.cfg` est retirée).
  - `Witch` : camp sauvage, ne meurt pas (un point de vie au moins). La hutte : `constructible = false`, ne produit plus rien ; la classe `sorciere` n'a plus de prix de production. Une sorcière du village d'une ancienne sauvegarde revient en villageoise.
  - `Human.charm` (l'emprise, de 0 à 1, sauvegardée `emprise`), `is_charmed()`, `is_brave()` faux si amadoué ; condition d'humeur `amadoue` et ressenti `fausse_alerte` (`vie.cfg`, `Mood.TUNED_FEELINGS`) ; `Game.refuses` : un amadoué refuse un ordre pénible avec une chance `desobeissance` × emprise ; grief « les paroles de la sorcière » (refus, grève, départs).
  - La partie : toasts et récits `sorciere_installee`, `sorciere_revient`, `sorciere_visite`, `sorciere_amadoue`, `sorciere_chassee`, `sorciere_hutte_cassee` ; la prévision devient « La sorcière crie à l'apocalypse : … » ; la hutte en violet sur la mini-carte ; les arbres devant la hutte s'effacent ; la sorcière se voit en silhouette derrière les arbres ; aide en bas de l'écran pour casser la hutte.
  - Encyclopédie : `sorciere.md` réécrit (valeurs lues dans `sorciere.cfg`), `apocalypses.md` et `humeur.md` relus. Docs 02, 03, 05, 08, README mis à jour.
  - Tests : `test_witch` réécrit (45 vérifications : fiches, installation en forêt, prophétie au village, emprise selon l'intelligence, humeur, courage, refus, fausse alerte, chasse, réinstallation plus loin, hutte cassée, sauvegarde, ancienne sauvegarde).
- Recette : `tests/acceptation/RESULTATS-2026-12-19-sprint21.md` ; un défaut trouvé et corrigé (la hutte disparaissait sous les arbres). Captures dans `/mnt/project-files/recette-sorciere/`.
- Tests : 82 fichiers, 2 025 vérifications, vertes en passe normale et en passe lente.
### Valeurs proposées (🟡, à régler en jouant)
- Installation 5 min après le début, à 60 m au moins de la Maison commune, dans une forêt d'au moins 12 arbres (carré de 6 × 6 tuiles) ; absence de 4 min après la chasse ; 40 m plus loin à chaque fois.
- Visites toutes les 4 à 8 min, 60 s au village.
- Emprise : à 6 m, 0,05 par seconde × (1 − intelligence / 12) ; amadoué à 0,5 (un villageois en 15 s, un artisan en 20 s) ; −0,004 par seconde loin d'elle (environ 2 min pour s'en remettre) ; humeur −25 ; refus jusqu'à 50 %.
- Prophétie : une journée (600 s) d'avance, 4 alertes sur 10 fausses ; une fausse alerte : humeur −15 pendant 3 min.
### Points à surveiller
- La sorcière n'existe qu'avec les apocalypses (réglage de l'écran titre) : avec « Jamais », ni sorcière ni prévision.
- Un habitant amadoué obéit encore aux ordres d'attaque (seuls les ordres pénibles sont refusés) : on peut donc envoyer un amadoué la chasser.
- Le mode Village paisible dit « pas d'ennemis à l'horizon » : la sorcière n'est pas un ennemi au sens du jeu (camp sauvage), mais elle gêne le village.
- Pas de sorcière dans le tutoriel (il n'a pas d'apocalypses).
### Reste à faire
- Fermer #183 sur GitHub quand le PO le valide.
- Sprint 22 : « Recherche et développement » (#85, #77, #86), puis l'observatoire (#78).

## Nouveau style (1) : les personnages et les animaux
Choix du PO du 19/12, après une recherche sur le style Konami des jeux Super Nintendo : un style plus doux et plus arrondi, décors façon Pop'n TwinBee, personnages façon Chrono Trigger, résolution actuelle gardée (décisions 83 et 84). Les règles, la palette et la méthode sont dans [la direction artistique](12-direction-artistique.md). Une première maquette (formes géométriques réduites) a été jugée ratée ; la deuxième, écrite pixel par pixel, est validée (« Très beau ! »), ainsi que l'arbre en « sucette ». Puis le PO a demandé d'enchaîner les personnages, avec des impressions à regarder. Pas de ticket GitHub : un commit par personnage, puis la documentation.
### Ce qui est livré
- `tools/pixel-art/make_humans_v2.py` : tous les dessins des humains à pied, au nouveau style. (Les démarches et l'entraînement sont dans `make_gaits.py`.) Un même corps (5 vues dessinées, 3 en miroir), une tenue par métier (`LOOKS`) et un objet en main. Pour chacun : repos, marche (8 images depuis #300), geste (hache, marteau, épée, bâton), charges (bois, or, pierre, viande, baies), chute et portrait. `python3 -B tools/pixel-art/make_humans_v2.py villager artisan soldier witch [--sheet planche.png]`.
- Villageois, artisan, soldat (le pillard reprend ses dessins, en rouge) et sorcière : échelle 1, `Villager.SPRITE_SCALE` = 1 et `SPRITE_OFFSET` = (0, −41), pieds au même endroit qu'avant. Les anciennes constantes `OLD_STYLE_*` et l'ancrage `HUMAN_OLD` de l'atelier sont retirés.
- `tools/pixel-art/make_knight_v2.py` : le chevalier, le soldat redessiné sur un cheval bai sous un caparaçon clair (couleur du camp). Images de 96 × 100, 5 directions ; repos (une image), marche, coup d'épée, chute (le cheval s'affaisse) et portrait. Le cheval est dessiné × 1,2 pour garder 2,4 m du sabot au casque (`test_scale`). `Knight.SPRITE_SCALE` = 1, `SPRITE_OFFSET` = (0, −45), zone de clic recalculée.
- `tools/pixel-art/make_animals_v2.py` : sanglier et marcassin (5 directions), lapin et lapereau, cerf et faon (de profil), tirés de modèles en volumes (celui du sanglier vient de `make_boar.py`). Rendu au nouveau style : teintes douces sans noir, aplats, contour coloré, ombre prune. Échelle 1 ; tailles gardées (lapin 30 cm, cerf 1,8 m). Cadrages et zones de clic recalculés dans `boar.gd`, `rabbit.gd`, `deer.gd`.
- Les anciens scripts (`make_artisan.py`, `make_soldier.py`, `make_witch.py`, `make_knight.py`, `make_boar.py`, `make_small_game.py`, `make_young.py`) sont marqués remplacés ; ceux qui partaient des anciens dessins du villageois (`make_food.py`, `make_stone.py`, `make_berry_bush.py`, `make_villager_combat.py`, `add_axe_to_walk.py`) préviennent qu'il ne faut plus les relancer tels quels.
- Recette : `tests/acceptation/RESULTATS-2026-12-19-nouveau-style.md`, captures et planches dans `/mnt/project-files/recette-nouveau-style/`.
- Tests : 82 fichiers, 2 026 vérifications, vertes en passe normale et en passe lente (`test_births` compare la taille du marcassin à 0,001 près : il grandit d'un rien pendant l'attente).
### Points à surveiller
- Les petits (marcassin, faon, lapereau) sont affichés à une échelle qui grandit avec eux (60 % à 100 %) : leurs pixels ne sont pas réguliers tant qu'ils grandissent.
- Après avoir régénéré des dessins, lancer `godot --headless --path . --import` avant les tests et les captures : sinon le jeu garde les anciennes images importées.
- En miroir (ouest, sud-ouest, nord-ouest), l'objet change de main.
- Le repos du chevalier est une seule image (le jeu n'anime pas le repos).
- La Maison commune, les maisons et les arbres restent à l'ancien style, à des échelles non entières (0,6, 0,72…) : leurs pixels restent inégaux jusqu'à leur redessin.
### Reste à faire (suite du redesign, voir la direction artistique § 12.6)
- Les bâtiments et l'environnement (sol, arbres, ressources, eau, nuages) sont confiés à d'autres fils ; puis l'interface.

## Nouveau style (2) : les bâtiments
Demande du PO du 19/12 : redessiner les bâtiments en parallèle des personnages. La Maison commune a servi de modèle (validée : « Génial ! Continue »), puis les autres ont été faits en trois lots. Pas de ticket GitHub.
### Ce qui est livré
- `tools/pixel-art/twinbee.py` : le moteur commun (palette Pop'n soir plus les rampes bois et pierre, projection, faces peintes par motifs : tuiles en écailles, pierres rondes, colombages, planches ; fenêtres, porte, jardinières, toit à quatre pans, contour coloré, ombre portée claire, trous, suie, mousse, zones de clic). `twinbee_rustique.py` : volumes ronds (hutte, tonneaux, chaudron) avec profondeur par pixel.
- Un script par bâtiment, `make_<nom>_v2.py` : Maison commune (`town_center`), maison (bois et pierre), ferme, chantier, abri, caserne et écurie (bois, pierre, et versions ennemies : rampe prune ajoutée par `make_barracks_v2.py`), camps, hôpital, hutte de la sorcière, palissade. Chacun écrit l'image intacte et ses états, affiche les zones de clic et les foyers des flammes, et sait faire une planche (`--sheet`).
- Tous dessinés à la taille de leur emprise et montrés à l'échelle 1 : `_sprite_scale()` = 1 et `_drawing_tiles()` = emprise réelle. La Maison commune fait 800 × 780 (centre de l'emprise en (400, 570)) ; ses vitres du soir sont tirées par le même script.
- Chantier : un dessin par taille d'emprise (1, 2, 3, 4, 5, 8) ; `Building.site_texture/site_scale/site_offset/site_hit_polygon(n, échafaudage)`. `SITE_SCALE`/`SITE_OFFSET` restent pour la version d'une tuile (l'atelier les lit). Une taille non dessinée reprendrait la version d'une tuile, agrandie d'un facteur entier.
- Anciens scripts retirés (`make_barracks`, `make_house`, `make_farm`, `make_construction_site`, `make_shelter`, `make_enemy_camp`, `make_hospital`, `make_witch_hut`, `make_camps`, `make_night_lights`) ; `make_town_center_damage.py` n'écrit plus que les flammes ; `make_neglected.py` n'a plus rien à traiter. Atelier republié.
- Tests : `test_click_zones` couvre tous les dessins (maison en pierre, abri, caserne, écurie, ennemis, chantier de chaque taille) ; `test_construction` compare au dessin de chantier de la bonne taille ; `test_building_damage` vise le haut du nouveau toit.
- Planches et captures : `/mnt/project-files/style-twinbee/batiments/` ; recette : `tests/acceptation/RESULTATS-2026-12-19-batiments.md`.
### Points à surveiller
- Flammes redessinées après coup (`make_fire_v2.py`, 6 images de 64 × 104).
- En jeu, les couleurs sortent plus saturées que sur les planches (teinte d'ambiance de jour).
- Zones de clic : elles suivent maintenant la silhouette du dessin (`tools/building_hit_shapes.py`, à relancer après un redessin) ; `Building.point_in_shape()` remplace `Geometry2D.is_point_in_polygon`, qui se trompait parfois sur ces polygones non convexes alignés sur les pixels.
- Les barres de vie et d'avancement d'un chantier suivent encore la hauteur du bâtiment terminé.
- Petits détails peu lisibles de loin : têtes de chevaux, emblèmes des étendards, outils du camp de mineurs.
- L'encyclopédie montre les dessins à hauteur fixe : les grands bâtiments y sont réduits.

## Nouveau style (3) : l'environnement
Demande du PO du 19/12 : redessiner tout le décor en parallèle des personnages et des bâtiments, lot par lot, avec une planche et une capture en jeu pour chacun. Choix du PO en cours de route : garder la prairie pastel plutôt que le sol de sable de la maquette. Pas de ticket GitHub. Branche fusionnée avec celle des bâtiments (qui contient celle des personnages) : les trois PR se fusionnent dans l'ordre #191, #192, #194.
### Ce qui est livré
- **Sol** : `tools/terrain/generate_grass.py` (palettes `prairie`, par défaut, et `sable`) : grands aplats, touffes claires, fleurs et cailloux pastel, sans grain. `ground.gdshader` : collines, sous-bois, sentiers (sable, cailloux crème, terre battue claire), herbe sèche, flaques bleutées, neige lilas. Hors de la carte : brume lilas (`Game.COLOR_OUTSIDE_MAP`).
- **Arbres** : `tools/pixel-art/make_trees_v2.py`, arbres « sucettes » pour les 5 espèces × 3 tailles × 3 saisons, plus une souche par espèce et par taille (60 images), dessinés à leur hauteur d'affichage (210, 420, 600 pixels) et montrés à l'échelle 1. `TreeSizes.texture(espèce, saison, taille)`, `stump_texture`, `foot`, `sprite_offset`, `hit_shape` par espèce et taille. Les étapes de coupe du chêne (entaille, haut qui tombe) disparaissent : toutes les espèces penchent sous la moitié de leur bois et tombent entières depuis leur pied. Anciens dessins et scripts retirés (`tree*.png`, `make_tree_stages.py`, `make_seasonal_trees.py`, `make_tree_species.py`).
- **Ressources** : `tools/pixel-art/make_resources_v2.py` : rocher d'or (taupe rosé, pépites abricot), carrière de pierre (lilas, faces taillées), vides aux creux prune, 2,55 m, échelle 1 ; buisson de baies pastel. `make_stone.py` et `make_berry_bush.py` n'écrivent plus que les porteurs et l'icône (à ne plus relancer tels quels). La grotte (`make_cave.py`) passe au granit pastel, bouche prune.
- **Nuages et ambiance** : `make_living_world.py` (nuages ronds en brume lilas, touffes, feuilles, reflets ; oiseaux et papillons laissés au fil des animaux, option `--tout`), ombres de nuages prune, poussière et éclats pastel.
- **Saisons, météo, nuit** : teintes de l'herbe par saison (`climats.cfg`), brouillard lilas, fissures prune de la canicule, crépuscule pêche et nuit lilas (`game_clock.gd`).
- **Ciel et minicarte** : soleil, lune et icônes de météo pastel (`make_sky_icons.py`), ciel de l'horloge ; minicarte aux couleurs du décor (or abricot, pierre lilas, baies framboise, grotte taupe, cadre prune).
- `Game._is_under_start_ui` réserve aussi la place de la minicarte : plus de ressource sous la carte au départ.
- Planches et captures : `/mnt/project-files/style-twinbee/environnement/` ; recette : `tests/acceptation/RESULTATS-2026-12-19-environnement.md`.
- Tests : 82 fichiers, 2 063 vérifications (passe normale) et 2 064 (passe lente), vertes, sur les trois branches fusionnées. `test_living_world` pose la vue sur l'arbre dont il vérifie le balancement.
### Points à surveiller
- ~~Le réglage « couleurs vives » avive les pastels~~ : adouci (voir « Retouches de l'environnement »).
- L'eau n'existe pas encore en jeu (#73) : sa rampe est prête dans la palette.
- Les dessins d'arbres ne se retouchent plus dans l'atelier sans être écrasés par `make_trees_v2.py`.

## Retouches de l'environnement
Journée « détente graphisme » du PO (19/12) : après la fusion du nouveau style, des retouches. Ce fil adoucit le réglage « couleurs vives » ; le fil des bâtiments s'occupe des flammes et des zones de clic. Pas de ticket GitHub.
### Ce qui est livré
- `color_grade.gdshader` : une « vibrance » qui avive surtout les couleurs passées et laisse les teintes déjà franches. `Game.COLOR_VIBRANCE` 0,2, `COLOR_SATURATION` 1 (au lieu de 1,25), `COLOR_CONTRAST` 1,03 (au lieu de 1,08) : les pastels restent pastel et les ombres prune ne tirent plus vers le noir. Aide du réglage mise à jour.
- `test_ui_scale` vérifie que la passe garde les pastels (vibrance positive, saturation et contraste au plus 1,05).
- **Calendrier rapide** (choix du PO : voir les saisons défiler) : une journée de 5 minutes fait un mois, une saison dure 15 minutes, une année une heure. La vie garde son rythme (choix du PO) : `GameClock.LIFE_PERIOD_SECONDS` = 30 minutes (6 mois), signal `new_life_period` ; `Life.month_seconds()`, `Upkeep.MINUTES_PER_MONTH`, les repas (`feed_village`), les naissances et la repousse des sentiers la suivent, F8 l'avance. Âges dits en mois et en années (`GameClock.life_text`, « 1 an et demi »), date du bandeau sans le jour (« Printemps · Mois 3 · An 1 »), chronique « Mois 1, an 1, 14 h 05 ». Textes du narrateur et de l'encyclopédie revus (« tous les 6 mois »).
- **Saisons au complet** (demande du PO) : printemps fleuri, avec un aspect d'arbre de plus (`ResourceNode.Look.SPRING`, « fleuri » dans `climats.cfg`, dessins `_spring.png` de `make_trees_v2.py` : fleurs roses du chêne, vert tendre du bouleau et du saule, pousses claires des résineux) et une herbe d'un vert tendre. En hiver, buissons de baies nus (`berry_bush_winter*.png`, `ResourceNode.berry_texture()`) et neige sur les rochers, les buissons et la grotte : couches `_snow.png` de `tools/pixel-art/make_snow_caps.py`, un seul matériau (`ResourceNode.SNOW_MATERIAL`, `set_snow`) réglé par `game.snow_level`, partagé avec la neige des toits (PR #197, fusionnée dans cette branche). Capture : `/mnt/project-files/style-twinbee/environnement/10-saisons-printemps-hiver.png`.
- Captures avant/après : `/mnt/project-files/style-twinbee/environnement/08-couleurs-avant-apres.png`.
- **Couleurs vives, dosage franc** (retour du PO du 22/12 : « je vois pas la diff ») : l'adoucissement ci-dessus ne changeait l'image que de 1,5 %. `COLOR_VIBRANCE` 0,6, `COLOR_SATURATION` 1,1, `COLOR_CONTRAST` 1,06 (🟡 à valider) : environ 5 %. Le réglage s'applique aussitôt à la carte derrière l'écran titre. Capture : `/mnt/project-files/reglage-couleurs/comparaison.png`.
## Les jumelles (demande du PO du 19/12, hors sprint)
« Dur de trouver mon artisan » quand le village a beaucoup de métiers : le bouton des inactifs (#147) devient un bouton **jumelles**.
- Les jumelles gardent le nombre d'inactifs ; un clic déroule dessous une ligne par métier (Inactifs, Villageois, Artisans, Soldats, Chevaliers) avec portrait et nombre ; un clic sur une ligne sélectionne le suivant de ce métier et glisse la vue vers lui ; Échap ou un clic sur les jumelles replie. Voir `docs/09` (« Les jumelles »).
- Code : `game.set_scout_open`, `units_of_class`, `select_next_of_class`, `_focus_unit` (partagé avec `select_next_idle`) ; `get_idle_button()` rend la ligne « Inactifs ». Dessin `icon_binoculars.png` (`make_binoculars.py`), au nouveau style.
- Tests : `test_binoculars` (nouveau), `test_idle` adapté.
- 21/12 (demande du PO) : le chiffre des jumelles devient le **total** des personnages (il donnait les inactifs, d'où « 0 alors qu'il y a 2 villageois ») ; les inactifs restent la première ligne. Suggestion du PO, pas prioritaire : un bouton à part, au doigt qui pointe, pour les inactifs.

## À l'abri dans une ruine (demande du PO du 21/12, hors sprint)
- Un bâtiment qui tombe en ruine avec du monde à l'abri dedans (repos dans une maison, refuge, alarme) les laisse voir : ils errent au hasard sur son sol, restent hors d'atteinte, se sélectionnent ; un ordre les fait sortir par où ils étaient entrés. Voir `docs/05` (« À l'abri dans une ruine »).
- Code : `Unit.shelter_building`, `is_in_ruin`, `outside_position` (enregistrement) ; `find_covers` ne fait pas s'effacer leur propre ruine. Tests : `test_ruin_shelter` (nouveau), `test_binoculars` complété.
- 🟡 Proposé : ils restent protégés dans la ruine (pas de décision du PO sur les coups).
- 🟡 Proposé : liste ouverte jusqu'à un nouveau clic ou Échap ; ligne grisée plutôt que cachée à 0 ; pas de ligne pour la sorcière (elle n'est jamais du village).

## Icônes d'action et têtes de loin
Demande du PO du 19/12 (même journée graphisme) : « j'aimerais voir l'image de la cible plus que l'outil », et la tête des personnages à la place des points quand on dézoome. Pas de ticket GitHub.
### Ce qui est livré
- `tools/pixel-art/make_action_icons_v2.py` (remplace `make_action_icons.py`) : douze icônes de 18 × 18, à l'échelle 1 : planches (`bois`), briques (`pierre`), pépites (`or`), panier (`baies`, gardé à la demande du PO), gerbe (`ble`), cuisse (`viande`), charpente (`chantier`), maison rapiécée (`reparation`), écu fendu (`ennemi`), mur en feu (`siege`), mannequin (`entrainement`), zzz sous la lune (`repos`). Pastille crème bordée de bois rosé, sans noir.
- `Human.activity()` rend ces clés : la nourriture se distingue par la ressource visée (champ, buisson, bête) ou, sans elle, par la charge ; une attaque sur un animal est une chasse (`viande`). `SelectionPanel.TASK_WORDS` suit (« taille la pierre », « moissonne », « chasse », « répare »…).
- `tools/pixel-art/make_far_heads.py` : le buste de chaque humain, sans outil, dans un médaillon (`far_<qui>.png`, 28 × 38). `LodLayer.HEADS`, `head_for()`, `medal_center()` ; bord du médaillon à la couleur du camp (`dot_color`), dessinés du haut vers le bas. Les animaux aussi (demande du PO) : tête de profil du sanglier, du cerf et du lapin, et de leurs petits (`YOUNG_HEADS`), médaillon brun ou rouge. En vue de loin, la pastille d'action passe en haut à droite du médaillon.
- Tests : `test_action_icons` (clés, tailles, position de loin), `test_far_view` (têtes, pillard, médaillon). Atelier régénéré (`build.py` : nouvelles icônes et têtes).
- Planche et captures : `/mnt/project-files/icones-cibles/`.
### Points à surveiller
- Le chevalier vu de loin avait la même tête que le soldat : il porte maintenant un plumet rouge (voir « Érable roux et plumet du chevalier »).
- Les icônes ne sont pas tirées des dessins des ressources : retoucher la grille du script, pas l'atelier.

## Écran titre animé
Demande du PO du 19/12 : « un écran titre dans le thème, avec le nom du jeu et les menus, quelque chose de classe ; en fond, un peu grisée, une carte aléatoire un peu zoomée qui défile vite, comme une caméra de drone ; des séquences aléatoires qui bouclent, avec des changements de saisons, d'animaux, de ville ». C'est aussi le premier point de la charte graphique (textes, menus, boutons). Pas de ticket GitHub.
### Ce qui est livré
- `scripts/charte.gd` (`Charte`) : polices, couleurs, styles des boutons (principal, normal, discret, à bascule), panneaux, nom du jeu, texte sur la carte ([direction artistique § 12.7](12-direction-artistique.md)). Polices libres ajoutées : Cinzel Decorative, Philosopher (`assets/fonts/`, licences OFL à côté).
- `scenes/main/title_backdrop.gd` (`TitleBackdrop`) : la vitrine, une vraie partie (`game.tscn`) dans un `SubViewport`, avec `Game.showcase` : sans interface (`UILayer` caché et arrêté), sans commandes, sans sauvegarde, sans transparence des dessins, mode libre, sans apocalypses, météo et horloge menées par la vitrine. Elle ne touche ni à `SaveGame.pending`, ni à `Settings.tutorial_requested`, ni à la taille de la vraie carte (`Echelle.map_override` rendu aussitôt). `TitleBackdrop.enabled` (faux dans les tests, `base_test`).
- Village de la vitrine : maisons, ferme, caserne, écurie, camp de bûcheron, hôpital finis (`restore_building`), un chantier de maison, 13 habitants de plus (villageois, artisans, soldats) envoyés récolter ou bâtir.
- Plans, ambiance, nouvelle carte : voir § 12.7. `scenes/main/title_veil.gdshader` : le voile.
- `main.gd` : le menu habillé par la charte, menu à gauche sur écran large (`_layout_menu`), dégradé prune sous le menu, filet d'or sous le titre ; tailles des boutons réduites pour tenir dans 520 pixels.
- Maquette (vidéo filmée par le mode « movie » de Godot) : `/mnt/project-files/ecran-titre/`.
- Tests : `test_title_screen` (27 vérifications : charte sans noir, vitrine sans interface ni commandes, village, globales intactes, plans variés, saisons, nouvelle carte, menu à gauche ou au centre).
### Points à surveiller
- Les images par seconde n'ont pas été mesurées sur une vraie carte graphique (machine de développement sans carte graphique) : à vérifier sur l'ordinateur et le téléphone du PO. Leviers si le téléphone peine : carte de 48 tuiles, moins d'habitants, ambiance coupée.
- Le tirage d'une nouvelle carte gèle l'image environ une demi-seconde, caché par le fondu.

## Petits défauts d'interface (#187, #188, #189)
Retours du test en ligne du 19/12, mis en todo par le PO. Livré dans la même PR que l'écran titre animé, les jumelles et la défense du village (PR 202).
### Ce qui est livré
- **#187** : Échap ferme les Réglages de l'écran titre (`main.gd`, `_unhandled_input`, `close_settings`), même quand la case de la graine a la main (elle garde Échap pour elle : `gui_input` de la case).
- **#188** : la fenêtre « Nouvelle partie » se mesurait avant que son texte soit replié à sa vraie largeur et gardait la hauteur d'un texte en colonne étroite (169 pixels au lieu de 103 dans le test). Largeur de lecture fixe (`CONFIRM_TEXT_WIDTH`, 480 pixels), puis `reset_size()` et `move_to_center()` (`_popup_confirm`).
- Trouvé en route : avec la charte, le texte prune de cette fenêtre tombait sur le fond gris par défaut des fenêtres de Godot, presque illisible. `Charte.panel_theme()` habille désormais les fenêtres de confirmation : parchemin (`AcceptDialog`), cadre de bois sombre et titre d'or (`Window`).
- **#189** : pas un défaut du jeu. Vérifié sur la version en ligne dans Chromium avec de vrais événements de molette (Playwright) : l'encyclopédie défile et la carte zoome. Le pilotage à distance du test du 19/12 ne produisait pas de vrais événements de molette. Un test garde le zoom à la molette.
- Tests : `test_title_windows` (11 vérifications).
- Recette : [`tests/acceptation/RESULTATS-2026-12-19-petits-defauts.md`](../tests/acceptation/RESULTATS-2026-12-19-petits-defauts.md), captures dans `/mnt/project-files/petits-defauts-interface/`.
### Points à surveiller
- Le Godot sans écran des tests ne sait pas viser un élément d'interface à la souris (aucun survol) : le défilement de l'encyclopédie à la molette n'a pas de test automatique, seulement la recette.

## Après le sprint 21 : la défense du village
Retour du PO du 19/12 (décision 85) : « les soldats ne bougeaient pas et à 10 m la ville était en feu ». Un soldat arrêté n'attaquait que l'ennemi qu'il voyait (15 m) ; un bâtiment frappé ne faisait qu'une alerte.

### Ce qui est livré
- `Game.call_defenders` (branché sur `Building.attacked`) : un ennemi frappe un de vos bâtiments ; les vigilants (soldats, chevaliers) à `[village] defense` mètres ou moins de l'agresseur l'attaquent sans ordre (`attack(foe, false)`), puis reprennent leur tâche. `Game.call_for_help` (l'entraide) prend aussi les vigilants à cette distance quand un villageois est frappé ; les villageois gardent 10 m.
- Qui ne vient pas (`Game._can_answer`) : ceux qui se battent déjà (l'ennemi tout proche passe avant), ceux qui fuient, qui sont à l'abri, qu'on envoie ailleurs (décision 20) ou qui attaquent un bâtiment ennemi sur ordre (Conquête).
- Récit `defense` (la première fois), bulles `defense`, articles « Le combat » et « Courage » (`{defense.distance}`).
- Tests : `test_defense` (13 vérifications : soldat qui récolte à 45 m, chevalier à 70 m, soldat à 125 m qui reste, ordre de déplacement, combat en cours, villageois à 20 m, récit, Maison commune sauvée, reprise de la récolte, villageois défendu à 60 m).

### Valeur proposée (🟡, à régler en jouant)
- 100 m (`resources/distances.cfg`) : un soldat (3,7 m/s) les parcourt en 27 s. Le PO proposait « 200 m au plus » : c'est un tiers de la carte (576 m), qui viderait les camps éloignés à chaque pillard.

## Érable roux et plumet du chevalier
Demande du PO du 19/12 (journée graphisme), validée avant de tester chez lui. Pas de ticket GitHub.
### Ce qui est livré
- **Érable roux**, sixième espèce d'arbre (`resources/arbres.cfg [erable]`, part 10 % ; les autres parts baissent un peu : chêne 27, sapin 22, bouleau 18, pin 13, saule 10). Dessins `tree_erable_<taille>{,_spring,_autumn,_winter,_stump}.png` tirés par `make_trees_v2.py` (`make_erable`) : cime en œuf plus étroite en haut, tronc gris lisse (`BARK_MAPLE`) qui se fourche ; printemps vert tendre semé de fleurs rouges (`spring_touch`), été vert un peu olive, automne rouge vif avec une touffe sur quatre orangée, hiver nu. Les dessins des cinq autres espèces sont identiques (même tirage).
- Aucun code de jeu ne change : l'espèce est lue dans `arbres.cfg`. Pas d'érable près de la Maison commune à exclure : sa cime est moins large que celle du saule.
- **Plumet du chevalier** : `make_far_heads.py` plante un plumet rouge dans une douille dorée sur le casque, dans le médaillon seulement (`far_knight.png`) ; il dépasse au-dessus du cercle comme le chapeau de la sorcière. Le dessin du chevalier en jeu ne change pas.
- Encyclopédie (`bois`, `saisons`, `commandes`), docs 06, 07, 09, 12, atelier (`build.py`), plan de recette.
- Tests : `test_trees` passe à six espèces (nom « Érable roux », dessins de chaque saison et souche).
### Points à surveiller
- 🟡 Couleur du plumet : rouge, comme le bord des médaillons ennemis ; il est hors du cercle, sur le fond de la carte. À changer dans `PLUME_COLORS` si le PO le préfère doré ou blanc.
- 🟡 Part de l'érable (10 %) et nouvelles parts des autres espèces.

## Réglages lisibles (demande du PO du 20/12)
Le PO lisait mal les Réglages de l'écran titre : texte prune de la charte sur le fond sombre d'avant la charte, aides encore assombries (`modulate` 0,8), fond légèrement transparent.
### Ce qui est livré
- Fond plein, parchemin crème (`Charte.panel_box()`, `bg_color = Charte.CREME`, opaque) : le titre du jeu ne transparaît plus.
- Titre « Réglages » en bois sombre ; aides en prune adouci (`HELP_COLOR = Charte.PRUNE_MOYEN`, plus de `modulate`).
- Test : `test_title_windows` vérifie le fond opaque et le contraste de chaque texte (au moins 4,5:1, règle WCAG ; le pire est à 4,7:1). 13 vérifications.
- Capture avant/après : `/mnt/project-files/reglages-lisibles/avant-apres.png`.

## Musique et bruitages 8 bits (#59, demande du PO du 19/12)
Le PO veut du 8 bits médiéval, des signaux codés plutôt qu'enregistrés, une musique qui change brutalement sur les événements, et des bruitages par-dessus (décision 86). Il donnera des mélodies à une voix et des idées (gamme, accords), en notation ABC. Référence : [docs/13](13-musique-et-bruitages.md).
- **Atelier** `tools/music/` : `chiptune.py` (moteur numpy : deux carrés, triangle en 16 marches, bruit 15 bits, enveloppes en 16 niveaux), `partitions.py` (les sections en ABC, les accords, la batterie en grilles de 16 pas, les bruitages), `build.py` (OGG 22 050 Hz mono dans `assets/shared/audio/` et `resources/musique.cfg`). Lancer `python3 -B tools/music/build.py` après chaque changement de partition, puis `godot --headless --import`.
- **Sections** : paix (ré dorien, 96), nuit (berceuse, 76), alerte (1 mesure, puis tension), tension (ré phrygien, 120), combat (ré mineur harmonique, 150), victoire (une fois, puis le calme), défaite (une fois, puis le silence). Une boucle est rendue deux fois, on garde le second passage : raccord sans couture.
- **Chef d'orchestre** `scripts/music.gd` (`Music`, un nœud de la partie, `game.music`, absent du showcase de l'écran titre) : `play(section, "brutal" | "mesure")`, `wave_warned`, `wave_started`, `wave_repelled`, `fight`, `set_night`, `game_over`, `sfx(nom, position)`. Temps réel (`Time.get_ticks_msec`, `fake_time` pour les tests) : la musique ignore la pause et la vitesse de jeu. Combat lancé par un coup entre humains de camps différents ou sur un bâtiment ; retour au calme 15 s après le dernier coup (🟡) s'il n'y a pas de vague.
- **Bruitages** : hache, pioche (`_on_struck`), marteau (chantier, réparation), pièce (unité produite par un bâtiment du joueur), épée, coup (bête), foudre, écroulement. `AudioStreamPlayer2D` (8 voix, portée 1 400 px 🟡, délai par son).
- **Bus** « Musique » et « Bruitages » déclarés dans `default_bus_layout.tres` : créés par le code, ils restaient muets dans la version web (Godot 4.3 y joue les sons en « samples » Web Audio). Vérifié dans Chromium : le signal sort, 0,5 à 0,7 crête.
- **Réglages** : `Settings.music_level` et `sfx_level` (coupé, doux, normal, fort ; normal par défaut, section `[son]` de `reglages.cfg`), sur l'écran titre et dans le menu de la partie ; `Music.apply_volumes()`.
- **Écran titre** : la section « titre », le thème sans basse ni batterie ; en partie, « paix » le reprend avec la basse, le charleston et un clap électronique (`c`), couches de batterie séparées par `+` (demande du PO du 20/12). Le navigateur coupe le son jusqu'au premier geste : `web/shell.html` suit les contextes audio et les réveille au premier clic, touche ou doigt, même pendant le chargement, puis pose `window.eoeAudioWoke` ; l'écran titre (`main.gd`, dix fois par seconde) relance alors le thème depuis son début.
- Tests : `tests/test_music.gd` (37 vérifications) ; suite complète verte dans les deux passes (2 203 vérifications). Article d'encyclopédie `musique.md` (thème « Le village »).
- À venir (#59) : les mélodies du PO, l'ambiance (oiseaux, grillons, vent, pluie), la musique des apocalypses, la sorcière, le cri du sanglier, le dépôt, l'ordre donné, les voix.

## Le séisme cataclysmique (demande du PO du 20/12)
Le PO a vu un séisme en jeu : « c'était très mignon », mais c'est un cataclysme, « il ne faut pas hésiter à faire fort ». Il a demandé des failles persistantes et plus grandes, en chemins aléatoires, larges de 2 à 3 m, infranchissables ; tout ce qui s'y trouve détruit ; des débris à ramasser selon ce qui a été englouti ; les vibrations qui fragilisent les bâtiments. Pas de ticket GitHub.
### Ce qui est livré
- `Cracks` (`scenes/world/cracks.gd`) : `setup_fault()` tire un chemin qui traverse l'épicentre (deux bras de `faille_longueur` m par point de magnitude, branches dès magnitude 4, serpente sans se replier, contourne les tuiles interdites), géométrie en tuiles (`tile_lines`), `contains()`, `blocked_cells()` (au moins 0,4 tuile de chaque côté : aucun passage en diagonale), `tiles()`, `nearest_edge()`, `points_beside()`, `to_dict()` et `restore_fault()`. Dessin en profondeur (demande du PO du 20/12, « un effet de profondeur ») : ombre et lèvre de terre éboulée avec cailloux sur l'herbe, puis le trou (nœud « Trou », `clip_children`) où des copies du trou décalées vers le bas, une par strate (`STRATA`, tous les `DEPTH_STEP` = 5 px), montrent la paroi du fond qui descend de la terre éclairée au prune du gouffre ; effilé au bout. Les répliques gardent les fissures fines, qui s'effacent (`setup()`).
- `Game._open_fault()` : cases bloquées (`_blocking`, les personnages recalculent leur chemin), tuiles interdites (`_fault_tiles`, vérifiées par `can_place`, les filons et les débris) ; bâtiments touchés effondrés (chantiers détruits), ressources englouties (`SaveGame._remove_resource`), personnages tués (pas à l'abri, pas la sorcière), corps posé au bord. `fault_width()`, `fault_origin()` et `_fault_forbidden()` (la Maison commune, une tuile de marge), `quake_wear()` (fragilisation), `restore_fault()`, `get_faults()`, `in_fault()`.
- Débris : `ResourceNode.debris` (tas de rondins, de pierres, d'or ; `is_tree()` remplace les tests « arbre » qui se faisaient sur le type bois : saisons, vent, oiseaux, faune, sorcière, transparence, éclairs, lucioles), dessins `tools/pixel-art/make_debris_v2.py` (`debris_wood/stone/gold.png`, 84 × 56, échelle 1) ; se traversent, disparaissent vides ; icône bois de loin.
- Sauvegarde : `failles` (lignes en tuiles, largeur, magnitude) et `debris` par ressource.
- Réglages `[seisme]` : `faille_longueur`, `largeur_min`, `largeur_max`, `debris_batiment`, `debris_ressource`, `tas`, `fragilise`.
- Encyclopédie « Le séisme » et narrateur réécrits ; docs/08 § 8.4 ; recette dans `PLAN.md`.
- Tests : `test_earthquake` (71 vérifications).
### Points à surveiller
- Choix de Claude, à valider par le PO : la faille épargne la Maison commune (sinon une partie avec objectif serait perdue d'un coup) ; les personnages dans la faille meurent (« tout ce qui s'y trouve est détruit ») ; un bâtiment englouti reste en ruine (règle des ruines) en plus de ses débris.
- Les failles s'accumulent sur une longue partie : sur une carte de 192 tuiles, une faille de magnitude 5 fait au plus 160 m. Une région peut se retrouver isolée si plusieurs failles se croisent.

## Le mode Cataclysme (demande du PO du 20/12)
Le PO a demandé, à côté du Village paisible, un mode « Cataclysme » où l'on lance un type de cataclysme à la fois, « super pour tester ». Pas de ticket GitHub.
### Ce qui est livré
- `GameModes.CATACLYSM` (« cataclysme »), section `[cataclysme]` de `resources/modes.cfg`, `Settings.MODES` ; à l'écran titre, les quatre modes passent sur deux lignes (`GridContainer`, boutons de 200 px : quatre de front débordaient du menu de 520 px).
- `Game._build_cataclysm()` : planificateur des apocalypses à « jamais » (rien n'arrive seul), bouton « Alarme », bouton « Cataclysme » qui ouvre et ferme `CataclysmPanel` (`scenes/ui/cataclysm_panel.gd`, en bas à gauche, ajouté aux obstacles du narrateur). `Game.trigger_cataclysm(type, force, signes)` passe par `Apocalypses.trigger()` au centre de l'écran (la position de la caméra, ramenée sur la carte) et refuse tant que le précédent n'est pas arrivé.
- Le panneau liste `Apocalypses.KINDS` : un nouveau type d'apocalypse y apparaîtra seul.
- Encyclopédie « Les modes de jeu » et « Les apocalypses », aide du réglage « Apocalypses », docs/08 et 09, recette dans `PLAN.md`.
- Tests : `test_cataclysm` (23 vérifications) ; `test_peaceful` compte quatre modes.
### Points à surveiller
- Choix de Claude, à valider par le PO : le cataclysme frappe au centre de l'écran (pas de clic sur la carte) ; force de 1 à 5, 3 par défaut ; les signes cochés par défaut ; les répliques du séisme suivent comme en partie normale et n'empêchent pas d'en déclencher un autre.
- La sorcière ne vient pas dans ce mode (elle n'a rien à prévoir). La chute de la Maison commune n'y arrête pas la partie (pas d'objectif) ; depuis le 20/12, « Le village a disparu » l'arrête quand il ne reste plus personne (voir plus bas).

## Retours de la version en ligne (20/12, après les PR 209 à 212)
Avis : `/mnt/project-files/impressions-seisme-en-ligne/AVIS.md`. Le PO garde la ruine posée sur la faille et la profondeur qui dépend du sens (« le cerveau interprète »). Corrigés :
- **Séisme en forêt** : les arbres à `arbres_abattus` m (8 🟡) des bords de la faille tombent aussi (`ResourceNode.topple()`, souche, pas de récit d'abattage), leur bois part en débris : la faille se voit.
- **Panneau Cataclysme sous le menu « Construire »** : `Game._update_cataclysm_panel()` le replie tant qu'une fiche ou un menu occupe la colonne de gauche ; le rouvrir par son bouton vide la sélection.
- **Écran titre au premier lancement** : la phrase « Première partie ? » passe à la ligne (460 px) au lieu d'élargir le menu, qui débordait à gauche.
- **Épicentre** (décision du PO : « c'est possible, mais la probabilité doit être faible que ça tombe sur le centre-ville ») : `Apocalypses.epicenter_offset()` tire dans l'anneau de 40 à 120 m (`zone loin_du_centre`), sauf une fois sur dix (`pres_du_centre`) dans le disque du centre. La faille épargne toujours la Maison commune ; ses vibrations peuvent encore la ruiner.
- Correctif : `_cracks` gardait des fissures libérées, et le filtre typé échouait au séisme suivant.
- Tests : `test_earthquake` (79), `test_cataclysm` (26), `test_title_screen` (29).

## Le séisme : sons, ferme engloutie, village disparu (20/12, soir)
Retours du PO sur la version en ligne :
- **La ferme engloutie** (« La ferme est détruite ? ») : sa ruine (le dessin du champ en chaume, clôture comprise) restait intacte par-dessus la faille. `Game._swallow_building()` : une ferme avalée est détruite, puis retirée avec son champ (`SaveGame._remove_resource`) ; les autres bâtiments gardent leur ruine sur la faille (décision du PO). `Game.is_gone()` pour les tests. À noter : une ferme détruite autrement (ennemis, usure) a toujours le dessin d'un champ en chaume.
- **Les sons** (« ça manque de son de tremblement, de bruit de destruction et d'une musique qui montre l'alerte ») : bruitages `grondement` et `fracas` (`tools/music/partitions.py`), section `seisme` (ré phrygien, 132). `Music.sfx()` prend un volume ; `Game.quake_volume_db()` (−3 dB par point sous 5, plus doux loin de la caméra). Aux signes : grondement −12 dB, `Music.quake_warned()` (alerte puis tension) ; au choc : grondement (−6 dB pour une réplique), fracas si la faille avale quelque chose, `Music.quake_struck()` (section `seisme`, `QUAKE_MUSIC` = 20 s 🟡, puis le calme, ou la tension si une vague est annoncée : `wave_coming`). Pendant un combat, la musique ne change pas.
- **Le village disparu** (« ça détruit la maison mère et tout le monde ; en général le jeu s'arrête ? », décision du PO : écran de fin avec Rejouer) : `Game.village_gone()` (plus un habitant, aucun bâtiment debout qui produise ce qu'on peut payer, file vide) et `_check_village_gone()` (après une mort, à la chute de la Maison commune ; pas au tutoriel). Mode Cataclysme : `end_game(false, …, "Le village a disparu")` ; ailleurs : la défaite. `EndScreen.show_end()` prend un titre.
- Tests : `test_earthquake` (83), `test_music` (47), `test_cataclysm` (31).

## La tornade (#75, 20/12, décision 89)
Le PO veut « faire ce mode jusqu'au bout » (le mode Cataclysme), puis développer le reste du jeu autour. Ordre choisi (décision 89) : la tornade, puis la pluie de météorites (#77), puis le tsunami (#76), après l'eau sur la carte (#73).
### Ce qui est livré
- `Tornado extends Node2D` (`scenes/world/tornado.gd`, dans la carte, triée en profondeur) : `setup(game, point, force, cap, rng)`, `advance(delta)` (les tests l'appellent), `_move` (cap qui tourne au gré de deux ondes, retour vers l'intérieur près du bord), `intensity()` (naissance 2 s, fin 3 s), `reach_m()`, `can_hit`/`mark_hit` (une fois par passage, `REHIT` 6 s), `tally` (le bilan), `carried` (le bois en l'air), `to_dict`/`load_dict`. Son dessin : poussière au pied, silhouette qui ondule (clair à gauche, sombre à droite), spires qui montent, nuage d'orage en haut, débris qui tournent devant et derrière. Le son : `tourbillon` (`tools/music/partitions.py`, boucle de 4 s), joué en boucle par son propre lecteur, plus fort près de la caméra.
- `Game` : `_tornado(e, cap)` (orage tout de suite, toast, minicarte, récit `tornade`, musique `quake_struck`), `tornado_sweep(t, pas)` (arbres arrachés via `ResourceNode.index`, bâtiments via `tornado_damage` × entretien, personnages via `Unit.crowd`), `_fling_unit` (de côté, hors de sa route ; `tornado_weight` : `lourds` de la config), `_landing` (hors obstacle et faille), `tornado_drop` (tas de bois `debris`), `_on_tornado_finished` (bilan, récit `tornade_passee`), `get_tornadoes()`, `restore_tornado()`, `_cataclysm_lasting()` (le panneau attend).
- `Unit.fling(vers, secondes)`, `is_flying()`, `fling_lift()` : le vol (position qui glisse, dessin qui monte et tournoie), sonné `FLING_DAZE` à l'arrivée.
- `Apocalypses.KINDS` = `["seisme", "tornade"]` ; `kind_with_article`, `kind_announced`, `alert_text` (clés `un`, `annonce`, `alerte` de chaque section) : « une tornade », plus de « un tornade » dans les toasts et récits (variables `{une_apocalypse}`, `{apocalypse_annoncee}`). Aux signes d'une tornade, la météo passe à l'orage ; ni secousse ni grondement.
- `CataclysmPanel.lasting` : le panneau reste occupé tant qu'une tornade traverse la carte.
- Sauvegarde : clé `tornades`.
- Réglages `[tornade]` d'`apocalypses.cfg` ; récits `signes_tornade`, `tornade`, `tornade_passee` ; article `tornade.md` (thème « Les apocalypses ») ; `apocalypses.md` et `modes-de-jeu.md` relus ; docs/08 § 8.6.
- Tests : `test_tornado` (44), `test_cataclysm` (38), `test_apocalypses` et `test_witch` adaptés (le type tiré peut être une tornade).
- Recette : captures en jeu dans `/mnt/project-files/recette-tornade/` ; scénarios B dans `PLAN.md`. Corrigé à la recette : trois villageois rattrapés mouraient du second coup ; ils sont désormais jetés de côté, une fois par passage.
### Valeurs 🟡 (choix de Claude, à valider en jouant)
- Rayon 2 m par point de force ; 3,5 m/s ; 25 s + 5 s par point ; bâtiments 6 % des PV par seconde et par point, pierre × 0,35 ; projection 2 m + 1,5 m par point, 4 PV par point, chevalier × 0,5 ; 60 % du bois semé en tas de 40.
### Points à surveiller
- Une tornade de force 5 qui traverse la Maison commune en plein milieu peut l'abattre si elle est mal entretenue (en Survie, la partie est perdue) ; l'épicentre tombe rarement près d'elle.
- Pas encore : les haies brise-vent (proposition du ticket), la fréquence selon le climat (#72), un dessin dans l'atelier (l'entonnoir est dessiné par le code).
- Suite : la pluie de météorites (#77, livrée), puis l'eau (#73) et le tsunami (#76).

## La pluie de météorites et le métal céleste (#77, 20/12, décision 89)
Troisième apocalypse, dans l'ordre choisi par le PO (décision 89). Elle apporte la première ressource nouvelle depuis la pierre : le métal céleste.
### Ce qui est livré
- `MeteorShower extends Node2D` (`scenes/world/meteor_shower.gd`, dans la couche du sol `_map_container`) : `setup(game, centre, force, rng, signes)`, `start()` (au choc), `advance(delta)` (les tests l'appellent). Les impacts (`[{at, t, fait, siffle}]`, 3 + 3 par point de force, étalés sur 6 s + 2 s par point) sont tirés à la création ; chacun joue `meteorite` au début de sa chute puis appelle `Game.meteor_impact(pluie, point, dernier)`. `shadows()`, `blast_m()`, `time_left()`, `count()`, `duration()`, `tally`, `veins`, `to_dict`/`load_dict`, signal `finished`. Son dessin : au sol, l'ombre qui grandit avec un cercle rouge qui bat ; un enfant « Ciel » (`z_index` 4, absolu) dessine les traînées aux signes, la boule de feu qui tombe (traîne de 8 disques, cœur de roche) et l'éclair de l'impact (trois ellipses).
- `Crater extends Node2D` (`scenes/world/crater.gd`, au sol) : terre brûlée, bord, braises ; s'efface sur 300 s 🟡 ; ne gêne pas le passage.
- `Game` : `_meteor_shower(e, signes)` (créée aux signes, lancée par `_on_shower_struck`), `meteor_impact` (cratère ; bâtiments `meteor_damage(b, force, f)` = PV max × 0,1 × force × (1 − 0,7 f) × matériau (pierre 0,7), × entretien, effondrement s'il n'y survit pas ; personnages `meteor_wound` = 6 × force × (1 − 0,7 f) PV et sonnés 1 s, sauf à l'abri et la sorcière ; arbres arrachés dans 0,6 × souffle, en feu à souffle + 6 m avec 60 % de chance ; métal), `set_tree_on_fire`, `is_burning`, `_burn_out` (souche, bois perdu), `_drop_metal`/`_metal_tile_ok` (tuile libre la plus proche du cratère), `_on_shower_finished` (bilan, toast du métal, récit `meteores_finie`), `get_showers()`, `get_craters()`, `restore_shower()`, `restore_crater()`. `_cataclysm_lasting()` couvre la pluie en cours (« Les météorites tombent (encore N s) »).
- **Le métal céleste** : `ResourceNode.Type.METAL` (dessins `celestial_metal.png`, `celestial_metal_empty.png`, `debris_metal.png`, icône `ui/icon_metal.png`, faits par `tools/pixel-art/make_celestial_metal.py`, recoloration bleu glacier de l'or). Il se récolte comme l'or (pioche, même vitesse, même sprite de chargement que l'or pour l'instant). `Costs.ORDER` a `metal`, `Costs.NAMES` donne « métal céleste ». La barre des réserves ne le montre qu'après le premier gisement vu (`_metal_seen`) ; elle se resserre alors (séparation 4, valeurs de 40 px) pour ne pas toucher le bouton Encyclopédie. Minicarte bleu glacier ; ordre « extraire le métal céleste », réplique `ordre_metal`, récit `metal_epuise`.
- `Apocalypses.KINDS` = `["seisme", "tornade", "meteores"]` ; les boutons du panneau Cataclysme prennent la clé `court` de la config (« Météorites »).
- Sauvegarde : clés `meteores`, `crateres`, `metal`, `metal_vu`.
- Son : `meteorite` (sifflement qui descend puis boum, `tools/music/partitions.py`), délai `0,15 s` dans `music.gd` pour que deux impacts proches ne se couvrent pas.
- Réglages `[meteores]` d'`apocalypses.cfg` ; récits `signes_meteores`, `meteores`, `meteores_finie`, `metal_epuise` ; article `meteorites.md` (thème « Les apocalypses »), `or.md`, `apocalypses.md`, `modes-de-jeu.md` relus ; docs/08 § 8.7, docs/06.
- Tests : `test_meteors` (43), `test_cataclysm` (42).
- Recette : captures en jeu dans `/mnt/project-files/recette-meteorites/` ; scénarios B dans `PLAN.md`. Corrigé à la recette : trop de métal (493 unités à la force 4, chance ramenée de 30 % à 15 %) ; la barre des réserves débordait sur le bouton Encyclopédie ; le bouton du panneau disait « Pluie De Météorites » ; les traînées du ciel sortaient de l'écran ; la boule de feu et l'éclair étaient trop petits.
### Valeurs 🟡 (choix de Claude, à valider en jouant)
- Zone 7 m par point de force ; 3 + 3 impacts par point ; 6 s + 2 s par point ; ombre 2,5 s avant ; souffle 3 m + 0,4 m par point ; bâtiments 10 % des PV max par point, pierre × 0,7 ; 6 PV par point ; feu à 6 m, 60 %, 12 s ; cratère 5 min ; métal 15 % par impact (au moins un par pluie), 60 à 120 unités.
### Points à surveiller
- Le métal céleste sert à la forge (#86) ; la monnaie (#87) aussi, depuis le sprint 25.
- Le métal porté a son dessin depuis le 22/12 : un panier de blocs bleutés (`<qui>_carry_metal.png`, `make_humans_v2.py --metal`), pour le villageois, l'artisan, le soldat et la sorcière. Sa pastille aussi (`action_metal.png`), et la fiche dit « extrait du métal céleste ».
- Suite : l'eau sur la carte (#73, livrée), puis le tsunami (#76).

## L'eau sur la carte (#73, 21/12, décision 90)
Le tsunami demande une côte. Le PO a choisi (décision 90) : la mer sur un bord et 2 ou 3 petits lacs, sans rivière pour l'instant.
### Ce qui est livré
- `MapGen` : `Thing.WATER` (et `Ground.WATER`) ; `_place_water()` après les bosquets et le camp ennemi (tirage à part, graine `:eau`) ; `_place_sea()` sur le bord le plus proche de la Maison commune (`sea_side` : 0 x = 0, 1 y = 0, 2 x = max, 3 y = max ; `_sea_sides()` écarte en Conquête les deux bords du coin du camp), côte qui ondule (`coast_depth`) ; `_place_lakes()` (taches rondes au bord qui ondule, loin de la Maison commune, de la mer, des grottes et du camp, `lakes` : leurs centres) ; `is_water`, `is_sea`, `water_tiles`, `edge_distance`, `shore_distances`. L'eau n'est pas « walkable » ; `_connect` contourne l'eau (`_line_hits_cave` voit aussi l'eau, `_link` ne passe pas dedans, `_open` ne la vide pas). `ground_image()` : bleu 1 dans l'eau, 0,5 et 0,25 sur les deux tuiles de la plage ; rouge = profondeur dans l'eau.
- Le dessin : `ground.gdshader` peint l'eau opaque (rampe Eau, plus sombre au large, reflets qui ondulent par pas de 1/8 s, écume qui va et vient sur la rive) et une plage de sable (sable mouillé contre l'eau). Pas de nouvelle image.
- `Game` : `_register_water()` (tuiles prises dans `_occupied_tiles` : ni bâtiment, ni ressource, ni touffe, ni gibier ; cases bouchées par `PathGrid.mark_water`), `is_water_tile`, `is_water_at`, `water_count`, `land_point(pos, vers)` ; la faille qui touche l'eau entame la rive et se remplit (voir « La faille qui touche l'eau ») ; `nearest_exit` ne part pas par la mer ; `meteor_impact` dans l'eau : une gerbe (`Crater.setup_splash`), ni cratère ni métal sur place ; `_check_water_seen()` (récit `eau`).
- `PathGrid` : `mark_water`, `is_water_cell`, `dry_point(p, depuis)` ; `Unit.move_to` ramène sur la rive un ordre donné dans l'eau.
- `Raids.spawn_tile` : une pointe dans la mer recule vers la Maison commune ; `Wildlife._edge_point` ne tire pas un point de mer.
- Minicarte : `COLOR_WATER`. Réglages `[eau]` de `carte.cfg` (la clé `part` disparaît). Article `eau.md` (thème « Le monde »), `carte.md` relu ; récit `eau`.
- Tests : `test_water` (26), `test_map_gen` adapté.
- Recette : captures dans `/mnt/project-files/recette-eau/` ; scénarios B dans `PLAN.md`.
### Valeurs 🟡 (choix de Claude, à valider en jouant)
- Mer de 8 % du côté (15 tuiles, 46 m), côte qui ondule de 5 tuiles ; 0,7 lac pour 100 × 100 tuiles (3 sur la grande carte), rayon de 3 à 6 tuiles, à 26 tuiles au moins de la Maison commune et 30 entre eux ; plage de deux tuiles.
### Points à surveiller
- Le dessin de l'eau est tout entier dans le shader du sol : les arbres de la rive sud cachent une partie des lacs (perspective).
- Pas encore : rivière et gués (décision 33), pêche, bateaux ; l'eau ne gèle pas en hiver.
- Suite : le tsunami (#76, livré).

## Le tsunami et la digue (#76, 21/12, décision 89)
Le dernier cataclysme du mode Cataclysme ; la digue a été validée le 13/12 (30 pierre, 200 PV par tuile).
### Ce qui est livré
- `Tsunami extends Node2D` (`scenes/world/tsunami.gd`, dans la couche du sol) : phases `SIGNS` (la mer se retire), `WAVE`, `STAY`, `EBB`, `MUD`, `DONE` ; `setup(game, tuile_de_côte, sea_side, force)` ; `span`/`reach` en tuiles, `limit_at` (demi-ellipse) ; `_next_ring` : remplissage anneau par anneau par les 4 voisins (pas de diagonale entre deux digues), avec une pénalité d'avance ; une digue appelle `Game.tsunami_dike`, qui dit si elle tient (`held`). Le dessin passe par le shader du sol : `_paint()` écrit une image (rouge l'eau, vert le sable à nu, bleu la boue) donnée à `GroundOverlay.set_flood` (uniformes `flood_map`, `has_flood` de `ground.gdshader`, fonctions `water_color` et `foam_color` partagées avec la mer). `to_dict`/`load_dict`.
- `Game` : `_tsunami_for(e)` (créé aux signes ; le centre de l'apocalypse devient la côte en face, `coast_tile_for`), `tsunami_ground`, `_tsunami_struck` (bruitage `vague`, récit `tsunami`, musique `quake_struck`), `tsunami_ring` (bâtiments : `tsunami_damage` = PV max × 0,15 × force × distance × matériau × entretien ; personnages : `_carry_unit`, emportés vers l'intérieur et blessés ; arbres en feu éteints, `_put_out`), `tsunami_dike`, `tsunami_ebb` (tas de bois flotté et de poissons sur les tuiles libres des anneaux 0 à 2), `_on_tsunami_finished` (bilan, récit `tsunami_fini`), `get_tsunamis()` (sans ceux qui partent), `has_sea()`, `restore_tsunami()` ; `_cataclysm_lasting()` attend l'eau retirée.
- `Trails.soggy` : vitesse par tuile détrempée (× 0,6 pendant 90 s), lue par `speed_at`.
- `Apocalypses.KINDS` gagne `tsunami` ; `pick_kind()`/`possible_kinds()` l'écartent sans mer (tirage et fausses alertes de la sorcière).
- `Dike extends Building` (`scenes/entities/dike.gd`, `[digue]` de `batiments.cfg`) : liens avec les voisins (`set_links`, `Game._relink_dikes`, `dike_at`), dessin par combinaison de voisins comme la palissade (`make_dike.py`, `dike*.png` : neuf, abîmée, ruine), `is_walkable()` seulement en ruine (22/12, le PO voyait les personnages passer à travers ; voir plus bas), pas de flammes ni de toast « en feu ». `en_ligne = true` : `confirm_placement` relance la pose (au doigt aussi depuis le 22/12). `BuildingCatalog.stone_only` : pas de × 1,5 de la pierre sur les PV et le travail.
- `ResourceNode.TEX_DEBRIS` : tas de poissons (`debris_fish.png`, `make_fish.py`).
- La digue est un **mur** (22/12, `tests/test_dike.gd`) : `PathGrid.add_wall/remove_wall/wall_between` en plus des cases bouchées, car sans chemin (ou pour le dernier bout) un personnage finit en ligne droite. `Unit._meets_wall` refuse le pas qui y entre, cherche une fois un autre chemin, puis `_blocked_by_wall` : l'ennemi attaque la digue, les autres s'arrêtent. `nearest_free`, les places de récolte (`claim_slot`) et d'arrivée (`_arrival_places`) restent du bon côté. Pas de démolition. La **porte** (`DikeGate`, `[porte_digue]`, `dike_gate.png`) : `PathGrid.add_gate` ; la grille la laisse ouverte et `find_path(…, shut)` / `wall_between(…, shut)` la ferment pour qui n'est pas du village (`Unit.gates_shut`) ; `Game._sync_dike` règle mur, porte ou brèche ; elle remplace un tronçon (`_dike_to_replace`). **Pose en ligne** : `confirm_placement` relance la pose (au doigt, `_ghost_to_next`) ; un bâtisseur occupé garde son tronçon (`_busy_on_dike_near`) puis passe au plus proche (`_next_dike_site`). Le prix, les PV et le travail de la porte ne sont pas encore validés par le PO. La palissade du camp ne passe pas par `add_wall` (elle a toujours ses portes).
- Sauvegarde : clé `tsunamis`. Bruitage `vague.ogg` (`vague()` de `partitions.py`, `musique.cfg`). Réglages `[tsunami]` d'`apocalypses.cfg` ; récits `signes_tsunami`, `tsunami`, `tsunami_fini` ; articles `tsunami.md` (« Les apocalypses ») et `digue.md` (« Les bâtiments ») ; `apocalypses.md`, `modes-de-jeu.md`, `eau.md` relus.
- Tests : `test_tsunami` (37). Passes complètes : 92 fichiers, 2 466 vérifications, 0 échec, en normal et en `--max-fps 20`.
- Recette : captures en jeu dans `/mnt/project-files/recette-tsunami/` ; scénarios B dans `PLAN.md` ; résultats dans `RESULTATS-2026-12-21-tsunami.md`.
### Valeurs 🟡 (choix de Claude, à valider en jouant)
- Côte de 2 × (30 m + 12 m par point de force) ; la mer recule de 2 + 1 tuile par point ; l'eau entre de 6 m + 7,5 m par point, à 7 m/s, reste 6 s et se retire en 6 s ; bâtiments 15 % des PV max par point, pierre × 0,5 ; emportés de 2 m + 1 m par point, 8 PV par point ; digue : 60 PV par point de force (une digue neuve tient jusqu'à la force 3), brèche qui freine de moitié ; sol détrempé 90 s à × 0,6 ; bois flotté 1 + 1 tas par point (30), poissons 1 + 0,5 par point (40).
### Points à surveiller
- Les villageois paraissent bleutés sur certaines captures : c'est la silhouette derrière les arbres, pas l'eau.
- L'eau avance par les côtés des tuiles : une ligne de digues en escalier (tuiles qui se touchent par un coin) tient aussi, mais le moindre trou laisse passer l'eau.
- Coquillages (#286) et limon (#285) sont arrivés avec le sprint pilote. Pas encore : la technique « Digues » (#85), un tsunami sur une carte sans mer (impossible aujourd'hui : il y a toujours une mer).
- Suite : la recherche et développement (#85, #86).

## La bibliothèque et la recherche (#85, 21/12, décision 91)
Le PO a demandé une PR distincte par nouveauté : celle-ci livre la bibliothèque et l'arbre des techniques ; la forge (#86) suit dans sa propre PR.
### Ce qui est livré
- `Techniques` (`scripts/techniques.gd`) : catalogue lu dans `resources/techniques.cfg` (`nom`, `resume`, `cout`, `savoir`, `prerequis`, `effets`, `debloque`, `a_venir`) et état partagé de la recherche (variables de classe comme `Life.gauges`) : `known`, `current`, `progress`, `paid` ; `state_of` (connue, en cours, disponible, verrouillée, à venir), `can_start`, `start`, `abandon`, `advance`, `discover`, `factor(effet)` (produit des multiplicateurs des techniques connues), `unlocking(bâtiment)`, `to_dict`/`load_dict`. `Game._ready` appelle `Techniques.reset()`.
- `Library extends Workshop` depuis #86 (`scenes/entities/library.gd`, `[bibliotheque]` de `batiments.cfg` : 200 bois et 100 or, 400 PV décidés ; travail 400, emprise 4, `chercheurs` 4 🟡) : `researchers`, `admit`, `forget`, `release_all`, `knowledge_rate()`. Dessins `library*.png` (560 × 480) par `tools/pixel-art/make_library_v2.py`.
- `Human` : `go_library`, `enter_library`, `leave_library`, `_check_library` (sortie si la bibliothèque tombe ; épuisé, il souffle sur place : `_library_resting`), `research_rate()` = intelligence × `work_efficiency()`, `current_activity()` = `Life.RESEARCH` (« recherche » : fatigue 2/min 🟡, fait progresser l'intelligence, `vie.cfg`), signal `library_full`, `can_collapse_from_fatigue` faux dedans ; l'alarme ne les sort pas.
- `Game` : `libraries()`, `researchers()`, `knowledge_rate()`, `order_library` (clic droit sur une bibliothèque intacte), `release_researchers`, `open_research_panel`, `start_research` (paie), `abandon_research` (rend), `_research_tick` (dans `_process`), `_on_discovery` (toast, récit `decouverte`, bruitage `decouverte`, fierté, `tally["techniques"]`), `_on_library_lost` / `_research_stalled` (récits `recherche_arretee`, `recherche_reprise`). Échap ferme le panneau sans mettre en pause.
- Interface : `ResearchPanel` (`scenes/ui/research_panel.gd`, au milieu de l'écran : recherche en cours, barre, temps restant, « Abandonner », une ligne par technique avec état, effet, prix ou prérequis, « Rechercher ») ; fiche du bâtiment : lignes Chercheurs et Recherche, boutons « Recherches… » et « Faire sortir les chercheurs ».
- Effets branchés : `recolte` (`Human.harvest_per_tick`), `champ` (`Farm.field_food`), `guerison` (`Life.healing_per_second`), `renfort` (`Building.reinforce_cost`, `start_reinforce`), `digue` (`Game.tsunami_dike`), `abri` (`Shelter.capacity`).
- Sauvegarde : clé `recherche`, et `bibliotheque` par chercheur.
- Son : `decouverte` (arpège, `tools/music/partitions.py` ; seul ce fichier a été encodé, la ligne ajoutée à `musique.cfg`).
- Récits `bibliotheque_finie`, `bibliotheque_entree`, `recherche_lancee`, `decouverte`, `recherche_abandonnee`, `recherche_arretee`, `recherche_reprise` ; bulles `ordre_bibliotheque`, `refus_bibliotheque` ; articles `bibliotheque.md` et `recherche.md`, nouveau thème « Le savoir » ; docs/05, 08, 10 (§ 10.2), 03.
- Tests : `test_research` (44).
### Valeurs 🟡 (choix de Claude, à valider en jouant)
- Coûts et savoir de chaque technique (tableau de docs/10 § 10.2) ; effets : récolte ×1,2, champ ×1,5, guérison ×1,5, renfort ×0,5 (prix et travail), digue ×0,6 des dégâts, abri ×1,67 (25 places).
- 4 chercheurs par bibliothèque ; une recherche à la fois ; « Abandonner » rend tout le prix et perd le savoir.
### Points à surveiller
- L'ennemi ne vise pas encore la bibliothèque en priorité (#56, #81).
- La bibliothèque n'est pas dans l'atelier de dessin (comme l'hôpital, la hutte et l'abri).

## La forge du métal céleste (#86, 21/12, décision 91)
PR distincte, posée sur celle de la bibliothèque (#219) : elle en reprend le code.
### Ce qui est livré
- `Workshop extends Building` (`scenes/entities/workshop.gd`) : base commune des bâtiments où l'on entre travailler. `workers`, `places_key()` (clé de `batiments.cfg` : `chercheurs`, `forgerons`), `capacity`, `is_open`, `has_room`, `door`, `admit`, `forget`, `release_all`, `exit_point`, `activity()`, `worker_rate(h)`, `work_rate()`. `Library` en hérite (`researchers` reste un alias de `workers`).
- `Human` : l'entrée en bibliothèque devient générique (`go_workshop`, `enter_workshop`, `leave_workshop`, `_check_workshop`, `is_in_workshop`, `is_workshop_resting`, signal `workshop_full`) ; les appels « library » restent comme raccourcis. `forge_rate()` = construction × `work_efficiency()`. Équipement : `sky_weapon`, `sky_armor`, `can_wear_gear()` (soldat, chevalier : `Forge.WEARERS`), `lacks_gear`, `go_equip(forge)`, `wear(arme, armure)` (signal `equipped`), `_check_equip` à la porte ; `get_attack` × `Forge.bonus("arme")`, `get_defense` × `Forge.bonus("armure")` ; lueur `GearGlow` (dessinée par le code : halo additif, anneau au sol, étoile pour l'arme).
- `Forge extends Workshop` (`scenes/entities/forge.gd`, `[forge]` de `batiments.cfg` : 150 bois et 50 or, 350 PV décidés ; travail 350, emprise 3, `forgerons` 1, `cout_arme`, `cout_armure`, `travail_arme` 120, `travail_armure` 160, `bonus_arme` et `bonus_armure` 1,3) : `orders`, `forged`, `stock`, `order`, `advance(delta)` (signal `item_forged`), `hand_out`, `stock_text`, `to_dict`/`load_dict`. Dessins `forge*.png` (440 × 400) par `tools/pixel-art/make_forge_v2.py`.
- Bâtiments verrouillés : clé `technique` de `batiments.cfg`, `BuildingCatalog.required_technique` / `is_unlocked` ; le menu grise le bouton (infobulle « Il faut d'abord découvrir… ») et `Game.start_placement` refuse (`MSG_LOCKED`).
- `Game` : `forges()`, `order_forge` (clic droit : les soldats et chevaliers à qui il manque une pièce vont la prendre, les autres entrent forger), `forge_item` (paie), `release_smith`, `_forge_tick` (toast « Forgée : … », récit `piece_forgee`, bruitage `enclume`), `_on_equipped` ; messages `MSG_FORGE_FULL`, `MSG_NO_GEAR`, `MSG_NO_SMITH_ROOM`.
- Fiche : lignes Forgeron, En forge, Prêt à porter ; boutons « Forger une arme », « Forger une armure », « Faire sortir le forgeron ».
- Sauvegarde : `forge` par bâtiment (commandes, avancement, réserve), `forge` par forgeron, `equipement` par humain.
- Récits `forge_finie`, `forge_entree`, `forge_sans_forgeron`, `piece_forgee`, `equipe` ; bulles `ordre_forge`, `refus_forge`, `ordre_equipement`, `equipe` ; article `forge.md` (thème « Le savoir »), `recherche.md` et `meteorites.md` à jour.
- Tests : `test_forge` (34) ; `test_research` suit la forge sortie de « bientôt ».
### Valeurs 🟡 (choix de Claude, à valider en jouant)
- Prix et travail des pièces (arme 15 métal et 20 or, 120 ; armure 20 métal et 30 or, 160) ; une place de forgeron ; seuls soldats et chevaliers s'équipent.
### Points à surveiller
- La lueur est dessinée par le code : de vrais dessins d'armes et d'armures sur les personnages restent à faire.
- L'ennemi ne s'équipe pas ; la forge n'est pas une cible prioritaire.
- Une pièce par soldat et par sorte ; pas de casse ni d'usure.

## La faille qui touche l'eau : une gorge (21/12)
Le PO a vu une faille par-dessus un lac : « si ça touche l'eau, il faut pouvoir la remplir, ça fera une gorge, telle une rivière ». Pas de ticket GitHub. Avant, le chemin de la faille contournait l'eau (`_fault_forbidden`) et la longeait : sur 60 séismes au bord de l'eau, 55 débordaient sur le lac par leur largeur.
### Ce qui est livré
- `Cracks` : `setup_fault(…, forbidden, water_check)` et `restore_fault(…, water_check)` (`Game.is_water_tile`) ; `_walk` s'arrête au premier pas dans l'eau (le point dans l'eau est gardé : l'embouchure). `_init_water()` : les points d'où le trou touche une tuile d'eau (`_touches_water`, demi-largeur) sont les sources ; distance le long de la faille (bras et branches reliés par leurs points communs, Dijkstra) dans `_flow` ; `wet`, `_wet_end` (une ligne qui débouche dans l'eau n'est pas effilée), `fill_age`, `fill_speed()`, `fill_duration()`, `is_full()`. Dessin : `_draw_walls` ajoute l'eau (`_water_polys(front)` pendant le remplissage, `_draw_water` : surface à `WATER_STRATA` = 3 strates sous la lèvre, liseré d'écume, reflets) ; pleine, seules les trois premières strates sont dessinées. `_hole(…, clip)` découpe l'ombre, la lèvre et le masque au bord des tuiles d'eau (`_clip_land`, mis en cache une fois ouverte) ; pas de cailloux sur l'eau.
- `Game` : `_fault_forbidden` ne garde que la Maison commune ; `fault_origin` ramène sur la rive un épicentre dans l'eau (`land_point`, vers la Maison commune) ; au choc, une faille mouillée : bruitage `vague` à l'embouchure (`_fault_mouth`), récit `faille_eau`, variable `gorge` du bilan. Les débris évitaient déjà l'eau (`_debris_tile_ok`).
- Réglage `[seisme] remplissage` (15 m/s 🟡). Articles `seisme.md` (« La gorge ») et `eau.md` ; récit `faille_eau`.
- Tests : `test_water` (+10 sur la faille). Passe complète : 92 fichiers, 2 474 vérifications, 0 échec.
- Recette : captures dans `/mnt/project-files/faille-gorge/` ; scénarios B dans `PLAN.md`.
### Points à surveiller
- La gorge reste infranchissable et sans gué ni pont (backlog). Une faille qui frôle seulement la rive se remplit aussi.
- Une faille d'une sauvegarde d'avant l'eau, qui tombe aujourd'hui dans un lac, est découpée au bord de l'eau et pleine.
- La vague d'un tsunami ne remplit pas une faille loin de l'eau permanente.

## La charte dans toute l'interface (21/12, décision 92)
Demande du PO du 21/12, capture de l'écran « Victoire ! » à l'appui : « respecter la belle charte graphique de l'accueil », et se poser la question de tous les éléments d'interface. Le PO a validé un premier essai (l'écran de fin) puis l'habillage « voile prune + parchemin ». Pas de ticket GitHub.

### Ce qui est livré
- `scripts/charte.gd` : `veil_box`, `parchment_box`, `hud_button_box` / `style_hud_button`, `style_heading` (Cinzel), `style_text`, `rule` / `rule_texture` (le filet d'or, partagé avec l'écran titre), `switch_icon` (interrupteurs dessinés), `game_theme()` (le thème de la partie) ; `panel_theme()` complété (cases, interrupteurs, sommaire `Tree`, barres de défilement, `RichTextLabel`) ; couleurs de sens `VERT`, `ROUGE`, `ALERTE`, `ORANGE`, `BLEU`, `BLEU_CLAIR`.
- `game.gd` : `_apply_charte_theme()` pose `Charte.game_theme()` sur chaque élément de premier niveau de `UILayer` (aussi ceux ajoutés plus tard, par `child_entered_tree`) ; `hud_box()` et `_darken_button()` passent par la charte ; bandeau des ressources, objectif, barre de production, pastilles et rectangle de sélection aux couleurs de la charte.
- Voile prune : narrateur, notifications, fiches (personnage, bâtiment, grotte), menu « Construire », multi-sélection, panneau Cataclysme, ligne d'aide, bandeau Pause, tutoriel et sa flèche, horloge.
- Parchemin : écran de fin, menu de la partie, encyclopédie (aussi sur l'accueil), chronique. Intertitres de l'encyclopédie en bois sombre et liens en bleu d'eau sombre (`Encyclopedia.TITLE_COLOR`, `to_bbcode`).
- Barres de vie, humeur, fantôme de pose : vert, or, brique, contour prune.
- Tests : `test_charte_jeu` (19 vérifications, captures de chaque écran avec `--shots`).

### Valeurs 🟡 (choix de Claude, à valider en jouant)
- Opacité du voile : 82 % pour les boutons, 86 à 92 % pour les panneaux ; alerte `#d9625a`, vert des barres de vie `#8fc46e`.

### Points à surveiller
- Restent à l'ancien style des images, pas des styles : anneaux de sélection, icônes du bandeau des ressources, portraits des boutons de production.
- Philosopher est un peu plus étroite que la police d'avant : aucun débordement vu sur les captures 1280 × 720, à vérifier sur téléphone.
- Pas joué dans le navigateur : à faire par le PO dans la version en ligne.

## Le zoom sur le personnage choisi (21/12, décision 93)
- Un personnage choisi seul d'un clic ou d'un tap : la caméra zoome à fond (2,5, en 0,4 s) et le place au milieu de la place libre à droite de la fiche et du menu « Construire » (`Game._start_zoom_on`, `_update_zoom_on`, `free_view_center`). Le personnage glisse à l'écran pendant que la vue se rapproche ; la place libre est recalculée à chaque image.
- Pas de zoom au rectangle, au double-clic, à Ctrl+clic, en multi-sélection ni aux jumelles ; glisser, la molette ou le clavier l'arrêtent. Le glissement horizontal du #144 reste pour les autres sélections. Réglé par `reveal_selection`, coupé dans les tests (sauf `test_reveal_selection` et `test_zoom_on_select`) et derrière l'écran titre.
- Vérifié dans Chromium sur une version compilée : captures dans `/mnt/project-files/zoom-selection/`.
- Coucou : pendant le zoom, il fait coucou de la main (`Unit.wave`, clip `UnitAnimations.WAVE`, `Unit.WAVE_TIME` = 8/6 s, la durée du babil) et sa bulle « comment il va », dite au clic, dure le temps du zoom en plus. Dessins `<qui>_wave.png` (villageois, artisan, soldat, sorcière ; 4 images de face) tirés par `make_humans_v2.py --wave`, qui ne réécrit pas les autres dessins ; ils sont dans l'atelier (à republier après la fusion). Sans dessin (chevalier) : de petits sauts.
- Dézoom (22/12) : le coucou fini (`ZOOM_OUT_AT` = `Unit.WAVE_TIME`, 1,3 s après le clic), la vue revient aussitôt au zoom d'avant en `ZOOM_OUT_TIME` (0,5 s), toujours centrée sur lui dans la place libre ; tout le mouvement dure `ZOOM_TOTAL` (1,8 s ; 3,2 s avant l'accélération demandée par le PO le 22/12). Un clic pendant ce temps garde le zoom d'avant le premier (`_zoom_from`, `_zoom_start`).
- Babil (22/12) : pendant le coucou, il babille d'une petite voix aiguë, une syllabe par image du geste (bruitage `babil`, `tools/music/partitions.py`, 8 × 1/6 s, la longueur suit `Villager.WAVE_FPS`). Pour ajouter un son sans réécrire les autres OGG : lancer `build.py`, puis remettre les autres fichiers avec `git checkout` (l'encodeur ne rend pas des fichiers identiques).
- À surveiller : sur un petit écran en portrait, le menu « Construire » laisse peu de place ; la place libre ne descend pas sous le quart droit de l'écran.

## Les coups d'outils (22/12, décision 94)
- Demande du PO : revoir les animations de coup du villageois, de l'artisan, du soldat et du chevalier, « que ce soit plus expressif », avec un effet BD ou scintillant.
- Dessins : `make_humans_v2.py --coups` (`SWINGS` : poses par vue ; `SWING_AT`, `SWING_LEAN` : le rythme et le buste ; `SWING_TRAIL` : la traînée) et `make_knight_v2.py --coups`, 6 images par coup ; `make_hit_sparks.py` pour l'éclat. Le pillard reprend les coups du soldat. La sorcière garde son ancien geste de 4 images.
- Jeu : `UnitAnimations.add_swing` (durée par image, images d'élan, image de l'impact) ; `Unit._start_swing` lance le coup, `_update_windup` joue l'élan juste avant, `HitSpark` (`scripts/hit_spark.gd`) montre l'éclat. Les règles (dégâts, récolte, cadences) sont inchangées.
- La pierre, l'or et le métal céleste ont enfin un geste : la pioche (`UnitAnimations.MINE`). Le chevalier, sans dessin de pioche, donne son coup d'épée.
- `IMPACT_POINTS` (Villager, Knight) dit où tombe le coup : le script affiche les points calculés ; à recopier si les poses changent (+2 en y ; ceux du chevalier sont avancés jusqu'à l'adversaire).
- L'arbre tremble à 0,06 s (au moment de l'impact), un peu plus fort et plus longtemps.
- Aperçu : `/mnt/project-files/coups-outils/`. L'atelier est à republier après la fusion.
- La cueillette et la moisson (22/12, décision 96, PR #242 fusionnée) : la faucille au champ (`UnitAnimations.REAP`), la main et le panier aux baies (`GATHER`), pour le villageois, l'artisan et le soldat ; poses dans `GESTURES` (`make_humans_v2.py`). Au buisson, il se tient à portée de main (`ResourceNode.BUSH_SLOT_RADIUS`) et son corps ne bouge que d'un pixel (retour du PO, 22/12). La viande se découpe au couteau, les genoux pliés (`BUTCHER`, `ResourceNode.CARCASS_SLOT_RADIUS`). Sans dessin, pas de geste : le chevalier.
- Animations : le PO laisse Claude les mener sans demander (22/12) ; il valide sur des images et un mp4.
- Le marteau des chantiers (22/12, décision 95, PR #240 fusionnée) : le villageois et le soldat bâtissent et réparent au marteau (`UnitAnimations.BUILD`, `<qui>_build_<direction>.png`). Le chevalier, en selle, et la sorcière gardent leur arme. Un coup commencé garde son outil jusqu'au bout (`Unit._swing_name`). L'atelier est à republier après la fusion.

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

Demande du PO du 23/12 : des ruines, une écriture en images que les savants devront apprendre, un peuple en avance grâce aux pierres célestes. Seuls les dessins et une musique (« mystere ») sont faits : [direction artistique](12-direction-artistique.md#les-ruines-du-peuple-ancien-2312-validées-le-2512). Rien n'est branché dans le jeu. Reste à faire : poser la première ruine au chapitre 3 (à moitié cachée par la forêt, étonnement et questions, sans explication), puis le déchiffrage par les savants dans son propre chapitre, quand le scénario sera validé.

### L'intellectuel (25/12, dessin validé, valeurs 🟡)
Demande du PO du 25/12, en réponse aux dessins des ruines : c'est lui qui apprendra la langue ancienne. Classe `intellectuel` (`Scholar`), [fiche complète](03-humains.md#lintellectuel--2512-décision-121). `Game.scholar_chance()` décide à la sortie de tout bâtiment qui produit ; `UnitStats.knowledge()` compte sa recherche (100 villageois) ; laissé sans rien à faire, il s'isole (`Scholar._update_solitude`, `Game._lonely_spot`). **À surveiller** : avec lui, une technique de 1 500 de savoir prend 4 secondes ; la clé `interdits` de `classes.cfg` et `Human.can_do()` disent ce qu'un humain ne sait pas faire du tout. Test : `test_scholar` ; les autres tests n'en voient jamais naître (`wants_scholars`). Reste à faire : son apparition et le déchiffrage dans l'Histoire.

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
Trois tickets enchaînés par une tâche planifiée, réunis dans la branche `claude/sprint-pilote` ; une seule PR finale vers `main`, que le PO essaie et fusionne (décision 117). Chaque ticket a eu sa PR vers cette branche (#288, #289, #290), relue par un autre passage que celui qui l'a écrite. Recette : [RESULTATS-2026-12-24-sprint-pilote](../tests/acceptation/RESULTATS-2026-12-24-sprint-pilote.md).

### Ce qui est livré
- **#207, « Poser » et « Annuler » au doigt** : `Charte.style_action_button` (couleur pleine, contour crème, gris si désactivé), `Game._layout_place_buttons` (en bas au centre, au-dessus de la barre d'aide, à gauche de la mini-carte). Pendant la pose, `_update_place_buttons` passe à chaque image : au doigt, il revoit si l'emplacement est libre et grise « Poser ». Les deux boutons sont des obstacles pour le narrateur (qui passe en haut) et pour la flèche du tutoriel. Test : `test_place_buttons`. Capture : [au téléphone](captures/poser-annuler.png).
- **#285, limon fertile après un tsunami** : `Game._leave_silt` (appelé par `tsunami_ebb`) enrichit les fermes du village dont une tuile est dans `Tsunami.flooded` et qui tiennent debout (`Farm.enrich`, `silt_left` en secondes) ; `ResourceNode.collect` ajoute `Farm.silt_extra` à la moisson sans le retirer du champ, dans la limite de ce que le villageois peut porter. Bilan `limon`, récit `tsunami_limon`, ligne « Limon fertile » de `BuildingPanel`, clé `limon` de la ferme dans la sauvegarde (absente : pas de limon). Valeurs 🟡 : `limon_bonus = 0.5`, `limon_mois = 2.0` (`resources/apocalypses.cfg`). Tests : `test_silt`.
- **#286, coquillages après un tsunami** : `tsunami_ebb` pose aussi des tas de coquillages, `ResourceNode.shells` (un tas de débris de nourriture avec son dessin, `debris_shells.png`, `make_shells.py`). Bilan `coquillages`, clé `coquillages` de la ressource dans la sauvegarde (absente : pas un coquillage). Valeurs 🟡 : `coquillages = 1.0`, `coquillages_par_magnitude = 0.5`, `coquillages_quantite = 20`. Quatre défauts des tas de poissons, corrigés pour les deux : ils disparaissaient au rechargement d'une partie et leur tuile restait prise une fois ramassés (`ResourceNode.holds_tile`) ; on les découpait au couteau et on rapportait un jambon (`is_beached` : à la main, dans le panier du pêcheur) ; de loin, ils n'avaient pas d'icône. L'ordre et la question « pas son métier » parlent de la plage, plus de viande (`bulles.ordre_plage`, `task_words`). Tests : `test_shells`.

### Points à surveiller
- Les 60 pixels sont ceux du jeu (écran de 960 × 540) : sur un petit téléphone en paysage, les boutons font environ 43 points. À juger par le PO sur son téléphone. Téléphone tenu debout, ils sont petits, comme toute l'interface.
- Le limon s'use aussi en hiver, quand rien ne pousse : un tsunami au début de l'hiver ne profite pas aux fermes.
- Les poissons et les coquillages ramassés portent l'icône et le panier du pêcheur : pas de dessin de panier propre aux coquillages.

### Suite
Le PO dit s'il garde cette façon de travailler (#287). Prochain chantier de l'Histoire : le chapitre 3 (#278).

## Sprint 24 : Défendre et prévoir (#292, 25/12)
Trois tickets choisis et lancés par le PO (décisions 118 et 119), un commit par ticket, une seule PR vers `main`, que le PO essaie et fusionne. Recette : [RESULTATS-2026-12-25-sprint24](../tests/acceptation/RESULTATS-2026-12-25-sprint24.md).

### Ce qui est livré
- **#193, la palissade du village** : `Wall` (`scenes/entities/wall.gd`), base commune des murs en ligne : la digue, la palissade et leurs portes en héritent (liens entre voisins, porte qui s'ouvre aux siens). Dans `game.gd`, `_walls`, `_relink_walls`, `_wall_to_replace` (une porte ou un tronçon neuf remplace un tronçon, clé `remplace`), `wall_at`. Pose en ligne pour tout bâtiment `en_ligne` : glisser la souris, ou toucher loin du dernier tronçon au doigt (`_line_from`, `line_tiles`, `line_sites`, `place_line`), avec le nombre et le prix dans l'aide. `Unit.nearest_enemy_building` ignore les murs : les pillards ne s'y attaquent que s'ils n'ont pas d'autre chemin. Le menu « Construire » défile quand il ne tient plus à l'écran. Dessins : `make_palisade_v2.py`. Test : `test_palisade`.
- **#78, l'observatoire** : `Observatory extends Workshop` (`scenes/entities/observatory.gd`), `[observatoire]` de `batiments.cfg`, débloqué par la technique `astronomie`. `Game.order_observatory` y envoie le plus intelligent de la sélection, s'il a `intelligence_min`. `Game.seer_info` rend l'observatoire dès qu'un astronome y est, sinon la sorcière. `Apocalypses.Event.precise` (sauvegardé) : annonce avec force et zone, dessinée par `ForecastZone` (`scenes/world/forecast_zone.gd`) et sur la mini-carte (`MiniMap.zones_source`). Dessins : `make_observatory_v2.py`. Test : `test_observatory`. Animation (demande du PO du 25/12) : la lunette monte et descend tant qu'un astronome observe (`BuildingMotion.machine`, `driven`) et revient au repos sans lui ; les cercles de la sphère armillaire tournent et l'étoile scintille toujours ; en feu, tout est figé. Test : `test_building_motion`. Compte à rebours (demande du PO du 25/12) : `DoomCountdown` (`scenes/ui/doom_countdown.gd`), entre l'horloge et les toasts (`Game.layout_toasts`), une barre par apocalypse annoncée par l'observatoire (les deux plus proches) : elle se vide du jaune au rouge, clignote la dernière minute, compte les habitants dans la zone ; un clic y mène la caméra. La sorcière, moins précise, n'a pas de barre.
- **#48, la marche avec une charge** : une planche par charge et par métier (`<qui>_carry_walk_<charge>.png`, 5 vues, 4 images), tirée par `make_humans_v2.py --charges` ; `Villager.add_carry_walks` la découpe, `Human._loaded_walk` la choisit. Arrêté, le personnage garde son image de face. Test : `test_loaded_walk`.

### Valeurs 🟡 (choix de Claude, à valider en jouant)
- Porte de la palissade : 25 bois, 150 PV, travail 30. La palissade ne s'use pas.
- Observatoire : 9 m de côté, travail 600, une place, 5 d'intelligence au moins, annonce 30 minutes de jeu avant (six journées ; la sorcière : 10 minutes). Une fausse alerte de l'astronome ne fâche personne.

### Points à surveiller
- En réglage « Fréquentes », les apocalypses se suivent toutes les 12 à 20 minutes : l'observatoire annonce donc la suivante dès que la précédente est passée, et non 30 minutes avant.
- Une apocalypse déjà criée par la sorcière n'est pas annoncée une seconde fois : sa zone exacte ne se dessine pas.
- L'observatoire, comme la bibliothèque, la forge et le marché, n'a pas encore de neige sur le toit en hiver.

### Suite
Le rangement des assets (#91) est prévu au début du sprint 25, si possible une fois la PR #277 tranchée.

## Sprint 25 : Ranger et commercer (#297, 25/12)
Trois tickets choisis et lancés par le PO (décision 120), un commit par ticket, une seule PR vers `main`, que le PO essaie et fusionne. Recette : [RESULTATS-2026-12-25-sprint25](../tests/acceptation/RESULTATS-2026-12-25-sprint25.md).

### Ce qui est livré
- **#91, première tâche, les dessins rangés** : 881 dessins déplacés sans changer un pixel. `assets/civilizations/bretons/` (`units/<qui>/`, `buildings/<quoi>/`, `boats/<quoi>/`), `assets/story/<qui>/` pour les personnages du mode Histoire, `assets/shared/` pour le commun (animaux, ressources, décor, interface, effets, sons). Le jeu ne construit plus un chemin à la main : `Art.path(genre, nom)` et `Art.texture` (`scripts/art.gd`) lisent `resources/dessins.cfg`, une ligne par préfixe de nom, le plus long l'emporte. Les outils Python font de même avec `tools/pixel-art/art_paths.py`. Un nouveau personnage : une ligne dans `dessins.cfg`, un dossier. Test : `test_art_paths`.
- **#87, première partie, la monnaie** : `Caravan` (`scripts/caravan.gd`) mène le marchand et son âne (`Extra`) : absent, en chemin, au marché, sur le départ. `Game.mint_coins`, `deal`, `_use_ware` ; le trésor `_coins` dans le bandeau ; boutons dans la fiche du marché (`BuildingPanel`). Tout se règle dans `resources/marchand.cfg`. Dessins : `make_merchant.py`. Article `monnaie.md`, récits `frappe`, `marchand_en_route`, `marchand_arrive`, `marchand_part`, `affaire`. Test : `test_currency`.
- **#59, en partie, les sons de la nature** : `AmbientSound` (`scripts/ambient_sound.gd`), réglé par `resources/ambiance_sonore.cfg` ; sons de `tools/music/ambiances.py` ; bus et volume « Nature » ([détails](13-musique-et-bruitages.md#135-bis-la-nature-sprint-25)). Test : `test_ambient_sound`.

### Valeurs 🟡 (choix de Claude, à valider en jouant)
- 5 métal céleste pour 10 pièces ; les prix, les délais et les marchandises du marchand ([tableau](10-ennemi-savoir-commerce.md#le-marchand-de-passage-sprint-25)).
- Les volumes de la nature et le rythme des chants, à juger à l'oreille.

### Points à surveiller
- Le marchand ne peut être ni attaqué ni escorté : c'est prévu dans #87. (Ses prix suivent l'offre et la demande depuis le sprint 26.)
- La monnaie arrive tard dans une partie : il faut la forge, donc du métal céleste (une pluie de météorites, ou un îlot au large).
- Une branche ouverte avant ce sprint qui ajoute ou déplace des dessins (les ruines, PR #277) doit suivre le nouveau rangement avant sa fusion.
- Un nouveau bus de son se déclare dans `default_bus_layout.tres`, sinon il reste muet dans la version web.

### Suite
#87 : les impôts et les autres villages. #91 : les Vikings, dans leur propre dossier. #59 : les voix. Le chapitre 3 (#278) attend la relecture du scénario par le PO.

## Sprint graphisme : démarches et entraînement (#301, 25/12)
Demandé par le PO, d'après une affiche d'exercices de cardio (mouvements seulement, dessins originaux) et une planche de sprites. Le défilement du menu de recherche (#298) est livré à part.

- **#300, les démarches** : `tools/pixel-art/make_gaits.py` dessine chaque allure à partir d'angles de genou et de coude (`GAITS`), projetés dans les 5 vues. La marche passe de 4 à 8 images (`Villager.WALK_FRAMES`), à vide et chargé. Planches `<qui>_run.png` et `<qui>_charge.png` (5 vues de haut en bas, 8 images), lues par `UnitAnimations.add_gaits`. `Unit._gait` choisit l'allure. Le galop : `make_knight_v2.py --galop`. Test : `test_gaits`.
- **#299, l'entraînement** : `<qui>_train.png` (4 exercices, `EXERCISES`), `UnitAnimations.add_training` ; la séance est `Human.CIRCUIT`, `training_clip()` donne l'exercice du moment. Tests : `test_gaits`, `test_training`.
- **Valeurs 🟡** : course au-delà de 15 m d'un ordre et marche dans les 4 derniers mètres (`Unit.RUN_FROM_METRES`, `RUN_UNTIL_METRES`) ; durées des exercices ; cadences (13, 15 et 18 images par seconde).
- **À surveiller** : courir ne va pas plus vite que marcher (l'équilibrage n'a pas bougé). Les figurants de l'Histoire (Kevin, le lancier, Corentin, le guide) gardent leur marche de 4 images (`Extra`).

## Sprint 26 : prix et impôts (#314, 26/12)
Lancé par le PO (décision 123). Une seule PR vers `main`, que le PO essaie et fusionne. Recette : [RESULTATS-2026-12-26-sprint26](../tests/acceptation/RESULTATS-2026-12-26-sprint26.md).

### Ce qui est livré
- **Le cours** : `Trade` (`scripts/trade.gd`) calcule `index(res) = rarity(res) × (1 + gap(res)) × (1 + peur_res × panic)`. La rareté lit les réserves par `Trade.stock_of` et `Trade.heads`, que `Game._ready` donne ; un test qui veut des prix fixes met `Trade.stock_of = Callable()`. `bought` et `sold` poussent l'écart ; `advance` le referme par demi-vie (le résultat ne dépend pas de la taille des pas) et relève la courbe. `Caravan.price` et `payment` suivent le même cours (`Caravan.rate`). Règles et formules : [commerce](10-ennemi-savoir-commerce.md#le-cours-des-ressources-sprint-26).
- **Le krach** (décision 124) : `Trade.panic` (0 à 1) et `Trade.crash`. Le jeu appelle `Game.market_shock(clé de [krach])` à chaque malheur et `Game.market_relief()` quand une attaque est repoussée ; `Game.is_at_war` ralentit le retour au calme ; `_tell_crash` l'annonce si un marché est ouvert. Pour qu'un nouveau malheur compte : une clé dans `[krach]` et un appel à `market_shock`. Règles : [le krach](10-ennemi-savoir-commerce.md#le-krach-sprint-26).
- **Les simulations** : `python3 -B tools/balance/market.py` (20 secondes) refait `Trade` en Python et compare les règles ; à relancer dès qu'une valeur de `[cours]`, `[krach]`, `[impots]` ou `[marche]` change. Une règle changée dans `trade.gd` se change aussi dans `Market`. Résultats : [marche.md](../tools/balance/resultats/marche.md).
- **Les pièces** sont dorées (décision 125) : `coin()` de `tools/pixel-art/make_merchant.py`.
- **Les impôts** : `Taxes` (`scripts/taxes.gd`), levés par `Game._levy` à chaque échange, réglés par `Game.set_tax`. `Taxes.felt` est le taux ressenti par le village.
- **L'humeur** : un état de `Mood.conditions` peut valoir une force de 0 à 1 et non plus seulement vrai ou faux (`condition_now`).
- **La fiche** : `PriceBoard` (`scenes/ui/price_board.gd`) et la ligne des impôts dans `BuildingPanel`.
- **La sauvegarde** : clés `marche` et `impots`, sans changer `SaveGame.VERSION` ; l'ancien `cran` est converti.
- **Le bandeau** : il passait sous « Encyclopédie » avec le métal et les pièces (défaut du sprint 25) ; il se serre, et « −30/mois » devient « −30 » quand les six compteurs sont là.
- Tests : `test_market`, `test_crash`, `test_currency`, `test_taxes`, `test_treasury_bar`.

### Valeurs 🟡 (choix de Claude, à valider en jouant)
Toutes celles de `[cours]`, `[krach]` et `[impots]` (`marchand.cfg`), les prix de base du marché, 75 bois et 60 nourriture (`batiments.cfg`), et `impots_lourds`, `impots_legers` (`vie.cfg`).

### Points à surveiller
- Sans or en réserve, l'or vaut 132 % : le premier lot d'un village à sec coûte environ 105 bois, comme au sprint 25 (100), grâce aux prix de base baissés.
- Le krach n'a été réglé que par simulation : en Difficile, trois débutants sur quatre en voient un. À confirmer en jouant.
- La fiche du marché est haute quand le marchand est là : avec toutes les actions d'entretien, elle s'arrête juste au-dessus du bouton « Pause ». Une ligne de plus demanderait une liste qui défile.
- Les impôts rapportent peu (une pièce pour trois lots d'or à 10 %) : à revoir quand le trésor paiera de grands projets.

### Suite
Le sprint 27, la documentation (#313), attend la fusion de celui-ci. #87 : l'attaque et l'escorte du marchand, les autres villages, les grands projets.

## 4. Décisions du PO à retenir
Toutes les décisions sont dans `docs/` (statut 🔵) et dans le ticket #50. Les plus structurantes :
- Tous les humains savent tout faire ; les classes ne diffèrent que par leurs valeurs (`resources/classes.cfg`, ±10 % par individu).
- Un objet sans dessin s'affiche comme un rectangle (ou bloc) de la bonne couleur : le jeu n'attend pas les dessins.
- Toasts de 30 s ; instructions de souris séparées en bas d'écran.
- Chaque ticket de jeu apporte : textes du narrateur, répliques, article d'encyclopédie, docs passées en 🟢 (règle de fin de ticket).
- Réparation payante (moitié des matériaux, hors or), villageois très lent (0,5 PV/s), artisan 5 PV/s.
- Annuler un chantier rend la part restante ; les bâtisseurs gardent l'expérience.
- Dépôts : la Maison commune (« Town Center » jusqu'à l'audit de la V1, décision 78) prend tout ; depuis le sprint 15, les camps de bûcheron (bois) et de mineur (or, pierre et métal céleste depuis le 22/12) prennent ce qu'ils acceptent quand ils sont plus près. Maison +5 places, plafond 50.
- Usure selon le calendrier : bois −30 %/mois, pierre −12 %/mois.
- Au doigt (20/12, décisions 87 et 88) : la fiche ouverte, un tap sur la carte la ferme seulement (sélection gardée) ; l'ordre donné, la sélection se vide et l'anneau s'efface (`Game.sheet_open`, `release_after_order`, `Unit.fade_order_ring`) ; la pose d'un chantier garde la sélection jusqu'à « ✓ Poser ».
- Entretien lancé depuis la fiche du bâtiment (« Entretenir (3 bois) ») ; le clic droit n'entretient plus un bâtiment intact ; sans matériaux, l'ordre est refusé tout de suite (16/12, #155, décisions 62 et 63).

### Questions ouvertes posées au PO (sans réponse à ce jour)
1. Les nouveaux dessins (arbre, Town Center abîmé, chantier) sont des brouillons à retoucher dans l'atelier.
2. ~~Coût et vitesse de la réparation~~ Tranchés le 15/12 : moitié des matériaux (décision 15), 0,5 PV/s inchangé (#108).
3. ~~Un ordre de déplacement doit-il passer avant la riposte d'un courageux ?~~ Tranché le 15/12 : oui, comme dans AoE2 (décision 20, #46).
4. Prénoms dans les toasts : morts et naissances seulement, tranché le 15/12 (décision 22, #117). Formes féminines : Soldate et Chevalière, tranché le 15/12 (décision 21).
5. Toutes les questions du registre (`docs/11-points-a-clarifier.md`) sont tranchées au 15/12 ; la liste des sujets à soumettre ensuite y figure.

## 5. Conventions du projet

### Git et GitHub
- Branche de travail : celle que donne la session (chaque fil a la sienne, `claude/project-thread-…`). Ne pousser nulle part ailleurs sans accord.
- **Un commit par ticket**, message en français commençant par le numéro (`#53 Construction de bâtiments`).
- Fin de sprint : Claude ouvre **la PR du sprint** vers `main` ; **le PO fusionne** (déploiement), puis Claude repart de `main` pour le sprint suivant (la branche est remise sur `origin/main`).
- Pas de fusion ni d'approbation sans demande du PO. Commentaires GitHub rares.
- Pas d'identifiant de modèle dans les commits, PR ou fichiers.
- Accès GitHub : `gh api` REST seulement (pas de GraphQL ni `gh pr`/`gh issue`).

### Fin de sprint : la documentation
Règle du PO (instructions du projet, 17/12) : à la fin de chaque sprint, **avant d'ouvrir la PR du sprint**, faire le point sur la documentation et la mettre à jour pour refléter ce que le sprint a livré, dans **un commit dédié** inclus dans la PR (par exemple « Sprint 17 : documentation à jour »). À vérifier à chaque fois :
1. `docs/HANDOFF.md` : date et état, tableau des sprints, section du sprint (ordre, ce qui est livré, valeurs 🔵 / 🟡, points à surveiller), sprint suivant, conventions si elles ont changé.
2. `docs/README.md` : date de l'état, index des objets (statut 🟢 et sprint d'arrivée), liens vers les sections renommées.
3. Les pages `docs/01` à `docs/10` : chaque ticket les met déjà à jour ; vérifier qu'il ne reste ni « à venir » pour ce qui est livré, ni ancien numéro de sprint (la feuille de route #50 fait foi).
4. `docs/11-points-a-clarifier.md` : décisions du PO du sprint dans le journal (numérotées à la suite), questions ouvertes, écarts connus.
5. L'encyclopédie du jeu (`resources/encyclopedie/`, `sommaire.cfg`) : un article par nouveauté, et les articles touchés relus (chiffres, commandes, liens).
6. La recette : `tests/acceptation/PLAN.md` (section du sprint : niveau A, scénarios B, hors périmètre) et le rapport `RESULTATS-<date>-sprint<N>.md`.
7. `README.md` : ce qu'on peut jouer, liens, façon de lancer les tests.
8. Contrôles : liens relatifs de la doc valides, tests `encyclopedia` et `narrator` verts.

### Travail avec le PO
- Répondre en français, simplement ; expliquer chaque commande en une phrase claire.
- Travailler en autonomie, sans demander d'autorisation pour le développement courant.
- Ne pas modifier `.claude/settings.json` sans son accord.

### Code
- GDScript typé, commentaires `##` en français qui expliquent la règle du jeu.
- Données modifiables par le PO dans `resources/*.cfg` (classes, bâtiments, récits).
- Iso : tuiles 128 × 64, `IsoUtils.tile_to_screen` / `screen_to_tile` ; fenêtre 960 × 540.
- Échelle (#124) : une tuile = 3 m, 30 pixels par mètre de haut ; distances et vitesses en mètres (`Echelle`, `Distances`), jamais en pixels dans les réglages.
- Dessins générés par des scripts Python dans `tools/pixel-art/` (lancer avec `python3 -B`, supprimer `__pycache__`). Nouveau style : dessins à leur taille d'affichage, montrés à l'échelle 1 ([direction artistique](12-direction-artistique.md)). Zones de clic : `python3 tools/hit_shapes.py`, recopier les constantes.
- Atelier pixel art : `python3 tools/pixel-editor/build.py`, puis republier l'artefact « Atelier pixel art — AOELike » depuis `tools/pixel-editor/index.html` (jamais d'édition directe de l'artefact).

### Tests
- `tests/run_tests.tscn` lance tous les `tests/test_*.gd` (une partie neuve par fichier). Aides : `check`, `frames`, `wait_until`, `shot`, `nearest_resource`.
- Lancer : `godot --headless res://tests/run_tests.tscn [-- --only=NOM]` ; passe lente avec `--max-fps 20` ; captures avec `xvfb-run … -- --shots=DOSSIER`.
- En parallèle (comme la CI) : `tests/run_parallel.sh [--max-fps 20]` (variables `GODOT`, `JOBS`) : un Godot par fichier, six à la fois, moins de 3 minutes par passe au lieu de 9.
- Les deux passes (normale et lente) doivent être à 100 % avant un commit de ticket.
- **Objet effacé** (25/12) : après `queue_free()`, oublier aussi la variable qui le nomme (`= null`), ou passer par `is_instance_valid`. Sinon, une boucle typée (`for e: Extra in [kevin, guide]`) ne donne qu'un message dans les tests, mais lit de la mémoire libérée dans la version en ligne : le jeu se fige net. C'est arrivé au début de la quête « Trois marées », quand le guide de Kevin montait à bord (`HeronLanding._forget`). `run_parallel.sh` échoue désormais si un journal contient « previously freed ». Pour vérifier comme en ligne : lancer le même test avec le modèle d'export `linux_release.x86_64 --headless --path .`.
- Dans un message de test formaté avec `%`, écrire `%%` pour un pourcentage.
- Vérifier aussi : liens de la doc, présence des nouveaux fichiers dans l'export Web.
