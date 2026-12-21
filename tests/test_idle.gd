extends "res://tests/base_test.gd"

## Les villageois inactifs (#147) : un bouton au bout du bandeau des
## ressources compte les villageois et les artisans sans rien à faire (ni
## récolte, ni chantier, ni déplacement, ni repos) ; un clic, ou la touche
## virgule, sélectionne le suivant et centre la vue sur lui ; grisé à 0.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	await _check_count()
	await _check_select()
	await _check_not_idle()
	await _check_narrator()
	_check_texts()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	Input.parse_input_event(e)

func _wait_count(n: int) -> bool:
	return await wait_until(func() -> bool: return game.idle_count() == n, game.IDLE_DELAY + 2.0)

# --- Le comptage -----------------------------------------------------------------------
func _check_count() -> void:
	var b: Button = game.get_idle_button()
	check(b != null, "la liste des jumelles a une ligne des inactifs")
	check(game._scout_button.visible, "les jumelles sont au bout du bandeau des ressources")
	game.set_scout_open(true)
	check(await _wait_count(3), "au départ, les trois villageois attendent : 3 inactifs (%d)" % game.idle_count())
	await wait_until(func() -> bool: return false, game.IDLE_REFRESH + 0.1)
	check(game._scout_button.text == "3", "les jumelles affichent 3 : trois personnages en tout")
	check(b.text == "Inactifs : 3" and not b.disabled, "la ligne des inactifs affiche 3 et répond (%s)" % b.text)
	var v: Human = game._villagers[0]
	v.go_collect(nearest_resource(ResourceNode.Type.WOOD, tc.position), tc.get_deposit_position())
	check(await _wait_count(2), "un villageois envoyé couper du bois ne compte plus (%d)" % game.idle_count())
	# un villageois qui vient de s'arrêter ne compte qu'après un court délai
	var w: Human = game._villagers[1]
	w.order_move(w.position + Vector2(60.0, 0.0))
	await frames(2)
	check(game.idle_count() == 1, "un villageois qui marche ne compte pas")
	await wait_until(func() -> bool: return w.is_idle(), 10.0)
	await frames(3)
	check(game.idle_count() == 1, "arrivé, il ne compte pas tout de suite (délai de %.0f s)" % game.IDLE_DELAY)
	check(await _wait_count(2), "puis il compte")

# --- La sélection et le centrage ---------------------------------------------------------
func _check_select() -> void:
	var idle: Array[Human] = game.idle_villagers()
	cam.position = tc.position + Vector2(900.0, 500.0)
	var first: Human = game.select_next_idle()
	check(first != null and idle.has(first), "un clic sélectionne un villageois inactif")
	check(game._selected_units == [first], "lui seul est sélectionné")
	var start: Vector2 = cam.position
	check(cam.position == start and game.is_gliding(), "la vue part vers lui sans sauter (#171)")
	await frames(3)
	check(cam.position != start and cam.position.distance_to(first.position) > 2.0, "elle glisse")
	await wait_until(func() -> bool: return not game.is_gliding(), 1.5)
	check(cam.position.distance_to(first.position) < 2.0, "en 0,6 s, la vue est centrée sur lui")
	# la joueuse bouge la vue pendant le glissement : elle reprend la main
	game.glide_camera(tc.position + Vector2(900.0, 500.0))
	await frames(2)
	cam.position += Vector2(5.0, 0.0)
	await frames(2)
	check(not game.is_gliding(), "bouger la vue arrête le glissement")
	var second: Human = game.select_next_idle()
	check(second != null and second != first and idle.has(second), "le clic suivant passe au suivant")
	var third: Human = game.select_next_idle()
	check(third == first, "puis revient au premier")
	_key(KEY_COMMA)
	await frames(3)
	check(game._selected_units == [second], "la touche virgule fait de même")
	game.get_idle_button().pressed.emit()
	await frames(2)
	check(game._selected_units == [first], "la ligne des inactifs aussi")

# --- Ce qui n'est pas inactif ----------------------------------------------------------------
func _check_not_idle() -> void:
	var v: Human = game._villagers[1]
	v.start_rest()
	# sans les jauges de la vie (tests), le repos finit à l'image suivante
	check(not game.is_idle_now(v), "un villageois qui se repose n'est pas inactif")
	v.stop()
	var s: Human = game._make_human("soldat")
	s.position = tc.position + Vector2(200.0, 120.0)
	game._units_container.add_child(s)
	game._villagers.append(s)
	await frames(2)
	check(not game.is_idle_now(s), "un soldat arrêté n'est pas un villageois inactif")
	var a: Human = game._make_human("artisan")
	a.position = tc.position + Vector2(-200.0, 120.0)
	game._units_container.add_child(a)
	game._villagers.append(a)
	await frames(2)
	check(game.is_idle_now(a), "un artisan sans ordre est compté")
	# tout le monde au travail : grisé
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, tc.position)
	for h: Human in game._villagers:
		if h != s:
			h.go_collect(tree, tc.get_deposit_position())
	check(await _wait_count(0), "tout le monde au travail : 0 inactif")
	await wait_until(func() -> bool: return false, game.IDLE_REFRESH + 0.1)
	check(game.get_idle_button().disabled and game.get_idle_button().text == "Inactifs : 0" \
		and game._scout_button.text == str(game.scout_total()), "la ligne est grisée à 0, les jumelles gardent le total")
	check(game.select_next_idle() == null, "un clic sur le bouton grisé ne fait rien")

# --- Le narrateur ----------------------------------------------------------------------
func _check_narrator() -> void:
	check(_told("villageois_inactif") == null, "pas de récit pendant les premières secondes : tous attendent au départ")
	game._clock = maxf(game._clock, game.IDLE_TELL_AFTER)
	var v: Human = game._villagers[0]
	v.stop()
	await wait_until(func() -> bool: return _told("villageois_inactif") != null, game.IDLE_DELAY + 2.0)
	var e: Narrator.Entry = _told("villageois_inactif")
	check(e != null and e.text.contains("virgule"), "la première fois, le narrateur présente le bouton")

# --- Les textes -------------------------------------------------------------------------
func _check_texts() -> void:
	check(Encyclopedia.source("villageois").contains("inactif"), "l'article « Le villageois » parle des inactifs")
	check(Encyclopedia.source("commandes").contains("virgule"), "« Les commandes » donnent la touche virgule")
