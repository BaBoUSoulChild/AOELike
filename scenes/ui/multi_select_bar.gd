extends PanelContainer

class_name MultiSelectBar

## Le bandeau du mode « Multi-sélection » au doigt (#121), en haut au centre
## de l'écran : « Multi-sélection · 3 personnages », puis trois boutons.
## Tous à l'écran : ajoute tous les personnages visibles. OK : ferme le mode
## et garde la sélection. ✕ : ferme le mode et désélectionne.

signal all_requested
signal ok_requested
signal cancel_requested

const FONT_SIZE: int = 15
const BUTTON_SIZE: Vector2 = Vector2(0.0, 40.0)

var _label: Label
var _all: Button
var _ok: Button
var _close: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP  # un tap sur le bandeau ne touche pas la carte
	var style := StyleBoxFlat.new()
	style.bg_color = Color(Charte.VOILE, 0.9)  # charte § 12.7
	style.border_color = Color(Charte.OR_CLAIR, 0.8)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12.0
	style.content_margin_right = 8.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_label)
	_all = _make_button("Tous à l'écran", row)
	_all.pressed.connect(func() -> void: all_requested.emit())
	_ok = _make_button("OK", row)
	_ok.custom_minimum_size.x = 56.0
	_ok.pressed.connect(func() -> void: ok_requested.emit())
	_close = _make_button("✕", row)
	_close.custom_minimum_size.x = 44.0
	_close.pressed.connect(func() -> void: cancel_requested.emit())
	visible = false

func _make_button(text: String, row: HBoxContainer) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = BUTTON_SIZE
	b.add_theme_font_size_override("font_size", FONT_SIZE)
	row.add_child(b)
	return b

## Le nombre de personnages choisis.
func set_count(n: int) -> void:
	var text: String = label_text(n)
	if _label.text != text:
		_label.text = text
		reset_size()

## « Multi-sélection · 1 personnage », « … · 3 personnages ».
static func label_text(n: int) -> String:
	return "Multi-sélection · %d personnage%s" % [n, "s" if n > 1 else ""]

func get_label_text() -> String:
	return _label.text
