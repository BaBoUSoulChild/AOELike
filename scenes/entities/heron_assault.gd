extends Node

class_name HeronAssault

## Le débarquement de Kevin (mode Histoire, quête 4) : cinq barques grises, puis
## la sienne. Une barque qui touche le sable débarque quatre lances : elles
## cognent toutes sur le même tronçon de la digue. S'il cède, elles passent par
## la brèche et repartent avec de la pierre, perdue si la barque prend le large.
## Coulée avant, elle ne rapporte rien : son équipage rentre à la nage, les
## mains vides. Quand trois barques sont repoussées, Kevin vient voir le mur de
## près. Personne n'est blessé et la quête ne peut pas être perdue : l'enjeu,
## c'est la digue et la réserve de pierre.
## Les places et les durées : resources/histoire.cfg, [debarquement].

const KEVIN_STEP: float = 1.7
const LANCE_STEP: float = 2.4
## Un coup de lance toutes les tant de secondes.
const HIT_EVERY: float = 1.2
## Par la brèche, elles s'avancent de tant de tuiles et ramassent un moment.
const RAID_TILES: float = 2.3
const LOOT_TIME: float = 1.5
const SWIMMERS: int = 3

## Un rameur qui rentre à la nage : la tête et les épaules, un peu d'écume.
class Swimmer extends Node2D:
	const LIFE: float = 7.0
	const CUT: float = 50.0
	var way: Vector2
	var _time: float = 0.0

	func _process(delta: float) -> void:
		_time += delta
		position += way * delta
		modulate.a = clampf(LIFE - _time, 0.0, 1.0)
		if _time >= LIFE:
			queue_free()
		queue_redraw()

	func _draw() -> void:
		var tex: Texture2D = Extra.strips("lancier")[2]
		var bob: float = roundf(sin(_time * 5.0) * 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
		draw_arc(Vector2(0.0, 6.0), 17.0 + 3.0 * sin(_time * 5.0), 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.7), 3.0)
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect_region(tex, Rect2(-32.0, bob - 30.0, 64.0, 30.0), Rect2(0.0, 27.0, 64.0, 30.0))

var game: Node2D = null
var boats: Array[HeronBoat] = []
var kevin_boat: HeronBoat = null
var kevin: Extra = null
var corentin: Extra = null
## Coulées ou reparties.
var repulsed: int = 0
## Les tronçons que ses lances ont abattus, et la pierre emportée.
var breaches: int = 0
var stolen: int = 0
var started: bool = false
var retreating: bool = false
var _time: float = 0.0
var _sent: int = 0
## barque -> {"lances", "reste", "coup", "troncon", "pille", "butin", "retour"}
var _parties: Dictionary = {}
var _kevin_aboard: bool = false

static func value(key: String, fallback: Variant) -> Variant:
	return StoryVillage.cfg().get_value("debarquement", key, fallback)

static func spot(key: String) -> Vector2:
	var t: Array = value(key, [0, 0])
	return IsoUtils.tile_to_screen(float(t[0]), float(t[1]))

func setup(g: Node2D) -> void:
	game = g

func total() -> int:
	return (value("plages", []) as Array).size() + 1

func start() -> void:
	started = true

func beach() -> Vector2:
	return spot("plage")

func is_over() -> bool:
	return retreating and repulsed >= total()

func kevin_is_here() -> bool:
	return kevin != null and is_instance_valid(kevin)

## La barque la plus proche de la rive encore à repousser, ou null.
func nearest() -> HeronBoat:
	var best: HeronBoat = null
	for b: HeronBoat in _afloat():
		if b.is_targetable() and (best == null or b.position.distance_squared_to(beach()) < best.position.distance_squared_to(beach())):
			best = b
	return best

func _afloat() -> Array[HeronBoat]:
	var out: Array[HeronBoat] = []
	for b: Variant in boats:
		if is_instance_valid(b) and not (b as HeronBoat).is_dead() and not (b as HeronBoat).leaving:
			out.append(b as HeronBoat)
	return out

func _process(delta: float) -> void:
	if not started:
		return
	_time += delta
	var beaches: Array = value("plages", [])
	if not retreating and _sent < beaches.size() and kevin_boat == null and _time >= _sent * float(value("ecart", 6.0)):
		_send(beaches[_sent])
		_sent += 1
	if kevin_boat == null and not retreating and (repulsed >= int(value("kevin_apres", 3)) or (_sent >= beaches.size() and _afloat().is_empty())):
		_send_kevin()
	for b: Variant in _parties.keys():
		if is_instance_valid(b):
			_run_party(b as HeronBoat, delta)
		else:
			_parties.erase(b)
	_run_kevin_home()

# --- Les barques --------------------------------------------------------------------
func _launch(at: Vector2, to: Vector2) -> HeronBoat:
	var b := HeronBoat.new()
	b.position = Marine.water_point(at, at)
	game._units_container.add_child(b)
	b.health.max_hp = float(value("pv", 420.0))
	b.health.hp = b.health.max_hp
	b.sunk.connect(_on_sunk)
	b.ashore.connect(_on_ashore)
	b.attacked.connect(func(_b: Unit, _by: Unit) -> void: game._music_fight())
	b.tree_exited.connect(func() -> void: game.marine.raid_boats.erase(b))
	game.marine.raid_boats.append(b)
	b.sail_to(to, b.position)
	boats.append(b)
	return b

func _send(where: Array) -> void:
	var line: Vector2 = IsoUtils.tile_to_screen(float(_sent - 2) * 2.6, 0.0)
	_launch(spot("large") + line, IsoUtils.tile_to_screen(float(where[0]), float(where[1])))

func _send_kevin() -> void:
	kevin_boat = _launch(spot("large"), beach())
	kevin_boat.truce = true

func _on_ashore(b: HeronBoat) -> void:
	if b == kevin_boat:
		_land_kevin()
		return
	var from: Vector2 = game.land_point(b.position, spot("mur"))
	var feet: Vector2 = IsoUtils.screen_to_tile(from)
	var party: Array[Extra] = []
	for i in 4:
		var e: Extra = _recruit("lancier", from + Vector2(i * 14.0 - 21.0, 0.0))
		var row: float = float(value("pied_du_mur", 158.0))
		_walk(e, [Vector2(feet.x + (i - 1.5) * 0.55, row)], LANCE_STEP)
		party.append(e)
	_parties[b] = {"lances": party, "reste": float(value("coups", 14.0)), "coup": HIT_EVERY,
		"troncon": Vector2i(roundi(feet.x), 0), "pille": -1.0, "butin": false, "retour": false}

func _run_party(b: HeronBoat, delta: float) -> void:
	var p: Dictionary = _parties[b]
	var lances: Array[Extra] = p["lances"]
	if p["retour"]:
		if lances.all(func(e: Extra) -> bool: return e.is_there()):
			if p["butin"] and not b.is_dead():
				_carry_off()
			_clear_lances(b)
			_go_home(b)
		return
	if p["pille"] >= 0.0:
		_run_looting(b, delta)
		return
	var there: bool = lances.all(func(e: Extra) -> bool: return e.is_there())
	for e: Extra in lances:
		if e.is_there():
			e.face_along(IsoUtils.tile_to_screen(0.0, -1.0))
			e.jabbing = there and not b.truce
	if not there or (b.truce and not retreating):
		return
	if retreating:
		_recall(b)
		return
	p["reste"] -= delta
	p["coup"] -= delta
	if p["coup"] <= 0.0:
		p["coup"] = HIT_EVERY
		if _hit_wall(lances, int((p["troncon"] as Vector2i).x)):
			_enter_town(b)
			return
	if p["reste"] <= 0.0:
		_recall(b)

## Un coup de chacune sur le tronçon d'en face. Vrai s'il est à terre.
func _hit_wall(lances: Array[Extra], x: int) -> bool:
	var d: Dike = wall_at(x)
	if d == null or not d.holds_water():
		return true
	game.play_sfx("pioche", lances[0].position, -4.0)
	d.health.take_damage(float(value("degats", 3.0)) * lances.size())
	if d.holds_water():
		return false
	breaches += 1
	game.notify(ToastStack.Category.ALERT, str(value("breche", "")), d.position)
	return true

## Le tronçon devant lequel elles s'arrêtent, à la colonne `x`.
func wall_at(x: int) -> Dike:
	var row: int = roundi(float(value("pied_du_mur", 158.0)))
	for dy in range(0, 3):
		var d: Dike = game.dike_at(Vector2i(x, row - dy))
		if d != null:
			return d
	return null

## La brèche est ouverte : elles y passent à la file.
func _enter_town(b: HeronBoat) -> void:
	var p: Dictionary = _parties[b]
	p["pille"] = LOOT_TIME
	var x: float = float((p["troncon"] as Vector2i).x)
	var row: float = float(value("pied_du_mur", 158.0))
	for i in (p["lances"] as Array).size():
		var e: Extra = p["lances"][i]
		e.jabbing = false
		_walk(e, [Vector2(x, row), Vector2(x + (i - 1.5) * 0.5, row - RAID_TILES)], LANCE_STEP)

func _run_looting(b: HeronBoat, delta: float) -> void:
	var p: Dictionary = _parties[b]
	if b.truce or retreating:
		_recall(b)  # Kevin parle : elles lâchent tout
		return
	if not (p["lances"] as Array).all(func(e: Extra) -> bool: return e.is_there()):
		return
	p["pille"] -= delta
	if p["pille"] <= 0.0:
		p["butin"] = true
		_recall(b)

## La barque emporte sa pierre.
func _carry_off() -> void:
	var n: int = mini(int(value("butin", 120)), game.stock("pierre"))
	if n <= 0:
		return
	stolen += n
	game.pay({"pierre": n})
	game.notify(ToastStack.Category.ALERT, str(value("vol", "")).format({"nombre": n}), beach())

## Elles retournent à leur barque.
func _recall(b: HeronBoat) -> void:
	var p: Dictionary = _parties[b]
	p["retour"] = true
	var x: float = float((p["troncon"] as Vector2i).x)
	var row: float = float(value("pied_du_mur", 158.0))
	for e: Extra in p["lances"]:
		e.jabbing = false
		var way: Array[Vector2] = [IsoUtils.screen_to_tile(game.land_point(b.position, spot("mur")))]
		if IsoUtils.screen_to_tile(e.position).y < row - 0.6:
			way = [Vector2(x, row - 1.0), Vector2(x, row), way[0]]  # par la brèche
		_walk(e, way, LANCE_STEP)

func _clear_lances(b: HeronBoat) -> void:
	for e: Extra in (_parties[b] as Dictionary)["lances"]:
		if is_instance_valid(e):
			e.queue_free()
	_parties.erase(b)

func _go_home(b: HeronBoat) -> void:
	if b.leaving:
		return
	repulsed += 1
	b.leave()

func _on_sunk(boat: Boat, _saved: Array[Human], _drowned: Array[Human]) -> void:
	var b := boat as HeronBoat
	game.play_sfx("vague", b.position)
	if b.leaving:
		return
	repulsed += 1
	var out: Vector2 = (spot("large") - b.position).normalized() * 34.0
	if _parties.has(b):
		# ses lances n'ont plus de barque : à l'eau elles aussi
		for e: Extra in (_parties[b] as Dictionary)["lances"]:
			_swim(e.position + out * 1.5, out)
		_clear_lances(b)
		return
	for i in SWIMMERS:
		_swim(b.position + Vector2((i - 1) * 46.0, (i % 2) * 22.0), out)

func _swim(at: Vector2, way: Vector2) -> void:
	var s := Swimmer.new()
	s.position = Marine.water_point(at, at)
	s.way = way * randf_range(0.8, 1.2)
	game._units_container.add_child(s)

func _recruit(who: String, at: Vector2) -> Extra:
	var e := Extra.new(who)
	e.position = at
	game._units_container.add_child(e)
	return e

func _walk(e: Extra, tiles: Array[Vector2], speed: float) -> void:
	var path := PackedVector2Array()
	for t: Vector2 in tiles:
		path.append(IsoUtils.tile_to_screen(t.x, t.y))
	e.walk(path, speed * IsoUtils.tile_to_screen(1.0, 0.0).length())

# --- Kevin --------------------------------------------------------------------------
func _land_kevin() -> void:
	var from: Vector2 = game.land_point(kevin_boat.position, spot("mur"))
	kevin = _recruit("kevin", from)
	corentin = _recruit("corentin", from + Vector2(38.0, 6.0))
	corentin.face(spot("mur"))
	kevin.face(spot("mur"))
	hold_fire()

## Il va parler : plus une flèche, plus un coup, et les barques en route
## s'arrêtent.
func hold_fire() -> void:
	for b: HeronBoat in _afloat():
		b.truce = true
		if not b.landed_here:
			b.stop()

func walk_to_wall() -> void:
	_walk(kevin, [IsoUtils.screen_to_tile(spot("mur"))], KEVIN_STEP)
	_walk(corentin, [IsoUtils.screen_to_tile(spot("corentin"))], KEVIN_STEP * 0.8)

## « Un coup long » : tout le monde rembarque. Corentin tombe, la bannière part
## à l'eau, et personne ne s'en aperçoit.
func retreat() -> void:
	if retreating:
		return
	retreating = true
	for b: HeronBoat in _afloat():
		if b != kevin_boat and not _parties.has(b):
			_go_home(b)
	# celles qui n'étaient pas encore parties ne viendront pas
	repulsed += (value("plages", []) as Array).size() - _sent
	corentin.arrive()
	corentin.sit_down(load("res://assets/shared/units/corentin_assis.png"))
	_walk(kevin, [IsoUtils.screen_to_tile(game.land_point(kevin_boat.position, kevin.position))], KEVIN_STEP)
	_kevin_aboard = false

func _run_kevin_home() -> void:
	if retreating and not _kevin_aboard and is_instance_valid(kevin) and kevin.is_there():
		_kevin_aboard = true
		kevin.queue_free()
		_go_home(kevin_boat)

func kevin_left() -> bool:
	return retreating and _kevin_aboard

## Tout à sa fin, d'un coup (scène passée).
func settle() -> void:
	started = true
	if kevin_boat == null:
		_send_kevin()
	if not kevin_is_here() and not _kevin_aboard:
		_land_kevin()
	kevin.arrive()
	corentin.arrive()

func finish_retreat() -> void:
	if is_instance_valid(kevin):
		kevin.arrive()
	_run_kevin_home()
	for b: Variant in _parties.keys():
		if is_instance_valid(b):
			_clear_lances(b as HeronBoat)
			_go_home(b as HeronBoat)

func clear() -> void:
	for b: Variant in _parties.keys():
		if is_instance_valid(b):
			_clear_lances(b as HeronBoat)
	for n: Variant in (boats as Array) + [kevin, corentin]:
		if is_instance_valid(n):
			(n as Node).queue_free()
	queue_free()
