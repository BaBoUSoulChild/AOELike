extends StoryQuest

class_name QuestPlease

## Quête 11, « S'il te plaît » : sur le quai, Kevin demande de la pierre, et le
## demande bien. Ewen échange l'or de la ville contre de la pierre, puis monte
## à bord du navire de Kevin : la suite se joue à Port-Héron.

const SAIL: float = 1.7
const EVENING: float = 0.61
const GLOW: Color = Color(1.0, 0.55, 0.25)

var kevin: Extra = null
var ship: HeronBoat = null
var _fleet: Array[Galley] = []
var _people: Array[Extra] = []
var _loaded: float = 0.0
var _trading: bool = false
var _sent: bool = false
## La vue reste au large, ou au nord, même quand on parle.
var _far_view: bool = false
var _glow: Node2D = null

## Une forge qui rougeoie, loin dans les ruines : une lueur et sa fumée.
class Embers extends Node2D:
	var _time: float = 0.0

	func _ready() -> void:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat

	func _process(delta: float) -> void:
		_time += delta
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.8 + 0.2 * sin(_time * 3.1)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.55))
		for i in 6:
			draw_circle(Vector2.ZERO, 34.0 + 30.0 * i, Color(GLOW, 0.13 * pulse))
		draw_set_transform(Vector2.ZERO)

## Un navire de Kevin, au mouillage puis en route vers le large.
class Galley extends Node2D:
	var way: Vector2 = Vector2.ZERO
	var _time: float = randf()
	var _hull: Sprite2D = null

	func _ready() -> void:
		_hull = Sprite2D.new()
		_hull.offset = RaidBoat.SPRITE_OFFSET
		_hull.texture = HeronLanding._ship_art("vide0")
		add_child(_hull)

	func _process(delta: float) -> void:
		if way == Vector2.ZERO:
			return
		_time += delta
		position += way * delta
		_hull.texture = HeronLanding._ship_art("monte%d" % (floori(_time * 3.0) % 4), "se")
		_hull.flip_h = true

func enter() -> void:
	guide.house_corentin()

func leave() -> void:
	_settle()
	if hero().is_aboard() and hero().get_boat() == ship:
		hero().leave_boat(spot("ewen"))
	clear()

func clear() -> void:
	if ship != null and is_instance_valid(ship):
		if hero().is_aboard() and hero().get_boat() == ship:
			hero().leave_boat(spot("ewen"))
		ship.queue_free()
	ship = null
	for n: Variant in (_fleet as Array) + (_people as Array) + [_glow]:
		if is_instance_valid(n):
			(n as Node).queue_free()
	_fleet.clear()
	_people.clear()
	kevin = null
	_glow = null

func opening() -> String:
	return "scene_quai"

# --- Le quai ---------------------------------------------------------------------------
## Tous rentrés, une seule fois : ceux de l'îlot, les bateaux, et la flotte de
## Kevin au mouillage.
func _settle() -> void:
	if kevin != null:
		return
	guide.leave_sky_islet()
	if game.clock.is_night():
		game.clock.skip_to(QuestLooted.DAWN)
	var row: int = 0
	for h: Human in game._villagers:
		if not h is Hero and not h.is_dead() and not h.is_aboard() and Boar.tile_distance(h.position, SkyIslet.spot("milieu")) < 9.0:
			SkyIslet.place(h, spot("nolwenn") + Vector2(-60.0 - 34.0 * row, -46.0))
			row += 1
	for b: Boat in game.marine.boats:
		if is_instance_valid(b) and not b.is_dead() and not b.is_stranded():
			b.health.heal(INF)
			if SkyIslet.holds(b.position) or Boar.tile_distance(b.position, SkyIslet.spot("milieu")) < 12.0:
				b.stop()
				var home: Port = game.marine.nearest_port(b.position)
				if home != null:
					b.position = game.marine.berth_for(home, b)
	# le quai et la digue, que la vague a frappés : on a réparé avant de parler
	for b: Building in game._buildings:
		if (b is Port or b is Dike) and is_instance_valid(b) and b.built and not b.is_ruined():
			b.health.heal(INF)
			b._update_damage_state()
	for who: String in ["nolwenn", "tanguy", "soizic", "mineur"]:
		SkyIslet.place(guide._cast(who), spot(who))
	SkyIslet.place(hero(), spot("ewen"))
	kevin = _recruit("kevin", spot("kevin"))
	for t: Array in value("herons", []):
		_recruit("lancier", HeronCamp.place(t))
	var him: Extra = guide.corentin()
	him.arrive()
	him.position = spot("corentin")
	him.face(kevin.position)
	for who: String in ["nolwenn", "tanguy", "soizic", "mineur"]:
		guide._face(guide._cast(who), kevin.position)
	guide._face(hero(), kevin.position)
	_moor()
	guide._puppy._reappear()

func _recruit(who: String, at: Vector2) -> Extra:
	var e := Extra.new(who)
	e.position = at
	game._units_container.add_child(e)
	e.face(spot("ewen"))
	_people.append(e)
	return e

func _moor() -> void:
	var berths: Array = value("navires", [])
	for i in berths.size():
		var at: Vector2 = HeronCamp.place(berths[i])
		if i == int(value("pont", 2)):
			ship = HeronBoat.new()
			ship.truce = true
			ship.moored = true
			ship.position = at
			game._units_container.add_child(ship)
			ship._sprite.scale = Vector2.ONE
			ship._face(IsoUtils.tile_to_screen(-1.0, 0.0))
			continue
		var s := Galley.new()
		s.position = at
		game._units_container.add_child(s)
		_fleet.append(s)

# --- Où l'on en est ------------------------------------------------------------------
func _paid() -> bool:
	return count() >= total()

func total() -> int:
	return int(value("pierre", 600))

func count() -> int:
	return mini(total(), roundi(_loaded * total() / 20.0) * 20)

func phase() -> int:
	if guide._seen.has("scene_depart"):
		return 3
	if _paid():
		return 3 if is_busy() else (2 if guide.ask() == 0 else StoryGuide.ASK_HERO)
	if _trading or is_busy():
		return 1
	return guide.ask()

func is_busy() -> bool:
	return hero()._moving or (_trading and not _paid())

func market() -> Building:
	for b: Building in game._buildings:
		if is_instance_valid(b) and b.type_id == "marche" and not b.is_ruined():
			return b
	return null

func goal(p: int) -> Variant:
	return market() if p < 2 else guide._flag

func place() -> Vector2:
	if _paid():
		return guide._flag.position
	return market().position if market() != null else spot("marche")

func takes_order(at: Vector2) -> bool:
	if _trading or _sent or game._building_at(at) != market() or market() == null:
		return false
	_go_trading()
	return true

func _go_trading() -> void:
	_sent = true
	hero().order_move(spot("marche"))

func run(delta: float) -> void:
	_settle()
	if not _paid():
		if _sent and not _trading and not hero()._moving:
			_sent = is_at(spot("marche"), 2.5)
			_trading = _sent
			guide._provide({"or": int(value("or", 600))})
		if _trading:
			_trade(delta)
		return
	if not guide._seen.has("scene_charge"):
		guide._play_scene("scene_charge")
	elif guide._near_flag() and not hero()._moving:
		guide._play_scene("scene_depart")

## L'or part, la pierre arrive sur les navires.
func _trade(delta: float) -> void:
	var before: int = count()
	_loaded = minf(1.0, _loaded + delta / float(value("chargement", 9.0)))
	var got: int = count() - before
	if got > 0:
		@warning_ignore("integer_division")
		game.pay({"or": mini(game.stock("or"), got * int(value("or", 600)) / total())})
		game.play_sfx("pioche", hero().position, -8.0)

func shows_flag() -> bool:
	return guide._seen.has("scene_charge")

func holds_view() -> bool:
	return _far_view

# --- Les gestes -----------------------------------------------------------------------
func gesture(what: String) -> Callable:
	var bao: Puppy = guide._puppy
	match what:
		"rentre":
			return cut(func() -> void:
				_settle()
				game._camera.position = hero().position)
		"deux_mots":
			kevin.face(hero().position)
			bao.act(&"sit", kevin.position, 6.0)
			guide.scene.zoom = 1.5
			guide.scene.look = func() -> Vector2: return kevin.position
			return guide._after(2.2)
		"quai":
			return cut(func() -> void:
				# le temps de tout charger, le soir tombe
				if game.clock.time_of_day() < EVENING:
					game.clock.skip_to(EVENING)
				SkyIslet.place(hero(), spot("ewen"))
				guide._face(hero(), kevin.position)
				for who: String in ["nolwenn", "tanguy"]:
					SkyIslet.place(guide._cast(who), spot(who))
				bao._reappear()
				game._camera.position = hero().position)
		"nord":
			_light_the_forge()
			_far_view = true
			guide.scene.zoom = 0.75
			guide.scene.look = func() -> Vector2: return _glow.position + Vector2(20.0, -70.0)
			return guide._after(3.6)
		"revient":
			_far_view = false
			guide.scene.zoom = 1.1
			guide.scene.look = guide._hero_place
			return guide._after(1.4)
		"sorciere":
			var her: Extra = _recruit("witch", spot("sorciere"))
			her.face(hero().position)
			guide.scene.zoom = 1.2
			guide.scene.look = func() -> Vector2: return her.position
			return guide._after(1.8)
		"a_bord":
			return cut(_embark)
		"voiles":
			_far_view = true
			game.play_sfx("corne")
			guide.scene.zoom = 0.7
			guide.scene.look = _at_sea
			ship.moored = false
			ship.leaving = true
			ship.order_move(Marine.water_point(spot("large"), ship.position))
			for s: Galley in _fleet:
				s.way = IsoUtils.tile_to_screen(0.0, 1.0) * SAIL * randf_range(0.8, 1.05)
			return guide._after(2.4)
	return Callable()

func _at_sea() -> Vector2:
	return ship.position + Vector2(0.0, -40.0) if ship != null and is_instance_valid(ship) else spot("large")

## Au milieu de ce qui reste de la ville des pillards.
func _northern_ruin() -> Vector2:
	var ruins: Array = game.enemy_camp.producers.filter(func(b: Variant) -> bool: return is_instance_valid(b)) if game.enemy_camp != null else []
	return (ruins[0] as Building).position + Vector2(0.0, 90.0) if not ruins.is_empty() else spot("forge_nord")

func _light_the_forge() -> void:
	if _glow != null:
		return
	_glow = Node2D.new()
	_glow.position = _northern_ruin()
	_glow.add_child(Embers.new())
	_glow.add_child(SmokeColumn.new(Color(0.42, 0.2, 0.18), 330.0))
	game._units_container.add_child(_glow)

## Ewen et Bao sur le navire de Kevin, qui se tient à la barre.
func _embark() -> void:
	hero().stop()
	hero().enter_boat(ship)
	SkyIslet.place(guide._cast("tanguy"), spot("tanguy"))
	kevin.arrive()
	kevin.visible = false
	game._camera.position = ship.position
	guide.scene.zoom = 1.25
	guide.scene.look = _at_sea

func is_done() -> bool:
	return guide._seen.has("scene_depart") and not guide.in_scene()
