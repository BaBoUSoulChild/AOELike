extends Building

class_name HeronTent

## Une tente du camp de Kevin, sur l'îlot aux pierres (mode Histoire, quête
## 6) : de la toile bleue et grise, le héron au-dessus de l'entrée. Elle ne
## produit rien et ne se construit pas.

## Dessins : tools/pixel-art/make_heron_camp.py (toile 260 × 260, centre de
## l'emprise en (130, 170), échelle 1).
const TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/buildings/heron_tent.png"),
	preload("res://assets/shared/buildings/heron_tent_damaged.png"),
	preload("res://assets/shared/buildings/heron_tent_burning.png"),
	preload("res://assets/shared/buildings/heron_tent_ruin.png"),
]
const CANVAS: Vector2 = Vector2(260, 260)
const ANCHOR: Vector2 = Vector2(130, 170)
const FIRE_SPOTS: Array[Vector2] = [Vector2(137.0, 150.0), Vector2(167.0, 113.0)]
const HIT_SPRITE: Array[Vector2] = [Vector2(-128.0, 0.0), Vector2(-45.0, -63.0), Vector2(45.0, -108.0), Vector2(48.0, -108.0),
	Vector2(129.0, 0.0), Vector2(129.0, 1.0), Vector2(1.0, 65.0), Vector2(-128.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-128.0, 0.0), Vector2(0.0, -64.0), Vector2(129.0, 0.0), Vector2(1.0, 65.0)]

func _init() -> void:
	type_id = "tente_heron"

func _state_textures() -> Array[Texture2D]:
	return TEXTURES

func _drawing_tiles() -> int:
	return 2

func _sprite_scale() -> float:
	return 1.0

func _sprite_offset() -> Vector2:
	return CANVAS / 2.0 - ANCHOR

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

## Abattue, elle est à plat : elle ne cache personne et on marche dessus.
func contains_point(world_pos: Vector2) -> bool:
	return not _ruined and super.contains_point(world_pos)

func _drawing_bar_height() -> float:
	return 124.0
