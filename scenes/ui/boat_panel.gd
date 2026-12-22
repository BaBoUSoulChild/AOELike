extends PanelContainer

class_name BoatPanel

## Fiche du ou des bateaux sélectionnés (#223), à la place de celle d'un
## bâtiment : points de vie, qui est à bord, la cale d'une barque, ce qu'il
## fait, et le bouton « Débarquer ».

signal disembark_requested
signal quay_requested

const ROWS: Array[String] = ["pv", "a_bord", "cale", "attaque", "fait"]
const LABELS: Dictionary = {"pv": "PV", "a_bord": "À bord", "cale": "Cale", "attaque": "Attaque", "fait": "Activité"}

var boats: Array[Boat] = []
var _title: Label
var _labels: Dictionary = {}
var _values: Dictionary = {}
var _hint: Label
var _land: Button
var _quay: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(Charte.VOILE, 0.86)  # charte § 12.7
	style.border_color = Color(Charte.CREME, 0.35)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 8.0
	add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", BuildingPanel.TITLE_SIZE)
	box.add_child(_title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 1)
	box.add_child(grid)
	for key: String in ROWS:
		_labels[key] = _label(LABELS[key], BuildingPanel.LABEL_COLOR)
		_values[key] = _label("—", BuildingPanel.VALUE_COLOR)
		_values[key].custom_minimum_size = Vector2(170.0, 0.0)
		_values[key].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		grid.add_child(_labels[key])
		grid.add_child(_values[key])
	_hint = _label("", BuildingPanel.LABEL_COLOR)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.custom_minimum_size = Vector2(240.0, 0.0)
	box.add_child(_hint)
	_land = _button("Débarquer", "Tout le monde descend sur la rive la plus proche")
	_land.pressed.connect(func() -> void: disembark_requested.emit())
	box.add_child(_land)
	_quay = _button("Rentrer au port", "Le bateau rejoint le quai le plus proche")
	_quay.pressed.connect(func() -> void: quay_requested.emit())
	box.add_child(_quay)
	visible = false

func _label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", BuildingPanel.FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	return label

func _button(text: String, tip: String) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 13)
	b.custom_minimum_size = Vector2(0.0, 36.0)
	return b

## Affiche la fiche de ces bateaux (aucun : le panneau se cache).
func show_boats(list: Array[Boat]) -> void:
	boats = list
	var on: bool = not list.is_empty()
	if visible != on:
		visible = on
		reset_size()
	if not on:
		return
	var one: Boat = list[0]
	var aboard: Array[Human] = []
	var places: int = 0
	var hp: float = 0.0
	var max_hp: float = 0.0
	for b: Boat in list:
		aboard.append_array(b.passengers)
		places += b.capacity()
		hp += b.health.hp
		max_hp += b.health.max_hp
	_put(_title, one.get_class_label() if list.size() == 1 else "%d bateaux" % list.size())
	_row("pv", "%d / %d" % [ceili(hp), roundi(max_hp)])
	_row("a_bord", "%d / %d%s" % [aboard.size(), places, "" if aboard.is_empty() else " : " + names(aboard)])
	var fishing := one as FishingBoat if list.size() == 1 else null
	_row("cale", "%d / %d nourriture" % [fishing.hold, fishing.hold_size()] if fishing != null else "")
	_row("attaque", "%d" % roundi(one.get_attack()) if list.size() == 1 and one.sheet_value("attaque", 0.0) > 0.0 else "")
	_row("fait", one.state_text() if list.size() == 1 else "")
	var hint: String = ""
	if list.size() == 1 and not one.has_crew():
		hint = one.empty_hint()
	_put(_hint, hint)
	_hint.visible = hint != ""
	_put(_land, "Débarquer (%d)" % aboard.size())
	_land.disabled = aboard.is_empty()
	_quay.disabled = aboard.is_empty()

## « Nolwenn, Erwan et 3 autres ».
static func names(units: Array[Human]) -> String:
	var parts: Array[String] = []
	for h: Human in units.slice(0, 3 if units.size() <= 3 else 2):
		parts.append(h.get_display_name())
	if units.size() > 3:
		return "%s et %d autres" % [", ".join(parts), units.size() - 2]
	if parts.size() < 2:
		return "".join(parts)
	return ", ".join(parts.slice(0, parts.size() - 1)) + " et " + parts[-1]

func _row(key: String, text: String) -> void:
	var on: bool = text != ""
	if (_labels[key] as Label).visible != on:
		(_labels[key] as Label).visible = on
		(_values[key] as Label).visible = on
		reset_size()
	if on:
		_put(_values[key], text)

func _put(node: Control, text: String) -> void:
	if node.get("text") != text:
		node.set("text", text)
		reset_size()

func get_title() -> String:
	return _title.text

func get_value_text(key: String) -> String:
	var label: Label = _values[key]
	return label.text if label.visible else ""

func get_land_button() -> Button:
	return _land
