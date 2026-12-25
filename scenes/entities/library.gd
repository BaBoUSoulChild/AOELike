extends Workshop

class_name Library

## La bibliothèque (#85) : le lieu du savoir. Des personnages y entrent
## comme chercheurs (clic droit) ; tant qu'ils y travaillent, la recherche
## en cours (Techniques) avance selon leur intelligence (#62), et ils y
## gagnent de l'expérience (#64). Une bibliothèque détruite laisse sortir ses
## chercheurs : la recherche s'arrête sans rien perdre (décision du PO).
## Prix, PV, chantier, emprise et places : resources/batiments.cfg.

## Dessins au nouveau style, tirés par tools/pixel-art/make_library_v2.py,
## à la bonne taille (emprise de 4 tuiles, échelle 1) : toile 560 × 480,
## centre de l'emprise en (280, 330).
const TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/library/library.png"),
	preload("res://assets/civilizations/bretons/buildings/library/library_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/library/library_burning.png"),
	preload("res://assets/civilizations/bretons/buildings/library/library_ruin.png"),
]
const CANVAS: Vector2 = Vector2(560, 480)
const ANCHOR: Vector2 = Vector2(280, 330)
const FIRE_SPOTS: Array[Vector2] = [Vector2(254.0, 105.0), Vector2(342.0, 165.0), Vector2(316.0, 98.0)]
## Zones de clic du dessin, en coordonnées locales : tirées par make_library_v2.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-256.0, 0.0), Vector2(-54.0, -300.0), Vector2(30.8, -312.1), Vector2(49.0, -303.0),
	Vector2(190.0, -156.0), Vector2(204.0, -141.0), Vector2(257.0, 0.0), Vector2(257.0, 1.0), Vector2(0.5, 129.2), Vector2(-256.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-256.0, 0.0), Vector2(-89.0, -156.0), Vector2(-83.0, -159.0), Vector2(-76.0, -162.0),
	Vector2(7.7, -182.2), Vector2(128.0, -127.0), Vector2(172.0, -105.0), Vector2(257.6, 0.7), Vector2(0.5, 129.2), Vector2(-256.0, 1.0)]

## Les chercheurs au travail : les travailleurs de l'atelier.
var researchers: Array[Human]:
	get:
		return workers

func _init() -> void:
	type_id = "bibliotheque"

func _state_textures() -> Array[Texture2D]:
	return TEXTURES

func _drawing_tiles() -> int:
	return 4

func _sprite_scale() -> float:
	return 1.0

func _sprite_offset() -> Vector2:
	return CANVAS / 2.0 - ANCHOR

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 322.0

## Places de chercheurs (batiments.cfg, « chercheurs »).
func places_key() -> String:
	return "chercheurs"

func activity() -> String:
	return Life.RESEARCH

## Le savoir apporté par seconde par un chercheur : son intelligence (#62),
## freinée comme son rendement.
func worker_rate(h: Human) -> float:
	return h.research_rate()

## Le savoir apporté par seconde : la somme de ce qu'apporte chaque chercheur.
func knowledge_rate() -> float:
	return work_rate()
