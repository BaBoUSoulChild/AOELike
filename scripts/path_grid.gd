extends RefCounted

class_name PathGrid

## La recherche de chemin (#131). Le sol est découpé en cases de 1,5 m (deux
## par côté de tuile) ; une case est « pleine » sous un bâtiment, un arbre,
## un rocher ou une grotte. Pour aller quelque part, un personnage demande
## un chemin à la grille (A*, AStarGrid2D de Godot) : une suite de points
## qui contourne les obstacles, lissée pour ne garder que les virages.
##
## Les cases se comptent dans l'espace des tuiles (le sol vu de dessus) : un
## pas en diagonale y vaut bien 1,41 case, quelle que soit la direction à
## l'écran.
##
## - Une destination dans une case pleine (l'arbre que l'on coupe, le
##   Maison commune où l'on dépose) est ramenée à la case libre la plus proche ;
##   le dernier bout se fait en ligne droite.
## - Les chemins sont gardés en cache tant qu'aucune case ne se remplit :
##   les allers et retours des récolteurs ne coûtent presque rien.
## - Une case qui se libère (arbre abattu) ne rend aucun chemin faux : il est
##   seulement un peu moins court. Une case qui se remplit (bâtiment posé)
##   change `blocked_version` : chacun recalcule son chemin.

## La grille de la partie en cours.
static var current: PathGrid = null

## Cases par côté de tuile (une tuile fait 3 m : des cases de 1,5 m).
const CELLS_PER_TILE: int = 2
## Rayon, en cases, où l'on cherche une case libre autour d'une destination
## pleine.
const SNAP_RADIUS: int = 16
## Taille du cache des chemins.
const CACHE_MAX: int = 512
## Marge, en cases, gardée entre un chemin lissé et les obstacles (le corps
## d'un personnage fait environ 0,7 m de large).
const CLEARANCE: float = 0.3

var astar := AStarGrid2D.new()
var size: Vector2i = Vector2i.ZERO
## Combien d'obstacles couvrent chaque case (un arbre sous un bâtiment…).
var _count := PackedByteArray()
## Augmente quand une case se remplit : les chemins gardés deviennent faux.
var blocked_version: int = 0
## Augmente à chaque changement (remplie ou libérée).
var version: int = 0
var _cache: Dictionary = {}
var _cache_version: int = -1
## Statistiques (tests, mesure) : chemins calculés, et servis par le cache.
var computed: int = 0
var cached: int = 0
## Vrai si la dernière demande n'a trouvé aucun chemin (passage bouché).
var last_failed: bool = false

func setup(map_w: int, map_h: int) -> void:
	size = Vector2i(map_w, map_h) * CELLS_PER_TILE
	astar.region = Rect2i(Vector2i.ZERO, size)
	astar.cell_size = Vector2.ONE
	# pas de coin coupé entre deux obstacles qui se touchent par un angle
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()
	_count.resize(size.x * size.y)
	_count.fill(0)
	_water.resize(size.x * size.y)
	_water.fill(0)

# --- L'eau (#73) ----------------------------------------------------------------
## Les cases d'eau (la mer, les lacs) : bouchées pour toujours. Un ordre
## donné dans l'eau s'arrête sur la rive.
var _water := PackedByteArray()

## Ces tuiles sont de l'eau : leurs cases sont bouchées.
func mark_water(tiles: Array[Vector2i]) -> void:
	var cells: Array[Vector2i] = []
	for t: Vector2i in tiles:
		for c: Vector2i in tile_cells(t):
			if in_bounds(c):
				_water[c.y * size.x + c.x] = 1
				cells.append(c)
	block_cells(cells, 1)

func is_water_cell(c: Vector2i) -> bool:
	return in_bounds(c) and _water[c.y * size.x + c.x] == 1

## Un point sur la terre ferme : celui-ci, ou, s'il est dans l'eau, le
## centre de la case libre la plus proche (vers `from`).
func dry_point(p: Vector2, from: Vector2) -> Vector2:
	var c: Vector2i = cell_of(p)
	if not is_water_cell(c):
		return p
	var k: Vector2i = nearest_free(c, 96, cell_space(from))
	return cell_center(k) if k.x >= 0 else from

# --- Coordonnées ---------------------------------------------------------------
## Case (non bornée) qui contient ce point de l'écran.
static func cell_of(world_pos: Vector2) -> Vector2i:
	var t: Vector2 = (IsoUtils.screen_to_tile(world_pos) + Vector2(0.5, 0.5)) * CELLS_PER_TILE
	return Vector2i(floori(t.x), floori(t.y))

## Position flottante dans l'espace des cases.
static func cell_space(world_pos: Vector2) -> Vector2:
	return (IsoUtils.screen_to_tile(world_pos) + Vector2(0.5, 0.5)) * CELLS_PER_TILE

## Le centre d'une case, à l'écran.
static func cell_center(c: Vector2i) -> Vector2:
	return from_cell_space(Vector2(c) + Vector2(0.5, 0.5))

static func from_cell_space(p: Vector2) -> Vector2:
	var t: Vector2 = p / CELLS_PER_TILE - Vector2(0.5, 0.5)
	return IsoUtils.tile_to_screen(t.x, t.y)

## Les cases d'une tuile.
static func tile_cells(tile: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dx in CELLS_PER_TILE:
		for dy in CELLS_PER_TILE:
			out.append(tile * CELLS_PER_TILE + Vector2i(dx, dy))
	return out

func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < size.x and c.y < size.y

func is_solid(c: Vector2i) -> bool:
	return not in_bounds(c) or astar.is_point_solid(c)

## Vrai si ce point de l'écran est sur une case pleine (ou hors de la carte).
func is_blocked_at(world_pos: Vector2) -> bool:
	return is_solid(cell_of(world_pos))

# --- Obstacles -----------------------------------------------------------------
## Ajoute (+1) ou retire (-1) un obstacle sur ces cases.
func block_cells(cells: Array[Vector2i], delta: int) -> void:
	var filled: bool = false
	for c: Vector2i in cells:
		if not in_bounds(c):
			continue
		var i: int = c.y * size.x + c.x
		var was: int = _count[i]
		var now: int = clampi(was + delta, 0, 255)
		_count[i] = now
		if (was == 0) != (now == 0):
			astar.set_point_solid(c, now > 0)
			if now > 0:
				filled = true
	version += 1
	if filled:
		blocked_version += 1

## Toutes les cases de ces tuiles.
func block_tiles(tiles: Array[Vector2i], delta: int) -> void:
	var cells: Array[Vector2i] = []
	for t: Vector2i in tiles:
		cells.append_array(tile_cells(t))
	block_cells(cells, delta)

func solid_count() -> int:
	var n: int = 0
	for v: int in _count:
		if v > 0:
			n += 1
	return n

# --- Chemins -------------------------------------------------------------------
## La case libre la plus proche de `c` (par anneaux), ou (-1, -1). Avec
## `toward`, on regarde aussi les deux anneaux suivants et l'on garde celle
## qui fait le plus court détour vers ce point : on arrive à un bâtiment par
## sa face, sans en faire le tour.
func nearest_free(c: Vector2i, radius: int = SNAP_RADIUS, toward: Vector2 = Vector2.INF) -> Vector2i:
	var cc: Vector2i = c.clamp(Vector2i.ZERO, size - Vector2i.ONE)
	if not is_solid(cc):
		return cc
	var best := Vector2i(-1, -1)
	var best_d: float = INF
	var last_ring: int = radius
	for r in range(1, radius + 1):
		if r > last_ring:
			break
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var k: Vector2i = cc + Vector2i(dx, dy)
				if is_solid(k):
					continue
				var d: float = Vector2(k - c).length()
				if toward != Vector2.INF:
					d += (Vector2(k) + Vector2(0.5, 0.5)).distance_to(toward)
				if d < best_d:
					best_d = d
					best = k
		if best.x >= 0 and last_ring == radius:
			last_ring = r + (2 if toward != Vector2.INF else 0)
	return best

## Le chemin de `from` à `to`, en points de l'écran : les virages seulement,
## le dernier point étant `to` lui-même. Vide si la ligne droite est libre
## (ou s'il n'y a pas de chemin : on tente alors la ligne droite).
func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	last_failed = false
	var a: Vector2i = nearest_free(cell_of(from), SNAP_RADIUS, cell_space(to))
	var b: Vector2i = nearest_free(cell_of(to), SNAP_RADIUS, cell_space(from))
	if a.x < 0 or b.x < 0 or a == b:
		return PackedVector2Array()
	# une arrivée dans une case pleine (l'arbre, le dépôt) se juge depuis la
	# case libre la plus proche : le dernier pas se fait en ligne droite
	var from_c: Vector2 = cell_space(from)
	var to_c: Vector2 = cell_space(to) if not is_solid(cell_of(to)) else Vector2(b) + Vector2(0.5, 0.5)
	if line_clear(from_c, to_c):
		return PackedVector2Array()
	if _cache_version != blocked_version:
		_cache.clear()
		_cache_version = blocked_version
	var key := Vector4i(a.x, a.y, b.x, b.y)
	var cells: PackedVector2Array
	if _cache.has(key):
		cached += 1
		cells = _cache[key]
	else:
		computed += 1
		cells = _smooth(astar.get_id_path(a, b))
		if _cache.size() >= CACHE_MAX:
			_cache.clear()
		_cache[key] = cells
	var out := PackedVector2Array()
	if cells.is_empty():
		last_failed = true
		return out
	# le premier virage visible depuis le départ réel, et le dernier d'où
	# l'on voit l'arrivée réelle
	var start: int = 0
	while start + 1 < cells.size() and line_clear(from_c, cells[start + 1]):
		start += 1
	var end: int = cells.size() - 1
	while end - 1 > start and line_clear(cells[end - 1], to_c):
		end -= 1
	for i in range(start, end + 1):
		out.append(from_cell_space(cells[i]))
	out.append(to)
	return out

## Longueur au sol d'un chemin (en mètres), depuis `from`.
static func length_metres(from: Vector2, path: PackedVector2Array) -> float:
	var total: float = 0.0
	var prev: Vector2 = from
	for p: Vector2 in path:
		total += Echelle.ground_distance(prev, p)
		prev = p
	return total

## Garde seulement les virages d'un chemin de cases : de chaque point, on
## saute au plus loin que l'on voit en ligne droite (avec une marge).
func _smooth(ids: Array[Vector2i]) -> PackedVector2Array:
	var out := PackedVector2Array()
	if ids.is_empty():
		return out
	var pts: Array[Vector2] = []
	for c: Vector2i in ids:
		pts.append(Vector2(c) + Vector2(0.5, 0.5))
	out.append(pts[0])
	var anchor: int = 0
	var i: int = 1
	while i < pts.size():
		if not line_clear(pts[anchor], pts[i]):
			anchor = i - 1
			out.append(pts[anchor])
		i += 1
	out.append(pts[pts.size() - 1])
	return out

## Vrai si l'on va de a à b (dans l'espace des cases) sans toucher une case
## pleine, avec une marge de CLEARANCE de chaque côté. Avec `leaving`, un
## départ posé sur un obstacle (un sanglier au pied de son arbre) ne compte
## pas : seul ce qui suit sa sortie doit être libre.
func line_clear(a: Vector2, b: Vector2, leaving: bool = false) -> bool:
	var d: Vector2 = b - a
	var length: float = d.length()
	if length < 0.001:
		return leaving or not is_solid(Vector2i(floori(a.x), floori(a.y)))
	var side: Vector2 = Vector2(-d.y, d.x) / length * CLEARANCE
	var steps: int = ceili(length / 0.25)
	var outside: bool = not leaving
	for k in steps + 1:
		var p: Vector2 = a + d * (float(k) / steps)
		var hit: bool = false
		for q: Vector2 in [p, p + side, p - side]:
			if is_solid(Vector2i(floori(q.x), floori(q.y))):
				hit = true
				break
		if hit and outside:
			return false
		if not hit:
			outside = true
	return true
