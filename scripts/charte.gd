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
