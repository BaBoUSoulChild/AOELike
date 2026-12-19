extends Building

class_name Barracks

## La caserne (#46) : elle produit le soldat. Son prix, ses PV, son chantier
## et ce qu'elle produit viennent de sa fiche dans resources/batiments.cfg ;
## le reste de la base commune Building (#53). Emprise de deux tuiles.
## Son dessin breton, en bois ou en pierre (#70), avec ses états de dégâts
## (#45), le Gwenn ha Du au mât et un râtelier de lances.

## Dessins tirés par tools/pixel-art/make_barracks.py (toile 440 × 420,
## ancrage au centre de l'emprise).
const TEXTURE: Texture2D = preload("res://assets/shared/buildings/barracks.png")
const TEX_DAMAGED: Texture2D = preload("res://assets/shared/buildings/barracks_damaged.png")
const TEX_BURNING: Texture2D = preload("res://assets/shared/buildings/barracks_burning.png")
const TEX_RUIN: Texture2D = preload("res://assets/shared/buildings/barracks_ruin.png")
const TEX_STONE: Texture2D = preload("res://assets/shared/buildings/barracks_stone.png")
const TEX_STONE_DAMAGED: Texture2D = preload("res://assets/shared/buildings/barracks_stone_damaged.png")
const TEX_STONE_BURNING: Texture2D = preload("res://assets/shared/buildings/barracks_stone_burning.png")
const TEX_STONE_RUIN: Texture2D = preload("res://assets/shared/buildings/barracks_stone_ruin.png")
## Celle du camp ennemi (#80) : mêmes formes, aux couleurs des pillards
## (tools/pixel-art/make_enemy_camp.py), en bois seulement.
const TEX_ENEMY: Array[Texture2D] = [
	preload("res://assets/shared/buildings/enemy_barracks.png"),
	preload("res://assets/shared/buildings/enemy_barracks_damaged.png"),
	preload("res://assets/shared/buildings/enemy_barracks_burning.png"),
	preload("res://assets/shared/buildings/enemy_barracks_ruin.png"),
]
const SPRITE_SCALE: float = 0.6
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -90.0)
## En feu : les flammes sortent de ces trous du toit (pixels du dessin).
const FIRE_SPOTS: Array[Vector2] = [Vector2(152.0, 227.0), Vector2(237.0, 243.0)]

## Zones de clic du dessin, en coordonnées locales (tools/hit_shapes.py).
const HIT_SPRITE: Array[Vector2] = [Vector2(-89.4, -93.6), Vector2(-57.0, -101.4), Vector2(-29.4, -103.2), Vector2(-19.8, -98.4), Vector2(99.6, -18.6), Vector2(99.6, -15.0), Vector2(84.6, 9.6), Vector2(75.6, 18.0), Vector2(40.2, 35.4), Vector2(17.4, 42.6), Vector2(-89.4, -3.0), Vector2(-99.0, -30.6)]
const HIT_RUIN: Array[Vector2] = [Vector2(-82.2, -25.2), Vector2(-16.8, -49.8), Vector2(82.8, -9.6), Vector2(84.6, 2.4), Vector2(84.6, 9.6), Vector2(15.0, 47.4), Vector2(4.2, 43.2), Vector2(-87.6, -3.6)]
const HIT_STONE: Array[Vector2] = [Vector2(-89.4, -93.6), Vector2(-57.0, -101.4), Vector2(-29.4, -103.2), Vector2(-19.8, -98.4), Vector2(99.6, -18.6), Vector2(99.6, -16.2), Vector2(84.6, 9.6), Vector2(75.6, 18.0), Vector2(40.2, 35.4), Vector2(17.4, 42.6), Vector2(-89.4, -3.0), Vector2(-99.0, -31.8)]
const HIT_STONE_RUIN: Array[Vector2] = [Vector2(-84.0, -19.8), Vector2(-82.2, -25.2), Vector2(-16.8, -49.8), Vector2(82.8, -9.6), Vector2(84.6, -1.8), Vector2(84.6, 9.6), Vector2(17.4, 42.6), Vector2(0.0, 41.4), Vector2(-83.4, -0.6), Vector2(-84.6, -7.8)]

func _init() -> void:
	type_id = "caserne"

func _state_textures() -> Array[Texture2D]:
	if faction != Unit.Faction.PLAYER:
		return TEX_ENEMY
	if build_material == "pierre":
		return [TEX_STONE, TEX_STONE_DAMAGED, TEX_STONE_BURNING, TEX_STONE_RUIN]
	return [TEXTURE, TEX_DAMAGED, TEX_BURNING, TEX_RUIN]

## Le dessin a été fait pour une emprise de 2 tuiles (#125).
func _drawing_tiles() -> int:
	return 2

func _sprite_scale() -> float:
	return SPRITE_SCALE

func _sprite_offset() -> Vector2:
	return SPRITE_OFFSET

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	if build_material == "pierre":
		return HIT_STONE_RUIN if _ruined else HIT_STONE
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 115.0
