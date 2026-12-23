extends Node2D

class_name Ambience

## Le décor vivant (#51) : toujours quelque chose qui bouge discrètement,
## sans gêner la lecture du jeu.
##
## - Ciel et vent : ombres de nuages qui glissent sur le sol, petits nuages
##   qui s'effacent quand on zoome, feuillage qui se balance (chaque arbre à
##   son rythme), touffes d'herbe qui ondulent au passage d'une rafale.
## - Oiseaux : des vols traversent la carte avec leur ombre au sol ; des
##   oiseaux posés sur les arbres s'envolent quand un humain approche ou
##   qu'on coupe leur arbre.
## - Papillons près des fleurs, le jour.
## - Détails : fumée de la Maison commune, poussière sous les pieds, copeaux de
##   bois et éclats de roche à chaque coup, scintillement de l'or, feuilles
##   qui tombent.
##
## Rien ne se clique ni ne bloque, et rien ne passe au-dessus de l'interface.
## Le menu de la partie coupe tout (« Ambiance ») ou en dose l'intensité ;
## la météo (#58) règle les nuages et le vent.

const TEX_CLOUDS: Array[Texture2D] = [preload("res://assets/shared/ambience/cloud_1.png"), preload("res://assets/shared/ambience/cloud_2.png")]
const TEX_TUFTS: Array[Texture2D] = [preload("res://assets/shared/ambience/tuft_1.png"), preload("res://assets/shared/ambience/tuft_2.png"), preload("res://assets/shared/ambience/tuft_3.png")]
const TEX_BIRD: Texture2D = preload("res://assets/shared/ambience/bird_fly.png")
const TEX_PERCHED: Texture2D = preload("res://assets/shared/ambience/bird_perched.png")
const TEX_BIRD_SHADOW: Texture2D = preload("res://assets/shared/ambience/bird_shadow.png")
const TEX_BUTTERFLY: Texture2D = preload("res://assets/shared/ambience/butterfly.png")
const TEX_LEAF: Texture2D = preload("res://assets/shared/ambience/leaf.png")
const TEX_GLINT: Texture2D = preload("res://assets/shared/ambience/glint.png")
## Images de l'oiseau en vol (battements d'ailes) et de l'oiseau posé.
const BIRD_FRAMES: int = 4
const PERCHED_FRAMES: int = 2

## Le terrain où vit le décor, en pixels du monde (la carte de 20 × 20
## tuiles et un peu autour). Depuis la grande carte (#130), cette zone suit
## la caméra (`_area`) : nuages, ombres et oiseaux vivent autour de la vue,
## ce qui est loin dort.
const AREA: Rect2 = Rect2(-1500.0, -250.0, 3000.0, 1750.0)
## Marge autour de la vue, en pixels d'écran, où le vent anime encore les
## arbres et les touffes.
const AWAKE_MARGIN: float = 160.0
## Sous ce zoom, le vent n'anime plus rien : à cette distance, le balancement
## d'un arbre fait moins d'un pixel, et des centaines d'arbres sont à l'écran.
const SWAY_MIN_ZOOM: float = 0.35
## Ombres de nuages : jusqu'à 3 par beau temps, 9 par temps couvert (#58).
const SHADOWS_CLEAR: float = 3.0
const SHADOWS_CLOUDY: float = 6.0
const SHADOW_ALPHA: float = 0.16
## Petits nuages : ils s'effacent entre les zooms 0,6 et 1,1 (à peine visibles au
## zoom de départ).
const CLOUDS_CLEAR: float = 2.0
const CLOUDS_CLOUDY: float = 4.0
const CLOUD_ALPHA: float = 0.55
const CLOUD_FADE_ZOOM: Vector2 = Vector2(0.6, 1.1)
## Vitesse du vent sur les nuages, en pixels par seconde, à force 1.
const CLOUD_SPEED: float = 14.0
## Feuillage : balancement de base et coup de vent.
const SWAY: float = 0.018
const GUST_SWAY: float = 0.05
const GUST_SPEED: float = 300.0
const GUST_WIDTH: float = 140.0
## Touffes d'herbe (avec l'intensité moyenne), pour 32 × 32 tuiles ; une
## plus grande carte en reçoit davantage, jusqu'à TUFTS_MAX.
const TUFTS: int = 40
const TUFTS_MAX: int = 600
## Vols d'oiseaux : un toutes les 25 à 45 secondes, de 3 à 5 oiseaux.
const FLOCK_EVERY: Vector2 = Vector2(25.0, 45.0)
const BIRD_SPEED: float = 95.0
const BIRD_ALTITUDE: float = 140.0
const BIRD_FPS: float = 10.0
## Oiseaux posés : jusqu'à 4 ; ils s'envolent si un humain est à moins de
## 2 tuiles.
const PERCHED_MAX: int = 4
const PERCH_SCARE_TILES: float = 2.0
const PERCH_OFFSET_Y: float = -54.0
## Papillons, le jour seulement, et pas sous la pluie.
const BUTTERFLIES: int = 6
## Rythmes des détails (secondes, intensité moyenne).
const SMOKE_EVERY: float = 0.55
const DUST_EVERY: float = 0.15
const LEAF_EVERY: float = 2.5
const GLINT_EVERY: float = 1.8
const SMOKE_SPOT: Vector2 = Vector2(8.0, -62.0)

## Un oiseau qui vole : son dessin en l'air et son ombre au sol.
class Bird:
	var pos: Vector2
	var vel: Vector2
	var altitude: float = BIRD_ALTITUDE
	var climb: float = 0.0
	var sprite: Sprite2D
	var shadow: Sprite2D
	var time: float = 0.0
	## Il vient se poser sur cet arbre (ou null : il traverse la carte).
	var land_on: ResourceNode = null

var game: Node2D = null
## Dose : 0 coupée, 0,5, 1 ou 1,6 (Settings.ambience_scale()).
var level: float = 1.0
## Réglés par la météo (#58) : 0 grand soleil, 1 couvert ; force du vent.
var cloudiness: float = 0.0
var wind: float = 1.0
## Pluie ou neige (#58) : pas de papillons.
var wet: bool = false
## Neige au sol (#58) : les touffes d'herbe disparaissent dessous.
var snow_cover: float = 0.0
## Saison (#72) : les feuilles qui tombent sont rousses en automne.
var autumn: bool = false
## Papillons ou non selon la saison (#72) : pas en automne ni en hiver.
var insects: bool = true

var _time: float = 0.0
var _rng := RandomNumberGenerator.new()
var _wind_dir: Vector2 = Vector2(1.0, 0.35).normalized()
var _ground: Node2D = null
var _ground_puffs: Puffs = null
var _air_puffs: Puffs = null
var _shadow_layer: Node2D = null
var _cloud_layer: Node2D = null
var _bird_layer: Node2D = null
var _shadows: Array[Sprite2D] = []
var _clouds: Array[Sprite2D] = []
var _tufts: Array[Sprite2D] = []
var _tuft_phase: Array[float] = []
var _trees: Array[ResourceNode] = []
var _tree_phase: Dictionary = {}
## La zone du décor autour de la caméra (#130).
var _area: Rect2 = AREA
## Ce que le vent anime en ce moment : les arbres et les touffes à l'écran.
var _awake_trees: Array[ResourceNode] = []
var _birds: Array[Bird] = []
var _perched: Dictionary = {}
var _butterflies: Butterflies = null
var _gust_front: float = INF
var _next_gust: float = 6.0
var _next_flock: float = 8.0
var _next_perch: float = 3.0
var _perch_scan: float = 0.0
var _smoke_t: float = 0.0
var _dust_t: float = 0.0
var _leaf_t: float = 0.0
var _glint_t: float = 0.0
var _shadow_tex: Texture2D = null

## Les papillons : un seul nœud les dessine tous.
class Butterflies extends Node2D:
	var homes: Array[Vector2] = []
	var phases: Array[float] = []
	var colors: Array[int] = []
	var shown: int = 0
	var t: float = 0.0

	func _process(delta: float) -> void:
		t += delta
		if shown > 0:
			queue_redraw()

	func position_of(i: int) -> Vector2:
		var ph: float = phases[i]
		return homes[i] + Vector2(sin(t * 0.45 + ph) * 42.0 + sin(t * 1.7 + ph * 2.0) * 6.0,
			sin(t * 0.7 + ph * 1.3) * 20.0 - 14.0 + sin(t * 4.0 + ph) * 3.0)

	func _draw() -> void:
		for i in mini(shown, homes.size()):
			var frame: int = int(t * 7.0 + phases[i] * 3.0) % 2
			var region := Rect2(frame * 8.0, colors[i] * 6.0, 8.0, 6.0)
			draw_texture_rect_region(TEX_BUTTERFLY, Rect2(position_of(i) - Vector2(4.0, 3.0), Vector2(8.0, 6.0)), region)

func setup(g: Node2D, ground_parent: Node2D) -> void:
	game = g
	_rng.seed = 5151
	_wind_dir = Vector2(1.0, _rng.randf_range(0.1, 0.5)).normalized()
	_shadow_tex = _make_shadow_texture()
	_ground = Node2D.new()
	_ground.name = "DecorAuSol"
	ground_parent.add_child(_ground)
	_ground_puffs = Puffs.new()
	_ground.add_child(_ground_puffs)
	_air_puffs = Puffs.new()
	_air_puffs.z_index = 45
	add_child(_air_puffs)
	_shadow_layer = Node2D.new()
	_shadow_layer.z_index = 40
	add_child(_shadow_layer)
	_bird_layer = Node2D.new()
	_bird_layer.z_index = 80
	add_child(_bird_layer)
	_cloud_layer = Node2D.new()
	_cloud_layer.z_index = 90
	add_child(_cloud_layer)
	_butterflies = Butterflies.new()
	_butterflies.z_index = 35
	add_child(_butterflies)
	for n: ResourceNode in game._resource_nodes:
		if n.is_tree():
			_trees.append(n)
			_tree_phase[n] = _rng.randf() * TAU
	_build_tufts()
	_build_butterflies()
	_build_sky()

## La météo a changé (#58) : plus ou moins d'ombres et de nuages.
func refresh_sky() -> void:
	if level > 0.0:
		_build_sky()

func set_level(value: float) -> void:
	level = value
	if level <= 0.0:
		_clear_all()
	_build_sky()

func is_on() -> bool:
	return level > 0.0

# -------------------------------------------------------------------------------
# Ciel et vent
# -------------------------------------------------------------------------------
func _make_shadow_texture() -> Texture2D:
	var g := Gradient.new()
	# nouveau style : une ombre colorée, prune, jamais noire
	g.set_color(0, Color(0.36, 0.24, 0.42, 1.0))
	g.set_color(1, Color(0.36, 0.24, 0.42, 0.0))
	g.add_point(0.55, Color(0.36, 0.24, 0.42, 0.75))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 64
	return t

## Ombres et nuages : leur nombre suit l'intensité et la couverture (#58).
func _build_sky() -> void:
	var want_shadows: int = roundi((SHADOWS_CLEAR + SHADOWS_CLOUDY * cloudiness) * level) if level > 0.0 else 0
	var want_clouds: int = roundi((CLOUDS_CLEAR + CLOUDS_CLOUDY * cloudiness) * level) if level > 0.0 else 0
	while _shadows.size() < want_shadows:
		var s := Sprite2D.new()
		s.texture = _shadow_tex
		var k: float = _rng.randf_range(3.5, 6.0)
		s.scale = Vector2(k, k * _rng.randf_range(0.8, 1.1))
		s.position = _random_point()
		_shadow_layer.add_child(s)
		_shadows.append(s)
	while _shadows.size() > want_shadows:
		_shadows.pop_back().queue_free()
	while _clouds.size() < want_clouds:
		var c := Sprite2D.new()
		c.texture = TEX_CLOUDS[_rng.randi() % TEX_CLOUDS.size()]
		# nouveau style : dessinés à leur taille d'affichage, à l'échelle 1
		c.scale = Vector2.ONE
		c.flip_h = _rng.randf() < 0.5
		c.position = _random_point()
		_cloud_layer.add_child(c)
		_clouds.append(c)
	while _clouds.size() > want_clouds:
		_clouds.pop_back().queue_free()

func _random_point() -> Vector2:
	return Vector2(_rng.randf_range(_area.position.x, _area.end.x), _rng.randf_range(_area.position.y, _area.end.y))

## Ce qui sort du terrain d'un côté revient de l'autre.
func _wrap(p: Vector2) -> Vector2:
	return Vector2(fposmod(p.x - _area.position.x, _area.size.x) + _area.position.x,
		fposmod(p.y - _area.position.y, _area.size.y) + _area.position.y)

func _update_sky(delta: float) -> void:
	var drift: Vector2 = _wind_dir * CLOUD_SPEED * maxf(0.3, wind) * delta
	var alpha: float = SHADOW_ALPHA * (0.7 + 0.6 * cloudiness)
	for s: Sprite2D in _shadows:
		s.position = _wrap(s.position + drift)
		s.modulate = Color(1, 1, 1, alpha)
	var zoom: float = game._camera.zoom.x if game != null else 1.0
	var fade: float = 1.0 - clampf((zoom - CLOUD_FADE_ZOOM.x) / (CLOUD_FADE_ZOOM.y - CLOUD_FADE_ZOOM.x), 0.0, 1.0)
	for c: Sprite2D in _clouds:
		c.position = _wrap(c.position + drift * 1.6)
		c.modulate = Color(1, 1, 1, CLOUD_ALPHA * fade)
		c.visible = fade > 0.01

## Les rafales : un front de vent traverse la carte de temps en temps.
func _update_wind(delta: float) -> void:
	_next_gust -= delta * maxf(0.3, wind)
	if _next_gust <= 0.0:
		_next_gust = _rng.randf_range(6.0, 14.0)
		_gust_front = _wind_dot(Vector2(_area.position.x, _area.position.y)) - GUST_WIDTH * 2.0
	if _gust_front < INF:
		_gust_front += GUST_SPEED * delta
		if _gust_front > _wind_dot(_area.end) + GUST_WIDTH * 2.0:
			_gust_front = INF
	# seuls les arbres et les touffes à l'écran bougent (#130) ; de très loin,
	# le balancement ne se voit plus : tout le décor dort
	var zoom: float = game._camera.zoom.x if game != null else 1.0
	if zoom < SWAY_MIN_ZOOM:
		_awake_trees.clear()
		return
	_awake_trees = awake_trees()
	for tree: ResourceNode in _awake_trees:
		if not is_instance_valid(tree) or tree.is_depleted():
			continue
		var ph: float = float(_tree_phase.get(tree, float(absi(hash(tree.position)) % 628) / 100.0))
		tree.sway((sin(_time * 1.3 + ph) * SWAY + _gust_at(tree.position) * GUST_SWAY) * wind)
	var view: Rect2 = game.view_rect(AWAKE_MARGIN) if game != null and game.has_method("view_rect") else _area
	for i in _tufts.size():
		var t: Sprite2D = _tufts[i]
		t.visible = snow_cover < 0.5
		if view.has_point(t.position):
			t.skew = (sin(_time * 2.0 + _tuft_phase[i]) * 0.08 + _gust_at(t.position) * 0.45) * wind

func _wind_dot(p: Vector2) -> float:
	return p.dot(_wind_dir)

## Force de la rafale à cet endroit : 1 au passage du front, 0 loin de lui.
func _gust_at(p: Vector2) -> float:
	if _gust_front == INF:
		return 0.0
	var d: float = (_wind_dot(p) - _gust_front) / GUST_WIDTH
	return exp(-d * d)

func is_gusting() -> bool:
	return _gust_front < INF

## Débogage et tests : une rafale part maintenant.
func start_gust() -> void:
	_next_gust = 0.0

func _build_tufts() -> void:
	var n: int = mini(TUFTS_MAX, roundi(TUFTS * float(game.MAP_W * game.MAP_H) / 1024.0))
	var tries: int = 0
	while _tufts.size() < n and tries < n * 10:
		tries += 1
		var tile := Vector2i(_rng.randi_range(0, game.MAP_W - 1), _rng.randi_range(0, game.MAP_H - 1))
		if game._occupied_tiles.has(tile):
			continue
		var t := Sprite2D.new()
		t.texture = TEX_TUFTS[_rng.randi() % TEX_TUFTS.size()]
		t.offset = Vector2(0.0, -6.0)
		t.position = IsoUtils.tile_to_screen(tile.x + _rng.randf_range(-0.4, 0.4), tile.y + _rng.randf_range(-0.4, 0.4))
		_ground.add_child(t)
		_tufts.append(t)
		_tuft_phase.append(_rng.randf() * TAU)

# -------------------------------------------------------------------------------
# Oiseaux
# -------------------------------------------------------------------------------
func _update_birds(delta: float) -> void:
	_next_flock -= delta * level
	# la nuit, les oiseaux dorment : pas de nouveau vol
	if _next_flock <= 0.0:
		_next_flock = _rng.randf_range(FLOCK_EVERY.x, FLOCK_EVERY.y)
		if Conditions.darkness < 0.5:
			spawn_flock()
	_next_perch -= delta
	if _next_perch <= 0.0:
		_next_perch = _rng.randf_range(12.0, 22.0)
		if _perched.size() + _landing_count() < roundi(PERCHED_MAX * minf(level, 1.0)) and Conditions.darkness < 0.5:
			_send_bird_to_tree()
	_perch_scan -= delta
	if _perch_scan <= 0.0:
		_perch_scan = 0.3
		_scare_perched()
	var keep: Array[Bird] = []
	for b: Bird in _birds:
		b.time += delta
		if b.land_on != null:
			if not is_instance_valid(b.land_on) or b.land_on.is_depleted():
				b.land_on = null
			else:
				var to: Vector2 = b.land_on.position - b.pos
				b.vel = to.normalized() * BIRD_SPEED
				b.altitude = lerpf(-perch_height(b.land_on), BIRD_ALTITUDE, clampf(to.length() / 400.0, 0.0, 1.0))
				if to.length() < 6.0:
					_perch(b.land_on)
					_free_bird(b)
					continue
		b.pos += b.vel * delta
		b.altitude = minf(BIRD_ALTITUDE, b.altitude + b.climb * delta)
		b.sprite.position = b.pos - Vector2(0.0, b.altitude)
		b.sprite.frame = int(b.time * BIRD_FPS) % 4
		b.sprite.flip_h = b.vel.x < 0.0
		b.shadow.position = b.pos
		b.shadow.modulate.a = clampf(1.0 - b.altitude / 260.0, 0.3, 1.0)
		if not _area.grow(320.0).has_point(b.pos):
			_free_bird(b)
			continue
		keep.append(b)
	_birds = keep

func _make_bird(pos: Vector2, vel: Vector2, altitude: float) -> Bird:
	var b := Bird.new()
	b.pos = pos
	b.vel = vel
	b.altitude = altitude
	b.time = _rng.randf()
	b.sprite = Sprite2D.new()
	b.sprite.texture = TEX_BIRD
	b.sprite.hframes = BIRD_FRAMES
	_bird_layer.add_child(b.sprite)
	b.shadow = Sprite2D.new()
	b.shadow.texture = TEX_BIRD_SHADOW
	_ground.add_child(b.shadow)
	_birds.append(b)
	return b

func _free_bird(b: Bird) -> void:
	b.sprite.queue_free()
	b.shadow.queue_free()

## Un petit groupe traverse la carte, d'un bord à l'autre.
func spawn_flock() -> void:
	var dir: Vector2 = Vector2.RIGHT.rotated(_rng.randf_range(-0.5, 0.5))
	if _rng.randf() < 0.5:
		dir = -dir
	var start: Vector2 = Vector2(_area.position.x - 40.0 if dir.x > 0.0 else _area.end.x + 40.0,
		_rng.randf_range(_area.position.y + 200.0, _area.end.y - 200.0))
	var n: int = _rng.randi_range(3, 5)
	for i in n:
		var off := Vector2(-dir.x * (i * 26.0 + _rng.randf() * 10.0), (i - n / 2.0) * 18.0 + _rng.randf() * 6.0)
		_make_bird(start + off, dir * BIRD_SPEED * _rng.randf_range(0.92, 1.08), BIRD_ALTITUDE + _rng.randf_range(-15.0, 15.0))

func flying_count() -> int:
	return _birds.size()

func _landing_count() -> int:
	var n: int = 0
	for b: Bird in _birds:
		if b.land_on != null:
			n += 1
	return n

## Un oiseau arrive d'un bord et vient se poser sur un arbre tranquille.
func _send_bird_to_tree() -> void:
	# un arbre à l'écran : ailleurs, personne ne le verrait se poser (#130)
	var tree: ResourceNode = _calm_tree(_awake_trees if not _awake_trees.is_empty() else _trees)
	if tree == null:
		return
	var from: Vector2 = tree.position + Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.4, 0.4)).normalized() * 700.0
	var b: Bird = _make_bird(from, Vector2.ZERO, BIRD_ALTITUDE)
	b.land_on = tree

## Un arbre tranquille au hasard. On en tire quelques-uns au sort au lieu de
## tous les examiner : des milliers d'arbres, comparés à chaque habitant,
## figeaient le jeu une demi-seconde (22/12). Peu d'arbres : on les voit tous.
const CALM_TRIES: int = 40

func _calm_tree(pool: Array[ResourceNode]) -> ResourceNode:
	var some: Array[ResourceNode] = pool
	if pool.size() > CALM_TRIES:
		some = []
		for i in CALM_TRIES:
			some.append(pool[_rng.randi() % pool.size()])
	else:
		some = pool.duplicate()
		for i in range(some.size() - 1, 0, -1):
			var k: int = _rng.randi() % (i + 1)
			var t: ResourceNode = some[i]
			some[i] = some[k]
			some[k] = t
	for t: ResourceNode in some:
		if is_instance_valid(t) and not t.is_depleted() and not _perched.has(t) and not _human_near(t.position):
			return t
	return null

## Un oiseau posé sur cet arbre, en haut du feuillage.
func _perch(tree: ResourceNode) -> void:
	if _perched.has(tree) or not is_instance_valid(tree):
		return
	var s := Sprite2D.new()
	s.texture = TEX_PERCHED
	s.hframes = PERCHED_FRAMES
	var k: float = tree.look_scale()
	s.position = Vector2(_rng.randf_range(-14.0, 14.0) * k, perch_height(tree) + _rng.randf_range(-4.0, 4.0))
	s.flip_h = _rng.randf() < 0.5
	tree.add_child(s)
	_perched[tree] = s

## Hauteur où se pose l'oiseau (négative, depuis le pied) : le haut du
## feuillage, quelle que soit la taille de l'arbre (#126).
static func perch_height(tree: ResourceNode) -> float:
	return PERCH_OFFSET_Y * tree.look_scale()

## Débogage et tests : un oiseau se pose tout de suite sur cet arbre.
func perch_now(tree: ResourceNode) -> void:
	_perch(tree)

func perched_count() -> int:
	return _perched.size()

func is_perched_on(tree: ResourceNode) -> bool:
	return _perched.has(tree)

func _human_near(pos: Vector2) -> bool:
	for h: Human in game._villagers:
		if not h.is_dead() and Boar.tile_distance(h.position, pos) < PERCH_SCARE_TILES:
			return true
	return false

## Un humain approche, ou on coupe l'arbre : l'oiseau s'envole.
func _scare_perched() -> void:
	for tree: Variant in _perched.keys():
		var s: Sprite2D = _perched[tree]
		var t := tree as ResourceNode
		var gone: bool = not is_instance_valid(t)
		if gone or t.is_depleted() or t.is_shaking() or t.is_falling() or _human_near(t.position):
			_perched.erase(tree)
			if not gone and is_instance_valid(s):
				var start: Vector2 = t.position + Vector2(s.position.x, 0.0)
				var away: Vector2 = Vector2(1.0 if _rng.randf() < 0.5 else -1.0, _rng.randf_range(-0.4, 0.4)).normalized()
				var b: Bird = _make_bird(start, away * BIRD_SPEED * 1.2, -s.position.y)
				b.climb = 90.0
			if is_instance_valid(s):
				s.queue_free()
		elif _rng.randf() < 0.1:
			s.frame = 1 - s.frame  # il picore, il relève la tête

# -------------------------------------------------------------------------------
# Papillons
# -------------------------------------------------------------------------------
func _build_butterflies() -> void:
	var center: Vector2 = game._town_center.position if game._town_center != null else Vector2.ZERO
	for i in roundi(BUTTERFLIES * 1.6):
		var tile := Vector2i(_rng.randi_range(0, game.MAP_W - 1), _rng.randi_range(0, game.MAP_H - 1))
		var p: Vector2 = IsoUtils.tile_to_screen(tile.x, tile.y)
		# de préférence près du village, là où le joueur regarde
		if i < BUTTERFLIES:
			p = center + Vector2(_rng.randf_range(-500.0, 500.0), _rng.randf_range(-260.0, 260.0))
		_butterflies.homes.append(p)
		_butterflies.phases.append(_rng.randf() * TAU)
		_butterflies.colors.append(_rng.randi() % 3)

func butterflies_shown() -> int:
	return _butterflies.shown

func _update_butterflies() -> void:
	var day: bool = Conditions.darkness < 0.3 and not wet and insects
	_butterflies.shown = roundi(BUTTERFLIES * level) if day else 0
	_butterflies.visible = _butterflies.shown > 0

# -------------------------------------------------------------------------------
# Détails vivants
# -------------------------------------------------------------------------------
func _update_details(delta: float) -> void:
	var tc: TownCenter = game._town_center
	_smoke_t -= delta * level
	if _smoke_t <= 0.0:
		_smoke_t = SMOKE_EVERY
		if tc != null and is_instance_valid(tc) and tc.built and not tc.is_ruined():
			var p := Puffs.Puff.new()
			p.pos = tc.position + SMOKE_SPOT + Vector2(_rng.randf_range(-2.0, 2.0), 0.0)
			p.vel = Vector2(_wind_dir.x * 8.0 * wind + _rng.randf_range(-3.0, 3.0), -16.0)
			p.life = 4.0
			p.size = 2.5
			p.grow = 2.2
			p.color = Color(0.82, 0.82, 0.86, 0.32)
			_air_puffs.add(p)
	_dust_t -= delta
	if _dust_t <= 0.0:
		_dust_t = DUST_EVERY
		for h: Human in game._villagers:
			if not h.is_dead() and h.velocity.length() > 20.0 and _rng.randf() < 0.45 * minf(level, 1.0) and not wet:
				var p := Puffs.Puff.new()
				p.pos = h.position + Vector2(_rng.randf_range(-6.0, 6.0), _rng.randf_range(-1.0, 2.0))
				p.vel = Vector2(-h.velocity.x * 0.05, -6.0)
				p.life = 0.7
				p.size = 1.6
				p.grow = 3.0
				p.color = Color(0.85, 0.66, 0.51, 0.4)
				_ground_puffs.add(p)
	_leaf_t -= delta * level * (2.0 if autumn else 1.0)
	if _leaf_t <= 0.0:
		_leaf_t = LEAF_EVERY
		var t: ResourceNode = _random_tree()
		if t != null:
			var p := Puffs.Puff.new()
			p.pos = t.position + Vector2(_rng.randf_range(-22.0, 22.0), _rng.randf_range(-52.0, -36.0))
			p.vel = Vector2(_wind_dir.x * 10.0 * wind, 13.0)
			p.sway = 22.0
			p.phase = _rng.randf() * TAU
			p.ground_y = t.position.y + _rng.randf_range(4.0, 16.0)
			p.life = 8.0
			p.size = 1.0
			p.texture = TEX_LEAF
			p.region = Rect2(6.0 if autumn or _rng.randf() < 0.2 else 0.0, 0.0, 6.0, 5.0)
			_air_puffs.add(p)
	_glint_t -= delta * level
	if _glint_t <= 0.0:
		_glint_t = GLINT_EVERY
		var golds: Array[ResourceNode] = []
		for n: ResourceNode in game._resource_nodes:
			if is_instance_valid(n) and n.resource_type == ResourceNode.Type.GOLD and not n.is_depleted():
				golds.append(n)
		if not golds.is_empty():
			var g: ResourceNode = golds[_rng.randi() % golds.size()]
			var p := Puffs.Puff.new()
			p.pos = g.position + Vector2(_rng.randf_range(-14.0, 14.0), _rng.randf_range(-10.0, 6.0))
			p.life = 0.7
			p.size = 1.2
			p.grow = -1.2
			p.texture = TEX_GLINT
			p.region = Rect2(0.0, 0.0, 7.0, 7.0)
			_air_puffs.add(p)

func _random_tree() -> ResourceNode:
	var pool: Array[ResourceNode] = _awake_trees if not _awake_trees.is_empty() else _trees
	for i in 6:
		if pool.is_empty():
			return null
		var t: ResourceNode = pool[_rng.randi() % pool.size()]
		if is_instance_valid(t) and not t.is_depleted():
			return t
	return null

## Un coup de hache ou de pioche (#51) : copeaux de bois, éclats de roche.
func on_strike(resource: ResourceNode) -> void:
	if level <= 0.0 or not is_instance_valid(resource):
		return
	var color: Color
	match resource.resource_type:
		ResourceNode.Type.WOOD:
			color = Color(0.86, 0.68, 0.4)
		ResourceNode.Type.GOLD:
			color = Color(1.0, 0.88, 0.35)
		ResourceNode.Type.METAL:
			color = Color(0.55, 0.85, 1.0)
		ResourceNode.Type.STONE:
			color = Color(0.79, 0.78, 0.92)
		_:
			return
	var base: Vector2 = resource.position + Vector2(0.0, -10.0 if resource.resource_type == ResourceNode.Type.WOOD else -4.0)
	for i in roundi(4.0 * minf(level, 1.3)):
		var p := Puffs.Puff.new()
		p.pos = base + Vector2(_rng.randf_range(-6.0, 6.0), 0.0)
		p.vel = Vector2(_rng.randf_range(-55.0, 55.0), _rng.randf_range(-70.0, -30.0))
		p.gravity = 220.0
		p.ground_y = resource.position.y + _rng.randf_range(2.0, 10.0)
		p.life = 0.9
		p.size = 1.4
		p.color = color
		_air_puffs.add(p)

func air_puffs() -> Puffs:
	return _air_puffs

func ground_puffs() -> Puffs:
	return _ground_puffs

func shadow_count() -> int:
	return _shadows.size()

func cloud_count() -> int:
	return _clouds.size()

func tuft_count() -> int:
	return _tufts.size()

func cloud_alpha() -> float:
	return _clouds[0].modulate.a if not _clouds.is_empty() else 0.0

func first_shadow_position() -> Vector2:
	return _shadows[0].position if not _shadows.is_empty() else Vector2.INF

# -------------------------------------------------------------------------------
func _process(delta: float) -> void:
	_time += delta
	if level <= 0.0:
		return
	_follow_camera()
	_update_sky(delta)
	_update_wind(delta)
	_update_birds(delta)
	_update_butterflies()
	_update_details(delta)

## La zone du décor suit la caméra (#130) : au moins AREA, et toujours plus
## grande que la vue.
func _follow_camera() -> void:
	if game == null or not game.has_method("view_rect"):
		return
	var view: Rect2 = game.view_rect(AWAKE_MARGIN)
	var size: Vector2 = AREA.size.max(view.size * 1.2)
	_area = Rect2(view.get_center() - size * 0.5, size)

## Les arbres que le vent anime : ceux à l'écran, avec une marge (#130). Les
## autres dorment, immobiles.
func awake_trees() -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	if game == null or not game.has_method("resources_in"):
		out.assign(_trees)
		return out
	for n: ResourceNode in game.resources_in(game.view_rect(AWAKE_MARGIN)):
		if n.is_tree():
			out.append(n)
	return out

## Ambiance coupée : le décor redevient immobile.
func _clear_all() -> void:
	for t: ResourceNode in _trees:
		if is_instance_valid(t):
			t.sway(0.0)
	for t: Sprite2D in _tufts:
		t.skew = 0.0
	for b: Bird in _birds:
		_free_bird(b)
	_birds.clear()
	for s: Variant in _perched.values():
		if is_instance_valid(s):
			(s as Sprite2D).queue_free()
	_perched.clear()
	_butterflies.shown = 0
	_butterflies.visible = false
	_ground_puffs.clear()
	_air_puffs.clear()
