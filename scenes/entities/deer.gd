extends SmallGame

class_name Deer

## Le cerf (#51) : il broute à l'orée des groupes d'arbres, s'enfuit quand
## un humain approche (resources/classes.cfg), puis s'arrête. Tué, il laisse
## 80 de nourriture.

## À l'échelle (#127) : 1,75 m avec la tête et les bois. Au nouveau style, le
## dessin (80 × 60, tools/pixel-art/make_animals_v2.py) est à sa taille
## d'affichage, montré à l'échelle 1.
const SPRITE_SCALE: float = 1.0
## Le point au sol est au milieu de l'image, en y = 56 (80 × 60).
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -26.0)
const HIT_RECT: Rect2 = Rect2(-24.0, -51.0, 48.0, 52.0)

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
