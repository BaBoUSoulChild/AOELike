extends RefCounted

class_name OffscreenCuller

## Le décor hors de l'écran ne coûte rien (22/12). Le moteur trie
## et parcourt à chaque image tout ce qui est posé sur la carte, même loin de
## la vue : des milliers d'arbres. Ce gardien lui dit, case par case de
## l'index spatial, ce qu'il peut ignorer.
##
## Il parle au serveur de rendu, pas aux nœuds : `visible` ne change pas, et
## le jeu (clics, chemins, mini-carte) ne voit aucune différence.

## Autour de la vue, en pixels du monde : plus que le plus grand arbre. Le
## pied sous l'écran, il y montre sa cime ; abattu juste à côté, il y tombe.
const MARGIN: float = 700.0

var _grid: SpatialGrid = null
## Les cases montrées (Vector2i, vrai).
var _shown: Dictionary = {}
## Les objets arrivés depuis la dernière image, à mettre à l'état de leur case.
var _late: Array[Node2D] = []
var _seen: Rect2 = Rect2()
var _active: bool = false

func _init(grid: SpatialGrid) -> void:
	_grid = grid
	_grid.on_add = func(obj: Node2D) -> void: _late.append(obj)

## La vue de cette image ; un rectangle vide : tout est montré.
func update(view: Rect2) -> void:
	if view.size == Vector2.ZERO:
		if _active:
			_active = false
			_apply(_grid.cells(), true)
		_late.clear()
		return
	var area: Rect2 = view.grow(MARGIN)
	if not _active:
		# première image : tout est encore montré, on cache le reste
		_active = true
		_shown = _cells_in(area)
		_seen = area
		_late.clear()
		_apply(_grid.cells().filter(func(c: Vector2i) -> bool: return not _shown.has(c)), false)
		return
	if area != _seen:
		_seen = area
		var now: Dictionary = _cells_in(area)
		_apply(_shown.keys().filter(func(c: Vector2i) -> bool: return not now.has(c)), false)
		_apply(now.keys().filter(func(c: Vector2i) -> bool: return not _shown.has(c)), true)
		_shown = now
	for obj: Variant in _late:
		if is_instance_valid(obj):
			_set_drawn(obj, _shown.has(SpatialGrid.cell_of((obj as Node2D).position)))
	_late.clear()

## Vrai si le moteur dessine ce qui a son pied ici.
func draws(world_pos: Vector2) -> bool:
	return not _active or _shown.has(SpatialGrid.cell_of(world_pos))

## Toutes les cases qui touchent la zone, occupées ou non : ce qui y poussera
## doit se voir.
func _cells_in(area: Rect2) -> Dictionary:
	var out: Dictionary = {}
	var r: Rect2i = SpatialGrid.cell_range(area)
	for x in range(r.position.x, r.end.x + 1):
		for y in range(r.position.y, r.end.y + 1):
			if SpatialGrid.cell_rect(Vector2i(x, y)).intersects(area):
				out[Vector2i(x, y)] = true
	return out

func _apply(cells: Array, on: bool) -> void:
	for c: Vector2i in cells:
		for obj: Variant in _grid.objects_in(c):
			if is_instance_valid(obj):
				_set_drawn(obj, on)

static func _set_drawn(obj: Node2D, on: bool) -> void:
	RenderingServer.canvas_item_set_visible(obj.get_canvas_item(), on and obj.is_visible_in_tree())
