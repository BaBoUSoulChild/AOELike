extends PanelContainer

class_name GameMenu

## Le menu de la partie (bouton « Menu ») : la vitesse de jeu, qui peut
## changer en cours de partie (#57), l'interrupteur « Ambiance » et son
## intensité (#51), le volume de la musique et des bruitages, puis reprendre ou quitter. Les choix sont gardés d'une
## partie à l'autre (Settings). Ouvert, il met le jeu en pause (#146) :
## « Reprendre » le relance.

signal speed_changed
signal ambience_changed
signal quit_requested
## « Rejouer cette carte » (#132) : une nouvelle partie, même graine.
signal replay_requested
## Ouvert et refermé (#146) : le jeu se met en pause, puis repart.
signal opened
signal closed

const SPEED_HELP: String = "Elle accélère tout le jeu : les personnages, la production et le calendrier.\nUn mois dure 1 heure (lente), 30 minutes (normale) ou 15 minutes (rapide)."
const EDGE_HELP: String = "La souris contre un bord de l'écran fait glisser la caméra (ordinateur)"
const AMBIENCE_HELP: String = "Nuages, vent, oiseaux, petite faune, fumée. Coupée, le décor ne bouge plus.\nL'intensité dose le nombre d'oiseaux, la fréquence des nuages et la force du vent."

var speed_choice: OptionButton
var ambience_check: CheckButton
var icons_check: CheckButton
var edge_check: CheckButton
var intensity_choice: OptionButton
var music_choice: OptionButton
var sfx_choice: OptionButton
var nature_choice: OptionButton
var resume_button: Button
var quit_button: Button
var seed_label: Label
var replay_button: Button
## La graine de la carte en cours (#132).
var map_seed: int = 0

func _ready() -> void:
	visible = false
	# il reste utilisable pendant la pause qu'il provoque (#146)
	process_mode = Node.PROCESS_MODE_ALWAYS
	# panneau qu'on ouvre et qu'on referme, comme l'encyclopédie : fermé, il
	# n'est placé qu'à l'ouverture, et ne compte pas parmi l'interface que les
	# ressources du départ doivent éviter
	add_to_group(NarratorBox.TRANSIENT_GROUP)
	# la charte (§ 12.7) : un parchemin, comme les Réglages de l'écran titre
	theme = Charte.panel_theme()
	var style: StyleBoxFlat = Charte.parchment_box()
	style.set_content_margin_all(20.0)
	add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	var title := Label.new()
	title.text = "Menu"
	Charte.style_heading(title, 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(Charte.rule(260, 14))
	speed_choice = OptionButton.new()
	for i in Settings.SPEED_LABELS.size():
		speed_choice.add_item(Settings.SPEED_LABELS[i], i)
	_row(box, "Vitesse de jeu", speed_choice)
	_help(box, SPEED_HELP)
	speed_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_game_speed(i as Settings.Speed)
		speed_changed.emit())
	ambience_check = CheckButton.new()
	ambience_check.text = "Ambiance"
	box.add_child(ambience_check)
	ambience_check.toggled.connect(func(on: bool) -> void:
		Settings.set_ambience(on)
		intensity_choice.disabled = not on
		ambience_changed.emit())
	intensity_choice = OptionButton.new()
	for i in Settings.INTENSITY_LABELS.size():
		intensity_choice.add_item(Settings.INTENSITY_LABELS[i], i)
	_row(box, "Intensité", intensity_choice)
	_help(box, AMBIENCE_HELP)
	intensity_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_intensity(i as Settings.Intensity)
		ambience_changed.emit())
	# la musique, les bruitages et la nature (8 bits), chacun son volume, sur une ligne
	var sound := HBoxContainer.new()
	sound.add_theme_constant_override("separation", 12)
	box.add_child(sound)
	music_choice = _sound_choice(sound, "Musique", Settings.SOUND_LABELS)
	music_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_music_level(i)
		Music.apply_volumes())
	sfx_choice = _sound_choice(sound, "Bruitages", Settings.SFX_LABELS)
	sfx_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_sfx_level(i)
		Music.apply_volumes())
	nature_choice = _sound_choice(sound, "Nature", Settings.SOUND_LABELS)
	nature_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_nature_level(i)
		Music.apply_volumes())
	# les icônes d'action au-dessus des villageois (#151)
	# et le défilement par les bords de l'écran, sur la même ligne
	var checks := HBoxContainer.new()
	checks.add_theme_constant_override("separation", 24)
	box.add_child(checks)
	icons_check = CheckButton.new()
	icons_check.text = "Icônes d'action"
	icons_check.tooltip_text = "Une petite icône au-dessus de chaque villageois dit ce qu'il fait"
	checks.add_child(icons_check)
	icons_check.toggled.connect(func(on: bool) -> void: Settings.set_action_icons(on))
	edge_check = CheckButton.new()
	edge_check.text = "Défilement par les bords"
	edge_check.tooltip_text = EDGE_HELP
	checks.add_child(edge_check)
	edge_check.toggled.connect(func(on: bool) -> void: Settings.set_edge_scroll(on))
	# la graine de la carte (#132) : affichée, et rejouable
	var seed_row := HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 12)
	box.add_child(seed_row)
	seed_label = Label.new()
	seed_label.custom_minimum_size.x = 120.0
	seed_row.add_child(seed_label)
	replay_button = Button.new()
	replay_button.text = "Rejouer cette carte"
	replay_button.pressed.connect(func() -> void: replay_requested.emit())
	seed_row.add_child(replay_button)
	_help(box, "Une même graine donne toujours la même carte. Notez-la pour la rejouer, ou la partager.")
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	box.add_child(buttons)
	resume_button = Button.new()
	resume_button.text = "Reprendre"
	Charte.style_button(resume_button, Charte.Kind.MAIN)
	resume_button.pressed.connect(close)
	buttons.add_child(resume_button)
	quit_button = Button.new()
	quit_button.text = "Quitter la partie"
	Charte.style_button(quit_button, Charte.Kind.NORMAL)
	quit_button.pressed.connect(func() -> void: quit_requested.emit())
	buttons.add_child(quit_button)
	set_anchors_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH

func _row(box: VBoxContainer, label_text: String, control: Control) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size.x = 120.0
	row.add_child(label)
	row.add_child(control)

func _sound_choice(row: HBoxContainer, label_text: String, labels: Array[String]) -> OptionButton:
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size.x = 120.0 if row.get_child_count() == 0 else 0.0
	row.add_child(label)
	var choice := OptionButton.new()
	for i in labels.size():
		choice.add_item(labels[i], i)
	row.add_child(choice)
	return choice

func _help(box: VBoxContainer, text: String) -> void:
	var help := Label.new()
	help.text = text
	Charte.style_text(help, 13, Charte.PRUNE_MOYEN)
	box.add_child(help)

## Ouvre le menu sur les réglages du moment.
func open() -> void:
	Settings.ensure_loaded()
	speed_choice.selected = int(Settings.game_speed)
	ambience_check.set_pressed_no_signal(Settings.ambience)
	icons_check.set_pressed_no_signal(Settings.action_icons)
	edge_check.set_pressed_no_signal(Settings.edge_scroll)
	intensity_choice.selected = int(Settings.intensity)
	intensity_choice.disabled = not Settings.ambience
	music_choice.selected = Settings.music_level
	sfx_choice.selected = Settings.sfx_level
	nature_choice.selected = Settings.nature_level
	seed_label.text = "Graine : %d" % map_seed
	visible = true
	reset_size()
	position = (get_viewport_rect().size - size) * 0.5
	opened.emit()

func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()

func toggle() -> void:
	if visible:
		close()
	else:
		open()
