extends PanelContainer

class_name BuildingPanel

## Fiche du bâtiment sélectionné (#53), en haut à gauche sous le bandeau des
## ressources : son nom, ses points de vie, son état, et pour un chantier
## son avancement et le bouton d'annulation. Les boutons de production du
## Town Center s'affichent juste dessous. Usure (#55) : l'entretien, le
## coefficient de destruction, et le bouton de reprise des fondations.

signal cancel_requested
signal refound_requested

const FONT_SIZE: int = 12
const TITLE_SIZE: int = 15
const LABEL_COLOR: Color = Color(0.8, 0.78, 0.7)
const VALUE_COLOR: Color = Color(1.0, 0.95, 0.55)
## Lignes de la fiche, dans l'ordre.
const ROWS: Array[String] = ["pv", "materiau", "etat", "avancement", "batisseurs", "fondations",
	"entretien", "coefficient", "reprise", "file"]
const LABELS: Dictionary = {
	"pv": "PV", "etat": "État", "avancement": "Avancement", "batisseurs": "Bâtisseurs",
	"fondations": "Fondations", "file": "En production", "materiau": "Matériau",
	"entretien": "Entretien", "coefficient": "Dégâts subis", "reprise": "Reprise",
}
## L'entretien en rouge sous 25 %, en orange sous 50 %.
const WARN_COLOR: Color = Color(1.0, 0.6, 0.3)
const DANGER_COLOR: Color = Color(1.0, 0.35, 0.3)

var building: Building = null
var _title: Label
var _labels: Dictionary = {}
var _values: Dictionary = {}
var _cancel: Button
var _refound: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.07, 0.06, 0.82)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 8.0
	add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", TITLE_SIZE)
	box.add_child(_title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 1)
	box.add_child(grid)
	for key: String in ROWS:
		_labels[key] = _make_label(LABELS[key], LABEL_COLOR)
		grid.add_child(_labels[key])
		_values[key] = _make_label("—", VALUE_COLOR)
		_values[key].custom_minimum_size = Vector2(110.0, 0.0)
		grid.add_child(_values[key])
	_cancel = Button.new()
	_cancel.text = "Annuler le chantier"
	_cancel.focus_mode = Control.FOCUS_NONE
	_cancel.add_theme_font_size_override("font_size", 13)
	_cancel.pressed.connect(func() -> void: cancel_requested.emit())
	box.add_child(_cancel)
	_refound = Button.new()
	_refound.focus_mode = Control.FOCUS_NONE
	_refound.add_theme_font_size_override("font_size", 13)
	_refound.tooltip_text = "Un artisan remonte la qualité des fondations"
	_refound.pressed.connect(func() -> void: refound_requested.emit())
	_refound.visible = false
	box.add_child(_refound)
	visible = false

func _make_label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	return label

## Affiche la fiche de ce bâtiment (ou cache le panneau). builders : le
## nombre d'humains qui bâtissent ce chantier.
func show_building(b: Building, builders: int = 0, can_afford: Callable = Callable()) -> void:
	building = b
	visible = b != null and is_instance_valid(b)
	if not visible:
		return
	var site: bool = not b.built and not b.is_ruined()
	_set_title(("Chantier : " + b.the_name()) if site else b.display_name())
	_set_value("pv", "%d / %d" % [ceili(b.health.hp), roundi(b.health.max_hp)])
	# le matériau (#70) : pas pour le Town Center, qui n'est pas construit
	_show_row("materiau", b.type_id != "town_center")
	_set_value("materiau", b.build_material)
	var state: String = DamageStates.label(b.damage_state)
	if site:
		state = Building.STAGE_LABELS[b.stage()]
	_set_value("etat", state)
	_show_row("avancement", site)
	_show_row("batisseurs", site)
	if site:
		_set_value("avancement", "%d %%" % floori(b.progress() * 100.0))
		_set_value("batisseurs", str(builders) if builders > 0 else "aucun")
	_show_row("fondations", b.built and not b.is_ruined())
	_set_value("fondations", "%d %%" % roundi(b.foundation_quality * 100.0))
	# usure (#55)
	var standing: bool = b.built and not b.is_ruined()
	_show_row("entretien", standing)
	_show_row("coefficient", standing)
	if standing:
		_set_value("entretien", "%d %%" % floori(b.upkeep * 100.0))
		var color: Color = DANGER_COLOR if b.is_crumbling() else (WARN_COLOR if b.is_neglected() else VALUE_COLOR)
		(_values["entretien"] as Label).add_theme_color_override("font_color", color)
		_set_value("coefficient", "×" + SelectionPanel._decimal(b.destruction_factor(), 2))
	_show_row("reprise", b.refound_pending())
	if b.refound_pending():
		_set_value("reprise", "%d %%" % floori(b.refound_progress() * 100.0))
	var can: bool = b.can_refound()
	if can:
		var cost: Dictionary = b.refound_cost()
		var text: String = "Reprendre les fondations (%s)" % Costs.text(cost)
		if _refound.text != text:
			_refound.text = text
			reset_size()
		_refound.disabled = can_afford.is_valid() and not can_afford.call(cost)
	if _refound.visible != can:
		_refound.visible = can
		reset_size()
	_show_row("file", b.get_queue_size() > 0)
	_set_value("file", str(b.get_queue_size()))
	if _cancel.visible != site:
		_cancel.visible = site
		reset_size()

func _set_title(text: String) -> void:
	if _title.text != text:
		_title.text = text
		reset_size()

func _show_row(key: String, on: bool) -> void:
	if (_labels[key] as Label).visible != on:
		(_labels[key] as Label).visible = on
		(_values[key] as Label).visible = on
		reset_size()

func _set_value(key: String, text: String) -> void:
	var label: Label = _values[key]
	if label.text != text:
		label.text = text

func get_value_text(key: String) -> String:
	var label: Label = _values[key]
	return label.text if label.visible else ""

func get_title() -> String:
	return _title.text

func get_cancel_button() -> Button:
	return _cancel

func get_refound_button() -> Button:
	return _refound
