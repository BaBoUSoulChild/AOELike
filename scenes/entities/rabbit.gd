extends SmallGame

class_name Rabbit

## Le lapin (#51) : il sautille autour de son coin, s'enfuit quand un
## humain approche (resources/classes.cfg), puis broute. Tué, il laisse 25 de
## nourriture.

## À l'échelle (#127) : un lapin fait 30 cm, oreilles comprises. Au nouveau
## style, le dessin (16 × 14, tools/pixel-art/make_animals_v2.py) est à sa
## taille d'affichage, montré à l'échelle 1.
const SPRITE_SCALE: float = 1.0
## Le point au sol est au milieu du bas de l'image (16 × 14, sol en y = 13).
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -6.0)
const HIT_RECT: Rect2 = Rect2(-6.0, -9.0, 12.0, 10.0)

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
