extends "res://tests/base_test.gd"

## La guérison (#119) : un PV toutes les 10 secondes hors combat, deux fois
## plus vite au repos ou près de la Maison commune, deux fois moins en
## souffrance, rien sous 50 % de santé ; pas de guérison au combat. L'hôpital :
## les blessés y entrent au clic droit, guérissent cinq fois plus vite,
## ressortent guéris ; quatre places ; « Faire sortir les patients ».

func wants_gauges() -> bool:
	return true

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	await _check_rates()
	await _check_combat()
	await _check_healed_story()
	var hospital: Hospital = await _build_hospital()
	await _check_admission(hospital)
	await _check_capacity(hospital)
	await _check_discharge(hospital)

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

## Écarte un personnage dont le test n'a plus besoin.
func _away(v: Human) -> void:
	var spot: Vector2 = game._tile_to_screen(game.MAP_W - 2, 1)
	v.position = spot
	v.move_to(spot)

func _villager(near: Vector2i) -> Human:
	var t: Vector2i = game._find_free_tile_near(near)
	var v: Human = game._spawn_villager_at(t.x, t.y)
	v.life.fitness = 60.0
	v.calm_time = 99.0
	return v

# --- Les vitesses ------------------------------------------------------------------------
func _check_rates() -> void:
	var v: Human = _villager(game.TC_TILE + Vector2i(14, 14))
	await frames(2)
	v.health.hp = v.health.max_hp * 0.8
	check(is_equal_approx(v.life.healing_per_second(), 0.1), "hors combat : un PV toutes les 10 secondes (%.3f PV/s)"
		% v.life.healing_per_second())
	check(v.is_idle() and is_equal_approx(v.healing_rate(), 0.2), "inactif : deux fois plus vite (%.3f PV/s)" % v.healing_rate())
	v.move_to(v.position + Vector2(600.0, 300.0))
	await frames(1)
	check(is_equal_approx(v.healing_rate(), 0.1), "en marche, loin de la Maison commune : la vitesse normale")
	v.position = game._town_center.position + Vector2(0.0, 250.0)
	v.move_to(v.position + Vector2(40.0, 0.0))
	await frames(1)
	check(is_equal_approx(v.healing_rate(), 0.2), "près de la Maison commune : deux fois plus vite")
	v.stop()
	v.health.hp = v.health.max_hp * 0.4
	await frames(2)
	check(v.life.is_suffering() and is_equal_approx(v.healing_rate(), 0.1),
		"gravement blessé, en souffrance : deux fois moins vite (%.3f PV/s)" % v.healing_rate())
	v.health.hp = v.health.max_hp * 0.8
	v.life.fitness = 40.0
	check(v.healing_rate() == 0.0, "sous 50 %% de santé : plus de guérison seule")
	v.life.fitness = 60.0
	var hp0: float = v.health.hp
	await wait_until(func() -> bool: return false, 3.0)
	check(v.health.hp > hp0, "les PV remontent (%.1f → %.1f)" % [hp0, v.health.hp])
	game._deselect_all()
	v.set_selected(true)
	game._layout_left_panels()
	await frames(1)
	check(game._selection_panel.get_value_text("pv").ends_with("guérit"),
		"la fiche le dit : « %s »" % game._selection_panel.get_value_text("pv"))
	v.health.hp = v.health.max_hp - 0.01
	await wait_until(func() -> bool: return not v.health.is_wounded(), 2.0)
	check(v.health.hp == v.health.max_hp, "la guérison s'arrête à ses PV maximum")
	game._deselect_all()
	v.health.take_damage(1000.0)
	await frames(2)
	check(v.healing_rate() == 0.0 and v.health.hp == 0.0, "un mort ne guérit pas")

# --- Pas au combat ---------------------------------------------------------------------------
func _check_combat() -> void:
	var v: Human = _villager(game.TC_TILE + Vector2i(14, 10))
	await frames(2)
	v.health.take_damage(5.0)
	check(v.calm_time < 1.0 and v.healing_rate() == 0.0, "un coup reçu : pas de guérison")
	var hp0: float = v.health.hp
	await wait_until(func() -> bool: return false, 2.0)
	check(v.health.hp == hp0, "pendant les secondes qui suivent, les PV ne bougent pas")
	v.calm_time = 10.5
	check(v.healing_rate() > 0.0, "10 secondes sans coup : la guérison reprend")
	_away(v)

# --- Remis sur pied ---------------------------------------------------------------------------
func _check_healed_story() -> void:
	var v: Human = _villager(game.TC_TILE + Vector2i(10, 14))
	await frames(2)
	v.health.hp = v.health.max_hp * 0.3
	await frames(2)
	var healed: Array = [false]
	v.healed.connect(func(_u: Unit) -> void: healed[0] = true)
	v.health.hp = v.health.max_hp - 0.05
	var back: bool = await wait_until(func() -> bool: return healed[0], 3.0)
	check(back and _told("gueri") != null, "un grand blessé guéri : le narrateur le dit")
	_away(v)

# --- L'hôpital ------------------------------------------------------------------------------
func _build_hospital() -> Hospital:
	check(BuildingCatalog.buildable().has("hopital") and game._build_menu.get_button("hopital") != null,
		"l'hôpital est au menu « Construire » dès le départ")
	check(BuildingCatalog.cost("hopital") == {"bois": 300, "or": 200} and BuildingCatalog.max_hp("hopital") == 500,
		"il coûte 300 bois et 200 or, et a 500 PV")
	var spot: Vector2i = free_site("hopital", game.TC_TILE + Vector2i(0, 14))
	var hospital := game.place_building("hopital", spot) as Hospital
	check(hospital != null and hospital.the_name() == "l'hôpital", "« l'hôpital », avec l'élision")
	hospital.add_work(null, hospital.work_needed, 0.8)
	await frames(2)
	check(hospital.is_open() and hospital.capacity() == 4, "terminé, il soigne 4 blessés à la fois")
	await shot("hopital", hospital.position + Vector2(0.0, -80.0), 0.7)
	return hospital

func _check_admission(hospital: Hospital) -> void:
	var near: Vector2i = Vector2i(IsoUtils.screen_to_tile(hospital.door()).floor()) + Vector2i(4, 4)
	var hurt: Human = _villager(near)
	var fine: Human = _villager(near)
	await frames(2)
	park_others([hurt, fine])
	hurt.health.hp = hurt.health.max_hp * 0.3
	hurt.life.fitness = 40.0
	game._deselect_all()
	hurt.set_selected(true)
	fine.set_selected(true)
	var fine_at: Vector2 = fine.position
	game._handle_right_action(hospital.position + Vector2(0.0, -40.0))
	check(hurt.get_hospital_target() == hospital and fine.get_hospital_target() == null,
		"clic droit sur l'hôpital : le blessé y va, l'autre reste")
	var inside: bool = await wait_until(func() -> bool: return hurt.is_in_hospital(), 20.0)
	check(inside and not hurt.visible and not hurt.can_be_picked() and not game._selected_units.has(hurt),
		"il entre : invisible, hors d'atteinte, hors de la sélection")
	check(fine.position.distance_to(fine_at) < 30.0, "celui qui n'est pas blessé n'a pas bougé")
	check(hospital.patients == [hurt] and _told("hopital_entree") != null, "l'hôpital a un patient ; le narrateur l'explique")
	check(is_equal_approx(hurt.healing_rate(), 0.1 * 5.0 * 0.5),
		"à l'hôpital : cinq fois plus vite, même sous 50 %% de santé (%.3f PV/s, en souffrance)" % hurt.healing_rate())
	game._deselect_all()
	game._select_building(hospital)
	game._layout_left_panels()
	await frames(1)
	check(game._building_panel.get_value_text("patients") == "1 / 4", "sa fiche : « Patients 1 / 4 »")
	hurt.health.hp = hurt.health.max_hp - 0.05
	var out: bool = await wait_until(func() -> bool: return not hurt.is_in_hospital(), 3.0)
	check(out and hurt.visible and hurt.position.distance_to(hospital.door()) < 60.0 and hospital.patients.is_empty(),
		"guéri, il ressort de lui-même, devant la porte")
	check(_told("gueri_hopital") != null, "le narrateur le dit")
	game._deselect_all()
	_away(hurt)
	_away(fine)

func _check_capacity(hospital: Hospital) -> void:
	var near: Vector2i = Vector2i(IsoUtils.screen_to_tile(hospital.door()).floor()) + Vector2i(5, 5)
	var hurt: Array[Human] = []
	for i in 5:
		var v: Human = _villager(near)
		v.health.hp = v.health.max_hp * 0.3
		hurt.append(v)
	await frames(2)
	park_others(hurt)
	game._deselect_all()
	for v: Human in hurt:
		v.set_selected(true)
	var going: Array[Human] = game.order_hospital(hospital)
	check(going.size() == 4, "cinq blessés pour quatre places : quatre y vont (%d)" % going.size())
	check(game._toasts.find_toast(game.MSG_HOSPITAL_FULL % 4) != null, "le cinquième : « L'hôpital est plein »")
	await wait_until(func() -> bool: return hospital.patients.size() == 4, 20.0)
	check(hospital.patients.size() == 4, "quatre patients à l'intérieur")
	game._deselect_all()

func _check_discharge(hospital: Hospital) -> void:
	var saved: Dictionary = SaveGame.capture(game)
	var tagged: int = 0
	for e: Dictionary in saved.get("humains", []):
		if e.has("hopital"):
			tagged += 1
	check(tagged == 4, "la sauvegarde retient les patients de l'hôpital (%d)" % tagged)
	var n: int = game.discharge_patients(hospital)
	await frames(2)
	check(n == 4 and hospital.patients.is_empty(), "« Faire sortir les patients » : tous ressortent, guéris ou non")
	var all_out: bool = true
	for v: Human in game._villagers:
		if v.is_in_hospital():
			all_out = false
	check(all_out, "plus personne à l'intérieur")
