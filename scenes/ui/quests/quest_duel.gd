extends StoryQuest

class_name QuestDuel

## Quête 9, « L'îlot du ciel » : Ewen part avec le navire de guerre et trois
## soldats. Deux navires gris amènent leur voile, il débarque, et Kevin propose
## un duel. Pendant qu'on se bat, le guide emporte les six lames, et la mer se
## retire.

enum Part { SAIL, LAND, MEET, FIGHT, SEA }

## Un échange de coups toutes les tant de secondes, et un quart de tour tous
## les tant d'échanges.
const BEAT: float = 1.15
const ROUND: int = 3
## Leur écart, du milieu du duel : en tuiles.
const RING: float = 0.62
const STANCES: Array[Vector2] = [Vector2(0.75, -0.75), Vector2(0.9, 0.5), Vector2(-0.4, 0.95), Vector2(0.95, -0.35)]
const CREW: int = 3

var ship: WarShip = null
var guards: Array[HeronBoat] = []
var struck: int = 0
var life: float = 0.0
var _fighting: bool = false
var _beat: float = 0.0
var _blows: int = 0
var _bar: HealthBar = null

func islet() -> SkyIslet:
	return guide.sky_islet()

func enter() -> void:
	guide.house_corentin()
	guide.forget(SkyIslet.STOLEN)  # reprise avant la fin du duel : le guide est encore là
	islet().find_tanguy()
	guide._cast("nolwenn")
	ship = _ready_ship()
	life = float(value("duel_pv", 110))
	var here: Vector2 = hero().get_boat().position if hero().is_aboard() else hero().position
	if SkyIslet.holds(here) and not hero().is_aboard():
		return  # une partie reprise sur l'îlot : les gardes sont déjà partis
	for t: Array in value("gardes", []):
		guards.append(_moor(HeronCamp.place(t)))

## Le navire de guerre au quai, en état, trois soldats à bord et une place pour
## Ewen.
func _ready_ship() -> WarShip:
	var out: WarShip = null
	for b: Boat in game.marine.boats:
		if b is WarShip and is_instance_valid(b) and not b.is_dead():
			out = b as WarShip
	if hero().is_aboard() and hero().get_boat() == out:
		return out
	var docks: Port = game.marine.nearest_port(HeronCamp.place((value("au_port") as Dictionary)["ewen"]), func(p: Port) -> bool: return p.type_id == "chantier_naval")
	if docks == null:
		docks = game.marine.nearest_port(spot("milieu"))
	if out == null and docks != null:
		out = game.marine.launch("guerre", docks) as WarShip
	if out == null:
		return null
	if SkyIslet.holds(hero().position):
		return out
	if docks != null and Marine.port_beside(out.position) == null:
		out.stop()
		out.position = game.marine.berth_for(docks, out)
	out.health.heal(INF)
	for h: Human in out.passengers.duplicate():
		# (Nolwenn reste à quai pour la scène du port : sa place va à un autre)
		if h.class_id != "soldat" or h.first_name == "Nolwenn" or out.passengers.size() > CREW:
			h.leave_boat(out.landing_place(out.passengers.size()))
	while out.passengers.size() < CREW:
		var h: Human = islet()._spare_soldier(out.passengers)
		if h == null or not h.enter_boat(out):
			break
	return out

func _moor(at: Vector2) -> HeronBoat:
	var b := HeronBoat.new()
	b.moored = true
	b.position = Marine.water_point(at, at)
	game._units_container.add_child(b)
	b.health.max_hp = float(value("pv", 420))
	b.health.hp = b.health.max_hp
	b.health.floor_hp = 1.0
	b.way_out = Marine.water_point(spot("large"), b.position)
	b.attacked.connect(func(_b: Unit, _by: Unit) -> void: game._music_fight())
	b.tree_exited.connect(func() -> void: game.marine.raid_boats.erase(b))
	game.marine.raid_boats.append(b)
	return b

## Passée ou finie : tout le monde est sur l'îlot, et la mer s'est retirée.
func leave() -> void:
	_drop_guards()
	_end_fight()
	islet().finish_theft()
	if not SkyIslet.holds(hero().position) or hero().is_aboard():
		_land_everyone()
	islet().wave()

func _land_everyone() -> void:
	if ship != null and is_instance_valid(ship):
		ship.stop()
		ship.position = Marine.water_point(spot("banniere") + IsoUtils.tile_to_screen(-3.0, -3.0), ship.position)
		for h: Human in ship.passengers.duplicate():
			if not h is Hero:
				SkyIslet.place(h, spot("ewen"))
	SkyIslet.place(hero(), spot("ewen"))
	var i: int = 0
	for h: Human in islet().soldiers():
		h.position = spot("ewen") + Vector2(-46.0 + 40.0 * i, -34.0)
		i += 1

func clear() -> void:
	_drop_guards()
	_end_fight()

func _drop_guards() -> void:
	for b: Variant in guards:
		if is_instance_valid(b) and not (b as HeronBoat).leaving:
			(b as HeronBoat).queue_free()
	guards.clear()

func opening() -> String:
	return "" if hero().is_aboard() or SkyIslet.holds(hero().position) else "scene_port"

# --- Où l'on en est ------------------------------------------------------------------
func part() -> Part:
	if guide._seen.has("scene_mer"):
		return Part.SEA
	if guide._seen.has("scene_kevin"):
		return Part.FIGHT if _fighting else Part.MEET
	return Part.SAIL if count() < total() else Part.LAND

func aboard() -> bool:
	return hero().is_aboard() and hero().get_boat() == ship

func phase() -> int:
	match part():
		Part.FIGHT, Part.SEA:
			return 4
		Part.MEET:
			return 3 if guide.ask() == 0 else StoryGuide.ASK_HERO
	if not aboard():
		return 0 if guide.ask() == 0 or is_busy() else StoryGuide.ASK_HERO
	return 1 if part() == Part.SAIL else 2

func is_busy() -> bool:
	if part() >= Part.FIGHT:
		return true
	if aboard():
		return ship._moving or ship.get_attack_target() != null
	return hero()._moving or hero().get_boat_target() != null

func shows_flag() -> bool:
	return part() < Part.MEET

func total() -> int:
	return guards.size() + struck

func count() -> int:
	return struck

func _next_guard() -> HeronBoat:
	var best: HeronBoat = null
	for b: HeronBoat in guards:
		if best == null or b.position.distance_squared_to(ship.position) < best.position.distance_squared_to(ship.position):
			best = b
	return best

func goal(p: int) -> Variant:
	if p == 0:
		return ship
	if p == 3:
		return islet().kevin
	if p > 3:
		return null
	if not game.marine.selected.has(ship):
		return ship
	return _next_guard() if p == 1 else guide._flag

func place() -> Vector2:
	if not aboard() and part() < Part.MEET:
		return ship.position if ship != null else hero().position
	if part() == Part.SAIL:
		return _next_guard().position
	return spot("milieu")

func takes_order(at: Vector2) -> bool:
	if part() == Part.FIGHT:
		return true  # on ne quitte pas un duel
	if part() != Part.MEET or not islet().kevin.touch_test(at):
		return false
	_start_fight()
	return true

func run(delta: float) -> void:
	islet().run(delta)
	for b: HeronBoat in guards.duplicate():
		if b.health.hp <= b.health.max_hp * 0.5:
			_strike_sail(b)
	if aboard() and not guide._greeted:
		guide._greeted = true
		guide._select_hero()
		game.glide_camera(ship.position)
	if _fighting:
		_run_fight(delta)
	elif part() < Part.MEET and not hero().is_aboard() and SkyIslet.holds(hero().position):
		_drop_guards()
		guide._play_scene("scene_kevin")

## La moitié de sa vie : il amène sa voile et s'en va.
func _strike_sail(b: HeronBoat) -> void:
	guards.erase(b)
	struck += 1
	b.truce = true
	b.leave()
	game.play_sfx("corne", b.position, -6.0)
	if ship != null and ship.get_attack_target() == b:
		ship.stop()
	guide._glide_wait = StoryGuide.LINGER

# --- Le duel --------------------------------------------------------------------------
func _start_fight() -> void:
	_fighting = true
	_beat = BEAT
	game._deselect_all()
	guide._puppy_free()
	_bar = HealthBar.new(58.0)
	_bar.position = Vector2(0.0, -96.0)
	islet().kevin.add_child(_bar)
	if game.music != null:
		game.music.play("tension")
	_take_stance(0)

func _take_stance(n: int) -> void:
	var mid: Vector2 = (IsoUtils.screen_to_tile(spot("kevin")) + IsoUtils.screen_to_tile(spot("ewen"))) * 0.5
	var side: Vector2 = STANCES[n % STANCES.size()] * RING
	var there: Vector2 = IsoUtils.tile_to_screen(mid.x + side.x, mid.y + side.y)
	islet().walk(islet().kevin, [there], SkyIslet.KEVIN_STEP)
	hero().order_move(IsoUtils.tile_to_screen(mid.x - side.x, mid.y - side.y))

func _face_off() -> void:
	islet().kevin.face(hero().position)
	guide._face(hero(), islet().kevin.position)

func _run_fight(delta: float) -> void:
	var kevin: Extra = islet().kevin
	kevin.jabbing = kevin.is_there() and not hero()._moving
	if not kevin.is_there() or hero()._moving:
		return
	_face_off()
	_beat -= delta
	if _beat > 0.0:
		return
	_beat = BEAT
	_blows += 1
	hero()._start_swing(kevin.position - hero().position)
	game.play_sfx("epee", hero().position)
	life -= UnitStats.damage(hero().get_attack(), float(value("duel_defense", 4.0)))
	var full: float = float(value("duel_pv", 110))
	_bar.set_ratio(life / full)
	if life <= full * 0.5:
		_end_fight()
		guide._play_scene("scene_mer")
	elif life <= full * 0.75 and not guide._seen.has("scene_duel"):
		kevin.jabbing = false
		islet().steal()
		guide._play_scene("scene_duel")
	elif _blows % ROUND == 0:
		@warning_ignore("integer_division")
		_take_stance(_blows / ROUND)

func _end_fight() -> void:
	_fighting = false
	if _bar != null and is_instance_valid(_bar):
		_bar.queue_free()
	_bar = null
	if guide._sky_islet != null and islet().kevin != null and is_instance_valid(islet().kevin):
		islet().kevin.jabbing = false

# --- Les gestes -----------------------------------------------------------------------
func gesture(what: String) -> Callable:
	var isle: SkyIslet = islet()
	var bao: Puppy = guide._puppy
	match what:
		"au_port":
			return cut(_gather_at_port)
		"grogne_mer":
			bao.act(&"growl", hero().position + IsoUtils.tile_to_screen(0.0, 14.0), 6.0)
			guide.scene.zoom = 1.35
			guide.scene.look = func() -> Vector2: return bao.position
			return guide._after(1.8)
		"face":
			hero().stop()
			hero().order_move(spot("ewen"))
			var i: int = 0
			for h: Human in isle.soldiers():
				h.order_move(spot("ewen") + Vector2(-46.0 + 40.0 * i, -44.0))
				i += 1
			guide.scene.zoom = 0.95
			guide.scene.look = func() -> Vector2: return spot("milieu")
			return func() -> bool:
				if hero()._moving and guide.scene._shown < 8.0:
					return false
				guide._face(hero(), isle.tanguy.position)
				guide._face(isle.tanguy, hero().position)
				return guide.scene._shown > 1.4
		"kevin_avance":
			isle.walk(isle.kevin, [IsoUtils.tile_to_screen(124.0, 182.0)], SkyIslet.KEVIN_STEP)
			bao.act(&"growl", isle.kevin.position, 5.0)
			guide.scene.zoom = 1.25
			guide.scene.look = func() -> Vector2: return isle.kevin.position
			return func() -> bool:
				guide._face(hero(), isle.kevin.position)
				isle.kevin.face(hero().position)
				return guide.scene._shown > 1.6
		"guide_avance":
			if isle.hood != null:
				isle.walk(isle.hood, [IsoUtils.tile_to_screen(124.9, 181.4)], SkyIslet.KEVIN_STEP)
			guide.scene.zoom = 1.3
			guide.scene.look = func() -> Vector2: return isle.hood.position if is_instance_valid(isle.hood) else isle.kevin.position
			return guide._after(1.6)
		"tourne":
			_take_stance(1)
			return guide._after(1.4)
		"mer_partie":
			isle.finish_theft()
			isle.wave()
			game.play_sfx("vague", hero().position)
			bao.act(&"bark", hero().position + IsoUtils.tile_to_screen(0.0, 8.0), 9.0)
			guide.scene.zoom = 1.4
			guide.scene.look = func() -> Vector2: return bao.position
			return guide._after(2.0)
		"sable":
			for e: Extra in isle.herons + [isle.kevin]:
				e.face_along(IsoUtils.tile_to_screen(0.0, 1.0))
			guide._face(hero(), hero().position + IsoUtils.tile_to_screen(0.0, 1.0))
			guide.scene.zoom = 0.55
			guide.scene.look = func() -> Vector2: return spot("milieu")
			return guide._after(3.2)
	return Callable()

func hurry(what: String) -> void:
	if what == "face":
		hero().stop()
	super.hurry(what)

## Au petit matin, au pied du chantier naval.
func _gather_at_port() -> void:
	if game.clock.is_night():
		game.clock.skip_to(QuestLooted.DAWN)
	var at: Dictionary = value("au_port")
	if SkyIslet.holds(hero().position) or hero().is_aboard():
		return
	SkyIslet.place(hero(), HeronCamp.place(at["ewen"]))
	SkyIslet.place(guide._cast("nolwenn"), HeronCamp.place(at["nolwenn"]))
	var him: Extra = guide.corentin()
	him.position = HeronCamp.place(at["corentin"])
	him.face(hero().position)
	guide._face(guide._cast("nolwenn"), hero().position)
	guide._face(hero(), HeronCamp.place(at["nolwenn"]))
	guide._puppy._reappear()
	game._camera.position = hero().position

func is_done() -> bool:
	return guide._seen.has("scene_mer") and not guide.in_scene()
