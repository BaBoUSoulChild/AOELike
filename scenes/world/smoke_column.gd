extends Node2D

class_name SmokeColumn

## Une colonne de fumée qui monte sans fin et que le vent couche : celle de la
## ville en feu, vue de l'îlot, ou la fumée violette de la sorcière (mode
## Histoire, quêtes 6 et 8). De gros flocons ronds, sans texture.

const PUFFS: int = 15

var tint: Color = Color(0.36, 0.31, 0.38)
var height: float = 420.0
var width: float = 34.0
var drift: float = 130.0
## Combien de secondes met un flocon pour monter.
var climb: float = 7.0
var _time: float = 0.0

func _init(color: Color = Color(0.36, 0.31, 0.38), tall: float = 420.0) -> void:
	tint = color
	height = tall
	width = tall * 0.085
	drift = tall * 0.3
	z_index = 1

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	for i in PUFFS:
		var up: float = fposmod(float(i) / PUFFS + _time / climb, 1.0)
		var at := Vector2(drift * up * up + sin(i * 2.4 + _time * 0.5) * width * 0.35 * up, -height * up)
		var size: float = width * (0.35 + 1.1 * up)
		var c: Color = tint.lerp(Color(0.86, 0.82, 0.9), up * 0.55)
		c.a = 0.85 * minf(1.0, up * 8.0) * (1.0 - up * up)
		Pixels.disc(self, at, size, size, c, 2)
		c = c.lightened(0.18)
		Pixels.disc(self, at + Vector2(-0.28, -0.3) * size, size * 0.6, size * 0.6, c, 2)
