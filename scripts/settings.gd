extends RefCounted

class_name Settings

## Réglages du joueur, choisis à l'écran titre et gardés d'une partie à
## l'autre (fichier user://reglages.cfg, dans le navigateur pour la version
## web).

## Narration (#82) : complète, réduite (les premières fois et les grands
## événements) ou coupée. La chronique garde tout, quel que soit le choix.
enum Narration { FULL, REDUCED, OFF }
const NARRATION_LABELS: Array[String] = ["Complète", "Réduite", "Coupée"]

const PATH: String = "user://reglages.cfg"

static var narration: Narration = Narration.FULL
static var _loaded: bool = false

static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	narration = clampi(int(cfg.get_value("recits", "narration", Narration.FULL)), 0, Narration.OFF) as Narration

static func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("recits", "narration", int(narration))
	cfg.save(PATH)

static func set_narration(value: Narration) -> void:
	ensure_loaded()
	narration = value
	save()
