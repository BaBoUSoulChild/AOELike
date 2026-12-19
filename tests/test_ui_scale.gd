extends "res://tests/base_test.gd"

## Taille de l'interface (retour du test de la V1 sur un écran 2K) : un grand
## écran montre plus de carte, avec des textes de taille raisonnable.

func run() -> void:
	var M := UiScale.Size.MEDIUM
	check(is_equal_approx(UiScale.scale_for(Vector2(1280, 720), M), 4.0 / 3.0),
		"1280 × 720 : comme avant (×1,33, 960 × 540 pixels de jeu)")
	check(is_equal_approx(UiScale.scale_for(Vector2(1920, 1080), M), 4.0 / 3.0),
		"Full HD : ×1,33 (1440 × 810 pixels de jeu, au lieu de ×2)")
	var qhd: float = UiScale.scale_for(Vector2(2560, 1440), M)
	check(absf(qhd - 1440.0 / 810.0) < 0.01, "2K : ×%.2f au lieu de ×2,67 (810 pixels de jeu en hauteur)" % qhd)
	check(absf(UiScale.scale_for(Vector2(3840, 2160), M, 1.5) - 1440.0 / 810.0 * 1.5) < 0.01,
		"4K à 150 %% : comme un écran de 2560 × 1440 (×%.2f)" % UiScale.scale_for(Vector2(3840, 2160), M, 1.5))
	check(is_equal_approx(UiScale.scale_for(Vector2(2532, 1170), M, 3.0), 1170.0 / 540.0),
		"téléphone (844 × 390, trois pixels par point) : rien ne change, l'écran est rempli")
	check(is_equal_approx(UiScale.scale_for(Vector2(2560, 1440), UiScale.Size.LARGE), 2560.0 / 960.0),
		"« Grande » : comme avant, tout l'écran en 960 × 540")
	check(absf(UiScale.scale_for(Vector2(2560, 1440), UiScale.Size.SMALL) - 1440.0 / 1080.0) < 0.01,
		"« Petite » : 1080 pixels de jeu en hauteur sur un écran 2K")
	check(is_equal_approx(UiScale.scale_for(Vector2(800, 450), M), 800.0 / 960.0),
		"petite fenêtre : jamais plus grand que ce qui remplit l'écran")
	check(is_equal_approx(UiScale.factor_for(Vector2(2560, 1440), M) * 2560.0 / 960.0, qhd),
		"le facteur donné à Godot redonne bien cette échelle")
	# couleurs vives (retour du test de la V1) : une passe sous l'interface
	var keep: bool = Settings.vivid_colors
	Settings.vivid_colors = true
	game.apply_colors()
	var layer: CanvasLayer = game.color_grade.get_parent() as CanvasLayer
	check(game.color_grade.visible and layer.layer < game.get_node("UILayer").layer
		and game.color_grade.mouse_filter == Control.MOUSE_FILTER_IGNORE,
		"couleurs vives : une passe entre le monde et l'interface, qui ne prend pas les clics")
	# nouveau style : la passe garde les pastels (pas de saturation ni de
	# contraste forts, qui rendaient les pastels criards et les ombres noires)
	var mat: ShaderMaterial = game.color_grade.material as ShaderMaterial
	check(float(mat.get_shader_parameter("vibrance")) > 0.0
		and float(mat.get_shader_parameter("saturation")) <= 1.05
		and float(mat.get_shader_parameter("contrast")) <= 1.05,
		"couleurs vives : elles avivent les couleurs passées sans rendre les pastels criards")
	Settings.vivid_colors = false
	game.apply_colors()
	check(not game.color_grade.visible, "« D'origine » : la passe est coupée")
	Settings.vivid_colors = keep
	game.apply_colors()
