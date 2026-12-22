extends Node2D

class_name StoryFlag

## La bannière du mode Histoire, au blason d'Ewen (un lionceau d'or sur champ
## rouge, demande du PO du 22/12) : plantée au sol, elle montre où aller. Son
## tissu ondule ; rien ne l'arrête et on ne peut pas la sélectionner.
## Dessin du tissu : tools/pixel-art/make_crest.py.

const MARGIN: float = 10.0
const CLOTH: Texture2D = preload("res://assets/shared/ui/banniere_ewen.png")
const POLE: float = 78.0
## L'ondulation gagne vers le bas : en pixels, et en tours par seconde.
const SWAY: float = 2.0
const SWAY_RATE: float = 2.6
const WOOD: Color = Color("6b4530")
const WOOD_LIGHT: Color = Color("a8744f")
const GOLD: Color = Color("f0c65e")

var _time: float = 0.0
## La place du tissu, pour la flèche du guide, qui se pose au-dessus : le
## dessin lui-même est fait plus bas, il ondule.
var _sprite: Sprite2D = null

## Le point touché est sur la bannière, du pied au tissu, à quelques pixels
## près.
func touch_test(world_pos: Vector2) -> bool:
	return Rect2(position.x - CLOTH.get_width() * 0.5, position.y - POLE, CLOTH.get_width(), POLE).grow(MARGIN).has_point(world_pos)

func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = CLOTH
	_sprite.position = Vector2(0.0, -POLE + CLOTH.get_height() * 0.5)
	_sprite.visible = false
	add_child(_sprite)

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, 9.0, Color(0.25, 0.12, 0.25, 0.3))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(-2.0, -POLE, 4.0, POLE), WOOD)
	draw_rect(Rect2(-2.0, -POLE, 1.0, POLE), WOOD_LIGHT)
	draw_circle(Vector2(0.0, -POLE - 2.0), 3.5, GOLD)
	var size: Vector2 = CLOTH.get_size()
	var top: float = -POLE + 6.0
	draw_rect(Rect2(-size.x * 0.5 - 3.0, top - 3.0, size.x + 6.0, 3.0), WOOD_LIGHT)
	for y in int(size.y):
		var shift: float = roundf(sin(_time * SWAY_RATE - y * 0.16) * SWAY * y / size.y)
		draw_texture_rect_region(CLOTH, Rect2(-size.x * 0.5 + shift, top + y, size.x, 1.0), Rect2(0.0, y, size.x, 1.0))
