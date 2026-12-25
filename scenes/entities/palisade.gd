extends Wall

class_name Palisade

## La palissade : un tronçon de pieux de bois par tuile. Celle du camp ennemi
## (#80) est posée en anneau, avec des trous pour portes ; celle du joueur
## (#193) se pose en ligne depuis le menu « Construire » et ferme le passage
## (voir Wall). Elle se frappe et brûle comme un bâtiment de bois.
## Fiche : [palissade] dans resources/batiments.cfg.

## Planches tirées par tools/pixel-art/make_palisade_v2.py (voir Wall) : le
## fanion des angles est rouille chez les pillards, bleu au village.
const SHEETS: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/palisade/palisade.png"),
	preload("res://assets/civilizations/bretons/buildings/palisade/palisade_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/palisade/palisade_ruin.png"),
]
const OWN_SHEETS: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/palisade/palisade_own.png"),
	preload("res://assets/civilizations/bretons/buildings/palisade/palisade_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/palisade/palisade_ruin.png"),
]
## Zone de clic : la tuile et les pieux de toutes les cases (enveloppe tirée
## par make_palisade_v2.py).
const HIT_SPRITE: Array[Vector2] = [Vector2(-64.0, 0.0), Vector2(-38.7, -89.7), Vector2(26.8, -93.6),
	Vector2(36.4, -88.8), Vector2(64.0, 0.0), Vector2(58.8, 22.0), Vector2(9.5, 35.2), Vector2(-56.0, 13.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-69.4, -4.6), Vector2(-34.8, -39.2), Vector2(29.5, -36.9),
	Vector2(63.0, -19.5), Vector2(64.1, 1.4), Vector2(41.0, 19.0), Vector2(9.3, 35.5), Vector2(-47.8, 13.7)]
const FIRE_SPOTS: Array[Vector2] = [Vector2(80.0, 71.0)]

func _init() -> void:
	type_id = "palissade"

func _wall_sheets() -> Array[Texture2D]:
	return OWN_SHEETS if is_own() else SHEETS

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 100.0
