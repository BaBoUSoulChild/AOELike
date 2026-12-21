extends RefCounted

class_name Techniques

## La recherche et le développement (#85) : le catalogue des techniques, lu
## dans resources/techniques.cfg (modifiable sans toucher au code), et ce que
## le village sait. Une seule recherche à la fois, pour tout le village : elle
## avance tant que des chercheurs travaillent dans une bibliothèque ouverte
## (scenes/entities/library.gd). Bibliothèque détruite : la recherche
## s'arrête sans rien perdre ; les techniques découvertes restent (décision
## du PO).
##
## L'état est partagé (variables de classe), comme Life.gauges : les
## personnages et les bâtiments lisent les effets sans passer par la partie.
## La partie le remet à zéro à son lancement (reset), et la sauvegarde le
## garde (to_dict, load_dict).

const PATH: String = "res://resources/techniques.cfg"

## États d'une technique, pour le panneau et les tests.
const KNOWN: String = "connue"
const RUNNING: String = "en_cours"
const OPEN: String = "disponible"
const LOCKED: String = "verrouillee"
const LATER: String = "a_venir"

static var _cfg: ConfigFile = null
## Les techniques découvertes, dans l'ordre de leur découverte.
static var known: Array[String] = []
## La recherche en cours (« » : aucune), son savoir réuni, et ce qu'elle a
## coûté (rendu si on l'abandonne).
static var current: String = ""
static var progress: float = 0.0
static var paid: Dictionary = {}

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Techniques illisibles (%s) : erreur %d" % [PATH, err])
	return _cfg

## Toutes les techniques, dans l'ordre du fichier.
static func ids() -> Array[String]:
	var out: Array[String] = []
	for s: String in cfg().get_sections():
		out.append(s)
	return out

static func has(id: String) -> bool:
	return cfg().has_section(id)

static func _value(id: String, key: String, default: Variant) -> Variant:
	return cfg().get_value(id, key, default) if has(id) else default

static func display_name(id: String) -> String:
	return str(_value(id, "nom", id))

static func is_feminine(id: String) -> bool:
	return bool(_value(id, "feminin", false))

static func summary(id: String) -> String:
	return str(_value(id, "resume", ""))

static func cost(id: String) -> Dictionary:
	var c: Variant = _value(id, "cout", {})
	return (c as Dictionary).duplicate() if c is Dictionary else {}

## Le savoir à réunir.
static func points(id: String) -> float:
	return maxf(1.0, float(_value(id, "savoir", 1000.0)))

static func prerequisites(id: String) -> Array[String]:
	var out: Array[String] = []
	for p: Variant in _value(id, "prerequis", []):
		out.append(str(p))
	return out

static func effects(id: String) -> Dictionary:
	var e: Variant = _value(id, "effets", {})
	return e if e is Dictionary else {}

## Le bâtiment qu'elle débloque (« » : aucun).
static func unlocks(id: String) -> String:
	return str(_value(id, "debloque", ""))

## Pas encore cherchable : ce qu'elle débloque n'existe pas encore (« #87 »).
static func later_ticket(id: String) -> String:
	return str(_value(id, "a_venir", ""))

static func is_later(id: String) -> bool:
	return later_ticket(id) != ""

static func is_known(id: String) -> bool:
	return known.has(id)

## La technique qui débloque ce bâtiment (« » : aucune, il est libre).
static func unlocking(building_id: String) -> String:
	for id: String in ids():
		if unlocks(id) == building_id:
			return id
	return ""

## Les prérequis qui manquent encore.
static func missing(id: String) -> Array[String]:
	var out: Array[String] = []
	for p: String in prerequisites(id):
		if not is_known(p):
			out.append(p)
	return out

## Où en est-elle : connue, en cours, disponible, verrouillée (il manque un
## prérequis) ou à venir.
static func state_of(id: String) -> String:
	if is_known(id):
		return KNOWN
	if current == id:
		return RUNNING
	if is_later(id):
		return LATER
	if not missing(id).is_empty():
		return LOCKED
	return OPEN

## Peut-on la lancer maintenant (le prix mis à part) ? Une seule à la fois.
static func can_start(id: String) -> bool:
	return has(id) and current == "" and state_of(id) == OPEN

## L'effet de toutes les techniques connues : le produit de leurs
## multiplicateurs (1 si aucune ne le touche).
static func factor(effect: String) -> float:
	var f: float = 1.0
	for id: String in known:
		f *= float(effects(id).get(effect, 1.0))
	return f

## Part du savoir réunie, de 0 à 1.
static func ratio() -> float:
	return clampf(progress / points(current), 0.0, 1.0) if current != "" else 0.0

## Une partie neuve : rien n'est connu.
static func reset() -> void:
	known.clear()
	current = ""
	progress = 0.0
	paid = {}

## Lance la recherche (le prix est payé par la partie).
static func start(id: String, price: Dictionary = {}) -> bool:
	if not can_start(id):
		return false
	current = id
	progress = 0.0
	paid = price.duplicate()
	return true

## Abandonne la recherche en cours : rend ce qu'elle a coûté (le savoir
## réuni est perdu).
static func abandon() -> Dictionary:
	var back: Dictionary = paid.duplicate()
	current = ""
	progress = 0.0
	paid = {}
	return back

## Ajoute du savoir à la recherche en cours. Rend la technique découverte,
## ou « » si elle n'est pas finie.
static func advance(amount: float) -> String:
	if current == "" or amount <= 0.0:
		return ""
	progress += amount
	if progress < points(current):
		return ""
	return discover(current)

## La technique est découverte (la fin d'une recherche, les tests).
static func discover(id: String) -> String:
	if not known.has(id):
		known.append(id)
	if current == id:
		current = ""
		progress = 0.0
		paid = {}
	return id

static func to_dict() -> Dictionary:
	return {"connues": known.duplicate(), "en_cours": current, "savoir": progress, "paye": paid.duplicate()}

static func load_dict(d: Dictionary) -> void:
	reset()
	for id: Variant in d.get("connues", []):
		if has(str(id)) and not known.has(str(id)):
			known.append(str(id))
	var c: String = str(d.get("en_cours", ""))
	if has(c) and not known.has(c):
		current = c
		progress = float(d.get("savoir", 0.0))
		var p: Variant = d.get("paye", {})
		paid = (p as Dictionary).duplicate() if p is Dictionary else {}
