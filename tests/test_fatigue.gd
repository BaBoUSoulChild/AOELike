extends "res://tests/base_test.gd"

## La fatigue (#65) : elle monte selon l'activité, moins vite avec une bonne
## endurance ; ses malus au-dessus de 50 et de 80 ; épuisé, on se repose
## de soi-même (maison libre toute proche, sinon sur place) puis on reprend
## sa tâche ; un ordre interrompt le repos ; le repos selon le lieu et la
## nuit ; les animaux s'endorment et un coup les réveille.

func wants_gauges() -> bool:
	return true

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	cam.position = tc.position
	game._wood = 5000
	_check_rates()
	await _check_effects()
	await _check_exhaustion_and_resume()
	await _check_order_interrupts()
	_check_rest_places()
	await _check_house()
	await _check_animal()

func _new_human(class_id: String = "villageois", near: Vector2i = Vector2i(0, 4)) -> Human:
	var t: Vector2i = game._find_free_tile_near(game.TC_TILE + near)
	return game._spawn_villager_at(t.x, t.y, class_id)

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

# --- La fatigue selon l'activité et l'endurance ------------------------------------------------
func _check_rates() -> void:
	var v := Life.new(UnitStats.roll("villageois"))
	v.stats.values["endurance"] = 5.0
	# santé neutre (#68) : ni bonus de récupération, ni malus
	v.fitness = 50.0
	var table: Dictionary = {"marche": 1.0, "recolte": 3.0, "construction": 6.0, "fuite": 8.0, "combat": 10.0, "entrainement": 12.0}
	var ok: bool = true
	for activity: String in table:
		ok = ok and is_equal_approx(v.fatigue_rate(activity), table[activity])
	check(ok, "endurance 5 (villageois) : le tableau du PO, marche +1 … entraînement +12 par minute")
	check(is_equal_approx(v.fatigue_rate("repos"), -20.0), "le repos fait descendre de 20 par minute")
	v.tick(600.0, Life.HARVEST)
	check(is_equal_approx(v.fatigue, 30.0), "10 minutes de récolte : 30 %% de fatigue (%.1f)" % v.fatigue)
	v.tick(60.0, Life.REST)
	check(is_equal_approx(v.fatigue, 10.0), "une minute de repos : 10 %")
	var s := Life.new(UnitStats.roll("soldat"))
	s.stats.values["endurance"] = 8.0
	s.tick(600.0, Life.HARVEST)
	check(is_equal_approx(s.fatigue, 18.75), "endurance 8 (soldat) : 1,6 fois moins vite (19 % au lieu de 30)")
	var night := Life.new(UnitStats.roll("villageois"))
	night.stats.values["endurance"] = 5.0
	Conditions.fatigue = 1.5
	night.tick(60.0, Life.BUILD)
	Conditions.fatigue = 1.0
	check(is_equal_approx(night.fatigue, 9.0), "la nuit, dans le froid, l'effort fatigue 1,5 fois plus (+9 au lieu de +6)")

# --- Les malus -----------------------------------------------------------------------------
func _check_effects() -> void:
	var v: Human = _new_human()
	await frames(2)
	v.life.fitness = 50.0
	var speed0: float = v.move_speed * v.efficiency()
	var harvest0: int = v.harvest_per_tick()
	var build0: float = v.build_rate()
	var attack0: float = v.get_attack()
	v.life.fatigue = 60.0
	check(is_equal_approx(v.efficiency(), 0.9) and is_equal_approx(v.build_rate(), build0 * 0.9)
		and is_equal_approx(v.get_attack(), attack0 * 0.9),
		"au-dessus de 50 %% : −10 %% de rendement (construction %.2f → %.2f) et d'attaque" % [build0, v.build_rate()])
	check(v.harvest_per_tick() == roundi(harvest0 * 0.9), "et de récolte (%d → %d par coup)" % [harvest0, v.harvest_per_tick()])
	v.life.fatigue = 85.0
	check(is_equal_approx(v.efficiency(), 0.7) and is_equal_approx(v.move_speed * v.efficiency(), speed0 * 0.7),
		"au-dessus de 80 % : −30 %, vitesse comprise")
	v.set_selected(true)
	await frames(1)
	check(v._fatigue_bar.visible and absf(v._fatigue_bar.ratio - 0.85) < 0.01,
		"sélectionné : une petite barre bleue sous sa barre de vie")
	game._layout_left_panels()
	check(game._selection_panel.get_value_text("fatigue") == "85 %", "sa fiche : « Fatigue %s »" % game._selection_panel.get_value_text("fatigue"))
	game._deselect_all()
	v.life.fatigue = 0.0

# --- Épuisé : repos, puis reprise ----------------------------------------------------------
func _check_exhaustion_and_resume() -> void:
	var v: Human = _new_human("villageois", Vector2i(-6, 2))
	await frames(2)
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, v.position)
	v.go_collect(tree, tc.get_deposit_position())
	await wait_until(func() -> bool: return v._state == Unit.State.COLLECTING, 40.0)
	v.life.fatigue = 100.0
	await frames(3)
	check(v.is_resting() and v._zzz.visible, "à 100 % : il s'arrête et se repose, des « z » au-dessus de lui")
	check(_told("epuise") != null, "le narrateur explique la fatigue")
	game._deselect_all()
	v.set_selected(true)
	game._layout_left_panels()
	check(game._selection_panel.get_value_text("fatigue").contains("au repos"),
		"sa fiche : « %s »" % game._selection_panel.get_value_text("fatigue"))
	game._deselect_all()
	v.life.fatigue = 60.0
	await frames(3)
	check(v.is_resting(), "à 60 %, il se repose encore")
	v.life.fatigue = 50.0
	await frames(3)
	check(not v.is_resting() and (v._state == Unit.State.COLLECTING or v._state == Unit.State.GOING_TO_RES)
		and v._target_resource == tree, "reposé à 50 %, il reprend sa récolte tout seul")
	v.stop()

# --- Un ordre interrompt le repos --------------------------------------------------------------
func _check_order_interrupts() -> void:
	var v: Human = _new_human("villageois", Vector2i(-6, 3))
	await frames(2)
	v.life.fitness = 50.0
	v.life.fatigue = 100.0
	await frames(2)
	check(v.is_resting(), "épuisé, il se repose")
	v.order_move(v.position + Vector2(100, 40))
	await frames(2)
	check(not v.is_resting() and v._moving and v.life.fatigue > 90.0,
		"un ordre le remet aussitôt en marche, encore fatigué (%.0f %%)" % v.life.fatigue)
	check(is_equal_approx(v.efficiency(), 0.7), "avec ses malus (−30 %)")
	v.stop()
	v.life.fatigue = 0.0

# --- Le repos selon le lieu ------------------------------------------------------------------
func _check_rest_places() -> void:
	var near: Human = game._villagers[0]
	near.position = tc.position + Vector2(0, 90)
	var far: Human = game._villagers[1]
	far.position = tc.position + Vector2(800, 400)
	check(is_equal_approx(near.rest_factor(), 1.0), "près de la Maison commune : repos normal (×1)")
	check(is_equal_approx(far.rest_factor(), 0.5), "loin : repos réduit (×0,5)")
	Conditions.darkness = 1.0
	check(is_equal_approx(near.rest_factor(), 1.5) and is_equal_approx(far.rest_factor(), 0.75), "la nuit : ×1,5 en plus")
	Conditions.darkness = 0.0

# --- La maison ----------------------------------------------------------------------------
func _house_tile() -> Vector2i:
	for r: int in range(3, 10):
		for dx: int in range(-r, r + 1):
			var t: Vector2i = game.TC_TILE + Vector2i(dx, -r)
			if game.can_place("maison", t):
				return t
	return Vector2i(-1, -1)

func _check_house() -> void:
	var site: Building = game.place_building("maison", _house_tile())
	game._on_build_tick(game._villagers[0], site, site.work_needed)
	await frames(2)
	var house := site as House
	var workers: Array[Human] = []
	for i in 6:
		var t: Vector2i = game._find_free_tile_near(IsoUtils.round_tile(IsoUtils.screen_to_tile(house.position)) + Vector2i(2, 1))
		var v: Human = game._spawn_villager_at(t.x, t.y)
		workers.append(v)
	await frames(2)
	for v: Human in workers:
		v.life.fatigue = 100.0
	await frames(2)
	var heading: int = 0
	for v: Human in workers:
		if v.get_rest_house() == house:
			heading += 1
	check(heading == 5 and workers[5].is_resting() and workers[5].get_rest_house() == null,
		"épuisés près d'une maison : 5 la rejoignent (ses 5 places), le sixième s'assoit sur place")
	var w: Human = workers[0]
	await wait_until(func() -> bool: return w.is_resting_inside(), 20.0)
	check(w.is_resting_inside() and not w.visible and not w.is_targetable(), "entré, il se repose dans la maison, hors d'atteinte")
	check(is_equal_approx(w.rest_factor(), 2.0), "le repos y est parfait : ×2")
	w.life.fatigue = 50.0
	await frames(3)
	check(not w.is_resting() and w.visible and not w.is_resting_inside(), "reposé, il ressort")
	for v: Human in workers:
		v.stop()

# --- Les animaux ---------------------------------------------------------------------------
func _check_animal() -> void:
	var boar: Boar = game.spawn_test_boar()
	await frames(2)
	boar.life.fitness = 50.0
	boar.life.fatigue = 100.0
	await frames(2)
	check(boar.is_resting() and boar._zzz.visible, "un sanglier épuisé s'allonge et s'endort")
	check(_told("animal_endormi") != null, "le narrateur signale que c'est le moment de l'attaquer")
	var v: Human = game._villagers[0]
	check(not boar.attack(v, false), "endormi, il ne répond pas à l'appel de sa meute")
	boar.take_damage(1.0, v)
	await frames(1)
	check(not boar.is_resting() and boar.life.fatigue > 90.0 and is_equal_approx(boar.efficiency(), 0.7),
		"un coup le réveille, mais il reste épuisé (−30 %)")
