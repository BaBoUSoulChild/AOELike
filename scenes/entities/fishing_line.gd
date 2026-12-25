extends Node2D

class_name FishingLine

## Le fil, le bouchon et la prise du pêcheur à la ligne (#224). Sa canne est
## dans son dessin (<qui>_fish_<d>.png) ; le reste est tracé ici, du bout de
## la canne au bouchon, qui flotte devant le banc, plonge quand ça mord et
## revient avec un poisson.

const THREAD: Color = Color(0.96, 0.97, 1.0, 0.85)
const CORK: Color = Color(0.91, 0.42, 0.29)
const CORK_TOP: Color = Color(1.0, 0.96, 0.9)
## La prise, pendue par la bouche, qui se débat (make_shoal.py).
const TEX_CAUGHT: Texture2D = preload("res://assets/shared/fx/fish_caught.png")
const CAUGHT_FRAMES: int = 4
const CAUGHT_FPS: float = 14.0
## Le bouchon plonge pendant les dernières secondes avant la prise.
const NIBBLE_TIME: float = 1.6
## La prise vole de l'eau à la main, puis le fil repart.
const CATCH_TIME: float = 0.55
const CAST_TIME: float = 0.45

var human: Human = null
## Où flotte le bouchon, en pixels de la carte.
var spot: Vector2 = Vector2.INF
## Secondes avant la prochaine prise.
var bite_in: float = 10.0
var _time: float = 0.0
var _caught: float = 0.0
var _cast: float = CAST_TIME

func _init(h: Human = null) -> void:
	human = h
	name = "Ligne"

## Ça a mordu : le poisson sort de l'eau.
func catch_fish() -> void:
	_caught = CATCH_TIME
	_cast = CAST_TIME

func is_landing() -> bool:
	return _caught > 0.0

func _process(delta: float) -> void:
	_time += delta
	if _caught > 0.0:
		_caught = maxf(0.0, _caught - delta)
	else:
		_cast = maxf(0.0, _cast - delta)
	queue_redraw()

func _draw() -> void:
	if human == null or spot == Vector2.INF:
		return
	var tip: Vector2 = human.rod_tip()
	var water: Vector2 = spot - human.position
	if _caught > 0.0:
		var f: float = 1.0 - _caught / CATCH_TIME
		var fish: Vector2 = water.lerp(tip + Vector2(0.0, 22.0), f) - Vector2(0.0, 40.0 * 4.0 * f * (1.0 - f) * 0.5)
		Pixels.line(self, tip, fish, THREAD)
		Foam.ring(self, water, 3.0 + 12.0 * f, f)
		_draw_fish(fish)
		return
	if _cast > 0.0:
		var k: float = 1.0 - _cast / CAST_TIME
		var at: Vector2 = tip.lerp(water, k) - Vector2(0.0, 60.0 * k * (1.0 - k))
		Pixels.line(self, tip, at, THREAD)
		_draw_cork(at)
		return
	var nibble: bool = bite_in < NIBBLE_TIME
	var dip: float = (3.0 + 2.5 * sin(_time * 21.0)) if nibble else 1.0 + sin(_time * 2.4)
	var cork: Vector2 = water + Vector2(0.0, dip)
	# le fil pend entre la canne et l'eau, tendu quand ça mord
	var sag: float = 3.0 if nibble else 12.0
	var pts := PackedVector2Array()
	for i in 13:
		var f: float = i / 12.0
		pts.append(tip.lerp(cork + Vector2(0.0, -4.0), f) + Vector2(0.0, sag * 4.0 * f * (1.0 - f)))
	Pixels.path(self, pts, THREAD)
	var ripple: float = fmod(_time * (1.6 if nibble else 0.45), 1.0)
	Foam.ring(self, water, 3.0 + 12.0 * ripple, ripple)
	_draw_cork(cork)

## Le bouchon : corail, le haut crème, posé sur des pixels entiers.
func _draw_cork(at: Vector2) -> void:
	var p: Vector2 = at.round()
	draw_rect(Rect2(p + Vector2(-1.0, -4.0), Vector2(2.0, 2.0)), CORK_TOP)
	draw_rect(Rect2(p + Vector2(-2.0, -2.0), Vector2(4.0, 1.0)), CORK_TOP)
	draw_rect(Rect2(p + Vector2(-3.0, -1.0), Vector2(6.0, 3.0)), CORK)
	draw_rect(Rect2(p + Vector2(-2.0, 2.0), Vector2(4.0, 1.0)), CORK)

func _draw_fish(at: Vector2) -> void:
	var size: Vector2 = TEX_CAUGHT.get_size() / Vector2(CAUGHT_FRAMES, 1.0)
	var frame: int = floori(_time * CAUGHT_FPS) % CAUGHT_FRAMES
	draw_texture_rect_region(TEX_CAUGHT, Rect2((at - Vector2(size.x / 2.0, 1.0)).round(), size), Rect2(Vector2(size.x * frame, 0.0), size))
