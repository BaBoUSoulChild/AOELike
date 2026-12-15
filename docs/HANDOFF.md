# Passation du projet AOELike

Document de reprise pour la suite du développement (nouveau système de projet Claude Code). Il résume l'état des sprints, les décisions du PO, le travail en cours et les conventions. La référence détaillée du jeu reste le dossier `docs/` (voir [README](README.md)) ; la feuille de route est le ticket #50.

État au 15 décembre 2026.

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
| **10 — Construction et artisan** | #53, #90, #70, #54, #55 | ✅ terminé, PR du sprint ouverte |
| 11 — Armée | #46, #47 | à faire |
| 12 — Monde vivant | #51, #57, #58, #72, #97 | à faire |
| 13 — La vie des personnages | #64, #65, #66, #67, #68, #69, #71, #88, #89 | à faire |
| 14 — Apocalypses | #60, #74, #75, #76, #77, #78 | à faire |
| 15 — L'ennemi | #56, #79, #80 | à faire |
| 16 — Recherche et développement | #85, #86 | à faire |
| Backlog | #48, #49, #59, #73, #81, #87, #91, #93, #94 | — |

La PR #98 (doublon d'un correctif déjà dans `main`) a été fermée à la demande du PO.

## 3. Sprint 10 : où on en est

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

### #54 : terminé (commit `#54 Artisan : réparer et construire`)
- `Artisan extends Villager` (`scenes/entities/artisan.gd`) : il se commande comme un villageois (tout le jeu manipule des `Villager`), seuls ses valeurs (`classes.cfg`) et ses dessins changent. `game._spawn_villager_at(x, y, "artisan")`.
- Production : `classes.cfg` (50 bois et 25 or, 8 s, 1 place), bouton `_produce_artisan_button` sous celui du villageois (même file du Town Center), toast « Nouvel artisan » / « Nouvelle artisane », narrateur `artisan_produit`, bulle `arrivee_artisan`, toast de mort selon la classe.
- Réparation 5 PV/s et construction ×10 viennent de sa force de construction ; `BuildingCatalog.class_mastery()` (80 %). Le texte `reparation` s'accorde (`{pv_mot}`).
- Dessins : `tools/pixel-art/make_artisan.py` (recoloration des dessins du villageois : chemise bleue, tablier de cuir, fer sombre), ajoutés à l'atelier. 🟡 L'outil garde la forme de la hache.
- Article `artisan.md`, docs 02/03/05/09 et README. Tests : `tests/test_artisan.gd` (18 vérifications).

### #55 : terminé (commit `#55 Usure et entretien des bâtiments`)
- `Building` : jauge `upkeep` (0 à 1), `wear(delta)` appelé à chaque image, `wear_per_second()` (composition du prix hors or × facteur des fondations ×1 à ×3), `destruction_factor()` appliqué dans `take_damage` (pas aux chantiers), seuils négligé 50 % (teinte), menace 25 % (−0,1 % PV/s), effondrement annoncé à 0 % puis 5 s plus tard (`collapse()`), dégâts 20 à 40 à moins d'une tuile, file remboursée. Signaux `neglected`, `crumbling`, `collapse_warning`, `collapsed`. Constantes en tête du fichier ; `MONTH_SECONDS` = 1800 en attendant l'horloge (#57), `WEATHER_WEAR_FACTOR` = 1 en attendant la météo (#58).
- Entretien : états `GOING_TO_MAINTAIN` / `MAINTAINING` de `Human`, `go_maintain`, signal `upkeep_tick` ; 0,1 % par seconde et par point de construction ; payé d'avance (20 % des matériaux pour 0 à 100 %) dans `game._on_upkeep_tick`. Clic droit : chantier, reprise (artisans), réparation, dépôt (porteurs au Town Center), puis entretien.
- Reprise des fondations : bouton de la fiche (`BuildingPanel.refound_requested`) sous 70 % de fondations, un quart du prix ; `Building.accepts_work()` ne l'ouvre qu'aux artisans ; travail = moitié du chantier ; `game.start_refound()` envoie l'artisan libre le plus proche.
- Textes : narrateur `batiment_neglige`, `menace_effondrement`, `effondrement`, `entretien`, `entretien_sans_materiaux`, `reprise_fondations` ; bulles `ordre_entretien`, `entretien_fini`. Article `usure.md`. Docs 02/03/05/09 en 🟢.
- Tests : `tests/test_upkeep.gd` (44 vérifications).
- 🟡 Pas encore de dessins « négligé » (mousse, planches) : une teinte terne en attendant l'atelier.

### Valeurs proposées dans le sprint 10 (🟡, à valider par le PO)
- Travail de la maison : 60 (un villageois seul en 1 min, l'artisan en 6 s) ; version pierre ×1,5.
- Maîtrise d'un bâtisseur = (construction + intelligence) × 5 % → villageois 25 %, artisan 80 %, soldat 20 %, chevalier 30 % (colle aux repères du PO).
- Version pierre (#70) : total = 1,25 × bois ; bois = arrondi à 5 de total/3 ; pierre = arrondi à 5 (au plus proche, demi vers le haut) du reste. Retrouve tous les chiffres de `docs/05`.
- Échafaudage à partir de 50 % du travail ; un chantier démarre à 1 PV.
- Artisan (#54) : maîtrise 80 %, dessins recolorés du villageois.
- Usure (#55) : entretien 0,1 %/s par point de construction ; perte de PV sous 25 % : 0,1 % des PV max par seconde ; effondrement 5 s après l'alerte ; reprise proposée sous 70 % de fondations, pour la moitié du travail du chantier.

## 4. Décisions du PO à retenir
Toutes les décisions sont dans `docs/` (statut 🔵) et dans le ticket #50. Les plus structurantes :
- Tous les humains savent tout faire ; les classes ne diffèrent que par leurs valeurs (`resources/classes.cfg`, ±10 % par individu).
- Un objet sans dessin s'affiche comme un rectangle (ou bloc) de la bonne couleur : le jeu n'attend pas les dessins.
- Toasts de 30 s ; instructions de souris séparées en bas d'écran.
- Chaque ticket de jeu apporte : textes du narrateur, répliques, article d'encyclopédie, docs passées en 🟢 (règle de fin de ticket).
- Réparation payante (moitié des matériaux, hors or), villageois très lent (0,5 PV/s), artisan 5 PV/s.
- Annuler un chantier rend la part restante ; les bâtisseurs gardent l'expérience.
- Le Town Center reste le seul dépôt ; maison +5 places, plafond 50.
- Usure selon le calendrier : bois −30 %/mois, pierre −12 %/mois.

### Questions ouvertes posées au PO (sans réponse à ce jour)
1. Les nouveaux dessins (arbre, Town Center abîmé, chantier) sont des brouillons à retoucher dans l'atelier.
2. Coût de réparation (≈ 1 bois pour 6 PV) et vitesse (0,5 PV/s) : à valider.
3. Un ordre de déplacement doit-il passer avant la riposte d'un courageux (comme dans AoE2) ? Aujourd'hui il riposte.
4. Prénoms dans les toasts ; formes féminines Artisane / Soldate / Chevalière.
5. Questions restantes de `docs/11-points-a-clarifier.md`.

## 5. Conventions du projet

### Git et GitHub
- Branche de travail : `claude/edge-empire-godot-design-RcH7R`. Ne pousser nulle part ailleurs sans accord.
- **Un commit par ticket**, message en français commençant par le numéro (`#53 Construction de bâtiments`).
- Fin de sprint : Claude ouvre **la PR du sprint** vers `main` ; **le PO fusionne** (déploiement), puis Claude repart de `main` pour le sprint suivant (la branche est remise sur `origin/main`).
- Pas de PR, de fusion ni d'approbation sans demande du PO. Commentaires GitHub rares.
- Pas d'identifiant de modèle dans les commits, PR ou fichiers.
- Accès GitHub : `gh api` REST seulement (pas de GraphQL ni `gh pr`/`gh issue`).

### Travail avec le PO
- Répondre en français, simplement ; expliquer chaque commande en une phrase claire.
- Travailler en autonomie, sans demander d'autorisation pour le développement courant.
- Ne pas modifier `.claude/settings.json` sans son accord.

### Code
- GDScript typé, commentaires `##` en français qui expliquent la règle du jeu.
- Données modifiables par le PO dans `resources/*.cfg` (classes, bâtiments, récits).
- Iso : tuiles 128 × 64, `IsoUtils.tile_to_screen` / `screen_to_tile` ; fenêtre 960 × 540.
- Dessins générés par des scripts Python dans `tools/pixel-art/` (lancer avec `python3 -B`, supprimer `__pycache__`). Zones de clic : `python3 tools/hit_shapes.py`, recopier les constantes.
- Atelier pixel art : `python3 tools/pixel-editor/build.py`, puis republier l'artefact « Atelier pixel art — AOELike » depuis `tools/pixel-editor/index.html` (jamais d'édition directe de l'artefact).

### Tests
- `tests/run_tests.tscn` lance tous les `tests/test_*.gd` (une partie neuve par fichier). Aides : `check`, `frames`, `wait_until`, `shot`, `nearest_resource`.
- Lancer : `godot --headless res://tests/run_tests.tscn [-- --only=NOM]` ; passe lente avec `--max-fps 20` ; captures avec `xvfb-run … -- --shots=DOSSIER`.
- Les deux passes (normale et lente) doivent être à 100 % avant un commit de ticket.
- Dans un message de test formaté avec `%`, écrire `%%` pour un pourcentage.
- Vérifier aussi : liens de la doc, présence des nouveaux fichiers dans l'export Web.
