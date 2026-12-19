extends "res://tests/base_test.gd"

## Le temps qui passe (#57) : l'horloge, le calendrier, la lumière du jour et
## de la nuit, le froid, la vitesse de jeu.

var _heard: Array[String] = []

func run() -> void:
	var clock: GameClock = game.clock
	clock.running = false
	_check_start(clock)
	_check_day(clock)
	_check_calendar()
	_check_light()
	await _check_night(clock)
	await _check_cold(clock)
	await _check_speed()
	await _check_menu()

func _check_start(clock: GameClock) -> void:
	check(clock.day_number() == 1 and clock.month() == 1 and clock.year() == 1 and clock.phase() == GameClock.Phase.DAY,
		"la partie commence au matin du premier jour : mois 1, an 1")
	game._clock_display.refresh("")
	check(game._clock_display.date_label.text == "Mois 1 · An 1", "le bandeau affiche la date « Mois 1 · An 1 » (#175)")
	# l'âge se compte en périodes de vie de 6 mois (calendrier rapide)
	check(SelectionPanel.age_text(_life_of_age(0.1), false) == "moins d'un mois" and SelectionPanel.age_text(_life_of_age(0.5), false) == "3 mois"
		and SelectionPanel.age_text(_life_of_age(2.5), false) == "1 an et 3 mois" and SelectionPanel.age_text(_life_of_age(8.0), false) == "4 ans"
		and SelectionPanel.age_text(_life_of_age(3.0), false) == "1 an et demi",
		"l'âge en mois et en années du calendrier : « 3 mois », « 1 an et 3 mois », « 1 an et demi », « 4 ans »")
	check(GameClock.DAY_SECONDS == 300.0 and GameClock.MONTH_SECONDS == 300.0 and GameClock.MONTHS_PER_SEASON * GameClock.MONTH_SECONDS == 900.0,
		"calendrier rapide : une journée de 5 minutes fait un mois, une saison dure 15 minutes")
	check(GameClock.LIFE_PERIOD_SECONDS == 1800.0 and Upkeep.MINUTES_PER_MONTH == 30.0 and Life.month_seconds() == 1800.0,
		"la vie et l'usure gardent leur rythme : une période de 30 minutes (6 mois du calendrier)")

func _check_day(_unused: GameClock) -> void:
	# une horloge neuve, pour compter les signaux d'une journée entière
	var c := GameClock.new()
	c.running = false
	c.elapsed = 0.0
	for s: String in ["dawn", "noon", "dusk", "night"]:
		c.connect(s, func() -> void: _heard.append(s))
	c.new_day.connect(func(d: int) -> void: _heard.append("jour %d" % d))
	c.advance(GameClock.DAY_SECONDS * 0.5)
	check(_heard == ["noon"], "à midi (un tiers de la journée), le signal « midi » (%s)" % str(_heard))
	c.advance(GameClock.DAY_SECONDS * 0.2)
	check(_heard == ["noon", "dusk", "night"], "puis « crépuscule » et « nuit » aux deux tiers (%s)" % str(_heard))
	check(c.is_night(), "la nuit dure le dernier tiers de la journée")
	c.advance(GameClock.DAY_SECONDS * 0.31)
	check(_heard.slice(3) == ["jour 2", "dawn"] and c.day_number() == 2 and not c.is_night(),
		"au bout de la journée : « nouveau jour » et « aube », jour 2 (%s)" % str(_heard.slice(3)))
	_heard.clear()
	c.advance(GameClock.DAY_SECONDS * 2.0)
	check(_heard.count("night") == 2 and _heard.count("noon") == 2, "un grand saut émet chaque signal franchi, dans l'ordre")
	c.free()

func _check_calendar() -> void:
	var c := GameClock.new()
	c.running = false
	c.elapsed = 0.0
	var months: Array = []
	var seasons: Array = []
	c.new_month.connect(func(m: int, y: int) -> void: months.append([m, y]))
	c.new_season.connect(func(s: int) -> void: seasons.append(s))
	var periods: Array = []
	c.new_life_period.connect(func(p: int) -> void: periods.append(p))
	c.advance(GameClock.MONTH_SECONDS + 1.0)
	check(months == [[2, 1]] and c.date_text() == "Mois 2 · An 1", "une journée plus tard : « nouveau mois », mois 2")
	c.advance(GameClock.MONTH_SECONDS * 2.0)
	check(seasons == [1] and c.season_index() == 1, "trois mois font une saison : « nouvelle saison »")
	c.advance(GameClock.MONTH_SECONDS * 9.0)
	check(c.month() == 1 and c.year() == 2 and c.date_text() == "Mois 1 · An 2", "douze mois font une année : « Mois 1 · An 2 »")
	check(periods == [1, 2], "tous les 6 mois, une nouvelle période de vie (repas, naissances, sentiers) : %s" % str(periods))
	c.free()

func _check_light() -> void:
	var noon: Color = GameClock.light_at(GameClock.NOON)
	var dusk: Color = GameClock.light_at(0.63)
	var night: Color = GameClock.light_at(0.8)
	var dawn: Color = GameClock.light_at(0.02)
	check(noon == Color.WHITE, "en plein jour, la lumière est neutre")
	check(dawn.r > dawn.b and dawn.r == 1.0, "à l'aube, elle est rosée")
	check(dusk.r > dusk.g and dusk.g > dusk.b, "au crépuscule, orangée")
	check(night.b > night.r and minf(night.r, minf(night.g, night.b)) >= 0.55,
		"la nuit, bleutée mais jamais noire (au moins 55 %% de lumière) : %s" % str(night))

func _check_night(clock: GameClock) -> void:
	var tc: TownCenter = game._town_center
	check(not tc.are_lights_on() and not game._fireflies.is_shining(), "le jour : fenêtres éteintes, pas de lucioles")
	var toasts_before: int = game._toasts._toasts.size()
	clock.skip_to(0.8)
	await frames(2)
	check(Conditions.darkness == 1.0 and game._daylight.color.is_equal_approx(GameClock.light_at(0.8)),
		"la nuit, le monde prend la lumière bleutée")
	var said: bool = false
	for e: Narrator.Entry in game._narrator.chronicle:
		said = said or e.event == "nuit"
	var toast_ok: bool = false
	for t: ToastStack.Toast in game._toasts._toasts:
		toast_ok = toast_ok or t.text == game.MSG_NIGHT
	check(toast_ok and game._toasts._toasts.size() > toasts_before, "un toast annonce « La nuit tombe »")
	check(said, "le narrateur explique la nuit et son froid")
	check(tc.are_lights_on(), "les fenêtres de la Maison commune s'éclairent")
	check(game._fireflies.is_shining() and game._fireflies.count() > 0, "des lucioles dansent près des arbres")
	var v: Human = game._villagers[0]
	game._on_villager_selected(v)
	v.set_selected(true)
	await frames(1)
	var seen: Color = Conditions.light * v._ring.self_modulate
	check(seen.is_equal_approx(Color.WHITE), "l'anneau de sélection garde sa couleur du jour (%s)" % str(seen))
	check(is_equal_approx(Conditions.animal_activity, Conditions.NIGHT_ACTIVITY), "les animaux sont plus actifs la nuit (×1,5)")
	await shot("nuit", tc.position, 1.0)
	game._deselect_all()

func _check_cold(clock: GameClock) -> void:
	var v: Human = game._villagers[0]
	var far: Vector2 = game._tile_to_screen(15, 15)
	var keep: Vector2 = v.position
	v.position = far
	check(clock.is_night() and v.feels_cold() and v.harvest_per_tick() == roundi(v.collect_per_tick * 0.9),
		"la nuit, loin des bâtiments : −10 %% de récolte (%d au lieu de %d)" % [v.harvest_per_tick(), v.collect_per_tick])
	check(is_equal_approx(v.get_attack(), v.stats.get_stat("attaque") * 0.9), "et −10 % d'attaque")
	v.position = game._town_center.position + Vector2(100, 50)
	check(not v.feels_cold() and v.harvest_per_tick() == v.collect_per_tick, "près de la Maison commune, à l'abri : pas de froid")
	clock.skip_to(0.3)
	await frames(2)
	v.position = far
	check(not v.feels_cold() and v.harvest_per_tick() == v.collect_per_tick, "le jour, pas de froid, même loin")
	v.position = keep
	check(not game._town_center.are_lights_on(), "le jour revenu, les fenêtres s'éteignent")

func _check_speed() -> void:
	var menu: GameMenu = game._game_menu
	menu.open()
	menu.speed_choice.select(Settings.Speed.FAST)
	menu.speed_choice.item_selected.emit(Settings.Speed.FAST)
	check(Engine.time_scale == 2.0, "vitesse rapide : tout le jeu va deux fois plus vite")
	check(GameClock.LIFE_PERIOD_SECONDS / Engine.time_scale / 60.0 == 15.0, "une période de vie dure alors 15 minutes")
	menu.speed_choice.item_selected.emit(Settings.Speed.SLOW)
	check(Engine.time_scale == 0.5 and GameClock.LIFE_PERIOD_SECONDS / Engine.time_scale / 60.0 == 60.0,
		"vitesse lente : une période de vie dure une heure")
	menu.speed_choice.item_selected.emit(Settings.Speed.NORMAL)
	check(Engine.time_scale == 1.0, "retour en vitesse normale")
	menu.close()

func _check_menu() -> void:
	game._back_button.pressed.emit()
	await frames(1)
	check(game._game_menu.visible and is_instance_valid(game) and game.is_inside_tree(),
		"le bouton Menu ouvre le menu de la partie (vitesse, ambiance), sans quitter")
	await shot("menu", game._town_center.position, 1.0)
	game._game_menu.resume_button.pressed.emit()
	check(not game._game_menu.visible, "« Reprendre » le referme")

## Une vie de cet âge, en mois (#175).
func _life_of_age(months: float) -> Life:
	var l := Life.new(UnitStats.roll("villageois"))
	l.age = months
	return l
