extends Building

class_name Shelter

## L'abri (#60) : une cave à demi enterrée sous un tertre, où le village se
## protège pendant une apocalypse. Disponible dès le départ (décidé : 100
## bois, 300 PV). « Sonner l'alarme » y envoie tout le monde ; un second
## clic les renvoie au travail. Les personnages à l'abri sont invisibles,
## hors d'atteinte, et ne subissent pas l'apocalypse. Places : section
## [abri] de resources/apocalypses.cfg.

signal occupants_changed(shelter: Shelter)

## Dessins au nouveau style, tirés par tools/pixel-art/make_shelter_v2.py, à
## la bonne taille (emprise de 3 tuiles, échelle 1) : toile 408 × 300,
## centre de l'emprise en (204, 196).
const TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/shelter/shelter.png"),
	preload("res://assets/civilizations/bretons/buildings/shelter/shelter_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/shelter/shelter_burning.png"),
	preload("res://assets/civilizations/bretons/buildings/shelter/shelter_ruin.png"),
]
const CANVAS: Vector2 = Vector2(408, 300)
const ANCHOR: Vector2 = Vector2(204, 196)
const FIRE_SPOTS: Array[Vector2] = [Vector2(183.0, 115.0), Vector2(255.0, 122.0), Vector2(186.0, 206.0)]
## Zone de clic du dessin, en coordonnées locales : tirée par make_shelter_v2.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-100.0, -45.0), Vector2(-84.0, -63.0), Vector2(-57.0, -82.0), Vector2(-32.0, -92.0),
	Vector2(-19.0, -94.0), Vector2(-19.0, -121.0), Vector2(-9.0, -140.0), Vector2(10.0, -131.0), Vector2(20.0, -122.0),
	Vector2(21.0, -94.0), Vector2(34.0, -92.0), Vector2(59.0, -82.0), Vector2(86.0, -63.0), Vector2(101.0, -45.0),
	Vector2(193.0, 0.0), Vector2(193.0, 1.0), Vector2(1.0, 97.0), Vector2(-192.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(0.0, -96.0), Vector2(193.0, 0.0), Vector2(193.0, 1.0), Vector2(1.0, 97.0),
	Vector2(-192.0, 1.0)]

## Les personnages à l'abri en ce moment.
var occupants: Array[Human] = []

func _init() -> void:
	type_id = "abri"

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
	return 150.0

## Places de l'abri.
## La technique « Abris » (#85) les agrandit.
static func capacity() -> int:
	return roundi(Apocalypses.num("abri", "places", 15.0) * Techniques.factor("abri"))

func is_open() -> bool:
	return built and not _ruined and not health.dead

func has_room() -> bool:
	_prune()
	return occupants.size() < capacity()

## Devant l'entrée, où l'on entre et d'où l'on sort.
func door() -> Vector2:
	return position + Vector2(-75.0, 72.0)

func admit(h: Human) -> bool:
	if not is_open() or not has_room() or occupants.has(h) or h.is_dead():
		return false
	occupants.append(h)
	occupants_changed.emit(self)
	return true

func forget(h: Human) -> void:
	if occupants.has(h):
		occupants.erase(h)
		occupants_changed.emit(self)

## Le point où sort le n-ième, en rang devant l'entrée.
func exit_point(i: int) -> Vector2:
	return door() + Vector2((i % 5 - 2) * 22.0, (i / 5) * 14.0 + 6.0)

func _prune() -> void:
	for h: Human in occupants.duplicate():
		if not is_instance_valid(h) or h.is_dead():
			occupants.erase(h)
