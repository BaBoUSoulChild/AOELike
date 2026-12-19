extends RefCounted

class_name Factions

## Les camps (#56, #93), lus dans resources/factions.cfg : nom, couleur de
## camp et réglages du combat qui ne dépendent d'aucun camp.

const PATH: String = "res://resources/factions.cfg"
## Section du fichier pour chaque camp, dans l'ordre de Unit.Faction.
const SECTIONS: Array[String] = ["joueur", "sauvage", "ennemi"]

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Camps illisibles (%s) : erreur %d" % [PATH, err])
	return _cfg

static func _section(faction: int) -> String:
	return SECTIONS[faction] if faction >= 0 and faction < SECTIONS.size() else ""

## Le nom du camp, dans les textes.
static func name_of(faction: int) -> String:
	return str(cfg().get_value(_section(faction), "nom", ""))

## L'adjectif de ses bâtiments (#80) : « ennemi », « ennemie » au féminin ;
## vide pour le joueur.
static func adjective(faction: int, feminine: bool = false) -> String:
	var word: String = str(cfg().get_value(_section(faction), "adjectif", ""))
	return word + "e" if word != "" and feminine else word

## Vrai si ce camp a une couleur : ses personnages sont recolorés.
static func has_color(faction: int) -> bool:
	return str(cfg().get_value(_section(faction), "couleur", "")) != ""

## La couleur de camp ; blanc sans couleur.
static func color_of(faction: int) -> Color:
	var code: String = str(cfg().get_value(_section(faction), "couleur", ""))
	return Color.html(code) if code != "" and Color.html_is_valid(code) else Color.WHITE

## Part des dégâts qu'un personnage fait à un bâtiment.
static func building_damage() -> float:
	return float(cfg().get_value("combat", "degats_batiments", 0.25))

## Secondes entre deux coups d'œil d'un personnage vigilant.
static func vigilance_period() -> float:
	return float(cfg().get_value("combat", "vigilance", 0.5))
