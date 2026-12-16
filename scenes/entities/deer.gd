extends SmallGame

class_name Deer

## Le cerf (#51) : il broute à l'orée des groupes d'arbres, s'enfuit à
## 140 px/s quand un humain approche, puis s'arrête. Tué, il laisse 80 de
## nourriture.

const SPRITE_SCALE: float = 1.0
## Le point au sol est au milieu du bas de l'image (56 × 52, sol en y = 49).
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -23.0)
const HIT_RECT: Rect2 = Rect2(-24.0, -46.0, 48.0, 48.0)

func _init() -> void:
	super()
	class_id = "cerf"
	sprite_scale = SPRITE_SCALE
	sprite_offset = SPRITE_OFFSET
	hit_rect = HIT_RECT
	wander_radius = 90.0
	placeholder_size = Vector2(40.0, 40.0)

func art_name() -> String:
	return "deer"

## Le faon (#69).
func young_art_name() -> String:
	return "fawn"
