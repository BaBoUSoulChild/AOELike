extends PanelContainer

class_name BuildMenu

## Menu de construction (#53) : il s'affiche quand des humains sont
## sélectionnés, à gauche sous leur fiche. Un bouton par bâtiment du
## catalogue (resources/batiments.cfg) et par matériau (#70 : bois ou
## pierre), avec son prix ; grisé si les ressources manquent.

signal build_requested(type_id: String, material: String)

const FONT_SIZE: int = 13
const TITLE_COLOR: Color = Color(0.8, 0.78, 0.7)

var _buttons: Dictionary = {}
## Les boutons, en une colonne, ou en deux (bois et pierre côte à côte)
## quand la place manque sous la fiche (recette du sprint 13).
var _grid: GridContainer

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
	_grid = GridContainer.new()
	_grid.columns = 1
	_grid.add_theme_constant_override("h_separation", 4)
	_grid.add_theme_constant_override("v_separation", 3)
	box.add_child(_grid)
	for id: String in BuildingCatalog.buildable():
		for mat: String in BuildingCatalog.materials(id):
			var b := Button.new()
			b.text = "%s · %s" % [BuildingCatalog.display_name_with(id, mat), Costs.text(BuildingCatalog.cost(id, mat))]
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.focus_mode = Control.FOCUS_NONE
			b.add_theme_font_size_override("font_size", FONT_SIZE)
			b.pressed.connect(func() -> void: build_requested.emit(id, mat))
			_grid.add_child(b)
			_buttons[_key(id, mat)] = b
		# en deux colonnes, un bâtiment sans version pierre garde sa ligne
		if BuildingCatalog.materials(id).size() == 1:
			var spacer := Control.new()
			spacer.set_meta("spacer", true)
			spacer.visible = false
			_grid.add_child(spacer)
	visible = false

## Une ou deux colonnes.
func set_columns(n: int) -> void:
	if _grid.columns == n:
		return
	_grid.columns = n
	for c: Node in _grid.get_children():
		if c.has_meta("spacer"):
			(c as Control).visible = n == 2
	reset_size()

func get_columns() -> int:
	return _grid.columns

static func _key(id: String, mat: String) -> String:
	return "%s:%s" % [id, mat]

## Grise les bâtiments trop chers : affordable(prix) dit si le village peut payer.
func refresh(affordable: Callable) -> void:
	for key: String in _buttons:
		var b: Button = _buttons[key]
		var parts: PackedStringArray = key.split(":")
		var cost: Dictionary = BuildingCatalog.cost(parts[0], parts[1])
		var ok: bool = affordable.call(cost)
		if b.disabled == ok:
			b.disabled = not ok
		b.tooltip_text = "Poser un chantier : %s" % Costs.text(cost) if ok \
			else "Pas assez de ressources : %s" % Costs.text(cost)

func get_button(id: String, mat: String = "bois") -> Button:
	return _buttons.get(_key(id, mat), null)
