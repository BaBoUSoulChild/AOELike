extends Control

class_name PauseBanner

## La pause (#146) : un bandeau « Pause » bien visible en haut de l'écran
## tant que le jeu est arrêté, et l'écoute des touches P et Échap, qui
## arrêtent et relancent le jeu. Le reste du jeu dort pendant la pause : ce
## nœud, lui, tourne toujours (PROCESS_MODE_ALWAYS), comme le menu,
## l'encyclopédie et la chronique, qu'on peut lire pendant la pause.

## Demandé quand la joueuse appuie sur P ou Échap.
signal toggle_requested

const TITLE: String = "Pause"
const HINT_MOUSE: String = "P ou Échap : reprendre · L'encyclopédie et la chronique restent ouvertes"
const HINT_TOUCH: String = "Touchez « Reprendre » pour relancer le jeu"
## Hauteur du bandeau sous le haut de l'écran, en pixels (sous l'objectif).
const TOP: float = 84.0

var title_label: Label
var hint_label: Label
## Faux tant qu'un panneau qui se ferme avec Échap est ouvert (encyclopédie,
## chronique) : Échap le ferme, sans toucher à la pause. Le jeu le fixe.
var escape_free: Callable = func() -> bool: return true
## Vrai tant qu'un panneau de lecture (encyclopédie, chronique) couvre le
## jeu : le bandeau, posé au-dessus des fiches et du tutoriel pour qu'on le
## voie, s'efface alors derrière lui. Le jeu le fixe.
var covered: Callable = func() -> bool: return false
var _wanted: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	anchor_left = 0.5
	anchor_right = 0.5
	offset_top = TOP
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.07, 0.1, 0.88)
	style.border_color = Color(0.95, 0.8, 0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 28.0
	style.content_margin_right = 28.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 2)
	panel.add_child(box)
	title_label = Label.new()
	title_label.text = TITLE
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 30)
	title_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	box.add_child(title_label)
	hint_label = Label.new()
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 14)
	hint_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.88))
	box.add_child(hint_label)
	set_touch(false)

## Le bandeau parle du doigt ou du clavier.
func set_touch(touch: bool) -> void:
	hint_label.text = Encyclopedia.french_spacing(HINT_TOUCH if touch else HINT_MOUSE)
	_center()

func show_banner(on: bool) -> void:
	_wanted = on
	visible = on and not covered.call()
	_center()

func _process(_delta: float) -> void:
	var show: bool = _wanted and not covered.call()
	if visible != show:
		visible = show

func _center() -> void:
	var panel: Control = get_child(0) as Control
	panel.reset_size()
	size = panel.size
	offset_left = -size.x * 0.5
	offset_right = size.x * 0.5
	offset_bottom = offset_top + size.y

## P et Échap : la pause et la reprise. Échap ferme d'abord un panneau ouvert
## (l'encyclopédie et la chronique le gèrent elles-mêmes).
func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_P or (key.keycode == KEY_ESCAPE and escape_free.call()):
		get_viewport().set_input_as_handled()
		toggle_requested.emit()
