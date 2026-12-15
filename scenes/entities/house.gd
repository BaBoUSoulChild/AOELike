extends Building

class_name House

## La maison (#90) : 5 places de population, et son dessin breton en bois,
## avec ses états de dégâts (#45). Le reste (coût, PV, chantier) vient de sa
## fiche dans resources/batiments.cfg et de la base commune Building (#53).

## Dessins tirés par tools/pixel-art/make_house.py : même toile et même
## ancrage que le chantier.
const TEXTURE: Texture2D = preload("res://assets/shared/buildings/house.png")
const TEX_DAMAGED: Texture2D = preload("res://assets/shared/buildings/house_damaged.png")
const TEX_BURNING: Texture2D = preload("res://assets/shared/buildings/house_burning.png")
const TEX_RUIN: Texture2D = preload("res://assets/shared/buildings/house_ruin.png")
const SPRITE_SCALE: float = 0.6
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -50.0)
## En feu : les flammes sortent de ces trous du chaume (pixels du dessin).
const FIRE_SPOTS: Array[Vector2] = [Vector2(82.0, 110.0), Vector2(123.0, 115.0)]

## Zone de clic du dessin (toit compris), en coordonnées locales.
## Générée par tools/hit_shapes.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-45.6, -20.4), Vector2(-25.2, -60.0), Vector2(-21.6, -63.6), Vector2(-14.4, -66.6), Vector2(-9.6, -64.2), Vector2(27.6, -34.2), Vector2(47.4, -15.0), Vector2(47.4, -11.4), Vector2(38.4, 4.8), Vector2(7.2, 19.8), Vector2(-36.6, -2.4), Vector2(-45.6, -16.8)]
const HIT_RUIN: Array[Vector2] = [Vector2(-36.0, -18.6), Vector2(-4.8, -25.8), Vector2(37.8, -14.4), Vector2(39.0, 4.2), Vector2(8.4, 19.8), Vector2(1.2, 20.4), Vector2(-39.6, -1.2)]

func _init() -> void:
	type_id = "maison"

func _state_textures() -> Array[Texture2D]:
	return [TEXTURE, TEX_DAMAGED, TEX_BURNING, TEX_RUIN]

func _sprite_scale() -> float:
	return SPRITE_SCALE

func _sprite_offset() -> Vector2:
	return SPRITE_OFFSET

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

func _bar_height() -> float:
	return 74.0
