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
| **10 — Construction et artisan** | #53, #90, #70, #54, #55 | 🚧 **en cours** (#53 commencé) |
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

### #53 : déjà fait (commit « en cours » sur la branche)
- `resources/batiments.cfg` (catalogue modifiable par le PO : coût, PV, travail, emprise, couleur) et `scripts/building_catalog.gd`.
- `scripts/costs.gd` : prix en dictionnaire `{"bois": 30}`, mis en mots (« 225 bois et 50 or »).
- `scenes/entities/building.gd` : base commune `Building` (emprise, PV, sélection, zone de clic, états de dégâts, réparation multi-ressources, file de production générique, chantier en 3 étapes, travail par bâtisseur, qualité des fondations, remboursement à l'annulation, bloc de couleur sans dessin).
- `TownCenter` hérite de `Building` (mêmes dessins, constantes conservées pour les tests).
- `classes.cfg` : `cout_production`, `duree_production`, `places` (villageois : 50 bois, 5 s, 1 place) ; lus par `UnitStats.production_*`. La constante `VILLAGER_COST_WOOD` a disparu au profit de `game.villager_cost_wood()`.
- `Human` : états `GOING_TO_BUILD` / `BUILDING`, `go_build`, `stop_build`, signal `build_tick`, `build_work` (expérience future, #64), sortie de l'emprise avant de bâtir. `Unit` : `is_inside`, `exit_point`, refuge = `is_refuge()` (Town Center seulement).
- `game.gd` : liste `_buildings`, sélection d'un bâtiment quelconque, `produce()`, réserves (`stock`, `can_afford`, `pay`, `refund`), menu de construction, fantôme de placement (vert/rouge, clic, clic droit/Échap, boutons tactiles ✓/✕), `place_building`, `_on_build_tick`, fin de chantier, `cancel_site`, clic droit générique (bâtir, réparer, déposer), objets cachés derrière n'importe quel bâtiment (`_cover_y`), F4 frappe le bâtiment sélectionné.
- UI : `scenes/ui/build_menu.gd`, `building_panel.gd`, `placement_ghost.gd`.
- Dessins du chantier : `tools/pixel-art/make_construction_site.py` → `site_foundation.png`, `site_scaffold.png` ; zones de clic ajoutées à `tools/hit_shapes.py`.
- Tests : 365/366 à vitesse normale.

### #53 : reste à faire
- **Textes** (`resources/recits.cfg`) : narrateur `chantier_pose`, `construction_finie`, `chantier_annule`, `batiment_endommage`, `batiment_en_feu`, `batiment_detruit` ; adapter `reparation` (le jeu passe maintenant `{cout}` = « 100 bois » et `{batiment}` : écrire `{cout}` au lieu de `{cout} bois`, c'est le seul test en échec) ; bulles `ordre_construction` et `construction_finie`. Variables : `{batiment}`, `{Batiment}`, `{be}` (accord du bâtiment, « terminé{be} »), `{qualite}`, `{rendu}`, `{part}`, `{travail}`. Ajouter ces événements et variables à `tests/test_narrator.gd`.
- **Encyclopédie** : article `construction.md` (+ sommaire `batiments`), valeurs dans `scripts/encyclopedia.gd` (maîtrise 5 % par point, travail de la maison…).
- **Tests** `tests/test_construction.gd` : placement valide/invalide (ressource, bâtiment, bord), coût retiré, étapes fondations → échafaudage → terminé, PV qui montent, plusieurs bâtisseurs plus rapides, qualité des fondations (villageois ≈ 25 %), annulation (rend la part restante, arrondie au-dessous), clic droit sur un chantier, sortie de l'emprise, lignes du chantier dans `test_click_zones.gd`.
- **Atelier** : ajouter `site_foundation` et `site_scaffold` à `tools/pixel-editor/build.py` (ancre `("scenes/entities/building.gd", "SITE_SCALE", "SITE_OFFSET")`), régénérer `index.html`, republier l'artefact.
- **Docs** : passer en 🟢 les lignes « Construction » de `docs/05-batiments.md`, et mettre à jour `docs/02`, `docs/03`, `docs/09` (aide, toasts, menu).
- Vérifier en capture d'écran (menu, fantôme vert/rouge, chantier, maison en bloc).
- Lancer les deux passes complètes (normale et lente), puis commit `#53 …` final.

### Valeurs proposées dans le sprint 10 (🟡, à valider par le PO)
- Travail de la maison : 60 (un villageois seul en 1 min, l'artisan en 6 s) ; version pierre ×1,5.
- Maîtrise d'un bâtisseur = (construction + intelligence) × 5 % → villageois 25 %, artisan 80 %, soldat 20 %, chevalier 30 % (colle aux repères du PO).
- Version pierre (#70) : total = 1,25 × bois ; bois = arrondi à 5 de total/3 ; pierre = arrondi à 5 (au plus proche, demi vers le haut) du reste. Retrouve tous les chiffres de `docs/05`.
- Échafaudage à partir de 50 % du travail ; un chantier démarre à 1 PV.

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
