extends "res://tests/base_test.gd"

## Multi-sélection (#121). Au doigt : le mode « Multi-sélection », ouvert par
## un appui long ; chaque tap ajoute ou retire un personnage ; Tous à
## l'écran, OK (puis un ordre pour tout le groupe) et ✕. À la souris :
## Ctrl+clic ajoute ou retire, Maj+rectangle ajoute.

var a: Human
var b: Human
var soldier: Human

func run() -> void:
	game._narrator_box.close()
	game._touch_mode = true
	cam.zoom = Vector2.ONE
	var base: Vector2i = _free_spot()
	a = game._spawn_villager_at(base.x, base.y)
	b = game._spawn_villager_at(base.x + 2, base.y)
	soldier = game._spawn_villager_at(base.x, base.y + 2, "soldat")
	park_others([a, b, soldier])
	clear_resources_over([a, b, soldier])
	cam.position = b.position
	cam.force_update_scroll()
	await frames(3)
	await _check_long_press()
	_check_toggle_by_tap()
	_check_all_visible()
	await _check_ok_then_order()
	_check_cancel()
	game._touch_mode = false
	_check_ctrl_click()
	_check_shift_rect()

## Un point sans personne autour : les villageois du départ circulent, un tap
## près de l'un d'eux le ferait entrer dans le groupe.
func _empty_point_near(from: Vector2) -> Vector2:
	for offset: Vector2 in [Vector2(250, 80), Vector2(-250, 80), Vector2(250, -80), Vector2(-250, -80),
			Vector2(400, 0), Vector2(-400, 0), Vector2(0, 250)]:
		var p: Vector2 = from + offset
		if game._nearest_own_unit(p) == null and game._building_at(p) == null:
			return p
	return from + Vector2(250, 80)

func _free_spot() -> Vector2i:
	for r: int in range(4, 9):
		for dx: int in range(-r, r + 1):
			var t: Vector2i = game.TC_TILE + Vector2i(dx, r)
			var free: bool = true
			for ox: int in range(-1, 4):
				for oy: int in range(-1, 4):
					if game._occupied_tiles.has(t + Vector2i(ox, oy)) \
							or not IsoUtils.in_bounds(t + Vector2i(ox, oy), Vector2i(game.MAP_W, game.MAP_H)):
						free = false
			if free:
				return t
	return game.TC_TILE + Vector2i(0, 5)

func _sel() -> Array[Human]:
	return game._selected_units

func _screen(world: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * world

func _touch(world: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = _screen(world)
	e.pressed = pressed
	game._unhandled_input(e)

# --- Appui long : le mode s'ouvre ----------------------------------------------------------
func _check_long_press() -> void:
	# un appui long dans le vide n'ouvre rien
	var empty: Vector2 = b.position + Vector2(200.0, 60.0)
	check(not game.start_multi_select(empty) and not game.is_multi_selecting(),
		"un appui long dans le vide n'ouvre pas le mode")
	# un appui long d'une demi-seconde sur un personnage
	_touch(a.position + Vector2(0, -20), true)
	game._touch_start_ms -= game.LONG_PRESS_MS + 50
	_touch(a.position + Vector2(0, -20), false)
	await frames(1)
	check(game.is_multi_selecting() and _sel() == [a], "un appui long sur un villageois ouvre le mode, il est choisi")
	check(game._multi_bar.visible and game._multi_bar.get_label_text() == "Multi-sélection · 1 personnage",
		"le bandeau en haut : « %s »" % game._multi_bar.get_label_text())
	check(game._multi_bar._all.text == "Tous à l'écran" and game._multi_bar._ok.text == "OK"
		and game._multi_bar._close.text == "✕", "ses boutons : Tous à l'écran, OK, ✕")
	check(game.help_text().contains("l'ajouter ou le retirer"), "l'aide : « %s »" % game.help_text())

# --- Chaque tap ajoute ou retire --------------------------------------------------------
func _check_toggle_by_tap() -> void:
	game._handle_tap(b.position + Vector2(0, -20))
	game._handle_tap(soldier.position + Vector2(0, -20))
	game._refresh_multi_bar()
	check(_sel().size() == 3 and _sel().has(b) and _sel().has(soldier)
		and game._multi_bar.get_label_text() == "Multi-sélection · 3 personnages",
		"chaque tap sur un personnage l'ajoute (« %s »)" % game._multi_bar.get_label_text())
	game._handle_tap(b.position + Vector2(0, -20))
	check(_sel().size() == 2 and not _sel().has(b) and not b.is_selected, "un nouveau tap le retire")
	var a_pos: Vector2 = a.position
	game._handle_tap(_empty_point_near(a.position))
	check(_sel().size() == 2 and not a._moving and a.position.distance_to(a_pos) < 1.0,
		"un tap ailleurs ne fait rien : ni ordre, ni changement")
	game._layout_left_panels()
	check(game._selection_panel.visible and game._selection_panel._group_label.text == "1 villageois · 1 soldat",
		"la fiche montre le groupe par classe (« %s »)" % game._selection_panel._group_label.text)

# --- Tous à l'écran ---------------------------------------------------------------------
func _check_all_visible() -> void:
	game._multi_bar._all.pressed.emit()
	var view: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	var visible_count: int = 0
	for v: Human in game._villagers:
		if view.has_point(v.position):
			visible_count += 1
	check(_sel().size() == visible_count and _sel().has(b) and game.is_multi_selecting(),
		"Tous à l'écran : les %d personnages visibles, le mode reste ouvert" % visible_count)

# --- OK, puis l'ordre au groupe ---------------------------------------------------------
func _check_ok_then_order() -> void:
	game._deselect_all()
	for v: Human in [a, b, soldier]:
		v.set_selected(true)
	game._multi_bar._ok.pressed.emit()
	check(not game.is_multi_selecting() and not game._multi_bar.visible and _sel().size() == 3,
		"OK : le mode se ferme, la sélection reste")
	check(game.sheet_open(), "la fiche du groupe s'ouvre, avec le menu « Construire »")
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, a.position)
	game._handle_tap(tree.position + Vector2(0, -20))
	check(_sel().size() == 3 and not game.sheet_open() and a._state != Unit.State.GOING_TO_RES,
		"un premier tap ferme la fiche, sans ordre")
	game._handle_tap(tree.position + Vector2(0, -20))
	await frames(1)
	# le soldat : couper du bois n'est pas son métier, on confirme d'abord
	check(a._state == Unit.State.GOING_TO_RES and b._state == Unit.State.GOING_TO_RES
		and soldier._state != Unit.State.GOING_TO_RES and game.off_class_dialog.visible,
		"le tap suivant sur un arbre envoie les villageois couper le bois ; pour le soldat, une question")
	game.off_class_dialog.confirmed.emit()
	game.off_class_dialog.hide()
	await frames(1)
	check(soldier._state == Unit.State.GOING_TO_RES and _sel().is_empty(),
		"« Oui, quand même » : le soldat y va aussi, la sélection se vide")
	for v: Human in [a, b, soldier]:
		v.stop()

# --- ✕ ----------------------------------------------------------------------------------
func _check_cancel() -> void:
	game._deselect_all()
	check(game.start_multi_select(b.position + Vector2(0, -20)), "le mode se rouvre")
	game._handle_tap(a.position + Vector2(0, -20))
	game._multi_bar._close.pressed.emit()
	check(not game.is_multi_selecting() and _sel().is_empty() and not a.is_selected,
		"✕ : le mode se ferme et tout est désélectionné")
	# le ✕ de la fiche ferme aussi le mode
	game.start_multi_select(b.position + Vector2(0, -20))
	game._selection_panel._close.pressed.emit()
	check(not game.is_multi_selecting() and _sel().is_empty(), "le ✕ de la fiche ferme aussi le mode")

# --- Souris : Ctrl+clic -----------------------------------------------------------------
func _click(world: Vector2, ctrl: bool = false, shift: bool = false, to: Vector2 = Vector2.INF) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = _screen(world)
	e.pressed = true
	e.ctrl_pressed = ctrl
	e.shift_pressed = shift
	game._unhandled_input(e)
	var r := InputEventMouseButton.new()
	r.button_index = MOUSE_BUTTON_LEFT
	r.position = _screen(to if to != Vector2.INF else world)
	r.pressed = false
	r.ctrl_pressed = ctrl
	r.shift_pressed = shift
	game._unhandled_input(r)

func _check_ctrl_click() -> void:
	game._deselect_all()
	_click(a.position + Vector2(0, -20))
	_click(b.position + Vector2(0, -20), true)
	check(_sel().size() == 2 and _sel().has(a) and _sel().has(b), "Ctrl+clic sur un autre personnage : il s'ajoute")
	_click(a.position + Vector2(0, -20), true)
	check(_sel() == [b], "Ctrl+clic sur un personnage sélectionné : il est retiré")
	_click(b.position + Vector2(0, -20))
	check(_sel() == [b], "un clic simple remplace toujours la sélection")
	check(game.help_text().contains("Ctrl+clic"), "l'aide à la souris parle du Ctrl+clic")

# --- Souris : Maj+rectangle -------------------------------------------------------------
func _check_shift_rect() -> void:
	game._deselect_all()
	_click(a.position + Vector2(0, -20))
	# un rectangle autour du soldat seul
	var p1: Vector2 = soldier.position + Vector2(-30, -60)
	var p2: Vector2 = soldier.position + Vector2(30, 10)
	_click(p1, false, true, p2)
	check(_sel().size() == 2 and _sel().has(a) and _sel().has(soldier), "Maj+rectangle : le soldat s'ajoute au villageois")
	_click(p1, false, false, p2)
	check(_sel() == [soldier], "un rectangle sans Maj remplace la sélection")
	game._deselect_all()
	check(game.help_text().contains("Maj : ajouter"), "l'aide à la souris parle de Maj+rectangle")
