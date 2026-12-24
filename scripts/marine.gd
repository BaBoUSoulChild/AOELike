extends Node

class_name Marine

## La marine du village (#223) : l'eau navigable, la pose des bâtiments de la
## rive, les bateaux, et les ordres que le joueur leur donne. La partie
## (game.gd) lui passe les clics ; Boat ne connaît que sa propre marche.
##
## Un bateau navigue sur un plan d'eau (« bassin ») : la mer, ou un lac. On ne
## l'envoie jamais sur un autre.

static var current: Marine = null

const MSG_NOT_SHORE: String = "Un port se bâtit au bord de l'eau"
const MSG_NO_CREW: String = "Personne à bord : il faut un équipage"
## L'écart entre deux bateaux échoués, en pixels, et le nombre de places essayées.
const BEACH_GAP: float = 190.0
const BEACH_TRIES: int = 11
const MSG_AGROUND: String = "La mer s'est retirée : le bateau est posé sur le sable"
const MSG_STRANDED: String = "Bateau échoué : son équipage le pousse vers l'eau"
const MSG_BOAT_FULL: String = "Plus de place à bord (%d)"
const MSG_NO_WALK: String = "Le bateau est trop loin de la rive"
const MSG_OFFSHORE: String = "Ce banc est trop loin pour une ligne : il faut une barque"
const MSG_LANDLOCKED: String = "Le quai donnerait sur trop peu d'eau"

## Le plus petit bassin où un port sert à quelque chose, en cases d'eau.
const MIN_BASIN: int = 12
## Le fantôme d'un port se cale sur la place valable la plus proche, à tant
## de tuiles au plus.
const SNAP_TILES: int = 3
## Un bateau à cette distance du quai, en mètres, est « à quai ».
const QUAY_METRES: float = 13.0
## Deux bateaux du groupe se rangent à cette distance l'un de l'autre, en tuiles.
const SPACING: float = 1.7

var game: Node = null
var boats: Array[Boat] = []
## Les barques des pillards (#230) : jamais au joueur, ni sélectionnées, ni réparées.
var raid_boats: Array[RaidBoat] = []
var selected: Array[Boat] = []
var panel: BoatPanel = null

## Les bassins : le numéro de chaque case d'eau (0 : aucun), et les cases de
## chacun, dans l'espace des cases.
var _basin := PackedInt32Array()
var _basin_cells: Array[PackedVector2Array] = [PackedVector2Array()]
var _grid_size: Vector2i = Vector2i.ZERO

func _enter_tree() -> void:
	current = self

# -------------------------------------------------------------------------------
# Les bancs de poissons (#224)
# -------------------------------------------------------------------------------
var shoals: Array[Shoal] = []
var _layer: Node2D = null
var _grow_in: float = 0.0

## Les bancs d'une carte : le long de la côte, au large, et dans les lacs. La
## même graine donne les mêmes.
func place_shoals() -> void:
	if PathGrid.sea == null or game.plan == null:
		return
	var rng: RandomNumberGenerator = game.map_rng("bancs")
	var side: float = maxf(game.MAP_W, game.MAP_H) / 192.0
	var shore: PackedByteArray = game.plan.shore_distances(12)
	for id in range(1, _basin_cells.size()):
		if basin_size(id) < MIN_BASIN:
			continue
		var near: Array[Vector2i] = []
		var far: Array[Vector2i] = []
		var sea: bool = false
		for p: Vector2 in _basin_cells[id]:
			var c := Vector2i(p)
			if c.x % PathGrid.CELLS_PER_TILE != 0 or c.y % PathGrid.CELLS_PER_TILE != 0:
				continue
			var t: Vector2i = c / PathGrid.CELLS_PER_TILE
			var d: int = shore[game.plan.index(t)]
			sea = sea or game.plan.is_sea(t)
			if d == 2:
				near.append(t)
			elif d == 0 or d >= 5:
				far.append(t)
		if sea:
			_place(near, maxi(2, roundi(Carte.num("bancs", "cote", 6.0) * side)), "cote", 12.0, rng)
			_place(far, maxi(1, roundi(Carte.num("bancs", "large", 4.0) * side)), "large", 10.0, rng)
		else:
			_place(near, Carte.whole("bancs", "lac", 2), "lac", 4.0, rng)

func _place(from: Array[Vector2i], count: int, kind: String, apart: float, rng: RandomNumberGenerator) -> void:
	var placed: int = 0
	var tries: int = 0
	while placed < count and not from.is_empty() and tries < 400:
		tries += 1
		var t: Vector2i = from[rng.randi_range(0, from.size() - 1)]
		if shoals.any(func(s: Shoal) -> bool:
				return (IsoUtils.screen_to_tile(s.position) - Vector2(t)).length() < apart):
			continue
		if kind != "large" and Shoal.find_spots(IsoUtils.tile_to_screen(t.x, t.y)).size() < 3:
			continue
		add_shoal(t, kind)
		placed += 1

func add_shoal(tile: Vector2i, kind: String) -> Shoal:
	var s := Shoal.new()
	s.offshore = kind == "large"
	s.full = Carte.whole("bancs", kind + "_nourriture", 150)
	s.quantity = s.full
	s.regrowth = 1.0 / maxf(0.1, Carte.num("bancs", "retour_secondes", 10.0))
	s.position = IsoUtils.tile_to_screen(tile.x, tile.y)
	s.depleted.connect(func(_n: ResourceNode) -> void:
		if not game._loading:
			game.narrate("banc_epuise", {}, null))
	_shoal_layer().add_child(s)
	shoals.append(s)
	return s

## Les bancs sont sous l'eau : une couche juste au-dessus du terrain, sous
## les bateaux et les personnages.
func _shoal_layer() -> Node2D:
	if _layer == null:
		_layer = Node2D.new()
		_layer.name = "Bancs"
		var units: Node = game._units_container
		units.get_parent().add_child(_layer)
		units.get_parent().move_child(_layer, units.get_index())
	return _layer

## Le banc plein le plus proche sur le même plan d'eau, à tant de mètres.
func nearest_shoal(from: Vector2, metres: float) -> Shoal:
	var id: int = basin_at(from)
	var best: Shoal = null
	var best_d: float = metres
	for s: Shoal in shoals:
		if s.is_depleted() or basin_at(s.position) != id:
			continue
		var d: float = Echelle.ground_distance(from, s.position)
		if d <= best_d:
			best_d = d
			best = s
	return best

func shoal_on(tile: Vector2i) -> Shoal:
	for s: Shoal in shoals:
		if SaveGame.tile_of(s) == tile:
			return s
	return null

## La nourriture déposée à un port, pour sa fiche.
static func brought_to(at: Vector2, amount: int) -> void:
	if current == null:
		return
	for p: Port in current.ports():
		if p.position.distance_to(at) < 1.0:
			p.brought += amount

func _exit_tree() -> void:
	if current == self:
		current = null

# -------------------------------------------------------------------------------
# L'eau navigable
# -------------------------------------------------------------------------------
## Numérote les plans d'eau : un parcours en largeur des cases libres.
func map_basins() -> void:
	var sea: PathGrid = PathGrid.sea
	_basin_cells = [PackedVector2Array()]
	if sea == null:
		return
	_grid_size = sea.size
	_basin.resize(sea.size.x * sea.size.y)
	_basin.fill(0)
	for y in sea.size.y:
		for x in sea.size.x:
			if _basin[y * sea.size.x + x] == 0 and not sea.astar.is_point_solid(Vector2i(x, y)):
				_flood(sea, Vector2i(x, y))

func _flood(sea: PathGrid, from: Vector2i) -> void:
	var id: int = _basin_cells.size()
	var cells := PackedVector2Array()
	var queue: Array[Vector2i] = [from]
	_basin[from.y * _grid_size.x + from.x] = id
	var head: int = 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		cells.append(Vector2(c) + Vector2(0.5, 0.5))
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var k: Vector2i = c + d
			if sea.is_solid(k) or _basin[k.y * _grid_size.x + k.x] != 0:
				continue
			_basin[k.y * _grid_size.x + k.x] = id
			queue.append(k)
	_basin_cells.append(cells)

func basin_of(c: Vector2i) -> int:
	if c.x < 0 or c.y < 0 or c.x >= _grid_size.x or c.y >= _grid_size.y:
		return 0
	return _basin[c.y * _grid_size.x + c.x]

func basin_size(id: int) -> int:
	return _basin_cells[id].size() if id > 0 and id < _basin_cells.size() else 0

## Le bassin de ce point d'eau, ou du plus proche (0 : aucun).
func basin_at(world_pos: Vector2) -> int:
	var sea: PathGrid = PathGrid.sea
	if sea == null:
		return 0
	var c: Vector2i = PathGrid.cell_of(world_pos)
	if basin_of(c) == 0:
		c = sea.nearest_free(c)
	return basin_of(c)

## Le point d'eau où un bateau parti de `from` ira pour ce but : le but
## lui-même, ou la case la plus proche du même bassin.
static func water_point(dest: Vector2, from: Vector2) -> Vector2:
	var sea: PathGrid = PathGrid.sea
	if sea == null or current == null:
		return from
	var id: int = current.basin_at(from)
	var c: Vector2i = PathGrid.cell_of(dest)
	if current.basin_of(c) == id and not sea.is_solid(c):
		return dest
	return current.nearest_in_basin(id, dest, from)

## L'eau navigable la plus proche de ce point.
static func water_point_near(at: Vector2) -> Vector2:
	var c: Vector2i = PathGrid.sea.nearest_free(PathGrid.cell_of(at)) if PathGrid.sea != null else Vector2i(-1, -1)
	return PathGrid.cell_center(c) if c.x >= 0 else at

func nearest_in_basin(id: int, dest: Vector2, fallback: Vector2) -> Vector2:
	if id <= 0 or id >= _basin_cells.size():
		return fallback
	var sea: PathGrid = PathGrid.sea
	var aim: Vector2 = PathGrid.cell_space(dest)
	var best: Vector2 = Vector2.INF
	var best_d: float = INF
	for p: Vector2 in _basin_cells[id]:
		var d: float = p.distance_squared_to(aim)
		if d < best_d and not sea.astar.is_point_solid(Vector2i(p)):
			best_d = d
			best = p
	return PathGrid.from_cell_space(best) if best != Vector2.INF else fallback

# -------------------------------------------------------------------------------
# Les ports
# -------------------------------------------------------------------------------
static func is_shore_building(type_id: String) -> bool:
	return bool(BuildingCatalog.sheet(type_id).get("rive", false))

## Le côté du ponton d'un bâtiment de la rive posé ici, ou (0, 0) s'il ne peut
## pas l'être : un côté entier dans l'eau, la moitié de l'emprise au moins à
## terre, rien dessus, et assez d'eau devant pour un bateau.
func site_side(type_id: String, tile: Vector2i) -> Vector2i:
	var n: int = BuildingCatalog.footprint_tiles(type_id)
	var land: int = 0
	var wet: Dictionary = {}
	for t: Vector2i in game.footprint_tiles(tile, n):
		if not IsoUtils.in_bounds(t, Vector2i(game.MAP_W, game.MAP_H)):
			return Vector2i.ZERO
		if game.is_water_tile(t):
			if port_on(t) != null:
				return Vector2i.ZERO
			wet[t] = true
		elif game._occupied_tiles.has(t) or game._fault_tiles.has(t):
			return Vector2i.ZERO
		else:
			land += 1
	if wet.is_empty() or land * 2 < n * n:
		return Vector2i.ZERO
	var best: Vector2i = Vector2i.ZERO
	var best_basin: int = 0
	for side: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]:
		var full: bool = true
		for k in n:
			var edge: Vector2i = Vector2i(n - 1 if side.x > 0 else 0, k) if side.x != 0 else Vector2i(k, n - 1 if side.y > 0 else 0)
			if not wet.has(tile + edge):
				full = false
				break
		if not full:
			continue
		var quay: Vector2 = quay_point(tile, n, side)
		var size: int = basin_size(basin_at(quay)) if quay != Vector2.INF else 0
		if size >= MIN_BASIN and size > best_basin:
			best_basin = size
			best = side
	return best

## Le point d'eau devant le ponton, ou INF s'il n'y en a pas tout près.
func quay_point(tile: Vector2i, n: int, side: Vector2i) -> Vector2:
	var sea: PathGrid = PathGrid.sea
	if sea == null:
		return Vector2.INF
	var t: Vector2 = Vector2(tile) + Vector2.ONE * ((n - 1) / 2.0) + Vector2(side) * (n / 2.0 + 1.0)
	var aim: Vector2 = IsoUtils.tile_to_screen(t.x, t.y)
	var c: Vector2i = sea.nearest_free(PathGrid.cell_of(aim), 3)
	return PathGrid.cell_center(c) if c.x >= 0 else Vector2.INF

## La place valable la plus proche de cette tuile, à SNAP_TILES au plus ;
## la tuile elle-même s'il n'y en a pas.
func snap_site(type_id: String, tile: Vector2i) -> Vector2i:
	if site_side(type_id, tile) != Vector2i.ZERO:
		return tile
	var best: Vector2i = tile
	var best_d: float = INF
	for dx in range(-SNAP_TILES, SNAP_TILES + 1):
		for dy in range(-SNAP_TILES, SNAP_TILES + 1):
			var d: float = Vector2(dx, dy).length()
			if d < best_d and site_side(type_id, tile + Vector2i(dx, dy)) != Vector2i.ZERO:
				best_d = d
				best = tile + Vector2i(dx, dy)
	return best

## Un port vient d'être posé (ou repris) : son ponton, son quai, ses places.
func register_port(port: Port) -> void:
	var n: int = port.get_footprint_tiles()
	var top: Vector2i = port.tiles[0]
	var side: Vector2i = _side_of(top, n)
	port.set_side(side)
	port.quay = quay_point(top, n, side)
	var sea: PathGrid = PathGrid.sea
	if sea != null:
		sea.block_tiles(port.tiles, 1)
	port.berths.clear()
	if port.quay == Vector2.INF:
		return
	var id: int = basin_at(port.quay)
	var q: Vector2 = IsoUtils.screen_to_tile(port.quay)
	var along := Vector2(side.y, side.x)
	for out: float in [0.0, SPACING, SPACING * 2.0]:
		for k: float in [0.0, 1.0, -1.0, 2.0, -2.0]:
			var t: Vector2 = q + along * k * SPACING + Vector2(side) * out
			var p: Vector2 = IsoUtils.tile_to_screen(t.x, t.y)
			if basin_of(PathGrid.cell_of(p)) == id and not sea.is_blocked_at(p):
				port.berths.append(p)

## Le côté dans l'eau d'un bâtiment déjà posé.
func _side_of(top: Vector2i, n: int) -> Vector2i:
	for side: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]:
		var wet: int = 0
		for k in n:
			var edge: Vector2i = Vector2i(n - 1 if side.x > 0 else 0, k) if side.x != 0 else Vector2i(k, n - 1 if side.y > 0 else 0)
			if game.is_water_tile(top + edge):
				wet += 1
		if wet == n and quay_point(top, n, side) != Vector2.INF:
			return side
	return Vector2i(0, 1)

func unregister_port(port: Port) -> void:
	if PathGrid.sea != null:
		PathGrid.sea.block_tiles(port.tiles, -1)

## Les ports du village.
func ports() -> Array[Port]:
	return all_ports().filter(func(p: Port) -> bool: return p.is_own())

## Ceux de tous les camps (#230).
func all_ports() -> Array[Port]:
	var out: Array[Port] = []
	for b: Building in game._buildings:
		if b is Port and is_instance_valid(b):
			out.append(b as Port)
	return out

func port_on(tile: Vector2i) -> Port:
	for p: Port in all_ports():
		if p.tiles.has(tile):
			return p
	return null

## Le port ouvert dont ce point touche le quai, ou null.
static func port_beside(at: Vector2) -> Port:
	if current == null:
		return null
	for p: Port in current.ports():
		if p.is_open() and p.quay != Vector2.INF and Echelle.ground_distance(at, p.quay) <= QUAY_METRES:
			return p
	return null

## Le port ouvert le plus proche sur le même plan d'eau, qui convient.
func nearest_port(from: Vector2, accept: Callable = Callable()) -> Port:
	var id: int = basin_at(from)
	var best: Port = null
	var best_d: float = INF
	for p: Port in ports():
		if not p.is_open() or p.quay == Vector2.INF or basin_at(p.quay) != id:
			continue
		if accept.is_valid() and not accept.call(p):
			continue
		var d: float = Echelle.ground_distance(from, p.quay)
		if d < best_d:
			best_d = d
			best = p
	return best

## Une place libre à ce quai pour ce bateau.
func berth_for(port: Port, boat: Boat) -> Vector2:
	for p: Vector2 in port.berths:
		var free: bool = true
		for o: Boat in boats:
			if o == boat or not is_instance_valid(o) or o.is_dead():
				continue
			var at: Vector2 = o._target if o._moving else o.position
			var own: float = boat.half_length() if boat != null else 2.0
			if Echelle.ground_distance(at, p) < own + o.half_length() + Helm.GAP:
				free = false
				break
		if free:
			return p
	return port.quay

# -------------------------------------------------------------------------------
# Les bateaux
# -------------------------------------------------------------------------------
## Un bateau sort du chantier, à quai.
func launch(class_id: String, port: Port) -> Boat:
	var boat: Boat = add_boat(class_id, Vector2.ZERO)
	boat.position = berth_for(port, boat)
	boat.home = port
	boat._face(IsoUtils.tile_to_screen(port.side.x, port.side.y))
	game.notify(ToastStack.Category.PRODUCTION, "%s est à quai" % boat.the_name(true), boat.position)
	game.narrate(class_id + "_lancee" if Recits.has_section("narrateur.%s_lancee" % class_id) else "bateau_lance",
		{"bateau": boat.the_name(), "places": boat.capacity()}, boat)
	return boat

func add_boat(class_id: String, pos: Vector2) -> Boat:
	var boat: Boat = Boat.make(class_id)
	boat.position = pos
	game._units_container.add_child(boat)
	boat.boarded.connect(_on_boarded)
	boat.landed.connect(_on_landed)
	boat.sunk.connect(_on_sunk)
	boat.attacked.connect(_on_attacked)
	if boat is WarShip:
		(boat as WarShip).fired.connect(func(s: WarShip, _to: Vector2) -> void: game.play_sfx("epee", s.global_position, -4.0))
	if boat is FishingBoat:
		(boat as FishingBoat).unloaded.connect(_on_unloaded)
		(boat as FishingBoat).shoal_lost.connect(func(b: FishingBoat) -> void:
			game.notify(ToastStack.Category.HARVEST, "Plus de poisson dans les parages : la barque attend", b.position))
	boats.append(boat)
	return boat

## Une barque de pillards entre en scène (#230) ; SeaRaid lui dit où aller.
func add_raid_boat(pos: Vector2, camp: int = Unit.Faction.ENEMY) -> RaidBoat:
	var boat := RaidBoat.new()
	boat.faction = camp as Unit.Faction
	boat.position = pos
	game._units_container.add_child(boat)
	boat.landed.connect(_on_raid_landed)
	boat.sunk.connect(_on_raid_sunk)
	boat.attacked.connect(func(_b: Unit, _by: Unit) -> void: game._music_fight())
	boat.tree_exited.connect(func() -> void: raid_boats.erase(boat))
	raid_boats.append(boat)
	return boat

## À terre, les pillards marchent sur la Maison commune ; la barque repart.
func _on_raid_landed(boat: Boat, humans: Array[Human]) -> void:
	_storm_the_beach(humans)
	(boat as RaidBoat).leave()
	if not humans.is_empty():
		game.raid_landed(boat.position, humans.size())

func _storm_the_beach(humans: Array[Human]) -> void:
	for h: Human in humans:
		if game._town_center != null:
			h.raid(game._town_center.position)

func _on_raid_sunk(boat: Boat, saved: Array[Human], drowned: Array[Human]) -> void:
	raid_boats.erase(boat)
	_storm_the_beach(saved)
	game.play_sfx("vague", boat.global_position)
	if (boat as RaidBoat).leaving:
		return
	game.raid_boat_sunk(boat.position, saved.size(), drowned.size())

## Les bateaux de tous les camps, pour la mer elle-même (tsunami, orage) et
## pour le barreur (Helm).
func all_boats() -> Array[Boat]:
	var out: Array[Boat] = boats.duplicate()
	out.append_array(raid_boats)
	return out

func _on_boarded(boat: Boat, h: Human) -> void:
	game._selected_units.erase(h)
	if game._loading:
		return
	game.narrate("a_bord", {"bateau": boat.the_name(), "places": boat.capacity()}, h)

func _on_unloaded(boat: FishingBoat, _port: Port, amount: int) -> void:
	game._on_villager_collected(ResourceNode.Type.FOOD, amount)
	game.narrate("barque_dechargee", {"cale": boat.hold_size()}, boat)

func _on_landed(_boat: Boat, humans: Array[Human]) -> void:
	if not humans.is_empty():
		game.speak(humans[0], "debarque")

func _on_sunk(boat: Boat, saved: Array[Human], drowned: Array[Human]) -> void:
	boats.erase(boat)
	selected.erase(boat)
	game.tally["bateaux_perdus"] = int(game.tally.get("bateaux_perdus", 0)) + 1
	game.play_sfx("vague", boat.global_position)
	var text: String = "%s a coulé" % boat.the_name(true)
	if not drowned.is_empty():
		text += " : %d noyé%s" % [drowned.size(), "s" if drowned.size() > 1 else ""]
	elif not saved.is_empty():
		text += " : tout le monde a regagné la rive"
	game.notify(ToastStack.Category.ALERT, text, boat.position)
	game.narrate("naufrage", {"bateau": boat.the_name(), "sauves": saved.size(), "noyes": drowned.size(),
		"nage": roundi(Boat.SWIM_METRES)})

var _alert_at: float = -INF

func _on_attacked(boat: Unit, _attacker: Unit) -> void:
	if game._clock - _alert_at < 10.0:
		return
	_alert_at = game._clock
	game.notify(ToastStack.Category.ALERT, "%s est attaqué%s" % [(boat as Boat).the_name(true),
		"e" if boat.is_female() else ""], boat.position)

func _process(delta: float) -> void:
	for b: Variant in boats.duplicate():
		if not is_instance_valid(b) or (b as Boat).is_dead():
			boats.erase(b)
	_check_aground()
	Shoal.open = game.weather == null or game.weather.current != Weather.Kind.STORM
	_grow_in += delta
	if _grow_in >= 1.0:
		for s: Shoal in shoals:
			s.grow(_grow_in)
		_repair(_grow_in)
		_refloat(_grow_in)
		_storm(_grow_in)
		_grow_in = 0.0
	if panel != null:
		var shown: Array[Boat] = selected if game._selected_units.is_empty() else ([] as Array[Boat])
		panel.show_boats(shown)
		panel.position = game._left_column

## À quai d'un chantier naval, un bateau arrêté se répare, tant que les
## réserves paient. La dette de chaque ressource s'accumule jusqu'à une unité.
var _debt: Dictionary = {}

func _repair(seconds: float) -> void:
	for boat: Boat in boats:
		boat.repairing = false
		if boat._moving or boat.is_dead() or boat.health.hp >= boat.health.max_hp:
			continue
		var port: Port = _repair_port(boat)
		if port == null:
			continue
		var sheet: Dictionary = BuildingCatalog.sheet(port.type_id)
		var hp: float = minf(float(sheet.get("reparation_pv", 5.0)) * seconds, boat.health.max_hp - boat.health.hp)
		var cost: Dictionary = UnitStats.production_cost(boat.class_id)
		var short: bool = false
		for res: String in cost:
			short = short or game.stock(res) < 1
		if short:
			continue
		for res: String in cost:
			_debt[res] = float(_debt.get(res, 0.0)) \
				+ hp / boat.health.max_hp * float(cost[res]) * float(sheet.get("reparation_part", 0.5))
			var due: int = mini(floori(float(_debt[res])), game.stock(res))
			if due > 0:
				_debt[res] = float(_debt[res]) - due
				game.pay({res: due})
		boat.repairing = true
		boat.health.heal(hp)
		if boat.health.hp >= boat.health.max_hp:
			boat.repairing = false
			game.notify(ToastStack.Category.PRODUCTION, "%s est réparé%s" % [boat.the_name(true),
				"e" if boat.is_female() else ""], boat.position)

func _repair_port(boat: Boat) -> Port:
	for p: Port in ports():
		if p.repairs_boats() and p.quay != Vector2.INF and Echelle.ground_distance(boat.position, p.quay) <= QUAY_METRES \
				and basin_at(p.quay) == basin_at(boat.position):
			return p
	return null

# -------------------------------------------------------------------------------
# Le tsunami et l'orage (#229)
# -------------------------------------------------------------------------------
var _storm_time: float = 0.0
var _storm_told: bool = false

## Aux signes d'un tsunami, la mer se retire : les bateaux près de la côte
## frappée reposent sur le sable, et ne repartent qu'avec la vague.
func _check_aground() -> void:
	var dry: Dictionary = {}
	for ts: Tsunami in game.get_tsunamis():
		if ts.phase == Tsunami.Phase.SIGNS:
			for t: Vector2i in ts.bared:
				dry[t] = true
	for b: Boat in all_boats():
		var on: bool = not dry.is_empty() and dry.has(SaveGame.tile_of(b))
		if on and not b.aground and not b is RaidBoat:
			game.narrate("bateau_sable", {"bateau": b.the_name()}, null)
		b.aground = on or b.is_stranded()
	# là où l'eau s'est retirée, plus de poissons à voir
	for s: Shoal in shoals:
		s.visible = dry.is_empty() or not dry.has(SaveGame.tile_of(s))

## La vague frappe la côte : les bâtiments de la rive d'abord, sans digue pour
## les protéger ; puis les bateaux, d'autant plus qu'ils sont près du bord ;
## les bancs de la côte se vident.
func tsunami_struck(ts: Tsunami) -> void:
	for p: Port in all_ports():
		if p.is_ruined() or not p.built or not _in_path(ts, p.position):
			continue
		ts.touched[p.get_instance_id()] = true
		if p.is_own():
			ts.tally["ports"] = int(ts.tally["ports"]) + 1
		var dmg: float = game.tsunami_damage(p, ts.magnitude, 1.0) * Tsunami.num("rive", 1.5)
		dmg = ts.blow(dmg, p.health.hp)
		if dmg * p.destruction_coefficient() >= p.health.hp:
			p.collapse()
			if not p.is_own():
				continue
			ts.tally["detruits"] = int(ts.tally["detruits"]) + 1
		else:
			p.take_damage(dmg, null)
	for b: Boat in all_boats():
		var own: bool = not b is RaidBoat
		b.aground = b.is_stranded()
		if b.is_dead() or b.is_stranded() or not _in_path(ts, b.position):
			continue
		var from_shore: float = b.shore_metres()
		var share: float = tsunami_share(from_shore) * ts.magnitude
		if own:
			ts.tally["bateaux"] = int(ts.tally["bateaux"]) + 1
		b.beached = from_shore < Tsunami.num("bateau_large_metres", 30.0)
		b.take_damage(ts.blow(b.health.max_hp * share, b.health.hp), null)
		if b.is_dead():
			if own:
				ts.tally["bateaux_perdus"] = int(ts.tally["bateaux_perdus"]) + 1
		else:
			b.beached = false
			if not ts.gentle and from_shore <= Tsunami.num("bateau_cote_metres", 15.0) and _throw_ashore(b, ts.magnitude) and own:
				ts.tally["bateaux_echoues"] = int(ts.tally.get("bateaux_echoues", 0)) + 1
	for s: Shoal in shoals:
		if not s.offshore and _in_path(ts, s.position):
			s.scatter(Tsunami.num("banc_vide", 120.0), Tsunami.num("banc_retour", 1.5),
				Tsunami.num("banc_mois", 1.0) * GameClock.MONTH_SECONDS)

## La vague porte ce bateau dans les terres, tout droit depuis la mer, plus
## loin selon la force. Faux s'il n'y a pas de place où le poser.
func _throw_ashore(b: Boat, force: int) -> bool:
	var land: PathGrid = PathGrid.current
	if land == null:
		return false
	var c: Vector2i = land.nearest_free(PathGrid.cell_of(b.position), 96)
	if c.x < 0:
		return false
	var shore: Vector2 = PathGrid.cell_center(c)
	var inland: Vector2 = shore - b.position
	if inland.length_squared() < 1.0:
		return false
	var metres: float = Tsunami.num("bateau_jete", 2.0) + Tsunami.num("bateau_jete_par_magnitude", 2.0) * force
	var aim: Vector2 = shore + inland.normalized() * metres * Echelle.pixels_per_ground_metre(inland)
	var along: Vector2 = Vector2(-inland.y, inland.x).normalized()
	var beach: Vector2 = Vector2.INF
	for i in BEACH_TRIES:
		# 0, puis de part et d'autre, de plus en plus loin
		var side: float = ceilf(i / 2.0) * (1.0 if i % 2 == 1 else -1.0)
		c = land.nearest_free(PathGrid.cell_of(aim + along * side * BEACH_GAP), 32, PathGrid.cell_space(shore))
		if c.x >= 0 and _beach_is_free(PathGrid.cell_center(c)):
			beach = PathGrid.cell_center(c)
			break
	if beach == Vector2.INF:
		return false
	b.strand(beach, b.position)
	return true

## Aucun autre bateau échoué trop près de cette place.
func _beach_is_free(at: Vector2) -> bool:
	return not boats.any(func(o: Boat) -> bool: return o.is_stranded() and o.beach_point().distance_to(at) < BEACH_GAP * 0.8)

## L'eau partie, l'équipage d'un bateau échoué le pousse jusqu'à la mer.
func _refloat(seconds: float) -> void:
	for ts: Tsunami in game.get_tsunamis():
		if ts.phase == Tsunami.Phase.WAVE or ts.phase == Tsunami.Phase.STAY or ts.phase == Tsunami.Phase.EBB:
			return
	for b: Boat in boats:
		if not b.is_dead() and b.push_to_sea(seconds):
			game.notify(ToastStack.Category.PRODUCTION, "%s flotte de nouveau" % b.the_name(true), b.position)

## La part de ses PV qu'un bateau perd par point de force, à cette distance
## de la rive.
static func tsunami_share(metres: float) -> float:
	return remap(clampf(metres, Tsunami.num("bateau_cote_metres", 15.0), Tsunami.num("bateau_large_metres", 30.0)),
		Tsunami.num("bateau_cote_metres", 15.0), Tsunami.num("bateau_large_metres", 30.0),
		Tsunami.num("bateau_cote", 0.4), Tsunami.num("bateau_large", 0.05))

## Sur la mer (pas un lac), dans la largeur de la côte frappée.
func _in_path(ts: Tsunami, at: Vector2) -> bool:
	return ts.limit_at(IsoUtils.round_tile(IsoUtils.screen_to_tile(at))) >= 0.0 and _is_sea(basin_at(at))

## Vrai si ce point est sur la mer, pas sur un lac.
func is_at_sea(at: Vector2) -> bool:
	return _is_sea(basin_at(at))

func _is_sea(id: int) -> bool:
	if id <= 0 or basin_size(id) == 0:
		return false
	return game.plan != null and game.plan.is_sea(Vector2i(_basin_cells[id][0]) / PathGrid.CELLS_PER_TILE)

## Pendant l'orage, un bateau hors d'un quai souffre.
func _storm(seconds: float) -> void:
	if Shoal.open:
		_storm_told = false
		_storm_time = 0.0
		return
	var out: Array[Boat] = all_boats().filter(func(b: Boat) -> bool: return not b.is_dead() and b._quay_port() == null)
	if out.is_empty():
		return
	var own: Array[Boat] = out.filter(func(b: Boat) -> bool: return not b is RaidBoat)
	if not _storm_told and not own.is_empty():
		_storm_told = true
		game.narrate("orage_en_mer", {"bateau": own[0].the_name()})
	_storm_time += seconds
	var every: float = Weather.sea_storm_seconds()
	while _storm_time >= every:
		_storm_time -= every
		for b: Boat in out:
			if not b.is_dead():
				b.take_damage(1.0, null)

# -------------------------------------------------------------------------------
# Sélection
# -------------------------------------------------------------------------------
func build_panel(layer: Node) -> void:
	panel = BoatPanel.new()
	layer.add_child(panel)
	panel.disembark_requested.connect(func() -> void: land_selection())
	panel.quay_requested.connect(func() -> void: send_to_quay(selected.duplicate()))

func has_selection() -> bool:
	return not selected.is_empty()

func select(list: Array[Boat]) -> void:
	game._deselect_all()
	game._select_building(null)
	for b: Boat in list:
		if is_instance_valid(b) and not b.is_dead():
			b.set_selected(true)
			selected.append(b)
			if not b.tree_exiting.is_connected(_on_selected_gone):
				b.tree_exiting.connect(_on_selected_gone.bind(b))

## Un bateau retiré de la carte (celui de Kevin, à la fin d'une quête) quitte
## la sélection : la fiche et la consigne lisaient un bateau libéré.
func _on_selected_gone(boat: Boat) -> void:
	selected.erase(boat)
	if panel != null:
		panel.show_boats(selected.duplicate())

func deselect() -> void:
	for b: Variant in selected:
		if is_instance_valid(b):
			(b as Boat).set_selected(false)
	selected.clear()

## Le bateau du joueur sous ce point, le plus en avant.
## Pour embarquer (boarding), de deux bateaux sous le doigt, celui qui a de la
## place : une barque qui passe devant ne prend pas l'ordre.
func boat_at(world_pos: Vector2, boarding: bool = false) -> Boat:
	var size: float = game.TOUCH_MIN_PX if game._touch_mode else game.MOUSE_MIN_PX
	size /= maxf(0.01, get_viewport().get_canvas_transform().get_scale().x)
	var picked: Boat = null
	for b: Boat in boats:
		if not is_instance_valid(b) or not b.touch_test(world_pos, size):
			continue
		if picked == null or (boarding and b.has_room() and not picked.has_room()):
			picked = b
		elif b.position.y > picked.position.y and not (boarding and picked.has_room() and not b.has_room()):
			picked = b
	return picked

## Au rectangle : les bateaux dedans, quand il ne contient aucun personnage.
func select_in_rect(rect: Rect2, canvas: Transform2D) -> void:
	var list: Array[Boat] = []
	for b: Boat in boats:
		if is_instance_valid(b) and not b.is_dead() and rect.has_point(canvas * b.position):
			list.append(b)
	if not list.is_empty():
		select(list)

## Un tap, des bateaux sélectionnés : vrai s'il est pris en compte ici. Sur un
## autre des siens ou un bâtiment sans quai, la sélection change ; ailleurs,
## c'est un ordre, et la sélection se vide.
func handle_tap(world_pos: Vector2) -> bool:
	if selected.is_empty():
		return false
	var hit: Boat = boat_at(world_pos)
	if hit != null:
		var again: bool = selected.has(hit)
		if again:
			game._deselect_all()
		else:
			select([hit])
		return true
	if game._own_unit_at(world_pos) != null:
		return false
	var b: Building = game._building_at(world_pos)
	if b != null and b.is_own() and not b is Port:
		return false
	var ordered: Array[Boat] = selected.duplicate()
	order(world_pos)
	game._deselect_all()
	for o: Boat in ordered:
		if is_instance_valid(o):
			o.fade_order_ring()
	return true

## Les instructions du bas de l'écran, des bateaux sélectionnés.
func help_text(tap: String) -> String:
	var who: String = selected[0].get_class_label() if selected.size() == 1 else "%d bateaux" % selected.size()
	if not selected.any(func(b: Boat) -> bool: return b.has_crew()):
		return "%s · Personne à bord : sélectionnez des habitants, puis visez le bateau · %s ailleurs : désélectionner" % [who, tap]
	return "%s · %s : naviguer sur l'eau, rentrer au port, ou débarquer à terre" % [who,
		"Tap" if game._touch_mode else "Clic droit"]

# -------------------------------------------------------------------------------
# Les ordres
# -------------------------------------------------------------------------------
## Clic droit, des bateaux sélectionnés : sur l'eau, ils y vont ; sur un port,
## ils rejoignent son quai ; sur la terre, ils accostent au plus près et
## débarquent leur monde.
func order(world_pos: Vector2) -> void:
	var able: Array[Boat] = _able(selected)
	if able.is_empty():
		return
	var b: Building = game._building_at(world_pos)
	if _order_attack(able, world_pos, b):
		return
	if b is Port and b.is_own() and (b as Port).is_open():
		send_to_quay(able, b as Port)
	elif _order_fishing(able, world_pos):
		_reply(able, "ordre_filet")
	elif game.is_water_at(world_pos):
		_send(able, world_pos)
		_reply(able, "ordre_mer")
	else:
		_land_at(able, world_pos)

## Un ennemi ou son bâtiment visé : les navires de guerre l'attaquent. Vrai si
## l'ordre visait un ennemi et qu'un navire de guerre est là pour l'entendre.
func _order_attack(list: Array[Boat], world_pos: Vector2, b: Building) -> bool:
	var ships: Array[Boat] = list.filter(func(s: Boat) -> bool: return s is WarShip)
	if ships.is_empty():
		return false
	var foe: Unit = game._hostile_unit_at(world_pos)
	var siege: bool = foe == null and b != null and not b.is_own() and not b.is_ruined()
	if foe == null and not siege:
		return false
	var going: Array[Boat] = []
	for s: Boat in ships:
		if (s.attack_building(b) if siege else s.attack(foe)):
			going.append(s)
	if going.is_empty():
		game.notify(ToastStack.Category.REFUSAL, "Trop loin de l'eau pour un navire", world_pos)
		return true
	if foe != null:
		foe.mark_as_target()
	_reply(going, "ordre_abordage")
	return true

## Un banc visé : les barques vont le pêcher, les autres bateaux y vont. Faux
## si aucune barque n'est dans la sélection, ou s'il n'y a pas de banc ici.
func _order_fishing(list: Array[Boat], world_pos: Vector2) -> bool:
	var node := game._find_resource_at(world_pos) as Shoal
	if node == null or not list.any(func(b: Boat) -> bool: return b is FishingBoat):
		return false
	var others: Array[Boat] = []
	for b: Boat in list:
		if not (b is FishingBoat and (b as FishingBoat).go_fish(node)):
			others.append(b)
	if not others.is_empty():
		_send(others, world_pos)
	return true

## Ceux qui peuvent partir ; un toast si aucun n'a d'équipage.
func _able(list: Array[Boat]) -> Array[Boat]:
	var out: Array[Boat] = []
	for b: Boat in list:
		if is_instance_valid(b) and b.can_sail():
			out.append(b)
	if out.is_empty() and not list.is_empty():
		if list[0].has_crew():
			game.notify(ToastStack.Category.REFUSAL, MSG_STRANDED if list[0].is_stranded() else MSG_AGROUND, list[0].position)
			return out
		game.notify(ToastStack.Category.REFUSAL, MSG_NO_CREW, list[0].position)
		game.narrate("bateau_vide", {"bateau": list[0].the_name()})
	return out

func _reply(list: Array[Boat], kind: String) -> void:
	for b: Boat in list:
		if game.speak(b, kind) != null:
			return

## Chacun à sa place autour du point visé, coque contre coque.
func _send(list: Array[Boat], world_pos: Vector2) -> void:
	var spots: Array[Vector2] = [Vector2.ZERO]
	for r in range(1, 4):
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) == r:
					spots.append(Vector2(dx, dy) * SPACING)
	var i: int = 0
	var aim: Vector2 = IsoUtils.screen_to_tile(world_pos)
	for b: Boat in list:
		var goal: Vector2 = world_pos
		while i < spots.size():
			var t: Vector2 = aim + spots[i]
			i += 1
			var p: Vector2 = IsoUtils.tile_to_screen(t.x, t.y)
			if i == 1 or basin_of(PathGrid.cell_of(p)) == basin_at(b.position):
				goal = p
				break
		b.order_move(goal)

## Accoster au plus près de ce point à terre et débarquer.
func _land_at(list: Array[Boat], world_pos: Vector2) -> void:
	_send(list, world_pos)
	for b: Boat in list:
		b.landing_goal = PathGrid.current.dry_point(world_pos, b.position)
	_reply(list, "ordre_debarquer")

## « Débarquer » : sur la rive la plus proche de chacun.
func land_selection() -> void:
	for b: Boat in selected.duplicate():
		if not b.has_crew():
			continue
		if b.is_ashore():
			b.disembark()
			continue
		var shore: Vector2 = b.shore_point()
		b.order_move(shore)
		b.landing_goal = shore

## Au quai de ce port, ou du plus proche qui convient.
func send_to_quay(list: Array[Boat], port: Port = null) -> void:
	for b: Boat in _able(list):
		var to: Port = port if port != null and basin_at(port.quay) == basin_at(b.position) else nearest_port(b.position)
		if to == null:
			game.notify(ToastStack.Category.REFUSAL, "Aucun port sur ce plan d'eau", b.position)
			continue
		b.order_move(berth_for(to, b))
		b.home = to
	_reply(list, "ordre_mer")

## Des habitants montent à bord de ce bateau : ils le rejoignent sur la
## rive ; s'il est au large avec un équipage, il vient les chercher. Renvoie
## ceux qui y vont.
func order_board(boat: Boat, units: Array[Human]) -> Array[Human]:
	var going: Array[Human] = []
	var room: int = boat.room_left() - _on_their_way(boat, units)
	var fit: Array[Human] = units.filter(func(h: Human) -> bool: return is_instance_valid(h) and boat.admits(h.class_id))
	if fit.is_empty():
		game.notify(ToastStack.Category.REFUSAL, boat.refusal_text(), boat.position)
		return going
	if room <= 0:
		game.notify(ToastStack.Category.REFUSAL, MSG_BOAT_FULL % boat.capacity(), boat.position)
		return going
	var spot: Vector2 = boat.shore_point(fit[0].position)
	if boat._moving or not boat.is_ashore() or not _can_walk(fit[0].position, spot):
		if not boat.has_crew():
			game.notify(ToastStack.Category.REFUSAL, MSG_NO_WALK, boat.position)
			return going
		var meet: Vector2 = water_point(fit[0].position, boat.position)
		var c: Vector2i = PathGrid.current.nearest_free(PathGrid.cell_of(meet), 96, PathGrid.cell_space(fit[0].position))
		spot = PathGrid.cell_center(c)
		if not _can_walk(fit[0].position, spot):
			game.notify(ToastStack.Category.REFUSAL, MSG_NO_WALK, boat.position)
			return going
		boat.fetch(meet)
	for h: Human in fit:
		if going.size() >= room:
			break
		if h.go_board(boat, spot):
			going.append(h)
	if going.size() < fit.size():
		game.notify(ToastStack.Category.REFUSAL, MSG_BOAT_FULL % boat.capacity(), boat.position)
	if not going.is_empty():
		game._order_reply("ordre_embarquer", going)
	return going

func _on_their_way(boat: Boat, except: Array[Human]) -> int:
	var n: int = 0
	for h: Human in game._villagers:
		if is_instance_valid(h) and h.get_boat_target() == boat and not except.has(h):
			n += 1
	return n

## Peut-on aller à pied d'ici à là ?
func _can_walk(from: Vector2, to: Vector2) -> bool:
	var land: PathGrid = PathGrid.current
	if land == null:
		return true
	land.find_path(from, to)
	return not land.last_failed

# -------------------------------------------------------------------------------
# Sauvegarde
# -------------------------------------------------------------------------------
func to_dict() -> Dictionary:
	var list: Array = []
	for b: Boat in boats:
		if is_instance_valid(b) and not b.is_dead():
			list.append(b.to_dict())
	var raiders: Array = []
	for b: RaidBoat in sailing_raid_boats():
		raiders.append(b.to_dict())
	return {"bateaux": list, "raids": raiders, "bancs": shoals.map(func(s: Shoal) -> Dictionary: return s.to_dict())}

## Les barques de pillards encore à flot, dans l'ordre de la sauvegarde.
func sailing_raid_boats() -> Array[RaidBoat]:
	return raid_boats.filter(func(b: Variant) -> bool: return is_instance_valid(b) and not b is HeronBoat and not (b as RaidBoat).is_dead())

## Le rang de ce bateau dans la sauvegarde, pour y remettre ses occupants.
func index_of(boat: Boat) -> int:
	var i: int = 0
	for b: Boat in boats:
		if not is_instance_valid(b) or b.is_dead():
			continue
		if b == boat:
			return i
		i += 1
	return -1

func load_dict(d: Dictionary) -> void:
	for e: Variant in d.get("bancs", []):
		var s: Shoal = shoal_on(SaveGame.to_vi((e as Dictionary).get("t"))) if e is Dictionary else null
		if s != null:
			s.load_dict(e)
	for e: Variant in d.get("bateaux", []):
		if not e is Dictionary or not Boat.is_boat_class(str((e as Dictionary).get("classe", ""))):
			continue
		var boat: Boat = add_boat(str(e["classe"]), SaveGame.to_v2(e.get("p")))
		boat.load_dict(e)
		boat.home = port_on(SaveGame.to_vi(e.get("port")))
	for e: Variant in d.get("raids", []):
		if e is Dictionary:
			add_raid_boat(SaveGame.to_v2(e.get("p"))).load_dict(e)
