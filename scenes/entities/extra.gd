extends Node2D

class_name Extra

## Un figurant du mode Histoire : Kevin, ses Hérons, le guide. Il marche où la
## mise en scène l'envoie, et c'est tout : ce n'est pas une unité, rien ne le
## vise, il ne se sélectionne pas, ne compte pas et ne s'enregistre pas.
## Dessins : tools/pixel-art/make_herons.py.

const GROUP: StringName = &"extras"
const ART: String = "%s_walk_%s"
const VIEWS: Array[String] = ["e", "se", "s", "ne", "n"]
const FRAME: Vector2 = Vector2(64.0, 92.0)
## Le point au sol, dans une image.
const FOOT: Vector2 = Vector2(32.0, 89.0)
const FPS: float = 7.0
## L'image de la marche où les pieds sont joints : arrêté.
const REST: int = 1
const FADE_TIME: float = 0.6
const JAB: float = 9.0
const JAB_RATE: float = 5.2

static var _art: Dictionary = {}

var who: String = ""
## La taille d'une image de sa bande, et son point au sol (l'âne du marchand
## est plus large qu'un homme, #87).
var frame: Vector2 = FRAME
var foot: Vector2 = FOOT
## Le dessin de sa marche, s'il change de tenue en gardant son rôle.
var look: String = ""
var walking: bool = false
## Il donne des coups de lance devant lui.
var jabbing: bool = false
## Assis ou blessé : ce dessin-là, et plus de marche.
var _seat: Texture2D = null
var _sector: int = 6
var _time: float = 0.0
var _path: PackedVector2Array = PackedVector2Array()
var _speed: float = 0.0
var _fade: float = 0.0
var _vanish_in: float = 0.0
var _sprite: Sprite2D = null

## Celui-ci, s'il est sur la carte et visible, ou null.
static func find(tree: SceneTree, role: String) -> Extra:
	for n: Node in tree.get_nodes_in_group(GROUP):
		if (n as Extra).who == role and (n as Extra).is_visible_in_tree() and not n.is_queued_for_deletion():
			return n as Extra
	return null

static func strips(role: String) -> Array:
	if not _art.has(role):
		_art[role] = VIEWS.map(func(v: String) -> Texture2D: return Art.texture("units", ART % [role, v]))
	return _art[role]

static func far_head(role: String) -> Texture2D:
	return Art.texture("ui", "far_%s" % role)

func _init(role: String = "") -> void:
	who = role

func _ready() -> void:
	add_to_group(GROUP)
	_time = randf()
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.offset = -foot
	_sprite.region_enabled = true
	add_child(_sprite)
	_show()

## En pixels par seconde, le long de ce chemin.
func walk(path: PackedVector2Array, speed: float) -> void:
	_path = path
	_speed = speed
	walking = not path.is_empty()

func sit_down(art: Texture2D) -> void:
	_seat = art
	jabbing = false

func stand_up() -> void:
	_seat = null

func is_seated() -> bool:
	return _seat != null

## Vrai si ce point de la carte touche son dessin.
func touch_test(world_pos: Vector2) -> bool:
	return Rect2(position - Vector2(34.0, 74.0), Vector2(68.0, 88.0)).has_point(world_pos)

func is_there() -> bool:
	return _path.is_empty()

## Au bout de son chemin, tout de suite.
func arrive() -> void:
	if not _path.is_empty():
		position = _path[-1]
	_path.clear()
	walking = false

func face(point: Vector2) -> void:
	face_along(point - position)

func face_along(dir: Vector2) -> void:
	if dir.length_squared() > 0.01:
		_sector = posmod(roundi(dir.angle() / (PI / 4.0)), 8)

## Il s'efface, puis s'en va.
func vanish() -> void:
	if _fade <= 0.0:
		_fade = FADE_TIME

func vanish_after(seconds: float) -> void:
	_vanish_in = seconds

func _process(delta: float) -> void:
	_time += delta
	if _vanish_in > 0.0:
		_vanish_in -= delta
		if _vanish_in <= 0.0:
			vanish()
	var step: float = _speed * delta
	while step > 0.0 and not _path.is_empty():
		var d: float = position.distance_to(_path[0])
		face_along(_path[0] - position)
		if d > step:
			position = position.move_toward(_path[0], step)
			break
		position = _path[0]
		_path.remove_at(0)
		step -= d
		walking = not _path.is_empty()
	if _fade > 0.0:
		_fade -= delta
		modulate.a = clampf(_fade / FADE_TIME, 0.0, 1.0)
		if _fade <= 0.0:
			queue_free()
	_show()

func _show() -> void:
	if _seat != null:
		_sprite.texture = _seat
		_sprite.region_rect = Rect2(Vector2.ZERO, FRAME)
		_sprite.flip_h = false
		_sprite.offset = -FOOT
		return
	var pick: Array = UnitAnimations.MIRROR_5[_sector]
	_sprite.texture = strips(who if look == "" else look)[pick[0]]
	var f: int = int(_time * FPS) % 4 if walking else REST
	_sprite.region_rect = Rect2(Vector2(frame.x * f, 0.0), frame)
	_sprite.flip_h = pick[1]
	# retourné, le dessin garde son pied au même point
	_sprite.offset = Vector2(-foot.x if not pick[1] else foot.x - frame.x, -foot.y)
	_sprite.position = Vector2.RIGHT.rotated(_sector * PI / 4.0) * JAB * maxf(0.0, sin(_time * JAB_RATE)) if jabbing else Vector2.ZERO
