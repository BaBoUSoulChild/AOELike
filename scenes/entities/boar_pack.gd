extends Node2D

class_name BoarPack

## Une meute de sangliers (#42) : de 2 à 4 sangliers qui vivent autour d'un
## arbre, leur coin. Ils restent autour de lui, même s'il est abattu.

const MIN_SIZE: int = 2
const MAX_SIZE: int = 4

## L'arbre de la meute.
var den: ResourceNode = null
var members: Array[Boar] = []

## Pose la meute autour de son arbre : count sangliers, ajoutés à container.
func setup(den_tree: ResourceNode, count: int, container: Node, rng: RandomNumberGenerator) -> void:
	den = den_tree
	position = den_tree.position
	for i in count:
		var boar := Boar.new()
		boar.position = Boar.random_spot(position, rng)
		boar.pack = self
		container.add_child(boar)
		boar.home = position
		members.append(boar)

## Les sangliers encore en vie.
func alive() -> Array[Boar]:
	var out: Array[Boar] = []
	for b: Boar in members:
		if is_instance_valid(b) and not b.is_dead():
			out.append(b)
	return out
