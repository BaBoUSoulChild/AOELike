extends RefCounted

class_name SeaRaid

## Un raid par la mer (#230) : où il débarque, d'où il vient, et ses barques.
## Les vagues de la Survie (Raids) et les attaques du camp (EnemyCamp) s'en
## servent ; `launch` suffit pour en lancer un d'ailleurs.
##
## La plage : libre, sur la terre du village, d'où l'on marche jusqu'à la Maison
## commune ; près d'un port du joueur s'il en a un sur la mer, sinon la côte la
## plus proche du village. Réglages : resources/vagues.cfg, section [mer].

## Combien de plages on essaie avant de se contenter de la première.
const TRIES: int = 6
## L'écart entre deux barques d'un même raid, en tuiles.
const GAP: float = 3.6

static func num(key: String, fallback: float) -> float:
	return float(Waves.cfg().get_value("mer", key, fallback))

## Un point de la plage où débarquer, ou INF : pas de mer, ou pas de plage.
static func find_landing(game: Node, rng: RandomNumberGenerator) -> Vector2:
	var tc: Node2D = game._town_center
	if game.plan == null or game.plan.sea_side < 0 or PathGrid.sea == null or tc == null:
		return Vector2.INF
	var spots: Array[Vector2] = _beaches(game, tc.position)
	if spots.is_empty():
		return Vector2.INF
	var pool: Array[Vector2] = _near_a_port(game, spots, rng)
	if pool.is_empty():
		var nearest: float = INF
		for p: Vector2 in spots:
			nearest = minf(nearest, Echelle.ground_distance(p, tc.position))
		pool.assign(spots.filter(func(p: Vector2) -> bool:
			return Echelle.ground_distance(p, tc.position) <= nearest + num("etendue", 45.0)))
	var first: Vector2 = Vector2.INF
	for k in TRIES:
		var p: Vector2 = pool[rng.randi_range(0, pool.size() - 1)]
		if first == Vector2.INF:
			first = p
		game.path_grid.find_path(p, tc.position, true)
		if not game.path_grid.last_failed:
			return p
	return first

## Toutes les plages de la mer où l'on peut mettre pied à terre.
static func _beaches(game: Node, village: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var land: PathGrid = game.path_grid
	# le long de la côte seulement : lire toute la carte se sentirait en jeu
	for along in range(1, (game.MAP_W if game.plan.sea_side % 2 == 1 else game.MAP_H) - 1):
		var depth: int = floori(game.plan.coast_depth(along))
		for off in range(-1, 3):
			var t: Vector2i = game.plan.at_sea(along, depth + off)
			if not IsoUtils.in_bounds(t, Vector2i(game.MAP_W, game.MAP_H)) or game.plan.is_water(t) or game.plan.on_island(t) \
					or game._occupied_tiles.has(t) or game._fault_tiles.has(t):
				continue
			var wet: bool = false
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				wet = wet or (game.plan.is_water(t + d) and game.plan.is_sea(t + d))
			var p: Vector2 = IsoUtils.tile_to_screen(t.x, t.y)
			if not wet or land.is_blocked_at(p) or land.sundered(p, village) \
					or Echelle.ground_distance(p, village) < num("village_min", 40.0):
				continue
			# une barque doit pouvoir s'en approcher
			if Echelle.ground_distance(p, PathGrid.cell_center(PathGrid.sea.nearest_free(PathGrid.cell_of(p)))) <= Boat.BOARD_METRES:
				out.append(p)
	return out

## Celles qui sont à bonne distance d'un port du joueur sur la mer : assez
## près pour le menacer, assez loin pour qu'on les voie débarquer.
static func _near_a_port(game: Node, spots: Array[Vector2], rng: RandomNumberGenerator) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var ports: Array[Port] = game.marine.ports().filter(func(p: Port) -> bool:
		return p.is_open() and p.quay != Vector2.INF and game.marine.is_at_sea(p.quay))
	if ports.is_empty():
		return out
	var port: Port = ports[rng.randi_range(0, ports.size() - 1)]
	for p: Vector2 in spots:
		var d: float = Echelle.ground_distance(p, port.position)
		if d >= num("port_min", 18.0) and d <= num("port_max", 45.0):
			out.append(p)
	return out

## Le large, d'où viennent les barques : au bord de la carte, à peu près à
## `large` mètres de la plage.
static func find_offing(game: Node, landing: Vector2, rng: RandomNumberGenerator) -> Vector2:
	var best: Vector2 = Marine.water_point_near(landing)
	var best_gap: float = INF
	var want: float = num("large", 75.0)
	for y in game.MAP_H:
		for x in game.MAP_W:
			var t := Vector2i(x, y)
			if game.plan.edge_distance(t, game.plan.sea_side) != 1 or not game.plan.is_sea(t):
				continue
			var p: Vector2 = IsoUtils.tile_to_screen(x, y)
			if PathGrid.sea.is_blocked_at(p) or game.marine.basin_at(p) != game.marine.basin_at(landing):
				continue
			var gap: float = absf(Echelle.ground_distance(p, landing) - want) + rng.randf() * 4.0
			if gap < best_gap:
				best_gap = gap
				best = p
	return best

## Le raid part : ses barques, serrées autour de `from`, font voile vers la
## plage. À terre, ses hommes marcheront sur la Maison commune. Renvoie les
## hommes, déjà à bord.
static func launch(game: Node, comp: Dictionary, from: Vector2, landing: Vector2, camp: int = Unit.Faction.ENEMY) -> Array[Human]:
	var out: Array[Human] = []
	var classes: Array[String] = []
	for class_id: String in ["chevalier", "soldat", "pillard", "archer"]:
		for n in int(comp.get(class_id, 0)):
			classes.append(class_id)
	var room: int = int(UnitStats.class_sheet("barque_pillards").get("a_bord", 6))
	var count: int = ceili(classes.size() / float(room))
	var line: Vector2 = IsoUtils.screen_to_tile(landing - from).orthogonal().normalized()
	for k in count:
		var side: Vector2 = line * GAP * (k - (count - 1) / 2.0)
		var shift: Vector2 = IsoUtils.tile_to_screen(side.x, side.y)
		var start: Vector2 = Marine.water_point(from + shift, from)
		var boat: RaidBoat = game.marine.add_raid_boat(start, camp)
		# les hommes répartis également entre les barques
		for i in range(k, classes.size(), count):
			var u: Human = game.spawn_foe(classes[i], start, camp)
			u.enter_boat(boat)
			out.append(u)
		boat.sail_to(PathGrid.current.dry_point(landing + shift, landing), start)
	return out
