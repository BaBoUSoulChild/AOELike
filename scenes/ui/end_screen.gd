extends PanelContainer

class_name EndScreen

## L'écran de fin de partie (#79, #145, #80), commun à tous les modes : victoire
## ou défaite, sa raison, la durée, un bilan tiré de la partie et de la
## chronique, puis « Rejouer cette carte » ou « Écran titre ». Le jeu est en
## pause derrière lui.

signal replay_requested
signal title_requested
## « Continuer librement » : la partie est gardée (« À suivre… »).
signal continue_requested

## La charte (§ 12.7) : un parchemin, comme les Réglages de l'écran titre ;
## le titre en Cinzel, or pour une victoire, brique pour une défaite.
const VICTORY_COLOR: Color = Charte.OR
const DEFEAT_COLOR: Color = Charte.ROUGE
const WIDTH: float = 520.0

var title_label: Label
var reason_label: Label
var summary_label: Label
var replay_button: Button
var title_button: Button
var continue_button: Button
var victory: bool = false

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group(NarratorBox.TRANSIENT_GROUP)
	add_theme_stylebox_override("panel", Charte.parchment_box(Charte.OR_SOMBRE, 3))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	title_label = Label.new()
	Charte.style_heading(title_label)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title_label)
	box.add_child(Charte.rule(320, 14))
	reason_label = Label.new()
	Charte.style_text(reason_label, Charte.SIZE_TEXT + 2, Charte.PRUNE, true)
	reason_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reason_label.custom_minimum_size.x = WIDTH
	reason_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(reason_label)
	summary_label = Label.new()
	Charte.style_text(summary_label, Charte.SIZE_TEXT, Charte.PRUNE_MOYEN)
	summary_label.add_theme_constant_override("line_spacing", 2)
	summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_label.custom_minimum_size.x = WIDTH
	box.add_child(summary_label)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	box.add_child(buttons)
	continue_button = Button.new()
	continue_button.text = "Continuer librement"
	continue_button.custom_minimum_size = Vector2(200, 46)
	Charte.style_button(continue_button, Charte.Kind.MAIN, Charte.SIZE_BUTTON + 1)
	continue_button.pressed.connect(func() -> void: continue_requested.emit())
	buttons.add_child(continue_button)
	replay_button = Button.new()
	replay_button.text = "Rejouer cette carte"
	replay_button.custom_minimum_size = Vector2(210, 46)
	Charte.style_button(replay_button, Charte.Kind.MAIN, Charte.SIZE_BUTTON + 1)
	replay_button.pressed.connect(func() -> void: replay_requested.emit())
	buttons.add_child(replay_button)
	title_button = Button.new()
	title_button.text = "Écran titre"
	title_button.custom_minimum_size = Vector2(210, 46)
	Charte.style_button(title_button, Charte.Kind.NORMAL, Charte.SIZE_BUTTON + 1)
	title_button.pressed.connect(func() -> void: title_requested.emit())
	buttons.add_child(title_button)

## Affiche la fin : `lines`, les lignes du bilan ; `going_on` : on peut
## continuer la partie, et rejouer n'est plus le premier choix.
func show_end(won: bool, reason: String, lines: Array[String], title: String = "", going_on: bool = false) -> void:
	continue_button.visible = going_on
	for b: Button in [replay_button, title_button]:
		b.custom_minimum_size.x = 150.0 if going_on else 210.0
	Charte.style_button(replay_button, Charte.Kind.NORMAL if going_on else Charte.Kind.MAIN, Charte.SIZE_BUTTON + 1)
	victory = won
	title_label.text = title if title != "" else ("Victoire !" if won else "Défaite")
	title_label.add_theme_color_override("font_color", VICTORY_COLOR if won else DEFEAT_COLOR)
	(get_theme_stylebox("panel") as StyleBoxFlat).border_color = Charte.OR_SOMBRE if won else Charte.ROUGE_SOMBRE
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
