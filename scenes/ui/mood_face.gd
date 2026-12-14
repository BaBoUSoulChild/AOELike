extends Control

class_name MoodFace

## Petit visage d'humeur (#83), dans le panneau de sélection : vert et
## souriant (content), jaune et neutre, rouge et triste (mécontent).

const SIZE: float = 18.0
const COLORS: Array[Color] = [Color(0.45, 0.82, 0.35), Color(0.95, 0.8, 0.3), Color(0.92, 0.35, 0.25)]
const INK: Color = Color(0.12, 0.09, 0.07)

var level: Mood.Level = Mood.Level.CONTENT:
	set(value):
		if value != level:
			level = value
			queue_redraw()

func _init() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var r: float = SIZE * 0.5
	var c := Vector2(r, r)
	draw_circle(c, r, COLORS[level])
	draw_arc(c, r - 0.5, 0.0, TAU, 24, INK, 1.0, true)
	draw_circle(c + Vector2(-3.5, -2.5), 1.4, INK)
	draw_circle(c + Vector2(3.5, -2.5), 1.4, INK)
	match level:
		Mood.Level.CONTENT:
			draw_arc(c + Vector2(0.0, 0.5), 4.5, 0.35, PI - 0.35, 10, INK, 1.5, true)
		Mood.Level.NEUTRAL:
			draw_line(c + Vector2(-4.0, 4.0), c + Vector2(4.0, 4.0), INK, 1.5, true)
		_:
			draw_arc(c + Vector2(0.0, 8.5), 4.5, PI + 0.45, TAU - 0.45, 10, INK, 1.5, true)
