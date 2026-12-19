extends Building

class_name Stable

## L'écurie (#47) : elle produit le chevalier ; c'est le bâtiment le plus
## cher. Son prix, ses PV, son chantier et ce qu'elle produit viennent de sa
## fiche dans resources/batiments.cfg ; le reste de la base commune Building
## (#53). Emprise de deux tuiles. Son dessin breton, en bois ou en pierre
## (#70), avec ses états de dégâts (#45) : une grange basse aux grandes
## portes, ses box où passent des têtes de chevaux, son paddock (abreuvoir,
## bottes de foin, barre d'attache).

## Dessins au nouveau style (tools/pixel-art/make_stable_v2.py), à la
## bonne taille : emprise de 5 tuiles, échelle 1. Toile 680 × 560, centre
## de l'emprise en (340, 390).
const TEXTURE: Texture2D = preload("res://assets/shared/buildings/stable.png")
const TEX_DAMAGED: Texture2D = preload("res://assets/shared/buildings/stable_damaged.png")
const TEX_BURNING: Texture2D = preload("res://assets/shared/buildings/stable_burning.png")
const TEX_RUIN: Texture2D = preload("res://assets/shared/buildings/stable_ruin.png")
const TEX_STONE: Texture2D = preload("res://assets/shared/buildings/stable_stone.png")
const TEX_STONE_DAMAGED: Texture2D = preload("res://assets/shared/buildings/stable_stone_damaged.png")
const TEX_STONE_BURNING: Texture2D = preload("res://assets/shared/buildings/stable_stone_burning.png")
const TEX_STONE_RUIN: Texture2D = preload("res://assets/shared/buildings/stable_stone_ruin.png")
## Celle du camp ennemi (#80) : mêmes formes, aux couleurs des pillards
## (toit prune, bois sombre, étendard rouille, pieux), en bois seulement ;
## tirée par le même script, elle a la même zone de clic et les mêmes foyers.
const TEX_ENEMY: Array[Texture2D] = [
	preload("res://assets/shared/buildings/enemy_stable.png"),
	preload("res://assets/shared/buildings/enemy_stable_damaged.png"),
	preload("res://assets/shared/buildings/enemy_stable_burning.png"),
	preload("res://assets/shared/buildings/enemy_stable_ruin.png"),
]
const SPRITE_SCALE: float = 1.0
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -110.0)
## En feu : les flammes sortent de ces trous du toit (pixels du dessin).
const FIRE_SPOTS: Array[Vector2] = [Vector2(233.0, 232.0), Vector2(370.0, 185.0), Vector2(285.0, 175.0)]

## Zones de clic du dessin, en coordonnées locales : enveloppes des pixels
## opaques, affichées par tools/pixel-art/make_stable_v2.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-294.0, -93.0), Vector2(-291.0, -97.0), Vector2(-84.0, -335.0), Vector2(-72.6, -338.1), Vector2(74.0, -316.0), Vector2(257.0, -216.0), Vector2(289.0, -193.0), Vector2(290.0, -192.0), Vector2(321.1, 0.9), Vector2(1.0, 161.0), Vector2(0.0, 161.0), Vector2(-320.2, 0.9)]
const HIT_RUIN: Array[Vector2] = [Vector2(-273.0, -102.0), Vector2(-258.7, -111.2), Vector2(-4.7, -237.2), Vector2(35.0, -228.0), Vector2(111.0, -190.0), Vector2(128.0, -179.0), Vector2(301.0, -27.0), Vector2(321.5, 0.7), Vector2(285.2, 26.3), Vector2(0.5, 161.2), Vector2(-250.0, 42.0), Vector2(-320.4, 0.8)]
const HIT_STONE: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-294.0, -93.0), Vector2(-291.0, -97.0), Vector2(-84.0, -335.0), Vector2(-72.6, -338.1), Vector2(74.0, -316.0), Vector2(301.0, -27.0), Vector2(321.0, 0.0), Vector2(321.0, 1.0), Vector2(1.0, 161.0), Vector2(0.0, 161.0), Vector2(-320.0, 1.0)]
const HIT_STONE_RUIN: Array[Vector2] = [Vector2(-273.0, -102.0), Vector2(-258.7, -111.2), Vector2(-4.7, -237.2), Vector2(35.0, -228.0), Vector2(111.0, -190.0), Vector2(128.0, -179.0), Vector2(301.0, -27.0), Vector2(321.0, 0.0), Vector2(321.0, 1.0), Vector2(0.5, 161.2), Vector2(-250.0, 42.0), Vector2(-320.4, 0.8)]

func _init() -> void:
	type_id = "ecurie"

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
	return 310.0
