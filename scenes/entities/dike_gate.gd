extends Dike

class_name DikeGate

## La porte de digue (demande du PO, 22/12) : un tronçon de digue percé d'une
## porte de bois. Les habitants du village passent ; elle reste fermée aux
## animaux et aux ennemis (PathGrid.add_gate), et arrête l'eau comme une
## digue. Elle se pose sur un emplacement libre ou à la place d'un tronçon.
## Elle s'ouvre quand un habitant approche (dessin seulement). En chantier,
## c'est un mur ; en ruine, un passage pour tous.
## Fiche : [porte_digue] dans resources/batiments.cfg.

## Planche de 2 × 4 cases tirée par tools/pixel-art/make_dike.py : colonnes,
## la ligne de la digue (selon x, selon y) ; rangées, fermée, ouverte,
## fermée abîmée, ouverte abîmée.
const GATE_SHEET: Texture2D = preload("res://assets/shared/buildings/dike_gate.png")
## Elle s'ouvre pour un habitant à moins de 3,6 m, regardé cinq fois par seconde.
const OPEN_TILES: float = 1.2
const LOOK_INTERVAL: float = 0.2

var is_open: bool = false
var _look_left: float = 0.0

func _init() -> void:
	type_id = "porte_digue"

func is_walkable() -> bool:
	return built or _ruined

## Vrai si la digue suit l'axe y des tuiles (des voisines en y, aucune en x).
func along_y() -> bool:
	return (links & 3) == 0 and (links & 12) != 0

func _state_textures() -> Array[Texture2D]:
	if _textures.is_empty():
		var col: int = 1 if along_y() else 0
		var row: int = 1 if is_open else 0
		var whole: Texture2D = _cell(GATE_SHEET, col, row)
		var damaged: Texture2D = _cell(GATE_SHEET, col, row + 2)
		_textures = [whole, damaged, damaged, _cell(SHEETS[2], links % 4, links >> 2)]
	return _textures

func _process(delta: float) -> void:
	super._process(delta)
	if not built or _ruined:
		return
	_look_left -= delta
	if _look_left > 0.0:
		return
	_look_left = LOOK_INTERVAL
	set_open(_someone_near())

func set_open(on: bool) -> void:
	if on == is_open:
		return
	is_open = on
	_textures.clear()
	_refresh_look()

func _someone_near() -> bool:
	if Unit.crowd == null:
		return false
	for node: Variant in Unit.crowd.near(position, OPEN_TILES):
		var u := node as Unit if is_instance_valid(node) else null
		if u != null and u.faction == Unit.Faction.PLAYER and u.visible and not u.is_dead() \
				and IsoUtils.screen_to_tile(u.position - position).length() <= OPEN_TILES:
			return true
	return false
