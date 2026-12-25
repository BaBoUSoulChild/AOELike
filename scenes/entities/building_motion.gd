extends Sprite2D

class_name BuildingMotion

## Ce qui bouge sur un bâtiment : les draps de l'hôpital et la bannière de la
## caserne au vent, les chevaux de l'écurie, la lunette de l'observatoire. Une
## bande d'images côte à côte (tools/pixel-art/make_motion.py et
## make_observatory_v2.py), posée par-dessus le dessin du bâtiment.
## C'est un décor : ni clic, ni effet sur le jeu. Rien ne bouge en pause.

## Le vent : une boucle de WIND_FRAMES images.
const WIND_FRAMES: int = 16
const WIND_STEP: float = 0.11

## La bande de chaque état de dégâts ; un état absent (la ruine) ne montre rien.
var strips: Dictionary = {}
## Coin haut gauche, en pixels du dessin du bâtiment.
var corner: Vector2 = Vector2.ZERO
## Les poses, dans l'ordre : x l'image de la bande, y sa durée en secondes.
var steps: Array[Vector2] = []
## Quand c'est quelqu'un qui le fait bouger : rend vrai tant qu'il est là.
## Sans lui, le morceau revient à sa première pose et y reste. Vide : bouge
## toujours.
var driven: Callable = Callable()
## Durée de la pose en cours déjà écoulée, et son rang.
var _elapsed: float = 0.0
var _step: int = 0

## Un tissu au vent : la bande entière en boucle ; une autre bande en feu.
static func wind(cloth: Texture2D, burning: Texture2D, at: Vector2) -> BuildingMotion:
	var loop: Array[Vector2] = []
	for i: int in WIND_FRAMES:
		loop.append(Vector2(i, WIND_STEP))
	var m := BuildingMotion.new()
	m._setup({DamageStates.State.INTACT: cloth, DamageStates.State.DAMAGED: cloth,
		DamageStates.State.BURNING: burning}, at, WIND_FRAMES, loop)
	return m

## Une bête à l'abri : ses poses à leur rythme ; elle a fui quand il brûle.
static func animal(strip: Texture2D, at: Vector2, frames: int, poses: Array[Vector2]) -> BuildingMotion:
	var m := BuildingMotion.new()
	m._setup({DamageStates.State.INTACT: strip, DamageStates.State.DAMAGED: strip}, at, frames, poses)
	return m

## Un mécanisme : ses poses à leur rythme ; figé dans le dessin quand il brûle.
## `by` : voir `driven`.
static func machine(strip: Texture2D, at: Vector2, frames: int, poses: Array[Vector2], by: Callable = Callable()) -> BuildingMotion:
	var m := animal(strip, at, frames, poses)
	m.driven = by
	return m

func _setup(by_state: Dictionary, at: Vector2, frames: int, poses: Array[Vector2]) -> void:
	strips = by_state
	corner = at
	centered = false
	hframes = frames
	steps = poses

func _ready() -> void:
	# chaque bâtiment part d'un autre moment de la boucle, selon sa place :
	# deux casernes voisines ne battent pas ensemble (et le hasard du jeu
	# n'est pas touché)
	if not driven.is_valid():
		_step = posmod(int(global_position.x * 0.37 + global_position.y * 0.73), steps.size())
	frame = int(steps[_step].x)

## Suit le dessin du bâtiment `base` et son état de dégâts.
func follow(base: Sprite2D, state: DamageStates.State) -> void:
	texture = strips.get(state)
	visible = texture != null
	set_process(visible)
	if visible:
		position = corner - base.texture.get_size() / 2.0 + base.offset

func _process(delta: float) -> void:
	if _step == 0 and driven.is_valid() and not driven.call():
		_elapsed = 0.0
		return
	_elapsed += delta
	while _elapsed >= steps[_step].y:
		_elapsed -= steps[_step].y
		_step = (_step + 1) % steps.size()
	var shown: int = int(steps[_step].x)
	if frame != shown:
		frame = shown
