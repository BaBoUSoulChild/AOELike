extends PanelContainer

class_name CataclysmPanel

## Le mode Cataclysme (demande du PO du 20/12) : on choisit un cataclysme,
## sa force et s'il prévient (ses signes naturels, quelques secondes avant),
## puis on le déclenche au centre de l'écran. Un seul à la fois : le bouton
## attend que le choc soit passé.

## Le joueur déclenche ce cataclysme.
signal trigger_requested(kind: String, magnitude: int, with_signs: bool)

## La force, de 1 à 5 (l'échelle des séismes, décidée au #74).
const MAGNITUDES: Array[int] = [1, 2, 3, 4, 5]
const DEFAULT_MAGNITUDE: int = 3
const WIDTH: float = 290.0

var kind: String = "seisme"
var magnitude: int = DEFAULT_MAGNITUDE
var with_signs: bool = true
## Le cataclysme en route (annoncé, pas encore arrivé) ; null : aucun.
var pending: Apocalypses.Event = null
## Les secondes de jeu, pour dire « dans 7 s » (le planificateur).
var apocalypses: Apocalypses = null
## Ce qui dure après le choc (la tornade, #75) : une fonction qui rend
## {"texte": « Une tornade traverse la carte (encore 23 s). »} tant que ça
## dure, ou {} ; on ne déclenche rien d'autre en attendant.
var lasting: Callable = Callable()

var kind_buttons: Dictionary = {}
var magnitude_buttons: Dictionary = {}
var signs_check: CheckBox
var trigger_button: Button
var status: Label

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
	box.add_theme_constant_override("separation", 6)
	add_child(box)
	var title := _label("Déclencher un cataclysme", BuildingPanel.VALUE_COLOR)
	title.add_theme_font_size_override("font_size", BuildingPanel.TITLE_SIZE)
	box.add_child(title)
	# le type : un bouton par cataclysme en jeu (d'autres viendront)
	box.add_child(_label("Cataclysme", BuildingPanel.LABEL_COLOR))
	var kinds := HFlowContainer.new()
	var kind_group := ButtonGroup.new()
	for k: String in Apocalypses.KINDS:
		var b: Button = _toggle(str(Apocalypses.cfg().get_value(k, "court", Apocalypses.kind_name(k).capitalize())), kind_group)
		b.pressed.connect(choose_kind.bind(k))
		kinds.add_child(b)
		kind_buttons[k] = b
	box.add_child(kinds)
	# la force
	box.add_child(_label("Force (magnitude)", BuildingPanel.LABEL_COLOR))
	var mags := HBoxContainer.new()
	mags.add_theme_constant_override("separation", 4)
	var mag_group := ButtonGroup.new()
	for m: int in MAGNITUDES:
		var b: Button = _toggle(str(m), mag_group)
		b.custom_minimum_size = Vector2(40.0, 32.0)
		b.pressed.connect(choose_magnitude.bind(m))
		mags.add_child(b)
		magnitude_buttons[m] = b
	box.add_child(mags)
	signs_check = CheckBox.new()
	signs_check.focus_mode = Control.FOCUS_NONE
	signs_check.text = "Avec ses signes (%d s avant)" % int(Apocalypses.num("signes", "avance", 10.0))
	signs_check.add_theme_font_size_override("font_size", 13)
	signs_check.button_pressed = with_signs
	signs_check.toggled.connect(func(on: bool) -> void: with_signs = on)
	box.add_child(signs_check)
	trigger_button = Button.new()
	trigger_button.name = "Declencher"
	trigger_button.focus_mode = Control.FOCUS_NONE
	trigger_button.text = "Déclencher au centre de l'écran"
	trigger_button.add_theme_font_size_override("font_size", 14)
	trigger_button.custom_minimum_size = Vector2(0.0, 36.0)
	trigger_button.pressed.connect(func() -> void: trigger_requested.emit(kind, magnitude, with_signs))
	box.add_child(trigger_button)
	status = _label("", BuildingPanel.LABEL_COLOR)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size = Vector2(WIDTH, 0.0)
	box.add_child(status)
	choose_kind(Apocalypses.KINDS[0])
	choose_magnitude(DEFAULT_MAGNITUDE)
	refresh()

func _label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", color)
	return label

func _toggle(text: String, group: ButtonGroup) -> Button:
	var b := Button.new()
	b.text = text
	b.toggle_mode = true
	b.button_group = group
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(90.0, 32.0)
	Charte.style_toggle(b, 14)
	return b

func choose_kind(k: String) -> void:
	kind = k
	for id: String in kind_buttons:
		(kind_buttons[id] as Button).set_pressed_no_signal(id == k)

func choose_magnitude(m: int) -> void:
	magnitude = clampi(m, MAGNITUDES[0], MAGNITUDES[-1])
	for v: int in magnitude_buttons:
		(magnitude_buttons[v] as Button).set_pressed_no_signal(v == magnitude)

## Vrai tant que le cataclysme déclenché n'est pas arrivé : un seul à la fois.
func is_busy() -> bool:
	if pending != null and apocalypses != null and apocalypses.events.has(pending):
		return true
	return not _lasting().is_empty()

func _lasting() -> Dictionary:
	return lasting.call() if lasting.is_valid() else {}

## Le bouton et la ligne d'état : prêt, ou « Un séisme arrive dans 7 s ».
func refresh() -> void:
	if trigger_button == null:
		return
	var busy: bool = is_busy()
	trigger_button.disabled = busy
	var still: Dictionary = _lasting()
	if busy and not still.is_empty():
		status.text = Encyclopedia.french_spacing(str(still.get("texte", "")))
	elif busy:
		var left: int = ceili(maxf(0.0, pending.at - apocalypses.elapsed))
		var what: String = Apocalypses.kind_with_article(pending.kind)
		status.text = Encyclopedia.french_spacing("%s de magnitude %d arrive dans %d s." % [
			what.substr(0, 1).to_upper() + what.substr(1), pending.magnitude, left])
	else:
		pending = null
		status.text = Encyclopedia.french_spacing("Placez la caméra sur ce qui doit trembler, puis déclenchez. « Alarme » met le village à l'abri.")

func _process(_delta: float) -> void:
	if visible:
		refresh()
