extends StoryQuest

class_name QuestLooted

## Quête 7, « La ville sans soldats » : la nuit, pendant que l'armée était en
## mer, Kevin a pris la pierre, le métal céleste et Tanguy ; trois bâtiments
## brûlent. Ewen et les habitants les réparent, Corentin aussi. À l'aube, sur
## la digue, il dit ce que Kevin veut.

const LOOTED: String = "ville_pillee"
const NIGHT: float = 0.72
const DAWN: float = 0.02

var burnt: Array[Building] = []
var _scenes: int = 0
var _swing: float = 0.0
var _with_him: Extra = null
## Ceux qui taillaient la pierre : leur gisement, pour y retourner à l'aube.
var _miners: Dictionary = {}

func enter() -> void:
	burnt.clear()
	for t: Array in value("feu", []):
		var b: Building = _building_on(Vector2i(int(t[0]), int(t[1])))
		if b != null:
			burnt.append(b)
	if not guide.has_mark(LOOTED):
		_loot()
		guide.mark(LOOTED)
	_stop_mining()
	_scenes = count()
	_with_him = guide.corentin()
	_with_him.stand_up()
	_with_him.look = "corentin_seau"
	_with_him.position = spot("corentin")
	guide._break_ranks()
	guide._gather(["nolwenn", "soizic"])

func _building_on(t: Vector2i) -> Building:
	for b: Building in game._buildings:
		if is_instance_valid(b) and b.tiles.has(t):
			return b
	return null

## Ce qu'il a pris, et ce qu'il a brûlé : la pierre, le métal et le forgeron ;
## pas l'or.
func _loot() -> void:
	if not game.clock.is_night():
		game.clock.skip_to(NIGHT)
	game._stone = 0
	game._metal = 0
	game._update_resource_label()
	var smith: Human = guide._cast("tanguy")
	if smith != null:
		if smith.is_in_workshop():
			smith.leave_workshop()
		game._villagers.erase(smith)
		smith.queue_free()
	for b: Building in burnt:
		if b.is_ruined():
			continue
		b.health.hp = b.health.max_hp * float(value("reste", 0.3))
		b._update_damage_state()
		# la ville donne ce qu'il faut : il ne reste pas une pierre pour payer
		for res: String in b.repair_cost_per_hp():
			b.repair_credit[res] = float(b.repair_cost_per_hp()[res]) * b.health.max_hp

## Leurs chariots et leur camp ont brûlé : la réserve reste vide cette nuit.
## Une partie reprise les trouve déjà sans travail, près du camp.
func _stop_mining() -> void:
	_miners.clear()
	var mine: Building = burnt.back() if not burnt.is_empty() else null
	for h: Human in game._villagers:
		if h is Hero or h.is_aboard() or h.is_dead():
			continue
		var cuts: bool = h._target_resource != null and h._target_resource.resource_type == ResourceNode.Type.STONE
		if cuts or (h.get_carry_amount() > 0 and h.get_carry_type() == ResourceNode.Type.STONE):
			_miners[h] = h._target_resource
			h._carry_amount = 0
			h.stop()
		elif mine != null and h.class_id == "villageois" and h.is_idle() and Boar.tile_distance(h.position, mine.position) < 10.0:
			_miners[h] = null

func _mine_again() -> void:
	for h: Variant in _miners:
		if not is_instance_valid(h) or h.is_dead() or not h.is_idle():
			continue
		var r: Variant = _miners[h]
		if not is_instance_valid(r) or r.is_depleted():
			r = _stone_near(h.position)
		if r != null:
			h.go_collect(r, game._town_center.get_deposit_position())
	_miners.clear()

func _stone_near(at: Vector2) -> ResourceNode:
	var best: ResourceNode = null
	for r: ResourceNode in game._resource_nodes:
		if is_instance_valid(r) and r.resource_type == ResourceNode.Type.STONE and not r.is_depleted() and not r.debris \
				and (best == null or at.distance_squared_to(r.position) < at.distance_squared_to(best.position)):
			best = r
	return best

func is_festive() -> bool:
	return false

func leave() -> void:
	for b: Building in burnt:
		if is_instance_valid(b):
			b.health.heal(INF)
			b._update_damage_state()
	guide.house_corentin()
	hero().stop()
	_mine_again()

func opening() -> String:
	return "scene_retour"

func total() -> int:
	return burnt.size()

func _is_saved(b: Building) -> bool:
	return not is_instance_valid(b) or b.is_ruined() or not b.health.is_wounded()

func count() -> int:
	return burnt.filter(_is_saved).size()

func _next() -> Building:
	for b: Building in burnt:
		if not _is_saved(b):
			return b
	return null

func is_busy() -> bool:
	return hero().get_repair_target() != null or hero()._moving

func phase() -> int:
	return 1 if is_busy() else guide.ask()

func goal(_p: int) -> Variant:
	return _next()

func place() -> Vector2:
	var b: Building = _next()
	return b.position if b != null else hero().position

func run(delta: float) -> void:
	var on: Building = hero().get_repair_target() as Building
	if on != null and burnt.has(on):
		_bring_help(on)
	_carry_water(on if on != null else _next(), delta)
	if count() == total():
		guide._play_scene("scene_digue")
	elif count() > _scenes:
		_scenes = count()
		guide._play_scene("scene_seau" if _scenes == 1 else "scene_silence")

## Quelques habitants réparent avec Ewen.
func _bring_help(b: Building) -> void:
	var there: int = game._villagers.filter(func(h: Human) -> bool: return h.get_repair_target() == b).size()
	var wanted: int = int(value("aides", 5)) + 1
	if there >= wanted:
		return
	var free: Array[Human] = game._villagers.filter(func(h: Human) -> bool:
		return h.class_id in ["villageois", "artisan"] and h.can_be_picked() and not h.is_aboard() and h.get_repair_target() == null)
	free.sort_custom(func(x: Human, y: Human) -> bool:
		return x.position.distance_squared_to(b.position) < y.position.distance_squared_to(b.position))
	for h: Human in free.slice(0, wanted - there):
		h.go_repair(b)

## Corentin va et vient avec son seau, du feu au puits, en boitant.
func _carry_water(b: Building, _delta: float) -> void:
	if b == null or guide.in_scene() or not _with_him.is_there():
		return
	var near: Vector2 = b.position + Vector2(-b.get_footprint_half().x * 0.55, b.get_footprint_half().y * 0.75 + 16.0)
	var far: Vector2 = near + Vector2(-190.0, 95.0)
	var to: Vector2 = far if _with_him.position.distance_to(near) < 8.0 else near
	var way: PackedVector2Array = game.path_grid.find_path(_with_him.position, to)
	way.append(to)
	_with_him.walk(way, 105.0)

func gesture(what: String) -> Callable:
	match what:
		"flammes":
			guide.scene.zoom = 0.75
			var b: Building = _next()
			guide.scene.look = func() -> Vector2: return b.position if b != null else hero().position
			return guide._after(2.6)
		"vers_corentin":
			guide._gather(["mineur"])
			guide.scene.zoom = 1.2
			guide.scene.look = func() -> Vector2: return _with_him.position
			return guide._after(1.4)
		"aube":
			return guide.scene.cut(_dawn)
	return Callable()

func hurry(what: String) -> void:
	if what != "aube":
		super.hurry(what)

## Le jour se lève sur la digue : Corentin assis, Ewen à côté.
func _dawn() -> void:
	game.clock.skip_to(DAWN)
	var h: Hero = hero()
	h.stop()
	h.position = spot("ewen_digue")
	guide._puppy._reappear()
	_with_him.arrive()
	_with_him.look = "corentin_libre"
	_with_him.position = spot("corentin_digue")
	_with_him.sit_down(load("res://assets/story/corentin/corentin_assis.png"))
	h._face(IsoUtils.tile_to_screen(0.0, 1.0))
	guide.scene.zoom = 1.15
	guide.scene.look = func() -> Vector2: return (_with_him.position + h.position) * 0.5
	game._camera.position = h.position

func is_done() -> bool:
	return guide._seen.has("scene_digue") and not guide.in_scene()
