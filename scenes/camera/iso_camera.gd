## iso_camera.gd
## Caméra isométrique déplaçable.
## - Desktop : ZQSD / flèches directionnelles, molette pour zoom
## - Mobile  : drag un doigt pour déplacer, pinch deux doigts pour zoom

extends Camera2D

class_name IsoCamera

# --- Paramètres exportés -------------------------------------------------------
@export var move_speed: float = 400.0          ## pixels/s au clavier
## De 0,2 (au plus loin, environ 210 × 120 m sur un écran de 1280 × 720) à
## 2,5 (#128).
@export var zoom_min: float = 0.2
@export var zoom_max: float = 2.5
## Par cran de molette, le zoom est multiplié ou divisé par 1 + zoom_step :
## chaque cran change autant la vue, de près comme de loin (#128).
@export var zoom_step: float = 0.15
@export var drag_sensitivity: float = 1.0

# --- État interne ---------------------------------------------------------------
var _is_dragging: bool = false
var _drag_start_screen: Vector2 = Vector2.ZERO
var _drag_start_camera: Vector2 = Vector2.ZERO

# Pinch
var _touch_points: Dictionary = {}             ## finger_id → position
var _pinch_start_distance: float = 0.0
var _pinch_start_zoom: float = 1.0

# --- Limites de déplacement custom ----------------------------------------------
## Remplies par game.gd après génération de la carte.
## Nommées cam_limit_* pour ne pas masquer les propriétés built-in de Camera2D.
var cam_limit_left: float   = -INF
var cam_limit_right: float  = INF
var cam_limit_top: float    = -INF
var cam_limit_bottom: float = INF

# -------------------------------------------------------------------------------
func _ready() -> void:
	zoom = Vector2(1.0, 1.0)

func _process(delta: float) -> void:
	_update_shake(delta)

# --- Secousse (#60, #74) ---------------------------------------------------------
## Force (0 à 1) et temps restant de la secousse en cours.
var _shake_strength: float = 0.0
var _shake_left: float = 0.0
var _shake_time: float = 0.0
## Le décalage de l'image au plus fort d'une secousse, en pixels d'écran.
const SHAKE_PIXELS: float = 14.0

## L'écran tremble : de plus en plus doucement, jusqu'à s'arrêter.
func shake(strength: float, seconds: float) -> void:
	if strength <= 0.0 or seconds <= 0.0:
		return
	_shake_strength = maxf(_shake_strength * _shake_left / maxf(0.01, _shake_time), clampf(strength, 0.0, 1.0))
	_shake_left = maxf(_shake_left, seconds)
	_shake_time = _shake_left

func is_shaking() -> bool:
	return _shake_left > 0.0

func _update_shake(delta: float) -> void:
	if _shake_left <= 0.0:
		return
	_shake_left = maxf(0.0, _shake_left - delta)
	var k: float = _shake_strength * _shake_left / maxf(0.01, _shake_time)
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * SHAKE_PIXELS * k / maxf(0.2, zoom.x)
	if _shake_left <= 0.0:
		offset = Vector2.ZERO

func _input(event: InputEvent) -> void:
	# -- Souris ------------------------------------------------------------------
	if event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event as InputEventMouseMotion)
	# -- Tactile -----------------------------------------------------------------
	elif event is InputEventScreenTouch:
		_handle_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_handle_screen_drag(event as InputEventScreenDrag)

# -------------------------------------------------------------------------------
# Clavier
func _handle_keyboard(delta: float) -> void:
	var dir := Vector2.ZERO
	if Input.is_action_pressed("ui_left")  or Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A):
		dir.x -= 1.0
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		dir.x += 1.0
	if Input.is_action_pressed("ui_up")    or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_W):
		dir.y -= 1.0
	if Input.is_action_pressed("ui_down")  or Input.is_key_pressed(KEY_S):
		dir.y += 1.0
	if dir != Vector2.ZERO:
		var speed := move_speed / zoom.x        # compense le zoom
		position += dir.normalized() * speed * delta
		_clamp_position()

# Molette souris
func _handle_mouse_button(event: InputEventMouseButton) -> void:
	# la molette sur une liste la fait défiler, sans zoomer la carte dessous
	if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and _over_list(ui_layer, event.position):
		return
	if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
		_apply_zoom(zoom.x * zoom_step, event.position)
	elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
		_apply_zoom(zoom.x * (1.0 / (1.0 + zoom_step) - 1.0), event.position)
	# Drag souris (bouton du milieu ou gauche sans clic sur unité — géré dans game.gd)
	elif event.button_index == MOUSE_BUTTON_MIDDLE:
		_is_dragging = event.pressed
		if _is_dragging:
			_drag_start_screen = event.position
			_drag_start_camera = position

func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if _is_dragging:
		var delta := (event.position - _drag_start_screen) * drag_sensitivity / zoom.x
		position = _drag_start_camera - delta
		_clamp_position()

# Tactile — un doigt (drag) ou deux doigts (pinch)
## L'interface posée sur la carte : un doigt posé sur un panneau ou un bouton
## ne fait pas glisser la caméra (#298).
var ui_layer: Node = null

## Vrai tant que le joueur tient la caméra (souris ou doigts posés).
func is_held() -> bool:
	return _is_dragging or not _touch_points.is_empty()

## On la lui reprend.
func let_go() -> void:
	_is_dragging = false
	_touch_points.clear()

func _blocked(screen_pos: Vector2) -> bool:
	return _covered(ui_layer, screen_pos)

## Un élément visible qui arrête les clics, à cet endroit de l'écran. Celui
## dont la forme n'est pas un rectangle (la mini-carte, #134) répond lui-même,
## par covers_screen_point(position).
func _covered(node: Node, at: Vector2) -> bool:
	if node == null:
		return false
	for child: Node in node.get_children():
		var c := child as Control
		if c == null:
			continue
		var inside: bool = c.get_global_rect().has_point(at)
		# ce qui dépasse d'une liste qui défile ne se voit pas
		if not c.visible or (c.clip_contents and not inside):
			continue
		if c.has_method("covers_screen_point"):
			inside = c.call("covers_screen_point", at)
		if (inside and c.mouse_filter == Control.MOUSE_FILTER_STOP) or _covered(c, at):
			return true
	return false

## Une liste à défiler, à cet endroit de l'écran.
func _over_list(node: Node, at: Vector2) -> bool:
	if node == null:
		return false
	for child: Node in node.get_children():
		var c := child as Control
		if c == null or not c.visible:
			continue
		var list := c as ScrollContainer
		if list != null and list.get_v_scroll_bar().visible and list.get_global_rect().has_point(at):
			return true
		if _over_list(c, at):
			return true
	return false

func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed and _blocked(event.position):
		return
	if event.pressed:
		_touch_points[event.index] = event.position
	else:
		_touch_points.erase(event.index)
		_is_dragging = false

	if _touch_points.size() == 1:
		_is_dragging = true
		var pos: Vector2 = _touch_points.values()[0]
		_drag_start_screen = pos
		_drag_start_camera = position
	elif _touch_points.size() == 2:
		_is_dragging = false
		_pinch_start_distance = _get_touch_distance()
		_pinch_start_zoom = zoom.x

func _handle_screen_drag(event: InputEventScreenDrag) -> void:
	if not _touch_points.has(event.index):
		return  # posé sur l'interface
	_touch_points[event.index] = event.position

	if _touch_points.size() == 2:
		# Pinch-to-zoom
		var dist := _get_touch_distance()
		if _pinch_start_distance > 0.0:
			var ratio := dist / _pinch_start_distance
			var new_zoom := clampf(_pinch_start_zoom * ratio, zoom_min, zoom_max)
			zoom = Vector2(new_zoom, new_zoom)
	elif _touch_points.size() == 1 and _is_dragging:
		var delta := (event.position - _drag_start_screen) * drag_sensitivity / zoom.x
		position = _drag_start_camera - delta
		_clamp_position()

# -------------------------------------------------------------------------------
func _apply_zoom(delta_zoom: float, pivot_screen: Vector2) -> void:
	var old_zoom := zoom.x
	var new_zoom := clampf(old_zoom + delta_zoom, zoom_min, zoom_max)
	# Zoom centré sur le curseur
	var world_before := (pivot_screen - get_viewport_rect().size / 2.0) / old_zoom + position
	zoom = Vector2(new_zoom, new_zoom)
	var world_after := (pivot_screen - get_viewport_rect().size / 2.0) / new_zoom + position
	position += world_before - world_after
	_clamp_position()

func _clamp_position() -> void:
	position.x = clampf(position.x, cam_limit_left, cam_limit_right)
	position.y = clampf(position.y, cam_limit_top, cam_limit_bottom)

func _get_touch_distance() -> float:
	var pts := _touch_points.values()
	if pts.size() < 2:
		return 0.0
	return (pts[0] as Vector2).distance_to(pts[1] as Vector2)
