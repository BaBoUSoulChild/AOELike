extends PanelContainer

class_name SelectionPanel

## Panneau de sélection (#62) : la fiche de caractéristiques du personnage
## sélectionné, en haut à gauche sous le bandeau des ressources. Il ne
## s'affiche que pour un seul personnage sélectionné. En titre : son humeur
## en petit visage, son prénom et sa classe (#83).

const FONT_SIZE: int = 12
const TITLE_SIZE: int = 15
const LABEL_COLOR: Color = Color(0.8, 0.78, 0.7)
const VALUE_COLOR: Color = Color(1.0, 0.95, 0.55)
## Tempérament (#39) : il riposte (vert) ou il fuit (orange).
const BRAVE_COLOR: Color = Color(0.55, 0.9, 0.45)
const FEARFUL_COLOR: Color = Color(1.0, 0.62, 0.3)
const CLASS_COLOR: Color = Color(0.7, 0.68, 0.6)
## Humeur (#83) : content, neutre, mécontent (MoodFace.COLORS).
const MOOD_WORDS: Array[String] = ["content", "neutre", "mécontent"]

var unit: Unit = null
var _title: Label
var _class_label: Label
var _face: MoodFace
var _values: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP  # un clic sur le panneau ne sélectionne rien derrière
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
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	box.add_child(head)
	_face = MoodFace.new()
	head.add_child(_face)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", TITLE_SIZE)
	head.add_child(_title)
	_class_label = _make_label("", CLASS_COLOR)
	_class_label.size_flags_vertical = Control.SIZE_SHRINK_END
	head.add_child(_class_label)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 1)
	box.add_child(grid)
	var keys: Array[String] = UnitStats.KEYS.duplicate()
	keys.append_array(["potentiel", "courage", "humeur"])
	var extra: Dictionary = {"potentiel": "Potentiel", "courage": "Courage", "humeur": "Humeur"}
	for key: String in keys:
		grid.add_child(_make_label(UnitStats.LABELS.get(key, extra.get(key, key)), LABEL_COLOR))
		_values[key] = _make_label("—", VALUE_COLOR)
		_values[key].custom_minimum_size = Vector2(58.0, 0.0)
		grid.add_child(_values[key])
	visible = false

func _make_label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	return label

## Affiche la fiche de ce personnage (ou cache le panneau s'il n'en a pas).
func show_unit(u: Unit) -> void:
	unit = u
	visible = u != null and u.stats != null
	if not visible:
		return
	_title.text = u.get_display_name()
	# un humain a un prénom : on rappelle sa classe à côté
	_class_label.text = u.get_class_label() if u.get_display_name() != u.get_class_label() else ""
	var human := u as Human
	_face.visible = human != null
	_set_value("humeur", "—")
	if human != null:
		var level: Mood.Level = human.mood.level()
		_face.level = level
		_set_value("humeur", gendered(MOOD_WORDS[level], human.female))
		(_values["humeur"] as Label).add_theme_color_override("font_color", MoodFace.COLORS[level])
	for key: String in UnitStats.KEYS:
		_set_value(key, format_stat(key, u.stats.get_stat(key)))
	# PV : actuels sur maximum (#38)
	_set_value("pv", "%d / %d" % [ceili(u.health.hp), roundi(u.health.max_hp)])
	_set_value("potentiel", _decimal(u.stats.potential, 2))
	# tempérament (#39) : il riposte ou il fuit
	_set_value("courage", gendered("courageux" if u.stats.brave else "peureux", u.is_female()))
	(_values["courage"] as Label).add_theme_color_override("font_color", BRAVE_COLOR if u.stats.brave else FEARFUL_COLOR)

func _set_value(key: String, text: String) -> void:
	var label: Label = _values[key]
	if label.text != text:
		label.text = text

## Accord au féminin : courageux → courageuse, peureux → peureuse,
## content → contente ; « neutre » ne change pas.
static func gendered(word: String, female: bool) -> String:
	if not female:
		return word
	if word.ends_with("eux"):
		return word.trim_suffix("x") + "se"
	if word.ends_with("e"):
		return word
	return word + "e"

func get_value_text(key: String) -> String:
	return (_values[key] as Label).text

## Une valeur telle que le joueur la lit.
static func format_stat(key: String, v: float) -> String:
	match key:
		"portee":
			return "contact" if v < 0.05 else "%s tuiles" % _decimal(v, 1)
		"cadence":
			return "—" if v < 0.05 else "1 / %s s" % _decimal(v, 1)
		"vision":
			return "%s tuiles" % _decimal(v, 1)
		"vitesse":
			return "%d px/s" % roundi(v)
	return _decimal(v, 1)

## Nombre à la française : virgule, sans décimale inutile.
static func _decimal(v: float, digits: int) -> String:
	if absf(v - roundf(v)) < 0.5 * pow(10.0, -digits):
		return str(roundi(v))
	return String.num(v, digits).replace(".", ",")
