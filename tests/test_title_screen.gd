extends "res://tests/base_test.gd"

## L'écran titre animé : une carte vivante derrière le menu (TitleBackdrop),
## survolée par une caméra de drone, sans toucher à la partie enregistrée,
## au tutoriel demandé ni à la taille de la vraie carte ; le menu suit la
## charte graphique (Charte).

var title: Control = null
var bd: TitleBackdrop = null

func run() -> void:
	_check_charte_helpers()
	await _open_title()
	_check_showcase()
	_check_village()
	_check_globals()
	_check_colors()
	await _check_shots()
	_check_menu_style()
	await _check_layout()
	title.queue_free()
	TitleBackdrop.enabled = false
	await frames(2)

func _check_charte_helpers() -> void:
	check(Charte.title_font() != ThemeDB.fallback_font and Charte.text_font() != ThemeDB.fallback_font,
		"charte : les polices du titre et des menus se chargent")
	var main_box: StyleBoxFlat = Charte.button_box(Charte.Kind.MAIN, "normal")
	check(main_box.bg_color == Charte.OR and main_box.border_color == Charte.BOIS_SOMBRE,
		"charte : le bouton principal est en or, bordé de bois")
	# pas de noir dans la charte : la couleur la plus sombre est une prune
	for c: Color in [Charte.PRUNE, Charte.VOILE, Charte.BOIS_SOMBRE, Charte.LILAS_SOMBRE]:
		check(c.get_luminance() > 0.1, "charte : pas de noir (%s)" % c.to_html(false))

func _open_title() -> void:
	SaveGame.pending = {"marque": "test"}
	Settings.tutorial_requested = true
	TitleBackdrop.enabled = true
	title = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(title)
	bd = title.backdrop
	await wait_until(func() -> bool: return bd.game != null, 30.0)
	await frames(5)

func _check_showcase() -> void:
	var g: Node = bd.game
	check(g != null and g.showcase, "une carte vivante est tirée derrière le menu")
	if g == null:
		return
	check(not (g.get_node("UILayer") as CanvasLayer).visible, "la vitrine n'a pas d'interface")
	check(not g.autosave and g.mode == "libre", "la vitrine ne s'enregistre pas, en mode libre (ni vagues ni fin)")
	var tiles: int = TitleBackdrop.MAP_TILES_MOBILE if TitleBackdrop.is_mobile() else TitleBackdrop.MAP_TILES_PC
	check(g.MAP_W == tiles and g.MAP_H == tiles, "la carte de la vitrine fait %d × %d tuiles" % [tiles, tiles])
	check(bd.mouse_filter == Control.MOUSE_FILTER_IGNORE and bd.viewport.gui_disable_input,
		"la vitrine ne prend ni les clics ni les touches du menu")
	check(not g.is_processing_input() and not g.is_processing_unhandled_input(), "la vitrine n'écoute pas le clavier ni la souris")
	check(title.music != null and title.music.current == "titre" and g.music == null,
		"l'écran titre joue le thème sans la basse ; la vitrine reste muette")

## Le réglage « Couleurs » se voit aussitôt sur la carte derrière le menu.
func _check_colors() -> void:
	var keep: bool = Settings.vivid_colors
	title._colors_choice.item_selected.emit(1)
	check(not bd.game.color_grade.visible, "« D'origine » : la carte derrière le menu change tout de suite")
	title._colors_choice.item_selected.emit(0)
	check(bd.game.color_grade.visible, "« Vives » : la carte derrière le menu change tout de suite")
	Settings.set_vivid_colors(keep)
	bd.game.apply_colors()

func _check_village() -> void:
	var g: Node = bd.game
	if g == null:
		return
	var done: int = 0
	var sites: int = 0
	for b: Building in g._buildings:
		if b == g._town_center:
			continue
		if b.built:
			done += 1
		else:
			sites += 1
	check(done >= 5, "un village est bâti autour de la Maison commune (%d bâtiments)" % done)
	check(sites >= 1, "un chantier est en cours")
	var busy: int = 0
	for h: Human in g._villagers:
		if not h.is_idle():
			busy += 1
	check(g._villagers.size() >= 12 and busy >= 8, "des habitants au travail (%d sur %d)" % [busy, g._villagers.size()])

func _check_globals() -> void:
	check(Echelle.map_override == test_map_size(), "la taille forcée de la carte est rendue telle quelle")
	check(SaveGame.pending.get("marque", "") == "test", "la vitrine ne prend pas la partie à reprendre")
	check(Settings.tutorial_requested, "la vitrine ne prend pas le tutoriel demandé")
	SaveGame.pending = {}
	Settings.tutorial_requested = false

func _check_shots() -> void:
	var g: Node = bd.game
	if g == null:
		return
	var cam: Camera2D = g.get_node("IsoCamera")
	var p0: Vector2 = cam.position
	await frames(20)
	check(cam.position != p0, "la caméra de drone se déplace")
	var kinds: Dictionary = {}
	var seasons: Dictionary = {}
	var before: int = bd.map_count
	for i in 24:
		bd._next_shot()
		if bd.game != g:
			g = bd.game
			cam = g.get_node("IsoCamera")
		kinds[bd.shot] = true
		seasons[g.clock.season_index()] = true
		check_quiet(cam.position.is_finite())
	check(kinds.size() >= 3, "des plans variés (%d genres)" % kinds.size())
	check(seasons.size() >= 2, "les saisons changent (%d saisons vues)" % seasons.size())
	if not TitleBackdrop.is_mobile():
		check(bd.map_count > before, "sur ordinateur, une nouvelle carte après %d plans" % TitleBackdrop.SHOTS_PER_MAP)
	check(Echelle.map_override == test_map_size(), "après une nouvelle carte, la taille forcée reste la même")

## Une vérification sans ligne au journal, sauf en cas d'échec.
func check_quiet(cond: bool) -> void:
	if not cond:
		check(false, "la caméra garde une position valable")

func _check_menu_style() -> void:
	var play: Button = title._play_button
	check(play.has_meta("charte"), "« Jouer » suit la charte graphique")
	var t: Label = title.get_node("CenterContainer/VBoxContainer/Title")
	check(t.get_theme_font("font") == Charte.title_font(), "le nom du jeu est écrit dans la police du titre")

func _check_layout() -> void:
	var center: Control = title.get_node("CenterContainer")
	title.size = Vector2(1280, 720)
	title._layout_menu()
	await frames(1)
	check(center.get_global_rect().end.x < 700.0, "écran large : le menu passe à gauche et laisse voir la carte")
	# au tout premier lancement, la phrase « Première partie ? » s'affiche :
	# elle passe à la ligne au lieu d'élargir le menu (recette en ligne du 20/12)
	title.tutorial_offer.visible = true
	await frames(2)
	var box: Control = title.get_node("CenterContainer/VBoxContainer")
	check(box.get_global_rect().position.x >= 0.0 and box.size.x <= title.MENU_SIDE_WIDTH + 1.0,
		"premier lancement : le menu tient dans sa colonne (%d px, à %d px du bord)" % [box.size.x, box.get_global_rect().position.x])
	title.tutorial_offer.visible = false
	await frames(1)
	title.size = Vector2(800, 600)
	title._layout_menu()
	await frames(1)
	check(is_equal_approx(center.anchor_right, 1.0), "écran étroit : le menu reste au centre")
