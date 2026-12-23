extends RefCounted

class_name StoryVillage

## La ville du mode Histoire (demande du PO du 22/12) : posée en dur sur une
## carte fixe, terminée et au travail dès la première seconde. Bâtiments,
## troupes, bateaux, récolteurs : tout vient de resources/histoire.cfg.
## Elle ne sert qu'au départ ; ensuite, c'est une partie comme les autres.
## Les autres lieux du monde (#270) se posent de la même façon, chacun depuis
## son fichier (StoryWorld.place_cfg).

const PATH: String = "res://resources/histoire.cfg"
## Les ressources d'un métier, dans l'ordre des tâches.
const JOBS: Dictionary = {"bois": ResourceNode.Type.WOOD, "or": ResourceNode.Type.GOLD, "pierre": ResourceNode.Type.STONE}

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Histoire illisible (%s) : erreur %d" % [PATH, err])
	return _cfg

static func value(key: String, fallback: Variant) -> Variant:
	return StoryWorld.place_cfg().get_value("ville", key, fallback)

static func seed_value() -> int:
	return int(StoryWorld.map_value("graine", 1))

static func pop_limit() -> int:
	return int(value("population_max", 50))

static func research_factor() -> float:
	return maxf(1.0, float(cfg().get_value("general", "recherche", 1.0)))

static func day_rate() -> float:
	return float(cfg().get_value("general", "jour", 1.0))

## La tuile de la forêt où tombent les météorites.
static func meteor_tile() -> Vector2i:
	var t: Array = cfg().get_value("carte", "meteorite", [0, 0])
	return Vector2i(int(t[0]), int(t[1]))

## Avant de poser la carte : pas un arbre là où sera la ville, et pas un
## rocher de pierre là où il n'y en a pas.
static func clear_plan(plan: MapGen) -> void:
	if bool(StoryWorld.map_value("sans_pierre", false)):
		for i in plan.things.size():
			if plan.things[i] == MapGen.Thing.STONE:
				plan.things[i] = MapGen.Thing.NONE
	_carve_islet(plan)
	var r: Array = StoryWorld.map_value("clairiere", [0, 0, 0, 0])
	for y in range(int(r[1]), int(r[1]) + int(r[3])):
		for x in range(int(r[0]), int(r[0]) + int(r[2])):
			var t := Vector2i(x, y)
			if plan.in_bounds(t) and plan.thing_at(t) == MapGen.Thing.TREE:
				plan.things[plan.index(t)] = MapGen.Thing.NONE
				plan.tree_size.erase(t)
				plan.tree_species.erase(t)

## Un lieu qui est une île (clé ile : le milieu et le rayon, en tuiles) : la mer
## tout autour, jusqu'au bord de la carte ; dessus, rien que de l'herbe et les
## arbres.
static func _carve_islet(plan: MapGen) -> void:
	var isle: Array = StoryWorld.map_value("ile", [])
	if isle.size() != 3:
		return
	var middle := Vector2(float(isle[0]), float(isle[1]))
	plan.caves.clear()
	plan.tc_tile = Vector2i(int(isle[0]), int(isle[1]))
	for y in plan.height:
		for x in plan.width:
			var t := Vector2i(x, y)
			var way: Vector2 = Vector2(t) - middle
			# une côte qui ondule, toujours la même
			var shore: float = float(isle[2]) * (1.0 + 0.07 * sin(way.angle() * 3.0 + 0.8) + 0.05 * sin(way.angle() * 7.0))
			var i: int = plan.index(t)
			if way.length() > shore:
				plan.things[i] = MapGen.Thing.WATER
				plan.ground[i] = MapGen.Ground.WATER
				plan.tree_size.erase(t)
				plan.tree_species.erase(t)
			else:
				if plan.things[i] != MapGen.Thing.TREE:
					plan.things[i] = MapGen.Thing.NONE
				if plan.ground[i] == MapGen.Ground.WATER:
					plan.ground[i] = MapGen.Ground.GRASS

var game: Node2D = null
var _ports: Dictionary = {}
## Les barques déjà en mer.
var _fishing: int = 0

## Ewen, à la tuile de son départ (resources/histoire.cfg, [heros]).
static func add_hero(g: Node2D) -> Hero:
	var at: Array = Hero.value("depart", [0, 0])
	return g._spawn_villager_at(int(at[0]), int(at[1]), "heros") as Hero

func _init(g: Node2D) -> void:
	game = g

func build() -> void:
	var stock: Dictionary = {}
	for k: String in ["bois", "pierre", "or", "nourriture"]:
		stock[k] = int(StoryWorld.place_cfg().get_value("reserves", k, 0))
	game._wood = stock["bois"]
	game._stone = stock["pierre"]
	game._gold = stock["or"]
	game._food = stock["nourriture"]
	for id: Variant in value("techniques", []):
		Techniques.discover(str(id))
	for e: Array in value("batiments", []):
		var b: Building = _place(str(e[0]), Vector2i(int(e[1]), int(e[2])))
		if e.size() > 3:
			b.health.hp = b.health.max_hp * float(e[3])
			b._update_damage_state()
	for e: Array in value("ports", []):
		var tile: Vector2i = Vector2i(int(e[1]), int(e[2]))
		var n: int = BuildingCatalog.footprint_tiles(str(e[0]))
		game.clear_area(tile - Vector2i.ONE * n, Vector2i.ONE * n * 3)
		_ports[str(e[0])] = _place(str(e[0]), game.marine.snap_site(str(e[0]), tile))
	_scatter_debris()
	_enrich_mines()
	_line_up_troops()
	if StoryWorld.is_home():
		add_hero(game)  # ailleurs, il arrive par la mer
	_launch_boats()
	_send_to_work()
	_post_volunteers()

## Un bâtiment terminé, en pierre s'il existe en pierre.
func _place(type_id: String, tile: Vector2i) -> Building:
	var n: int = BuildingCatalog.footprint_tiles(type_id)
	game.clear_area(tile, Vector2i(n, n))
	if not game.can_place(type_id, tile):
		push_error("Histoire : pas de place pour %s en %s" % [type_id, tile])
	var material: String = "pierre" if BuildingCatalog.materials(type_id).has("pierre") and value("materiau", "pierre") == "pierre" else "bois"
	return game.restore_building(type_id, tile, material, true)

## L'or et la pierre autour des camps de mineur : assez pour que les mineurs
## travaillent toute la démonstration.
func _enrich_mines() -> void:
	var amount: int = int(StoryWorld.place_cfg().get_value("reserves", "gisement", 100))
	for b: Building in game._buildings:
		if b.type_id != "camp_mineur":
			continue
		for r: ResourceNode in game._resource_nodes:
			if r.resource_type in [ResourceNode.Type.GOLD, ResourceNode.Type.STONE] \
					and IsoUtils.screen_to_tile(r.position).distance_to(IsoUtils.screen_to_tile(b.position)) < 10.0:
				r.quantity = amount
				r._initial = amount

## Ce qui reste des maisons que la mer a prises : des planches.
func _scatter_debris() -> void:
	for t: Array in value("debris", []):
		var tile := Vector2i(int(t[0]), int(t[1]))
		if not game.is_water_tile(tile):
			game.clear_area(tile, Vector2i.ONE)
			game._add_resource(ResourceNode.Type.WOOD, tile, false, TreeSizes.DEFAULT, TreeSizes.DEFAULT_SPECIES, 20)

## Les guetteurs : des figurants, tournés vers la mer. Ils ne s'enregistrent
## pas : chaque arrivée les repose.
static func post_sentries(g: Node2D) -> void:
	for t: Array in value("guetteurs", []):
		var e := Extra.new("lancier")
		e.position = IsoUtils.tile_to_screen(float(t[0]), float(t[1]))
		g._units_container.add_child(e)
		e.face_along(IsoUtils.tile_to_screen(0.0, 1.0))

## Les troupes en ligne, une tuile entre deux hommes.
func _line_up_troops() -> void:
	for e: Array in value("troupes", []):
		for i in int(e[1]):
			game._spawn_villager_at(int(e[2]) + i, int(e[3]), str(e[0]))

func _launch_boats() -> void:
	var waiting: bool = true
	for e: Array in value("bateaux", []):
		var port: Port = _ports.get(str(e[1])) as Port
		if port == null or port.quay == Vector2.INF:
			continue
		var boat: Boat = game.marine.add_boat(str(e[0]), Vector2.ZERO)
		boat.position = game.marine.berth_for(port, boat)
		boat.home = port
		boat._face(IsoUtils.tile_to_screen(port.side.x, port.side.y))
		for c: Variant in e[2]:
			var h: Human = _villager_near(port.tiles[0], str(c))
			h.enter_boat(boat)
		if boat is FishingBoat:
			if waiting:
				waiting = false  # celle d'Ewen
			else:
				_send_fishing(boat as FishingBoat)

## Chaque barque a son banc ; le plus proche du port reste à Ewen.
func _send_fishing(boat: FishingBoat) -> void:
	var shoals: Array[Shoal] = game.marine.shoals.filter(func(s: Shoal) -> bool:
		return game.marine.basin_at(s.position) == game.marine.basin_at(boat.position))
	shoals.sort_custom(func(a: Shoal, b: Shoal) -> bool:
		return a.position.distance_squared_to(boat.home.position) < b.position.distance_squared_to(boat.home.position))
	_fishing += 1
	if not shoals.is_empty():
		boat.go_fish(shoals[mini(_fishing, shoals.size() - 1)])

func _villager_near(tile: Vector2i, class_id: String = "villageois") -> Human:
	var t: Vector2i = game._find_free_tile_near(tile)
	return game._spawn_villager_at(t.x, t.y, class_id)

## Chaque métier à sa ressource la plus proche du bâtiment qui la reçoit.
func _send_to_work() -> void:
	var jobs: Dictionary = value("metiers", {})
	var home: Vector2 = game._town_center.position
	for job: String in jobs:
		for i in int(jobs[job]):
			match job:
				"recherche":
					var libs: Array[Library] = game.libraries()
					if not libs.is_empty():
						_villager_near(libs[0].tiles[-1]).enter_library(libs[0])
				"ferme":
					var farms: Array[Farm] = game.farms()
					if not farms.is_empty():
						_work_on(farms[i % farms.size()].field)
				"ligne":
					_work_on(_shoal_near_shore())
				"baies":
					_work_on(_nearest(home, func(r: ResourceNode) -> bool: return r.berries))
				_:
					var type: int = int(JOBS[job])
					var depot: Building = _depot_for(type)
					_work_on(_nearest(depot.position if depot != null else home,
						func(r: ResourceNode) -> bool: return int(r.resource_type) == type and not r.berries))

func _work_on(r: ResourceNode) -> void:
	if r == null:
		return
	var tile: Vector2i = SaveGame.tile_of(r)
	if r.fish:
		tile = IsoUtils.round_tile(IsoUtils.screen_to_tile(game.land_point(r.position, game._town_center.position)))
	_villager_near(tile).go_collect(r, game._town_center.get_deposit_position())

## Le camp le plus près de sa ressource : le bois à la forêt, l'or à la mine.
func _depot_for(type: int) -> Building:
	var best: Building = null
	var best_d: float = INF
	for b: Building in game._buildings:
		if not b is Camp or not b.accepts(type):
			continue
		var r: ResourceNode = _nearest(b.position, func(n: ResourceNode) -> bool: return int(n.resource_type) == type)
		if r != null and r.position.distance_to(b.position) < best_d:
			best_d = r.position.distance_to(b.position)
			best = b
	return best

func _nearest(from: Vector2, kind: Callable) -> ResourceNode:
	var best: ResourceNode = null
	for r: ResourceNode in game._resource_nodes:
		if is_instance_valid(r) and not r.is_depleted() and not r.debris and kind.call(r) \
				and (best == null or from.distance_squared_to(r.position) < from.distance_squared_to(best.position)):
			best = r
	return best

func _shoal_near_shore() -> Shoal:
	var best: Shoal = null
	var from: Vector2 = game._town_center.position
	for s: Shoal in game.marine.shoals:
		if not s.offshore and (best == null or from.distance_squared_to(s.position) < from.distance_squared_to(best.position)):
			best = s
	return best

## Ceux qui attendent un ordre, devant la Maison commune.
func _post_volunteers() -> void:
	var at: Vector2i = game.TC_TILE + Vector2i(1, 5)
	for i in int(value("volontaires", 0)):
		game._spawn_villager_at(at.x + i, at.y)
	for i in int(value("artisans", 0)):
		game._spawn_villager_at(at.x + i, at.y + 1, "artisan")
