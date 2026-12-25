extends VBoxContainer

class_name DoomCountdown

## Le compte à rebours des apocalypses annoncées par l'observatoire (demande
## du PO du 25/12) : sous l'horloge, une barre par apocalypse, qui se vide du
## jaune au rouge jusqu'au choc, avec le temps qu'il reste et le nombre
## d'habitants encore dans la zone, pour les en faire sortir. Un clic ou un
## tap y mène la caméra. Une fausse alerte se montre comme une vraie : on ne
## sait pas. Tout se lit dans les apocalypses à venir : rien à sauver ici.

signal focus_requested(world_pos: Vector2)

const WIDTH: float = ToastStack.WIDTH
## Les plus proches seulement : le coin de l'écran est petit.
const MAX_ROWS: int = 2
const BAR_HEIGHT: float = 9.0
## La barre part du jaune, pas du vert : c'est déjà un danger (décision du PO).
const START: Color = Charte.OR
const MIDDLE: Color = Charte.ORANGE
const END: Color = Charte.ALERTE
## La dernière minute clignote.
const LAST_CALL: float = 60.0
const BLINK: float = 0.6

## La barre : pleine à l'annonce, vide au choc.
class Bar extends Control:
	var left: float = 1.0
	var dim: bool = false
	var _drawn := Vector2i(-1, -1)

	func _init() -> void:
		custom_minimum_size.y = BAR_HEIGHT
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func show_left(part: float, blink_off: bool) -> void:
		left = part
		dim = blink_off
		# on ne redessine que quand elle a bougé d'un demi-pixel
		var now := Vector2i(roundi(left * size.x * 2.0), int(dim))
		if now != _drawn:
			_drawn = now
			queue_redraw()

	func _draw() -> void:
		var full := Rect2(Vector2.ZERO, size)
		draw_rect(full, Color(Charte.CREME, 0.16))
		draw_rect(Rect2(0.0, 0.0, size.x * left, size.y), Color(DoomCountdown.color_at(left), 0.45 if dim else 1.0))
		draw_rect(full, Color(Charte.CREME, 0.45), false, 1.0)

## Une apocalypse annoncée.
class Row extends PanelContainer:
	signal clicked(row: Row)

	var event: Apocalypses.Event = null
	var title: Label = Label.new()
	var time: Label = Label.new()
	var people: Label = Label.new()
	var bar: Bar = Bar.new()
	## La seconde affichée.
	var second: int = -1
	var _box: StyleBoxFlat = StyleBoxFlat.new()

	func _init(e: Apocalypses.Event) -> void:
		event = e
		custom_minimum_size.x = WIDTH
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tooltip_text = "Voir la zone menacée"
		_box.bg_color = Color(Charte.VOILE, 0.88)
		_box.border_width_left = 4
		_box.set_corner_radius_all(8)
		_box.content_margin_left = 10.0
		_box.content_margin_right = 8.0
		_box.content_margin_top = 4.0
		_box.content_margin_bottom = 5.0
		add_theme_stylebox_override("panel", _box)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 3)
		add_child(column)
		var head := HBoxContainer.new()
		column.add_child(head)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.text = ForecastZone.title_of(e)
		head.add_child(title)
		head.add_child(time)
		column.add_child(bar)
		column.add_child(people)
		for c: Control in [column, head, title, time, people]:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Charte.style_text(title, 14, Charte.CREME)
		Charte.style_text(time, 14, Charte.CREME)
		Charte.style_text(people, 13, Charte.CREME)

	func show_time(remaining: float, count: int) -> void:
		var part: float = clampf(remaining / maxf(1.0, event.at - event.told_at), 0.0, 1.0)
		bar.show_left(part, remaining < LAST_CALL and fmod(remaining, BLINK * 2.0) < BLINK)
		if second == ceili(remaining):
			return
		second = ceili(remaining)
		time.text = DoomCountdown.time_text(remaining)
		people.text = DoomCountdown.people_text(count)
		people.add_theme_color_override("font_color", Charte.OR if count > 0 else Charte.CREME)
		_box.border_color = DoomCountdown.color_at(part)

	func _gui_input(input: InputEvent) -> void:
		var mb := input as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			clicked.emit(self)
		elif input is InputEventScreenTouch:
			accept_event()  # la souris émulée fera l'action

var game: Node2D = null
var _rows: Array[Row] = []

func setup(g: Node2D) -> void:
	game = g
	name = "CompteARebours"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 4)
	anchor_left = 1.0
	anchor_right = 1.0
	offset_left = -8.0 - WIDTH
	offset_right = -8.0
	visible = false

func rows() -> Array[Row]:
	return _rows

## La place prise au-dessus des toasts, écart compris.
func taken_height() -> float:
	return get_combined_minimum_size().y + ToastStack.GAP if visible else 0.0

func _process(_delta: float) -> void:
	refresh()

func refresh() -> void:
	var shown: Array[Apocalypses.Event] = ForecastZone.known(game.apocalypses).slice(0, MAX_ROWS)
	if shown != _rows.map(func(r: Row) -> Apocalypses.Event: return r.event):
		_rebuild(shown)
	for r: Row in _rows:
		var remaining: float = maxf(0.0, r.event.at - game.apocalypses.elapsed)
		r.show_time(remaining, people_in(r.event) if r.second != ceili(remaining) else 0)

func _rebuild(shown: Array[Apocalypses.Event]) -> void:
	for r: Row in _rows:
		remove_child(r)
		r.queue_free()
	_rows.clear()
	for e: Apocalypses.Event in shown:
		var r := Row.new(e)
		r.clicked.connect(func(row: Row) -> void: focus_requested.emit(row.event.center))
		add_child(r)
		_rows.append(r)
	visible = not _rows.is_empty()
	game.layout_toasts()

## Les habitants qui se trouvent dans la zone en ce moment.
func people_in(e: Apocalypses.Event) -> int:
	var n: int = 0
	for h: Human in game._villagers:
		if is_instance_valid(h) and not h.is_dead() and Echelle.ground_distance(h.position, e.center) <= e.radius:
			n += 1
	return n

static func color_at(part: float) -> Color:
	return MIDDLE.lerp(START, part * 2.0 - 1.0) if part > 0.5 else END.lerp(MIDDLE, part * 2.0)

## « 24 min 35 s », « 40 s ».
static func time_text(seconds: float) -> String:
	var s: int = ceili(maxf(0.0, seconds))
	@warning_ignore("integer_division")
	return "%d min %02d s" % [s / 60, s % 60] if s >= 60 else "%d s" % s

static func people_text(count: int) -> String:
	match count:
		0:
			return "Personne dans la zone"
		1:
			return "1 habitant dans la zone"
	return "%d habitants dans la zone" % count
