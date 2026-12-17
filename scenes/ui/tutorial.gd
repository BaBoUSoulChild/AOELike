extends Control

class_name Tutorial

## Le tutoriel « Apprendre à jouer » (#149) : six étapes, chacune validée
## toute seule dès que l'action est faite (cueillir des baies, produire un
## villageois, couper du bois, bâtir une maison, bâtir une caserne, former un
## soldat). Un cadre en haut de l'écran donne la consigne et la progression
## (« 3 / 6 ») ; une flèche montre ce qu'il faut toucher sur la carte, un
## cadre doré le bouton à cliquer. On peut passer une étape ou quitter le
## tutoriel à tout moment. Pendant le tutoriel, le narrateur ne parle que de
## l'étape en cours (Game.narrate). Textes et réglages : resources/tutoriel.cfg.

signal step_done(index: int)
signal finished
signal quit

const PATH: String = "res://resources/tutoriel.cfg"
const WIDTH: float = 560.0
const TOP: float = 48.0
## Les étapes sont revues tous les combien, en secondes.
const CHECK_EVERY: float = 0.25
const GOLD: Color = Color(1.0, 0.82, 0.3)

static var _cfg: ConfigFile = null

var game: Node2D = null
var steps: Array[String] = []
var index: int = 0
var active: bool = false
var touch: bool = false
var _check_timer: float = 0.0
## Au départ de l'étape « villageois » : les recrues déjà comptées.
var _recruits_at_start: int = 0

var _panel: PanelContainer
var _progress: Label
var _title: Label
var _text: Label
var skip_button: Button
var quit_button: Button
## La flèche au-dessus de la cible sur la carte, et le cadre autour d'un bouton.
var pointer: TutorialPointer

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		if _cfg.load(PATH) != OK:
			push_error("Tutoriel illisible (%s)" % PATH)
	return _cfg

static func step_ids() -> Array[String]:
	var out: Array[String] = []
	for s: Variant in cfg().get_value("general", "etapes", []):
		out.append(str(s))
	return out

static func bonus_gold() -> int:
	return int(cfg().get_value("general", "or", 0))

static func title_of(id: String) -> String:
	return str(cfg().get_value(id, "titre", id))

static func instruction(id: String, on_touch: bool) -> String:
	return str(cfg().get_value(id, "doigt" if on_touch else "souris", ""))

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	pointer = TutorialPointer.new()
	add_child(pointer)
	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.09, 0.12, 0.94)
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12.0)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_panel.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	box.add_child(head)
	_progress = Label.new()
	_progress.add_theme_font_size_override("font_size", 15)
	_progress.add_theme_color_override("font_color", GOLD)
	head.add_child(_progress)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 18)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = WIDTH - 24.0
	_text.add_theme_font_size_override("font_size", 15)
	box.add_child(_text)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)
	skip_button = Button.new()
	skip_button.text = "Passer l'étape"
	skip_button.focus_mode = Control.FOCUS_NONE
	skip_button.pressed.connect(skip)
	buttons.add_child(skip_button)
	quit_button = Button.new()
	quit_button.text = "Quitter le tutoriel"
	quit_button.focus_mode = Control.FOCUS_NONE
	quit_button.pressed.connect(stop)
	buttons.add_child(quit_button)
	visible = false

## Lance le tutoriel sur cette partie.
func start(g: Node2D) -> void:
	game = g
	steps = step_ids()
	index = 0
	active = true
	visible = true
	_enter_step()

func current() -> String:
	return steps[index] if active and index < steps.size() else ""

func _enter_step() -> void:
	_recruits_at_start = int(game.tally["recrues"])
	_refresh_text()
	game.narrate("tutoriel_" + current())

func _refresh_text() -> void:
	if not active:
		return
	var id: String = current()
	_progress.text = "%d / %d" % [index + 1, steps.size()]
	_title.text = title_of(id)
	_text.text = Encyclopedia.french_spacing(instruction(id, touch))
	_panel.reset_size()
	var view: Vector2 = get_viewport_rect().size
	_panel.position = Vector2((view.x - _panel.size.x) * 0.5, TOP)

## L'étape suivante : le tutoriel se termine après la sixième.
func next() -> void:
	if not active:
		return
	step_done.emit(index)
	index += 1
	if index >= steps.size():
		visible = false
		pointer.clear()
		# encore actif pendant la fin : le narrateur ne parle que du tutoriel
		finished.emit()
		active = false
		return
	_enter_step()

## « Passer l'étape ».
func skip() -> void:
	next()

## « Quitter le tutoriel » : la partie continue, sans guide.
func stop() -> void:
	if not active:
		return
	active = false
	visible = false
	pointer.clear()
	quit.emit()

func set_touch(on: bool) -> void:
	if touch != on:
		touch = on
		_refresh_text()

func _process(delta: float) -> void:
	if not active or game == null:
		return
	set_touch(bool(game.get("_touch_mode")))
	_check_timer -= delta
	if _check_timer <= 0.0:
		_check_timer = CHECK_EVERY
		if is_step_done(current()):
			next()
			if not active:
				return
	_aim()

# -------------------------------------------------------------------------------
# Les étapes : faites ?
# -------------------------------------------------------------------------------
## Vrai quand l'action de l'étape est faite (ou en train de se faire).
func is_step_done(id: String) -> bool:
	match id:
		"baies":
			return _someone_on(func(r: ResourceNode) -> bool: return r.berries)
		"villageois":
			return int(game.tally["recrues"]) > _recruits_at_start \
				or game._town_center.get_queue().has("villageois")
		"bois":
			return _someone_on(func(r: ResourceNode) -> bool: return r.resource_type == ResourceNode.Type.WOOD)
		"maison":
			return _finished("maison") != null
		"caserne":
			return _finished("caserne") != null
		"soldat":
			for h: Human in game._villagers:
				if h.class_id == "soldat" and not h.is_dead():
					return true
			return false
	return false

## Un des villageois récolte (ou part récolter) une ressource de ce genre.
func _someone_on(kind: Callable) -> bool:
	for h: Human in game._villagers:
		var r: ResourceNode = h._target_resource
		if r != null and is_instance_valid(r) and not h.is_dead() and kind.call(r) \
				and h._state in [Unit.State.GOING_TO_RES, Unit.State.COLLECTING]:
			return true
	return false

## Un bâtiment de ce type terminé et debout, ou null.
func _finished(type_id: String) -> Building:
	for b: Building in game._buildings:
		if b.type_id == type_id and b.built and not b.is_ruined():
			return b
	return null

## Vrai si quelqu'un bâtit (ou part bâtir) ce chantier.
func _has_builders(site: Building) -> bool:
	for h: Human in game._villagers:
		if not h.is_dead() and h.get_build_target() == site:
			return true
	return false

## Un chantier de ce type en cours, ou null.
func _site(type_id: String) -> Building:
	for b: Building in game._buildings:
		if b.type_id == type_id and not b.built and not b.is_ruined():
			return b
	return null

# -------------------------------------------------------------------------------
# Ce qu'il faut toucher
# -------------------------------------------------------------------------------
func _aim() -> void:
	var t: Variant = target()
	if t is Control:
		pointer.point_ui(t)
	elif t is Node2D:
		pointer.point_world(game, (t as Node2D).position)
	else:
		pointer.clear()

## Ce que la joueuse doit toucher maintenant : un objet de la carte (Node2D),
## un bouton (Control), ou null (rien à montrer).
func target() -> Variant:
	var selected: Array = game._selected_units
	match current():
		"baies":
			return _resource_target(selected, func(r: ResourceNode) -> bool: return r.berries)
		"bois":
			return _resource_target(selected, func(r: ResourceNode) -> bool:
				return r.resource_type == ResourceNode.Type.WOOD and not r.berries)
		"villageois":
			if game._selected_building != game._town_center:
				return game._town_center
			return game._produce_button
		"maison", "caserne":
			var site: Building = _site(current())
			if site != null:
				return null if _has_builders(site) else site
			if game._placing != "":
				return null
			if selected.is_empty():
				return _a_villager()
			# au doigt, la fiche réduite après un ordre cache le menu : son ▸ le rouvre
			if game._selection_panel.collapsed:
				return game._selection_panel._fold
			var b: Button = game._build_menu.get_button(current())
			return b if b != null and b.is_visible_in_tree() else null
		"soldat":
			var barracks: Building = _finished("caserne")
			if barracks == null:
				return null
			if game._selected_building != barracks:
				return barracks
			var buttons: Array = game._product_buttons.get("soldat", [])
			return buttons[0] if not buttons.is_empty() else null
	return null

func _resource_target(selected: Array, kind: Callable) -> Variant:
	if selected.is_empty():
		return _a_villager()
	var from: Vector2 = (selected[0] as Node2D).position
	var best: ResourceNode = null
	for r: ResourceNode in game._resource_nodes:
		if is_instance_valid(r) and not r.is_depleted() and kind.call(r):
			if best == null or from.distance_squared_to(r.position) < from.distance_squared_to(best.position):
				best = r
	return best

## Un villageois à sélectionner : un inactif d'abord.
func _a_villager() -> Human:
	var idle: Array = game.idle_villagers()
	if not idle.is_empty():
		return idle[0]
	for h: Human in game._villagers:
		if h.class_id == "villageois" and h.can_be_picked():
			return h
	return null

func get_title() -> String:
	return _title.text

func get_text() -> String:
	return _text.text

func get_progress() -> String:
	return _progress.text
