extends "res://tests/base_test.gd"

## Les petites fenêtres de l'écran titre et la molette (#187, #188, #189) :
## Échap ferme les Réglages, la confirmation « Nouvelle partie » s'ajuste à
## son texte, la molette zoome la carte. (Le défilement de l'encyclopédie à
## la molette a été vérifié dans le navigateur avec une vraie molette : le
## Godot sans écran des tests ne sait pas viser une fenêtre à la souris.)

var title: Control = null

func run() -> void:
	TitleBackdrop.enabled = false
	# une fenêtre de la taille d'un écran : le Godot des tests n'en a pas
	var root_size: Vector2i = get_tree().root.size
	get_tree().root.size = Vector2i(1280, 720)
	title = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(title)
	await frames(3)
	await _check_escape_closes_settings()
	_check_settings_contrast()
	await _check_confirm_fits_text()
	await _check_escape_closes_encyclopedia()
	title.queue_free()
	await frames(2)
	await _check_wheel_zooms_map()
	get_tree().root.size = root_size

func _escape() -> void:
	var down := InputEventKey.new()
	down.keycode = KEY_ESCAPE
	down.physical_keycode = KEY_ESCAPE
	down.pressed = true
	Input.parse_input_event(down)
	var up: InputEventKey = down.duplicate()
	up.pressed = false
	Input.parse_input_event(up)
	await frames(2)

func _wheel(at: Vector2, down: bool) -> void:
	for pressed: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_DOWN if down else MOUSE_BUTTON_WHEEL_UP
		e.pressed = pressed
		e.factor = 1.0
		e.position = at
		e.global_position = at
		Input.parse_input_event(e)
	await frames(2)

func _check_escape_closes_settings() -> void:
	title._settings_button.pressed.emit()
	await frames(1)
	check(title._settings_panel.visible, "le bouton « Réglages » ouvre les Réglages")
	await _escape()
	check(not title._settings_panel.visible, "Échap ferme les Réglages (#187)")
	# même quand on vient de taper une graine
	title._settings_panel.visible = true
	await frames(1)
	title._seed_edit.grab_focus()
	await _escape()
	check(not title._settings_panel.visible, "Échap ferme les Réglages même depuis la case de la graine")
	title._seed_edit.text = str(Settings.map_seed) if Settings.map_seed > 0 else ""

## Les Réglages se lisent : fond plein (le titre du jeu ne transparaît
## pas) et chaque texte bien contrasté sur ce fond (WCAG, 4,5:1).
func _check_settings_contrast() -> void:
	var box: StyleBoxFlat = title._settings_panel.get_theme_stylebox("panel") as StyleBoxFlat
	check(box != null and is_equal_approx(box.bg_color.a, 1.0), "le fond des Réglages est opaque")
	var bg: Color = box.bg_color
	var worst: float = 99.0
	var worst_text: String = ""
	for n: Node in title._settings_panel.find_children("*", "Label", true, false):
		var l := n as Label
		if not l.visible or l.text == "":
			continue
		var ratio: float = _contrast(l.get_theme_color("font_color"), bg)
		if ratio < worst:
			worst = ratio
			worst_text = l.text.left(30)
	check(worst >= 4.5, "chaque texte des Réglages contraste assez (pire %.1f:1 « %s »)" % [worst, worst_text])

func _luminance(c: Color) -> float:
	var lin := func(v: float) -> float:
		return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * lin.call(c.r) + 0.7152 * lin.call(c.g) + 0.0722 * lin.call(c.b)

func _contrast(a: Color, b: Color) -> float:
	var la: float = _luminance(a)
	var lb: float = _luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)

func _check_confirm_fits_text() -> void:
	var d: ConfirmationDialog = title.confirm_dialog
	var lbl: Label = d.get_label()
	d.dialog_text = Encyclopedia.french_spacing("Une partie est en cours (Survie · Mois 2 · An 1 · 7 habitants). Une nouvelle partie la remplacera : elle ne pourra plus être reprise.")
	title._popup_confirm()
	await frames(2)
	var text_height: float = lbl.get_line_count() * lbl.get_line_height()
	check(lbl.size.y <= text_height + lbl.get_line_height(),
		"« Nouvelle partie » : pas de vide sous le texte (texte %d px, case %d px) (#188)" % [text_height, lbl.size.y])
	check(d.size.y == int(d.get_contents_minimum_size().y), "« Nouvelle partie » : la fenêtre a la hauteur de son contenu")
	var centre: Vector2 = Vector2(d.position) + Vector2(d.size) * 0.5
	check(absf(centre.y - get_viewport().get_visible_rect().size.y * 0.5) < 2.0, "« Nouvelle partie » : la fenêtre reste au centre")
	var bg: Color = (d.get_theme_stylebox("panel", "AcceptDialog") as StyleBoxFlat).bg_color
	var ink: Color = lbl.get_theme_color("font_color")
	check(absf(bg.get_luminance() - ink.get_luminance()) > 0.5,
		"« Nouvelle partie » : texte prune sur parchemin, lisible (fond %.2f, texte %.2f)" % [bg.get_luminance(), ink.get_luminance()])
	await _escape()
	check(not d.visible, "Échap ferme la confirmation « Nouvelle partie »")

func _check_escape_closes_encyclopedia() -> void:
	var enc: EncyclopediaPanel = title._encyclopedia
	enc.open("", false)
	await frames(2)
	await _escape()
	check(not enc.visible, "Échap ferme l'encyclopédie de l'écran titre")

func _check_wheel_zooms_map() -> void:
	await start_game()
	var at: Vector2 = get_viewport().get_visible_rect().get_center()
	var z: float = cam.zoom.x
	await _wheel(at, false)
	check(cam.zoom.x > z, "en jeu, la molette vers le haut rapproche la carte (#189)")
	z = cam.zoom.x
	await _wheel(at, true)
	check(cam.zoom.x < z, "en jeu, la molette vers le bas éloigne la carte")
	game.queue_free()
	await frames(2)
