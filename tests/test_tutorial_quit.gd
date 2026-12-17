extends "res://tests/base_test.gd"

## Le tutoriel (#149) : « Passer l'étape » et « Quitter le tutoriel » à tout
## moment ; quitté, la partie continue et le narrateur reparle ; l'écran
## titre propose « Apprendre à jouer », mis en avant au premier lancement.

func wants_mode() -> String:
	return "tutoriel"

var tuto: Tutorial

func run() -> void:
	tuto = game.tutorial
	await _check_skip()
	await _check_quit()
	await _check_title_screen()

func _check_skip() -> void:
	check(tuto.current() == "baies", "le tutoriel commence par les baies")
	tuto.skip_button.pressed.emit()
	await frames(2)
	check(tuto.current() == "villageois" and tuto.get_progress() == "2 / 6", "« Passer l'étape » : étape 2 / 6")
	check(game._toasts.find_toast("Étape réussie : cueillir des baies") != null, "un toast marque le passage")
	check(game.narrate("debut") == null, "le narrateur se tait hors des étapes")

func _check_quit() -> void:
	tuto.quit_button.pressed.emit()
	await frames(2)
	check(not tuto.active and not tuto.visible and not tuto.pointer.is_pointing(), "« Quitter le tutoriel » : le cadre et la flèche disparaissent")
	check(not game.game_over, "la partie continue")
	check(game._toasts.find_toast("Tutoriel quitté : la partie continue") != null, "un toast le dit")
	check(game.narrate("debut") != null, "le narrateur reparle")
	game._on_produce_pressed()
	await wait_until(func() -> bool: return game._villagers.size() >= 4, 10.0)
	check(tuto.current() == "", "les étapes ne se valident plus")

func _check_title_screen() -> void:
	var keep: bool = Settings.tutorial_offered
	Settings.tutorial_offered = false
	var title: Control = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(title)
	await frames(2)
	check(title.tutorial_button != null and title.tutorial_button.text == "Apprendre à jouer", "l'écran titre propose « Apprendre à jouer »")
	check(title.tutorial_offer.visible, "au premier lancement, une phrase le propose")
	check(Settings.tutorial_offered, "proposé une fois : c'est retenu")
	check(title.tutorial_button.get_meta("principal", false) and not title._play_button.get_meta("principal", true),
		"au premier lancement, « Apprendre à jouer » est doré, « Jouer » cerclé d'or (#178)")
	title.queue_free()
	await frames(1)
	var again: Control = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(again)
	await frames(2)
	check(not again.tutorial_offer.visible and again.tutorial_button.visible, "au lancement suivant, le bouton reste, sans la phrase")
	check(again._play_button.get_meta("principal", false) and not again.tutorial_button.get_meta("principal", true),
		"ensuite, « Jouer » est le bouton doré (#178)")
	again.queue_free()
	Settings.tutorial_offered = keep
	await frames(1)
