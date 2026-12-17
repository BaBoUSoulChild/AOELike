extends Control

class_name TutorialPointer

## Ce que le tutoriel montre (#149) : une flèche dorée qui rebondit au-dessus
## d'un objet de la carte (un villageois, un buisson, le Town Center…), ou un
## cadre doré qui pulse autour d'un bouton de l'interface.

const COLOR: Color = Color(1.0, 0.82, 0.3)
const OUTLINE: Color = Color(0.12, 0.08, 0.02)
## Hauteur de la pointe au-dessus du point visé, en pixels d'écran.
const LIFT: float = 70.0
const BOUNCE: float = 10.0

enum Kind { NONE, WORLD, UI }

var kind: Kind = Kind.NONE
## Où pointe la flèche, en pixels d'écran (sa pointe).
var tip: Vector2 = Vector2.ZERO
var ui_target: Control = null
var _t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

func clear() -> void:
	if kind != Kind.NONE:
		kind = Kind.NONE
		ui_target = null
		queue_redraw()

## La flèche au-dessus de ce point de la carte (le haut du dessin visé).
func point_world(game: Node2D, world_pos: Vector2) -> void:
	kind = Kind.WORLD
	ui_target = null
	var screen: Vector2 = game.get_viewport().get_canvas_transform() * world_pos
	var zoom: float = (game.get_node("IsoCamera") as Camera2D).zoom.x
	tip = screen - Vector2(0.0, LIFT * clampf(zoom, 0.4, 1.5))
	queue_redraw()

## Le cadre autour de ce bouton.
func point_ui(target: Control) -> void:
	kind = Kind.UI
	ui_target = target
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	if kind != Kind.NONE:
		queue_redraw()

func _draw() -> void:
	match kind:
		Kind.WORLD:
			var y: float = tip.y - absf(sin(_t * 4.0)) * BOUNCE
			var p := Vector2(tip.x, y)
			var arrow := PackedVector2Array([p, p + Vector2(-16, -22), p + Vector2(-6, -22),
				p + Vector2(-6, -46), p + Vector2(6, -46), p + Vector2(6, -22), p + Vector2(16, -22)])
			draw_colored_polygon(arrow, COLOR)
			arrow.append(p)
			draw_polyline(arrow, OUTLINE, 2.0)
		Kind.UI:
			if ui_target == null or not is_instance_valid(ui_target) or not ui_target.is_visible_in_tree():
				return
			var r: Rect2 = ui_target.get_global_rect().grow(4.0 + 3.0 * absf(sin(_t * 4.0)))
			r.position -= get_global_rect().position
			draw_rect(r, OUTLINE, false, 5.0)
			draw_rect(r, COLOR, false, 3.0)

## Pour les tests : la pointe de la flèche, ou le bouton encadré.
func is_pointing() -> bool:
	return kind != Kind.NONE
