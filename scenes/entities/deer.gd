extends SmallGame

class_name Deer

## Le cerf (#51) : il broute à l'orée des groupes d'arbres, s'enfuit quand
## un humain approche (resources/classes.cfg), puis s'arrête. Tué, il laisse
## 80 de nourriture.

## À l'échelle (#127) : 1,6 m au garrot avec la tête et les bois.
const SPRITE_SCALE: float = 1.1
## Le point au sol est au milieu du bas de l'image (56 × 52, sol en y = 49).
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -23.0)
const HIT_RECT: Rect2 = Rect2(-26.4, -50.6, 52.8, 52.8)

func _init() -> void:
	super()
	class_id = "cerf"
	sprite_scale = SPRITE_SCALE
	sprite_offset = SPRITE_OFFSET
	hit_rect = HIT_RECT
	wander_radius = 90.0
	placeholder_size = Vector2(44.0, 44.0)

func art_name() -> String:
	return "deer"

## Le faon (#69).
func young_art_name() -> String:
	return "fawn"
