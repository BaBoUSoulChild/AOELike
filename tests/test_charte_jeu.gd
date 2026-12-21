extends "res://tests/base_test.gd"

## La charte graphique dans les écrans de la partie (§ 12.7) : les éléments
## redessinés passent par `Charte` (polices, couleurs, voile ou parchemin).
## Avec `--shots`, une capture de chacun pour la recette.

func run() -> void:
	_check_helpers()
	await _check_hud()
	await _check_map_panels()
	await _check_windows()
	await _check_end_screen()

func _check_helpers() -> void:
	var veil: StyleBoxFlat = Charte.veil_box()
	check(veil.bg_color.is_equal_approx(Color(Charte.VOILE, 0.86)), "le voile des éléments posés sur la carte est prune, jamais noir")
	var paper: StyleBoxFlat = Charte.parchment_box()
	check(paper.bg_color.r > 0.9 and paper.border_color == Charte.BOIS, "le parchemin des grandes fenêtres est crème, bordé de bois")
	var rule: TextureRect = Charte.rule(200, 14)
	check(rule.texture != null and rule.texture.get_width() == 200, "le filet d'or se pose sous un titre")
	rule.free()

func _check_hud() -> void:
	var layer: CanvasLayer = game.get_node("UILayer")
	var bare: Array[String] = []
	for c: Node in layer.get_children():
		if c is Control and (c as Control).theme == null:
			bare.append(c.name)
	check(bare.is_empty(), "chaque élément de l'interface reçoit le thème de la charte (%s)" % ", ".join(bare))
	var menu: Button = game.get_node("UILayer/BackButton")
	check(menu.get_meta("charte", -1) == Charte.Kind.QUIET, "« Menu » est un bouton en voile prune")
	var back: StyleBoxFlat = menu.get_theme_stylebox("normal") as StyleBoxFlat
	check(back.bg_color.r > 0.15 and back.bg_color.b > back.bg_color.g, "son fond est prune, plus brun presque noir")
	check(menu.get_theme_font("font") == Charte.text_font(), "les boutons de la partie sont en Philosopher")
	var help := Label.new()
	layer.add_child(help)
	check(help.theme == Charte.game_theme() and help.get_theme_color("font_color") == Charte.CREME,
		"un élément ajouté en cours de partie reçoit aussi la charte : texte crème")
	help.free()
	await _shot_ui("barres")

## Le narrateur, les notifications, les fiches et le menu « Construire » :
## en voile prune, plus de brun presque noir.
func _check_map_panels() -> void:
	var people: Array[Human] = []
	for n: Node in game.get_node("UnitsContainer").get_children():
		if n is Human and not (n as Human).is_dead():
			people.append(n as Human)
	game.notify(ToastStack.Category.HARVEST, "Annaig a récolté 10 bois")
	game.notify(ToastStack.Category.ALERT, "Une chevalière est attaquée")
	game.notify(ToastStack.Category.WORLD, "Fin de la grève : le village reprend le travail")
	var toast: ToastStack.Toast = game._toasts.get_toasts()[0]
	var tbox: StyleBoxFlat = toast.get_theme_stylebox("panel") as StyleBoxFlat
	check(tbox.bg_color.is_equal_approx(Color(Charte.VOILE, 0.88)), "les notifications sont en voile prune")
	game._select_unit(people[0])
	await frames(2)
	var panel: PanelContainer = game._selection_panel
	var pbox: StyleBoxFlat = panel.get_theme_stylebox("panel") as StyleBoxFlat
	check(pbox.bg_color.is_equal_approx(Color(Charte.VOILE, 0.86)), "la fiche d'un personnage est en voile prune")
	await _shot_ui("fiche_personnage")
	game._selected_units.clear()
	game._select_building(game._town_center)
	await frames(2)
	await _shot_ui("fiche_batiment")
	game._select_building(null)
	if people.size() >= 2:
		game._select_unit(people[0])
		game._selected_units.append(people[1])
		await frames(2)
		await _shot_ui("multi_selection")
	game._selected_units.clear()
	game._select_building(null)
	await frames(2)

## Les fenêtres qu'on lit le jeu arrêté : parchemin crème, textes prune.
func _check_windows() -> void:
	var menu: GameMenu = game._game_menu
	menu.open()
	check(menu.theme != null and menu.get_theme_color("font_color", "Label") == Charte.PRUNE, "le menu de la partie est un parchemin, textes prune")
	check(menu.resume_button.get_meta("charte", -1) == Charte.Kind.MAIN, "« Reprendre » est le bouton principal")
	await _shot_ui("menu")
	menu.close()
	game.set_paused(true)
	await _shot_ui("pause")
	game.set_paused(false)
	var enc: EncyclopediaPanel = game._encyclopedia
	enc.open("commandes", false)
	var ebox: StyleBoxFlat = enc.get_theme_stylebox("panel") as StyleBoxFlat
	check(ebox.bg_color.r > 0.9, "l'encyclopédie est un parchemin")
	await _shot_ui("encyclopedie")
	enc.close()
	var chron: ChroniclePanel = game._chronicle
	chron.open(game._narrator.chronicle)
	await _shot_ui("chronique")
	chron.close()
	get_tree().paused = false

func _check_end_screen() -> void:
	var end: EndScreen = game.get_end_screen()
	var lines: Array[String] = ["Durée : 32 min", "Mode : Survie (facile)", "Vagues repoussées : 5 sur 5",
		"Ennemis abattus : 16", "Habitants : 14", "Recrues : 8 · morts : 0", "Bâtiments construits : 9", "",
		"Dans la chronique : « La grève est finie : le village a retrouvé assez de bonne humeur pour reprendre le travail. »"]
	end.show_end(true, "Les 5 vagues sont repoussées : le village a tenu bon.", lines)
	check(end.title_label.get_theme_font("font") == Charte.title_font(), "« Victoire ! » est écrit en Cinzel, comme le nom du jeu")
	check(end.summary_label.get_theme_font("font") == Charte.text_font(), "le bilan est en Philosopher")
	check(end.replay_button.get_meta("charte", -1) == Charte.Kind.MAIN, "« Rejouer cette carte » est le bouton principal (or)")
	check(end.title_button.get_meta("charte", -1) == Charte.Kind.NORMAL, "« Écran titre » est un bouton normal (crème)")
	var box: StyleBoxFlat = end.get_theme_stylebox("panel") as StyleBoxFlat
	check(box.bg_color.r > 0.9 and box.border_color == Charte.OR_SOMBRE, "une victoire : parchemin bordé d'or")
	await _shot_ui("fin_victoire")
	end.show_end(false, "La Maison commune est tombée.", lines)
	check(end.title_label.get_theme_color("font_color") == Charte.ROUGE, "une défaite : titre brique, pas rouge vif")
	await _shot_ui("fin_defaite")
	end.visible = false

## Une capture de l'écran tel quel (l'interface par-dessus la partie).
func _shot_ui(shot_name: String) -> void:
	if shots_dir == "":
		return
	await frames(3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [shots_dir, suite_name(), shot_name])
