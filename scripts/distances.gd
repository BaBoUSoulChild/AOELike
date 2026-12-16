extends RefCounted

class_name Distances

## Les distances du jeu, en mètres (#129), lues dans resources/distances.cfg.
## Le jeu les convertit en tuiles (Echelle) là où il compte en tuiles.

const PATH: String = "res://resources/distances.cfg"

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Distances illisibles (%s) : erreur %d" % [PATH, err])
	return _cfg

## Une distance, en mètres.
static func metres(section: String, key: String, fallback: float = 0.0) -> float:
	return float(cfg().get_value(section, key, fallback))

## La même, en tuiles.
static func tiles(section: String, key: String, fallback: float = 0.0) -> float:
	return Echelle.tiles(metres(section, key, fallback))

## La même, en tuiles entières (positions de départ).
static func whole_tiles(section: String, key: String, fallback: float = 0.0) -> int:
	return roundi(tiles(section, key, fallback))
