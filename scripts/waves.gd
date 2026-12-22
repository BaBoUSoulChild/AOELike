extends RefCounted

class_name Waves

## Le calendrier des vagues d'attaque (#79), lu dans resources/vagues.cfg :
## quand chaque vague arrive, et qui la compose, selon la difficulté.

const PATH: String = "res://resources/vagues.cfg"
const DEFAULT: String = "facile"
## Les côtés d'où vient une vague : les quatre pointes de la carte, telles
## qu'on les voit à l'écran.
const SIDES: Array[String] = ["nord", "est", "sud", "ouest"]
const SIDE_NAMES: Dictionary = {"nord": "le nord", "est": "l'est", "sud": "le sud", "ouest": "l'ouest"}

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Vagues illisibles (%s) : erreur %d" % [PATH, err])
	return _cfg

## Les difficultés proposées, dans l'ordre.
static func difficulties() -> Array[String]:
	var out: Array[String] = []
	for d: Variant in cfg().get_value("general", "difficultes", [DEFAULT]):
		out.append(str(d))
	return out

static func name_of(difficulty: String) -> String:
	return str(cfg().get_value(difficulty, "nom", difficulty))

## Secondes entre l'annonce d'une vague et son arrivée.
static func warning() -> float:
	return float(cfg().get_value("general", "annonce", 60.0))

var difficulty: String = DEFAULT
var first: float = 600.0
var interval: float = 300.0
var compositions: Array[Dictionary] = []
## Les vagues qui viennent par la mer (#230), par leur rang (0 = la première).
var by_sea: Array[int] = []

static func make(id: String) -> Waves:
	var w := Waves.new()
	w.difficulty = id if cfg().has_section(id) else DEFAULT
	w.first = float(cfg().get_value(w.difficulty, "premiere", 600.0))
	w.interval = float(cfg().get_value(w.difficulty, "intervalle", 300.0))
	for c: Variant in cfg().get_value(w.difficulty, "vagues", []):
		var comp: Dictionary = {}
		for k: Variant in (c as Dictionary):
			comp[str(k)] = int((c as Dictionary)[k])
		w.compositions.append(comp)
	w.by_sea = sea_ranks(cfg().get_value(w.difficulty, "mer", []))
	return w

## Les rangs écrits dans un fichier de réglages (1 = la première), comptés
## depuis 0.
static func sea_ranks(list: Variant) -> Array[int]:
	var out: Array[int] = []
	if list is Array:
		for r: Variant in list:
			out.append(int(r) - 1)
	return out

## Le nombre de vagues à repousser pour gagner.
func count() -> int:
	return compositions.size()

## Secondes de jeu, depuis le début, avant l'arrivée de la vague i (0 = la première).
func time_of(i: int) -> float:
	return first + interval * float(i)

## Les classes d'une vague, dans l'ordre où on les écrit.
const CLASSES: Array[String] = ["pillard", "soldat", "archer", "chevalier"]

## Qui compose la vague i : {"pillard": 3, "chevalier": 1}.
func composition(i: int) -> Dictionary:
	return compositions[i] if i >= 0 and i < compositions.size() else {}

## Le nombre de pillards de la vague i.
func size_of(i: int) -> int:
	var n: int = 0
	for k: String in composition(i):
		n += int(composition(i)[k])
	return n

## La composition écrite : « 3 pillards et 1 chevalier ».
static func describe(comp: Dictionary) -> String:
	var parts: Array[String] = []
	for k: String in CLASSES:
		var n: int = int(comp.get(k, 0))
		if n > 0:
			var label: String = str(UnitStats.class_sheet(k).get("nom", k)).to_lower()
			parts.append("%d %s%s" % [n, label, "s" if n > 1 else ""])
	for k: String in comp:
		if not k in CLASSES and int(comp[k]) > 0:
			parts.append("%d %s" % [int(comp[k]), k])
	if parts.size() <= 1:
		return "".join(parts)
	return ", ".join(parts.slice(0, parts.size() - 1)) + " et " + parts[-1]
