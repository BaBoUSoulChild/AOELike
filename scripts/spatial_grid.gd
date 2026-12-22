extends RefCounted

class_name SpatialGrid

## Index spatial en cases (#130) : la carte est découpée en carrés de
## CELL_TILES tuiles de côté, et chaque objet est rangé dans la case qui
## contient son pied. Pour trouver « la ressource la plus proche » ou « ce
## qui est à l'écran », on ne regarde que les cases voisines au lieu de
## parcourir toute la liste : sur une carte de 192 × 192 tuiles, des
## milliers d'arbres, on n'en examine plus que quelques dizaines.
##
## Les cases se comptent dans l'espace des tuiles (le sol), pas en pixels :
## une distance en tuiles s'y lit directement.

## Côté d'une case, en tuiles (24 m).
const CELL_TILES: float = 8.0

var _cells: Dictionary = {}
## Case de chaque objet rangé, pour le retirer ou le déplacer.
var _where: Dictionary = {}
## Prévenu quand un objet entre dans une case (OffscreenCuller).
var on_add: Callable = Callable()
## Change dès qu'un objet arrive, part ou se déplace : ce qu'on a calculé sur
## l'index reste vrai tant que ce nombre est le même.
var version: int = 0

## Case qui contient ce point de l'écran.
static func cell_of(world_pos: Vector2) -> Vector2i:
	var t: Vector2 = IsoUtils.screen_to_tile(world_pos) + Vector2(0.5, 0.5)
	return Vector2i(floori(t.x / CELL_TILES), floori(t.y / CELL_TILES))

func size() -> int:
	return _where.size()

func has(obj: Object) -> bool:
	return _where.has(obj)

## Range l'objet à sa position (ou le déplace s'il y est déjà).
func add(obj: Node2D) -> void:
	version += 1
	var c: Vector2i = cell_of(obj.position)
	if _where.has(obj):
		if _where[obj] == c:
			return
		remove(obj)
	if not _cells.has(c):
		_cells[c] = []
	(_cells[c] as Array).append(obj)
	_where[obj] = c
	if on_add.is_valid():
		on_add.call(obj)

## Un objet qui bouge : il change de case s'il le faut.
func update(obj: Node2D) -> void:
	add(obj)

func remove(obj: Object) -> void:
	version += 1
	if not _where.has(obj):
		return
	var c: Vector2i = _where[obj]
	_where.erase(obj)
	var list: Array = _cells.get(c, [])
	list.erase(obj)
	if list.is_empty():
		_cells.erase(c)

func clear() -> void:
	version += 1
	_cells.clear()
	_where.clear()

## Les objets des cases qui touchent le cercle de `radius_tiles` tuiles autour
## de `world_pos` (au sol). C'est un tri grossier : à l'appelant de mesurer
## la vraie distance.
func near(world_pos: Vector2, radius_tiles: float) -> Array:
	var t: Vector2 = IsoUtils.screen_to_tile(world_pos) + Vector2(0.5, 0.5)
	var lo := Vector2i(floori((t.x - radius_tiles) / CELL_TILES), floori((t.y - radius_tiles) / CELL_TILES))
	var hi := Vector2i(floori((t.x + radius_tiles) / CELL_TILES), floori((t.y + radius_tiles) / CELL_TILES))
	return _collect(lo, hi)

## Les objets des cases qui touchent ce rectangle de l'écran (la vue de la
## caméra, par exemple). Un losange de tuiles couvre le rectangle.
func in_rect(rect: Rect2) -> Array:
	var r: Rect2i = cell_range(rect)
	return _collect(r.position, r.end)

## Les cases (de la première à la dernière, comprises) du losange de tuiles qui
## couvre ce rectangle de l'écran.
static func cell_range(rect: Rect2) -> Rect2i:
	var corners: Array[Vector2] = [rect.position, rect.end,
		Vector2(rect.position.x, rect.end.y), Vector2(rect.end.x, rect.position.y)]
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p: Vector2 in corners:
		var t: Vector2 = IsoUtils.screen_to_tile(p) + Vector2(0.5, 0.5)
		lo = Vector2(minf(lo.x, t.x), minf(lo.y, t.y))
		hi = Vector2(maxf(hi.x, t.x), maxf(hi.y, t.y))
	var first := Vector2i(floori(lo.x / CELL_TILES), floori(lo.y / CELL_TILES))
	var last := Vector2i(floori(hi.x / CELL_TILES), floori(hi.y / CELL_TILES))
	return Rect2i(first, last - first)

## Le rectangle de l'écran qui contient toute la case (un losange).
static func cell_rect(c: Vector2i) -> Rect2:
	var a: Vector2 = Vector2(c) * CELL_TILES - Vector2(0.5, 0.5)
	var b: Vector2 = a + Vector2(CELL_TILES, CELL_TILES)
	var top: Vector2 = IsoUtils.tile_to_screen(a.x, a.y)
	var bottom: Vector2 = IsoUtils.tile_to_screen(b.x, b.y)
	var left: float = IsoUtils.tile_to_screen(a.x, b.y).x
	var right: float = IsoUtils.tile_to_screen(b.x, a.y).x
	return Rect2(left, top.y, right - left, bottom.y - top.y)

## Les cases occupées, et ce que contient une case.
func cells() -> Array:
	return _cells.keys()

func objects_in(cell: Vector2i) -> Array:
	return _cells.get(cell, [])

## L'objet le plus proche de `world_pos` (distance au sol, en tuiles) qui
## passe le filtre, à `max_tiles` au plus ; null sinon. On fouille les cases
## par anneaux de plus en plus larges et l'on s'arrête dès qu'un anneau ne
## peut plus rien offrir de plus proche.
func nearest(world_pos: Vector2, max_tiles: float, accept: Callable = Callable()) -> Object:
	var t: Vector2 = IsoUtils.screen_to_tile(world_pos) + Vector2(0.5, 0.5)
	var home := Vector2i(floori(t.x / CELL_TILES), floori(t.y / CELL_TILES))
	var best: Object = null
	var best_d: float = max_tiles
	var max_ring: int = ceili(max_tiles / CELL_TILES) + 1
	for ring in range(0, max_ring + 1):
		# tout ce qui est dans l'anneau `ring` est à plus de (ring - 1) cases
		if best != null and float(ring - 1) * CELL_TILES > best_d:
			break
		for c: Vector2i in _ring(home, ring):
			for obj: Variant in _cells.get(c, []):
				if not is_instance_valid(obj):
					continue
				var d: float = IsoUtils.screen_to_tile((obj as Node2D).position - world_pos).length()
				if d <= best_d and (not accept.is_valid() or accept.call(obj)):
					best_d = d
					best = obj
	return best

func _ring(home: Vector2i, r: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if r == 0:
		out.append(home)
		return out
	for dx in range(-r, r + 1):
		out.append(home + Vector2i(dx, -r))
		out.append(home + Vector2i(dx, r))
	for dy in range(-r + 1, r):
		out.append(home + Vector2i(-r, dy))
		out.append(home + Vector2i(r, dy))
	return out

func _collect(lo: Vector2i, hi: Vector2i) -> Array:
	var out: Array = []
	# peu d'objets : parcourir les cases occupées coûte moins que la zone
	if _cells.size() < (hi.x - lo.x + 1) * (hi.y - lo.y + 1):
		for c: Vector2i in _cells:
			if c.x >= lo.x and c.x <= hi.x and c.y >= lo.y and c.y <= hi.y:
				out.append_array(_cells[c])
		return out
	for cx in range(lo.x, hi.x + 1):
		for cy in range(lo.y, hi.y + 1):
			var list: Variant = _cells.get(Vector2i(cx, cy))
			if list != null:
				out.append_array(list)
	return out
