extends RefCounted

class_name TreeSizes

## Les tailles d'arbres (#126) : jeune arbre, arbre adulte, grand chêne. Leurs
## hauteurs, leur bois et leur part de la carte sont dans resources/arbres.cfg.

const PATH: String = "res://resources/arbres.cfg"
## Taille par défaut : celle des arbres posés sans tirage (tests, meutes).
const DEFAULT: String = "jeune"
## Hauteur dessinée de l'arbre dans tree.png, en pixels du dessin (du pied
## au sommet du feuillage).
const DRAWN_HEIGHT: float = 97.0

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Tailles d'arbres illisibles (%s) : erreur %d" % [PATH, err])
	return _cfg

## Les tailles, de la plus petite à la plus grande.
static func ids() -> Array[String]:
	var out: Array[String] = []
	for id: Variant in cfg().get_value("tailles", "ordre", [DEFAULT]):
		out.append(str(id))
	return out

static func display_name(id: String) -> String:
	return str(cfg().get_value(id, "nom", "Arbre"))

## Hauteur de l'arbre, en mètres.
static func height(id: String) -> float:
	return float(cfg().get_value(id, "hauteur", 7.0))

## Le bois qu'il donne.
static func wood(id: String) -> int:
	return int(cfg().get_value(id, "bois", 50))

static func share(id: String) -> float:
	return float(cfg().get_value(id, "part", 0.0))

## Échelle du dessin pour que l'arbre ait sa hauteur réelle à l'écran.
static func sprite_scale(id: String) -> float:
	return Echelle.height_px(height(id)) / DRAWN_HEIGHT

## Une taille tirée au hasard selon les parts.
static func pick(rng: RandomNumberGenerator) -> String:
	var total: float = 0.0
	for id: String in ids():
		total += share(id)
	var roll: float = rng.randf() * total
	for id: String in ids():
		roll -= share(id)
		if roll < 0.0:
			return id
	return ids()[-1]
