extends PanelContainer

class_name EndScreen

## L'écran de fin de partie (#79, #145, #80), commun à tous les modes : victoire
## ou défaite, sa raison, la durée, un bilan tiré de la partie et de la
## chronique, puis « Rejouer cette carte » ou « Écran titre ». Le jeu est en
## pause derrière lui.

signal replay_requested
signal title_requested

const VICTORY_COLOR: Color = Color(0.95, 0.8, 0.35)
const DEFEAT_COLOR: Color = Color(0.9, 0.4, 0.35)
const WIDTH: float = 520.0

var title_label: Label
var reason_label: Label
var summary_label: Label
var replay_button: Button
var title_button: Button
var victory: bool = false

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group(NarratorBox.TRANSIENT_GROUP)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.13, 0.97)
	style.border_color = VICTORY_COLOR
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22.0)
	add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 34)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title_label)
	reason_label = Label.new()
	reason_label.add_theme_font_size_override("font_size", 17)
	reason_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reason_label.custom_minimum_size.x = WIDTH
	reason_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(reason_label)
	summary_label = Label.new()
	summary_label.add_theme_font_size_override("font_size", 15)
	summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_label.custom_minimum_size.x = WIDTH
	summary_label.modulate = Color(0.88, 0.88, 0.88)
	box.add_child(summary_label)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	box.add_child(buttons)
	replay_button = Button.new()
	replay_button.text = "Rejouer cette carte"
	replay_button.custom_minimum_size = Vector2(200, 44)
	replay_button.pressed.connect(func() -> void: replay_requested.emit())
	buttons.add_child(replay_button)
	title_button = Button.new()
	title_button.text = "Écran titre"
	title_button.custom_minimum_size = Vector2(200, 44)
	title_button.pressed.connect(func() -> void: title_requested.emit())
	buttons.add_child(title_button)

## Affiche la fin : `lines`, les lignes du bilan.
func show_end(won: bool, reason: String, lines: Array[String], title: String = "") -> void:
	victory = won
	title_label.text = title if title != "" else ("Victoire !" if won else "Défaite")
	title_label.add_theme_color_override("font_color", VICTORY_COLOR if won else DEFEAT_COLOR)
	(get_theme_stylebox("panel") as StyleBoxFlat).border_color = VICTORY_COLOR if won else DEFEAT_COLOR
	reason_label.text = Encyclopedia.french_spacing(reason)
	summary_label.text = Encyclopedia.french_spacing("\n".join(lines))
	visible = true
	reset_size()
	position = (get_viewport_rect().size - size) * 0.5

## Durée écrite : « 32 min », « 1 h 05 ».
static func duration_text(seconds: float) -> String:
	var minutes: int = floori(seconds / 60.0)
	if minutes < 60:
		return "%d min" % minutes
	@warning_ignore("integer_division")
	return "%d h %02d" % [minutes / 60, minutes % 60]
