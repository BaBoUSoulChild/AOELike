extends HBoxContainer

class_name HelpBar

## Zone d'instructions (#61) : une ligne discrète en bas de l'écran, réservée
## aux commandes de souris, de clavier ou de doigt. Son texte dépend de la
## sélection (le jeu le fixe) ; aucun événement ne l'écrase. Le bouton « ? »
## la replie et la déplie.

const FONT_SIZE: int = 13

var folded: bool = false
var _toggle: Button
var _panel: PanelContainer
var _label: Label

func _ready() -> void:
	add_theme_constant_override("separation", 4)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toggle = Button.new()
	_toggle.text = "?"
	_toggle.tooltip_text = "Replier ou déplier les instructions"
	_toggle.custom_minimum_size = Vector2(32.0, 32.0)
	_toggle.focus_mode = Control.FOCUS_NONE
	_toggle.pressed.connect(toggle)
	add_child(_toggle)

	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.05, 0.04, 0.6)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	_panel.add_theme_stylebox_override("panel", style)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	_label = Label.new()
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", Color(0.95, 0.93, 0.85))
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_label)

func set_text(text: String) -> void:
	if _label.text != text:
		_label.text = text

func get_text() -> String:
	return _label.text

## Les instructions sont-elles affichées (barre dépliée) ?
func is_open() -> bool:
	return _panel.visible

func toggle() -> void:
	folded = not folded
	_panel.visible = not folded
	reset_size()
