extends StoryQuest

class_name QuestRing

## Quête 10, « La digue en rond » : la mer s'est retirée, l'îlot est plat, et la
## pierre de Kevin est là. Tout le monde bâtit le tour de l'îlot ; Kevin sonne
## les trois coups de corne qu'il n'avait pas sonnés, et la vague passe autour.
## On ne peut pas perdre : au bout du temps, la mer en laisse encore un peu.

var line: DikeLine = null
var left: float = 0.0
var _crew: Array[Human] = []
var _posts: Dictionary = {}
var _late: bool = false
## La ville vue d'ici : la vue reste sur elle quand on y parle.
var _over_there: bool = false
var _wave: Tsunami = null

func islet() -> SkyIslet:
	return guide.sky_islet()

func enter() -> void:
	left = float(value("delai", 180.0))
	islet().find_tanguy()
	islet().finish_theft()
	if not SkyIslet.holds(hero().position):
		SkyIslet.place(hero(), SkyIslet.spot("ewen"))
		guide._puppy._reappear()
	guide._cast("nolwenn")  # avant les soldats : son rôle n'ira pas à l'un d'eux
	islet().soldiers()
	_wave = islet().wave()
	line = DikeLine.new()
	line.setup(game, id)
	game._units_container.add_child(line)
	game._units_container.move_child(line, 0)
	line.visible = false
	if line.is_laid():
		islet().use_blocks()
		_man_the_wall()

func leave() -> void:
	line.finish()
	_wave_over()
	clear()
	if game.alarm_on:
		game.end_alarm()

func clear() -> void:
	if line != null and is_instance_valid(line):
		line.queue_free()
	line = null
	guide._puppy_free()

## La vague est passée, d'un coup si la quête est sautée.
func _wave_over() -> void:
	if _wave != null and is_instance_valid(_wave) and _wave.phase == Tsunami.Phase.SIGNS:
		_wave.start()

func opening() -> String:
	return "scene_pierre"

## (un bâtisseur debout sur un tronçon n'est plus sur une case libre)
func stays_out(h: Human) -> bool:
	return h.first_name == "Nolwenn" or _crew.has(h) or SkyIslet.holds(h.position)

func total() -> int:
	return line.total() if line != null else 0

func count() -> int:
	return line.built() if line != null else 0

func seconds_left() -> int:
	return ceili(left)

func phase() -> int:
	if line == null or line.is_closed():
		return 2
	if line.is_laid():
		return 1
	return guide.ask()

func is_busy() -> bool:
	return hero().is_building() or hero().get_build_target() != null or (line != null and line.is_closed())

func goal(p: int) -> Variant:
	if p == 0:
		return line
	return line.next_site(hero().position) if p == 1 else null

func place() -> Vector2:
	return SkyIslet.spot("milieu")

func takes_order(at: Vector2) -> bool:
	if line.is_laid() or not line.touch_test(at):
		return false
	_lay()
	return true

func _lay() -> void:
	guide._provide(line.cost())
	_crew = [hero()]
	_crew.append(islet().find_tanguy())
	_crew.append_array(islet().soldiers())
	line.lay(_crew)
	islet().use_blocks()
	_man_the_wall()
	guide._glide_wait = StoryGuide.LINGER

## Les Hérons se répartissent le tour, à l'intérieur.
func _man_the_wall() -> void:
	if _crew.is_empty():
		_crew = [hero(), islet().find_tanguy()]
		_crew.append_array(islet().soldiers())
	var hands: Array[Extra] = islet().herons.duplicate()
	hands.append(islet().kevin)
	var mid: Vector2 = IsoUtils.screen_to_tile(SkyIslet.spot("milieu"))
	for i in hands.size():
		@warning_ignore("integer_division")
		var t := Vector2(line.tiles[i * line.tiles.size() / hands.size()])
		_posts[hands[i]] = IsoUtils.tile_to_screen(t.x, t.y)
		var inside: Vector2 = t.move_toward(mid, 1.15)
		islet().walk(hands[i], [IsoUtils.tile_to_screen(inside.x, inside.y)], SkyIslet.HERON_STEP)

func run(delta: float) -> void:
	islet().run(delta)
	line.visible = not line.is_laid()
	if not line.is_laid():
		return
	if line.is_closed():
		_rest()
		guide._play_scene("scene_vague")
		return
	left -= delta
	if left <= 0.0:
		left = float(value("rallonge", 60.0))
		game.notify(ToastStack.Category.ALERT, str(value("trop_tard", "")), SkyIslet.spot("milieu"))
	_build(delta)
	if line.built() >= int(value("corne_a", 8)):
		guide._play_scene("scene_corne")

func _build(delta: float) -> void:
	for e: Variant in _posts:
		if is_instance_valid(e) and (e as Extra).is_there():
			(e as Extra).face(_posts[e])
			(e as Extra).jabbing = true
	var site: Dike = line.next_site(islet().kevin.position)
	if site != null and site.add_work(islet().kevin, float(value("aide", 5.0)) * delta, 0.8):
		game._on_building_completed(site, null)
	for h: Human in _crew:
		if is_instance_valid(h) and h.is_idle() and h.can_be_picked():
			var next: Dike = line.next_site(h.position)
			if next != null:
				h.go_build(next)

func _rest() -> void:
	for e: Variant in _posts:
		if is_instance_valid(e):
			(e as Extra).jabbing = false

func holds_view() -> bool:
	return _over_there

# --- Les gestes -----------------------------------------------------------------------
func gesture(what: String) -> Callable:
	var bao: Puppy = guide._puppy
	var kevin: Extra = islet().kevin
	var ear := Callable()
	match what:
		"silence":
			_rest()
			guide.scene.zoom = 1.35
			guide.scene.look = func() -> Vector2: return kevin.position
			ear = guide._after(1.8)
		"trois_cornes":
			for i in 3:
				guide.get_tree().create_timer(0.1 + i * 1.3, true, false, true).timeout.connect(func() -> void: game.play_sfx("corne"))
			kevin.face_along(IsoUtils.tile_to_screen(-0.3, -1.0))
			_stand_in_town()
			ear = func() -> bool:
				if guide.scene._shown > 2.6 and not _over_there:
					_look_at_town()
				return guide.scene._shown > 4.6
		"alarme":
			if not game.alarm_on:
				game.sound_alarm()
			ear = guide._after(2.6)
		"serres":
			_over_there = false
			ear = cut(_huddle)
		"vague":
			_wave.start()
			game.play_sfx("vague")
			game._camera_shake(hero().position, 0.5, 4.0)
			bao.act(&"cower", SkyIslet.spot("milieu") + IsoUtils.tile_to_screen(0.0, 9.0), 6.0)
			guide.scene.zoom = 0.62
			guide.scene.look = func() -> Vector2: return SkyIslet.spot("milieu")
			ear = guide._after(4.6)
		"ville_tient":
			guide.scene.zoom = 0.7
			guide.scene.look = func() -> Vector2: return spot("plage")
			ear = guide._after(3.4)
		"cercle":
			guide.scene.zoom = 1.0
			guide.scene.look = func() -> Vector2: return SkyIslet.spot("milieu")
			ear = guide._after(1.6)
		"bottes":
			bao.pacing = func() -> Vector2: return kevin.position + Vector2(-20.0, 7.0)
			bao.act(&"growl", kevin.position + Vector2(10.0, -10.0), 40.0)
			guide.scene.zoom = 1.5
			guide.scene.look = func() -> Vector2: return kevin.position
			ear = guide._after(2.0)
	return ear

func hurry(what: String) -> void:
	if what == "trois_cornes":
		_look_at_town()
	super.hurry(what)

## Nolwenn et Corentin, sur la digue de la ville.
func _stand_in_town() -> void:
	var her: Human = guide._cast("nolwenn")
	SkyIslet.place(her, spot("nolwenn"))
	var him: Extra = guide.corentin()
	him.position = spot("nolwenn") + Vector2(-58.0, 12.0)
	him.face_along(IsoUtils.tile_to_screen(0.0, 1.0))
	guide._face(her, spot("plage"))

func _look_at_town() -> void:
	_over_there = true
	guide.scene.zoom = 1.0
	guide.scene.look = func() -> Vector2: return (spot("nolwenn") + spot("plage")) * 0.5

## Tout le monde au milieu, serré.
func _huddle() -> void:
	_rest()
	var mid: Vector2 = SkyIslet.spot("milieu")
	var close: Array[Vector2] = [Vector2(-70, 6), Vector2(-96, -22), Vector2(-120, 14), Vector2(-62, -46), Vector2(-84, 48),
		Vector2(98, 16), Vector2(72, -40), Vector2(-40, 76), Vector2(104, 54), Vector2(8, -56), Vector2(128, -22)]
	islet().kevin.arrive()
	islet().kevin.position = mid + Vector2(34, 4)
	SkyIslet.place(hero(), mid + Vector2(-30, 0))
	SkyIslet.place(islet().find_tanguy(), mid + close[0])
	var k: int = 1
	# les bâtisseurs, même debout sur le mur ; pas d'autres venus de la ville
	for h: Human in _crew.filter(func(b: Variant) -> bool: return is_instance_valid(b) and b != hero() and b != islet().tanguy):
		SkyIslet.place(h, mid + close[k % close.size()])
		k += 1
	for e: Extra in islet().herons:
		e.arrive()
		e.position = mid + close[k % close.size()]
		e.face_along(IsoUtils.tile_to_screen(0.0, 1.0))
		k += 1
	islet().kevin.face(hero().position)
	guide._face(hero(), islet().kevin.position)
	guide._puppy._reappear()
	game._camera.position = mid

func is_done() -> bool:
	return guide._seen.has("scene_vague") and not guide.in_scene()
