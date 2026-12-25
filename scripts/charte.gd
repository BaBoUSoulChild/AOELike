class_name Charte
extends RefCounted

## La charte graphique de l'interface (premier point : l'écran titre, 19/12).
## Les couleurs viennent de la palette « Pop'n soir » du décor
## (docs/12-direction-artistique.md) : pas de noir, des prunes pour les
## textes, du crème pour les fonds, l'or des boutons principaux.
## Deux polices libres (licence OFL) :
## - Cinzel Decorative pour le nom du jeu et les grands titres ;
## - Philosopher pour les menus, les boutons et les textes.

# --- Couleurs -------------------------------------------------------------------
## Le texte : prune foncé sur fond clair, crème sur fond sombre.
const PRUNE: Color = Color("5a4250")
const PRUNE_MOYEN: Color = Color("86627c")
const CREME: Color = Color("faf3e4")
const CREME_OMBRE: Color = Color("ece0cc")
## L'or : le nom du jeu et le bouton principal.
const OR_CLAIR: Color = Color("fbe7b0")
const OR: Color = Color("f1c874")
const OR_SOMBRE: Color = Color("c4934f")
## Le bois rosé : les bordures.
const BOIS: Color = Color("ad7663")
const BOIS_SOMBRE: Color = Color("8c5f5c")
## La brume lilas : survol, voiles.
const BRUME: Color = Color("e8def0")
const LILAS: Color = Color("aea8d8")
const LILAS_SOMBRE: Color = Color("6e6a96")
## Le voile posé sur la carte derrière les menus.
const VOILE: Color = Color("3c2f45")

# --- Polices --------------------------------------------------------------------
const FONT_TITLE_PATH: String = "res://assets/fonts/CinzelDecorative-Bold.ttf"
const FONT_TEXT_PATH: String = "res://assets/fonts/Philosopher-Regular.ttf"
const FONT_BOLD_PATH: String = "res://assets/fonts/Philosopher-Bold.ttf"

## Tailles, en pixels d'interface (écran de 1280 × 720).
const SIZE_GAME_TITLE: int = 58
const SIZE_SUBTITLE: int = 19
const SIZE_MAIN_BUTTON: int = 26
const SIZE_BUTTON: int = 17
const SIZE_TEXT: int = 16
const SIZE_SMALL: int = 14

static var _fonts: Dictionary = {}

## Une police de la charte, avec les symboles de secours (★ ✕ ▶…).
static func font(path: String) -> Font:
	if _fonts.has(path):
		return _fonts[path]
	var f: FontFile = load(path) as FontFile
	if f == null:
		return ThemeDB.fallback_font
	var symbols: Font = load(Settings.SYMBOL_FONT) as Font
	if symbols != null and not f.fallbacks.has(symbols):
		var list: Array[Font] = f.fallbacks.duplicate()
		list.append(symbols)
		f.fallbacks = list
	_fonts[path] = f
	return f

static func title_font() -> Font:
	return font(FONT_TITLE_PATH)

static func text_font() -> Font:
	return font(FONT_TEXT_PATH)

static func bold_font() -> Font:
	return font(FONT_BOLD_PATH)

# --- Boutons --------------------------------------------------------------------
enum Kind { MAIN, NORMAL, QUIET }

## Le fond d'un bouton selon son genre et son état.
## MAIN : or plein, bordure bois (le bouton à presser).
## NORMAL : crème, bordure bois.
## QUIET : voile prune transparent, liseré crème (les boutons secondaires).
static func button_box(kind: Kind, state: String) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.set_corner_radius_all(10)
	box.set_content_margin_all(8.0)
	box.content_margin_left = 18.0
	box.content_margin_right = 18.0
	box.anti_aliasing = true
	match kind:
		Kind.MAIN:
			box.bg_color = OR
			box.border_color = BOIS_SOMBRE
			box.set_border_width_all(3)
			if state == "hover" or state == "focus":
				box.bg_color = OR_CLAIR
			elif state == "pressed":
				box.bg_color = OR_SOMBRE
		Kind.NORMAL:
			box.bg_color = Color(CREME, 0.94)
			box.border_color = BOIS
			box.set_border_width_all(2)
			if state == "hover" or state == "focus":
				box.bg_color = BRUME
				box.border_color = LILAS_SOMBRE
			elif state == "pressed":
				box.bg_color = CREME_OMBRE
		Kind.QUIET:
			box.bg_color = Color(VOILE, 0.55)
			box.border_color = Color(CREME, 0.7)
			box.set_border_width_all(1)
			if state == "hover" or state == "focus":
				box.bg_color = Color(LILAS_SOMBRE, 0.75)
				box.border_color = CREME
			elif state == "pressed":
				box.bg_color = Color(VOILE, 0.8)
	if state == "disabled":
		box.bg_color = Color(box.bg_color, 0.45)
		box.border_color = Color(box.border_color, 0.45)
	# une ombre douce, prune, jamais noire
	if kind != Kind.QUIET:
		box.shadow_color = Color(VOILE, 0.35)
		box.shadow_size = 4
		box.shadow_offset = Vector2(0, 3)
	return box

## Habille un bouton selon la charte.
static func style_button(b: Button, kind: Kind, font_size: int = SIZE_BUTTON) -> void:
	for state: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		var st: String = "pressed" if state == "hover_pressed" else state
		b.add_theme_stylebox_override(state, button_box(kind, st))
	var text: Color = PRUNE if kind != Kind.QUIET else CREME
	b.add_theme_color_override("font_color", text)
	b.add_theme_color_override("font_hover_color", PRUNE if kind != Kind.QUIET else Color.WHITE)
	b.add_theme_color_override("font_pressed_color", text)
	b.add_theme_color_override("font_focus_color", text)
	b.add_theme_color_override("font_hover_pressed_color", text)
	b.add_theme_color_override("font_disabled_color", Color(text, 0.5))
	b.add_theme_font_override("font", bold_font() if kind == Kind.MAIN else text_font())
	b.add_theme_font_size_override("font_size", font_size)
	b.set_meta("charte", kind)

## Un bouton à bascule (le choix du mode) : crème, et or quand il est choisi.
static func style_toggle(b: Button, font_size: int = SIZE_BUTTON) -> void:
	style_button(b, Kind.QUIET, font_size)
	var chosen: StyleBoxFlat = button_box(Kind.MAIN, "normal")
	chosen.set_border_width_all(2)
	b.add_theme_stylebox_override("pressed", chosen)
	b.add_theme_stylebox_override("hover_pressed", chosen)
	b.add_theme_color_override("font_pressed_color", PRUNE)
	b.add_theme_color_override("font_hover_pressed_color", PRUNE)

# --- Panneaux -------------------------------------------------------------------
## Un panneau : parchemin crème, bordure bois, coins ronds.
static func panel_box() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(CREME, 0.97)
	box.border_color = BOIS
	box.set_border_width_all(2)
	box.set_corner_radius_all(12)
	box.set_content_margin_all(18.0)
	box.shadow_color = Color(VOILE, 0.4)
	box.shadow_size = 8
	box.shadow_offset = Vector2(0, 4)
	return box

## Le thème des panneaux clairs (réglages) : textes prune sur crème.
static func panel_theme() -> Theme:
	var t := Theme.new()
	t.default_font = text_font()
	t.default_font_size = SIZE_TEXT
	t.set_color("font_color", "Label", PRUNE)
	t.set_stylebox("panel", "PanelContainer", panel_box())
	for type: String in ["Button", "OptionButton"]:
		for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			t.set_stylebox(state, type, button_box(Kind.NORMAL, state))
		for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			t.set_color(c, type, PRUNE)
	var edit := StyleBoxFlat.new()
	edit.bg_color = Color.WHITE
	edit.border_color = BOIS
	edit.set_border_width_all(2)
	edit.set_corner_radius_all(6)
	edit.set_content_margin_all(6.0)
	t.set_stylebox("normal", "LineEdit", edit)
	t.set_stylebox("focus", "LineEdit", edit)
	t.set_color("font_color", "LineEdit", PRUNE)
	t.set_color("font_placeholder_color", "LineEdit", Color(PRUNE, 0.5))
	t.set_color("caret_color", "LineEdit", PRUNE)
	for type: String in ["CheckBox", "CheckButton"]:
		for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			t.set_color(c, type, PRUNE)
		_flat_toggle(t, type)
	_switch_icons(t)
	t.set_color("font_color", "RichTextLabel", PRUNE)
	t.set_color("default_color", "RichTextLabel", PRUNE)
	# le sommaire de l'encyclopédie
	var clear := StyleBoxEmpty.new()
	t.set_stylebox("panel", "Tree", clear)
	t.set_stylebox("focus", "Tree", clear)
	var sel := StyleBoxFlat.new()
	sel.bg_color = BRUME
	sel.border_color = LILAS
	sel.set_border_width_all(1)
	sel.set_corner_radius_all(4)
	t.set_stylebox("selected", "Tree", sel)
	t.set_stylebox("selected_focus", "Tree", sel)
	t.set_color("font_color", "Tree", PRUNE)
	t.set_color("font_selected_color", "Tree", PRUNE)
	t.set_color("guide_color", "Tree", Color(BOIS, 0.25))
	t.set_color("children_hl_line_color", "Tree", Color(BOIS, 0.25))
	t.set_color("relationship_line_color", "Tree", Color(BOIS, 0.35))
	t.set_stylebox("normal", "RichTextLabel", clear)
	for type: String in ["VScrollBar", "HScrollBar"]:
		var track := StyleBoxFlat.new()
		track.bg_color = Color(CREME_OMBRE, 0.9)
		track.set_corner_radius_all(4)
		track.set_content_margin_all(3.0)
		var grab := StyleBoxFlat.new()
		grab.bg_color = Color(BOIS, 0.7)
		grab.set_corner_radius_all(4)
		var grab_hi: StyleBoxFlat = grab.duplicate()
		grab_hi.bg_color = BOIS_SOMBRE
		t.set_stylebox("scroll", type, track)
		t.set_stylebox("grabber", type, grab)
		t.set_stylebox("grabber_highlight", type, grab_hi)
		t.set_stylebox("grabber_pressed", type, grab_hi)
	t.set_color("font_color", "PopupMenu", PRUNE)
	t.set_color("font_hover_color", "PopupMenu", PRUNE)
	var pop := panel_box()
	pop.set_content_margin_all(6.0)
	t.set_stylebox("panel", "PopupMenu", pop)
	var hov := StyleBoxFlat.new()
	hov.bg_color = BRUME
	hov.set_corner_radius_all(4)
	t.set_stylebox("hover", "PopupMenu", hov)
	# les fenêtres de confirmation (« Nouvelle partie ») : cadre de bois,
	# titre d'or, texte prune sur parchemin, comme les panneaux
	t.set_stylebox("panel", "AcceptDialog", panel_box())
	var frame := StyleBoxFlat.new()
	frame.bg_color = BOIS_SOMBRE
	frame.set_corner_radius_all(12)
	frame.expand_margin_left = 6.0
	frame.expand_margin_right = 6.0
	frame.expand_margin_bottom = 6.0
	frame.expand_margin_top = DIALOG_TITLE_HEIGHT
	frame.shadow_color = Color(VOILE, 0.5)
	frame.shadow_size = 10
	frame.shadow_offset = Vector2(0, 4)
	t.set_stylebox("embedded_border", "Window", frame)
	t.set_stylebox("embedded_unfocused_border", "Window", frame)
	t.set_constant("title_height", "Window", int(DIALOG_TITLE_HEIGHT))
	t.set_color("title_color", "Window", OR_CLAIR)
	t.set_font("title_font", "Window", text_font())
	return t

## La hauteur de la barre de titre d'une fenêtre de confirmation.
const DIALOG_TITLE_HEIGHT: float = 32.0

# --- Le nom du jeu ----------------------------------------------------------------
## Le nom du jeu : lettres d'or, contour prune, ombre portée douce.
static func style_game_title(l: Label, font_size: int = SIZE_GAME_TITLE) -> void:
	l.add_theme_font_override("font", title_font())
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", OR_CLAIR)
	l.add_theme_color_override("font_outline_color", PRUNE)
	l.add_theme_constant_override("outline_size", maxi(6, font_size / 9))
	l.add_theme_color_override("font_shadow_color", Color(VOILE, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", maxi(3, font_size / 16))
	l.add_theme_constant_override("shadow_outline_size", maxi(8, font_size / 7))

## Un texte posé sur la carte voilée : crème, liseré prune pour rester
## lisible quel que soit le décor.
static func style_on_map(l: Label, font_size: int = SIZE_TEXT, italic_color: Color = CREME) -> void:
	l.add_theme_font_override("font", text_font())
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", italic_color)
	l.add_theme_color_override("font_outline_color", Color(VOILE, 0.85))
	l.add_theme_constant_override("outline_size", 4)

# --- Les écrans de la partie --------------------------------------------------------
## Deux surfaces, comme sur l'écran titre :
## - le voile prune (`veil_box`), pour ce qui reste posé sur la carte pendant
##   qu'on joue (barres, notifications, narrateur, fiches), comme les boutons
##   discrets de l'accueil ;
## - le parchemin (`panel_box`), pour ce qu'on lit le jeu arrêté (fin de partie,
##   menu, encyclopédie, chronique, tutoriel), comme les Réglages.

## Les couleurs de sens, tirées des rampes du décor (§ 12.3) : jamais de vert
## ou de rouge purs.
const VERT: Color = Color("7fb08a")       # récolte, réussite (feuillage moyen)
const VERT_SOMBRE: Color = Color("5f907a")
## Le fond d'un bouton qui valide : assez sombre pour y lire du crème.
const VERT_BOUTON: Color = Color("437356")
const ROUGE: Color = Color("c4734f")      # alerte, défaite (automne sombre)
const ROUGE_SOMBRE: Color = Color("9a5a5a")
## L'alerte des notifications : une brique rosée, plus rouge que l'automne
## pour qu'on la distingue d'un refus (orange) d'un coup d'œil.
const ALERTE: Color = Color("d9625a")
const ORANGE: Color = Color("e0945c")     # refus, avertissement (automne moyen)
const BLEU: Color = Color("79a2cc")       # production, liens (eau moyenne)
const BLEU_CLAIR: Color = Color("a3c4de")

## Tailles des écrans de la partie.
const SIZE_HEADING: int = 34      # « Victoire ! », titre d'une grande fenêtre
const SIZE_PANEL_TITLE: int = 20  # titre d'un panneau

## Le voile prune d'un élément posé sur la carte : prune transparent, liseré
## crème discret (ou de la couleur `accent`, pour une alerte), coins ronds.
static func veil_box(accent: Color = Color(CREME, 0.35), alpha: float = 0.86, radius: int = 8) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(VOILE, alpha)
	box.border_color = accent
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(8.0)
	box.content_margin_left = 12.0
	box.content_margin_right = 12.0
	box.anti_aliasing = true
	box.shadow_color = Color(VOILE, 0.3)
	box.shadow_size = 3
	box.shadow_offset = Vector2(0, 2)
	return box

## Le parchemin d'une grande fenêtre, avec une bordure de la couleur `border`
## (bois par défaut, or pour une victoire, brique pour une défaite).
static func parchment_box(border: Color = BOIS, width: int = 2) -> StyleBoxFlat:
	var box := panel_box()
	box.border_color = border
	box.set_border_width_all(width)
	box.set_content_margin_all(24.0)
	return box

## Un grand titre (Cinzel) : or clair à contour prune, comme le nom du jeu
## mais plus petit ; `color` le teinte (brique pour une défaite).
static func style_heading(l: Label, font_size: int = SIZE_HEADING, color: Color = OR) -> void:
	l.add_theme_font_override("font", title_font())
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", PRUNE)
	l.add_theme_constant_override("outline_size", maxi(4, font_size / 7))
	l.add_theme_color_override("font_shadow_color", Color(VOILE, 0.35))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", maxi(2, font_size / 14))

## Un texte de la charte (Philosopher, ou sa graisse) d'une couleur donnée.
static func style_text(l: Control, font_size: int = SIZE_TEXT, color: Color = PRUNE, bold: bool = false) -> void:
	l.add_theme_font_override("font", bold_font() if bold else text_font())
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)

## Le filet : un trait d'or qui s'efface aux deux bouts, un losange au milieu
## (sous le nom du jeu, sous le titre d'une grande fenêtre).
static func rule_texture(w: int = 360, h: int = 14) -> Texture2D:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	@warning_ignore("integer_division")
	var mid: int = h / 2
	for x in w:
		var d: float = absf(float(x) - w * 0.5) / (w * 0.5)
		var a: float = clampf(1.0 - d, 0.0, 1.0)
		img.set_pixel(x, mid, Color(OR, a))
		img.set_pixel(x, mid + 1, Color(PRUNE, a * 0.6))
	for y in h:
		var half: int = mid - absi(y - mid)
		@warning_ignore("integer_division")
		for x in range(w / 2 - half, w / 2 + half + 1):
			@warning_ignore("integer_division")
			img.set_pixel(x, y, OR if absi(x - w / 2) + absi(y - mid) < mid - 1 else PRUNE)
	return ImageTexture.create_from_image(img)

## Le filet, prêt à poser dans une colonne.
static func rule(w: int = 360, h: int = 14) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = rule_texture(w, h)
	rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

## Un bouton de la partie posé sur la carte (« Menu », « Pause », « Chronique »,
## les jumelles…) : voile prune plus dense que sur l'accueil, pour se lire
## aussi sur la forêt (#179), liseré crème, survol lilas.
static func hud_button_box(state: String) -> StyleBoxFlat:
	var box: StyleBoxFlat = veil_box(Color(CREME, 0.45), 0.82, 8)
	box.content_margin_top = 3.0
	box.content_margin_bottom = 3.0
	box.content_margin_left = 10.0
	box.content_margin_right = 10.0
	match state:
		"hover", "focus":
			box.bg_color = Color(LILAS_SOMBRE, 0.9)
			box.border_color = Color(CREME, 0.8)
		"pressed":
			box.bg_color = Color(OR_SOMBRE, 0.92)
			box.border_color = OR_CLAIR
		"disabled":
			box.bg_color = Color(VOILE, 0.5)
			box.border_color = Color(CREME, 0.2)
	return box

## Habille un bouton de la partie (voir `hud_button_box`) ; un bouton à
## bascule enfoncé passe en or, comme les modes de l'accueil.
static func style_hud_button(b: Button, font_size: int = -1) -> void:
	for state: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		var st: String = "pressed" if state == "hover_pressed" else state
		b.add_theme_stylebox_override(state, hud_button_box(st))
	b.add_theme_color_override("font_color", CREME)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", VOILE)
	b.add_theme_color_override("font_hover_pressed_color", VOILE)
	b.add_theme_color_override("font_focus_color", CREME)
	b.add_theme_color_override("font_disabled_color", Color(CREME, 0.45))
	b.add_theme_font_override("font", text_font())
	if font_size > 0:
		b.add_theme_font_size_override("font_size", font_size)
	b.set_meta("charte", Kind.QUIET)

## Un gros bouton d'action au doigt (« Poser », « Annuler », #207) : une
## couleur pleine et un contour crème, pour se détacher de la carte ; gris et
## sans éclat quand l'action est impossible.
static func style_action_button(b: Button, color: Color, font_size: int = 22) -> void:
	for state: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = color
		box.border_color = CREME
		box.set_border_width_all(3)
		box.set_corner_radius_all(12)
		box.set_content_margin_all(8.0)
		box.anti_aliasing = true
		box.shadow_color = Color(VOILE, 0.5)
		box.shadow_size = 5
		box.shadow_offset = Vector2(0, 3)
		match state:
			"hover":
				box.bg_color = color.lightened(0.1)
			"pressed", "hover_pressed":
				box.bg_color = color.darkened(0.2)
				box.border_color = OR_CLAIR
			"disabled":
				box.bg_color = Color("6f6873")
				box.border_color = Color(CREME, 0.35)
				box.shadow_size = 0
		b.add_theme_stylebox_override(state, box)
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, CREME)
	b.add_theme_color_override("font_disabled_color", Color(CREME, 0.55))
	b.add_theme_font_override("font", bold_font())
	b.add_theme_font_size_override("font_size", font_size)
	b.set_meta("charte", Kind.MAIN)

## Le thème de l'interface de la partie, posé sur chaque élément de premier
## niveau de la couche d'interface : Philosopher partout, textes crème à
## liseré prune, boutons et panneaux en voile prune, barres de défilement
## lilas. Les écrans redessinés précisent le reste (parchemin, titres).
static var _game_theme: Theme = null

static func game_theme() -> Theme:
	if _game_theme != null:
		return _game_theme
	var t := Theme.new()
	t.default_font = text_font()
	t.default_font_size = SIZE_TEXT - 1
	t.set_color("font_color", "Label", CREME)
	t.set_color("font_outline_color", "Label", Color(VOILE, 0.9))
	t.set_color("default_color", "RichTextLabel", CREME)
	t.set_font("normal_font", "RichTextLabel", text_font())
	t.set_font("bold_font", "RichTextLabel", bold_font())
	for type: String in ["Button", "MenuButton", "OptionButton"]:
		for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			t.set_stylebox(state, type, hud_button_box(state))
		t.set_stylebox("hover_pressed", type, hud_button_box("pressed"))
		t.set_color("font_color", type, CREME)
		t.set_color("font_hover_color", type, Color.WHITE)
		t.set_color("font_focus_color", type, CREME)
		t.set_color("font_pressed_color", type, VOILE)
		t.set_color("font_hover_pressed_color", type, VOILE)
		t.set_color("font_disabled_color", type, Color(CREME, 0.45))
	_switch_icons(t)
	for type: String in ["CheckBox", "CheckButton"]:
		_flat_toggle(t, type)
		t.set_color("font_color", type, CREME)
		t.set_color("font_hover_color", type, Color.WHITE)
		t.set_color("font_pressed_color", type, CREME)
		t.set_color("font_hover_pressed_color", type, Color.WHITE)
		t.set_color("font_focus_color", type, CREME)
	t.set_stylebox("panel", "PanelContainer", veil_box())
	t.set_stylebox("panel", "Panel", veil_box())
	var tip: StyleBoxFlat = veil_box(Color(OR, 0.7), 0.95, 6)
	tip.set_content_margin_all(6.0)
	t.set_stylebox("panel", "TooltipPanel", tip)
	t.set_color("font_color", "TooltipLabel", CREME)
	t.set_font("font", "TooltipLabel", text_font())
	var bar_back := StyleBoxFlat.new()
	bar_back.bg_color = Color(VOILE, 0.6)
	bar_back.set_corner_radius_all(3)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = OR
	bar_fill.set_corner_radius_all(3)
	t.set_stylebox("background", "ProgressBar", bar_back)
	t.set_stylebox("fill", "ProgressBar", bar_fill)
	for type: String in ["VScrollBar", "HScrollBar"]:
		var track := StyleBoxFlat.new()
		track.bg_color = Color(VOILE, 0.35)
		track.set_corner_radius_all(4)
		track.set_content_margin_all(3.0)
		var grab := StyleBoxFlat.new()
		grab.bg_color = Color(LILAS, 0.8)
		grab.set_corner_radius_all(4)
		var grab_hi: StyleBoxFlat = grab.duplicate()
		grab_hi.bg_color = BRUME
		t.set_stylebox("scroll", type, track)
		t.set_stylebox("grabber", type, grab)
		t.set_stylebox("grabber_highlight", type, grab_hi)
		t.set_stylebox("grabber_pressed", type, grab_hi)
	_game_theme = t
	return t

## Une case à cocher ou un interrupteur sans fond de bouton (sinon ils
## prendraient celui des boutons du thème) ; un léger voile au survol.
static func _flat_toggle(t: Theme, type: String) -> void:
	var none := StyleBoxEmpty.new()
	none.content_margin_left = 4.0
	none.content_margin_right = 4.0
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(LILAS, 0.18)
	hover.set_corner_radius_all(6)
	hover.content_margin_left = 4.0
	hover.content_margin_right = 4.0
	for state: String in ["normal", "pressed", "focus", "disabled"]:
		t.set_stylebox(state, type, none)
	t.set_stylebox("hover", type, hover)
	t.set_stylebox("hover_pressed", type, hover)

## Un interrupteur dessiné aux couleurs de la charte : piste or et bouton
## crème quand il est allumé, piste lilas quand il est éteint.
static var _switches: Dictionary = {}

static func switch_icon(on: bool, enabled: bool = true) -> Texture2D:
	var key: String = "%s%s" % [on, enabled]
	if _switches.has(key):
		return _switches[key]
	var w: int = 36
	var h: int = 20
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var track: Color = OR if on else LILAS
	var edge: Color = OR_SOMBRE if on else LILAS_SOMBRE
	var knob_x: float = w - h * 0.5 if on else h * 0.5
	var r: float = h * 0.5
	for y in h:
		for x in w:
			var p := Vector2(x + 0.5, y + 0.5)
			# la piste : un rectangle aux bouts ronds
			var cx: float = clampf(p.x, r, w - r)
			var d: float = p.distance_to(Vector2(cx, r))
			var c := Color(0, 0, 0, 0)
			if d <= r - 0.5:
				c = track
			if d > r - 2.0 and d <= r - 0.5:
				c = edge
			var k: float = p.distance_to(Vector2(knob_x, r))
			if k <= r - 3.0:
				c = CREME if k <= r - 4.5 else edge
			if not enabled and c.a > 0.0:
				c = Color(c, 0.45)
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	_switches[key] = tex
	return tex

static func _switch_icons(t: Theme) -> void:
	t.set_icon("checked", "CheckButton", switch_icon(true))
	t.set_icon("unchecked", "CheckButton", switch_icon(false))
	t.set_icon("checked_disabled", "CheckButton", switch_icon(true, false))
	t.set_icon("unchecked_disabled", "CheckButton", switch_icon(false, false))
	t.set_icon("checked_mirrored", "CheckButton", switch_icon(true))
	t.set_icon("unchecked_mirrored", "CheckButton", switch_icon(false))
