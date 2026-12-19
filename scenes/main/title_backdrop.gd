class_name TitleBackdrop
extends SubViewportContainer

## Le fond de l'écran titre : une vraie carte du jeu, tirée au hasard, qui
## vit derrière le menu (village au travail, animaux, saisons, météo, nuit),
## survolée par une caméra de drone. Une suite de plans de quelques
## secondes, chacun tiré au hasard (le village, un survol rapide, un animal,
## un villageois au travail, la lisière d'une forêt), enchaînés par un fondu.
## Tous les deux plans, l'ambiance change : saison, heure, temps.
## Sur ordinateur, une nouvelle carte toutes les quelques minutes ; sur
## téléphone, une seule carte, plus petite, pour ménager la mémoire.
## L'image est voilée (grisée, teintée de prune) pour laisser lire le menu.

## Faux : pas de carte derrière le menu (les tests, qui ont déjà leur partie).
static var enabled: bool = true

## La carte de la vitrine, en tuiles : plus petite que celle d'une partie,
## elle se tire vite.
const MAP_TILES_PC: int = 96
const MAP_TILES_MOBILE: int = 64
## Plans par carte, sur ordinateur, avant d'en tirer une nouvelle.
const SHOTS_PER_MAP: int = 8
## Durée d'un plan, et du fondu entre deux plans, en secondes.
const SHOT_SECONDS: Vector2 = Vector2(6.5, 9.0)
const FADE_SECONDS: float = 0.9
## Plans par ambiance (saison, heure, temps).
const SHOTS_PER_MOOD: int = 2
## Le village de la vitrine : des bâtiments finis, un chantier, des habitants.
const VILLAGE: Array[String] = ["maison", "maison", "maison", "ferme", "caserne", "maison", "camp_bucheron", "ecurie", "hopital"]
const VILLAGE_SITES: Array[String] = ["maison"]
const VILLAGERS: Dictionary = {"villageois": 9, "artisan": 2, "soldat": 2}

## Le voile : part de gris, teinte, assombrissement des bords.
const GREY: float = 0.4
const VEIL: float = 0.28
const VIGNETTE: float = 0.55

enum Shot { VILLAGE, FLYOVER, ANIMAL, WORKER, FOREST }

var game: Node2D = null
var viewport: SubViewport = null
var shot: Shot = Shot.VILLAGE
var shot_count: int = 0
var map_count: int = 0
var _shot_left: float = 0.0
var _fade: float = 1.0          # 1 : tout voilé (au début, et entre deux plans)
var _fading_out: bool = false
var _cam_pos: Vector2 = Vector2.ZERO
var _cam_vel: Vector2 = Vector2.ZERO
var _cam_zoom: float = 1.0
var _zoom_drift: float = 0.0
var _follow: Node2D = null
var _follow_offset: Vector2 = Vector2.ZERO
var _rng := RandomNumberGenerator.new()
var _mat: ShaderMaterial = null
var _last_shot: int = -1

static func is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")

func _ready() -> void:
	_rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport = SubViewport.new()
	viewport.gui_disable_input = true
	viewport.handle_input_locally = true
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(viewport)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://scenes/main/title_veil.gdshader") as Shader
	_mat.set_shader_parameter("grey", GREY)
	_mat.set_shader_parameter("veil", VEIL)
	_mat.set_shader_parameter("vignette", VIGNETTE)
	_mat.set_shader_parameter("tint", Charte.VOILE)
	_mat.set_shader_parameter("fade", 1.0)
	material = _mat
	# la carte se tire une image plus tard : le menu s'affiche d'abord
	set_process(false)
	if enabled:
		_new_map.call_deferred()

func _exit_tree() -> void:
	# la vitrine a pu laisser la vitesse ou la pause : la partie repart neuve
	Engine.time_scale = 1.0

## Tire une nouvelle carte (et oublie l'ancienne).
func _new_map() -> void:
	if game != null:
		viewport.remove_child(game)
		game.free()
		game = null
	var tiles: int = MAP_TILES_MOBILE if is_mobile() else MAP_TILES_PC
	var before: Vector2i = Echelle.map_override
	Echelle.map_override = Vector2i(tiles, tiles)
	game = (load("res://scenes/game/game.tscn") as PackedScene).instantiate()
	# la taille ne compte qu'à la création : la vraie partie garde la sienne
	Echelle.map_override = before
	game.showcase = true
	game.mode = "libre"
	game.autosave = false
	game.apocalypse_frequency = "jamais"
	game.weather_changes = false
	game.eating = false
	game.wear = false
	game.reveal_selection = false
	game.map_seed = _rng.randi_range(1, 999999999)
	viewport.add_child(game)
	game.clock.running = false
	_populate()
	map_count += 1
	shot_count = 0
	_change_mood()
	_start_shot()
	set_process(true)

## Le village de la vitrine : des maisons et des bâtiments finis autour de
## la Maison commune, un chantier en cours, et des habitants au travail.
func _populate() -> void:
	var tc: Building = game.get("_town_center")
	if tc == null:
		return
	var center: Vector2i = game.tc_origin()
	var placed: Array[Building] = []
	var all: Array[String] = VILLAGE + VILLAGE_SITES
	for k in all.size():
		var id: String = all[k]
		var top: Vector2i = _free_spot(id, center)
		if top.x < 0:
			continue
		var b: Building = game.restore_building(id, top, "bois", k < VILLAGE.size())
		if b != null:
			placed.append(b)
	var site: Building = null
	for b: Building in placed:
		if not b.built:
			site = b
	var depot: Vector2 = tc.get_deposit_position()
	var resources: Array = (game.get("_resource_nodes") as Array).duplicate()
	resources = resources.filter(func(n: Variant) -> bool: return is_instance_valid(n) and not (n as ResourceNode).is_depleted())
	resources.sort_custom(func(a: ResourceNode, b: ResourceNode) -> bool:
		return a.position.distance_squared_to(tc.position) < b.position.distance_squared_to(tc.position))
	var i: int = 0
	for class_id: String in VILLAGERS:
		for k in int(VILLAGERS[class_id]):
			var tile: Vector2i = center + Vector2i(_rng.randi_range(-2, 8), _rng.randi_range(-2, 8))
			var h: Human = game._spawn_villager_at(tile.x, tile.y, class_id)
			if h == null:
				continue
			if site != null and (class_id == "artisan" or i % 6 == 5):
				h.go_build(site)
			elif class_id != "soldat" and not resources.is_empty():
				var r: ResourceNode = resources[mini(resources.size() - 1, i * 3 + _rng.randi_range(0, 2))]
				h.go_collect(r, depot)
			i += 1
	# les trois villageois du départ aussi
	for h: Human in game.get("_villagers"):
		if h.is_idle() and not resources.is_empty():
			h.go_collect(resources[_rng.randi_range(0, mini(8, resources.size() - 1))], depot)

## Une place libre pour un bâtiment, de plus en plus loin de la Maison commune.
func _free_spot(id: String, center: Vector2i) -> Vector2i:
	for radius in range(5, 20):
		for _try in 24:
			var t := center + Vector2i(_rng.randi_range(-radius, radius), _rng.randi_range(-radius, radius))
			if game.can_place(id, t) and _clear_around(id, t):
				return t
	return Vector2i(-1, -1)

## Une rangée de tuiles libres autour, pour que le village respire.
func _clear_around(id: String, t: Vector2i) -> bool:
	var n: int = BuildingCatalog.footprint_tiles(id)
	var occupied: Dictionary = game.get("_occupied_tiles")
	for x in range(t.x - 1, t.x + n + 1):
		for y in range(t.y - 1, t.y + n + 1):
			if occupied.has(Vector2i(x, y)):
				return false
	return true

# -------------------------------------------------------------------------------
# L'ambiance : saison, heure, temps
# -------------------------------------------------------------------------------
func _change_mood() -> void:
	var clock: GameClock = game.clock
	var month: int = _rng.randi_range(0, GameClock.MONTHS_PER_YEAR - 1)
	# le plus souvent de jour ; parfois l'aube, le crépuscule ou la nuit
	var hour: float = _rng.randf_range(0.1, 0.5)
	var roll: float = _rng.randf()
	if roll < 0.12:
		hour = _rng.randf_range(0.6, 0.64)
	elif roll < 0.2:
		hour = _rng.randf_range(0.72, 0.9)
	elif roll < 0.26:
		hour = _rng.randf_range(0.0, 0.05)
	# un premier mois de saison déjà avancé : les arbres ont fini de changer
	clock.elapsed = (float(month) + _rng.randf_range(0.4, 0.9)) * GameClock.MONTH_SECONDS
	clock.elapsed = floor(clock.elapsed / GameClock.DAY_SECONDS) * GameClock.DAY_SECONDS + hour * GameClock.DAY_SECONDS
	var season: int = clock.season_index()
	var weather: Weather = game.weather
	var kind: Weather.Kind = _pick_weather(game.climate.weather_weights(season))
	weather.set_now(kind)
	weather.snow_cover = 1.0 if kind == Weather.Kind.SNOW or (game.climate.snow(season) > 0.5 and _rng.randf() < 0.7) else 0.0
	weather.wetness = 1.0 if kind == Weather.Kind.RAIN or kind == Weather.Kind.STORM else 0.0
	weather.season_weights = game.climate.weather_weights(season)
	game.apply_season(true)

func _pick_weather(weights: Dictionary) -> Weather.Kind:
	# le beau temps d'abord : la vitrine montre le monde
	if _rng.randf() < 0.55:
		return Weather.Kind.CLEAR
	var total: float = 0.0
	for k: Variant in weights:
		total += float(weights[k])
	var r: float = _rng.randf() * total
	for k: Variant in weights:
		r -= float(weights[k])
		if r <= 0.0:
			var id: int = Weather.IDS.find(str(k))
			if id >= 0:
				return id as Weather.Kind
	return Weather.Kind.CLEAR

# -------------------------------------------------------------------------------
# Les plans
# -------------------------------------------------------------------------------
func _start_shot() -> void:
	shot_count += 1
	var kinds: Array[Shot] = [Shot.VILLAGE, Shot.FLYOVER, Shot.FLYOVER, Shot.ANIMAL, Shot.WORKER, Shot.FOREST]
	var pick: Shot = kinds[_rng.randi_range(0, kinds.size() - 1)]
	while int(pick) == _last_shot:
		pick = kinds[_rng.randi_range(0, kinds.size() - 1)]
	if shot_count == 1:
		pick = Shot.VILLAGE
	_last_shot = int(pick)
	shot = pick
	_follow = null
	_zoom_drift = _rng.randf_range(-0.03, 0.03)
	var tc: Node2D = game.get("_town_center")
	var dir: Vector2 = Vector2.from_angle(_rng.randf() * TAU)
	match shot:
		Shot.VILLAGE:
			_cam_pos = tc.position + Vector2(_rng.randf_range(-260, 260), _rng.randf_range(-140, 140))
			_cam_vel = dir * _rng.randf_range(45.0, 70.0)
			_cam_zoom = _rng.randf_range(0.55, 0.72)
		Shot.FLYOVER:
			_cam_pos = _random_point(0.25)
			_cam_vel = _inward(_cam_pos, dir) * _rng.randf_range(260.0, 360.0)
			_cam_zoom = _rng.randf_range(0.42, 0.55)
		Shot.FOREST:
			_cam_pos = _random_tree_point()
			_cam_vel = _inward(_cam_pos, dir) * _rng.randf_range(130.0, 190.0)
			_cam_zoom = _rng.randf_range(0.6, 0.75)
		Shot.ANIMAL, Shot.WORKER:
			_follow = _pick_actor(shot == Shot.ANIMAL)
			if _follow == null:
				_cam_pos = _random_point(0.3)
				_cam_vel = _inward(_cam_pos, dir) * 220.0
				_cam_zoom = 0.55
			else:
				_follow_offset = Vector2(_rng.randf_range(-60, 60), _rng.randf_range(-40, 20))
				_cam_pos = _follow.position + _follow_offset
				_cam_vel = dir * 25.0
				_cam_zoom = _rng.randf_range(0.8, 1.0)
	_shot_left = _rng.randf_range(SHOT_SECONDS.x, SHOT_SECONDS.y)
	_fading_out = false
	_apply_camera(0.0)

## Un point de la carte, loin des bords (`margin` : part de la carte).
func _random_point(margin: float) -> Vector2:
	var n: int = int(game.MAP_W)
	var lo: int = int(n * margin)
	var t := Vector2i(_rng.randi_range(lo, n - 1 - lo), _rng.randi_range(lo, n - 1 - lo))
	return game._tile_to_screen(t.x, t.y)

func _random_tree_point() -> Vector2:
	var trees: Array = (game.get("_resource_nodes") as Array).filter(func(n: Variant) -> bool:
		return is_instance_valid(n) and (n as ResourceNode).resource_type == ResourceNode.Type.WOOD)
	if trees.is_empty():
		return _random_point(0.3)
	return (trees[_rng.randi_range(0, trees.size() - 1)] as Node2D).position + Vector2(0, 120)

## La direction, retournée si elle mène hors de la carte trop vite.
func _inward(from: Vector2, dir: Vector2) -> Vector2:
	var center: Vector2 = game._tile_to_screen(int(game.MAP_W) / 2, int(game.MAP_H) / 2)
	if dir.dot(center - from) < 0.0:
		dir = -dir
	return dir

func _pick_actor(animal: bool) -> Node2D:
	var list: Array[Node2D] = []
	for c: Node in game.get_node("UnitsContainer").get_children():
		if animal and c is Animal and not (c as Unit).is_dead():
			list.append(c as Node2D)
		elif not animal and c is Human and not (c as Unit).is_dead() and not (c as Human).is_idle():
			list.append(c as Node2D)
	if list.is_empty():
		return null
	return list[_rng.randi_range(0, list.size() - 1)]

func _process(delta: float) -> void:
	if game == null:
		return
	_shot_left -= delta
	if not _fading_out and _shot_left <= FADE_SECONDS:
		_fading_out = true
	if _fading_out:
		_fade = minf(1.0, _fade + delta / FADE_SECONDS)
	else:
		_fade = maxf(0.0, _fade - delta / FADE_SECONDS)
	_mat.set_shader_parameter("fade", _fade)
	_apply_camera(delta)
	if _shot_left <= 0.0:
		_next_shot()

func _next_shot() -> void:
	if not is_mobile() and shot_count >= SHOTS_PER_MAP:
		_new_map()
		return
	if shot_count % SHOTS_PER_MOOD == 0:
		_change_mood()
	_start_shot()

func _apply_camera(delta: float) -> void:
	var cam: Camera2D = game.get_node("IsoCamera")
	if _follow != null and is_instance_valid(_follow):
		_follow_offset += _cam_vel * delta
		var goal: Vector2 = _follow.position + _follow_offset
		_cam_pos = _cam_pos.lerp(goal, 1.0 - exp(-3.0 * delta))
	else:
		_cam_pos += _cam_vel * delta
	_cam_zoom = clampf(_cam_zoom + _zoom_drift * delta, 0.35, 1.2)
	cam.position = _cam_pos
	cam.zoom = Vector2(_cam_zoom, _cam_zoom)
