extends Node2D

class_name StoryPing

## Le bouton « Objectif » du mode Histoire : un cercle doré se referme sur le
## but de la quête, puis disparaît. Il se dessine par-dessus tout.

const TIME: float = 1.4
const FROM: float = 150.0
const TO: float = 34.0
const COLOR: Color = Color("ffd98a")

var _time: float = 0.0

func _ready() -> void:
	z_index = 50

func _process(delta: float) -> void:
	_time += delta
	if _time >= TIME:
		queue_free()
	queue_redraw()

func _draw() -> void:
	var t: float = clampf(_time / TIME, 0.0, 1.0)
	var r: float = lerpf(FROM, TO, smoothstep(0.0, 0.7, t))
	var color := Color(COLOR, 1.0 - smoothstep(0.75, 1.0, t))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, color, 5.0)
