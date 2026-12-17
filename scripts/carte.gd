extends RefCounted

class_name Carte

## Les réglages de la grande carte (#132), lus une seule fois dans
## resources/carte.cfg : sa taille, ses forêts, ses collines, ses gisements,
## le départ équitable et la faune du départ.

const PATH: String = "res://resources/carte.cfg"

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Carte illisible (%s) : erreur %d" % [PATH, err])
	return _cfg

static func num(section: String, key: String, fallback: float) -> float:
	return float(cfg().get_value(section, key, fallback))

static func whole(section: String, key: String, fallback: int) -> int:
	return int(cfg().get_value(section, key, fallback))

## Les réserves du départ (#148), par ressource : bois, nourriture, or, pierre.
static func starting_stock(resource: String) -> int:
	var fallback: int = 200 if resource in ["bois", "nourriture"] else 0
	return whole("reserves", resource, fallback)

## La taille réglée, en tuiles.
static func size() -> Vector2i:
	return Vector2i(whole("carte", "largeur", 192), whole("carte", "hauteur", 192))
