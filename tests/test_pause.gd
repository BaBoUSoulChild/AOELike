extends "res://tests/base_test.gd"

## La pause (#146) : le menu de la partie, la touche P, Échap et le bouton
## « Pause » arrêtent le jeu ; rien ne bouge pendant la pause (personnages,
## production, calendrier, vagues) ; l'encyclopédie et la chronique restent
## ouvertes ; on ne donne pas d'ordre.

## En Survie : les vagues doivent s'arrêter aussi.
func wants_mode() -> String:
	return "survie"

func run() -> void:
	game._narrator_box.close()
	_check_start()
	await _check_nothing_moves()
	await _check_keys()
	await _check_menu()
	await _check_panels()
	await _check_no_orders()
	_check_end_screen()
	_check_texts()

func _key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	Input.parse_input_event(e)

# --- Au départ ---------------------------------------------------------------------
func _check_start() -> void:
	check(not game.is_paused() and not get_tree().paused, "la partie commence sans pause")
	var b: Button = game.get_pause_button()
	check(b != null and b.visible and b.text.contains("Pause"), "le bouton « Pause » est visible, à la souris comme au doigt")
	check(not game.get_pause_banner().visible, "pas de bandeau hors de la pause")

# --- Rien ne bouge pendant la pause ---------------------------------------------------
func _check_nothing_moves() -> void:
	var v: Human = game._villagers[0]
	v.order_move(v.position + Vector2(400.0, 0.0))
	game._food = 500
	game._wood = 500
	game.produce("villageois", game._town_center)
	await frames(10)
	game.set_paused(true)
	await frames(2)
	check(game.is_paused() and get_tree().paused, "set_paused(true) arrête le jeu")
	check(game.get_pause_banner().visible, "le bandeau « Pause » s'affiche")
	check(game.get_pause_button().text.contains("Reprendre"), "le bouton devient « Reprendre »")
	var pos: Vector2 = v.position
	var left: float = game._town_center.get_time_left()
	var clock_t: float = game.clock.elapsed
	var raid_t: float = game.raids.time_to_next()
	var queue: int = game._town_center.get_queue().size()
	var pop: int = game._villagers.size()
	await frames(90)
	check(v.position == pos, "le personnage ne bouge plus")
	check(is_equal_approx(game._town_center.get_time_left(), left) and game._town_center.get_queue().size() == queue
		and game._villagers.size() == pop, "la production s'arrête")
	check(game.clock.elapsed == clock_t, "le calendrier s'arrête")
	check(game.raids.time_to_next() == raid_t, "la prochaine vague attend")
	game.set_paused(false)
	await frames(30)
	check(not game.is_paused() and not game.get_pause_banner().visible, "set_paused(false) relance le jeu")
	check(v.position != pos, "le personnage repart")
	check(game._town_center.get_time_left() < left, "la production reprend")
	check(game.clock.elapsed > clock_t and game.raids.time_to_next() < raid_t, "le calendrier et les vagues reprennent")

# --- P et Échap ---------------------------------------------------------------------
func _check_keys() -> void:
	_key(KEY_P)
	await frames(3)
	check(game.is_paused(), "la touche P met en pause")
	_key(KEY_P)
	await frames(3)
	check(not game.is_paused(), "P encore : le jeu reprend")
	_key(KEY_ESCAPE)
	await frames(3)
	check(game.is_paused(), "Échap met en pause")
	_key(KEY_ESCAPE)
	await frames(3)
	check(not game.is_paused(), "Échap encore : le jeu reprend")
	# Échap pendant la pose d'un chantier : il annule la pose, sans pause
	game._wood = 500
	game.start_placement("maison")
	await frames(2)
	_key(KEY_ESCAPE)
	await frames(3)
	check(game._placing == "" and not game.is_paused(), "Échap pendant une pose : la pose est annulée, pas de pause")
	# le bouton
	game.get_pause_button().pressed.emit()
	await frames(2)
	check(game.is_paused(), "le bouton « Pause » met en pause")
	game.get_pause_button().pressed.emit()
	await frames(2)
	check(not game.is_paused(), "le bouton « Reprendre » relance")

# --- Le menu ------------------------------------------------------------------------
func _check_menu() -> void:
	var menu: GameMenu = game._game_menu
	menu.open()
	await frames(2)
	check(game.is_paused(), "ouvrir le menu met le jeu en pause")
	check(not game.get_pause_banner().visible, "le menu ouvert suffit : pas de bandeau par-dessus")
	check(menu.process_mode == Node.PROCESS_MODE_ALWAYS, "le menu reste utilisable pendant la pause")
	menu.resume_button.pressed.emit()
	await frames(2)
	check(not game.is_paused() and not menu.visible, "« Reprendre » ferme le menu et relance le jeu")
	menu.open()
	await frames(2)
	_key(KEY_P)
	await frames(3)
	check(not menu.visible and not game.is_paused(), "P, menu ouvert : le menu se ferme et le jeu reprend")
	game.set_paused(true)
	menu.open()
	menu.close()
	await frames(2)
	check(not game.is_paused(), "fermer le menu relance le jeu")

# --- L'encyclopédie et la chronique -----------------------------------------------------
func _check_panels() -> void:
	game.set_paused(true)
	for b: Control in [game._encyclopedia_button, game._chronicle_button, game._back_button, game.get_pause_button()]:
		check(b.can_process(), "« %s » répond pendant la pause" % (b as Button).text)
	# recette : le bandeau passait sous la fiche et le menu Construire
	var banner: PauseBanner = game.get_pause_banner()
	var later: Array[String] = []
	for c: Node in banner.get_parent().get_children():
		if c.get_index() > banner.get_index() and c is CanvasItem and (c as CanvasItem).visible:
			later.append(c.name)
	check(banner.visible and later.is_empty(), "le bandeau par-dessus les fiches et les menus (%s)" % ", ".join(later))
	game._encyclopedia_button.pressed.emit()
	await frames(2)
	check(game._encyclopedia.visible and game._encyclopedia.can_process(), "l'encyclopédie s'ouvre pendant la pause")
	check(not banner.visible, "l'encyclopédie ouverte : le bandeau s'efface derrière elle")
	_key(KEY_ESCAPE)
	await frames(3)
	check(not game._encyclopedia.visible and game.is_paused(), "Échap ferme l'encyclopédie, la pause reste")
	game._chronicle_button.pressed.emit()
	await frames(2)
	check(game._chronicle.visible and game._chronicle.can_process(), "la chronique s'ouvre pendant la pause")
	game._chronicle.close()
	await frames(2)
	check(get_tree().paused and game.is_paused() and game.get_pause_banner().visible,
		"la chronique refermée, la pause reste")
	game.set_paused(false)
	await frames(2)
	game._encyclopedia_button.pressed.emit()
	check(get_tree().paused and not game.is_paused() and not game.get_pause_banner().visible,
		"hors de la pause, l'encyclopédie arrête toujours le jeu pendant la lecture, sans bandeau")
	game._encyclopedia.close()
	check(not get_tree().paused, "refermée, le jeu repart")

# --- Pas d'ordre pendant la pause --------------------------------------------------------
func _check_no_orders() -> void:
	game.set_paused(true)
	check(not game.can_process(), "le jeu ne reçoit plus les clics : pas d'ordre pendant la pause")
	check(not cam.can_process(), "la caméra attend aussi")
	game.set_paused(false)
	check(game.can_process(), "après la pause, les ordres reviennent")

# --- La fin de partie ----------------------------------------------------------------
func _check_end_screen() -> void:
	game.end_game(false, "test")
	check(get_tree().paused and not game.is_paused(), "l'écran de fin arrête le jeu, sans le bandeau de pause")
	game.set_paused(false)
	check(get_tree().paused, "on ne relance pas un jeu fini")
	check(not game.get_pause_banner().visible, "pas de bandeau sur l'écran de fin")
	get_tree().paused = false

# --- Les textes ----------------------------------------------------------------------
func _check_texts() -> void:
	check(Encyclopedia.source("commandes").contains("Pause"), "l'encyclopédie (« Les commandes ») parle de la pause")
