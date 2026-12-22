extends RefCounted

class_name GameModes

## Les modes de jeu (#79, #145, #80, Cataclysme), lus dans resources/modes.cfg : leur nom,
## la phrase qui les explique, et l'objectif du Village paisible.

const PATH: String = "res://resources/modes.cfg"
const SURVIVAL: String = "survie"
const PEACEFUL: String = "paisible"
## Le camp ennemi à détruire (#80).
const CONQUEST: String = "conquete"
## Le bac à sable des cataclysmes (demande du PO du 20/12) : ni ennemis ni
## objectif ; on déclenche soi-même un cataclysme à la fois, pour le voir.
const CATACLYSM: String = "cataclysme"
## La démonstration (demande du PO du 22/12) : une ville déjà bâtie et des missions.
const STORY: String = "histoire"
## Les parties de l'objectif du Village paisible, dans l'ordre d'affichage :
## clé du fichier, bâtiment compté (vide : la population), nom au singulier
## et au pluriel.
const PARTS: Array[Array] = [
	["habitants", "", "habitant", "habitants"],
	["maisons", "maison", "maison", "maisons"],
	["fermes", "ferme", "ferme", "fermes"],
]

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Modes illisibles (%s) : erreur %d" % [PATH, err])
	return _cfg

static func ids() -> Array[String]:
	return [STORY, SURVIVAL, CONQUEST, PEACEFUL, CATACLYSM]

static func name_of(id: String) -> String:
	return str(cfg().get_value(id, "nom", id))

static func phrase_of(id: String) -> String:
	return str(cfg().get_value(id, "phrase", ""))

## Le nombre à atteindre pour une partie de l'objectif paisible.
static func target(key: String) -> int:
	return int(cfg().get_value(PEACEFUL, key, 0))

## Une partie de l'objectif écrite : « 3 maisons », « 1 ferme ».
static func part_text(part: Array, n: int) -> String:
	return "%d %s" % [n, part[2] if n <= 1 else part[3]]

## L'objectif en entier : « 20 habitants, 3 maisons et 1 ferme ».
static func goal_text() -> String:
	var parts: Array[String] = []
	for p: Array in PARTS:
		parts.append(part_text(p, target(p[0])))
	return ", ".join(parts.slice(0, parts.size() - 1)) + " et " + parts[-1]
