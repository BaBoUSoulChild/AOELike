extends PanelContainer

class_name CavePanel

## Fiche de la grotte sélectionnée (#133), à la place de celle d'un
## bâtiment : qui l'habite, combien d'humains y sont à l'abri, et le bouton
## « Faire sortir ».

signal release_requested

var cave: Cave = null
var _title: Label
var _home: Label
var _shelter: Label
var _hint: Label
var _release: Button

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
	_title.text = "Grotte"
	box.add_child(_title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 1)
	box.add_child(grid)
	grid.add_child(_label("Habitants", BuildingPanel.LABEL_COLOR))
	_home = _label("—", BuildingPanel.VALUE_COLOR)
	_home.custom_minimum_size = Vector2(150.0, 0.0)
	grid.add_child(_home)
	grid.add_child(_label("À l'abri", BuildingPanel.LABEL_COLOR))
	_shelter = _label("—", BuildingPanel.VALUE_COLOR)
	grid.add_child(_shelter)
	_hint = _label("", BuildingPanel.LABEL_COLOR)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.custom_minimum_size = Vector2(230.0, 0.0)
	box.add_child(_hint)
	_release = Button.new()
	_release.focus_mode = Control.FOCUS_NONE
	_release.add_theme_font_size_override("font_size", 13)
	_release.custom_minimum_size = Vector2(0.0, 36.0)
	_release.pressed.connect(func() -> void: release_requested.emit())
	box.add_child(_release)
	visible = false

func _label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", BuildingPanel.FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	return label

## Affiche la fiche de cette grotte (ou cache le panneau).
func show_cave(c: Cave) -> void:
	cave = c
	var on: bool = c != null and is_instance_valid(c)
	if visible != on:
		visible = on
		reset_size()
	if not on:
		return
	var n: int = c.sheltered_count()
	var boars: int = c.pack.alive().size() if c.is_den() else 0
	_put(_home, ("une meute de %d sanglier%s" % [boars, "s" if boars > 1 else ""]) if boars > 0 else "personne")
	_put(_shelter, "%d / %d personnes" % [n, Cave.CAPACITY])
	var hint: String = "Une meute y vit : chassez-la avant de vous y abriter." if boars > 0 \
		else "Sélectionnez des villageois, puis visez la grotte : ils s'y abritent."
	_put(_hint, hint)
	_put(_release, "Faire sortir (%d)" % n)
	_release.disabled = n == 0

func _put(node: Control, text: String) -> void:
	if node.get("text") != text:
		node.set("text", text)
		reset_size()

func get_home_text() -> String:
	return _home.text

func get_shelter_text() -> String:
	return _shelter.text

func get_release_button() -> Button:
	return _release
