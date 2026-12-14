extends PanelContainer

class_name SpeechBubble

## Une bulle de parole (#83), au-dessus de la tête d'un personnage : son
## prénom en petit, puis sa phrase. Un animal n'a qu'un symbole, en rouge.
## Elle apparaît en fondu, reste le temps de la lire, puis s'efface.

const FONT_SIZE: int = 13
const NAME_SIZE: int = 11
const SYMBOL_SIZE: int = 18
const MAX_WIDTH: float = 210.0
const BG_COLOR: Color = Color(0.97, 0.94, 0.85, 0.95)
const TEXT_COLOR: Color = Color(0.16, 0.12, 0.09)
const NAME_COLOR: Color = Color(0.55, 0.36, 0.08)
const SYMBOL_COLOR: Color = Color(0.85, 0.12, 0.08)
## La pointe, sous la bulle, vers la tête du personnage.
const TAIL: Vector2 = Vector2(7.0, 8.0)
const FADE_IN: float = 0.15
const FADE_OUT: float = 0.4

var unit: Unit = null
var kind: String = ""
var important: bool = false
var priority: int = 0
## Secondes de jeu restantes.
var left: float = 0.0
var age: float = 0.0
var _label: Label

## Temps de lecture : une seconde par 16 caractères, plus 1,2 seconde, entre
## 2,5 et 6 secondes de jeu.
static func reading_time(text: String) -> float:
	return clampf(1.2 + text.length() / 16.0, 2.5, 6.0)

func setup(speaker: Unit, bubble_kind: String, text: String, speaker_name: String = "") -> void:
	unit = speaker
	kind = bubble_kind
	left = reading_time(text)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = BG_COLOR
	style.set_corner_radius_all(7)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 4.0
	add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 0)
	add_child(box)
	if speaker_name != "":
		var name_label := Label.new()
		name_label.text = speaker_name
		name_label.add_theme_font_size_override("font_size", NAME_SIZE)
		name_label.add_theme_color_override("font_color", NAME_COLOR)
		box.add_child(name_label)
	_label = Label.new()
	_label.text = text
	var symbol: bool = speaker_name == "" and text.length() <= 3
	_label.add_theme_font_size_override("font_size", SYMBOL_SIZE if symbol else FONT_SIZE)
	_label.add_theme_color_override("font_color", SYMBOL_COLOR if symbol else TEXT_COLOR)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if symbol else HORIZONTAL_ALIGNMENT_LEFT
	var font: Font = get_theme_default_font()
	if font != null and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x > MAX_WIDTH:
		_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_label.custom_minimum_size.x = MAX_WIDTH
	box.add_child(_label)
	modulate.a = 0.0

func text() -> String:
	return _label.text

## Avance d'un pas de jeu ; renvoie faux quand elle a fini de s'effacer.
func advance(delta: float) -> bool:
	age += delta
	left -= delta
	modulate.a = clampf(minf(age / FADE_IN, left / FADE_OUT), 0.0, 1.0)
	return left > 0.0

func _draw() -> void:
	var c: float = size.x * 0.5
	draw_colored_polygon(PackedVector2Array([
		Vector2(c - TAIL.x, size.y - 1.0), Vector2(c + TAIL.x, size.y - 1.0), Vector2(c, size.y + TAIL.y),
	]), BG_COLOR)
