extends RefCounted

class_name Recits

## Les textes du jeu, rangés hors du code dans resources/recits.cfg (#82) :
## le PO peut les relire et les corriger sans toucher au code, et ils
## pourront être traduits. Le mode d'emploi est en tête du fichier.

const PATH: String = "res://resources/recits.cfg"

static var _file: ConfigFile = null

static func _cfg() -> ConfigFile:
	if _file == null:
		_file = ConfigFile.new()
		var err: Error = _file.load(PATH)
		if err != OK:
			push_error("Recits : %s illisible (%s)" % [PATH, error_string(err)])
	return _file

static func has_section(section: String) -> bool:
	return _cfg().has_section(section)

static func has_key(section: String, key: String) -> bool:
	return _cfg().has_section_key(section, key)

static func value(section: String, key: String, default: Variant = null) -> Variant:
	return _cfg().get_value(section, key, default)

## Un texte. Une liste donne une phrase tirée au hasard ; une clé absente,
## une chaîne vide.
static func pick(section: String, key: String, rng: RandomNumberGenerator) -> String:
	var v: Variant = value(section, key, "")
	if v is Array:
		var a: Array = v
		return "" if a.is_empty() else str(a[rng.randi_range(0, a.size() - 1)])
	return str(v)

## Toutes les phrases d'une clé (une seule ou une liste).
static func all(section: String, key: String) -> Array[String]:
	var out: Array[String] = []
	var v: Variant = value(section, key, "")
	if v is Array:
		for s: Variant in v:
			out.append(str(s))
	elif str(v) != "":
		out.append(str(v))
	return out

## Sections dont le nom commence par ce préfixe (ex. "narrateur.").
static func sections(prefix: String) -> Array[String]:
	var out: Array[String] = []
	for s: String in _cfg().get_sections():
		if s.begins_with(prefix):
			out.append(s)
	return out
