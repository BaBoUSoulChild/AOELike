extends Control

class_name StoryScene

## Une scène de dialogue du mode Histoire (chapitre 2, demande du PO du 23/12) :
## des bandes de cinéma, la vue sur celui qui parle, et en bas son portrait,
## son nom et sa réplique. On touche l'écran (ou Espace) pour la suite ; sans
## rien faire, elle vient seule, le temps de lire. « Passer la scène » va tout
## de suite à la fin.
##
## Les répliques viennent de resources/histoire.cfg : ["kevin", "Non."], et les
## gestes, ["*", "corne"], que joue celui qui a lancé la scène (`stage`). Tant
## qu'elle dure, le reste de l'interface s'efface et la carte ne répond plus.
## Les durées sont réelles : la vitesse du jeu ne change pas le temps de lire.

signal ended

const STAGE: String = "*"
const PORTRAIT: String = "res://assets/shared/ui/portrait_%s.png"
## La hauteur des bandes, et leur glissement au début.
const BAR: float = 44.0
const BAR_TIME: float = 0.4
const BOX_WIDTH: float = 720.0
const BOX_HEIGHT: float = 124.0
const FACE: float = 96.0
const NAME_SIZE: int = 20
const TEXT_SIZE: int = 22
## Le texte s'écrit à tant de lettres par seconde ; il reste ensuite le temps
## de lire : tant de secondes, plus tant par lettre.
const LETTERS: float = 48.0
const READ_BASE: float = 1.5
const READ_LETTER: float = 0.055
## Un tap trop rapproché du précédent ne compte pas : on ne saute pas deux
## répliques d'un double tap.
const TAP_GAP: float = 0.18
## La vue rejoint celui qui parle.
const LOOK_RATE: float = 4.0
const LOOK_ZOOM: float = 1.15
## Tant que celui qui parle est bien visible, à cette part de l'écran du
## milieu, la vue ne bouge pas : on ne la balance pas à chaque réplique.
const CALM: Vector2 = Vector2(0.24, 0.2)
## Celui qui parle est un peu au-dessus du milieu, hors de la boîte.
const LOOK_AT: float = 0.42

var game: Node2D = null
## Joue un geste : (nom) -> Callable qui dit s'il est fini, ou Callable().
var stage: Callable = Callable()
## Coupe court à un geste en cours : (nom).
var hurry: Callable = Callable()
## Où est celui qui parle : (rôle) -> Vector2 (INF : la vue ne bouge pas).
var place_of: Callable = Callable()
## Son nom : (rôle) -> String.
var name_of: Callable = Callable()

var playing: bool = false
var lines: Array = []
var at: int = -1
## Ce que suit la vue : (() -> Vector2), et son zoom.
var look: Callable = Callable()
var zoom: float = LOOK_ZOOM

var _busy: Callable = Callable()
var _gesture: String = ""
var _shown: float = 0.0
var _bars: float = 0.0
var _moving: bool = false
var _last_tap: float = 1.0
var _hidden: Dictionary = {}
var _top: ColorRect
var _bottom: ColorRect
var _box: PanelContainer
var _face: TextureRect
var _name: Label
var _text: Label
var _next: Label
var skip_button: Button

func _init() -> void:
	name = "Scene"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# en pause, elle s'efface derrière le menu, et attend
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	_top = _bar(Control.PRESET_TOP_WIDE)
	_bottom = _bar(Control.PRESET_BOTTOM_WIDE)
	_box = PanelContainer.new()
	var style: StyleBoxFlat = Charte.veil_box(Charte.OR, 0.95, 12)
	style.set_border_width_all(2)
	style.set_content_margin_all(12.0)
	_box.add_theme_stylebox_override("panel", style)
	add_child(_box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_box.add_child(row)
	_face = TextureRect.new()
	_face.custom_minimum_size = Vector2(FACE, FACE)
	_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(_face)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(words)
	_name = Label.new()
	Charte.style_text(_name, NAME_SIZE, Charte.OR, true)
	words.add_child(_name)
	_text = Label.new()
	Charte.style_text(_text, TEXT_SIZE, Charte.CREME)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	words.add_child(_text)
	_next = Label.new()
	_next.text = "Suite ▸"
	Charte.style_text(_next, Charte.SIZE_SMALL, Charte.OR)
	_next.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	words.add_child(_next)
	skip_button = Button.new()
	skip_button.text = "Passer la scène ▸▸"
	skip_button.focus_mode = Control.FOCUS_NONE
	Charte.style_button(skip_button, Charte.Kind.QUIET, Charte.SIZE_SMALL)
	skip_button.pressed.connect(skip)
	add_child(skip_button)

func _bar(preset: Control.LayoutPreset) -> ColorRect:
	var r := ColorRect.new()
	r.color = Charte.VOILE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	r.set_anchors_and_offsets_preset(preset)
	return r

# --- Le déroulé ---------------------------------------------------------------------
func play(what: Array) -> void:
	lines = what
	at = -1
	playing = true
	visible = true
	_bars = 0.0
	look = Callable()
	zoom = LOOK_ZOOM
	_hide_the_rest()
	_box.visible = false
	_layout()
	advance()

## La réplique ou le geste suivant.
func advance() -> void:
	at += 1
	_shown = 0.0
	_busy = Callable()
	_gesture = ""
	if at >= lines.size():
		_finish()
		return
	var line: Array = lines[at]
	var who: String = str(line[0])
	if who == STAGE:
		_gesture = str(line[1])
		_box.visible = false
		_busy = stage.call(_gesture) if stage.is_valid() else Callable()
		if not _busy.is_valid():
			advance()
		return
	var path: String = PORTRAIT % who
	_face.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
	_face.visible = _face.texture != null
	_name.text = str(name_of.call(who)) if name_of.is_valid() else who
	_name.visible = _name.text != ""
	_text.text = Encyclopedia.french_spacing(str(line[1]))
	_text.visible_characters = 0
	_box.visible = true
	if place_of.is_valid() and place_of.call(who) != Vector2.INF:
		look = place_of.bind(who)
		zoom = LOOK_ZOOM
	if game != null:
		game.play_sfx("babil", Vector2.INF, -8.0)
	_layout()

func current_text() -> String:
	return _text.text if _box.visible else ""

func current_name() -> String:
	return _name.text if _box.visible else ""

## Un fondu au noir ; `change` est appelé dans le noir. Rend de quoi savoir
## quand la vue est revenue.
const CUT_TIME: float = 0.5
var _black: ColorRect = null

func cut(change: Callable) -> Callable:
	if _black == null:
		_black = ColorRect.new()
		_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_black)
		_black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_black.color = Color(0.0, 0.0, 0.0, 0.0)
	_black.show()
	var state: Array[bool] = [false]
	var t: Tween = create_tween().set_speed_scale(1.0 / maxf(0.01, Engine.time_scale))
	t.tween_property(_black, "color:a", 1.0, CUT_TIME)
	t.tween_callback(change)
	t.tween_interval(0.25)
	t.tween_property(_black, "color:a", 0.0, CUT_TIME)
	t.tween_callback(func() -> void:
		_black.hide()
		state[0] = true)
	return func() -> bool: return state[0]

## Un tap : le texte s'affiche en entier, puis la suite. Pendant un geste,
## on va à sa fin.
func tap() -> void:
	if not playing or _last_tap < TAP_GAP:
		return
	_last_tap = 0.0
	if _gesture != "":
		if hurry.is_valid():
			hurry.call(_gesture)
		return
	if _shown * LETTERS < _text.text.length():
		_shown = _text.text.length() / LETTERS
		return
	advance()

## Tous les gestes qui restent se font d'un coup.
func skip() -> void:
	if not playing:
		return
	for i in range(at, lines.size()):
		if str(lines[i][0]) != STAGE:
			continue
		if i > at and stage.is_valid():
			stage.call(str(lines[i][1]))
		if hurry.is_valid():
			hurry.call(str(lines[i][1]))
	_finish()

func _finish() -> void:
	playing = false
	visible = false
	for c: Variant in _hidden:
		if is_instance_valid(c):
			(c as CanvasItem).modulate = _hidden[c]
	_hidden.clear()
	ended.emit()

func _process(delta: float) -> void:
	if not playing:
		return
	visible = not get_tree().paused
	if not visible:
		return
	var real: float = delta / maxf(0.01, Engine.time_scale)
	_last_tap += real
	_shown += real
	_bars = minf(1.0, _bars + real / BAR_TIME)
	_layout()
	_aim(real)
	if _gesture != "":
		if _busy.call():
			advance()
		return
	var length: int = _text.text.length()
	_text.visible_characters = mini(length, floori(_shown * LETTERS))
	_next.modulate.a = 0.0 if _text.visible_characters < length else 0.65 + 0.35 * sin(_shown * 5.0)
	if _shown > length / LETTERS + READ_BASE + length * READ_LETTER:
		advance()

## La vue glisse vers ce qu'elle regarde, et le suit s'il marche.
func _aim(real: float) -> void:
	if game == null or not look.is_valid():
		return
	var to: Vector2 = look.call()
	if to == Vector2.INF:
		return
	var cam: Camera2D = game._camera
	var k: float = 1.0 - exp(-LOOK_RATE * real)
	cam.zoom = Vector2.ONE * lerpf(cam.zoom.x, zoom, k)
	if _gesture == "" and absf(cam.zoom.x - zoom) < 0.02:
		var off: Vector2 = (to - cam.position) * cam.zoom.x / get_viewport_rect().size - Vector2(0.0, LOOK_AT - 0.5)
		if not _moving and absf(off.x) < CALM.x and absf(off.y) < CALM.y:
			return
		_moving = off.length() > 0.02
	var shift := Vector2(0.0, (0.5 - LOOK_AT) * get_viewport_rect().size.y / cam.zoom.x)
	cam.position = cam.position.lerp(game.clamp_camera(to + shift), k)

func _layout() -> void:
	var screen: Vector2 = get_viewport_rect().size
	var ease_in: float = smoothstep(0.0, 1.0, _bars)
	_top.offset_bottom = BAR * ease_in
	_bottom.offset_top = -BAR * ease_in
	var w: float = minf(BOX_WIDTH, screen.x - 24.0)
	_box.size = Vector2(w, BOX_HEIGHT)
	_box.position = Vector2((screen.x - w) * 0.5, screen.y - _box.size.y - 14.0)
	skip_button.reset_size()
	skip_button.position = Vector2(screen.x - skip_button.size.x - 10.0, 4.0)

# --- Le reste de l'interface ---------------------------------------------------------
## Ce qui ne s'efface jamais : la pause et l'écran de fin.
func _stays(c: CanvasItem) -> bool:
	return c == self or c is PauseBanner or c is EndScreen or c is GameMenu

func _hide_the_rest() -> void:
	if get_parent() == null:
		return
	for c: Node in get_parent().get_children():
		if c is CanvasItem and not _stays(c as CanvasItem) and not _hidden.has(c):
			_hidden[c] = (c as CanvasItem).modulate
			(c as CanvasItem).modulate = Color(1.0, 1.0, 1.0, 0.0)

## Avant tout le monde : ni la caméra, ni la sélection, ni un raccourci. Échap
## reste au jeu (la pause).
func _input(event: InputEvent) -> void:
	if not playing or get_tree().paused:
		return
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.keycode == KEY_ESCAPE or (key.keycode >= KEY_F1 and key.keycode <= KEY_F12):
			return
		if key.pressed and not key.echo and key.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			tap()
	elif event is InputEventScreenTouch:
		if (event as InputEventScreenTouch).pressed:
			_press((event as InputEventScreenTouch).position)
	elif event is InputEventMouseButton:
		# le clic que Godot tire d'un tap (device -1) a déjà compté
		var click := event as InputEventMouseButton
		if click.device != -1 and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			_press(click.position)
	elif not (event is InputEventMouse or event is InputEventScreenDrag or event is InputEventGesture):
		return
	get_viewport().set_input_as_handled()

func _press(p: Vector2) -> void:
	if skip_button.get_global_rect().grow(6.0).has_point(p):
		skip()
	else:
		tap()
