extends RefCounted

class_name UnitStats

## Fiche de caractéristiques d'un personnage (#62). Les valeurs de chaque
## classe sont dans resources/classes.cfg, modifiable sans toucher au code.
## À sa création, chaque individu tire les siennes entre -10 % et +10 %
## autour de celles de sa classe, ainsi que son courage et son potentiel,
## une fois pour toutes.

const PATH: String = "res://resources/classes.cfg"
## Les caractéristiques communes, dans l'ordre d'affichage.
const KEYS: Array[String] = ["pv", "attaque", "defense", "construction", "intelligence",
	"recolte", "endurance", "vitesse", "portee", "cadence", "vision"]
const LABELS: Dictionary = {
	"pv": "PV", "attaque": "Attaque", "defense": "Défense", "construction": "Construction",
	"intelligence": "Intelligence", "recolte": "Récolte", "endurance": "Endurance",
	"vitesse": "Vitesse", "portee": "Portée", "cadence": "Cadence", "vision": "Vision",
}
## Valeurs arrondies à l'unité (la récolte est une quantité entière) ; les
## autres au dixième, pour garder la variation des petites valeurs : une
## attaque de 3 peut valoir 2,8 ou 3,2.
const INTEGER_KEYS: Array[String] = ["pv", "recolte"]
## Variation individuelle autour des valeurs de la classe.
const VARIATION: float = 0.10
## Potentiel : entre 0 et 0,10 ; la plupart entre 0,03 et 0,05.
const POTENTIAL_MAX: float = 0.10
const POTENTIAL_MEAN: float = 0.04
const POTENTIAL_SPREAD: float = 0.012

static var _sheets: Dictionary = {}

var class_id: String = ""
var display_name: String = ""
## Humains : nom affiché pour une fille (#83) ; vide = le même.
var display_name_f: String = ""
## « humain » ou « animal ».
var family: String = ""
## Animaux : « craintif » (fuit) ou « agressif » (charge) ; vide sinon.
var temper: String = ""
## Valeurs de l'individu, par clé de KEYS.
var values: Dictionary = {}
## Courageux (riposte) ou peureux (fuit), tiré une seule fois (#39).
var brave: bool = true
## Vitesse de progression de l'intelligence, tirée une seule fois (#64).
var potential: float = 0.0
## Vigilant (#56) : arrêté, il attaque de lui-même un ennemi qu'il voit.
var vigilant: bool = false

## Toutes les fiches de classe, lues une fois dans le fichier de données.
static func sheets() -> Dictionary:
	if _sheets.is_empty():
		var cfg := ConfigFile.new()
		var err: Error = cfg.load(PATH)
		if err != OK:
			push_error("Fiches de classes illisibles (%s) : erreur %d" % [PATH, err])
			return _sheets
		for section: String in cfg.get_sections():
			var sheet: Dictionary = {}
			for key: String in cfg.get_section_keys(section):
				sheet[key] = cfg.get_value(section, key)
			_sheets[section] = sheet
	return _sheets

## Fiche d'une classe (vide si elle n'existe pas).
static func class_sheet(id: String) -> Dictionary:
	return sheets().get(id, {})

## Les tâches d'un humain qui ont un bouton dans sa fiche (#162).
## "recolter" : couper du bois, cueillir, miner, moissonner (session de test
## de la V1 : un ordre hors du métier demande confirmation).
const TASKS: Array[String] = ["construire", "entrainement", "recolter"]

## Tâches principales d'une classe (#162, clé `taches`) : mises en avant
## dans la fiche ; les autres passent sous « Autres tâches ». Sans la clé,
## toutes.
static func primary_tasks(id: String) -> Array[String]:
	var out: Array[String] = []
	var listed: Variant = class_sheet(id).get("taches", null)
	if not listed is Array:
		out.assign(TASKS)
		return out
	for t: Variant in listed:
		if TASKS.has(str(t)):
			out.append(str(t))
	return out

## Sait-il faire cette tâche ? Non si elle est dans ses « interdits »
## (classes.cfg) : l'intellectuel ne bâtit, ne se bat ni ne forge.
static func can_do(id: String, task: String) -> bool:
	return not (class_sheet(id).get("interdits", []) as Array).has(task)

## Le savoir par seconde de cette classe à la bibliothèque, pour cette
## intelligence. L'intellectuel cherche comme 100 villageois (classes.cfg, clé
## recherche_fois) ; les autres apportent leur intelligence.
static func knowledge(id: String, intelligence: float) -> float:
	var times: float = float(class_sheet(id).get("recherche_fois", 0.0))
	var usual: float = float(class_sheet(id).get("intelligence", 0.0))
	if times <= 0.0 or usual <= 0.0:
		return maxf(0.0, intelligence)
	return times * float(class_sheet("villageois").get("intelligence", 4.0)) * maxf(0.0, intelligence) / usual

## La chance qu'un personnage produit soit un intellectuel, dans un village
## de ce nombre d'habitants : elle grandit avec lui (demande du PO, 25/12).
static func scholar_chance(inhabitants: int) -> float:
	var sheet: Dictionary = class_sheet("villageois")
	var step: float = maxf(1.0, float(sheet.get("habitants_par_chance", 10)))
	return clampf(float(sheet.get("chance_intellectuel", 0.0)) * maxf(1.0, inhabitants / step), 0.0, 1.0)

## Les tâches principales d'une sélection : celles d'au moins une de ses
## classes (un artisan et un soldat ensemble : construire et s'entraîner).
static func primary_tasks_of(class_ids: Array) -> Array[String]:
	var out: Array[String] = []
	for id: Variant in class_ids:
		for t: String in primary_tasks(str(id)):
			if not out.has(t):
				out.append(t)
	return out

## Production (#53) : prix, durée en secondes et places de population d'une
## classe, produite dans son bâtiment.
static func production_cost(id: String) -> Dictionary:
	var c: Variant = class_sheet(id).get("cout_production", {})
	return (c as Dictionary).duplicate() if c is Dictionary else {}

static func production_time(id: String) -> float:
	return float(class_sheet(id).get("duree_production", 5.0))

static func production_places(id: String) -> int:
	return int(class_sheet(id).get("places", 1))

## Crée un individu de la classe : ses valeurs, son courage et son potentiel.
static func roll(id: String, rng: RandomNumberGenerator = null) -> UnitStats:
	var sheet: Dictionary = class_sheet(id)
	assert(not sheet.is_empty(), "classe inconnue : %s" % id)
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var s := UnitStats.new()
	s.class_id = id
	s.display_name = str(sheet.get("nom", id))
	s.display_name_f = str(sheet.get("nom_feminin", ""))
	s.family = str(sheet.get("famille", ""))
	s.temper = str(sheet.get("temperament", ""))
	# deux bateaux du même chantier se valent (#223) : pas d'écart
	var spread: float = float(sheet.get("variation", VARIATION))
	for key: String in KEYS:
		var base: float = float(sheet.get(key, 0.0))
		var step: float = 1.0 if key in INTEGER_KEYS else 0.1
		s.values[key] = snappedf(base * rng.randf_range(1.0 - spread, 1.0 + spread), step)
	s.brave = bool(sheet.get("toujours_courageux", false)) or rng.randf() < 0.5
	s.vigilant = bool(sheet.get("vigilant", false))
	s.potential = clampf(rng.randfn(POTENTIAL_MEAN, POTENTIAL_SPREAD), 0.0, POTENTIAL_MAX)
	return s

func get_stat(key: String) -> float:
	return values.get(key, 0.0)

## Dégâts d'un coup : attaque moins défense, au moins 1 (#39).
static func damage(attack: float, defense: float) -> float:
	return maxf(1.0, attack - defense)
