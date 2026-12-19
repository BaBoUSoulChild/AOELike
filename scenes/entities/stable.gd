extends Building

class_name Stable

## L'écurie (#47) : elle produit le chevalier ; c'est le bâtiment le plus
## cher. Son prix, ses PV, son chantier et ce qu'elle produit viennent de sa
## fiche dans resources/batiments.cfg ; le reste de la base commune Building
## (#53). Emprise de deux tuiles. Son dessin breton, en bois ou en pierre
## (#70), avec ses états de dégâts (#45), ses portes d'écurie ouvertes et
## ses bottes de foin.

## Dessins tirés par tools/pixel-art/make_stable.py (toile 440 × 420,
## ancrage au centre de l'emprise).
const TEXTURE: Texture2D = preload("res://assets/shared/buildings/stable.png")
const TEX_DAMAGED: Texture2D = preload("res://assets/shared/buildings/stable_damaged.png")
const TEX_BURNING: Texture2D = preload("res://assets/shared/buildings/stable_burning.png")
const TEX_RUIN: Texture2D = preload("res://assets/shared/buildings/stable_ruin.png")
const TEX_STONE: Texture2D = preload("res://assets/shared/buildings/stable_stone.png")
const TEX_STONE_DAMAGED: Texture2D = preload("res://assets/shared/buildings/stable_stone_damaged.png")
const TEX_STONE_BURNING: Texture2D = preload("res://assets/shared/buildings/stable_stone_burning.png")
const TEX_STONE_RUIN: Texture2D = preload("res://assets/shared/buildings/stable_stone_ruin.png")
## Celle du camp ennemi (#80) : mêmes formes, aux couleurs des pillards
## (tools/pixel-art/make_enemy_camp.py), en bois seulement.
const TEX_ENEMY: Array[Texture2D] = [
	preload("res://assets/shared/buildings/enemy_stable.png"),
	preload("res://assets/shared/buildings/enemy_stable_damaged.png"),
	preload("res://assets/shared/buildings/enemy_stable_burning.png"),
	preload("res://assets/shared/buildings/enemy_stable_ruin.png"),
]
const SPRITE_SCALE: float = 0.6
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -90.0)
## En feu : les flammes sortent de ces trous du toit (pixels du dessin).
const FIRE_SPOTS: Array[Vector2] = [Vector2(139.0, 239.0), Vector2(228.0, 259.0)]

## Zones de clic du dessin, en coordonnées locales (tools/hit_shapes.py).
const HIT_SPRITE: Array[Vector2] = [Vector2(-101.4, -31.8), Vector2(-61.2, -87.6), Vector2(-29.4, -87.6), Vector2(-19.8, -82.8), Vector2(99.6, -9.0), Vector2(99.6, -5.4), Vector2(82.8, 23.4), Vector2(58.8, 34.8), Vector2(24.6, 43.8), Vector2(-2.4, 33.0), Vector2(-76.2, -3.6), Vector2(-85.8, -11.4), Vector2(-102.0, -27.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-84.6, -27.6), Vector2(-28.2, -48.6), Vector2(-25.8, -48.6), Vector2(82.8, -3.6), Vector2(84.6, 14.4), Vector2(23.4, 47.4), Vector2(20.4, 47.4), Vector2(5.4, 41.4), Vector2(-91.2, -7.8)]
const HIT_STONE: Array[Vector2] = [Vector2(-101.4, -31.8), Vector2(-61.2, -87.6), Vector2(-29.4, -87.6), Vector2(-19.8, -82.8), Vector2(99.6, -9.0), Vector2(99.6, -6.6), Vector2(82.8, 23.4), Vector2(58.8, 34.8), Vector2(24.6, 43.8), Vector2(-2.4, 33.0), Vector2(-76.2, -3.6), Vector2(-86.4, -12.0), Vector2(-102.0, -28.2)]
const HIT_STONE_RUIN: Array[Vector2] = [Vector2(-86.4, -22.2), Vector2(-84.6, -27.6), Vector2(-28.2, -48.6), Vector2(-25.8, -48.6), Vector2(82.8, -3.6), Vector2(84.6, 4.2), Vector2(84.6, 14.4), Vector2(24.6, 43.8), Vector2(2.4, 39.6), Vector2(-76.8, 0.0), Vector2(-86.4, -12.0)]

func _init() -> void:
	type_id = "ecurie"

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
	return 98.0
