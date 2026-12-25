extends Wall

class_name Dike

## La digue (#76, décision du PO du 13/12) : un muret de pierre, un par
## tuile, que l'on bâtit le long de la côte contre le tsunami. Elle arrête la
## vague tant qu'elle tient ; la vague la frappe (selon sa force et
## l'entretien) et, si elle cède, l'eau passe par la brèche, affaiblie.
## Personne ne la franchit (décision du PO, 22/12) : voir Wall.
## Fiche : [digue] dans resources/batiments.cfg.

## Planches tirées par tools/pixel-art/make_dike.py (voir Wall).
const SHEETS: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/dike/dike.png"),
	preload("res://assets/civilizations/bretons/buildings/dike/dike_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/dike/dike_ruin.png"),
]
const HIT_SPRITE: Array[Vector2] = [Vector2(-64.0, 0.0), Vector2(-48.0, -44.0), Vector2(-16.0, -60.0),
	Vector2(17.0, -60.0), Vector2(49.0, -44.0), Vector2(64.0, 0.0), Vector2(29.7, 22.9), Vector2(-6.1, 33.9)]
const HIT_RUIN: Array[Vector2] = [Vector2(-64.0, 0.0), Vector2(-29.0, -18.0), Vector2(0.0, -32.0),
	Vector2(34.0, -17.0), Vector2(64.0, 0.0), Vector2(36.0, 17.0), Vector2(0.0, 32.0), Vector2(-33.8, 17.7)]

func _init() -> void:
	type_id = "digue"

func _wall_sheets() -> Array[Texture2D]:
	return SHEETS

## Vrai si elle arrête encore l'eau : bâtie et debout.
func holds_water() -> bool:
	return built and not _ruined

## Pas de flammes : une digue de pierre ne brûle pas.
func _fire_spots() -> Array[Vector2]:
	return []

func _drawing_hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 70.0
