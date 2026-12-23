extends Node2D

class_name Puppy

## Bao, le chiot d'Ewen (mode Histoire, demande du PO du 23/12) : un croisé
## labrador noir au collier bleu, qui suit son maître partout. Il marche dans
## ses pas, monte à la proue de sa barque, l'attend à la porte des bâtiments,
## s'assied quand il s'arrête, s'endort si cela dure, et jappe quand Ewen fait
## coucou.
##
## Joueur (demande du PO du 23/12) : quand Ewen ne bouge plus, il saute sur le
## personnage à moins de deux mètres, ami ou ennemi ; chaque saut lui enlève
## 1 % de sa vie, jamais le dernier point. Qu'Ewen s'éloigne, et il le suit.
##
## Il sent les gens (chapitre 2, demande du PO du 23/12) : dès que Kevin
## s'approche, il se hérisse et grogne vers lui, sans plus jouer ; quand passe
## le guide au capuchon, il se tait et se tapit derrière Ewen.
##
## Ce n'est pas une unité : rien ne le vise, il ne compte pas dans la
## population, ne se sélectionne pas et ne s'enregistre pas (il reparaît à
## côté d'Ewen à la reprise). Dessins : tools/pixel-art/make_bao.py.

const GROUP: StringName = &"puppies"
const FAR_HEAD: Texture2D = preload("res://assets/shared/ui/far_bao.png")
const FRAME: Vector2 = Vector2(48.0, 48.0)
## Le point au sol, dans une image.
const FOOT: Vector2 = Vector2(24.0, 38.0)
## Ses dessins : 5 directions, les 3 autres en miroir.
const ART: Dictionary = {
	&"stand": [preload("res://assets/shared/units/bao_stand_e.png"), preload("res://assets/shared/units/bao_stand_se.png"), preload("res://assets/shared/units/bao_stand_s.png"), preload("res://assets/shared/units/bao_stand_ne.png"), preload("res://assets/shared/units/bao_stand_n.png")],
	&"walk": [preload("res://assets/shared/units/bao_walk_e.png"), preload("res://assets/shared/units/bao_walk_se.png"), preload("res://assets/shared/units/bao_walk_s.png"), preload("res://assets/shared/units/bao_walk_ne.png"), preload("res://assets/shared/units/bao_walk_n.png")],
	&"sit": [preload("res://assets/shared/units/bao_sit_e.png"), preload("res://assets/shared/units/bao_sit_se.png"), preload("res://assets/shared/units/bao_sit_s.png"), preload("res://assets/shared/units/bao_sit_ne.png"), preload("res://assets/shared/units/bao_sit_n.png")],
	&"sleep": [preload("res://assets/shared/units/bao_sleep_e.png"), preload("res://assets/shared/units/bao_sleep_se.png"), preload("res://assets/shared/units/bao_sleep_s.png"), preload("res://assets/shared/units/bao_sleep_ne.png"), preload("res://assets/shared/units/bao_sleep_n.png")],
	&"bark": [preload("res://assets/shared/units/bao_bark_e.png"), preload("res://assets/shared/units/bao_bark_se.png"), preload("res://assets/shared/units/bao_bark_s.png"), preload("res://assets/shared/units/bao_bark_ne.png"), preload("res://assets/shared/units/bao_bark_n.png")],
	&"growl": [preload("res://assets/shared/units/bao_growl_e.png"), preload("res://assets/shared/units/bao_growl_se.png"), preload("res://assets/shared/units/bao_growl_s.png"), preload("res://assets/shared/units/bao_growl_ne.png"), preload("res://assets/shared/units/bao_growl_n.png")],
	&"cower": [preload("res://assets/shared/units/bao_cower_e.png"), preload("res://assets/shared/units/bao_cower_se.png"), preload("res://assets/shared/units/bao_cower_s.png"), preload("res://assets/shared/units/bao_cower_ne.png"), preload("res://assets/shared/units/bao_cower_n.png")],
}
const STICK: Texture2D = preload("res://assets/shared/units/bao_baton.png")
## Le bâton dans sa gueule, par direction dessinée, depuis son pied.
const MOUTH: Array[Vector2] = [Vector2(15.0, -12.0), Vector2(10.0, -9.0), Vector2(0.0, -8.0), Vector2(9.0, -19.0), Vector2(0.0, -20.0)]
const FPS: Dictionary = {&"growl": 9.0, &"cower": 10.0, &"stand": 6.0, &"walk": 9.0, &"sit": 5.0, &"sleep": 1.0, &"bark": 5.0}
## Sa place à la proue d'une barque, par direction dessinée, depuis le milieu
## du bateau.
const BOW: Array[Vector2] = [Vector2(38.0, -9.0), Vector2(20.0, 0.0), Vector2(0.0, 9.0), Vector2(26.0, -26.0), Vector2(0.0, -42.0)]

## Il s'arrête à cette distance d'Ewen, comptée sur ses pas, et repart quand
## elle dépasse START : en pixels.
const STOP: float = 46.0
const START: float = 72.0
## Où il reparaît, autour d'Ewen, du mieux au moins bien.
const SIDES: Array[Vector2] = [Vector2(-0.9, 0.3), Vector2(0.9, 0.3), Vector2(-0.7, -0.4), Vector2(0.7, -0.4), Vector2(0.0, -0.6), Vector2(0.0, 0.6)]
## Un pas d'Ewen retenu tous les tant de pixels.
const STEP: float = 10.0
## Plus il est loin, plus il court : tant de fois son retard par seconde,
## entre ces deux vitesses.
const CATCH_UP: float = 4.0
const MIN_SPEED: float = 70.0
const MAX_SPEED: float = 700.0
## Ewen a changé de place d'un coup (il descend de barque, sort d'un
## bâtiment) : le chiot cherche son propre chemin ; de trop loin, il reparaît
## à côté de lui.
const JUMP: float = 120.0
const LOST: float = 1500.0
## Arrêté, il s'assied, puis s'endort, après tant de secondes.
const SIT_AFTER: float = 0.8
const SLEEP_AFTER: float = 14.0
## Le bond pour monter à bord ou en descendre.
const HOP_TIME: float = 0.35
const HOP_HEIGHT: float = 26.0

## Les sauts : à quelle distance (resources/distances.cfg, [bao]), la part de
## vie enlevée, et le point de vie qu'il laisse toujours.
static var POUNCE_TILES: float = Distances.tiles("bao", "saut", 2.0)
const POUNCE_BITE: float = 0.01
const LAST_HP: float = 1.0
## Secondes : avant le premier saut et entre deux, le bond (aller, puis
## retour), et le temps qu'il reste sur lui.
const POUNCE_EVERY: float = 2.0
const POUNCE_LEAP: float = 0.3
const POUNCE_HOLD: float = 0.5
## Debout contre lui, les pattes sur ses jambes : en pixels.
const POUNCE_REST: Vector2 = Vector2(14.0, 9.0)

## Kevin et le guide : qui le fait grogner, qui lui fait peur, et à quelle
## distance (resources/distances.cfg, [bao]).
const FOE: String = "kevin"
const DREAD: String = "guide"
static var GROWL_TILES: float = Distances.tiles("bao", "grogne", 15.0)
static var DREAD_TILES: float = Distances.tiles("bao", "crainte", 12.0)
## Un grognement toutes les tant de secondes.
const GROWL_EVERY: float = 2.4
## Il suit Kevin à cette distance, et se cache à celle-ci derrière Ewen.
const STALK: float = 70.0
const BEHIND: Vector2 = Vector2(27.0, -7.0)
const HIDE_SPEED: float = 170.0

var master: Hero = null
var game: Node = null

## Les pas d'Ewen qu'il n'a pas encore suivis, du plus vieux au plus récent.
var _trail: PackedVector2Array = PackedVector2Array()
var _last: Vector2 = Vector2.INF
var _moving: bool = false
var _still: float = 0.0
var _sector: int = 1
var _clip: StringName = &"sit"
var _time: float = 0.0
var _aboard: bool = false
var _barked: bool = false
var _hop: float = 0.0
var _hop_from: Vector2 = Vector2.ZERO
## Le jeu : sur qui il saute, depuis quand, et la place où il revient.
var _prey: Human = null
var _pounce: float = 0.0
var _pounce_in: float = POUNCE_EVERY
var _bitten: bool = false
var _home: Vector2 = Vector2.ZERO
## La hauteur de son dessin au-dessus de son pied : à bord, en plein bond.
var _lift: float = 0.0
var _sprite: Sprite2D = null
## Ce qu'il ressent : &"" (rien), &"growl", &"bark" ou &"cower" ; envers quel
## point ; et combien de temps encore si la mise en scène l'a voulu.
var _mood: StringName = &""
var _mood_at: Vector2 = Vector2.ZERO
var _mood_left: float = 0.0
var _growl_in: float = 0.0
## Il suit Kevin pas à pas, le temps d'une scène.
var stalking: bool = false
## Il grogne face à Kevin, de l'autre côté du mur : rend où se tenir.
var pacing: Callable = Callable()
## Ce qu'il court chercher, le chemin qui y mène, et ce qu'il rapporte.
var _errand: PackedVector2Array = PackedVector2Array()
var _prize: Texture2D = null
var _stick: Sprite2D = null

func _ready() -> void:
	add_to_group(GROUP)
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	add_child(_sprite)
	_show()

## Il attend au pied d'Ewen.
func join(hero: Hero, the_game: Node) -> void:
	master = hero
	game = the_game
	_reappear()

func is_aboard() -> bool:
	return _aboard

func is_playing() -> bool:
	return _prey != null

func is_walking() -> bool:
	return _moving

func mood() -> StringName:
	return _mood

## La mise en scène : il grogne ou aboie vers ce point (ou dort), tant de
## secondes.
func act(mood_name: StringName, at: Vector2, seconds: float) -> void:
	_mood = mood_name
	_mood_at = at
	_mood_left = seconds
	_growl_in = 0.0

func hold_stick(on: bool, art: Texture2D = STICK) -> void:
	if on and _stick == null:
		_stick = Sprite2D.new()
		_stick.texture = art
		add_child(_stick)
	elif not on and _stick != null:
		_stick.queue_free()
		_stick = null

## Il file chercher cela, là-bas, et le rapporte à Ewen.
func fetch(at: Vector2, art: Texture2D) -> void:
	hold_stick(false)
	_mood = &""
	_prize = art
	_errand = PathGrid.current.find_path(position, at) if PathGrid.current != null else PackedVector2Array()
	_errand.append(at)

func _run_errand(delta: float) -> void:
	var step: float = HIDE_SPEED * 1.5 * delta
	var before: Vector2 = position
	position = position.move_toward(_errand[0], step)
	if position.is_equal_approx(_errand[0]):
		_errand.remove_at(0)
	_moving = true
	_face(position - before)
	if _errand.is_empty():
		hold_stick(true, _prize)
		if game != null:
			game.play_sfx("jappe", position)
		_last = master.outside_position()
		_trail = PathGrid.current.find_path(position, _last) if PathGrid.current != null else PackedVector2Array()
		_trail.append(_last)

func has_stick() -> bool:
	return _stick != null

func clip() -> StringName:
	return _clip

func _process(delta: float) -> void:
	if master == null or not is_instance_valid(master):
		return
	_time += delta
	_lift = 0.0
	if master.is_aboard():
		_prey = null
		_ride(master.get_boat(), delta)
	else:
		if _aboard:
			_land()
		if _hop > 0.0:
			_run_hop(position, delta)
		else:
			_note_steps()
			if not _errand.is_empty():
				_run_errand(delta)
			else:
				_feel(delta)
			if _mood == &"" and _errand.is_empty():
				_play(delta)
				if _prey == null:
					_follow(delta)
	_pick_clip(delta)
	_show()

# --- À pied --------------------------------------------------------------------
func _reappear() -> void:
	_trail.clear()
	_last = master.outside_position()
	position = _place_beside()
	_moving = false
	_still = 0.0

## À côté d'Ewen, là où ni un mur ni l'eau ne gêne ; à défaut, à ses pieds.
func _place_beside() -> Vector2:
	var grid: PathGrid = PathGrid.current
	for side: Vector2 in SIDES:
		var p: Vector2 = _last + side * STOP
		if grid == null or not grid.is_blocked_at(p):
			return p
	return _last

func _note_steps() -> void:
	var at: Vector2 = master.outside_position()
	var gap: float = at.distance_to(_last)
	if gap < STEP:
		return
	if gap > JUMP:
		_trail.clear()
		if position.distance_to(at) > LOST:
			_last = at
			_reappear()
			return
		if PathGrid.current != null:
			_trail = PathGrid.current.find_path(position, at)
	_last = at
	_trail.append(at)

## Ce qui lui reste à courir, en suivant les pas d'Ewen.
func _way_left() -> float:
	var out: float = 0.0
	var from: Vector2 = position
	for p: Vector2 in _trail:
		out += from.distance_to(p)
		from = p
	return out

func _follow(delta: float) -> void:
	var left: float = _way_left()
	# tout près à vol d'oiseau (Ewen revient sur ses pas) : inutile de faire le tour
	if not _moving and left > START and position.distance_to(_last) < STOP:
		_trail = PackedVector2Array([_last])
		left = position.distance_to(_last)
	if left > START:
		_moving = true
	elif left <= STOP + 0.5:
		_moving = false
	if not _moving:
		return
	var step: float = minf(clampf((left - STOP) * CATCH_UP, MIN_SPEED, MAX_SPEED) * delta, left - STOP)
	var before: Vector2 = position
	while step > 0.0 and not _trail.is_empty():
		var d: float = position.distance_to(_trail[0])
		if d > step:
			position = position.move_toward(_trail[0], step)
			break
		position = _trail[0]
		_trail.remove_at(0)
		step -= d
	_face(position - before)

func _face(dir: Vector2) -> void:
	if dir.length_squared() > 0.01:
		_sector = posmod(roundi(dir.angle() / (PI / 4.0)), 8)

# --- Il sent les gens ---------------------------------------------------------------
func _feel(delta: float) -> void:
	_mood_left -= delta
	if _mood_left <= 0.0:
		_mood = &""
		var dread: Extra = Extra.find(get_tree(), DREAD)
		var foe: Extra = Extra.find(get_tree(), FOE)
		if dread != null and Boar.tile_distance(position, dread.position) < DREAD_TILES:
			_mood = &"cower"
			_mood_at = dread.position
		elif foe != null and Boar.tile_distance(position, foe.position) < GROWL_TILES:
			_mood = &"growl"
			_mood_at = foe.position
	if _mood == &"":
		_growl_in = 0.0
		return
	if _prey != null:
		position = _home
		_prey = null
	_pounce_in = POUNCE_EVERY
	var before: Vector2 = position
	if _mood == &"cower":
		# du côté d'Ewen que le guide ne voit pas, un peu en retrait
		var side: float = -1.0 if _mood_at.x > master.outside_position().x else 1.0
		position = position.move_toward(master.outside_position() + BEHIND * Vector2(side, 1.0), HIDE_SPEED * delta)
	elif pacing.is_valid():
		position = position.move_toward(pacing.call(), HIDE_SPEED * delta)
	elif stalking and position.distance_to(_mood_at) > STALK:
		position = position.move_toward(_mood_at, HIDE_SPEED * delta)
	elif not stalking and position.distance_to(_last) > START * 2.0:
		# Ewen est parti : il le rejoint, sans cesser de grogner
		position = position.move_toward(_last, HIDE_SPEED * delta)
	_moving = position.distance_to(before) > 0.05
	if not _moving:
		_trail.clear()
	_face(position - before if _moving else _mood_at - position)
	_growl_in -= delta / maxf(0.01, Engine.time_scale)
	if _growl_in <= 0.0 and _mood in [&"growl", &"bark"] and game != null:
		_growl_in = GROWL_EVERY if _mood == &"growl" else 0.7
		game.play_sfx("grognement" if _mood == &"growl" else "jappe", position)

# --- Il joue -----------------------------------------------------------------------
func _play(delta: float) -> void:
	if master._moving or _moving:
		# Ewen s'en va : il lâche tout et le suit
		_prey = null
		_pounce_in = POUNCE_EVERY
		return
	if _prey == null:
		_pounce_in -= delta
		if _pounce_in > 0.0:
			return
		_pounce_in = POUNCE_EVERY
		_prey = _nearest()
		if _prey == null:
			return
		_pounce = 0.0
		_bitten = false
		_home = position
	if not _can_pounce(_prey):
		position = _home
		_prey = null
		return
	_pounce += delta
	var side: float = -1.0 if _home.x < _prey.position.x else 1.0
	var on: Vector2 = _prey.position + Vector2(side * POUNCE_REST.x, 1.0)
	var back: float = _pounce - POUNCE_LEAP - POUNCE_HOLD
	if _pounce < POUNCE_LEAP:
		_leap(_home, on, _pounce / POUNCE_LEAP, 0.0, POUNCE_REST.y)
	elif back < 0.0:
		position = on
		_lift = POUNCE_REST.y
		if not _bitten:
			_bitten = true
			_bite(_prey)
	elif back < POUNCE_LEAP:
		_leap(on, _home, back / POUNCE_LEAP, POUNCE_REST.y, 0.0)
	else:
		position = _home
		_prey = null
		return
	_face(_prey.position - _home)

func _leap(from: Vector2, to: Vector2, t: float, low: float, high: float) -> void:
	position = from.lerp(to, t)
	_lift = lerpf(low, high, t) + sin(t * PI) * HOP_HEIGHT * 0.6

## 1 % de sa vie, sans jamais prendre le dernier point. Il n'est pas une
## unité : personne ne s'enfuit ni ne riposte.
func _bite(prey: Human) -> void:
	if game != null:
		game.play_sfx("jappe", position)
	prey.take_damage(minf(prey.health.max_hp * POUNCE_BITE, prey.health.hp - LAST_HP), self)

func _can_pounce(h: Human) -> bool:
	return is_instance_valid(h) and h != master and not h.is_dead() and h.is_visible_in_tree() and not h.is_aboard()

## Le personnage le plus proche, à moins de deux mètres, ou null.
func _nearest() -> Human:
	var best: Human = null
	var best_d: float = POUNCE_TILES
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		var h := node as Human
		if h == null or not _can_pounce(h):
			continue
		var d: float = Boar.tile_distance(position, h.position)
		if d <= best_d:
			best_d = d
			best = h
	return best

# --- En barque --------------------------------------------------------------------
## Assis à la proue, tourné comme le bateau. Son pied est posé juste devant
## celui du bateau, pour être dessiné par-dessus.
func _ride(boat: Boat, delta: float) -> void:
	if not _aboard:
		_aboard = true
		_trail.clear()
		_moving = false
		_start_hop(position)
	_sector = posmod(roundi((boat.heading() * Vector2(1.0, 2.0)).angle() / (PI / 4.0)), 8)
	var pick: Array = UnitAnimations.MIRROR_5[_sector]
	var bow: Vector2 = BOW[pick[0]] * Vector2(-1.0 if pick[1] else 1.0, 1.0)
	var foot: Vector2 = boat.position + Vector2(bow.x, 1.0)
	if _hop > 0.0:
		_run_hop(foot, delta)
	else:
		position = foot
	_lift += (1.0 - bow.y) - (0.0 if boat.aground else boat.bob_height())

func _land() -> void:
	_aboard = false
	var from: Vector2 = position
	_reappear()
	if from.distance_to(position) < LOST:
		_start_hop(from)

func _start_hop(from: Vector2) -> void:
	_hop = HOP_TIME
	_hop_from = from

func _run_hop(to: Vector2, delta: float) -> void:
	_hop = maxf(0.0, _hop - delta)
	var t: float = 1.0 - _hop / HOP_TIME
	_lift += sin(t * PI) * HOP_HEIGHT
	_sprite.position = Vector2.ZERO
	if _aboard:
		position = _hop_from.lerp(to, t)
	else:
		_sprite.position = (_hop_from - position) * (1.0 - t)

# --- Ce qu'il fait -------------------------------------------------------------------
func _pick_clip(delta: float) -> void:
	var waving: bool = master.is_waving() and master.is_visible_in_tree()
	if waving and not _barked and game != null:
		game.play_sfx("jappe", position)
	_barked = waving
	_still = 0.0 if _moving or _prey != null or waving or _hop > 0.0 else _still + delta
	var wanted: StringName = &"sit"
	if _hop > 0.0 or _moving:
		wanted = &"walk"
	elif _mood != &"" and not _aboard:
		wanted = _mood
	elif waving or _prey != null:
		wanted = &"bark"
	elif _aboard:
		wanted = &"sit"
	elif _still < SIT_AFTER:
		wanted = &"stand"
	elif _still > SLEEP_AFTER:
		wanted = &"sleep"
	if wanted != _clip:
		_clip = wanted
		_time = 0.0

func _show() -> void:
	var pick: Array = UnitAnimations.MIRROR_5[_sector]
	var tex: Texture2D = ART[_clip][pick[0]]
	var frames: int = roundi(tex.get_width() / FRAME.x)
	_sprite.texture = tex
	_sprite.region_rect = Rect2(Vector2(FRAME.x * (int(_time * FPS[_clip]) % frames), 0.0), FRAME)
	_sprite.flip_h = pick[1]
	_sprite.offset = Vector2(-FOOT.x, -FOOT.y - _lift)
	if _stick != null:
		_stick.position = MOUTH[pick[0]] * Vector2(-1.0 if pick[1] else 1.0, 1.0) - Vector2(0.0, _lift)
		_stick.rotation = 0.12 * sin(_time * 7.0) if _moving else 0.0
		_stick.show_behind_parent = pick[0] >= 3
