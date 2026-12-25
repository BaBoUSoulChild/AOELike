extends PanelContainer

class_name BuildMenu

## Menu de construction (#53) : il s'affiche quand des humains sont
## sélectionnés, à gauche sous leur fiche. Un bouton par bâtiment du
## catalogue (resources/batiments.cfg) et par matériau (#70 : bois ou
## pierre), avec son prix ; grisé si les ressources manquent.
## Ouvert sous « Autres tâches » (#162), quand construire n'est pas le
## métier de la sélection : « Construire (autre métier) ».

signal build_requested(type_id: String, material: String)

const FONT_SIZE: int = 13
const TITLE_COLOR: Color = Color("d2c4dc")  # brume moyenne (charte)

var _buttons: Dictionary = {}
var _title: Label
## Construire, hors du métier de la sélection (#162).
var secondary: bool = false
## Les boutons, en une colonne, ou en deux (bois et pierre côte à côte)
## quand la place manque sous la fiche (recette du sprint 13).
var _grid: GridContainer
var compact: bool = false
## Trop de lignes pour l'écran (sprint 24) : la liste défile (molette ou doigt).
var _scroll: ScrollContainer

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP  # un clic sur le menu ne donne pas d'ordre derrière
	var style := StyleBoxFlat.new()
	style.bg_color = Color(Charte.VOILE, 0.86)  # charte § 12.7
	style.border_color = Color(Charte.CREME, 0.35)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 6.0
	add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	add_child(box)
	_title = Label.new()
	_title.text = "Construire"
	_title.add_theme_font_size_override("font_size", 12)
	_title.add_theme_color_override("font_color", TITLE_COLOR)
	box.add_child(_title)
	_grid = GridContainer.new()
	_grid.columns = 1
	_grid.add_theme_constant_override("h_separation", 4)
	_grid.add_theme_constant_override("v_separation", 3)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 10
	_scroll.add_child(_grid)
	box.add_child(_scroll)
	for id: String in BuildingCatalog.buildable():
		for mat: String in BuildingCatalog.materials(id):
			var b := Button.new()
			b.text = "%s · %s" % [BuildingCatalog.display_name_with(id, mat), Costs.text(BuildingCatalog.cost(id, mat))]
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.focus_mode = Control.FOCUS_NONE
			b.mouse_filter = Control.MOUSE_FILTER_PASS  # un doigt qui glisse fait défiler la liste
			b.add_theme_font_size_override("font_size", FONT_SIZE)
			b.pressed.connect(func() -> void: build_requested.emit(id, mat))
			_grid.add_child(b)
			_buttons[_key(id, mat)] = b
		# en deux colonnes, les bâtiments sans version pierre (en fin de
		# liste) se rangent deux par ligne : le menu reste à l'écran (#135)
	visible = false

## Construire, hors du métier de la sélection (#162) : le titre le dit.
func set_secondary(on: bool) -> void:
	if secondary == on:
		return
	secondary = on
	_title.text = "Construire (autre métier)" if on else "Construire"
	reset_size()

func get_title() -> String:
	return _title.text

## Une ou deux colonnes.
func set_columns(n: int) -> void:
	if _grid.columns == n:
		return
	_grid.columns = n
	reset_size()

func get_columns() -> int:
	return _grid.columns

## Des lignes plus basses, quand tout le catalogue ne tient pas à l'écran
## (21 lignes avec les bâtiments de la rive, sprint 23).
func set_compact(on: bool) -> void:
	if compact == on:
		return
	compact = on
	_grid.add_theme_constant_override("v_separation", 1 if on else 3)
	for b: Button in _buttons.values():
		for state: String in ["normal", "hover", "pressed", "disabled"]:
			b.remove_theme_stylebox_override(state)
			if on:
				var box: StyleBox = b.get_theme_stylebox(state).duplicate()
				box.content_margin_top = 0.5
				box.content_margin_bottom = 0.5
				b.add_theme_stylebox_override(state, box)
	reset_size()

## Hauteur maximale du menu : au-delà, la liste défile. INF : pas de limite.
func set_max_height(h: float) -> void:
	var list: float = _grid.get_combined_minimum_size().y
	var rest: float = get_combined_minimum_size().y - _scroll.get_combined_minimum_size().y
	var scrolls: bool = rest + list > h
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if scrolls else ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.custom_minimum_size.y = maxf(0.0, h - rest) if scrolls else 0.0
	reset_size()

func is_scrolling() -> bool:
	return _scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED

static func _key(id: String, mat: String) -> String:
	return "%s:%s" % [id, mat]

## Grise les bâtiments trop chers : affordable(prix) dit si le village peut payer.
func refresh(affordable: Callable) -> void:
	for key: String in _buttons:
		var b: Button = _buttons[key]
		var parts: PackedStringArray = key.split(":")
		var cost: Dictionary = BuildingCatalog.cost(parts[0], parts[1])
		# un bâtiment qu'une technique débloque (#85) : grisé jusqu'à la découverte
		var tech: String = BuildingCatalog.required_technique(parts[0])
		var unlocked: bool = BuildingCatalog.is_unlocked(parts[0])
		var ok: bool = unlocked and affordable.call(cost)
		if b.disabled == ok:
			b.disabled = not ok
		if not unlocked:
			b.tooltip_text = "Il faut d'abord découvrir « %s » à la bibliothèque" % Techniques.display_name(tech)
		else:
			b.tooltip_text = "Poser un chantier : %s" % Costs.text(cost) if ok \
				else "Pas assez de ressources : %s" % Costs.text(cost)

func get_button(id: String, mat: String = "bois") -> Button:
	return _buttons.get(_key(id, mat), null)
