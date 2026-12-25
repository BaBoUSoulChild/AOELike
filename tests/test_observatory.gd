extends "res://tests/base_test.gd"

## L'observatoire (#78) : débloqué par la technique « Astronomie » (#85), en
## pierre seulement ; un astronome assez intelligent y entre (clic droit) ;
## tant qu'il y est, aucune vraie apocalypse n'est ratée, chacune est annoncée
## 30 minutes avant avec sa force et sa zone, et une alerte sur dix est
## fausse. La zone se dessine sur la carte. La sorcière se tait. La sauvegarde
## garde l'astronome et la zone ; l'observatoire détruit le laisse sortir.

var ap: Apocalypses = null

func test_map_size() -> Vector2i:
	return Vector2i(96, 96)

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	game._wood = 5000
	game._gold = 5000
	game._stone = 5000
	_check_rates()
	await _check_locked()
	ap = game.build_apocalypses("normale")
	var obs: Observatory = await _build()
	var star: Human = await _check_astronomer(obs)
	await _check_forecast(obs, star)
	_check_save(star)
	_check_false_alarm()
	await _check_release(obs, star)
	await _check_destroyed(obs, star)

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _person(class_id: String, near: Vector2i) -> Human:
	var t: Vector2i = game._find_free_tile_near(near)
	return game._spawn_villager_at(t.x, t.y, class_id)

# --- Les règles, sur un planificateur à part ------------------------------------------------------
func _check_rates() -> void:
	var info: Dictionary = Observatory.seer_info()
	check(is_equal_approx(float(info["avance"]), 1800.0) and is_equal_approx(float(info["fausses"]), 0.1) and bool(info["precis"]),
		"il annonce 30 minutes avant, une fausse alerte sur dix, zone et force exactes")
	var rng := RandomNumberGenerator.new()
	rng.seed = 78
	var plan := Apocalypses.new()
	plan.setup(game, "rare", rng)
	plan.seer = func() -> Dictionary: return Observatory.seer_info()
	var n: Dictionary = {"vraies": 0, "fausses": 0, "ratees": 0, "tardives": 0, "vagues": 0}
	plan.forecast.connect(func(e: Apocalypses.Event) -> void:
		n["vraies" if e.real else "fausses"] += 1
		if not e.precise:
			n["vagues"] += 1)
	plan.struck.connect(func(e: Apocalypses.Event) -> void:
		if not e.forecast_told:
			n["ratees"] += 1
		elif e.at - e.told_at < 1795.0:
			n["tardives"] += 1)
	while plan.count < 500:
		plan.elapsed += 5.0
		plan.tick()
	var rate: float = float(n["fausses"]) / float(n["fausses"] + n["vraies"])
	check(n["ratees"] == 0 and n["tardives"] == 0, "sur %d apocalypses, aucune ratée, toutes annoncées 30 minutes avant" % plan.count)
	check(absf(rate - 0.1) < 0.035, "une alerte sur dix est fausse (%.3f)" % rate)
	check(n["vagues"] == 0, "chaque alerte donne la zone et la force")
	plan.free()

# --- Verrouillé jusqu'à l'Astronomie ----------------------------------------------------------------
func _check_locked() -> void:
	check(BuildingCatalog.required_technique("observatoire") == "astronomie" and Techniques.unlocks("astronomie") == "observatoire"
		and not Techniques.is_later("astronomie"), "la technique « Astronomie » le débloque, elle n'est plus « bientôt »")
	check(BuildingCatalog.cost("observatoire", "pierre") == {"bois": 100, "pierre": 250, "or": 100}
		and BuildingCatalog.max_hp("observatoire", "pierre") == 600 and BuildingCatalog.footprint_tiles("observatoire") == 3,
		"100 bois, 250 pierre et 100 or, 600 PV, 3 × 3 tuiles (décision du PO)")
	game._build_menu.refresh(game.can_afford)
	var b: Button = game._build_menu.get_button("observatoire", "pierre")
	check(b != null and b.disabled and b.tooltip_text.contains("Astronomie"), "au menu « Construire », grisé : il faut l'Astronomie")
	Techniques.discover("astronomie")
	game._build_menu.refresh(game.can_afford)
	await frames(1)
	check(not b.disabled, "la technique découverte, le bouton s'allume")

func _build() -> Observatory:
	var spot: Vector2i = free_site("observatoire", game.TC_TILE + Vector2i(0, 9))
	var obs := game.place_building("observatoire", spot, [] as Array[Human], "pierre") as Observatory
	check(obs != null and obs.capacity() == 1, "l'observatoire se pose, une place d'astronome")
	obs.add_work(null, obs.work_needed, 0.8)
	game._on_building_completed(obs, null)
	await frames(2)
	check(obs.is_open() and _told("observatoire_finie") != null, "terminé, le narrateur dit d'y envoyer un astronome")
	check(not obs.is_watching() and game.seer_info().is_empty() and game.sky_text() == "personne n'observe",
		"sans astronome, il n'annonce rien")
	return obs

# --- L'astronome ------------------------------------------------------------------------------------
func _check_astronomer(obs: Observatory) -> Human:
	var near: Vector2i = Vector2i(IsoUtils.screen_to_tile(obs.door()).floor()) + Vector2i(3, 3)
	var villager: Human = _person("villageois", near)
	var artisan: Human = _person("artisan", near)
	await frames(2)
	park_others([villager, artisan])
	game._deselect_all()
	check(game.order_observatory(obs, [villager] as Array[Human]).is_empty()
		and game._toasts.find_toast(game.MSG_CANNOT_READ_SKY % 5) != null,
		"un villageois n'est pas assez intelligent : refusé, et on dit pourquoi")
	var going: Array[Human] = game.order_observatory(obs, [villager, artisan] as Array[Human])
	check(going.size() == 1 and going[0] == artisan, "avec un artisan dans la sélection, c'est lui qui y va")
	var inside: bool = await wait_until(func() -> bool: return obs.is_watching(), 25.0)
	check(inside and not artisan.visible and obs.astronomer() == artisan and _told("observatoire_entree") != null,
		"il entre, le narrateur explique ce qu'il fait")
	check(artisan.current_activity() == Life.RESEARCH, "observer, c'est étudier : il y gagne de l'intelligence")
	villager.stats.values["intelligence"] = 5.0
	check(Observatory.can_read_sky(villager) and game.order_observatory(obs, [villager] as Array[Human]).is_empty()
		and game._toasts.find_toast(game.MSG_OBSERVATORY_FULL % 1) != null, "un second astronome : la place est prise")
	return artisan

# --- L'annonce ----------------------------------------------------------------------------------------
func _check_forecast(obs: Observatory, star: Human) -> void:
	check(str(game.seer_info().get("nom", "")) == "L'observatoire", "un astronome à la lunette : c'est l'observatoire qui annonce")
	ap.tick()
	ap.events.clear()
	var e: Apocalypses.Event = ap.make_event("meteores", ap.elapsed + 1500.0, 4)
	e.center = game._town_center.position + IsoUtils.tile_to_screen(12.0, -4.0)
	ap.events.append(e)
	star._workshop_resting = true  # même quand l'astronome souffle
	ap.tick()
	star._workshop_resting = false
	check(e.forecast_told and e.precise and e.seer == "L'observatoire", "une apocalypse dans 25 minutes : annoncée tout de suite")
	check(game._toasts.find_toast("L'observatoire annonce une pluie de météorites de force 4 %s, d'ici 25 min" % game.where_text(e.center)) != null
		and _told("prevision_observatoire") != null and _told("prevision") == null,
		"le toast dit quoi, la force, où et quand ; le narrateur aussi, sans parler de la sorcière")
	for f: Apocalypses.Event in ap.events.duplicate():
		if not f.real:
			ap.events.erase(f)
	check(game._forecast_zone.events() == [e] and game._forecast_rings().size() == 1, "la zone est dessinée, sur la carte et la mini-carte")
	var reach: float = 0.0
	for p: Vector2 in ForecastZone.ring(e):
		reach = maxf(reach, absf(Echelle.ground_distance(p, e.center) - e.radius))
	check(reach < 0.5, "le cercle a le rayon exact de la zone : %d m" % roundi(e.radius))
	check(game._forecast_zone.label_of(e) == "Pluie de météorites de force 4, d'ici 25 min", "elle porte son nom et le temps qu'il reste")
	check(game.sky_text().begins_with("une pluie de météorites") and game.sky_text().ends_with("d'ici 25 min"),
		"la fiche de l'observatoire dit la même chose")
	await _check_countdown(e)
	game._deselect_all()
	game._select_building(obs)
	game._layout_left_panels()
	await frames(2)
	check(game._building_panel.get_value_text("astronome") == star.get_display_name()
		and game._building_panel.get_value_text("ciel") == game.sky_text()
		and game._building_panel.get_release_astronomer_button().visible, "elle nomme l'astronome et peut le faire sortir")
	await shot("zone", e.center, 0.45)
	await shot("observatoire", obs.position + Vector2(0.0, -90.0), 0.9)
	# l'heure venue, la zone s'efface
	ap.elapsed = e.at - 0.01
	e.signs_told = true
	ap.events.erase(e)
	game._forecast_zone.refresh()
	check(game._forecast_rings().is_empty(), "l'apocalypse passée, la zone s'efface")
	game.doom_countdown.refresh()
	check(not game.doom_countdown.visible and game._toasts.offset_top < 90.0, "la barre aussi, et les toasts remontent")

## Le compte à rebours dans le HUD : une barre qui se vide du jaune au rouge.
func _check_countdown(e: Apocalypses.Event) -> void:
	var hud: DoomCountdown = game.doom_countdown
	hud.refresh()
	await frames(2)
	check(hud.visible and hud.rows().size() == 1 and hud.rows()[0].title.text == "Pluie de météorites", "le HUD montre une barre à son nom")
	var row: DoomCountdown.Row = hud.rows()[0]
	check(row.time.text.begins_with("24 min") or row.time.text == "25 min 00 s", "avec le temps qu'il reste : %s" % row.time.text)
	var toast: ToastStack.Toast = game._toasts.get_toasts()[0]
	check(row.get_global_rect().end.y <= toast.get_global_rect().position.y
		and row.get_global_rect().position.y >= game._clock_display.get_global_rect().end.y
		and get_viewport().get_visible_rect().encloses(row.get_global_rect()), "entre l'horloge et les toasts, sans rien couvrir")
	var width: float = row.title.get_theme_font("font").get_string_size(row.title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	check(width <= row.title.size.x + 1.0, "le nom le plus long tient à côté du temps")
	check(row.bar.left > 0.99 and DoomCountdown.color_at(1.0) == Charte.OR and DoomCountdown.color_at(0.0) == Charte.ALERTE,
		"pleine et jaune à l'annonce, rouge au choc")
	# qui est dans la zone
	var v: Human = game._villagers[0]
	var home: Vector2 = v.position
	var before: int = hud.people_in(e)
	v.position = e.center
	var inside: int = hud.people_in(e)
	v.position = e.center + IsoUtils.tile_to_screen(Echelle.tiles(e.radius) * 1.5, 0.0)
	var outside: int = hud.people_in(e)
	v.position = home
	check(inside == outside + 1 and before in [inside, outside], "elle compte les habitants encore dans la zone")
	check(DoomCountdown.people_text(0) == "Personne dans la zone" and DoomCountdown.people_text(1) == "1 habitant dans la zone"
		and DoomCountdown.time_text(59.2) == "1 min 00 s" and DoomCountdown.time_text(40.0) == "40 s", "les textes")
	# elle se vide ; un clic mène à la zone
	var at: float = e.at
	e.at = ap.elapsed + 300.0
	var told: float = e.told_at
	e.told_at = ap.elapsed - 1200.0
	hud.refresh()
	check(absf(row.bar.left - 0.2) < 0.01 and row.time.text.left(5) in ["5 min", "4 min"],
		"au cinquième du temps, un cinquième de barre")
	e.at = at
	e.told_at = told
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	row._gui_input(click)
	check(game.camera_goal().distance_to(e.center) < 60.0, "un clic y mène la caméra")
	# trois annonces : les deux plus proches
	var more: Array[Apocalypses.Event] = []
	for i in 2:
		var o: Apocalypses.Event = ap.make_event("seisme", ap.elapsed + 600.0 + 60.0 * i, 3)
		o.forecast_told = true
		o.precise = true
		o.told_at = ap.elapsed
		ap._insert(o)
		more.append(o)
	hud.refresh()
	check(hud.rows().map(func(r: DoomCountdown.Row) -> Apocalypses.Event: return r.event) == more, "trois annonces : les deux plus proches")
	for o: Apocalypses.Event in more:
		ap.events.erase(o)
	hud.refresh()
	check(hud.rows().size() == 1 and hud.rows()[0].event == e, "les autres passées, la première revient")

func _check_save(star: Human) -> void:
	var e: Apocalypses.Event = ap.make_event("seisme", ap.elapsed + 900.0, 3)
	ap._tell(e, Observatory.seer_info())
	var back: Apocalypses.Event = Apocalypses.Event.from_dict(JSON.parse_string(JSON.stringify(e.to_dict())))
	check(back.precise and back.forecast_told, "la sauvegarde garde la zone annoncée")
	check(not Apocalypses.Event.from_dict({"type": "seisme"}).precise, "une ancienne sauvegarde se charge sans zone")
	var kept: Array = SaveGame.capture(game).get("humains", []).filter(func(h: Dictionary) -> bool: return h.has("observatoire"))
	check(kept.size() == 1 and SaveGame.to_vi(kept[0]["observatoire"]) == star.get_workshop().tiles[0], "et l'astronome à son poste")

func _check_false_alarm() -> void:
	var e: Apocalypses.Event = ap.make_event("tornade", ap.elapsed, 2)
	e.real = false
	e.precise = true
	var v: Human = game._villagers[0]
	game._on_false_alarm(e)
	check(_told("fausse_alerte_observatoire") != null and _told("fausse_alerte") == null and not v.mood.has_feeling("fausse_alerte"),
		"une fausse alerte de l'astronome : dite, et personne ne boude")

# --- Il sort ------------------------------------------------------------------------------------------
func _check_release(obs: Observatory, star: Human) -> void:
	game._building_panel.release_astronomer_requested.emit()
	await frames(2)
	check(star.visible and not star.is_in_workshop() and not obs.is_watching() and game.seer_info().is_empty(),
		"« Faire sortir l'astronome » : il sort, plus personne n'annonce")

func _check_destroyed(obs: Observatory, star: Human) -> void:
	star.enter_workshop(obs)
	check(obs.is_watching(), "il y retourne")
	obs.take_damage(obs.health.max_hp * 10.0, null)
	await frames(3)
	check(star.visible and not star.is_in_workshop() and game.observatories().is_empty() and game.seer_info().is_empty(),
		"détruit : l'astronome sort, l'observatoire n'annonce plus rien")
	await shot("ruine", obs.position + Vector2(0.0, -40.0), 0.9)
