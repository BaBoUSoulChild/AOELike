extends Building

class_name Market

## Le marché (décision du PO du 22/12) : une source d'or qui ne s'épuise pas,
## pour les longues parties. On y échange du bois ou de la nourriture contre
## de l'or, par lots, depuis sa fiche ; chaque achat fait monter le prix, qui
## redescend avec le temps (Trade). Disponible dès le départ, sans or ni
## technique. Avec la technique « Monnaie » (#87), on y frappe aussi des
## pièces, et le marchand de passage y tient son étal (Caravan).
## Prix, PV, chantier et cours : [marche] de resources/batiments.cfg.

## Dessins tirés par tools/pixel-art/make_market.py, à la bonne taille
## (emprise de 3 tuiles, échelle 1) : toile 440 × 400, centre de l'emprise
## en (220, 270).
const TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/market/market.png"),
	preload("res://assets/civilizations/bretons/buildings/market/market_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/market/market_burning.png"),
	preload("res://assets/civilizations/bretons/buildings/market/market_ruin.png"),
]
const CANVAS: Vector2 = Vector2(440, 400)
const ANCHOR: Vector2 = Vector2(220, 270)
const FIRE_SPOTS: Array[Vector2] = [Vector2(211.0, 124.0), Vector2(263.0, 159.0)]
const HIT_SPRITE: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-46.0, -197.0), Vector2(-45.0, -197.0), Vector2(97.0, -126.0), Vector2(137.0, -100.7), Vector2(144.0, -96.0), Vector2(193.0, 0.0), Vector2(193.0, 1.0), Vector2(0.5, 97.2), Vector2(-192.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-5.0, -128.0), Vector2(0.5, -130.2), Vector2(6.0, -128.0), Vector2(129.0, -51.0), Vector2(193.0, 0.0), Vector2(193.0, 1.0), Vector2(1.0, 97.0), Vector2(0.0, 97.0), Vector2(-192.0, 1.0)]

func _init() -> void:
	type_id = "marche"

func _state_textures() -> Array[Texture2D]:
	return TEXTURES

func _drawing_tiles() -> int:
	return 3

func _sprite_scale() -> float:
	return 1.0

func _sprite_offset() -> Vector2:
	return CANVAS / 2.0 - ANCHOR

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 208.0

## Ouvert : terminé et debout.
func is_open() -> bool:
	return built and not _ruined and not health.dead
