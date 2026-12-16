extends PanelContainer

class_name NarratorBox

## L'encadré du narrateur (#82), en bas au centre de l'écran. Il ne met pas
## le jeu en pause. Il se referme seul, après le temps de lire le texte, ou
## d'un clic (d'un tap). Les textes suivants attendent leur tour ; au-delà de
## 3 en attente, le plus ancien n'est pas affiché (il reste dans la
## chronique). Un texte qui en rend d'autres faux (clé « remplace » de
## recits.cfg, #106) les retire de la file, et prend tout de suite la place de
## celui affiché s'il en fait partie. Sous un texte de première fois, un lien « En savoir plus »
## ouvre l'article de l'encyclopédie qui explique la règle (#84).

const WIDTH: float = 560.0
const FONT_SIZE: int = 15
const TEXT_COLOR: Color = Color(0.96, 0.92, 0.82)
const BORDER_COLOR: Color = Color(0.85, 0.7, 0.35)
## Temps de lecture : 15 caractères par seconde, plus 2 secondes, entre 5 et
## 18 secondes de jeu.
const CHARS_PER_SECOND: float = 15.0
const MIN_TIME: float = 5.0
const MAX_TIME: float = 18.0
const MAX_WAITING: int = 3
## Groupe des fenêtres qui ne restent pas à l'écran : elles peuvent couvrir la
## carte un instant (les tests de placement des ressources les ignorent).
const TRANSIENT_GROUP: StringName = &"ui_passagere"

## Le joueur demande l'article de l'encyclopédie (#84).
signal article_requested(article: String)

const LINK_COLOR: Color = Color(0.62, 0.83, 1.0)

var _label: Label
var _more: LinkButton
var _waiting: Array[Narrator.Entry] = []
var _current: Narrator.Entry = null
var _left: float = 0.0

func _init() -> void:
	visible = false
	add_to_group(TRANSIENT_GROUP)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.08, 0.07, 0.9)
	style.border_color = BORDER_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	add_theme_stylebox_override("panel", style)
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", TEXT_COLOR)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.custom_minimum_size.x = WIDTH - 28.0
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	box.add_child(_label)
	_more = LinkButton.new()
	_more.text = "En savoir plus →"
	_more.focus_mode = Control.FOCUS_NONE
	_more.underline = LinkButton.UNDERLINE_MODE_ON_HOVER
	_more.size_flags_horizontal = Control.SIZE_SHRINK_END
	_more.add_theme_font_size_override("font_size", FONT_SIZE - 1)
	_more.add_theme_color_override("font_color", LINK_COLOR)
	_more.pressed.connect(_on_more_pressed)
	box.add_child(_more)

## Pose l'encadré en bas au centre, son bas à `bottom` pixels du bas de
## l'écran ; il s'agrandit vers le haut selon la longueur du texte.
func place(bottom: float, screen_width: float) -> void:
	var w: float = minf(WIDTH, screen_width - 32.0)
	_label.custom_minimum_size.x = w - 28.0
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = -w / 2.0
	offset_right = w / 2.0
	offset_bottom = -bottom
	offset_top = -bottom
	grow_vertical = Control.GROW_DIRECTION_BEGIN

## Temps laissé pour lire ce texte (secondes de jeu).
static func reading_time(text: String) -> float:
	return clampf(2.0 + text.length() / CHARS_PER_SECOND, MIN_TIME, MAX_TIME)

func say(entry: Narrator.Entry) -> void:
	_waiting = _waiting.filter(func(w: Narrator.Entry) -> bool: return not entry.replaces.has(w.event))
	if _current == null or entry.replaces.has(_current.event):
		_show(entry)
		return
	_waiting.append(entry)
	while _waiting.size() > MAX_WAITING:
		_waiting.pop_front()

## Texte affiché, ou "" si l'encadré est fermé.
func current_text() -> String:
	return _current.text if _current != null else ""

func waiting_count() -> int:
	return _waiting.size()

## Ferme le texte affiché et passe au suivant.
func close() -> void:
	if _waiting.is_empty():
		_current = null
		visible = false
	else:
		_show(_waiting.pop_front())

## L'article proposé sous le texte affiché, ou "".
func current_article() -> String:
	return _current.article if _current != null and _current.first and _more.visible else ""

func _on_more_pressed() -> void:
	var article: String = current_article()
	close()
	if article != "":
		article_requested.emit(article)

func _show(entry: Narrator.Entry) -> void:
	_current = entry
	# typographie française : jamais « : » seul en début de ligne (recette du sprint 14)
	_label.text = Encyclopedia.french_spacing(entry.text)
	_more.visible = entry.first and entry.article != "" and Encyclopedia.has_article(entry.article)
	_left = reading_time(entry.text)
	visible = true
	offset_top = offset_bottom  # reprend la hauteur de ce texte

func _process(delta: float) -> void:
	if _current == null:
		return
	_left -= delta
	if _left <= 0.0:
		close()

func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		close()
	elif event is InputEventScreenTouch:
		accept_event()  # la souris émulée fera l'action
