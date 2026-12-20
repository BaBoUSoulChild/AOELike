extends Node2D

class_name MeteorShower

## La pluie de météorites (#77), la troisième apocalypse : aux signes, des
## traînées de feu zèbrent le ciel ; puis les météorites tombent une à une à
## des points tirés au hasard dans la zone. Avant chacune, un cercle d'ombre
## grandit au sol : on a le temps de s'écarter (décision du PO). L'impact
## souffle ce qui est autour, met le feu aux arbres voisins et laisse un
## cratère, parfois avec du métal céleste au fond (une ressource rare).
##
## Le nœud est posé au sol (sous les personnages) : il dessine les ombres.
## Son enfant « Ciel », dessiné par-dessus tout, montre les traînées, les
## météorites qui tombent et les éclairs des impacts. La partie (Game)
## applique ce que fait chaque impact : meteor_impact().

## La pluie est finie : le bilan est dans `tally`.
signal finished(s: MeteorShower)

const SECTION: String = "meteores"
## Les dernières secondes de la chute : la météorite traverse l'écran.
const FALL: float = 0.7
## L'éclair et l'onde de l'impact, en secondes.
const BLAST: float = 0.8
## D'où arrive une météorite, à l'écran, par rapport à son point d'impact.
const FROM: Vector2 = Vector2(300.0, -620.0)

var game: Node2D = null
var magnitude: int = 3
## Rayon de la zone, en mètres.
var radius_m: float = 21.0
var _rng: RandomNumberGenerator = null
## Secondes écoulées depuis le début de la pluie (négatif : les signes).
var t: float = 0.0
var started: bool = false
var done: bool = false
## Les impacts : {"at": point du monde, "t": moment, "fait": bool}.
var impacts: Array[Dictionary] = []
## Le bilan.
var tally: Dictionary = {"impacts": 0, "batiments": 0, "detruits": 0, "blesses": 0, "victimes": 0, "arbres": 0,
	"metal": 0, "gisements": 0}
var touched: Dictionary = {}
var veins: Array[ResourceNode] = []
var _sky: Node2D = null

static func num(key: String, fallback: float) -> float:
	return Apocalypses.num(SECTION, key, fallback)

## Une pluie de cette force sur cette zone ; « omen » secondes de signes
## avant les premières ombres (0 : tout de suite).
func setup(g: Node2D, center: Vector2, force: int, rng: RandomNumberGenerator, omen: float = 0.0) -> void:
	game = g
	position = center
	magnitude = clampi(force, 1, 5)
	radius_m = num("rayon_par_magnitude", 7.0) * magnitude
	_rng = rng
	t = -maxf(0.0, omen)

func _ready() -> void:
	name = "PluieDeMeteorites"
	_sky = Node2D.new()
	_sky.name = "Ciel"
	_sky.z_as_relative = false
	_sky.z_index = 4
	_sky.draw.connect(_draw_sky)
	add_child(_sky)

## Le nombre de météorites et la durée de la pluie.
func count() -> int:
	return int(num("impacts", 3.0)) + int(num("impacts_par_magnitude", 3.0)) * magnitude

func duration() -> float:
	return num("duree", 6.0) + num("duree_par_magnitude", 2.0) * magnitude

## La pluie commence : chaque météorite reçoit son point et son moment.
## Les premières ombres apparaissent tout de suite.
func start() -> void:
	if started:
		return
	started = true
	t = maxf(t, 0.0)
	var shadow: float = num("ombre", 2.5)
	var reach: float = Echelle.tiles(radius_m)
	var home: Vector2 = IsoUtils.screen_to_tile(position)
	var size: Vector2 = Vector2(game.MAP_W, game.MAP_H) if game != null else Vector2(192, 192)
	for i in count():
		var a: float = _rng.randf() * TAU
		var tile: Vector2 = home + Vector2(cos(a), sin(a)) * reach * sqrt(_rng.randf())
		tile = tile.clamp(Vector2(2.0, 2.0), size - Vector2(3.0, 3.0))
		impacts.append({"at": IsoUtils.tile_to_screen(tile.x, tile.y), "t": t + shadow + _rng.randf() * duration(),
			"fait": false})
	impacts.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["t"]) < float(y["t"]))

func _process(delta: float) -> void:
	if done:
		return
	advance(delta)
	queue_redraw()
	if _sky != null:
		_sky.queue_redraw()

## Le temps passe (les tests l'appellent directement).
func advance(delta: float) -> void:
	if done:
		return
	t += delta
	if not started:
		if t >= 0.0:
			start()
		return
	if impacts.is_empty():
		done = true
		finished.emit(self)
		return
	for hit: Dictionary in impacts:
		# le sifflement de sa chute, puis l'impact (un seul son)
		if not bool(hit.get("siffle", false)) and t >= float(hit["t"]) - FALL:
			hit["siffle"] = true
			if game != null and game.has_method("play_sfx"):
				game.play_sfx("meteorite", hit["at"])
		if not bool(hit["fait"]) and t >= float(hit["t"]):
			hit["fait"] = true
			tally["impacts"] = int(tally["impacts"]) + 1
			if game != null and game.has_method("meteor_impact"):
				game.meteor_impact(self, hit["at"], _is_last_chance(hit))
	if impacts.size() > 0 and t >= float(impacts[-1]["t"]) + BLAST + 0.5:
		done = true
		finished.emit(self)

## Le dernier impact laisse du métal s'il n'en est pas encore tombé : au
## moins un gisement par pluie (décision du PO : une ressource rare, mais
## chaque pluie en apporte).
func _is_last_chance(hit: Dictionary) -> bool:
	return hit == impacts[-1] and int(tally["gisements"]) == 0

## Secondes avant la fin de la pluie.
func time_left() -> float:
	if not started:
		return -t + num("ombre", 2.5) + duration()
	return maxf(0.0, float(impacts[-1]["t"]) + BLAST - t) if not impacts.is_empty() else 0.0

## Les impacts dont l'ombre est au sol en ce moment : [point, avancée 0 à 1].
func shadows() -> Array:
	var out: Array = []
	var shadow: float = num("ombre", 2.5)
	for hit: Dictionary in impacts:
		var left: float = float(hit["t"]) - t
		if left > 0.0 and left <= shadow:
			out.append([hit["at"], 1.0 - left / shadow])
	return out

## Le rayon du souffle, en mètres.
func blast_m() -> float:
	return num("souffle", 3.0) + num("souffle_par_magnitude", 0.4) * magnitude

# --- Le dessin ----------------------------------------------------------------------------
const SHADOW: Color = Color(0.08, 0.05, 0.1)
const FIRE_CORE: Color = Color("fff3b0")
const FIRE_MID: Color = Color("ffb347")
const FIRE_OUT: Color = Color("e0532c")
const ROCK: Color = Color("3b3346")

## Les ombres au sol, qui grandissent et foncent jusqu'à l'impact.
func _draw() -> void:
	var rx: float = Echelle.pixels_per_ground_metre(Vector2.RIGHT) * blast_m()
	for s: Array in shadows():
		var p: Vector2 = (s[0] as Vector2) - position
		var k: float = float(s[1])
		_ellipse(self, p, rx * (0.35 + 0.65 * k), rx * 0.5 * (0.35 + 0.65 * k), Color(SHADOW, 0.15 + 0.4 * k))
		# un liseré qui bat : « écartez-vous ! »
		var ring: float = 0.5 + 0.5 * sin(t * 12.0)
		_ring(self, p, rx, rx * 0.5, Color(FIRE_OUT, (0.25 + 0.35 * ring) * k), 2.0)

## Le ciel : traînées de feu (signes), météorites qui tombent, éclairs.
func _draw_sky() -> void:
	# les traînées : nombreuses pendant les signes, quelques-unes ensuite
	var streaks: int = 7 if not started else 3
	for i in streaks:
		var seed: float = float(i) * 7.31
		var period: float = 2.2 + fmod(seed, 1.3)
		var f: float = fmod(t + seed, period) / period
		var start_p := Vector2(420.0 - fmod(seed * 97.0, 260.0), -420.0 + fmod(seed * 53.0, 160.0))
		var p: Vector2 = start_p + Vector2(-560.0, 260.0) * f
		var tail: Vector2 = Vector2(70.0, -32.0)
		var a: float = sin(PI * f)
		_sky.draw_line(p, p + tail, Color(FIRE_OUT, 0.5 * a), 3.0)
		_sky.draw_line(p, p + tail * 0.5, Color(FIRE_MID, 0.8 * a), 2.0)
		_sky.draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), Color(FIRE_CORE, a))
	for hit: Dictionary in impacts:
		var at: Vector2 = (hit["at"] as Vector2) - position
		var left: float = float(hit["t"]) - t
		if left > 0.0 and left <= FALL:
			# la météorite tombe : une boule de roche en feu et sa traînée
			var f: float = left / FALL
			var p: Vector2 = (at + FROM * f).round()
			var dir: Vector2 = FROM.normalized()
			for k in range(7, -1, -1):
				var q: Vector2 = p + dir * (16.0 * k)
				var c: Color = [FIRE_CORE, FIRE_CORE, FIRE_MID, FIRE_MID, FIRE_OUT, FIRE_OUT, FIRE_OUT, FIRE_OUT][k]
				_sky.draw_circle(q, 15.0 - k * 1.5, Color(c, 1.0 - k * 0.11))
			_sky.draw_circle(p + dir * 2.0, 7.0, ROCK)
		elif left <= 0.0 and -left < BLAST:
			# l'impact : un éclair, puis une onde de poussière et de feu
			var k: float = -left / BLAST
			var rx: float = Echelle.pixels_per_ground_metre(Vector2.RIGHT) * blast_m()
			if k < 0.4:
				var g: float = 1.0 - k / 0.4
				_ellipse(_sky, at, rx * 1.1, rx * 0.6, Color(FIRE_OUT, 0.7 * g))
				_ellipse(_sky, at + Vector2(0.0, -6.0), rx * 0.75, rx * 0.42, Color(FIRE_MID, 0.85 * g))
				_ellipse(_sky, at + Vector2(0.0, -10.0), rx * 0.4, rx * 0.25, Color(FIRE_CORE, g))
			_ring(_sky, at, rx * (0.4 + 0.9 * k), rx * 0.5 * (0.4 + 0.9 * k), Color(FIRE_MID, 1.0 - k), 4.0)
			for j in 8:
				var ang: float = TAU * float(j) / 8.0
				var d: Vector2 = Vector2(cos(ang), sin(ang) * 0.5) * rx * k * 1.1 + Vector2(0.0, -40.0 * sin(PI * k))
				_sky.draw_rect(Rect2((at + d).round(), Vector2(4, 3)), Color(ROCK, 1.0 - k))

func _ellipse(on: CanvasItem, c: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a: float = TAU * float(i) / 20.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	on.draw_colored_polygon(pts, color)

func _ring(on: CanvasItem, c: Vector2, rx: float, ry: float, color: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i in 21:
		var a: float = TAU * float(i) / 20.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	on.draw_polyline(pts, color, width)

# --- Sauvegarde ---------------------------------------------------------------------------
func to_dict() -> Dictionary:
	var list: Array = []
	for hit: Dictionary in impacts:
		list.append({"x": (hit["at"] as Vector2).x, "y": (hit["at"] as Vector2).y, "t": hit["t"], "fait": hit["fait"]})
	return {"x": position.x, "y": position.y, "magnitude": magnitude, "t": t, "commencee": started, "impacts": list,
		"bilan": tally.duplicate()}

func load_dict(d: Dictionary) -> void:
	t = float(d.get("t", t))
	started = bool(d.get("commencee", false))
	impacts.clear()
	for v: Variant in d.get("impacts", []):
		if v is Dictionary:
			impacts.append({"at": Vector2(float(v.get("x", 0.0)), float(v.get("y", 0.0))), "t": float(v.get("t", 0.0)),
				"fait": bool(v.get("fait", false))})
	var b: Variant = d.get("bilan", {})
	if b is Dictionary:
		tally.merge(b, true)
