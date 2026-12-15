extends RefCounted

class_name BuildingCatalog

## Catalogue des bâtiments à construire (#53), lu dans resources/batiments.cfg
## (modifiable sans toucher au code). Coûts, points de vie, travail du
## chantier, emprise. Les prix s'écrivent comme un dictionnaire
## {"bois": 30, "or": 50} ; Costs les met en mots.

const PATH: String = "res://resources/batiments.cfg"
## Qualité des fondations (#53, #55) : la maîtrise d'un bâtisseur vaut 5 %
## par point de construction et d'intelligence (#62). Villageois : (1 + 4) ×
## 5 % = 25 % ; artisan : (10 + 6) × 5 % = 80 %.
const MASTERY_PER_POINT: float = 0.05

static var _sheets: Dictionary = {}

static func sheets() -> Dictionary:
	if _sheets.is_empty():
		var cfg := ConfigFile.new()
		var err: Error = cfg.load(PATH)
		if err != OK:
			push_error("Fiches de bâtiments illisibles (%s) : erreur %d" % [PATH, err])
			return _sheets
		for section: String in cfg.get_sections():
			var sheet: Dictionary = {}
			for key: String in cfg.get_section_keys(section):
				sheet[key] = cfg.get_value(section, key)
			_sheets[section] = sheet
	return _sheets

static func sheet(id: String) -> Dictionary:
	return sheets().get(id, {})

## Les bâtiments du menu de construction, dans l'ordre du fichier.
static func buildable() -> Array[String]:
	var out: Array[String] = []
	for id: String in sheets().keys():
		out.append(id)
	return out

static func display_name(id: String) -> String:
	return str(sheet(id).get("nom", id))

static func is_feminine(id: String) -> bool:
	return bool(sheet(id).get("feminin", false))

## Prix du chantier, retiré à la pose.
static func cost(id: String) -> Dictionary:
	var c: Variant = sheet(id).get("cout", {})
	return (c as Dictionary).duplicate() if c is Dictionary else {}

static func max_hp(id: String) -> float:
	return float(sheet(id).get("pv", 100))

## Travail du chantier : un bâtisseur en fournit autant par seconde que sa
## force de construction.
static func work(id: String) -> float:
	return float(sheet(id).get("travail", 60))

## Côté de l'emprise, en tuiles.
static func footprint_tiles(id: String) -> int:
	return int(sheet(id).get("emprise", 1))

## Places de population données une fois terminé (#90).
static func places(id: String) -> int:
	return int(sheet(id).get("places", 0))

## Un nouveau bâtiment de ce type : la maison a son dessin (#90), les
## autres sont des blocs de couleur en attendant le leur.
static func instantiate(id: String) -> Building:
	match id:
		"maison":
			return House.new()
	return Building.new()

static func color(id: String) -> Color:
	return Color.from_string(str(sheet(id).get("couleur", "9a8a70")), Color(0.6, 0.55, 0.45))

## Maîtrise d'un bâtisseur, de 0 à 1, selon sa fiche (#62).
static func mastery(stats: UnitStats) -> float:
	if stats == null:
		return 0.0
	return clampf((stats.get_stat("construction") + stats.get_stat("intelligence")) * MASTERY_PER_POINT, 0.0, 1.0)
