extends CharacterBody2D

class_name Villager

signal selected(villager: Villager)
signal collected(resource_type: int, amount: int)
signal collecting_started

enum State { FREE, GOING_TO_RES, COLLECTING, GOING_TO_DEPOT }

@export var move_speed: float = 120.0
@export var collect_interval: float = 1.5
@export var collect_per_tick: int = 10
@export var carry_capacity: int = 30

## Taille du villageois au sol (losange de collision, demi-largeur et demi-hauteur).
const BODY_HALF: Vector2 = Vector2(22.0, 11.0)
## Récolte : le villageois s'arrête au bord de ce losange autour de la ressource.
const RESOURCE_REACH: Vector2 = Vector2(44.0, 22.0)
## Dépôt : dès que son pied touche l'emprise du Town Center.
const DEPOT_REACH: Vector2 = TownCenter.FOOTPRINT_HALF + BODY_HALF
## Zone de clic sur le corps (en plus du losange au sol), calée sur le sprite.
const HIT_RECT: Rect2 = Rect2(-16.0, -50.0, 32.0, 54.0)
## Couches physiques : les villageois ne se bloquent pas entre eux, mais
## resteront arrêtés par les futurs obstacles placés sur la couche 1.
const LAYER_OBSTACLES: int = 1
const LAYER_UNITS: int = 2

const TEXTURE: Texture2D = preload("res://assets/shared/units/villager.png")
const TEX_CARRY_WOOD: Texture2D = preload("res://assets/shared/units/villager_carry_wood.png")
const TEX_CARRY_GOLD: Texture2D = preload("res://assets/shared/units/villager_carry_gold.png")
const TEX_RING: Texture2D = preload("res://assets/shared/ui/selection_ring.png")
## Marche : une bande de 4 images 64x92 par direction, dans l'ordre des
## secteurs de 45° comptés depuis l'est dans le sens horaire de l'écran.
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/villager_walk_e.png"),
	preload("res://assets/shared/units/villager_walk_se.png"),
	preload("res://assets/shared/units/villager_walk_s.png"),
	preload("res://assets/shared/units/villager_walk_sw.png"),
	preload("res://assets/shared/units/villager_walk_w.png"),
	preload("res://assets/shared/units/villager_walk_nw.png"),
	preload("res://assets/shared/units/villager_walk_n.png"),
	preload("res://assets/shared/units/villager_walk_ne.png"),
]
const WALK_FRAMES: int = 4
const WALK_FPS: float = 8.0
const SPRITE_SCALE: float = 0.7
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -40.0)

var is_selected: bool = false
var _state: State = State.FREE
var _target: Vector2 = Vector2.ZERO
var _moving: bool = false

var _target_resource: ResourceNode = null
var _gather_type: int = 0
var _last_resource_pos: Vector2 = Vector2.ZERO
var _depot_pos: Vector2 = Vector2.ZERO
## Petit décalage propre à chaque villageois : deux villageois envoyés au même
## endroit n'empruntent pas exactement le même chemin.
var _spread: Vector2 = Vector2.ZERO
var _carry_amount: int = 0
var _carry_type: int = 0
## Après un dépôt : vrai = reprendre la récolte, faux = attendre (dépôt
## demandé par un clic droit sur le Town Center).
var _resume_after_depot: bool = true
var _collect_timer: float = 0.0

var _sprite: Sprite2D
var _ring: Sprite2D
var _anim_time: float = 0.0
var _facing_left: bool = false

func _ready() -> void:
	collision_layer = LAYER_UNITS
	collision_mask = LAYER_OBSTACLES
	_spread = Vector2(randf_range(-12.0, 12.0), randf_range(-6.0, 6.0))
	_build_visuals()

func _build_visuals() -> void:
	_ring = Sprite2D.new()
	_ring.texture = TEX_RING
	_ring.visible = false
	add_child(_ring)

	_sprite = Sprite2D.new()
	_sprite.texture = TEXTURE
	_sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	_sprite.offset = SPRITE_OFFSET
	add_child(_sprite)

	var coll := CollisionPolygon2D.new()
	coll.polygon = _make_diamond(BODY_HALF.x, BODY_HALF.y)
	add_child(coll)

func _make_diamond(half_w: float, half_h: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.0, -half_h), Vector2(half_w, 0.0),
		Vector2(0.0, half_h), Vector2(-half_w, 0.0),
	])

func _process(delta: float) -> void:
	_update_state(delta)
	_update_sprite(delta)

func _update_state(delta: float) -> void:
	match _state:
		State.FREE:
			if _moving:
				if _move_towards(_target, delta, Vector2.ZERO):
					_moving = false
		State.GOING_TO_RES:
			if not _has_resource():
				_find_next_resource()
				return
			if _move_towards(_target_resource.position + _spread, delta, RESOURCE_REACH):
				_collect_timer = 0.0
				_state = State.COLLECTING
				emit_signal("collecting_started")
		State.COLLECTING:
			if not _has_resource():
				_find_next_resource()
				return
			_collect_timer += delta
			if _collect_timer >= collect_interval:
				_collect_timer = 0.0
				_carry_amount += _target_resource.collect(collect_per_tick)
				_carry_type = _gather_type
				if _carry_amount >= carry_capacity:
					_state = State.GOING_TO_DEPOT
				elif _target_resource.is_depleted():
					_find_next_resource()
		State.GOING_TO_DEPOT:
			if _move_towards(_depot_pos + _spread, delta, DEPOT_REACH):
				if _carry_amount > 0:
					emit_signal("collected", _carry_type, _carry_amount)
					_carry_amount = 0
				# Boucle de récolte : on retourne à la même ressource, ou à la
				# plus proche du même type si elle est épuisée.
				if not _resume_after_depot:
					_target_resource = null
					_state = State.FREE
				elif _has_resource():
					_state = State.GOING_TO_RES
				else:
					_find_next_resource()

func _has_resource() -> bool:
	return is_instance_valid(_target_resource) and not _target_resource.is_depleted()

## La ressource visée est épuisée : on prend la plus proche du même type
## (mesurée depuis l'ancienne). Sans ressource, on rapporte ce qu'on porte,
## puis on s'arrête.
func _find_next_resource() -> void:
	var best: ResourceNode = null
	var best_dist: float = INF
	for node: Node in get_tree().get_nodes_in_group(ResourceNode.GROUP):
		var res := node as ResourceNode
		if res == null or res.is_depleted() or int(res.resource_type) != _gather_type:
			continue
		var d: float = _last_resource_pos.distance_squared_to(res.position)
		if d < best_dist:
			best_dist = d
			best = res
	if best != null:
		_target_resource = best
		_last_resource_pos = best.position
		_state = State.GOING_TO_RES
	elif _carry_amount > 0:
		_target_resource = null
		_state = State.GOING_TO_DEPOT
	else:
		_target_resource = null
		_moving = false
		velocity = Vector2.ZERO
		_state = State.FREE

## Avance vers dest. Avec reach nul, on vise le point exact ; sinon on
## s'arrête en entrant dans le losange de demi-taille reach autour de dest.
func _move_towards(dest: Vector2, delta: float, reach: Vector2) -> bool:
	var to: Vector2 = dest - position
	var arrived: bool
	if reach == Vector2.ZERO:
		arrived = to.length() <= maxf(1.0, move_speed * delta)
		if arrived:
			position = dest
	else:
		arrived = absf(to.x) / reach.x + absf(to.y) / reach.y <= 1.0
	if arrived:
		velocity = Vector2.ZERO
		return true
	velocity = to.normalized() * move_speed
	if absf(velocity.x) > 1.0:
		_facing_left = velocity.x < 0.0
	move_and_slide()
	return false

## Choisit l'image : marche animée selon la direction, sprite de charge quand
## le villageois rapporte du bois ou de l'or, sprite au repos sinon.
func _update_sprite(delta: float) -> void:
	var moving: bool = velocity.length_squared() > 1.0
	# tant qu'il porte quelque chose (hors récolte), on voit sa charge
	if _carry_amount > 0 and _state != State.COLLECTING:
		_set_static(TEX_CARRY_WOOD if _carry_type == ResourceNode.Type.WOOD else TEX_CARRY_GOLD)
		return
	if not moving:
		_anim_time = 0.0
		_set_static(TEXTURE)
		return
	_anim_time += delta
	var sector: int = posmod(int(round(velocity.angle() / (PI / 4.0))), 8)
	_sprite.texture = WALK_TEXTURES[sector]
	_sprite.hframes = WALK_FRAMES
	_sprite.frame = int(_anim_time * WALK_FPS) % WALK_FRAMES
	_sprite.flip_h = false

func _set_static(tex: Texture2D) -> void:
	_sprite.texture = tex
	_sprite.hframes = 1
	_sprite.frame = 0
	# les sprites fixes regardent à droite : on les retourne vers la gauche
	_sprite.flip_h = _facing_left

## Ordre de déplacement : la récolte s'arrête, mais le villageois garde sa
## charge ; il la déposera à son prochain passage au Town Center.
func move_to(world_pos: Vector2) -> void:
	_target_resource = null
	_state = State.FREE
	_target = world_pos
	_moving = true

## Ordre de récolte. La charge déjà portée est gardée : même type, il continue
## de la remplir ; autre type (ou charge pleine), il passe d'abord la déposer
## au Town Center puis va à la ressource.
func go_collect(resource: ResourceNode, depot_pos: Vector2) -> void:
	_target_resource = resource
	_gather_type = int(resource.resource_type)
	_last_resource_pos = resource.position
	_depot_pos = depot_pos
	_moving = false
	_collect_timer = 0.0
	_resume_after_depot = true
	if _carry_amount > 0 and (_carry_type != _gather_type or _carry_amount >= carry_capacity):
		_state = State.GOING_TO_DEPOT
	else:
		_state = State.GOING_TO_RES

## Clic droit sur le Town Center : le villageois va y déposer ce qu'il porte,
## puis attend. Renvoie faux s'il ne porte rien.
func deposit_at(depot_pos: Vector2) -> bool:
	if _carry_amount <= 0:
		return false
	_target_resource = null
	_depot_pos = depot_pos
	_moving = false
	_resume_after_depot = false
	_state = State.GOING_TO_DEPOT
	return true

func get_carry_amount() -> int:
	return _carry_amount

func set_selected(value: bool) -> void:
	is_selected = value
	# Seul l'anneau au sol signale la sélection : le sprite garde ses couleurs.
	_ring.visible = value
	if value:
		emit_signal("selected", self)

## Vrai si le point (coordonnées monde) touche le villageois : son losange au
## sol ou son corps.
func hit_test(world_pos: Vector2) -> bool:
	var local: Vector2 = world_pos - position
	if absf(local.x) / BODY_HALF.x + absf(local.y) / BODY_HALF.y <= 1.0:
		return true
	return HIT_RECT.has_point(local)
