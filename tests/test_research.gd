extends "res://tests/base_test.gd"

## La recherche et le développement (#85) : la bibliothèque, ses chercheurs
## (clic droit, places, sortie), le savoir selon l'intelligence, l'arbre des
## techniques (prix, prérequis, « bientôt »), l'abandon, la découverte et ses
## effets, la bibliothèque détruite (la recherche s'arrête sans rien perdre),
## l'expérience des chercheurs, la sauvegarde et le panneau.

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	game._wood = 5000
	game._gold = 5000
	game._stone = 5000
	game._food = 5000
	_check_catalog()
	var lib: Library = await _build_library()
	var team: Array[Human] = await _check_researchers(lib)
	await _check_tree_and_start(lib, team)
	await _check_discovery(lib)
	_check_effects()
	await _check_panel(lib)
	await _check_save(lib)
	await _check_destroyed(lib, team)

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _villager(near: Vector2i) -> Human:
	var t: Vector2i = game._find_free_tile_near(near)
	return game._spawn_villager_at(t.x, t.y)

# --- Le catalogue -------------------------------------------------------------------------
func _check_catalog() -> void:
	check(BuildingCatalog.buildable().has("bibliotheque") and game._build_menu.get_button("bibliotheque") != null
		and game._build_menu.get_button("bibliotheque", "pierre") != null,
		"la bibliothèque est au menu « Construire » dès le départ, en bois et en pierre")
	check(BuildingCatalog.cost("bibliotheque") == {"bois": 200, "or": 100} and BuildingCatalog.max_hp("bibliotheque") == 400,
		"elle coûte 200 bois et 100 or, et a 400 PV (décision du PO)")
	check(Techniques.ids().size() == 10 and Techniques.known.is_empty() and Techniques.current == "",
		"dix techniques au catalogue ; une partie neuve n'en connaît aucune")
	check(Techniques.state_of("outils") == Techniques.OPEN and Techniques.state_of("agriculture") == Techniques.LOCKED
		and Techniques.state_of("forge_metal") == Techniques.LOCKED and Techniques.state_of("astronomie") == Techniques.OPEN
		and Techniques.state_of("monnaie") == Techniques.LOCKED,
		"Outils et Astronomie disponibles ; Agriculture et Forge verrouillées (il faut les Outils), Monnaie aussi (il faut la Forge)")

func _build_library() -> Library:
	var spot: Vector2i = free_site("bibliotheque", game.TC_TILE + Vector2i(0, 9))
	var lib := game.place_building("bibliotheque", spot) as Library
	check(lib != null and lib.the_name() == "la bibliothèque" and lib.capacity() == 4,
		"« la bibliothèque », quatre places de chercheurs")
	lib.add_work(null, lib.work_needed, 0.8)
	game._on_building_completed(lib, null)
	await frames(2)
	check(lib.is_open() and _told("bibliotheque_finie") != null, "terminée, elle ouvre ; le narrateur explique la règle")
	await shot("bibliotheque", lib.position + Vector2(0.0, -100.0), 0.7)
	return lib

# --- Les chercheurs ---------------------------------------------------------------------------
func _check_researchers(lib: Library) -> Array[Human]:
	var near: Vector2i = Vector2i(IsoUtils.screen_to_tile(lib.door()).floor()) + Vector2i(3, 3)
	var team: Array[Human] = []
	for i in 5:
		team.append(_villager(near))
	await frames(2)
	park_others(team)
	game._deselect_all()
	for v: Human in team:
		v.set_selected(true)
	game._handle_right_action(lib.position + Vector2(0.0, -60.0))
	var going: int = 0
	for v: Human in team:
		if v.get_library_target() == lib:
			going += 1
	check(going == 4 and game._toasts.find_toast(game.MSG_LIBRARY_FULL % 4) != null,
		"clic droit avec cinq personnages : quatre y vont, « La bibliothèque est pleine » pour le cinquième")
	var inside: bool = await wait_until(func() -> bool: return lib.researchers.size() == 4, 25.0)
	var first: Human = lib.researchers[0] if not lib.researchers.is_empty() else team[0]
	check(inside and not first.visible and not first.can_be_picked() and not game._selected_units.has(first),
		"ils entrent : invisibles, hors d'atteinte, hors de la sélection")
	check(_told("bibliotheque_entree") != null, "le narrateur l'explique")
	var rate: float = first.research_rate()
	check(is_equal_approx(rate, first.stats.get_stat("intelligence") * first.work_efficiency()) and rate > 3.0,
		"un chercheur apporte son intelligence en savoir par seconde (%.2f)" % rate)
	var sum: float = 0.0
	for h: Human in lib.researchers:
		sum += h.research_rate()
	check(is_equal_approx(game.knowledge_rate(), sum) and is_equal_approx(lib.knowledge_rate(), sum),
		"le savoir du village : la somme de ses chercheurs (%.1f/s)" % sum)
	check(first.current_activity() == Life.RESEARCH and LifeRules.trained_by(Life.RESEARCH) == ["intelligence"],
		"chercher est une activité : elle fait progresser l'intelligence")
	game._deselect_all()
	game._select_building(lib)
	game._layout_left_panels()
	await frames(1)
	check(game._building_panel.get_value_text("chercheurs") == "4 / 4"
		and game._building_panel.get_value_text("recherche") == "aucune"
		and game._building_panel.get_research_button().visible and game._building_panel.get_release_button().visible,
		"sa fiche : « Chercheurs 4 / 4 », « Recherche aucune », les boutons « Recherches… » et « Faire sortir »")
	return lib.researchers.duplicate()

# --- L'arbre des techniques ---------------------------------------------------------------------
func _check_tree_and_start(lib: Library, team: Array[Human]) -> void:
	check(not game.start_research("agriculture") and not game.start_research("forge_metal"),
		"une technique verrouillée ou à venir ne se lance pas")
	var wood: int = game._wood
	var gold: int = game._gold
	check(game.start_research("outils") and Techniques.current == "outils",
		"« Outils » se lance")
	check(game._wood == wood - 100 and game._gold == gold - 50, "son prix est payé tout de suite (100 bois et 50 or)")
	check(_told("recherche_lancee") != null, "le narrateur l'annonce")
	check(not game.start_research("medecine") and game._toasts.find_toast(game.MSG_RESEARCH_BUSY) != null,
		"une seule recherche à la fois")
	var back: Dictionary = game.abandon_research()
	check(back == {"bois": 100, "or": 50} and game._wood == wood and Techniques.current == "",
		"« Abandonner » rend le prix")
	game._wood = 10
	check(not game.start_research("outils") and Techniques.current == "", "pas assez de ressources : refusé")
	game._wood = 5000
	game.start_research("outils")
	var before: float = Techniques.progress
	await wait_until(func() -> bool: return Techniques.progress > before + 20.0, 10.0)
	check(Techniques.progress > before, "la recherche avance avec les chercheurs (%.0f de savoir)" % Techniques.progress)
	game._layout_left_panels()
	check(game._building_panel.get_value_text("recherche").begins_with("Outils ("), "la fiche montre la recherche en cours")

# --- La découverte ---------------------------------------------------------------------------
func _check_discovery(lib: Library) -> void:
	var v: Human = game._villagers[0]
	var plain: int = v.harvest_per_tick()
	Techniques.progress = Techniques.points("outils") - 1.0
	var done: bool = await wait_until(func() -> bool: return Techniques.is_known("outils"), 3.0)
	check(done and Techniques.current == "" and _told("decouverte") != null,
		"assez de savoir : « Outils » est découverte, le narrateur l'annonce")
	check(game._toasts.find_toast("Découverte : Outils") != null, "un toast « Découverte : Outils »")
	check(is_equal_approx(Techniques.factor("recolte"), 1.2) and v.harvest_per_tick() > plain,
		"son effet s'applique : la récolte rapporte 20 %% de plus (%d → %d)" % [plain, v.harvest_per_tick()])
	check(Techniques.state_of("agriculture") == Techniques.OPEN, "l'Agriculture se déverrouille")
	check(int(game.tally.get("techniques", 0)) == 1, "le bilan compte les techniques découvertes")

func _check_effects() -> void:
	var field: int = Farm.field_food()
	var cost: Dictionary = Building.reinforce_cost({"bois": 200, "or": 100})
	var places: int = Shelter.capacity()
	for id: String in ["agriculture", "medecine", "fondations", "digues", "abris"]:
		Techniques.discover(id)
	check(Farm.field_food() == roundi(field * 1.5), "Agriculture : un champ donne 50 %% de plus (%d → %d)" % [field, Farm.field_food()])
	check(is_equal_approx(Techniques.factor("guerison"), 1.5), "Médecine : on guérit 50 % plus vite")
	var cheap: Dictionary = Building.reinforce_cost({"bois": 200, "or": 100})
	check(int(cheap["bois"]) < int(cost["bois"]), "Fondations renforcées : le renfort coûte moins cher (%s → %s)"
		% [Costs.text(cost), Costs.text(cheap)])
	check(is_equal_approx(Techniques.factor("digue"), 0.6), "Digues : 40 % de dégâts en moins pour les digues")
	check(places == 15 and Shelter.capacity() == 25, "Abris : 15 places → %d" % Shelter.capacity())

# --- Le panneau ---------------------------------------------------------------------------------
func _check_panel(lib: Library) -> void:
	game._deselect_all()
	game._select_building(lib)
	game._layout_left_panels()
	await frames(1)
	game._building_panel.get_research_button().pressed.emit()
	await frames(2)
	var panel: ResearchPanel = game.research_panel
	check(panel.visible and panel.get_state_text("outils") == "découverte" and panel.get_state_text("monnaie") == "verrouillée"
		and not panel.get_button("monnaie").visible and panel.get_button("astronomie").visible and panel.get_button("forge_metal").visible,
		"« Recherches… » ouvre l'arbre : Outils découverte, Forge et Astronomie ouvertes, Monnaie verrouillée (pas de bouton)")
	check(panel.get_current_text().begins_with("Aucune recherche"), "aucune recherche en cours, le panneau le dit")
	await shot("panneau", lib.position, 0.7)
	check(not game._pause_banner.escape_free.call(), "panneau ouvert : Échap ne met pas en pause")
	game._input(_escape())
	check(not panel.visible, "Échap ferme le panneau")

func _escape() -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = KEY_ESCAPE
	e.pressed = true
	return e

# --- La sauvegarde ------------------------------------------------------------------------------
func _check_save(lib: Library) -> void:
	game.start_research("monnaie")  # verrouillée : refusée
	Techniques.known.erase("medecine")
	game.start_research("medecine")
	Techniques.progress = 100.0
	var saved: Dictionary = SaveGame.capture(game)
	var tagged: int = 0
	for e: Dictionary in saved.get("humains", []):
		if e.has("bibliotheque"):
			tagged += 1
	var r: Dictionary = saved.get("recherche", {})
	check(tagged == 4 and str(r.get("en_cours", "")) == "medecine" and (r.get("connues", []) as Array).has("outils"),
		"la sauvegarde garde les chercheurs, la recherche en cours et les techniques connues")
	Techniques.reset()
	Techniques.load_dict(r)
	check(Techniques.current == "medecine" and is_equal_approx(Techniques.progress, 100.0) and Techniques.is_known("abris"),
		"et les retrouve au chargement")

# --- La bibliothèque détruite ----------------------------------------------------------------------
func _check_destroyed(lib: Library, team: Array[Human]) -> void:
	var v: Human = lib.researchers[0]
	var practice: float = float(v.life.practice.get(Life.RESEARCH, 0.0))
	check(practice > 0.0, "les chercheurs accumulent la pratique de la recherche (%.1f s)" % practice)
	var part: float = Techniques.progress
	lib.take_damage(lib.health.max_hp * 10.0, null)
	await frames(3)
	check(lib.researchers.is_empty() and v.visible and not v.is_in_library(),
		"détruite : ses chercheurs sortent")
	check(Techniques.current == "medecine" and Techniques.progress >= part and _told("recherche_arretee") != null,
		"la recherche s'arrête sans rien perdre ; le narrateur le dit")
	var kept: float = Techniques.progress
	await frames(20)
	check(is_equal_approx(Techniques.progress, kept), "sans bibliothèque, elle n'avance plus")
	check(Techniques.is_known("outils"), "les techniques découvertes restent")
	var spot: Vector2i = free_site("bibliotheque", game.TC_TILE + Vector2i(9, 0))
	var again := game.place_building("bibliotheque", spot) as Library
	again.add_work(null, again.work_needed, 0.8)
	game._on_building_completed(again, null)
	await frames(2)
	check(_told("recherche_reprise") != null, "une bibliothèque rebâtie : « La recherche reprend »")
