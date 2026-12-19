extends Building

class_name Barracks

## La caserne (#46) : elle produit le soldat. Son prix, ses PV, son chantier
## et ce qu'elle produit viennent de sa fiche dans resources/batiments.cfg ;
## le reste de la base commune Building (#53). Emprise de deux tuiles.
## Son dessin breton, en bois ou en pierre (#70), avec ses états de dégâts
## (#45), sa cour d'entraînement (mannequins de paille, râtelier, cible) et
## son étendard.

## Dessins au nouveau style (tools/pixel-art/make_barracks_v2.py), à la
## bonne taille : emprise de 5 tuiles, échelle 1. Toile 680 × 580, centre
## de l'emprise en (340, 400).
const TEXTURE: Texture2D = preload("res://assets/shared/buildings/barracks.png")
const TEX_DAMAGED: Texture2D = preload("res://assets/shared/buildings/barracks_damaged.png")
const TEX_BURNING: Texture2D = preload("res://assets/shared/buildings/barracks_burning.png")
const TEX_RUIN: Texture2D = preload("res://assets/shared/buildings/barracks_ruin.png")
const TEX_STONE: Texture2D = preload("res://assets/shared/buildings/barracks_stone.png")
const TEX_STONE_DAMAGED: Texture2D = preload("res://assets/shared/buildings/barracks_stone_damaged.png")
const TEX_STONE_BURNING: Texture2D = preload("res://assets/shared/buildings/barracks_stone_burning.png")
const TEX_STONE_RUIN: Texture2D = preload("res://assets/shared/buildings/barracks_stone_ruin.png")
## Celle du camp ennemi (#80) : mêmes formes, aux couleurs des pillards
## (toit prune, bois sombre, étendard rouille, pieux), en bois seulement ;
## tirée par le même script, elle a la même zone de clic et les mêmes foyers.
const TEX_ENEMY: Array[Texture2D] = [
	preload("res://assets/shared/buildings/enemy_barracks.png"),
	preload("res://assets/shared/buildings/enemy_barracks_damaged.png"),
	preload("res://assets/shared/buildings/enemy_barracks_burning.png"),
	preload("res://assets/shared/buildings/enemy_barracks_ruin.png"),
]
const SPRITE_SCALE: float = 1.0
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -110.0)
## En feu : les flammes sortent de ces trous du toit (pixels du dessin).
const FIRE_SPOTS: Array[Vector2] = [Vector2(327.0, 141.0), Vector2(472.0, 178.0), Vector2(387.0, 195.0)]

## Zones de clic du dessin, en coordonnées locales : enveloppes des pixels
## opaques, affichées par tools/pixel-art/make_barracks_v2.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-228.0, -247.0), Vector2(-65.0, -363.0), Vector2(-64.0, -363.0), Vector2(228.0, -217.0), Vector2(230.0, -215.0), Vector2(233.0, -211.0), Vector2(292.8, -128.3), Vector2(295.0, -125.0), Vector2(321.2, 0.9), Vector2(0.5, 161.2), Vector2(-320.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-108.0, -192.0), Vector2(-98.0, -197.0), Vector2(-85.0, -203.0), Vector2(16.2, -233.4), Vector2(222.0, -137.0), Vector2(232.0, -132.0), Vector2(244.6, -122.6), Vector2(272.0, -85.0), Vector2(321.4, 0.7), Vector2(252.0, 46.0), Vector2(0.5, 161.2), Vector2(-320.7, 0.6)]
const HIT_STONE: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-228.0, -247.0), Vector2(-65.0, -363.0), Vector2(-64.0, -363.0), Vector2(228.0, -217.0), Vector2(230.0, -215.0), Vector2(233.0, -211.0), Vector2(292.8, -128.3), Vector2(295.0, -125.0), Vector2(321.2, 0.9), Vector2(0.5, 161.2), Vector2(-320.0, 1.0)]
const HIT_STONE_RUIN: Array[Vector2] = [Vector2(-108.0, -192.0), Vector2(-98.0, -197.0), Vector2(-85.0, -203.0), Vector2(16.2, -233.4), Vector2(222.0, -137.0), Vector2(232.0, -132.0), Vector2(244.6, -122.6), Vector2(272.0, -85.0), Vector2(321.4, 0.7), Vector2(252.0, 46.0), Vector2(0.5, 161.2), Vector2(-320.7, 0.6)]

func _init() -> void:
	type_id = "caserne"

func _state_textures() -> Array[Texture2D]:
	if faction != Unit.Faction.PLAYER:
		return TEX_ENEMY
	if build_material == "pierre":
		return [TEX_STONE, TEX_STONE_DAMAGED, TEX_STONE_BURNING, TEX_STONE_RUIN]
	return [TEXTURE, TEX_DAMAGED, TEX_BURNING, TEX_RUIN]

## Le dessin est fait à la taille de son emprise (nouveau style).
func _drawing_tiles() -> int:
	return get_footprint_tiles()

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
	return 340.0
