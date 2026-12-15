class_name DamageStates
extends RefCounted

## États de dégâts d'un bâtiment (#45), selon ses points de vie. Le Town
## Center les montre ; la caserne et l'écurie (#53) feront de même.
enum State { INTACT, DAMAGED, BURNING, RUIN }

## Seuils, en part des points de vie maximum (validés par le PO, à régler en
## test) : endommagé à 66 % ou moins, en feu sous 33 %, ruine à 0.
const DAMAGED_AT: float = 0.66
const BURNING_BELOW: float = 0.33

## Noms des états, pour les textes et les tests.
const LABELS: Array[String] = ["intact", "endommagé", "en feu", "ruine"]

static func state_for(health: Health) -> State:
	if health.dead:
		return State.RUIN
	var r: float = health.ratio()
	if r < BURNING_BELOW:
		return State.BURNING
	if r <= DAMAGED_AT:
		return State.DAMAGED
	return State.INTACT

static func label(state: State) -> String:
	return LABELS[state]
