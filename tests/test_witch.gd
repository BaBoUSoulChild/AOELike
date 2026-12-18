extends "res://tests/base_test.gd"

## La sorcière (#78) : la hutte (75 bois, 150 PV) où l'on produit une
## sorcière (50 or, une par hutte) ; elle annonce chaque vraie apocalypse une
## journée à l'avance, sans en rater une, dès son arrivée ; 4 alertes sur 10
## sont fausses au début, moins avec l'intelligence et l'expérience ; morte,
## plus de prévision.

var ap: Apocalypses = null

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	_check_sheets()
	var hut: WitchHut = await _build_hut()
	ap = game.build_apocalypses("normale")
	ap.tick()
	var e: Apocalypses.Event = ap.next_real()
	ap.elapsed = e.at - 300.0
	ap.tick()
	check(not e.forecast_told and game.seer_info().is_empty(), "sans sorcière, aucune prévision")
	var witch: Witch = await _produce(hut)
	await _check_arrival_forecast(witch, e)
	_check_rates(witch)
	_check_recall()
	await _check_death(witch)

func _toast_starts(prefix: String) -> bool:
	for t: Variant in game._toasts._toasts:
		if str(t.text).begins_with(prefix):
			return true
	return false

func _check_sheets() -> void:
	check(BuildingCatalog.buildable().has("hutte_sorciere") and BuildingCatalog.cost("hutte_sorciere") == {"bois": 75}
		and BuildingCatalog.max_hp("hutte_sorciere") == 150, "la hutte est au menu dès le départ : 75 bois, 150 PV")
	check(BuildingCatalog.products("hutte_sorciere") == ["sorciere"], "on y produit la sorcière")
	check(UnitStats.production_cost("sorciere") == {"or": 50} and UnitStats.production_places("sorciere") == 1,
		"la sorcière coûte 50 or et une place")
	var smart: float = float(UnitStats.class_sheet("sorciere").get("intelligence", 0))
	var others: bool = true
	for id: String in ["villageois", "artisan", "soldat", "chevalier"]:
		others = others and float(UnitStats.class_sheet(id).get("intelligence", 0)) < smart
	check(others, "elle part avec la plus grande intelligence (%d)" % smart)

func _build_hut() -> WitchHut:
	var spot: Vector2i = free_site("hutte_sorciere", game.TC_TILE + Vector2i(0, 9))
	var hut := game.place_building("hutte_sorciere", spot) as WitchHut
	check(hut != null and hut.the_name() == "la hutte de la sorcière", "« la hutte de la sorcière »")
	hut.add_work(null, hut.work_needed, 0.8)
	await frames(2)
	check(hut.built and game.witch_huts() == 1, "terminée")
	await shot("hutte", hut.position + Vector2(0.0, -60.0), 0.9)
	return hut

func _produce(hut: WitchHut) -> Witch:
	game._select_building(hut)
	await frames(1)
	var button: Button = game.get_product_button("sorciere")
	check(button != null and button.visible and button.text == "Produire sorcière (50 or)",
		"la hutte sélectionnée propose « %s »" % (button.text if button != null else ""))
	game._add_stock("or", 200)
	var gold: int = game.stock("or")
	button.pressed.emit()
	check(game.stock("or") == gold - 50 and hut.get_queue() == ["sorciere"], "payée, elle entre dans la file")
	button.pressed.emit()
	check(hut.get_queue().size() == 1 and game._toasts.find_toast(game.MSG_ONE_WITCH) != null,
		"une seule sorcière par hutte")
	await wait_until(func() -> bool: return not game.witches().is_empty(), 20.0)
	check(game.witches().size() == 1, "la sorcière arrive")
	var w: Witch = game.witches()[0]
	check(w.is_female() and w.get_class_label() == "Sorcière", "une femme : « Sorcière »")
	check(game._toasts.find_toast("Nouvelle sorcière : " + w.get_display_name()) != null, "un toast l'annonce")
	check(not game.produce("sorciere", hut), "la hutte a sa sorcière : pas de seconde")
	await shot("sorciere", w.position + Vector2(0.0, -30.0), 2.0)
	return w

func _check_arrival_forecast(w: Witch, e: Apocalypses.Event) -> void:
	await frames(2)
	check(e.forecast_told and e.seer == "La sorcière " + w.get_display_name(), "dès son arrivée, elle annonce le séisme qui vient")
	check(_toast_starts("La sorcière %s pressent un séisme" % w.get_display_name()), "un toast le dit")
	ap.events.clear()
	ap.next_at = -1.0

func _check_rates(w: Witch) -> void:
	var info: Dictionary = game.seer_info()
	check(is_equal_approx(float(info.get("avance", 0.0)), 600.0), "une journée de jeu d'avance (600 s)")
	check(is_equal_approx(w.false_rate(), 0.4), "au début, 4 alertes sur 10 sont fausses")
	var int0: float = w.stats.get_stat("intelligence")
	w.stats.values["intelligence"] = int0 + 5.0
	check(is_equal_approx(w.false_rate(), 0.25), "5 points d'intelligence gagnés : 25 %% (%.2f)" % w.false_rate())
	w.life.age = 5.0
	check(is_equal_approx(w.false_rate(), 0.2), "et 5 mois au village : 20 %% (%.2f)" % w.false_rate())
	w.life.age = 50.0
	check(is_equal_approx(w.false_rate(), 0.15), "jamais sous 15 %")
	w.stats.values["intelligence"] = int0
	w.life.age = 0.0

## Avec la vraie sorcière : aucune vraie apocalypse sans alerte, chacune
## annoncée 600 s avant, et le bon taux de fausses alertes.
func _check_recall() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 78
	var sim := Apocalypses.new()
	sim.setup(game, "frequente", rng)
	sim.seer = game.seer_info
	var n: Dictionary = {"vraies": 0, "fausses": 0, "ratees": 0, "tardives": 0}
	sim.forecast.connect(func(x: Apocalypses.Event) -> void:
		n["vraies" if x.real else "fausses"] += 1)
	sim.struck.connect(func(x: Apocalypses.Event) -> void:
		if not x.forecast_told:
			n["ratees"] += 1
		elif x.at - x.told_at < 595.0:
			n["tardives"] += 1)
	while sim.count < 200:
		sim.elapsed += 5.0
		sim.tick()
	check(n["ratees"] == 0 and n["vraies"] == 200, "200 séismes, tous annoncés (%d)" % n["vraies"])
	check(n["tardives"] == 0, "tous une journée à l'avance")
	var rate: float = float(n["fausses"]) / float(n["fausses"] + n["vraies"])
	check(absf(rate - 0.4) < 0.07, "4 alertes sur 10 sont fausses (%.2f)" % rate)
	sim.free()

func _check_death(w: Witch) -> void:
	w.health.take_damage(10000.0)
	await frames(2)
	check(game.seer_info().is_empty(), "morte, plus de prévision")
