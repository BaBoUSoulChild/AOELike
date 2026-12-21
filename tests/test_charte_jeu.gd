extends "res://tests/base_test.gd"

## La charte graphique dans les écrans de la partie (§ 12.7) : les éléments
## redessinés passent par `Charte` (polices, couleurs, voile ou parchemin).
## Avec `--shots`, une capture de chacun pour la recette.

func run() -> void:
	_check_helpers()
	await _check_end_screen()

func _check_helpers() -> void:
	var veil: StyleBoxFlat = Charte.veil_box()
	check(veil.bg_color.is_equal_approx(Color(Charte.VOILE, 0.86)), "le voile des éléments posés sur la carte est prune, jamais noir")
	var paper: StyleBoxFlat = Charte.parchment_box()
	check(paper.bg_color.r > 0.9 and paper.border_color == Charte.BOIS, "le parchemin des grandes fenêtres est crème, bordé de bois")
	var rule: TextureRect = Charte.rule(200, 14)
	check(rule.texture != null and rule.texture.get_width() == 200, "le filet d'or se pose sous un titre")
	rule.free()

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
