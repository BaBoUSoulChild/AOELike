extends SmallGame

class_name Rabbit

## Le lapin (#51) : il sautille autour de son coin, s'enfuit à 130 px/s
## quand un humain approche, puis broute. Tué, il laisse 25 de nourriture.

const SPRITE_SCALE: float = 1.0
## Le point au sol est au milieu du bas de l'image (24 × 20, sol en y = 18).
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -8.0)
const HIT_RECT: Rect2 = Rect2(-12.0, -16.0, 24.0, 18.0)

func _init() -> void:
	super()
	class_id = "lapin"
	sprite_scale = SPRITE_SCALE
	sprite_offset = SPRITE_OFFSET
	hit_rect = HIT_RECT
	wander_radius = 70.0
	placeholder_size = Vector2(18.0, 14.0)

func art_name() -> String:
	return "rabbit"

## Le lapereau (#69).
func young_art_name() -> String:
	return "kit"
