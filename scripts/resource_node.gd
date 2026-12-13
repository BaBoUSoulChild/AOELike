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

## Zones de clic du sprite : enveloppe convexe des pixels opaques, en
## coordonnées locales du nœud (échelle et décalage déjà appliqués).
## Générées par tools/hit_shapes.py ; à régénérer si le PNG, SPRITE_SCALE
## ou les décalages changent (le test des zones de clic le vérifie).
const HIT_WOOD: Array[Vector2] = [Vector2(-28.1, -31.0), Vector2(-21.6, -46.1), Vector2(-6.5, -58.3), Vector2(5.0, -59.0), Vector2(15.8, -51.8), Vector2(21.6, -45.4), Vector2(28.8, -28.8), Vector2(28.1, -25.2), Vector2(12.2, 3.6), Vector2(9.4, 5.0), Vector2(-8.6, 5.0), Vector2(-11.5, 3.6), Vector2(-28.8, -23.0)]
const HIT_GOLD: Array[Vector2] = [Vector2(-28.1, 9.7), Vector2(-22.3, 2.5), Vector2(-6.5, -9.7), Vector2(-2.2, -9.7), Vector2(13.0, -2.5), Vector2(20.2, 4.7), Vector2(22.3, 11.2), Vector2(18.7, 22.0), Vector2(13.0, 28.4), Vector2(0.0, 30.6), Vector2(-17.3, 25.6), Vector2(-29.5, 18.4), Vector2(-30.2, 16.9)]

var _sprite: Sprite2D = null

## Places de récolte : les récolteurs se répartissent tout autour, sur une
## ellipse assez large pour que deux places voisines soient à plus d'un corps
## l'une de l'autre (voir Villager.PERSONAL_SPACE).
const SLOT_COUNT: int = 8
const SLOT_RADIUS: Vector2 = Vector2(56.0, 28.0)
var _slot_owners: Array = []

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

## Rectangle du dessin en coordonnées locales, avant que le nœud existe :
## sert à placer les ressources en début de partie.
static func sprite_rect(type: Type) -> Rect2:
	var tex: Texture2D = TEX_WOOD if type == Type.WOOD else TEX_GOLD
	var offset: Vector2 = OFFSET_WOOD if type == Type.WOOD else OFFSET_GOLD
	var size: Vector2 = tex.get_size()
	return Rect2((offset - size / 2.0) * SPRITE_SCALE, size * SPRITE_SCALE)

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

## Place de récolte (décalage depuis le pied de la ressource) de ce villageois :
## celle qu'il a déjà, sinon la place libre la plus proche de lui. Une place
## est libre si son occupant vise une autre ressource. Toutes prises : la plus
## proche, partagée (l'écartement doux les sépare).
func claim_slot(who: Node2D) -> Vector2:
	if _slot_owners.size() != SLOT_COUNT:
		_slot_owners.resize(SLOT_COUNT)
	var mine: int = _slot_owners.find(who)
	if mine >= 0:
		return slot_offset(mine)
	var best: int = -1
	var best_free: bool = false
	var best_d: float = INF
	for i in SLOT_COUNT:
		var owner: Object = _slot_owners[i]
		var free: bool = owner == null or not is_instance_valid(owner) or owner.get("_target_resource") != self
		var d: float = who.position.distance_squared_to(position + slot_offset(i))
		if (free and not best_free) or (free == best_free and d < best_d):
			best = i
			best_free = free
			best_d = d
	if best_free:
		_slot_owners[best] = who
	return slot_offset(best)

static func slot_offset(i: int) -> Vector2:
	var angle: float = TAU * float(i) / float(SLOT_COUNT)
	return Vector2(cos(angle) * SLOT_RADIUS.x, sin(angle) * SLOT_RADIUS.y)

func is_depleted() -> bool:
	return _is_depleted

## Vrai si le point touche la ressource : losange de la tuile au sol ou
## sprite (feuillage, rocher). Une souche ou une mine vide n'est plus ciblable.
func contains_point(world_pos: Vector2) -> bool:
	if _is_depleted:
		return false
	var local: Vector2 = world_pos - global_position
	if _on_tile(local):
		return true
	return Geometry2D.is_point_in_polygon(local, get_hit_shape())

## Vrai si le point touche la tuile d'une ressource épuisée (souche, mine
## vide) : sert à répondre « Ressource épuisée » au lieu d'un déplacement.
func is_depleted_at(world_pos: Vector2) -> bool:
	return _is_depleted and _on_tile(world_pos - global_position)

func _on_tile(local: Vector2) -> bool:
	return (absf(local.x) / 64.0 + absf(local.y) / 32.0) <= 1.0

func get_hit_shape() -> PackedVector2Array:
	return PackedVector2Array(HIT_WOOD if resource_type == Type.WOOD else HIT_GOLD)
