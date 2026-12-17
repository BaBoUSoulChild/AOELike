extends Control

class_name ToastStack

## Notifications en toasts (#61) : une pile de petites bulles en haut à
## droite. Chaque toast glisse en place, reste 30 secondes, puis s'efface en
## fondu ; les plus récents sont en haut. Tous les systèmes passent par
## notify() (via Game.notify).
##
## Anti-avalanche : au plus 5 toasts visibles (le plus ancien part en
## premier) ; un message identique à un toast encore affiché le regroupe
## (« +30 bois déposé ×4 ») et le remet en haut pour 30 secondes.
##
## Un clic ou un tap ferme le toast ; s'il a une position (une alerte, un
## nouveau villageois), la caméra s'y centre d'abord.

signal focus_requested(world_pos: Vector2)

## WORLD : le temps qui passe et le ciel (#57, #58) : la nuit tombe, il pleut.
enum Category { HARVEST, PRODUCTION, ALERT, REFUSAL, WORLD }

const LIFETIME: float = 30.0
const MAX_VISIBLE: int = 5
## Pendant le tutoriel, au plus 3 toasts (#170) : la flèche garde de la place.
const MAX_VISIBLE_TUTORIAL: int = 3
## Un toast sous la flèche du tutoriel s'efface presque (#170).
const YIELD_ALPHA: float = 0.12
const FADE_TIME: float = 1.0
const SLIDE_TIME: float = 0.25
const WIDTH: float = 264.0
## Largeur du texte : le toast, moins ses marges, son liseré et son icône.
const LABEL_WIDTH: float = WIDTH - 16.0 - 4.0 - 22.0 - 6.0
const GAP: float = 4.0
const BADGE_SIZE: float = 22.0
const FONT_SIZE: int = 13
## Couleur et signe de chaque catégorie (le signe sert quand le toast n'a pas
## d'icône dessinée).
const CATEGORY_COLORS: Dictionary = {
	Category.HARVEST: Color(0.55, 0.8, 0.3),
	Category.PRODUCTION: Color(0.4, 0.7, 1.0),
	Category.ALERT: Color(0.95, 0.3, 0.25),
	Category.REFUSAL: Color(1.0, 0.62, 0.2),
	Category.WORLD: Color(0.68, 0.62, 1.0),
}
const CATEGORY_SIGNS: Dictionary = {
	Category.HARVEST: "+",
	Category.PRODUCTION: "+",
	Category.ALERT: "!",
	Category.REFUSAL: "×",
	Category.WORLD: "~",
}

## Un toast : une bulle avec l'icône de sa catégorie et son texte.
class Toast extends PanelContainer:
	signal clicked(toast: Toast)

	var category: int = 0
	var text: String = ""
	var count: int = 1
	var life: float = LIFETIME
	var age: float = 0.0
	var world_pos: Vector2 = Vector2.INF
	var label: Label

	func _gui_input(event: InputEvent) -> void:
		var mb := event as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			clicked.emit(self)
		elif event is InputEventScreenTouch:
			accept_event()  # la souris émulée fera l'action

	func shown_text() -> String:
		return text if count == 1 else "%s ×%d" % [text, count]

## Du plus récent (en haut) au plus ancien.
var _toasts: Array[Toast] = []

## Combien de toasts à la fois (3 pendant le tutoriel, #170).
var max_visible: int = MAX_VISIBLE
## La flèche du tutoriel, en pixels d'écran (sa pointe et son corps) : les
## toasts qu'elle traverse s'effacent pour la laisser voir (#170).
var yield_rect: Rect2 = Rect2()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## Point d'entrée unique des notifications. world_pos : endroit sur lequel la
## caméra se centre si l'on clique le toast (Vector2.INF = aucun).
func notify(category: Category, text: String, world_pos: Vector2 = Vector2.INF, icon: Texture2D = null) -> Toast:
	for t: Toast in _toasts:
		if t.category == category and t.text == text:
			t.count += 1
			t.life = LIFETIME
			if world_pos != Vector2.INF:
				t.world_pos = world_pos
			t.label.text = t.shown_text()
			t.size = Vector2(WIDTH, t.get_combined_minimum_size().y)
			_toasts.erase(t)
			_toasts.push_front(t)
			return t
	var toast: Toast = _make_toast(category, text, world_pos, icon)
	_toasts.push_front(toast)
	while _toasts.size() > max_visible:
		var oldest: Toast = _toasts.pop_back()
		oldest.queue_free()
	_layout(0.0, true)
	return toast

## Toasts affichés, du plus récent au plus ancien.
func get_toasts() -> Array[Toast]:
	return _toasts

## Le toast qui porte ce message, ou null.
func find_toast(text: String) -> Toast:
	for t: Toast in _toasts:
		if t.text == text:
			return t
	return null

func dismiss(toast: Toast) -> void:
	_toasts.erase(toast)
	toast.queue_free()

func _make_toast(category: Category, text: String, world_pos: Vector2, icon: Texture2D) -> Toast:
	var toast := Toast.new()
	toast.category = category
	toast.text = text
	toast.world_pos = world_pos
	toast.mouse_filter = Control.MOUSE_FILTER_STOP
	toast.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var color: Color = CATEGORY_COLORS[category]
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.08, 0.07, 0.88)
	style.border_color = color
	style.border_width_left = 4
	style.set_corner_radius_all(4)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	toast.add_theme_stylebox_override("panel", style)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.add_child(row)
	row.add_child(_make_badge(category, color, icon))
	toast.label = Label.new()
	toast.label.text = toast.shown_text()
	toast.label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# un texte trop long passe à la ligne au lieu d'être coupé (#115) : la
	# largeur du texte est fixée pour que la hauteur du toast suive
	toast.label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast.label.custom_minimum_size = Vector2(LABEL_WIDTH, 0.0)
	toast.label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	toast.label.add_theme_font_size_override("font_size", FONT_SIZE)
	toast.label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(toast.label)

	toast.custom_minimum_size = Vector2(WIDTH, 0.0)
	toast.clicked.connect(_on_toast_clicked)
	add_child(toast)
	toast.size = Vector2(WIDTH, toast.get_combined_minimum_size().y)
	toast.position = Vector2(-WIDTH, 0.0)
	toast.modulate.a = 0.0
	return toast

## Icône de la catégorie : le dessin donné, sinon un rond de sa couleur avec
## son signe.
func _make_badge(category: Category, color: Color, icon: Texture2D) -> Control:
	if icon != null:
		var tex := TextureRect.new()
		tex.texture = icon
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tex.custom_minimum_size = Vector2(BADGE_SIZE, BADGE_SIZE)
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return tex
	var badge := Label.new()
	badge.text = CATEGORY_SIGNS[category]
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.custom_minimum_size = Vector2(BADGE_SIZE, BADGE_SIZE)
	badge.add_theme_font_size_override("font_size", 15)
	badge.add_theme_color_override("font_color", Color(0.1, 0.08, 0.06))
	var round_style := StyleBoxFlat.new()
	round_style.bg_color = color
	round_style.set_corner_radius_all(int(BADGE_SIZE / 2.0))
	badge.add_theme_stylebox_override("normal", round_style)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return badge

func _on_toast_clicked(toast: Toast) -> void:
	if toast.world_pos != Vector2.INF:
		focus_requested.emit(toast.world_pos)
	dismiss(toast)

func _process(delta: float) -> void:
	for t: Toast in _toasts.duplicate():
		t.age += delta
		t.life -= delta
		if t.life <= 0.0:
			dismiss(t)
	_layout(delta, false)

## Place les toasts les uns sous les autres (glissement doux quand la pile
## change), les fait entrer par la droite et s'effacer en fondu.
func _layout(delta: float, snap_new: bool) -> void:
	var y: float = 0.0
	for t: Toast in _toasts:
		var appear: float = clampf(t.age / SLIDE_TIME, 0.0, 1.0)
		if snap_new and t.age == 0.0:
			t.position.y = y
		else:
			t.position.y = lerpf(t.position.y, y, 1.0 - exp(-14.0 * delta))
		t.position.x = -WIDTH + (1.0 - ease(appear, 0.4)) * (WIDTH + 16.0)
		var alpha: float = minf(appear, clampf(t.life / FADE_TIME, 0.0, 1.0))
		if yield_rect.has_area() and t.get_global_rect().intersects(yield_rect):
			alpha = minf(alpha, YIELD_ALPHA)
		t.modulate.a = alpha
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE if alpha <= YIELD_ALPHA else Control.MOUSE_FILTER_STOP
		y += t.size.y + GAP
