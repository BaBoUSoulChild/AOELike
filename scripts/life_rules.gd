extends RefCounted

class_name LifeRules

## Les réglages de la vie des personnages (sprint 13), lus une seule fois dans
## resources/vie.cfg. Le jeu et l'outil d'équilibrage (#67) lisent le même
## fichier : une seule source pour tous les réglages.

const PATH: String = "res://resources/vie.cfg"

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Réglages de la vie illisibles (%s) : erreur %d" % [PATH, err])
	return _cfg

## Une valeur du fichier (section, clé), ou la valeur par défaut.
static func value(section: String, key: String, default: Variant = 0.0) -> Variant:
	return cfg().get_value(section, key, default)

static func num(section: String, key: String, default: float = 0.0) -> float:
	return float((_cfg if _cfg != null else cfg()).get_value(section, key, default))

## Les caractéristiques qu'une activité fait progresser (#64).
static func trained_by(activity: String) -> Array[String]:
	var out: Array[String] = []
	var v: Variant = value("experience", activity, [])
	if v is Array:
		for k: Variant in v:
			out.append(str(k))
	return out
