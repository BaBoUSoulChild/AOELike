extends "res://tests/base_test.gd"

## Retraite et renouvellement (#89) : trop vieux, un personnage ne produit
## plus qu'un quart ; à la retraite, il quitte la carte par le bord, libère
## sa place, et une jeune recrue de sa classe entre en production. Le Town
## Center renouvelle tous les anciens, dans la limite des ressources.

const MONTH: float = GameClock.LIFE_PERIOD_SECONDS

func run() -> void:
	game._wood = 1000
	_check_too_old()
	await _check_retire()
	await _check_renew_all()
	await _check_auto()
	_check_texts()

func _new_human(class_id: String = "villageois") -> Human:
	var t: Vector2i = game._find_free_tile_near(game.TC_TILE + Vector2i(0, 4))
	return game._spawn_villager_at(t.x, t.y, class_id)

func _make_old(v: Human) -> void:
	v.life.lifespan = 10.0
	v.life.age = 8.5

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

# --- Trop vieux ----------------------------------------------------------------
func _check_too_old() -> void:
	var v: Human = game._villagers[0]
	var young_work: float = v.work_efficiency()
	_make_old(v)
	check(v.is_too_old() and is_equal_approx(v.work_efficiency(), young_work * 0.25),
		"dans ses 2 derniers mois, il ne produit plus qu'un quart de son rendement")
	check(SelectionPanel.age_text(v.life, false).contains("trop vieux")
		and SelectionPanel.age_text(v.life, true).contains("trop vieille"), "sa fiche dit « trop vieux » (« trop vieille »)")
	check(game.elders().has(v), "le village le compte parmi ses anciens")
	v.life.age = 1.0
	check(not v.is_too_old() and is_equal_approx(v.work_efficiency(), young_work), "jeune, il travaille normalement")

# --- Mise à la retraite d'un personnage ------------------------------------------
func _check_retire() -> void:
	var v: Human = _new_human()
	await frames(2)
	_make_old(v)
	v.life.practice[Life.HARVEST] = 500.0
	var name: String = v.get_display_name()
	game._deselect_all()
	v.set_selected(true)
	game._layout_left_panels()
	check(game._selection_panel._retire.visible, "sa fiche a un bouton « Mettre à la retraite »")
	var pop: int = game.population_used()
	var queue: int = game._town_center.get_queue_size()
	var food: int = game._food
	# la recrue peut sortir avant qu'il ait atteint le bord (grande carte, #125)
	var before: Array[Human] = game._villagers.duplicate()
	game.retire_selection()
	check(v.retired and not game._villagers.has(v) and game._selected_units.is_empty(),
		"à la retraite, il quitte la population et la sélection")
	check(game.population_used() == pop - 1, "sa place se libère aussitôt (%d → %d)" % [pop, game.population_used()])
	check(game._town_center.get_queue_size() == queue + 1 and game._town_center.get_queue()[-1] == "villageois"
		and game._food == food - int(game.villager_cost()["nourriture"]), "un jeune villageois entre en production à la Maison commune, au prix normal")
	check(game._toasts.find_toast("%s prend sa retraite" % name) != null, "un toast l'annonce")
	var told: Narrator.Entry = _told("retraite")
	check(told != null and told.text.contains(name), "le narrateur salue son départ : « %s »" % (told.text if told != null else ""))
	game._narrator_box.close()
	check(not v.is_targetable(), "en partant, il n'est plus une cible")
	var exit: Vector2 = game.nearest_exit(v.position)
	var t: Vector2 = IsoUtils.screen_to_tile(exit)
	check(t.x <= 0.01 or t.y <= 0.01 or t.x >= game.MAP_W - 1.01 or t.y >= game.MAP_H - 1.01,
		"il part vers le bord de la carte le plus proche")
	# la recrue sort : jeune, sans expérience. Elle peut sortir pendant que
	# l'ancien marche vers le bord, et se mettre aussitôt au travail : on note
	# son âge et son expérience dès qu'elle paraît (passe lente de la CI).
	var newcomer: Callable = func() -> Human:
		for h: Human in game._villagers:
			if not before.has(h):
				return h
		return null
	var seen: Dictionary = {}
	var watch: Callable = func() -> void:
		var h: Human = newcomer.call()
		if h != null and seen.is_empty():
			seen["recruit"] = h
			seen["fresh"] = h.life.age < 0.1 and h.life.practice.is_empty() and h.get_display_name() != ""
	var id: int = v.get_instance_id()
	var gone: bool = await wait_until(func() -> bool:
		watch.call()
		return not is_instance_id_valid(id), 60.0)
	check(gone, "arrivé au bord, il quitte la carte")
	var out: bool = await wait_until(func() -> bool:
		watch.call()
		return not seen.is_empty(), 30.0)
	check(out and bool(seen.get("fresh", false)), "la recrue arrive : jeune, sans expérience, avec son prénom")

# --- Renouveler les anciens ---------------------------------------------------------
func _check_renew_all() -> void:
	var olds: Array[Human] = []
	for i in 3:
		var h: Human = _new_human()
		olds.append(h)
	await frames(2)
	for h: Human in olds:
		_make_old(h)
	game._select_building(game._town_center)
	game._deselect_all()
	game._select_building(game._town_center)
	game._layout_left_panels()
	check(game._building_panel._renew.visible and game._building_panel._renew.text == "Renouveler les anciens (%d)" % game.elders().size(),
		"à la Maison commune : « Renouveler les anciens (%d) »" % game.elders().size())
	# de quoi payer deux remplaçants seulement
	game._food = int(game.villager_cost()["nourriture"]) * 2 + 5
	var result: Array[int] = game.renew_elders()
	check(result[0] == 3 and olds.all(func(h: Human) -> bool: return h.retired), "les 3 anciens partent à la retraite")
	check(result[1] == 2, "2 remplaçants entrent en production : les ressources ne suffisent pas pour le troisième")
	check(game._toasts.find_toast("Renouvellement : 3 retraites, 2 remplaçants en production") != null, "un toast fait le bilan")
	check(game.elders().is_empty(), "il n'y a plus d'anciens")
	game._select_building(null)
	game._wood = 1000

# --- Renouvellement automatique ---------------------------------------------------
func _check_auto() -> void:
	game._select_building(game._town_center)
	game._layout_left_panels()
	game._building_panel._auto.button_pressed = true
	check(game.auto_renew, "la case « Renouvellement automatique » s'active")
	var h: Human = _new_human()
	await frames(2)
	h.life.lifespan = 3.0
	h.life.advance(MONTH * 1.2)
	await frames(1)
	check(h.retired, "avec elle, un personnage qui devient trop vieux part aussitôt à la retraite")
	game._building_panel._auto.button_pressed = false
	check(not game.auto_renew, "décochée, c'est fini")
	game._select_building(null)

# --- Les textes -------------------------------------------------------------------
func _check_texts() -> void:
	check(Encyclopedia.has_article("retraite") and Encyclopedia.unknown_values("retraite").is_empty(),
		"l'article « Retraite et renouvellement » est au sommaire, ses chiffres viennent des réglages")
	check(Recits.has_section("bulles.retraite") and Recits.has_section("narrateur.renouvellement"),
		"il dit au revoir (bulle), et le narrateur raconte le renouvellement")
