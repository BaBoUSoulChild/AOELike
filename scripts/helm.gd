extends RefCounted

class_name Helm

## Le barreur d'un bateau : deux coques ne se traversent jamais. Il regarde
## quelques secondes devant lui, s'écarte (sur sa droite de préférence, comme en
## mer) ou ralentit, et reprend sa route une fois l'autre passé. S'il n'y a
## vraiment pas la place, il attend ; un bateau à l'arrêt qui le gêne se range.
##
## Vaut pour les bateaux de tous les camps. Une coque est une gélule : un
## segment dans l'axe du bateau, épaissi de sa demi-largeur. Tout se mesure en
## mètres au sol, dans le repère de l'écran remis à plat (y doublé).

## Le vide qui reste toujours entre deux coques, et celui qu'on se donne en
## route. Le bordage dessiné monte plus haut que la ligne de flottaison : plus
## près, l'un cacherait la coque de l'autre.
const GAP: float = 0.8
const COMFORT: float = 2.2
## La hauteur du bordage dessiné, en mètres au sol vers le haut de l'écran : en
## route, on évite aussi de passer juste derrière.
const FREEBOARD: float = 1.8
## Jusqu'où il prévoit, en secondes, et de combien en combien.
const HORIZON: float = 4.0
const LOOK_STEP: float = 0.5
## Plus près de son but que cela, en mètres, il serre peu à peu les autres.
const CLOSE: float = 14.0
## Sans s'approcher de son but pendant ce temps, il devient moins prudent ;
## pendant bien plus longtemps et tout près, il s'arrête où il est.
const HURRY_AFTER: float = 3.0
const GIVE_UP_AFTER: float = 8.0
## Il revoit son cap à cet intervalle.
const THINK_EVERY: float = 0.2
## Les caps essayés, en huitièmes de tour depuis la route ; positif : à droite.
const TURNS: Array[float] = [0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5, 2.0, -2.0, 3.0, -3.0]
## Bloqué si longtemps, il prie les bateaux à l'arrêt de se ranger.
const ASK_AFTER: float = 0.6
## Bloqué si longtemps, il tente un détour, même en s'éloignant de son but.
const DETOUR_AFTER: float = 4.0
const DETOUR_TIME: float = 2.5
## Un bateau qui se range glisse à cette vitesse, en mètres par seconde.
const YIELD_SPEED: float = 1.0
## Le but est pris par un autre : on cherche une place libre jusque-là, en mètres.
const PLACE_REACH: float = 24.0

var boat: Boat
## L'écart choisi (radians) et l'allure (0 : il attend).
var turn: float = 0.0
var pace: float = 1.0
## Depuis combien de temps il n'avance plus.
var blocked: float = 0.0
## Depuis combien de temps il ne s'est pas approché de son but.
var stalled: float = 0.0
var _best_left: float = INF
var _last_goal: Vector2 = Vector2.INF
var _think_in: float = 0.0
## De 0 (il arrive) à 1 (en pleine eau) : la prudence.
var _ease: float = 1.0
var _detour: float = 0.0
var _detour_turn: float = 0.0
## Un autre lui demande la place : la direction, et pour combien de temps.
var _yield_dir: Vector2 = Vector2.ZERO
var _yield_left: float = 0.0

func _init(of: Boat) -> void:
	boat = of

# -------------------------------------------------------------------------------
# Les coques
# -------------------------------------------------------------------------------
## De l'écran au sol, en mètres.
static func ground(v: Vector2) -> Vector2:
	return Vector2(v.x, v.y * 2.0) / Echelle.pixels_per_ground_metre(Vector2.RIGHT)

static func screen(g: Vector2) -> Vector2:
	return Vector2(g.x, g.y * 0.5) * Echelle.pixels_per_ground_metre(Vector2.RIGHT)

static func axis(sector: int) -> Vector2:
	return Vector2.RIGHT.rotated(sector * PI / 4.0)

static func sector_of(g: Vector2) -> int:
	return posmod(roundi(g.angle() / (PI / 4.0)), 8)

## Le vide entre deux coques, en mètres : négatif si elles se chevauchent.
static func hull_gap(a: Boat, at: Vector2, a_sector: int, b: Boat, bt: Vector2, b_sector: int) -> float:
	var la: float = a.half_length()
	var lb: float = b.half_length()
	var wa: float = la * Boat.RING_BEAM
	var wb: float = lb * Boat.RING_BEAM
	var far: float = at.distance_to(bt) - la - lb
	if far > COMFORT:
		return far
	var ua: Vector2 = axis(a_sector) * (la - wa)
	var ub: Vector2 = axis(b_sector) * (lb - wb)
	if Geometry2D.segment_intersects_segment(at - ua, at + ua, bt - ub, bt + ub) != null:
		return -wa - wb
	var pts: PackedVector2Array = Geometry2D.get_closest_points_between_segments(at - ua, at + ua, bt - ub, bt + ub)
	return pts[0].distance_to(pts[1]) - wa - wb

static func gap_between(a: Boat, b: Boat) -> float:
	return hull_gap(a, ground(a.position), a._sector, b, ground(b.position), b._sector)

## Les autres bateaux à flot, à cette distance ou moins.
func others(metres: float) -> Array[Boat]:
	var out: Array[Boat] = []
	if Marine.current == null:
		return out
	var here: Vector2 = ground(boat.position)
	for o: Boat in Marine.current.all_boats():
		if o != boat and o.takes_room() and here.distance_to(ground(o.position)) <= metres:
			out.append(o)
	return out

## Le plus petit vide autour de lui s'il était là, dans ce cap.
func room_at(at: Vector2, sector: int, near: Array[Boat]) -> float:
	var g: Vector2 = ground(at)
	var least: float = INF
	for o: Boat in near:
		least = minf(least, hull_gap(boat, g, sector, o, ground(o.position), o._sector))
	return least

# -------------------------------------------------------------------------------
# En route
# -------------------------------------------------------------------------------
## Avance d'un pas vers `aim` à cette allure (m/s), en évitant les autres.
## Le but final sert à ne pas craindre ce qui est plus loin que lui.
func advance(aim: Vector2, goal: Vector2, mps: float, delta: float) -> void:
	var near: Array[Boat] = others(mps * HORIZON * 2.0 + 6.0)
	var way: Vector2 = ground(aim - boat.position)
	_track(goal, delta)
	if near.is_empty():
		turn = 0.0
		pace = 1.0
		blocked = 0.0
	else:
		_think_in -= delta
		if _think_in <= 0.0:
			_think_in = THINK_EVERY
			_decide(way, ground(goal - boat.position).length(), mps, near)
	var dir: Vector2 = way.normalized().rotated(turn)
	var stride: float = mps * pace * delta
	if is_zero_approx(turn):
		stride = minf(stride, way.length())
	if stride > 0.0 and _try_step(dir * stride, near):
		boat.velocity = screen(dir * mps * pace)
		blocked = maxf(0.0, blocked - delta * 2.0)
		return
	boat.velocity = Vector2.ZERO
	blocked += delta
	if blocked >= ASK_AFTER:
		_ask_for_room(way.normalized(), near)

## S'approche-t-il encore de son but ?
func _track(goal: Vector2, delta: float) -> void:
	if _last_goal == Vector2.INF or ground(goal - _last_goal).length() > CLOSE:
		stalled = 0.0
		_best_left = INF
	_last_goal = goal
	var left: float = ground(goal - boat.position).length()
	if left < _best_left - 0.3:
		_best_left = left
		stalled = 0.0
	else:
		stalled += delta

## Il tourne en rond tout près d'un but encombré.
func gives_up() -> bool:
	return stalled >= GIVE_UP_AFTER

## Une nouvelle route commence.
func reset() -> void:
	stalled = 0.0
	blocked = 0.0
	turn = 0.0
	_detour = 0.0
	_last_goal = Vector2.INF

## Le pas, s'il ne met pas une coque dans une autre. Il tourne si la place le
## permet, sinon il glisse sans tourner.
func _try_step(step: Vector2, near: Array[Boat]) -> bool:
	var to: Vector2 = boat.position + screen(step)
	var now: float = room_at(boat.position, boat._sector, near)
	for sector: int in [sector_of(step), boat._sector]:
		var then: float = room_at(to, sector, near)
		# déjà trop près (une vieille sauvegarde) : tout ce qui écarte est bon
		if then >= GAP or then > now + 0.0001:
			boat._face(screen(axis(sector)))
			boat.position = to
			return true
	return false

## Le meilleur cap et la meilleure allure pour les secondes qui viennent.
func _decide(way: Vector2, left: float, mps: float, near: Array[Boat]) -> void:
	if _detour > 0.0:
		_detour -= THINK_EVERY
		turn = _detour_turn
		pace = 1.0
		return
	_ease = clampf(left / CLOSE, 0.0, 1.0) * clampf(2.0 - stalled / HURRY_AFTER, 0.0, 1.0)
	var best: float = INF
	var best_turn: float = 0.0
	var best_pace: float = 0.0
	for t: float in TURNS:
		var a: float = t * PI / 4.0
		var dir: Vector2 = way.normalized().rotated(a)
		var risk: float = _risk(dir * mps, left if t == 0.0 else INF, near, t != 0.0)
		var cost: float = risk + absf(t) * 0.35 + absf(a - turn) * 0.15 - (0.05 if t > 0.0 else 0.0)
		if cost < best:
			best = cost
			best_turn = a
			best_pace = 1.0
	# attendre, si tous les caps sont mauvais
	var wait: float = _risk(Vector2.ZERO, INF, near, false) + 1.6
	if wait < best:
		best_turn = 0.0
		best_pace = 0.0
	if is_zero_approx(best_turn) and not is_zero_approx(turn):
		boat.replan()
	turn = best_turn
	pace = best_pace
	if blocked >= DETOUR_AFTER:
		blocked = ASK_AFTER
		_detour = DETOUR_TIME
		_detour_turn = _open_side(way, mps, near)

## Le danger d'un cap : 0 si la voie est libre, d'autant plus grand que le choc
## est proche. `left` : la distance au but, où il s'arrêtera.
func _risk(v: Vector2, left: float, near: Array[Boat], check_water: bool) -> float:
	var here: Vector2 = ground(boat.position)
	var sector: int = sector_of(v) if v != Vector2.ZERO else boat._sector
	var sea: PathGrid = PathGrid.sea
	var worst: float = 0.0
	var comfort: float = lerpf(GAP + 0.1, COMFORT, _ease)
	var t: float = LOOK_STEP
	while t <= HORIZON:
		var run: Vector2 = v * t
		if run.length() > left:
			run = run.normalized() * left
		var at: Vector2 = here + run
		var soon: float = 1.0 - t / (HORIZON + LOOK_STEP)
		if check_water and sea != null and sea.is_blocked_at(screen(at)):
			worst = maxf(worst, 1.0 + 4.0 * soon)
		for o: Boat in near:
			var there: Vector2 = ground(o.position + o.velocity * t)
			var gap: float = hull_gap(boat, at, sector, o, there, o._sector)
			if gap < GAP:
				worst = maxf(worst, 1.0 + 4.0 * soon)
				continue
			# le dessin de celui de devant monte sur celui de derrière
			var lift := Vector2(0.0, -FREEBOARD if there.y > at.y else FREEBOARD) * _ease
			gap = minf(gap, hull_gap(boat, at, sector, o, there + lift, o._sector))
			if gap < comfort:
				worst = maxf(worst, (comfort - gap) / comfort * (0.8 + soon))
		t += LOOK_STEP
	return worst

## Le côté le plus dégagé pour un détour.
func _open_side(way: Vector2, mps: float, near: Array[Boat]) -> float:
	var best: float = INF
	var pick: float = PI
	for t: float in [2.0, -2.0, 3.0, -3.0, 4.0]:
		var risk: float = _risk(way.normalized().rotated(t * PI / 4.0) * mps, INF, near, true) + absf(t) * 0.05
		if risk < best:
			best = risk
			pick = t * PI / 4.0
	return pick

# -------------------------------------------------------------------------------
# À l'arrêt
# -------------------------------------------------------------------------------
## Demande aux bateaux à l'arrêt, juste devant, de se ranger sur le côté.
func _ask_for_room(way: Vector2, near: Array[Boat]) -> void:
	for o: Boat in near:
		if not o.is_settled() or o.is_hostile_to(boat) or gap_between(boat, o) > COMFORT:
			continue
		var to: Vector2 = ground(o.position - boat.position)
		if to.dot(way) <= 0.0:
			continue
		var side: Vector2 = way.orthogonal()
		o.helm.make_way(side if side.dot(to) >= 0.0 else -side)

func make_way(dir: Vector2) -> void:
	_yield_dir = dir
	_yield_left = 0.5

## Arrêté : il s'écarte de ceux qui le touchent presque, et se range pour qui
## le lui demande. Jamais sur le sable.
func settle(delta: float) -> void:
	_yield_left -= delta
	var near: Array[Boat] = others(12.0)
	if near.is_empty():
		return
	var push: Vector2 = _yield_dir if _yield_left > 0.0 else Vector2.ZERO
	var here: Vector2 = ground(boat.position)
	for o: Boat in near:
		var gap: float = gap_between(boat, o)
		if gap >= GAP or (gap >= 0.0 and not o.is_settled()):
			continue
		var d: Vector2 = here - ground(o.position)
		if d.length_squared() < 0.0001:
			d = Vector2.RIGHT if boat.get_instance_id() < o.get_instance_id() else Vector2.LEFT
		push += d.normalized() * (1.0 + GAP - gap)
	if push.length_squared() < 0.0001:
		return
	var step: Vector2 = push.normalized() * YIELD_SPEED * delta
	var to: Vector2 = boat.position + screen(step)
	if PathGrid.sea == null or PathGrid.sea.is_blocked_at(to):
		return
	var then: float = room_at(to, boat._sector, near)
	if then >= GAP or then > room_at(boat.position, boat._sector, near):
		boat.position = to
	elif _yield_left > 0.0:
		# lui-même coincé : il fait passer la demande
		for o: Boat in near:
			if o.is_settled() and o.helm._yield_left <= 0.0 and gap_between(boat, o) < COMFORT:
				o.helm.make_way(_yield_dir)

## Y a-t-il la place pour lui à cet endroit, dans son cap ?
func fits(at: Vector2) -> bool:
	return room_at(at, boat._sector, others(12.0)) >= GAP

## Cette place est-elle prise ? Un autre bateau y est à l'arrêt, ou y va et en
## est plus près que lui.
func is_taken(at: Vector2) -> bool:
	var g: Vector2 = ground(at)
	var mine: float = g.distance_to(ground(boat.position))
	for o: Boat in others(INF):
		var room: float = boat.half_length() + o.half_length() + GAP
		if o.is_under_way():
			var aim: Vector2 = ground(o._target)
			if aim.distance_to(g) < room and aim.distance_to(ground(o.position)) < mine:
				return true
		elif o.velocity.length_squared() <= 1.0 and g.distance_to(ground(o.position)) < room:
			return true
	return false

## La place libre la plus proche d'un but déjà pris, ou INF.
func free_place(goal: Vector2) -> Vector2:
	var sea: PathGrid = PathGrid.sea
	var marine: Marine = Marine.current
	if sea == null or marine == null:
		return Vector2.INF
	# qui vient débarquer ou chercher quelqu'un reste au bord
	var ashore: bool = boat.landing_goal != Vector2.INF or boat.fetching
	var basin: int = marine.basin_at(boat.position)
	var r: float = 1.5
	while r <= PLACE_REACH:
		var best: Vector2 = Vector2.INF
		var best_d: float = INF
		for k in 16:
			var at: Vector2 = goal + screen(Vector2.RIGHT.rotated(k * TAU / 16.0) * r)
			if sea.is_blocked_at(at) or marine.basin_of(PathGrid.cell_of(at)) != basin or is_taken(at):
				continue
			if ashore and _shore_metres(at) > Boat.BOARD_METRES - 1.0:
				continue
			var d: float = boat.position.distance_squared_to(at)
			if d < best_d:
				best_d = d
				best = at
		if best != Vector2.INF:
			return best
		r += 1.5
	return Vector2.INF

static func _shore_metres(at: Vector2) -> float:
	var land: PathGrid = PathGrid.current
	if land == null:
		return 0.0
	var c: Vector2i = land.nearest_free(PathGrid.cell_of(at), 24)
	return Echelle.ground_distance(at, PathGrid.cell_center(c)) if c.x >= 0 else INF
