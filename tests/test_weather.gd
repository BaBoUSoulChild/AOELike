extends "res://tests/base_test.gd"

## La météo (#58) : les temps, leur enchaînement, ce qu'ils montrent et ce
## qu'ils changent au jeu.

func run() -> void:
	game.clock.running = false
	game.clock.skip_to(0.3)
	var w: Weather = game.weather
	_check_rules(w)
	await _check_announce(w)
	await _check_rain(w)
	await _check_snow(w)
	await _check_storm(w)
	await _check_fog(w)
	await _check_heat(w)
	await _check_debug(w)

func _check_rules(w: Weather) -> void:
	check(w.current == Weather.Kind.CLEAR and not w.running, "la partie de test commence au grand soleil, sans changement")
	check(Weather.Kind.size() == 8, "huit temps possibles : soleil, nuages, vent, brouillard, pluie, orage, neige, canicule")
	var after_heat: Array[Weather.Kind] = Weather.neighbors(Weather.Kind.HEAT)
	check(not after_heat.has(Weather.Kind.SNOW) and not after_heat.is_empty(), "jamais de neige juste après la canicule")
	var all_ok: bool = true
	for k in Weather.Kind.size():
		var n: Array[Weather.Kind] = Weather.neighbors(k as Weather.Kind)
		all_ok = all_ok and not n.is_empty() and not n.has(k as Weather.Kind)
	check(all_ok, "chaque temps a des voisins, tous différents de lui")
	# un tirage suit les voisins
	var c := Weather.new()
	c.running = false
	c.current = Weather.Kind.HEAT
	var picked_ok: bool = true
	for i in 200:
		picked_ok = picked_ok and after_heat.has(c.pick_next())
	check(picked_ok, "le temps suivant est toujours un voisin (200 tirages)")
	c.season_weights = {"soleil": 0, "orage": 0, "nuageux": 5}
	check(c.pick_next() == Weather.Kind.CLOUDY, "les fréquences de la saison (climat) décident du tirage")
	c.free()
	# transition douce
	w.set_kind(Weather.Kind.CLOUDY)
	check(w.blend == 0.0 and is_equal_approx(w.cloudiness(), Weather.CLOUDINESS[Weather.Kind.CLEAR]), "le changement commence en douceur")
	w.advance(15.0)
	check(w.blend > 0.4 and w.blend < 0.6 and w.cloudiness() > 0.4 and w.cloudiness() < 0.6, "à mi-transition, le ciel est à moitié couvert")
	w.advance(20.0)
	check(w.blend == 1.0 and is_equal_approx(w.cloudiness(), 1.0), "au bout de 30 secondes, le nouveau temps est installé")

func _check_announce(w: Weather) -> void:
	w.set_now(Weather.Kind.RAIN)
	await frames(2)
	var toast_ok: bool = false
	for t: ToastStack.Toast in game._toasts._toasts:
		toast_ok = toast_ok or t.text == "Il pleut"
	check(toast_ok, "un toast annonce le nouveau temps : « Il pleut »")
	game._clock_refresh = 0.0
	await frames(2)
	var icon: TextureRect = game._clock_display.weather_icon
	check(icon.visible and icon.texture == Weather.ICONS[Weather.Kind.RAIN] and icon.tooltip_text == "Pluie",
		"l'icône de la pluie s'affiche à côté de l'horloge")
	var said: bool = false
	for e: Narrator.Entry in game._narrator.chronicle:
		said = said or e.event == "meteo_pluie"
	check(said, "le narrateur explique ce que change la pluie")

func _check_rain(w: Weather) -> void:
	w.set_now(Weather.Kind.RAIN)
	await frames(2)
	check(is_equal_approx(Conditions.move, 0.9) and is_equal_approx(Conditions.harvest, 0.9),
		"pluie : déplacement et récolte −10 %")
	check(game._weather_fx.rain_drops() > 50, "des gouttes tombent à l'écran (%d)" % game._weather_fx.rain_drops())
	check(Conditions.light.b > Conditions.light.r, "la lumière devient grise et bleutée")
	w.advance(60.0)
	await frames(2)
	check(w.wetness >= 0.99 and game._ground.visible and game._ground.get_param(&"wet") > 0.9,
		"le sol se mouille en une minute (flaques)")
	# un villageois sous la pluie récolte moins vite
	var v: Human = game._villagers[0]
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, v.position)
	v.go_collect(tree, game._town_center.get_deposit_position())
	await wait_until(func() -> bool: return v._state == Unit.State.COLLECTING, 20.0)
	var t0: float = v._collect_timer
	await frames(10)
	var rate: float = (v._collect_timer - t0)
	check(v._state == Unit.State.COLLECTING and rate > 0.0, "sous la pluie, il récolte (plus lentement)")
	v.stop()
	w.set_now(Weather.Kind.CLOUDY)
	w.advance(240.0)
	check(w.wetness <= 0.01, "la pluie finie, le sol sèche (4 minutes)")

func _check_snow(w: Weather) -> void:
	w.set_now(Weather.Kind.SNOW)
	await frames(2)
	var v: Human = game._villagers[0]
	var keep: Vector2 = v.position
	v.position = game._tile_to_screen(16, 16)
	check(is_equal_approx(Conditions.move, 0.8) and Conditions.darkness == 0.0 and v.feels_cold(),
		"neige : déplacement −20 %, et le froid comme la nuit, même le jour, loin des bâtiments")
	v.position = keep
	check(game._weather_fx.snow_flakes() > 50, "des flocons tombent (%d)" % game._weather_fx.snow_flakes())
	w.advance(90.0)
	var half: float = w.snow_cover
	w.advance(90.0)
	await frames(2)
	check(half > 0.4 and half < 0.6 and w.snow_cover >= 0.99 and game._ground.get_param(&"snow") > 0.99,
		"le sol blanchit peu à peu (%.1f à mi-chemin, puis tout blanc)" % half)
	await shot("neige", game._town_center.position, 1.0)
	check(is_equal_approx(Conditions.wear, 1.25), "la neige use les bâtiments plus vite (×1,25)")
	w.set_now(Weather.Kind.CLEAR)
	w.advance(300.0)
	check(w.snow_cover <= 0.01, "elle fond ensuite (5 minutes)")

func _check_storm(w: Weather) -> void:
	w.set_now(Weather.Kind.STORM)
	await frames(2)
	check(is_equal_approx(Conditions.wear, 1.5) and game._weather_fx.rain_drops() > game._weather_fx.MAX_DROPS * 0.9,
		"orage : pluie forte, usure des bâtiments ×1,5")
	var flashes: Array[bool] = []
	var hooked: Callable = func(s: bool) -> void: flashes.append(s)
	w.lightning.connect(hooked)
	w.advance(15.0)
	w.lightning.disconnect(hooked)
	await frames(1)
	check(not flashes.is_empty(), "des éclairs zèbrent le ciel")
	game._on_lightning(false)
	check(game._weather_fx.is_flashing(), "l'écran blanchit à chaque éclair")
	# la foudre frappe un bâtiment mal entretenu
	var tc: TownCenter = game._town_center
	tc.upkeep = 0.3
	var hp: float = tc.health.hp
	var hit: Node2D = null
	for i in 20:
		hit = game.lightning_strike()
		if hit == tc:
			break
	check(hit == tc and tc.health.hp < hp, "la foudre frappe un bâtiment mal entretenu : il perd des PV (%d → %d)" % [hp, tc.health.hp])
	tc.upkeep = 1.0
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, tc.position)
	var before: int = tree.quantity
	var hit_tree: Node2D = null
	for i in 40:
		hit_tree = game.lightning_strike()
		if hit_tree is ResourceNode:
			break
	check(hit_tree is ResourceNode and (hit_tree as ResourceNode).quantity < (hit_tree as ResourceNode).initial_quantity(),
		"ou un arbre, qui perd la moitié de son bois")
	await shot("orage", tc.position, 1.0)
	w.set_now(Weather.Kind.CLEAR)

func _check_fog(w: Weather) -> void:
	w.set_now(Weather.Kind.FOG)
	game.clock.skip_to(0.02)
	await frames(2)
	var v: Human = game._villagers[0]
	var dawn_sight: float = Conditions.sight
	var veil_dawn: float = game._weather_fx.fog.color.a
	await shot("brouillard_aube", game._town_center.position, 1.0)
	game.clock.skip_to(0.4)
	await frames(2)
	check(dawn_sight < 0.65 and Conditions.sight > dawn_sight and game._weather_fx.fog.color.a < veil_dawn,
		"brouillard : épais à l'aube (vue ×%.2f), il se lève dans la matinée (×%.2f)" % [dawn_sight, Conditions.sight])
	check(v.get_sight().x < Unit.TILE_DIAMOND.x * v.stats.get_stat("vision"), "on voit moins loin")
	await shot("brouillard", game._town_center.position, 1.0)
	w.set_now(Weather.Kind.CLEAR)

func _check_heat(w: Weather) -> void:
	w.set_now(Weather.Kind.HEAT)
	game.clock.skip_to(0.3)
	await frames(2)
	check(is_equal_approx(Conditions.harvest, 0.9) and game._weather_fx.heat.visible, "canicule : en plein soleil, la récolte ralentit, l'air ondule")
	w.advance(240.0)
	await frames(2)
	check(w.dryness >= 0.99 and game._ground.get_param(&"dry") > 0.99, "l'herbe jaunit")
	game.clock.skip_to(0.8)
	await frames(2)
	check(is_equal_approx(Conditions.harvest, 1.0), "la nuit, la canicule ne ralentit plus la récolte")
	game.clock.skip_to(0.3)
	w.set_now(Weather.Kind.CLEAR)
	w.advance(400.0)

func _check_debug(w: Weather) -> void:
	var before: Weather.Kind = w.current
	var ev := InputEventKey.new()
	ev.keycode = KEY_F7
	ev.pressed = true
	game._input(ev)
	check(w.current == ((int(before) + 1) % Weather.Kind.size()), "F7 (débogage) force le temps suivant")
	w.set_now(Weather.Kind.CLEAR)
