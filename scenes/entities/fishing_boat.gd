extends Boat

class_name FishingBoat

## La barque de pêche (#225). Un pêcheur à bord et un ordre sur un banc : elle
## y va, jette son filet, remplit sa cale, rentre décharger au port le plus
## proche et repart, toute seule, jusqu'au prochain ordre. Le banc vide, elle
## en cherche un autre à SEARCH_METRES.

enum Job { NONE, TO_SHOAL, FISHING, TO_PORT }

signal unloaded(boat: FishingBoat, port: Port, amount: int)
signal shoal_lost(boat: FishingBoat)

## Le filet porte à cette distance du banc, en mètres.
const NET_METRES: float = 5.0
const SEARCH_METRES: float = 90.0

var job: Job = Job.NONE
var shoal: ResourceNode = null
var hold: int = 0
var _net: float = 0.0
## À quai, le banc épuisé ou la mer fermée : elle attend avant de repartir.
var _wait: float = 0.0

func _init() -> void:
	super._init("barque")

func hold_size() -> int:
	return int(sheet_value("cale", 40.0))

func fisherman() -> Human:
	return passengers[0] if not passengers.is_empty() else null

func is_fishing() -> bool:
	return job == Job.FISHING and not aground and velocity.length_squared() <= 1.0

func _look_state() -> String:
	if is_fishing():
		return "filet"
	return "peche" if has_crew() else "vide"

func empty_hint() -> String:
	return "Il lui faut un pêcheur : sélectionnez un habitant, puis visez la barque."

## Ordre : pêcher ce banc. Faux sans pêcheur, ou s'il est sur un autre plan
## d'eau.
func go_fish(node: ResourceNode) -> bool:
	if not can_sail() or node == null or not node.fish or node.is_depleted() \
			or Marine.current.basin_at(node.position) != Marine.current.basin_at(position):
		return false
	move_to(position)
	_moving = false
	shoal = node
	job = Job.TO_SHOAL if hold < hold_size() else Job.TO_PORT
	return true

func move_to(world_pos: Vector2) -> void:
	job = Job.NONE
	shoal = null
	super.move_to(world_pos)

func stop() -> void:
	job = Job.NONE
	shoal = null
	super.stop()

func is_settled() -> bool:
	return super.is_settled() and job == Job.NONE

func crew_activity() -> String:
	return Life.HARVEST if is_fishing() else super.crew_activity()

## Autour d'un banc très couru, le filet se jette d'un peu plus loin.
func may_stop_short() -> bool:
	return true

## Secondes entre deux relevés du filet : l'hiver et le mauvais temps les
## espacent ; un pêcheur fatigué aussi.
func haul_time() -> float:
	return sheet_value("prise_duree", 3.0)

## Ce que rapporte un relevé : « prise » pour un pêcheur de récolte 10.
func haul_size() -> int:
	var h: Human = fisherman()
	if h == null:
		return 0
	return maxi(1, roundi(sheet_value("prise", 4.0) * h.harvest_per_tick() / 10.0))

func _update_state(delta: float) -> void:
	if job == Job.NONE or is_dead():
		super._update_state(delta)
		return
	_prune()
	for h: Human in passengers:
		h.position = position
	if not can_sail():
		velocity = Vector2.ZERO
		return
	match job:
		Job.TO_SHOAL, Job.FISHING:
			_fish(delta)
		Job.TO_PORT:
			_carry_home(delta)

func _fish(delta: float) -> void:
	if hold >= hold_size() or not Shoal.open:
		velocity = Vector2.ZERO
		if hold > 0 or not Shoal.open:
			_head_home()
		return
	if not is_instance_valid(shoal) or shoal.is_depleted():
		shoal = Marine.current.nearest_shoal(position, SEARCH_METRES)
		if shoal == null:
			velocity = Vector2.ZERO
			if hold > 0:
				_head_home()
			else:
				stop()
				shoal_lost.emit(self)
			return
		job = Job.TO_SHOAL
	if not _move_towards(shoal.position, delta, TILE_DIAMOND * Echelle.tiles(NET_METRES)):
		if not _stuck:
			job = Job.TO_SHOAL
			return
	if job != Job.FISHING:
		job = Job.FISHING
		_net = 0.0
		_face(shoal.position - position)
	_net += delta * Shoal.factor
	if _net < haul_time():
		return
	_net = 0.0
	hold += shoal.collect(mini(haul_size(), hold_size() - hold))

func _head_home() -> void:
	job = Job.TO_PORT
	_forget_path()

func _carry_home(delta: float) -> void:
	if home == null or not is_instance_valid(home) or not home.is_open() or not home.accepts(ResourceNode.Type.FOOD):
		home = Marine.current.nearest_port(position, func(p: Port) -> bool: return p.accepts(ResourceNode.Type.FOOD))
		_forget_path()
		if home == null:
			# plus de port : elle s'arrête à la rive, sa cale pleine
			velocity = Vector2.ZERO
			stop()
			return
	if not _moving:
		_target = Marine.current.berth_for(home, self)
		_moving = true
	if not _move_towards(_target, delta, Vector2.ZERO):
		return
	_moving = false
	if hold > 0:
		var amount: int = hold
		hold = 0
		home.brought += amount
		unloaded.emit(self, home, amount)
	if Shoal.open:
		job = Job.TO_SHOAL
		_forget_path()

func state_text() -> String:
	match job:
		Job.TO_SHOAL:
			return "va pêcher"
		Job.FISHING:
			return "pêche au filet"
		Job.TO_PORT:
			if not Shoal.open and velocity.length_squared() <= 1.0:
				return "à quai, attend le beau temps"
			return "rentre au port"
	return super.state_text()

func to_dict() -> Dictionary:
	var d: Dictionary = super.to_dict()
	d["cale"] = hold
	if job != Job.NONE:
		d["banc"] = SaveGame.vi(SaveGame.tile_of(shoal)) if is_instance_valid(shoal) else []
		d["travail"] = int(job)
	return d

func load_dict(d: Dictionary) -> void:
	super.load_dict(d)
	hold = clampi(int(d.get("cale", 0)), 0, hold_size())
	if d.has("travail"):
		shoal = Marine.current.shoal_on(SaveGame.to_vi(d.get("banc")))
		job = Job.TO_PORT if int(d["travail"]) == Job.TO_PORT else Job.TO_SHOAL
