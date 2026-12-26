# Journal du 20 au 22 décembre : tornade, météorites, eau, tsunami, recherche

Ce journal raconte ce qui a été livré à l'époque : un chiffre ou un nom de fichier peut avoir changé depuis. L'état du jour est dans la [passation](../HANDOFF.md) et dans les [pages du jeu](../README.md). Retour au [journal](README.md).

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
