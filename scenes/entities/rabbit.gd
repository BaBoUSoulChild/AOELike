extends SmallGame

class_name Rabbit

## Le lapin (#51) : il sautille autour de son coin, s'enfuit quand un
## humain approche (resources/classes.cfg), puis broute. Tué, il laisse 25 de
## nourriture.

## À l'échelle (#127) : un lapin fait 30 cm, oreilles comprises (le dessin
## de 24 × 20 est réduit de moitié).
const SPRITE_SCALE: float = 0.5
## Le point au sol est au milieu du bas de l'image (24 × 20, sol en y = 18).
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -8.0)
const HIT_RECT: Rect2 = Rect2(-6.0, -8.0, 12.0, 9.0)

func _init() -> void:
	super()
	class_id = "lapin"
	sprite_scale = SPRITE_SCALE
	sprite_offset = SPRITE_OFFSET
	hit_rect = HIT_RECT
	wander_radius = 70.0
	placeholder_size = Vector2(9.0, 7.0)

func art_name() -> String:
	return "rabbit"

## Le lapereau (#69).
func young_art_name() -> String:
	return "kit"
