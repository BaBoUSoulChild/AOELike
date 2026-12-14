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
## Espace personnel : arrêtés ou au travail, deux personnages plus proches
## que ce losange (un corps) s'écartent doucement l'un de l'autre.
const PERSONAL_SPACE: Vector2 = BODY_HALF * 2.0
const SEPARATION_SPEED: float = 40.0
## Groupe de tous les personnages (pour l'écartement doux).
const UNIT_GROUP: StringName = &"units"
## Dépôt : dès que son pied touche l'emprise du Town Center.
const DEPOT_REACH: Vector2 = TownCenter.FOOTPRINT_HALF + BODY_HALF
## Contournement des bâtiments : le pied n'entre jamais dans l'emprise agrandie
## d'un demi-corps (il serait dessiné sur les murs ou le toit). Il passe par
## les coins de l'emprise agrandie d'un corps entier et d'une petite marge.
const AVOID_CORE_BODY: float = 0.5
const AVOID_MARGIN: Vector2 = Vector2(4.0, 2.0)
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
	add_to_group(UNIT_GROUP)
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
	_separate(delta)
	_update_sprite(delta)

## Arrêté (libre, sans ordre en cours) ou en train de récolter.
func is_settled() -> bool:
	return (_state == State.FREE and not _moving) or _state == State.COLLECTING

## Écartement doux : un personnage arrêté s'éloigne des autres personnages
## arrêtés trop proches. En marche, on se croise librement (jamais de blocage).
func _separate(delta: float) -> void:
	if not is_settled():
		return
	var push: Vector2 = Vector2.ZERO
	for node: Node in get_tree().get_nodes_in_group(UNIT_GROUP):
		var other := node as Villager
		if other == null or other == self or not other.is_settled():
			continue
		var d: Vector2 = position - other.position
		var norm: float = _diamond_norm(d, PERSONAL_SPACE)
		if norm >= 1.0:
			continue
		if d.length_squared() < 0.01:
			# exactement au même endroit : directions opposées, propres au couple
			var pair_angle: float = fmod(float(mini(get_instance_id(), other.get_instance_id())) * 0.618, TAU)
			d = Vector2.RIGHT.rotated(pair_angle) * (1.0 if get_instance_id() < other.get_instance_id() else -1.0)
		push += d.normalized() * (1.0 - norm)
	if push.length_squared() < 0.0001:
		return
	var step: Vector2 = push.normalized() * SEPARATION_SPEED * delta
	if _is_in_building(position + step):
		return
	position += step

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
			# chaque récolteur a sa place autour de la ressource
			var slot: Vector2 = _target_resource.position + _target_resource.claim_slot(self)
			if _move_towards(slot, delta, Vector2.ZERO):
				_collect_timer = 0.0
				# une charge d'un autre type est jetée quand il se met au travail
				if _carry_type != _gather_type:
					_carry_amount = 0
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
			# arrivée mesurée depuis le centre du bâtiment (jamais sur son emprise),
			# le décalage propre au villageois ne change que l'endroit visé
			if _move_towards(_depot_pos, delta, DEPOT_REACH, _spread):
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
## s'arrête en entrant dans le losange de demi-taille reach autour de dest
## (en visant dest + aim_offset).
func _move_towards(dest: Vector2, delta: float, reach: Vector2, aim_offset: Vector2 = Vector2.ZERO) -> bool:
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
	var goal: Vector2 = dest + aim_offset
	var aim: Vector2 = _steer(goal)
	if aim != goal and position.distance_to(aim) <= move_speed * delta:
		position = aim  # coin du contournement atteint, sans le dépasser
		return false
	velocity = (aim - position).normalized() * move_speed
	if absf(velocity.x) > 1.0:
		_facing_left = velocity.x < 0.0
	move_and_slide()
	return false

## Prochain point à viser pour aller à dest sans marcher sur un bâtiment :
## dest elle-même si la ligne droite est libre, sinon un coin du bâtiment.
## Un bâtiment qui contient dest (dépôt) ou le villageois (il en sort) est
## ignoré.
func _steer(dest: Vector2) -> Vector2:
	for node: Node in get_tree().get_nodes_in_group(TownCenter.GROUP):
		var building := node as Node2D
		var half: Vector2 = building.get_footprint_half()
		var core: Vector2 = half + BODY_HALF * AVOID_CORE_BODY
		var c: Vector2 = building.position
		if _diamond_norm(position - c, core) < 1.0 or _diamond_norm(dest - c, core) < 1.0:
			continue
		if _crosses_diamond(position, dest, c, core):
			return _detour(dest, c, core, half + BODY_HALF + AVOID_MARGIN)
	return dest

## Plus court chemin par un ou deux coins voisins du losange `outer` ;
## renvoie le premier point de ce chemin.
func _detour(dest: Vector2, c: Vector2, core: Vector2, outer: Vector2) -> Vector2:
	var corners: Array[Vector2] = [c + Vector2(-outer.x, 0.0), c + Vector2(0.0, -outer.y),
		c + Vector2(outer.x, 0.0), c + Vector2(0.0, outer.y)]
	var best: Vector2 = dest
	var best_len: float = INF
	for i in 4:
		var k: Vector2 = corners[i]
		if _crosses_diamond(position, k, c, core):
			continue
		var to_k: float = position.distance_to(k)
		if not _crosses_diamond(k, dest, c, core) and to_k + k.distance_to(dest) < best_len:
			best_len = to_k + k.distance_to(dest)
			best = k if to_k > 0.5 else dest
		for j: int in [(i + 1) % 4, (i + 3) % 4]:
			var k2: Vector2 = corners[j]
			var length: float = to_k + k.distance_to(k2) + k2.distance_to(dest)
			if not _crosses_diamond(k2, dest, c, core) and length < best_len:
				best_len = length
				best = k if to_k > 0.5 else k2
	return best

## Distance « losange » : 1 sur le bord du losange de demi-taille half.
static func _diamond_norm(d: Vector2, half: Vector2) -> float:
	return absf(d.x) / half.x + absf(d.y) / half.y

## Vrai si le segment a-b passe à l'intérieur du losange (centre c). Dans le
## repère s = u + v, t = u - v, le losange devient un carré : on découpe le
## segment par ses deux bandes (méthode de Liang-Barsky).
static func _crosses_diamond(a: Vector2, b: Vector2, c: Vector2, half: Vector2) -> bool:
	var ua: Vector2 = (a - c) / half
	var ub: Vector2 = (b - c) / half
	var pa: Vector2 = Vector2(ua.x + ua.y, ua.x - ua.y)
	var d: Vector2 = Vector2(ub.x + ub.y, ub.x - ub.y) - pa
	var lim: float = 0.999
	var t0: float = 0.0
	var t1: float = 1.0
	for axis in 2:
		if absf(d[axis]) < 1e-9:
			if absf(pa[axis]) >= lim:
				return false
			continue
		var ta: float = (-lim - pa[axis]) / d[axis]
		var tb: float = (lim - pa[axis]) / d[axis]
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
		if t0 >= t1:
			return false
	return true

## Vrai si le point est sur l'emprise d'un bâtiment (agrandie d'un demi-corps).
func _is_in_building(p: Vector2) -> bool:
	for node: Node in get_tree().get_nodes_in_group(TownCenter.GROUP):
		var building := node as Node2D
		var core: Vector2 = building.get_footprint_half() + BODY_HALF * AVOID_CORE_BODY
		if _diamond_norm(p - building.position, core) < 1.0:
			return true
	return false

## Une destination sur un bâtiment est ramenée à son bord, du côté du
## villageois.
func _outside_buildings(dest: Vector2) -> Vector2:
	for node: Node in get_tree().get_nodes_in_group(TownCenter.GROUP):
		var building := node as Node2D
		var half: Vector2 = building.get_footprint_half()
		var core: Vector2 = half + BODY_HALF * AVOID_CORE_BODY
		var c: Vector2 = building.position
		if _diamond_norm(dest - c, core) >= 1.0 or _diamond_norm(position - c, core) < 1.0:
			continue
		var from_c: Vector2 = position - c
		return c + from_c / _diamond_norm(from_c, half + BODY_HALF)
	return dest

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
	_target = _outside_buildings(world_pos)
	_moving = true

## Ordre de récolte. Même type : il garde sa charge et continue de la remplir
## (pleine, il passe d'abord la déposer). Autre type, comme dans Age of
## Empires II : il va directement à la ressource et jette ce qu'il porte au
## moment où il commence à récolter (voir _update_state).
func go_collect(resource: ResourceNode, depot_pos: Vector2) -> void:
	_target_resource = resource
	_gather_type = int(resource.resource_type)
	_last_resource_pos = resource.position
	_depot_pos = depot_pos
	_moving = false
	_collect_timer = 0.0
	_resume_after_depot = true
	if _carry_amount >= carry_capacity and _carry_type == _gather_type:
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
