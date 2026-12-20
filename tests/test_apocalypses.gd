extends "res://tests/base_test.gd"

## Le socle des apocalypses (#60) : le réglage (jamais, rare, normale,
## fréquente), le tirage du moment (jamais avant 20 minutes), les signes
## puis le choc, la prévision qui n'en rate aucune mais donne de fausses
## alertes au bon taux, l'alarme qui envoie tout le monde à l'abri (ou à la
## Maison commune) et « Fin d'alerte » qui renvoie chacun à sa tâche, la
## sauvegarde.

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	_check_settings()
	_check_schedule()
	_check_sequence()
	_check_forecast()
	_check_save()
	await _check_alarm_town_center()
	await _check_shelter()

## Un planificateur hors de l'arbre : le test fait avancer le temps à la main.
func _planner(freq: String, seed_value: int = 7) -> Apocalypses:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var ap := Apocalypses.new()
	ap.setup(game, freq, rng)
	return ap

# --- Le réglage ---------------------------------------------------------------------------
func _check_settings() -> void:
	check(Apocalypses.FREQUENCIES == ["jamais", "rare", "normale", "frequente"],
		"quatre réglages : jamais, rares, normales, fréquentes")
	check(Apocalypses.default_frequency() == "rare", "« rares » par défaut")
	check(Apocalypses.gap_minutes("rare") == [40.0, 60.0] and Apocalypses.gap_minutes("normale") == [25.0, 40.0]
		and Apocalypses.gap_minutes("frequente") == [12.0, 20.0], "rares : 40 à 60 min ; normales : 25 à 40 ; fréquentes : 12 à 20")
	check(game.apocalypses == null and game.get_alarm_button() == null,
		"partie libre : ni apocalypse, ni bouton d'alarme")
	var off: Apocalypses = _planner("jamais")
	off.elapsed = 3.0 * 3600.0
	off.tick()
	check(not off.is_on() and off.events.is_empty(), "« jamais » : rien n'est tiré, même au bout de trois heures")
	off.free()
	check(BuildingCatalog.buildable().has("abri") and BuildingCatalog.cost("abri") == {"bois": 100}
		and BuildingCatalog.max_hp("abri") == 300, "l'abri est au menu dès le départ : 100 bois, 300 PV")
	check(Shelter.capacity() == 15, "il abrite 15 personnes")
	check(game._build_menu.get_button("abri") != null, "on le trouve dans le menu « Construire »")

# --- Le tirage ------------------------------------------------------------------------------
func _check_schedule() -> void:
	var ok_first: bool = true
	var ok_gap: bool = true
	for s in 20:
		var ap: Apocalypses = _planner("frequente", 100 + s)
		ap.tick()
		var e: Apocalypses.Event = ap.next_real()
		ok_first = ok_first and e != null and e.at >= 20.0 * 60.0
		ok_first = ok_first and Echelle.ground_distance(e.center, game._town_center.position) <= 121.0
		# la force et la zone de son type : séisme de 2 à 5, tornade de 1 à 5 (#75)
		ok_first = ok_first and Apocalypses.KINDS.has(e.kind) \
			and e.magnitude >= int(Apocalypses.num(e.kind, "magnitude_min", 2.0)) \
			and e.magnitude <= int(Apocalypses.num(e.kind, "magnitude_max", 5.0)) \
			and is_equal_approx(e.radius, Apocalypses.num(e.kind, "rayon_par_magnitude", 24.0) * e.magnitude)
		# après le choc, la suivante vient 12 à 20 minutes plus tard
		ap.elapsed = e.at
		ap.tick()
		ap.tick()
		var n: Apocalypses.Event = ap.next_real()
		ok_gap = ok_gap and n != null and n.at - e.at >= 12.0 * 60.0 - 0.01 and n.at - e.at <= 20.0 * 60.0 + 0.01
		ap.free()
	check(ok_first, "la première jamais avant 20 minutes, près du village, avec la force et la zone de son type")
	check(ok_gap, "fréquentes : la suivante 12 à 20 minutes après")

# --- Signes, puis choc ----------------------------------------------------------------------
func _check_sequence() -> void:
	var ap: Apocalypses = _planner("normale")
	var seen: Array[String] = []
	ap.forecast.connect(func(_e: Apocalypses.Event) -> void: seen.append("prevision"))
	ap.signs.connect(func(_e: Apocalypses.Event) -> void: seen.append("signes"))
	ap.struck.connect(func(_e: Apocalypses.Event) -> void: seen.append("choc"))
	ap.tick()
	var e: Apocalypses.Event = ap.next_real()
	ap.elapsed = e.at - 11.0
	ap.tick()
	check(seen.is_empty(), "sans voyante, rien n'est annoncé à l'avance")
	ap.elapsed = e.at - 10.0
	ap.tick()
	check(seen == ["signes"], "les signes, 10 secondes avant le choc")
	ap.elapsed = e.at
	ap.tick()
	check(seen == ["signes", "choc"] and ap.count == 1, "puis le choc")
	var t: Apocalypses.Event = ap.trigger("seisme", false, 3, game._town_center.position)
	check(seen.back() == "choc" and ap.count == 2 and t.magnitude == 3, "la mise au point : un séisme sur-le-champ")
	var main: Apocalypses.Event = ap.trigger("seisme", false, 4)
	var after: Apocalypses.Event = ap.add_aftershock(main, 30.0, 2)
	ap.elapsed += 30.0
	ap.tick()
	check(after.aftershock and ap.count == 3 and seen.count("choc") == 4, "une réplique frappe sans compter pour une apocalypse")
	ap.free()

# --- La prévision ---------------------------------------------------------------------------
func _check_forecast() -> void:
	var ap: Apocalypses = _planner("frequente", 2026)
	var lead: float = 600.0
	ap.seer = func() -> Dictionary: return {"nom": "La voyante", "avance": lead, "fausses": 0.4}
	# les lambdas capturent les entiers par valeur : on compte dans un dictionnaire
	var n: Dictionary = {"vraies": 0, "fausses": 0, "ratees": 0, "tardives": 0}
	ap.forecast.connect(func(e: Apocalypses.Event) -> void:
		n["vraies" if e.real else "fausses"] += 1)
	ap.struck.connect(func(e: Apocalypses.Event) -> void:
		if not e.forecast_told:
			n["ratees"] += 1
		elif e.at - e.told_at < lead - 5.0:
			n["tardives"] += 1)
	while ap.count < 300:
		ap.elapsed += 5.0
		ap.tick()
	var missed: int = n["ratees"]
	var early: bool = n["tardives"] == 0 and n["vraies"] == ap.count
	var real_told: int = n["vraies"]
	var false_told: int = n["fausses"]
	check(missed == 0, "la prévision n'en rate aucune (%d séismes)" % ap.count)
	check(early, "chacun annoncé 10 minutes à l'avance")
	var rate: float = float(false_told) / float(false_told + real_told)
	check(absf(rate - 0.4) < 0.06, "4 alertes sur 10 sont fausses (%d sur %d : %.2f)" % [false_told, false_told + real_told, rate])
	check(ap.false_count >= false_told - 2, "les fausses alertes arrivent à terme sans rien faire (%d)" % ap.false_count)
	ap.free()

# --- La sauvegarde --------------------------------------------------------------------------
func _check_save() -> void:
	var ap: Apocalypses = _planner("normale")
	ap.seer = func() -> Dictionary: return {"nom": "La voyante", "avance": 3000.0, "fausses": 0.5}
	ap.elapsed = 100.0
	ap.tick()
	var d: Dictionary = JSON.parse_string(JSON.stringify(ap.to_dict()))
	var back: Apocalypses = _planner("normale", 1)
	back.load_dict(d)
	var same: bool = back.events.size() == ap.events.size() and is_equal_approx(back.elapsed, 100.0)
	for i in mini(back.events.size(), ap.events.size()):
		var a: Apocalypses.Event = ap.events[i]
		var b: Apocalypses.Event = back.events[i]
		same = same and a.kind == b.kind and is_equal_approx(a.at, b.at) and a.center.is_equal_approx(b.center) \
			and a.magnitude == b.magnitude and a.real == b.real and a.forecast_told == b.forecast_told and a.seer == b.seer
	check(same and ap.events.size() >= 1, "la sauvegarde garde les apocalypses à venir (%d)" % ap.events.size())
	ap.free()
	back.free()

# --- L'alarme -------------------------------------------------------------------------------
func _villager(near: Vector2i) -> Human:
	var t: Vector2i = game._find_free_tile_near(near)
	return game._spawn_villager_at(t.x, t.y)

func _check_alarm_town_center() -> void:
	var ap: Apocalypses = game.build_apocalypses("normale")
	var button: Button = game.get_alarm_button()
	check(ap != null and ap.is_on() and button != null and button.text == "Alarme", "le bouton « Alarme » paraît")
	var v: Human = _villager(game.TC_TILE + Vector2i(0, 4))
	await frames(2)
	park_others([v])
	await frames(2)
	button.pressed.emit()
	check(game.alarm_on and v.alarmed and v.get_refuge_target() == game._town_center,
		"sans abri, l'alarme envoie à la Maison commune")
	var alarmed: int = game._villagers.filter(func(h: Human) -> bool: return h.alarmed).size()
	check(game._toasts.find_toast("Alarme : tous à l'abri ! (%d)" % alarmed) != null, "un toast l'annonce (%d)" % alarmed)
	await wait_until(func() -> bool: return v.is_in_refuge(), 15.0)
	check(v.is_in_refuge() and not v.visible and not v.is_targetable(), "il y entre : invisible, hors d'atteinte")
	var fear: bool = false
	for entry: Narrator.Entry in game._narrator.chronicle:
		fear = fear or entry.event == "abri"
	check(not fear, "le narrateur n'y voit pas de la peur (recette : « de nature peureuse »)")
	check(button.text == "Fin d'alerte", "le bouton devient « Fin d'alerte »")
	# la sauvegarde garde le réglage de la partie et les apocalypses à venir
	ap.tick()
	var saved: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	check(saved.has("apocalypses") and str(saved["apocalypses"].get("frequence", "")) == "normale"
		and (saved["apocalypses"]["a_venir"] as Array).size() == ap.events.size(),
		"la partie sauvée garde le réglage « normales » et les apocalypses à venir")
	button.pressed.emit()
	await frames(2)
	check(not game.alarm_on and not v.is_in_refuge() and v.visible and v.is_targetable(), "« Fin d'alerte » : il ressort")
	_away(v)

func _away(v: Human) -> void:
	var spot: Vector2 = game._tile_to_screen(game.MAP_W - 2, 1)
	v.position = spot
	v.move_to(spot)

func _check_shelter() -> void:
	var spot: Vector2i = free_site("abri", game.TC_TILE + Vector2i(0, 9))
	var shelter := game.place_building("abri", spot) as Shelter
	check(shelter != null and shelter.the_name() == "l'abri", "« l'abri »")
	shelter.add_work(null, shelter.work_needed, 0.8)
	await frames(2)
	check(shelter.is_open() and shelter.has_room(), "terminé, il est ouvert")
	var near: Vector2i = Vector2i(IsoUtils.screen_to_tile(shelter.door()).floor()) + Vector2i(3, 3)
	var builder: Human = _villager(near)
	var walker: Human = _villager(near)
	var idle: Human = _villager(near)
	await frames(2)
	park_others([builder, walker, idle])
	var site_tile: Vector2i = free_site("maison", near + Vector2i(4, 0))
	var site: Building = game.place_building("maison", site_tile)
	builder.go_build(site)
	await wait_until(func() -> bool: return builder.is_building(), 10.0)
	check(builder.is_building(), "un villageois construit une maison")
	var sent: int = game.sound_alarm()
	check(sent >= 3 and builder.get_refuge_target() == shelter and idle.get_refuge_target() == shelter
		and walker.get_refuge_target() == shelter,
		"l'alarme envoie tout le monde à l'abri le plus proche (%d)" % sent)
	await wait_until(func() -> bool: return builder.is_in_refuge() and idle.is_in_refuge() and walker.is_in_refuge(), 15.0)
	check(shelter.occupants.size() == 3 and not builder.visible and not builder.is_targetable(),
		"à l'abri : invisibles, hors d'atteinte (%d)" % shelter.occupants.size())
	await shot("abri", shelter.position + Vector2(0.0, -40.0), 0.8)
	game.end_alarm()
	await frames(2)
	check(shelter.occupants.is_empty() and builder.visible and idle.visible, "« Fin d'alerte » : tout le monde ressort")
	await wait_until(func() -> bool: return builder.is_building() and builder.get_build_target() == site, 10.0)
	check(builder.is_building() and builder.get_build_target() == site, "le constructeur reprend sa maison")
	var v2: Human = _villager(near)
	await frames(2)
	game.sound_alarm()
	var other: Vector2 = v2.position + Vector2(200.0, 0.0)
	v2.order_move(other)
	game.end_alarm()
	await frames(2)
	check(not v2.is_in_refuge() and v2.get_refuge_target() == null and v2.is_move_ordered(),
		"un ordre donné pendant l'alerte est gardé à la fin")
	shelter.health.take_damage(10000.0)
	await frames(2)
	check(not shelter.is_open(), "un abri en ruine n'accueille plus personne")
