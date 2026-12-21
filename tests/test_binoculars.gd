extends "res://tests/base_test.gd"

## Les jumelles (demande du PO, 19/12) : au bout du bandeau des ressources,
## le bouton jumelles donne le nombre total de personnages (21/12) ; un clic déroule en dessous
## une ligne par métier (inactifs, villageois, artisans, soldats, chevaliers)
## avec son nombre ; un clic sur une ligne sélectionne le personnage suivant
## de ce métier et centre la vue sur lui, puis le suivant, et revient au
## premier. Un nouveau clic sur les jumelles, ou Échap, replie la liste.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	_check_button()
	await _check_open()
	await _check_cycle()
	await _check_close()
	_check_texts()

func _add(class_id: String, offset: Vector2) -> Human:
	var h: Human = game._make_human(class_id)
	h.position = tc.position + offset
	game._units_container.add_child(h)
	game._villagers.append(h)
	return h

func _key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	Input.parse_input_event(e)

# --- Le bouton ---------------------------------------------------------------------
func _check_button() -> void:
	var b: Button = game._scout_button
	check(b != null and b.visible and b.icon == game.ICON_BINOCULARS, "les jumelles sont au bout du bandeau des ressources")
	check(not b.disabled, "elles répondent même sans inactif")
	check(not game.is_scout_open(), "au départ, la liste est repliée")

# --- La liste ------------------------------------------------------------------------
func _check_open() -> void:
	_add("artisan", Vector2(-200.0, 120.0))
	_add("soldat", Vector2(200.0, 120.0))
	_add("soldat", Vector2(260.0, 160.0))
	game._scout_button.toggled.emit(true)
	game._scout_button.set_pressed_no_signal(true)
	await frames(2)
	check(game.is_scout_open(), "un clic sur les jumelles déroule la liste")
	var list: Control = game._scout_list
	var r: Rect2 = game._scout_button.get_global_rect()
	check(list.position.y >= r.end.y, "la liste est sous les jumelles")
	var rows: Dictionary = game._scout_rows
	check((rows["villageois"] as Button).text == "Villageois : 3", "trois villageois (%s)" % (rows["villageois"] as Button).text)
	check((rows["artisan"] as Button).text == "Artisans : 1", "un artisan")
	check((rows["soldat"] as Button).text == "Soldats : 2", "deux soldats")
	check((rows["chevalier"] as Button).visible and (rows["chevalier"] as Button).disabled,
		"pas de chevalier : la ligne reste, grisée")
	check((rows["inactifs"] as Button).visible, "la ligne des inactifs vient en premier")
	check((rows["artisan"] as Button).icon == game._portrait("artisan"), "chaque ligne a le portrait du métier")
	# le chiffre des jumelles : tous les personnages, pas seulement les inactifs (21/12)
	await wait_until(func() -> bool: return false, game.IDLE_REFRESH + 0.1)
	check(game.scout_total() == 6 and game._scout_button.text == "6",
		"les jumelles donnent le total : 3 villageois, 1 artisan, 2 soldats (%s)" % game._scout_button.text)

# --- Le défilement -------------------------------------------------------------------
func _check_cycle() -> void:
	var soldiers: Array[Human] = game.units_of_class("soldat")
	cam.position = tc.position + Vector2(900.0, 500.0)
	(game._scout_rows["soldat"] as Button).pressed.emit()
	await frames(2)
	check(game._selected_units == [soldiers[0]], "un clic sur « Soldats » sélectionne le premier soldat")
	check(game.is_gliding(), "la vue glisse vers lui")
	await wait_until(func() -> bool: return not game.is_gliding(), 1.5)
	check(cam.position.distance_to(game.clamp_camera(soldiers[0].position)) < 12.0, "la vue est centrée sur lui (%.0f px)" % cam.position.distance_to(game.clamp_camera(soldiers[0].position)))
	(game._scout_rows["soldat"] as Button).pressed.emit()
	await frames(2)
	check(game._selected_units == [soldiers[1]], "le clic suivant passe au deuxième soldat")
	(game._scout_rows["soldat"] as Button).pressed.emit()
	await frames(2)
	check(game._selected_units == [soldiers[0]], "puis revient au premier")
	(game._scout_rows["artisan"] as Button).pressed.emit()
	await frames(2)
	var a: Human = game.units_of_class("artisan")[0]
	check(game._selected_units == [a], "« Artisans » trouve l'artisan")
	check(game.is_scout_open(), "la liste reste ouverte pour défiler")
	check(game.select_next_of_class("chevalier") == null, "sans chevalier, rien ne se passe")
	# un personnage à l'abri ne se sélectionne pas : on passe au suivant
	soldiers[1].visible = false
	check(game.select_next_of_class("soldat") == soldiers[0] and game.select_next_of_class("soldat") == soldiers[0],
		"un soldat qu'on ne peut pas prendre est sauté")
	soldiers[1].visible = true
	# le compte suit le village
	_add("chevalier", Vector2(0.0, 220.0))
	await wait_until(func() -> bool: return false, game.IDLE_REFRESH + 0.1)
	check((game._scout_rows["chevalier"] as Button).text == "Chevaliers : 1" \
		and not (game._scout_rows["chevalier"] as Button).disabled, "un chevalier arrive : la ligne s'allume")

# --- Replier -----------------------------------------------------------------------
func _check_close() -> void:
	await shot("liste", tc.position, 1.0)
	_key(KEY_ESCAPE)
	await frames(3)
	check(not game.is_scout_open(), "Échap replie la liste")
	check(not game.is_paused(), "sans mettre le jeu en pause")
	check(not game._scout_button.button_pressed, "les jumelles se relèvent")
	game._scout_button.toggled.emit(true)
	await frames(1)
	game._scout_button.toggled.emit(false)
	await frames(1)
	check(not game.is_scout_open(), "un second clic sur les jumelles replie aussi")

# --- Les textes -------------------------------------------------------------------------
func _check_texts() -> void:
	check(Encyclopedia.source("commandes").contains("jumelles"), "« Les commandes » présentent les jumelles")
	check(Encyclopedia.source("villageois").contains("jumelles"), "l'article « Le villageois » parle des jumelles")
