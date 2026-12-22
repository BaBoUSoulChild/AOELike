extends "res://tests/base_test.gd"

## Le mode Village paisible (#145) : pas de vagues ; un objectif affiché en
## haut de l'écran avec sa progression (20 habitants, 3 maisons et une
## ferme) ; la victoire quand il est atteint ; la défaite si la Maison commune
## tombe. Et le choix du mode à l'écran titre.

func wants_mode() -> String:
	return "paisible"

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	_check_rules()
	_check_start()
	await _check_progress()
	await _check_defeat()
	await _check_title_screen()
	_check_texts()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _plain(text: String) -> String:
	return text.replace(Encyclopedia.NBSP, " ").replace(" ", " ")

func _goal() -> String:
	game._update_goal()
	return _plain(game._goal_label.text)

func _build(type_id: String) -> Building:
	game._wood = 2000
	var tile: Vector2i = free_site(type_id, game.TC_TILE + Vector2i(5, 5))
	var b: Building = game.place_building(type_id, tile)
	b.add_work(null, b.work_needed, 1.0)
	game._on_building_completed(b, game._villagers[0])
	return b

# --- Les règles ---------------------------------------------------------------------
func _check_rules() -> void:
	check(GameModes.target("habitants") == 20 and GameModes.target("maisons") == 3 and GameModes.target("fermes") == 1,
		"objectif paisible : 20 habitants, 3 maisons et une ferme (décision du PO)")
	check(GameModes.goal_text() == "20 habitants, 3 maisons et 1 ferme", "l'objectif s'écrit en mots")
	check(GameModes.ids() == ["histoire", "survie", "conquete", "paisible", "cataclysme"], "cinq modes : Histoire, Survie, Conquête (#80), Village paisible et Cataclysme")
	check(GameModes.phrase_of("survie") != "" and GameModes.phrase_of("paisible") != "", "chaque mode a sa phrase")

# --- Le départ ------------------------------------------------------------------------
func _check_start() -> void:
	check(game.mode == "paisible" and game.raids == null, "pas de vagues en Village paisible")
	var text: String = _goal()
	check(game._goal_label.visible and text.contains("3/20 habitants") and text.contains("0/3 maisons")
		and text.contains("0/1 ferme"), "l'objectif et sa progression en haut de l'écran (%s)" % text)
	check(_told("objectif_paisible") == null, "le narrateur laisse d'abord lire son mot d'accueil")

# --- La progression et la victoire ----------------------------------------------------
func _check_progress() -> void:
	await wait_until(func() -> bool: return _told("objectif_paisible") != null, game.GOAL_TELL_DELAY + 5.0)
	var told: Narrator.Entry = _told("objectif_paisible")
	check(told != null and told.text.contains("20 habitants"), "puis il explique l'objectif")
	park_others([])
	_build("maison")
	await frames(2)
	check(_goal().contains("1/3 maisons"), "une maison terminée compte")
	var site: Building = game.place_building("maison", free_site("maison", game.TC_TILE + Vector2i(-6, 5)))
	check(_goal().contains("1/3 maisons"), "un chantier ne compte pas")
	game.cancel_site(site)
	_build("maison")
	_build("maison")
	_build("ferme")
	await frames(2)
	var text: String = _goal()
	check(text.contains("3/3 maisons") and text.contains("1/1 ferme"), "maisons et ferme atteintes (%s)" % text)
	check(_told("objectif_partie") != null, "le narrateur salue chaque partie atteinte")
	check(not game.game_over, "pas de victoire sans les 20 habitants")
	while game._villagers.size() < 20:
		game._spawn_villager_at(game.TC_TILE.x + 4, game.TC_TILE.y + 4)
	await frames(2)
	game._update_goal()
	await frames(2)
	check(game.game_over and game.victory, "l'objectif atteint : victoire")
	var end: EndScreen = game.get_end_screen()
	check(end.visible and _plain(end.title_label.text) == "Victoire !" and _plain(end.reason_label.text).contains("20 habitants"),
		"l'écran de fin dit la victoire et l'objectif atteint")
	check(_plain(end.summary_label.text).contains("Mode : Village paisible") and _plain(end.summary_label.text).contains("Bâtiments construits : 4"),
		"le bilan donne le mode et les bâtiments construits")
	check(not _plain(end.summary_label.text).contains("Vagues"), "pas de vagues dans le bilan paisible")
	get_tree().paused = false

# --- La défaite -----------------------------------------------------------------------
func _check_defeat() -> void:
	game.game_over = false
	game.victory = false
	game.get_end_screen().visible = false
	tc.health.kill()
	await frames(2)
	check(game.game_over and not game.victory and _plain(game.get_end_screen().title_label.text) == "Défaite",
		"la Maison commune tombée (meutes, usure) : défaite")
	get_tree().paused = false

# --- L'écran titre ---------------------------------------------------------------------
func _check_title_screen() -> void:
	var keep: String = Settings.mode
	var title: Control = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(title)
	await frames(2)
	var buttons: Dictionary = title.mode_buttons
	check(buttons.has("survie") and buttons.has("conquete") and buttons.has("paisible"), "l'écran titre propose les trois modes avant « Jouer »")
	(buttons["paisible"] as Button).pressed.emit()
	await frames(1)
	check(Settings.mode == "paisible" and (buttons["paisible"] as Button).button_pressed
		and not (buttons["survie"] as Button).button_pressed, "choisir Village paisible le garde pour la partie")
	check(_plain(title.mode_help.text) == _plain(GameModes.phrase_of("paisible")), "une phrase explique le mode choisi")
	(buttons["survie"] as Button).pressed.emit()
	await frames(1)
	check(Settings.mode == "survie" and _plain(title.mode_help.text) == _plain(GameModes.phrase_of("survie")),
		"et Survie de même")
	title.queue_free()
	Settings.set_mode(keep)
	await frames(1)

# --- Les textes -----------------------------------------------------------------------
func _check_texts() -> void:
	check(Encyclopedia.has_article("modes-de-jeu") and Encyclopedia.unknown_values("modes-de-jeu").is_empty(),
		"l'article « Les modes de jeu » existe et tous ses chiffres sont connus")
