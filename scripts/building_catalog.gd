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
## Matériaux (#70) : chaque bâtiment se construit en bois ou en pierre.
const MATERIALS: Array[String] = ["bois", "pierre"]
## Version pierre (#70, à valider par le PO) : un prix total 25 % plus élevé,
## environ 1/3 de bois et 2/3 de pierre (l'or ne change pas), des PV ×1,5,
## un chantier ×1,5 plus long.
const STONE_COST_FACTOR: float = 1.25
const STONE_HP_FACTOR: float = 1.5
const STONE_WORK_FACTOR: float = 1.5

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

## Les bâtiments du menu de construction, dans l'ordre du fichier (sans
## ceux marqués « constructible = false », comme la hutte de la sorcière).
static func buildable() -> Array[String]:
	var out: Array[String] = []
	for id: String in sheets().keys():
		if bool(sheet(id).get("constructible", true)):
			out.append(id)
	return out

## La technique qu'il faut avoir découverte pour le bâtir (#85), ou « ».
static func required_technique(id: String) -> String:
	return str(sheet(id).get("technique", ""))

## Peut-on le bâtir maintenant : sa technique est-elle découverte ?
static func is_unlocked(id: String) -> bool:
	var t: String = required_technique(id)
	return t == "" or Techniques.is_known(t)

## Vrai pour un mur, qui se pose en ligne, un tronçon par tuile (#76, #193).
static func is_in_line(id: String) -> bool:
	return bool(sheet(id).get("en_ligne", false))

static func display_name(id: String) -> String:
	return str(sheet(id).get("nom", id))

static func is_feminine(id: String) -> bool:
	return bool(sheet(id).get("feminin", false))

## Les matériaux possibles pour ce bâtiment (clé « materiaux », sinon les deux).
static func materials(id: String) -> Array[String]:
	var out: Array[String] = []
	for m: Variant in sheet(id).get("materiaux", MATERIALS):
		out.append(str(m))
	return out

## Prix du chantier, retiré à la pose. En pierre : la clé « cout_pierre » de
## la fiche, sinon la règle de stone_cost().
static func cost(id: String, material: String = "bois") -> Dictionary:
	var c: Variant = sheet(id).get("cout", {})
	var wood: Dictionary = (c as Dictionary).duplicate() if c is Dictionary else {}
	if material != "pierre":
		return wood
	var s: Variant = sheet(id).get("cout_pierre", null)
	return (s as Dictionary).duplicate() if s is Dictionary else stone_cost(wood)

## La règle de la version pierre (#70) : le bois du prix devient un total
## 25 % plus élevé, dont un tiers en bois et le reste en pierre, arrondis à 5
## (au plus proche, la moitié vers le haut). Le reste du prix ne change pas.
## Caserne : 225 bois et 50 or → 95 bois, 185 pierre et 50 or.
static func stone_cost(wood_cost: Dictionary) -> Dictionary:
	var out: Dictionary = wood_cost.duplicate()
	var wood: float = float(wood_cost.get("bois", 0))
	if wood <= 0.0:
		return out
	var total: float = wood * STONE_COST_FACTOR
	var w: int = _round5(total / 3.0)
	out["bois"] = w
	out["pierre"] = _round5(total - w)
	return out

static func _round5(x: float) -> int:
	return int(floor(x / 5.0 + 0.5)) * 5

static func max_hp(id: String, material: String = "bois") -> float:
	var hp: float = float(sheet(id).get("pv", 100))
	return hp * STONE_HP_FACTOR if material == "pierre" and not stone_only(id) else hp

## Vrai pour un bâtiment qui ne se bâtit qu'en pierre (la digue, #76) : ses
## valeurs sont déjà celles de la pierre.
static func stone_only(id: String) -> bool:
	return materials(id) == ["pierre"]

## Travail du chantier : un bâtisseur en fournit autant par seconde que sa
## force de construction. En pierre, ×1,5.
static func work(id: String, material: String = "bois") -> float:
	var w: float = float(sheet(id).get("travail", 60))
	return w * STONE_WORK_FACTOR if material == "pierre" and not stone_only(id) else w

## « Maison en pierre » : le nom et son matériau.
static func display_name_with(id: String, material: String) -> String:
	return "%s en %s" % [display_name(id), material]

## Côté de l'emprise, en tuiles.
static func footprint_tiles(id: String) -> int:
	return int(sheet(id).get("emprise", 1))

## Places de population données une fois terminé (#90).
static func places(id: String) -> int:
	return int(sheet(id).get("places", 0))

## Les classes qu'il produit (#46, #47), dans l'ordre de la fiche.
static func products(id: String) -> Array[String]:
	var out: Array[String] = []
	for c: Variant in sheet(id).get("produit", []):
		out.append(str(c))
	return out

## Les ressources qu'un camp accepte en dépôt (#135), en ResourceNode.Type.
const DEPOT_NAMES: Dictionary = {"bois": 0, "or": 1, "nourriture": 2, "pierre": 3, "metal": 4}
## Leurs noms dans les textes du jeu.
const DEPOT_LABELS: Dictionary = {"metal": "métal céleste"}

static func depot_types(id: String) -> Array[int]:
	var out: Array[int] = []
	for name: Variant in sheet(id).get("depot", []):
		if DEPOT_NAMES.has(str(name)):
			out.append(int(DEPOT_NAMES[str(name)]))
	return out

## « bois », « or, pierre et métal céleste » : ce qu'il accepte, en mots.
static func depot_text(id: String) -> String:
	var names: Array[String] = []
	for name: Variant in sheet(id).get("depot", []):
		names.append(str(DEPOT_LABELS.get(str(name), str(name))))
	if names.size() <= 1:
		return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + " et " + names[names.size() - 1]

## Le bâtiment qui produit cette classe (« caserne » pour « soldat »), ou ""
## (la Maison commune produit les villageois et les artisans).
static func producer_of(class_id: String) -> String:
	for id: String in buildable():
		if products(id).has(class_id):
			return id
	return ""

## Un nouveau bâtiment de ce type : la maison (#90), la caserne (#46) et
## l'écurie (#47) ont
## leur dessin, les autres sont des blocs de couleur en attendant le leur.
static func instantiate(id: String, _material: String = "bois") -> Building:
	match id:
		"maison":
			return House.new()
		"caserne":
			return Barracks.new()
		"ecurie":
			return Stable.new()
		"ferme":
			return Farm.new()
		"camp_bucheron", "camp_mineur":
			return Camp.new(id)
		"hopital":
			return Hospital.new()
		"bibliotheque":
			return Library.new()
		"forge":
			return Forge.new()
		"observatoire":
			return Observatory.new()
		"marche":
			return Market.new()
		"abri":
			return Shelter.new()
		"port_peche", "chantier_naval":
			return Port.new(id)
		"hutte_sorciere":
			return WitchHut.new()
		"tente_heron":
			return HeronTent.new()
		"palissade":
			return Palisade.new()
		"porte_palissade":
			return PalisadeGate.new()
		"digue":
			return Dike.new()
		"porte_digue":
			return DikeGate.new()
	return Building.new()

static func color(id: String) -> Color:
	return Color.from_string(str(sheet(id).get("couleur", "9a8a70")), Color(0.6, 0.55, 0.45))

## Maîtrise d'un bâtisseur, de 0 à 1, selon sa fiche (#62).
static func mastery(stats: UnitStats) -> float:
	if stats == null:
		return 0.0
	return clampf((stats.get_stat("construction") + stats.get_stat("intelligence")) * MASTERY_PER_POINT, 0.0, 1.0)
