extends Control

class_name MiniMap

## La mini-carte (#134), en bas à droite : tout le pays en losange, comme
## la vue. Le sol (prés, forêts, collines), les arbres, les rochers d'or et
## de pierre, les grottes ; par-dessus, les bâtiments, les personnages et le
## cadre de la vue. Cliquer ou toucher (et glisser) déplace la caméra ; clic
## droit avec des villageois sélectionnés : ils y vont. Un bouton la cache.

## Un clic ou un toucher : la caméra va là (point du monde).
signal jump_requested(world_pos: Vector2)
## Clic droit : ordre de déplacement vers ce point du monde.
signal order_requested(world_pos: Vector2)
## Cachée ou montrée.
signal toggled(shown: bool)

## Largeur du losange, en pixels d'écran : à la souris, au doigt (plus
## grande pour viser du doigt), et jamais plus de cette part de l'écran.
const WIDTH_MOUSE: float = 240.0
const WIDTH_TOUCH: float = 300.0
const MAX_SCREEN_SHARE: float = 0.42
## Les personnages et le cadre de la vue sont redessinés à ce rythme.
const REFRESH: float = 0.2
const BUTTON_HEIGHT: float = 26.0

## Le décor au nouveau style (palette « Pop'n soir », docs/12-direction-
## artistique.md) : prairie pastel, sous-bois vert d'eau, arbres vert sombre,
## or abricot, pierre lilas, baies framboise ; aucun noir.
const COLOR_GRASS: Color = Color8(0xAE, 0xD3, 0x9E)
const COLOR_FOREST: Color = Color8(0x8F, 0xBF, 0x91)
const COLOR_HILL: Color = Color8(0xCF, 0xE0, 0xA8)
## L'eau (#73) : rampe Eau.
const COLOR_WATER: Color = Color8(0x79, 0xA2, 0xCC)
const COLOR_TREE: Color = Color8(0x5F, 0x90, 0x7A)
const COLOR_GOLD: Color = Color8(0xF1, 0xB8, 0x74)
## Le métal céleste des météorites (#77) : un bleu glacé.
const COLOR_METAL: Color = Color8(0x7C, 0xD3, 0xF2)
const COLOR_STONE: Color = Color8(0xAE, 0xA8, 0xD8)
const COLOR_BERRIES: Color = Color8(0xC6, 0x5A, 0x72)
const COLOR_FISH: Color = Color(0.93, 0.98, 1.0)
const COLOR_CAVE: Color = Color8(0xAD, 0x9A, 0xA8)
const COLOR_BUILDING: Color = Color8(90, 160, 255)
const COLOR_RUIN: Color = Color8(0x8F, 0x7A, 0x80)
const COLOR_VILLAGER: Color = Color8(255, 255, 255)
const COLOR_WILD: Color = Color8(230, 70, 50)
const COLOR_GAME: Color = Color8(200, 150, 90)
const COLOR_VIEW: Color = Color(1.0, 1.0, 1.0, 0.95)
const COLOR_FRAME: Color = Color(0.37, 0.24, 0.3, 0.85)

## Cachée par le joueur : elle le reste pour la session.
static var hidden_by_player: bool = false

var map_size: Vector2i = Vector2i(32, 32)
## Le losange : sa largeur, et l'échelle (pixels par tuile sur chaque axe).
var diamond_width: float = WIDTH_MOUSE
var _k: float = 1.0
var _ground := PackedByteArray()
var _base: Image = null
var _texture: ImageTexture = null
var _dirty: bool = false
var _timer: float = 0.0
var _dragging: bool = false
var _toggle: Button = null
## Ce que la partie fournit, lu à chaque dessin (des Callable : la
## mini-carte ne connaît pas la partie).
var buildings_source: Callable = Callable()
var units_source: Callable = Callable()
var view_source: Callable = Callable()
## Ce qui bouge (personnages, cadre de la vue, signal) se dessine à part, par
## dessus : le fond et les bâtiments ne sont refaits que s'ils changent (22/12).
var _moving_layer: Control = null
var _buildings: Array = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_moving_layer = Control.new()
	_moving_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_moving_layer.draw.connect(_draw_moving)
	add_child(_moving_layer)
	_toggle = Button.new()
	_toggle.focus_mode = Control.FOCUS_NONE
	Charte.style_hud_button(_toggle, 12)
	_toggle.custom_minimum_size = Vector2(0.0, BUTTON_HEIGHT)
	_toggle.pressed.connect(func() -> void: set_shown(not is_shown(), true))
	add_child(_toggle)
	_apply_shown()

## Prépare la carte : sa taille, et le sol de chaque tuile (0 pré, 1 forêt,
## 2 colline ; vide : tout en pré).
func setup(size: Vector2i, ground: PackedByteArray = PackedByteArray()) -> void:
	map_size = size
	_ground = ground
	_base = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			_base.set_pixel(x, y, ground_color(Vector2i(x, y)))
	_texture = ImageTexture.create_from_image(_base)
	set_width(diamond_width)

## La largeur du losange (à la souris, au doigt).
func set_width(w: float) -> void:
	diamond_width = w
	_k = w / float(maxi(1, map_size.x + map_size.y))
	custom_minimum_size = Vector2(w, w / 2.0 + BUTTON_HEIGHT + 4.0)
	size = custom_minimum_size
	_moving_layer.size = size
	_moving_layer.queue_redraw()
	_toggle.position = Vector2(w - 64.0, 0.0)
	_toggle.size = Vector2(64.0, BUTTON_HEIGHT)
	queue_redraw()

func ground_color(t: Vector2i) -> Color:
	var i: int = t.y * map_size.x + t.x
	if i < 0 or i >= _ground.size():
		return COLOR_GRASS
	match _ground[i]:
		MapGen.Ground.FOREST:
			return COLOR_FOREST
		MapGen.Ground.HILL:
			return COLOR_HILL
		MapGen.Ground.WATER:
			return COLOR_WATER
	return COLOR_GRASS

## Une ressource sur cette tuile (ou son retour au sol : depleted).
func mark(t: Vector2i, color: Color) -> void:
	if _base == null or t.x < 0 or t.y < 0 or t.x >= map_size.x or t.y >= map_size.y:
		return
	if _base.get_pixelv(t) != color:
		_base.set_pixelv(t, color)
		_dirty = true

func clear(t: Vector2i) -> void:
	mark(t, ground_color(t))

static func resource_color(n: ResourceNode) -> Color:
	match n.resource_type:
		ResourceNode.Type.GOLD:
			return COLOR_GOLD
		ResourceNode.Type.METAL:
			return COLOR_METAL
		ResourceNode.Type.STONE:
			return COLOR_STONE
		ResourceNode.Type.FOOD:
			return COLOR_FISH if n.fish else COLOR_BERRIES
	return COLOR_TREE

## La couleur d'une tuile du fond (tests).
func base_color(t: Vector2i) -> Color:
	return _base.get_pixelv(t) if _base != null else Color.TRANSPARENT

# --- Montrée ou cachée -------------------------------------------------------------
func is_shown() -> bool:
	return not hidden_by_player

func set_shown(on: bool, by_player: bool = false) -> void:
	hidden_by_player = not on
	_apply_shown()
	if by_player:
		toggled.emit(on)

func _apply_shown() -> void:
	if _toggle == null:
		return
	_toggle.text = "Carte ▾" if is_shown() else "Carte ▴"
	_toggle.tooltip_text = "Cacher la mini-carte (M)" if is_shown() else "Montrer la mini-carte (M)"
	queue_redraw()
	_moving_layer.queue_redraw()

# --- Repères ---------------------------------------------------------------------------
## Le coin du haut du losange (la tuile 0, 0), en coordonnées locales.
func _origin() -> Vector2:
	return Vector2(float(map_size.y) * _k, BUTTON_HEIGHT + 4.0)

## Une position en tuiles (coins : la tuile i va de i à i + 1) vers la mini-carte.
func tile_to_local(t: Vector2) -> Vector2:
	return _origin() + Vector2((t.x - t.y) * _k, (t.x + t.y) * _k / 2.0)

func local_to_tile(p: Vector2) -> Vector2:
	var q: Vector2 = (p - _origin()) / _k
	return Vector2((q.x + 2.0 * q.y) / 2.0, (2.0 * q.y - q.x) / 2.0)

## Un point du monde (pixels de la carte) vers la mini-carte, et l'inverse.
func world_to_local(world: Vector2) -> Vector2:
	return tile_to_local(IsoUtils.screen_to_tile(world) + Vector2(0.5, 0.5))

func local_to_world(p: Vector2) -> Vector2:
	var t: Vector2 = local_to_tile(p)
	return IsoUtils.tile_to_screen(t.x - 0.5, t.y - 0.5)

## Vrai si le point local tombe sur le losange de la carte.
func on_map(p: Vector2) -> bool:
	if not is_shown():
		return false
	var t: Vector2 = local_to_tile(p)
	return t.x >= 0.0 and t.y >= 0.0 and t.x <= map_size.x and t.y <= map_size.y

func _has_point(p: Vector2) -> bool:
	return Rect2(_toggle.position, _toggle.size).has_point(p) or on_map(p)

# --- Signal ---------------------------------------------------------------------------
## Un signal doré qui clignote sur la carte (#172) : les baies au départ.
const PING_COLOR: Color = Color(1.0, 0.82, 0.3)
const PING_BLINK: float = 0.5
var ping_world: Vector2 = Vector2.INF
var ping_left: float = 0.0

func ping(world_pos: Vector2, seconds: float = 5.0) -> void:
	ping_world = world_pos
	ping_left = seconds
	_moving_layer.queue_redraw()

## Les zones annoncées par l'observatoire (#78) : rend une liste de
## contours fermés, en coordonnées du monde. Un tireté les dessine.
var zones_source: Callable = Callable()

func is_pinging() -> bool:
	return ping_left > 0.0

# --- Dessin --------------------------------------------------------------------------
func _process(delta: float) -> void:
	if ping_left > 0.0:
		ping_left = maxf(0.0, ping_left - delta)
		_moving_layer.queue_redraw()
	if not visible or not is_shown():
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = REFRESH
	if _dirty and _texture != null:
		_texture.update(_base)
		_dirty = false
	_moving_layer.queue_redraw()
	if buildings_source.is_valid():
		var now: Array = buildings_source.call()
		if now != _buildings:
			_buildings = now
			queue_redraw()

func _draw() -> void:
	if not is_shown() or _texture == null:
		return
	var corners := PackedVector2Array([tile_to_local(Vector2.ZERO), tile_to_local(Vector2(map_size.x, 0)),
		tile_to_local(Vector2(map_size)), tile_to_local(Vector2(0, map_size.y))])
	# un liseré sombre autour du losange
	var halo := PackedVector2Array()
	var c: Vector2 = (corners[0] + corners[2]) / 2.0
	for p: Vector2 in corners:
		halo.append(c + (p - c) * 1.0 + (p - c).normalized() * 4.0)
	Pixels.fill(self, halo, COLOR_FRAME)
	draw_set_transform_matrix(Transform2D(Vector2(_k, _k / 2.0), Vector2(-_k, _k / 2.0), _origin()))
	draw_texture(_texture, Vector2.ZERO)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	for item: Array in _buildings:
		_draw_footprint(item[0], item[1], item[2])

func _draw_moving() -> void:
	if not is_shown() or _texture == null:
		return
	if units_source.is_valid():
		for item: Array in units_source.call():
			var p: Vector2 = world_to_local(item[0])
			var r: float = maxf(1.5, _k * 0.9)
			_moving_layer.draw_rect(Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), item[1])
	if view_source.is_valid():
		var view: Rect2 = view_source.call()
		var pts := PackedVector2Array([world_to_local(view.position), world_to_local(Vector2(view.end.x, view.position.y)),
			world_to_local(view.end), world_to_local(Vector2(view.position.x, view.end.y)), world_to_local(view.position)])
		# le cadre reste dans le losange
		for i in pts.size():
			pts[i] = _clamp_to_map(pts[i])
		Pixels.path(_moving_layer, pts, COLOR_VIEW)
	if zones_source.is_valid():
		for ring: PackedVector2Array in zones_source.call():
			for i in range(0, ring.size() - 1, 2):
				Pixels.line(_moving_layer, _clamp_to_map(world_to_local(ring[i])), _clamp_to_map(world_to_local(ring[i + 1])),
					PING_COLOR, 2.0)
	if ping_left > 0.0 and fmod(ping_left, PING_BLINK) > PING_BLINK * 0.35:
		var at: Vector2 = _clamp_to_map(world_to_local(ping_world))
		var grow: float = 1.0 - fmod(ping_left, PING_BLINK) / PING_BLINK
		Pixels.disc(_moving_layer, at, 3.0, 3.0, PING_COLOR)
		Pixels.ring(_moving_layer, at, 6.0 + 6.0 * grow, 6.0 + 6.0 * grow, 2.0, PING_COLOR)

## Une emprise de bâtiment : coin du haut, côté en tuiles, couleur.
func _draw_footprint(top: Vector2i, side: int, color: Color) -> void:
	var t := Vector2(top)
	var s: float = float(side)
	var pts := PackedVector2Array([tile_to_local(t), tile_to_local(t + Vector2(s, 0)),
		tile_to_local(t + Vector2(s, s)), tile_to_local(t + Vector2(0, s))])
	Pixels.fill(self, pts, color)
	pts.append(pts[0])
	Pixels.path(self, pts, Color(0.37, 0.24, 0.3, 0.6))

func _clamp_to_map(p: Vector2) -> Vector2:
	var t: Vector2 = local_to_tile(p)
	t = t.clamp(Vector2.ZERO, Vector2(map_size))
	return tile_to_local(t)

# --- Toucher -------------------------------------------------------------------------
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed and on_map(mb.position)
			if _dragging:
				jump_requested.emit(local_to_world(mb.position))
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed and on_map(mb.position):
			order_requested.emit(local_to_world(mb.position))
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		if on_map(mm.position):
			jump_requested.emit(local_to_world(mm.position))
		accept_event()
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		_dragging = st.pressed and on_map(st.position)
		if _dragging:
			jump_requested.emit(local_to_world(st.position))
		accept_event()
	elif event is InputEventScreenDrag and _dragging:
		var sd := event as InputEventScreenDrag
		if on_map(sd.position):
			jump_requested.emit(local_to_world(sd.position))
		accept_event()

## Vrai si ce point de l'écran est sur la mini-carte (la caméra ne doit pas
## glisser quand le doigt s'y pose).
func covers_screen_point(screen_pos: Vector2) -> bool:
	return is_visible_in_tree() and _has_point(screen_pos - global_position)
