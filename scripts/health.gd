extends Node

class_name Health

## Points de vie (#38), pour les personnages comme pour les bâtiments :
## maximum et actuels, coups reçus, mort.

signal hurt(amount: float, source: Node)
signal died(source: Node)

var max_hp: float = 1.0
var hp: float = 1.0
var dead: bool = false
## Les coups ne descendent jamais en dessous (le héros du mode Histoire).
var floor_hp: float = 0.0

func setup(maximum: float) -> void:
	max_hp = maxf(1.0, maximum)
	hp = max_hp
	dead = false

## Retire des points de vie ; renvoie ce qui a vraiment été retiré. Un mort
## ne reçoit plus de coups.
func take_damage(amount: float, source: Node = null) -> float:
	if dead or amount <= 0.0:
		return 0.0
	var dealt: float = minf(amount, hp - floor_hp)
	if dealt <= 0.0:
		return 0.0
	hp -= dealt
	hurt.emit(dealt, source)
	if hp <= 0.0:
		hp = 0.0
		dead = true
		died.emit(source)
	return dealt

## Mort sans coup (vieillesse, #64) : ni douleur, ni recul.
func kill(source: Node = null) -> void:
	if dead:
		return
	hp = 0.0
	dead = true
	died.emit(source)

func heal(amount: float) -> void:
	if not dead:
		hp = minf(max_hp, hp + maxf(0.0, amount))

func ratio() -> float:
	return hp / max_hp

func is_wounded() -> bool:
	return not dead and hp < max_hp
