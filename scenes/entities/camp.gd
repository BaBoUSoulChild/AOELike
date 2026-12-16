extends Building

class_name Camp

## Les camps de récolte (#135) : le camp de bûcheron (dépôt de bois) et le
## camp de mineur (dépôt d'or et de pierre). Les récolteurs déposent au
## dépôt le plus proche qui accepte leur charge (Building.nearest_depot).
## Prix, PV, chantier, emprise et ressources acceptées : resources/batiments.cfg.

## Dessins tirés par tools/pixel-art/make_camps.py, à la bonne taille
## (emprise de 3 tuiles, échelle 1) : toile 420 × 340, centre de l'emprise
## en (210, 230).
const TEXTURES: Dictionary = {
	"camp_bucheron": [
		preload("res://assets/shared/buildings/lumber_camp.png"),
		preload("res://assets/shared/buildings/lumber_camp_damaged.png"),
		preload("res://assets/shared/buildings/lumber_camp_burning.png"),
		preload("res://assets/shared/buildings/lumber_camp_ruin.png"),
	],
	"camp_mineur": [
		preload("res://assets/shared/buildings/mining_camp.png"),
		preload("res://assets/shared/buildings/mining_camp_damaged.png"),
		preload("res://assets/shared/buildings/mining_camp_burning.png"),
		preload("res://assets/shared/buildings/mining_camp_ruin.png"),
	],
}
## Au-delà de ce trajet (en mètres) entre la ressource et le dépôt, sans
## camp pour cette ressource, le narrateur conseille d'en bâtir un (validé par le PO, 16/12).
const HINT_METRES: float = 45.0
const CANVAS: Vector2 = Vector2(420, 340)
const ANCHOR: Vector2 = Vector2(210, 230)
## En feu : le toit de l'appentis (pixels du dessin).
const FIRE_SPOTS: Array[Vector2] = [Vector2(170.0, 120.0), Vector2(232.0, 128.0)]
## Zone de clic du dessin (toit compris), en coordonnées locales.
const HIT_SPRITE: Array[Vector2] = [Vector2(-182.0, 0.0), Vector2(-90.0, -175.0), Vector2(-20.0, -175.0),
	Vector2(120.0, -100.0), Vector2(182.0, 0.0), Vector2(0.0, 91.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-182.0, 0.0), Vector2(0.0, -91.0), Vector2(182.0, 0.0), Vector2(0.0, 91.0)]

func _init(id: String = "camp_bucheron") -> void:
	type_id = id

func _state_textures() -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	out.assign(TEXTURES.get(type_id, []))
	return out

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

## Les ressources qu'il accepte (ResourceNode.Type).
func depot_types() -> Array[int]:
	return BuildingCatalog.depot_types(type_id)

func accepts(resource_type: int) -> bool:
	return built and not _ruined and depot_types().has(resource_type)
