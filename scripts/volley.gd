extends Node2D

class_name Volley

## Une volée de flèches en cloche (#247), pour tout ce qui tire : le navire de
## guerre et ses flèches enflammées, l'archer (#248) et sa flèche simple.
##
## Le tireur dit d'où part la volée, sur qui, avec quels dégâts ; elle suit sa
## courbe, d'autant plus haute que la cible est loin, et ne blesse qu'à
## l'arrivée de la première flèche. Une cible morte en route n'est pas
## touchée : la flèche simple se plante alors au sol.
##
## Chaque flèche est un objet de la carte, rangé à l'endroit du sol qu'elle
## survole : elle passe devant ou derrière les arbres et les bâtiments selon
## sa place. Les tirs passent par-dessus les murs et l'eau.

## Elle est arrivée ; `hit` : la cible était encore là.
signal landed(volley: Volley, hit: bool)

const FLIGHT_TIME: float = 0.7
## Entre deux flèches d'une même volée, en secondes.
const STAGGER: float = 0.09
## Le sommet de la courbe : une hauteur de base, plus une part de la distance.
const BASE_HEIGHT: float = 30.0
const RISE: float = 0.22
## Une flèche qui a manqué reste plantée, puis s'efface (secondes).
const STUCK_TIME: float = 2.5
const STUCK_FADE: float = 0.5

## Le tireur : c'est lui que la cible accuse du coup.
var shooter: Unit = null
var target: Node2D = null
var damage: float = 0.0
var arrows: int = 1
## Flèches enflammées (le navire) ou simples (l'archer).
var fire: bool = false
## Le point du sol sous le départ, celui de l'arrivée, et leur hauteur, en
## pixels au-dessus du sol.
var from: Vector2 = Vector2.ZERO
var to: Vector2 = Vector2.ZERO
var from_lift: float = 46.0
var to_lift: float = 16.0
var base_height: float = BASE_HEIGHT
var flight_time: float = FLIGHT_TIME

var _time: float = 0.0
var _done: bool = false
var _shafts: Array[Shaft] = []
var _spark: HitSpark = null

## Une volée part du point du sol `start` vers la cible. Les autres réglages
## (hauteurs, durée, flammes) se changent avant launch().
static func make(by: Unit, at: Node2D, dealt: float, start: Vector2, count: int = 1) -> Volley:
	var v := Volley.new()
	v.shooter = by
	v.target = at
	v.damage = dealt
	v.from = start
	v.to = at.position
	v.arrows = maxi(1, count)
	return v

## Elle entre dans la couche des personnages, celle qui range par profondeur.
func launch(layer: Node) -> Volley:
	name = "Volee"
	y_sort_enabled = true
	for i in arrows:
		var s := Shaft.new()
		s.fire = fire
		s.visible = false
		_shafts.append(s)
		add_child(s)
	layer.add_child(self)
	_place()
	return self

## Vrai tant qu'une flèche est en l'air.
func is_flying() -> bool:
	return _time < flight_time + STAGGER * arrows

func has_landed() -> bool:
	return _done

func _process(delta: float) -> void:
	_time += delta
	# la cible bouge : la flèche la suit
	if not _done and is_instance_valid(target) and target is Unit and not (target as Unit).is_dead():
		to = target.position
	if _time >= flight_time and not _done:
		_done = true
		_land()
	_place()
	if is_flying():
		return
	if fire or _time >= flight_time + STAGGER * arrows + STUCK_TIME:
		queue_free()

func _land() -> void:
	var by: Node = shooter if is_instance_valid(shooter) else null
	var hit: bool = false
	if is_instance_valid(target):
		if target is Unit and (target as Unit).is_targetable():
			hit = true
			(target as Unit).take_damage(damage, by)
		elif target is Building and not (target as Building).is_ruined():
			hit = true
			(target as Building).take_damage(damage, by)
	if not fire:
		for s: Shaft in _shafts:
			s.stuck = not hit
		if hit:
			_spark = HitSpark.new()
			add_child(_spark)
			_spark.play(&"arrow", to_global(to - Vector2(0.0, to_lift)))
	landed.emit(self, hit)

## Place chaque flèche sur sa courbe.
func _place() -> void:
	for i in _shafts.size():
		var s: Shaft = _shafts[i]
		var f: float = (_time - STAGGER * i) / flight_time
		if f >= 1.0 and s.stuck:
			s.visible = true
			s.modulate.a = clampf((flight_time + STUCK_TIME - _time) / STUCK_FADE, 0.0, 1.0)
			s.trail.clear()
			s.position = to + _aside(i)
			s.lift = 5.0
			s.queue_redraw()
			continue
		s.visible = f > 0.0 and f < 1.0
		if not s.visible:
			continue
		s.position = ground_at(f, i)
		s.lift = lift_at(f, i)
		var here: Vector2 = point_at(f, i)
		s.dir = (here - point_at(maxf(0.0, f - 0.05), i)).normalized()
		s.trail.clear()
		for k in range(1, 4):
			s.trail.append(point_at(maxf(0.0, f - 0.05 * k), i) - s.position)
		s.queue_redraw()

## Les flèches d'une même volée ne tombent pas toutes au même endroit.
func _aside(i: int) -> Vector2:
	return Vector2((i % 3 - 1) * 12.0, (i % 2) * 8.0 - 4.0) if arrows > 1 else Vector2.ZERO

## Le point du sol survolé, à la part `f` du trajet.
func ground_at(f: float, i: int = 0) -> Vector2:
	return from.lerp(to + _aside(i), f)

## Sa hauteur au-dessus de ce point, en pixels : une parabole.
func lift_at(f: float, _i: int = 0) -> float:
	var span: float = (from - Vector2(0.0, from_lift)).distance_to(to - Vector2(0.0, to_lift))
	var high: float = base_height + span * RISE
	return lerpf(from_lift, to_lift, f) + high * 4.0 * f * (1.0 - f)

## Là où on la voit.
func point_at(f: float, i: int = 0) -> Vector2:
	return ground_at(f, i) - Vector2(0.0, lift_at(f, i))

## Une flèche : son point au sol décide de l'ordre d'affichage, son dessin est
## `lift` pixels plus haut.
class Shaft extends Node2D:
	const TEXTURE: Texture2D = preload("res://assets/shared/fx/arrow.png")
	## Les 32 directions dessinées (tools/pixel-art/make_arrow.py).
	const TURNS: int = 32
	const SIZE: float = 27.0
	const SHAFT: Color = Color(0.42, 0.26, 0.2)
	const FLAME: Color = Color(1.0, 0.66, 0.24)
	const GLOW: Color = Color(1.0, 0.9, 0.55)
	const STREAK: Color = Color(1.0, 0.97, 0.84)
	const SHADE: Color = Color(0.27, 0.16, 0.27, 0.3)
	var fire: bool = false
	var stuck: bool = false
	var lift: float = 0.0
	var dir: Vector2 = Vector2.RIGHT
	## Les points d'avant, vus d'ici, du plus récent au plus ancien.
	var trail: Array[Vector2] = []

	func _draw() -> void:
		var at := Vector2(0.0, -lift)
		if fire:
			Pixels.line(self, at - dir * 13.0, at, SHAFT, 2.0)
			Pixels.disc(self, at, 4.0, 4.0, Color(FLAME, 0.75))
			Pixels.disc(self, at, 2.0, 2.0, GLOW)
			for k in trail.size():
				var r: float = 3.0 - 0.7 * (k + 1)
				Pixels.disc(self, trail[k], r, r, Color(FLAME, 0.4 - 0.1 * (k + 1)))
			return
		# tout tombe sur la grille des pixels, comme les personnages
		var grid: Vector2 = position.round() - position
		if not stuck:
			draw_rect(Rect2(grid + Vector2(-5.0, -1.0), Vector2(10.0, 2.0)), SHADE)
			for k in trail.size():
				var p: Vector2 = (trail[k] - dir * 8.0).round() + grid
				draw_rect(Rect2(p, Vector2(2.0, 1.0)), Color(STREAK, 0.8 - 0.22 * k))
		var turn: int = posmod(roundi(dir.angle() / TAU * TURNS), TURNS)
		# la position dit où est la pointe : l'image est centrée sur le milieu
		var corner: Vector2 = (at - dir * 9.0).round() + grid - Vector2.ONE * floorf(SIZE / 2.0)
		draw_texture_rect_region(TEXTURE, Rect2(corner, Vector2.ONE * SIZE), Rect2(turn * SIZE, 0.0, SIZE, SIZE))
