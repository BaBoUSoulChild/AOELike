extends Node2D

class_name Crater

## Le cratère d'une météorite (#77) : un trou de terre brûlée, cerclé d'un
## bourrelet de terre rejetée, posé au sol (sous les personnages). Il reste
## un moment, puis s'efface. Il ne gêne pas le passage.

## Rayon au sol, en mètres.
var radius_m: float = 2.0
## Secondes avant qu'il s'efface tout à fait (le dernier quart en fondu).
var life: float = 300.0
var age: float = 0.0
var _rng_seed: int = 0

const EARTH: Color = Color("6b5440")
const BURNT: Color = Color("3a2e2a")
const RIM: Color = Color("9b7f5c")
const EMBER: Color = Color("ff9a3c")
const FOAM: Color = Color("e8f1fa")
const SPRAY: Color = Color("a3c4de")
## Une gerbe d'écume (#73) : la météorite est tombée dans l'eau ; des
## cercles qui s'élargissent, quelques secondes.
var splash: bool = false

func setup(at: Vector2, radius: float, seconds: float, seed_value: int) -> void:
	position = at
	radius_m = radius
	life = seconds
	_rng_seed = seed_value

func setup_splash(at: Vector2, radius: float) -> void:
	position = at
	radius_m = radius
	life = 2.5
	splash = true

func _process(delta: float) -> void:
	age += delta
	if age >= life:
		queue_free()
		return
	# les braises s'éteignent en une dizaine de secondes
	if splash or age < 12.0 or fmod(age, 1.0) < delta:
		queue_redraw()

func alpha() -> float:
	return clampf((life - age) / maxf(1.0, life * 0.25), 0.0, 1.0)

func _draw() -> void:
	if splash:
		_draw_splash()
		return
	var a: float = alpha()
	var rx: float = Echelle.pixels_per_ground_metre(Vector2.RIGHT) * radius_m
	var ry: float = rx * 0.5
	var rng := RandomNumberGenerator.new()
	rng.seed = _rng_seed
	# le bourrelet : des mottes de terre autour
	for i in 14:
		var ang: float = TAU * float(i) / 14.0 + rng.randf() * 0.3
		var r: float = 1.12 + rng.randf() * 0.18
		var p := Vector2(cos(ang) * rx * r, sin(ang) * ry * r).round()
		_ellipse(p, rx * 0.2, ry * 0.2, Color(RIM, a))
	_ellipse(Vector2.ZERO, rx * 1.05, ry * 1.05, Color(EARTH, a))
	_ellipse(Vector2(0.0, ry * 0.12), rx * 0.78, ry * 0.7, Color(BURNT, a))
	# les braises du fond, les premières secondes
	var glow: float = clampf(1.0 - age / 12.0, 0.0, 1.0)
	if glow > 0.0:
		for i in 6:
			var p := Vector2(rng.randf_range(-0.5, 0.5) * rx, rng.randf_range(-0.3, 0.4) * ry).round()
			draw_rect(Rect2(p, Vector2(3.0, 2.0)), Color(EMBER, glow * a * (0.6 + 0.4 * sin(age * 9.0 + i))))

func _draw_splash() -> void:
	var k: float = clampf(age / life, 0.0, 1.0)
	var rx: float = Echelle.pixels_per_ground_metre(Vector2.RIGHT) * radius_m
	var a: float = 1.0 - k
	for ring in 3:
		var r: float = rx * (0.3 + 1.2 * k + 0.35 * ring)
		var pts := PackedVector2Array()
		for i in 25:
			var t: float = TAU * float(i) / 24.0
			pts.append(Vector2(cos(t) * r, sin(t) * r * 0.5).round())
		draw_polyline(pts, Color(FOAM if ring == 0 else SPRAY, a * (1.0 - 0.3 * ring)), 3.0)
	# la colonne d'eau qui retombe
	var h: float = rx * 1.2 * sin(minf(1.0, k * 2.0) * PI)
	if h > 1.0:
		_ellipse(Vector2(0.0, -h * 0.5), rx * 0.22, h * 0.5, Color(FOAM, a))

func _ellipse(c: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 18:
		var t: float = TAU * float(i) / 18.0
		pts.append(c + Vector2(cos(t) * rx, sin(t) * ry))
	draw_colored_polygon(pts, color)

func to_dict() -> Dictionary:
	return {"x": position.x, "y": position.y, "rayon": radius_m, "vie": life, "age": age, "graine": _rng_seed}
