extends Control

class_name TideGauge

## Les trois marées de Kevin (mode Histoire, quête 3) : trois vagues qui se
## vident l'une après l'autre, dans le cadre de la quête. Pour l'ambiance : la
## dernière garde toujours un fond d'eau, on ne peut pas perdre.

const WAVE: Vector2 = Vector2(22.0, 14.0)
const GAP: float = 4.0
const WATER: Color = Color("7fb4e6")
const LINE: Color = Color("fff6dc")
const LAST_DROP: float = 0.25

## Les marées passées, de 0 à 3.
var gone: float = 0.0:
	set(v):
		gone = clampf(v, 0.0, 3.0 - LAST_DROP)
		queue_redraw()

func _init() -> void:
	custom_minimum_size = Vector2(WAVE.x * 3.0 + GAP * 2.0, WAVE.y + 4.0)
	mouse_filter = Control.MOUSE_FILTER_PASS
	tooltip_text = "Les trois marées de Kevin"

func _draw() -> void:
	for i in 3:
		# la première à se vider est à gauche
		var level: float = clampf(1.0 - (gone - i), 0.0, 1.0)
		var x: float = i * (WAVE.x + GAP)
		var top := PackedVector2Array()
		for k in 12:
			var u: float = k / 11.0
			top.append(Vector2(x + u * WAVE.x, 3.0 + (1.0 - level) * (WAVE.y - 4.0) + sin(u * TAU) * 2.0 * level))
		if level > 0.02:
			var body: PackedVector2Array = top.duplicate()
			body.append(Vector2(x + WAVE.x, WAVE.y + 2.0))
			body.append(Vector2(x, WAVE.y + 2.0))
			draw_colored_polygon(body, WATER)
		draw_polyline(PackedVector2Array([Vector2(x, 2.0), Vector2(x, WAVE.y + 2.0), Vector2(x + WAVE.x, WAVE.y + 2.0), Vector2(x + WAVE.x, 2.0)]), Color(LINE, 0.7), 1.0)
