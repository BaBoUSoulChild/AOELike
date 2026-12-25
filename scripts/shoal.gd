extends ResourceNode

class_name Shoal

## Un banc de poissons (#224) : de la nourriture dans l'eau. Près de la côte,
## on le pêche à la ligne depuis la plage ; au large, il faut une barque
## (#225). Pêché jusqu'au bout, il se disperse, puis se reforme peu à peu.
## Réglages : resources/carte.cfg, [bancs].

## La portée d'une ligne jetée de la plage, en mètres au sol.
static var CAST_METRES: float = Carte.num("bancs", "ligne_metres", 9.0)
## Un pêcheur prend cette part de sa récolte à chaque prise.
static var CATCH_SHARE: float = Carte.num("bancs", "prise_part", 0.5)
## Le temps d'une prise, en secondes : au moins, au plus.
static var BITE_MIN: float = Carte.num("bancs", "attente_min", 6.0)
static var BITE_MAX: float = Carte.num("bancs", "attente_max", 12.0)
## Dispersé, il se laisse de nouveau pêcher à cette part de sa taille.
static var REOPEN_SHARE: float = Carte.num("bancs", "reforme_part", 0.2)

## La saison (l'hiver, le poisson est rare) : la vitesse des prises. Le jeu
## la règle à chaque saison (climats.cfg, clé « peche »).
static var factor: float = 1.0
## Faux pendant l'orage : on ne pêche plus.
static var open: bool = true

const CARRY_FISH: StringName = &"poisson"
const SLOTS: int = 6
const RIPPLE: Color = Color(0.93, 0.99, 1.0)
## Les poissons (make_shoal.py) : une ligne par direction, une colonne par
## temps de nage. Des grands et des petits.
const TEX_SWIM: Array[Texture2D] = [
	preload("res://assets/shared/fx/fish_swim.png"),
	preload("res://assets/shared/fx/fish_swim_small.png"),
]
const DIRECTIONS: int = 16
const SWIM_FRAMES: int = 4
## La hauteur d'un poisson couché dans l'eau, vue par la caméra (FLAT dans make_shoal.py).
const FLAT: float = 0.75
const SWIM_FPS: float = 7.0
## Sous l'eau : un peu de sa couleur les couvre.
const UNDER_WATER: Color = Color(1.0, 1.0, 1.0, 0.92)
## Celui qui saute : de la montée à la plongée.
const TEX_JUMP: Texture2D = preload("res://assets/shared/fx/fish_jump.png")
const JUMP_FRAMES: int = 7

## Au large : aucune rive à portée de ligne.
var offshore: bool = false
## Ce que le banc contient quand il est au complet.
var full: int = 150
## Nourriture rendue par seconde.
var regrowth: float = 0.1
## Chassé par une vague (#229) : secondes avant que le poisson revienne.
var scattered: float = 0.0
## Plus de poisson que d'habitude (#229), pendant tant de secondes.
var bonus_time: float = 0.0
var bonus: float = 1.0

var _growth: float = 0.0
var _spots: Array[Vector2] = []
var _anglers: Array = []
var _time: float = 0.0

func _init() -> void:
	resource_type = Type.FOOD
	fish = true

func _build_visual() -> void:
	_time = randf() * 10.0

func _process(delta: float) -> void:
	_time += delta
	# hors de l'écran, inutile de retracer chaque poisson (22/12)
	if Unit.awake_rect.size == Vector2.ZERO or Unit.awake_rect.has_point(position):
		queue_redraw()

## Le banc se refait (appelé par Marine, une fois par seconde de jeu).
func grow(seconds: float) -> void:
	if scattered > 0.0:
		scattered = maxf(0.0, scattered - seconds)
		if scattered <= 0.0 and bonus_time > 0.0:
			quantity = roundi(full * bonus)
			_settle()
		return
	if bonus_time > 0.0:
		bonus_time = maxf(0.0, bonus_time - seconds)
		if bonus_time <= 0.0:
			bonus = 1.0
	if quantity >= most():
		return
	_growth += regrowth * bonus * seconds
	var whole: int = floori(_growth)
	_growth -= whole
	quantity = mini(most(), quantity + whole)
	_settle()

func most() -> int:
	return roundi(full * bonus)

func _settle() -> void:
	if _is_depleted and scattered <= 0.0 and quantity >= full * REOPEN_SHARE:
		_is_depleted = false

func collect(amount: int) -> int:
	if _is_depleted or not open:
		return 0
	var taken: int = clampi(amount, 0, quantity)
	quantity -= taken
	if quantity <= 0:
		_is_depleted = true
		depleted.emit(self)
	return taken

## Le poisson s'enfuit, puis revient plus nombreux (#229).
func scatter(seconds: float, times: float, months_seconds: float) -> void:
	scattered = seconds
	bonus = times
	bonus_time = months_seconds
	_is_depleted = true

func carry_look() -> Variant:
	return CARRY_FISH

## Le temps qu'il faudra pour la prochaine prise.
static func bite_time() -> float:
	return randf_range(BITE_MIN, BITE_MAX) / maxf(0.05, factor)

# -------------------------------------------------------------------------------
# Depuis la plage
# -------------------------------------------------------------------------------
## Les places d'où une ligne l'atteint : sur la terre ferme, espacées.
func casting_spots() -> Array[Vector2]:
	if not _spots.is_empty() or offshore or PathGrid.current == null:
		return _spots
	_spots = find_spots(position)
	return _spots

static func find_spots(at: Vector2) -> Array[Vector2]:
	var land: PathGrid = PathGrid.current
	var c: Vector2i = PathGrid.cell_of(at)
	var r: int = ceili(Echelle.tiles(CAST_METRES) * PathGrid.CELLS_PER_TILE)
	var found: Array[Vector2] = []
	for dx in range(-r, r + 1):
		for dy in range(-r, r + 1):
			var k: Vector2i = c + Vector2i(dx, dy)
			if land.is_solid(k) or Vector2(dx, dy).length() > r:
				continue
			found.append(PathGrid.cell_center(k))
	found.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return Echelle.ground_distance(a, at) < Echelle.ground_distance(b, at))
	var out: Array[Vector2] = []
	for p: Vector2 in found:
		if out.size() >= SLOTS:
			break
		if out.all(func(o: Vector2) -> bool: return Echelle.ground_distance(o, p) >= 1.9):
			out.append(p)
	return out

func in_reach_of_shore() -> bool:
	return not casting_spots().is_empty()

## Sa place sur la plage, en décalage depuis le banc.
func claim_slot(who: Node2D) -> Vector2:
	var spots: Array[Vector2] = casting_spots()
	if spots.is_empty():
		return Vector2.ZERO
	_anglers.resize(spots.size())
	var mine: int = _anglers.find(who)
	if mine >= 0 and not PathGrid.current.is_blocked_at(spots[mine]):
		return spots[mine] - position
	var best: int = 0
	var best_score: float = INF
	for i in spots.size():
		var o: Variant = _anglers[i]
		var taken: bool = is_instance_valid(o) and o != who and (o as Object).get("_target_resource") == self
		var score: float = who.position.distance_to(spots[i]) + (100000.0 if taken else 0.0) \
			+ (1000000.0 if PathGrid.current.is_blocked_at(spots[i]) else 0.0)
		if score < best_score:
			best_score = score
			best = i
	if best_score < 100000.0:
		if mine >= 0:
			_anglers[mine] = null
		_anglers[best] = who
	return spots[best] - position

# -------------------------------------------------------------------------------
# Dessin et clic
# -------------------------------------------------------------------------------
func contains_point(world_pos: Vector2) -> bool:
	return not _is_depleted and Geometry2D.is_point_in_polygon(world_pos - global_position, get_hit_shape())

func is_depleted_at(world_pos: Vector2) -> bool:
	return _is_depleted and Geometry2D.is_point_in_polygon(world_pos - global_position, get_hit_shape())

func get_hit_shape() -> PackedVector2Array:
	return PackedVector2Array([Vector2(-72, 0), Vector2(-46, -24), Vector2(0, -36), Vector2(46, -24), Vector2(72, 0),
		Vector2(46, 24), Vector2(0, 34), Vector2(-46, 24)])

## Des poissons qui tournent, des ronds dans l'eau, et de temps en
## temps un éclat d'argent. Plus il reste de poisson, plus il y en a.
func _draw() -> void:
	if _is_depleted:
		return
	var share: float = clampf(float(quantity) / float(maxi(1, full)), 0.0, 1.5)
	var n: int = clampi(ceili(share * (9.0 if offshore else 6.0)), 2, 13)
	for i in n:
		var turn: float = _time * (0.35 + 0.05 * (i % 3)) + TAU * i / n
		var ring: float = 0.7 + 0.3 * sin(i * 2.4)
		var at := Vector2(cos(turn) * 54.0 * ring, sin(turn) * 24.0 * ring)
		var dir := Vector2(-sin(turn) * 54.0, cos(turn) * 24.0).normalized()
		var tail: int = floori(_time * SWIM_FPS + i * 1.7) % SWIM_FRAMES
		_draw_frame(TEX_SWIM[1 if i % 3 == 2 else 0], Vector2i(SWIM_FRAMES, DIRECTIONS), Vector2i(tail, direction_row(dir)), at, UNDER_WATER)
	for k in 2:
		var f: float = fmod(_time * 0.4 + k * 0.5, 1.0)
		var c := Vector2(cos(k * 2.6 + floorf(_time * 0.4 + k * 0.5) * 1.7) * 26.0, sin(k * 1.9 + floorf(_time * 0.4 + k * 0.5)) * 11.0)
		draw_set_transform(c, 0.0, Vector2(1.0, 0.5))
		draw_arc(Vector2.ZERO, 5.0 + 20.0 * f, 0.0, TAU, 24, Color(RIPPLE, 0.6 * (1.0 - f)), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# le saut : un poisson d'argent, une seconde toutes les quatre
	var jump: float = fmod(_time, 4.0)
	if jump < 0.8:
		var j: float = jump / 0.8
		var from := Vector2(sin(floorf(_time / 4.0) * 2.3) * 24.0, cos(floorf(_time / 4.0) * 1.3) * 9.0)
		var at: Vector2 = from + Vector2(-14.0 + 28.0 * j, -26.0 * sin(j * PI))
		_draw_frame(TEX_JUMP, Vector2i(JUMP_FRAMES, 1), Vector2i(mini(JUMP_FRAMES - 1, floori(j * JUMP_FRAMES)), 0), at)

## La ligne du dessin qui va dans cette direction à l'écran.
static func direction_row(dir: Vector2) -> int:
	return posmod(roundi(Vector2(dir.x, dir.y / FLAT).angle() / TAU * DIRECTIONS), DIRECTIONS)

## Une image de la planche, centrée ici, sur des pixels entiers : jamais tournée
## ni agrandie.
func _draw_frame(tex: Texture2D, grid: Vector2i, cell: Vector2i, at: Vector2, tint: Color = Color.WHITE) -> void:
	var size: Vector2 = tex.get_size() / Vector2(grid)
	draw_texture_rect_region(tex, Rect2((at - size / 2.0).round(), size), Rect2(Vector2(cell) * size, size), tint)

func to_dict() -> Dictionary:
	return {"t": SaveGame.vi(SaveGame.tile_of(self)), "q": quantity, "vide": _is_depleted, "disperse": scattered,
		"bonus": [bonus, bonus_time]}

func load_dict(d: Dictionary) -> void:
	quantity = int(d.get("q", quantity))
	_is_depleted = bool(d.get("vide", false))
	scattered = float(d.get("disperse", 0.0))
	var b: Array = d.get("bonus", [])
	if b.size() == 2:
		bonus = float(b[0])
		bonus_time = float(b[1])
