extends Node

class_name HeronLanding

## Port-Héron débarque (mode Histoire, chapitre 2) : six navires gris, puis
## une colonne de lances, deux par deux, Corentin et la bannière en tête,
## Kevin seul au milieu, le guide en queue. Une mise en scène, sans une seule
## unité : des figurants (Extra) sur une route droite, de la rive à la place.
## Les places et les nombres : resources/histoire.cfg, [kevin].

## L'écart entre deux rangs, et entre les deux files, en tuiles.
const RANK: float = 0.8
const FILE: float = 0.55
## Le vide laissé devant et derrière Kevin, en rangs.
const ALONE: float = 1.6
## La marche au pas, le pas de Kevin et la voile, en tuiles par seconde.
const PACE: float = 1.35
const KEVIN_PACE: float = 1.9
const SAIL: float = 2.2
## Le pas de côté de ceux qui rejoignent le milieu de la rue.
const BACK: float = 0.9
## Le large, à tant de tuiles de la rive, et l'écart entre les navires.
const OFFING: float = 16.0
const SHIP_GAP: float = 2.3
const SHIP_ROW: float = 4.6
## Il frappe deux coups au mur : les secondes de l'arrêt, puis des coups.
const KNOCK_TIME: float = 1.9
const KNOCKS: Array[float] = [0.6, 1.0]
const ROW_TIME: float = 1.3

class Ship extends Node2D:
	var start: Vector2
	var berth: Vector2
	var sprite: Sprite2D

var game: Node2D = null
var ships: Array[Ship] = []
var column: Array[Extra] = []
var kevin: Extra = null
var corentin: Extra = null
var guide: Extra = null
## De 0 (au large) à 1 (à la rive).
var sailed: float = 0.0
var leaving: bool = false
## Au large, les voiles attendent qu'on les ait vues.
var sailing: bool = false

var _shore: Vector2
var _halt: Vector2
var _wall: Vector2
var _slots: Dictionary = {}
## La tête de la colonne, en tuiles depuis la rive, et où elle va.
var _head: float = 0.0
var _goal: float = 0.0
var _length: float = 0.0
## Kevin : sa place sur la route, s'il va seul, et le temps passé au mur.
var _alone: bool = false
var _kevin_s: float = 0.0
var _knock: float = -1.0
var _knocked: int = 0
var _row: float = 0.0

static func num(key: String, fallback: Variant) -> Variant:
	return StoryVillage.cfg().get_value("kevin", key, fallback)

static func tile(key: String) -> Vector2:
	var t: Array = num(key, [0, 0])
	return Vector2(float(t[0]), float(t[1]))

func setup(g: Node2D) -> void:
	game = g
	_shore = tile("rive")
	_halt = tile("halte")
	_wall = tile("mur")
	_length = _shore.distance_to(_halt)
	var n: int = int(num("navires", 6))
	var side: Vector2 = _way().orthogonal()
	var moor: Vector2 = tile("mouillage")
	# deux rangées en quinconce
	for k in n:
		var s := Ship.new()
		var row: int = k % 2
		var across: float = (k - (n - 1) / 2.0) * SHIP_GAP
		s.berth = moor - _way() * (2.2 + row * SHIP_ROW) + side * across
		s.start = s.berth - _way() * OFFING
		s.sprite = Sprite2D.new()
		s.sprite.offset = RaidBoat.SPRITE_OFFSET
		s.add_child(s.sprite)
		game._units_container.add_child(s)
		ships.append(s)
	_place_ships()

## Le sens de la route, de la rive vers la place.
func _way() -> Vector2:
	return (_halt - _shore).normalized()

func _at(s: float, lateral: float = 0.0) -> Vector2:
	var t: Vector2 = _shore + _way() * s + _way().orthogonal() * lateral
	return IsoUtils.tile_to_screen(t.x, t.y)

func fleet_place() -> Vector2:
	var sum: Vector2 = Vector2.ZERO
	for s: Ship in ships:
		sum += s.position
	return sum / maxi(1, ships.size())

func has_landed() -> bool:
	return sailed >= 1.0

func land_now() -> void:
	sailed = 1.0
	_place_ships()
	if column.is_empty():
		_form_up()

# --- La colonne ------------------------------------------------------------------------
func _form_up() -> void:
	var lances: int = int(num("lances", 40))
	var at: float = 0.0
	corentin = _recruit("corentin", at, 0.0)
	@warning_ignore("integer_division")
	var middle: int = lances / 2
	for k in lances:
		if k == middle:
			at += RANK * ALONE
			kevin = _recruit("kevin", at, 0.0)
			at += RANK * (ALONE - 1.0)
		if k % 2 == 0:
			at += RANK
		_recruit("lancier", at, FILE if k % 2 == 0 else -FILE)
	at += RANK * ALONE
	guide = _recruit("guide", at, 0.0)
	_head = 0.0
	_place_column()

func _recruit(who: String, behind: float, lateral: float) -> Extra:
	var e := Extra.new(who)
	_slots[e] = Vector2(behind, lateral)
	game._units_container.add_child(e)
	column.append(e)
	return e

## La tête de la colonne avance jusque-là, en tuiles avant la place.
func advance(before_halt: float) -> void:
	_goal = _length - before_halt

func is_halted() -> bool:
	return absf(_head - _goal) < 0.01

## Kevin quitte sa place et remonte entre les files ; il s'arrête au mur.
func send_kevin() -> void:
	_alone = true
	_kevin_s = _head - (_slots[kevin] as Vector2).x
	_knock = -1.0 if _kevin_s < _wall_s() else INF

## Où il s'arrête pour parler : devant la colonne.
func _front_s() -> float:
	return _length + 1.5

func _wall_s() -> float:
	return (_wall - _shore).dot(_way())

func kevin_in_front() -> bool:
	return _alone and _kevin_s >= _front_s()

## Tout le monde à sa place devant la place, d'un coup.
func settle() -> void:
	land_now()
	_goal = _length
	_head = _length
	if not _alone:
		send_kevin()
	_knock = INF
	_kevin_s = _front_s()
	_place_column()

## Ils repartent vers leurs navires.
func leave() -> void:
	settle()
	leaving = true
	for e: Extra in [kevin, guide]:
		if not _led.has(e):
			_rejoin(e)

func gone() -> bool:
	return leaving and column.is_empty()

func _process(delta: float) -> void:
	_row = fmod(_row + delta, ROW_TIME)
	if gone():
		# tous à bord : les navires reprennent la mer
		sailed -= delta * SAIL / OFFING
		_place_ships()
		if sailed <= 0.0:
			clear()
		return
	if sailed < 1.0:
		if not sailing:
			_place_ships()
			return
		sailed = minf(1.0, sailed + delta * SAIL / OFFING)
		_place_ships()
		if sailed >= 1.0:
			_form_up()
		return
	if leaving:
		_head -= PACE * delta
		for e: Extra in _led.keys():
			if e.is_there():
				_rejoin(e)
		# ils reprennent le milieu de la rue, sans traverser une maison
		for e: Extra in [kevin, guide]:
			if _slots.has(e) and not _free(e):
				_slots[e] = Vector2((_slots[e] as Vector2).x, move_toward((_slots[e] as Vector2).y, 0.0, BACK * delta))
		_drop_the_embarked()
	else:
		_head = move_toward(_head, _goal, PACE * delta)
	if _alone and not leaving:
		_walk_kevin(delta)
	_place_column()

func _walk_kevin(delta: float) -> void:
	if _knock < 0.0 and _kevin_s >= _wall_s():
		_knock = 0.0
	if _knock >= 0.0 and _knock < KNOCK_TIME:
		_knock += delta
		if _knocked < KNOCKS.size() and _knock >= KNOCKS[_knocked]:
			_knocked += 1
			game.play_sfx("pioche", kevin.position)
		return
	_kevin_s = minf(_front_s(), _kevin_s + KEVIN_PACE * delta)

func is_knocking() -> bool:
	return _knock >= 0.0 and _knock < KNOCK_TIME

func _place_column() -> void:
	for e: Extra in column:
		if _free(e):
			continue
		var slot: Vector2 = _slots[e]
		var s: float = _head - slot.x
		var lateral: float = slot.y
		if e == kevin and _alone and not leaving:
			s = _kevin_s
		elif e == corentin:
			lateral = 1.25 * clampf((_head - _length + 2.0) / 2.0, 0.0, 1.0)  # il s'écarte pour le laisser passer
		e.visible = s >= 0.0
		var before: Vector2 = e.position
		e.position = _at(s, lateral)
		if e.visible:
			e.walking = before.distance_to(e.position) > 0.05
			if e.walking:
				e.face_along(e.position - before)
			elif e == kevin and is_knocking():
				e.face(IsoUtils.tile_to_screen(_wall.x - 1.0, _wall.y))
			else:
				# les deux derniers regardent la mer
				e.face_along(-(_at(1.0) - _at(0.0)) if _looks_out(e) else _at(1.0) - _at(0.0))

## Celui que la mise en scène mène à la main (Extra.walk).
var _led: Dictionary = {}

func lead(e: Extra, tiles: Array[Vector2], speed: float) -> void:
	var path := PackedVector2Array()
	for t: Vector2 in tiles:
		path.append(IsoUtils.tile_to_screen(t.x, t.y))
	_led[e] = true
	e.visible = true
	e.walk(path, speed * IsoUtils.tile_to_screen(1.0, 0.0).length())

## Il repart avec la colonne, de là où il est.
func _rejoin(e: Extra) -> void:
	_led.erase(e)
	var from: Vector2 = IsoUtils.screen_to_tile(e.position) - _shore
	_slots[e] = Vector2(_head - from.dot(_way()), from.dot(_way().orthogonal()))

func _free(e: Extra) -> bool:
	return _led.has(e)

func _looks_out(e: Extra) -> bool:
	return column.size() > 4 and e.who == "lancier" and column.find(e) >= column.size() - 3

## Arrivés à la rive, ils montent à bord.
func _drop_the_embarked() -> void:
	for e: Extra in column.duplicate():
		if not _free(e) and _head - (_slots[e] as Vector2).x < 0.0:
			column.erase(e)
			_slots.erase(e)
			_forget(e)
			e.queue_free()

## Celui qui est monté à bord n'existe plus. Garder son nom ferait lire de la
## mémoire libérée à l'image suivante : le jeu en ligne se figeait net (25/12).
func _forget(e: Extra) -> void:
	if e == kevin:
		kevin = null
	elif e == corentin:
		corentin = null
	elif e == guide:
		guide = null

# --- Les navires --------------------------------------------------------------------------
func _place_ships() -> void:
	var t: float = 1.0 - pow(1.0 - sailed, 1.6)      # ils ralentissent en arrivant
	for s: Ship in ships:
		var p: Vector2 = s.start.lerp(s.berth, t)
		s.position = IsoUtils.tile_to_screen(p.x, p.y)
		var away: bool = gone()
		s.sprite.texture = _ship_art("monte%d" % (floori(_row / ROW_TIME * 4.0) % 4) if sailed < 1.0 else "vide0", "se" if away else "ne")
		s.sprite.flip_h = away

static var _hulls: Dictionary = {}

## La route monte vers la droite de l'écran ; au départ, l'autre vue en miroir.
static func _ship_art(state: String, view: String = "ne") -> Texture2D:
	var key: String = "%s_%s" % [state, view]
	if not _hulls.has(key):
		_hulls[key] = Art.texture("boats", "navire_heron_%s" % key)
	return _hulls[key]

func clear() -> void:
	for n: Node in (ships as Array) + (column as Array):
		if is_instance_valid(n):
			n.queue_free()
	ships.clear()
	column.clear()
	queue_free()
