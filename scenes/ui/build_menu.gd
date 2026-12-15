extends PanelContainer

class_name BuildMenu

## Menu de construction (#53) : il s'affiche quand des humains sont
## sélectionnés, à gauche sous leur fiche. Un bouton par bâtiment du
## catalogue (resources/batiments.cfg), avec son prix ; grisé si les
## ressources manquent.

signal build_requested(type_id: String)

const FONT_SIZE: int = 13
const TITLE_COLOR: Color = Color(0.8, 0.78, 0.7)

var _buttons: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP  # un clic sur le menu ne donne pas d'ordre derrière
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.07, 0.06, 0.82)
	style.set_corner_radius_all(4)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 6.0
	add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	add_child(box)
	var title := Label.new()
	title.text = "Construire"
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", TITLE_COLOR)
	box.add_child(title)
	for id: String in BuildingCatalog.buildable():
		var b := Button.new()
		b.text = "%s · %s" % [BuildingCatalog.display_name(id), Costs.text(BuildingCatalog.cost(id))]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", FONT_SIZE)
		b.pressed.connect(func() -> void: build_requested.emit(id))
		box.add_child(b)
		_buttons[id] = b
	visible = false

## Grise les bâtiments trop chers : affordable(prix) dit si le village peut payer.
func refresh(affordable: Callable) -> void:
	for id: String in _buttons:
		var b: Button = _buttons[id]
		var cost: Dictionary = BuildingCatalog.cost(id)
		var ok: bool = affordable.call(cost)
		if b.disabled == ok:
			b.disabled = not ok
		b.tooltip_text = "Poser un chantier : %s" % Costs.text(cost) if ok \
			else "Pas assez de ressources : %s" % Costs.text(cost)

func get_button(id: String) -> Button:
	return _buttons.get(id, null)
