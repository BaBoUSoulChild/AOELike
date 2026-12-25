extends Building

class_name Camp

## Les camps de récolte (#135) : le camp de bûcheron (dépôt de bois) et le
## camp de mineur (dépôt d'or et de pierre). Les récolteurs déposent au
## dépôt le plus proche qui accepte leur charge (Building.nearest_depot).
## Prix, PV, chantier, emprise et ressources acceptées : resources/batiments.cfg.

## Dessins au nouveau style, tirés par tools/pixel-art/make_camps_v2.py, à
## la bonne taille (emprise de 3 tuiles, échelle 1) : toile 420 × 340,
## centre de l'emprise en (210, 230).
const TEXTURES: Dictionary = {
	"camp_bucheron": [
		preload("res://assets/civilizations/bretons/buildings/lumber_camp/lumber_camp.png"),
		preload("res://assets/civilizations/bretons/buildings/lumber_camp/lumber_camp_damaged.png"),
		preload("res://assets/civilizations/bretons/buildings/lumber_camp/lumber_camp_burning.png"),
		preload("res://assets/civilizations/bretons/buildings/lumber_camp/lumber_camp_ruin.png"),
	],
	"camp_mineur": [
		preload("res://assets/civilizations/bretons/buildings/mining_camp/mining_camp.png"),
		preload("res://assets/civilizations/bretons/buildings/mining_camp/mining_camp_damaged.png"),
		preload("res://assets/civilizations/bretons/buildings/mining_camp/mining_camp_burning.png"),
		preload("res://assets/civilizations/bretons/buildings/mining_camp/mining_camp_ruin.png"),
	],
}
## Au-delà de ce trajet (en mètres) entre la ressource et le dépôt, sans
## camp pour cette ressource, le narrateur conseille d'en bâtir un (validé par le PO, 16/12).
const HINT_METRES: float = 45.0
const CANVAS: Vector2 = Vector2(420, 340)
const ANCHOR: Vector2 = Vector2(210, 230)
## En feu : les trous du toit de l'appentis (pixels du dessin), tirés par
## make_camps_v2.py.
const FIRE_SPOTS: Array[Vector2] = [Vector2(189.0, 113.0), Vector2(265.0, 117.0)]
## Zone de clic du dessin (toit compris), en coordonnées locales : enveloppe
## des pixels opaques des deux camps, tirée par make_camps_v2.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-132.0, -29.0), Vector2(-131.0, -33.0), Vector2(-124.0, -37.0), Vector2(-124.0, -45.0),
	Vector2(-121.0, -48.0), Vector2(-79.0, -68.0), Vector2(-79.0, -113.0), Vector2(2.0, -181.0), Vector2(116.0, -124.0),
	Vector2(116.0, -38.0), Vector2(193.0, 0.0), Vector2(193.0, 1.0), Vector2(1.0, 97.0), Vector2(-192.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-132.0, -29.0), Vector2(-128.0, -36.0), Vector2(-80.0, -60.0), Vector2(-72.0, -59.0),
	Vector2(-66.0, -62.0), Vector2(-65.0, -85.0), Vector2(-60.0, -87.0), Vector2(-53.0, -85.0), Vector2(-52.0, -69.0),
	Vector2(-4.0, -93.0), Vector2(-3.0, -99.0), Vector2(2.0, -102.0), Vector2(9.0, -99.0), Vector2(9.0, -91.0),
	Vector2(89.0, -51.0), Vector2(90.0, -62.0), Vector2(96.0, -65.0), Vector2(103.0, -62.0), Vector2(103.0, -44.0),
	Vector2(193.0, 0.0), Vector2(193.0, 1.0), Vector2(1.0, 97.0), Vector2(-192.0, 1.0)]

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
	return 196.0

## Les ressources qu'il accepte (ResourceNode.Type).
func depot_types() -> Array[int]:
	return BuildingCatalog.depot_types(type_id)

func accepts(resource_type: int) -> bool:
	return built and not _ruined and depot_types().has(resource_type)
