extends Node2D

class_name Fireflies

## Lucioles (#57) : la nuit, de petites lumières dansent près des arbres. Un
## seul nœud les dessine toutes ; il ne fait rien le jour.

const PER_TREE: int = 2
const MAX_COUNT: int = 30
const COLOR: Color = Color(1.0, 0.95, 0.45)

var _spots: Array[Vector2] = []
var _phases: Array[float] = []
var _time: float = 0.0
## Pas de lucioles en automne ni en hiver (#72, le climat en décide).
var season_ok: bool = true

## Les lucioles volent près de ces arbres.
func setup(trees: Array[Vector2]) -> void:
	_spots.clear()
	_phases.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 51
	for p: Vector2 in trees:
		for i in PER_TREE:
			if _spots.size() >= MAX_COUNT:
				return
			_spots.append(p + Vector2(rng.randf_range(-40.0, 40.0), rng.randf_range(-24.0, 16.0)))
			_phases.append(rng.randf() * TAU)

func count() -> int:
	return _spots.size()

func is_shining() -> bool:
	return visible and Conditions.darkness > 0.05

func _process(delta: float) -> void:
	_time += delta
	visible = Conditions.darkness > 0.05 and not _spots.is_empty() and season_ok
	if visible:
		queue_redraw()

func _draw() -> void:
	var c: Color = Conditions.compensation()
	for i in _spots.size():
		var ph: float = _phases[i]
		var pos: Vector2 = _spots[i] + Vector2(sin(_time * 0.7 + ph) * 14.0, cos(_time * 0.9 + ph * 1.3) * 8.0 - 18.0)
		var blink: float = clampf(0.5 + 0.6 * sin(_time * 2.6 + ph * 3.0), 0.0, 1.0)
		var a: float = Conditions.darkness * blink
		var glow := Color(COLOR.r * c.r, COLOR.g * c.g, COLOR.b * c.b, a * 0.25)
		Pixels.disc(self, pos, 3.5, 3.5, glow)
		Pixels.disc(self, pos, 1.5, 1.5, Color(glow.r, glow.g, glow.b, a))
