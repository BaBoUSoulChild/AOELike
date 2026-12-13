extends Node2D

class_name ResourceNode

enum Type { WOOD, GOLD }

signal depleted(node: ResourceNode)

## Groupe des ressources encore exploitables : les villageois y cherchent la
## plus proche du même type quand la leur est épuisée.
const GROUP: StringName = &"resources"

var resource_type: Type = Type.WOOD
var quantity: int = 50
var _is_depleted: bool = false

const SPRITE_SCALE: float = 0.72

const TEX_WOOD: Texture2D = preload("res://assets/shared/resources/tree.png")
const TEX_GOLD: Texture2D = preload("res://assets/shared/resources/gold_rock.png")
const TEX_WOOD_EMPTY: Texture2D = preload("res://assets/shared/resources/tree_stump.png")
const TEX_GOLD_EMPTY: Texture2D = preload("res://assets/shared/resources/gold_rock_empty.png")
const OFFSET_WOOD: Vector2 = Vector2(0.0, -28.0)
const OFFSET_GOLD: Vector2 = Vector2(0.0, -1.5)

var _sprite: Sprite2D = null

func _ready() -> void:
	add_to_group(GROUP)
	_build_visual()

func _build_visual() -> void:
	_sprite = Sprite2D.new()
	if resource_type == Type.WOOD:
		_sprite.texture = TEX_WOOD
		_sprite.offset = OFFSET_WOOD
	else:
		_sprite.texture = TEX_GOLD
		_sprite.offset = OFFSET_GOLD
	_sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	add_child(_sprite)

func collect(amount: int) -> int:
	if _is_depleted:
		return 0
	var taken: int = mini(amount, quantity)
	quantity -= taken
	if quantity <= 0:
		_is_depleted = true
		remove_from_group(GROUP)
		# souche / mine vide à la place du grisage ; mêmes dimensions et ancrage
		_sprite.texture = TEX_WOOD_EMPTY if resource_type == Type.WOOD else TEX_GOLD_EMPTY
		emit_signal("depleted", self)
	return taken

func is_depleted() -> bool:
	return _is_depleted

func contains_point(world_pos: Vector2) -> bool:
	if _is_depleted:
		return false
	var local: Vector2 = world_pos - global_position
	return (absf(local.x) / 64.0 + absf(local.y) / 32.0) <= 1.0
