extends Animal

class_name Boar

## Le sanglier (#42) : il vit en meute autour d'un arbre, son coin. Il s'y
## promène lentement, dans un rayon d'environ 1,5 tuile, avec des pauses.
## Sa fiche est la classe « sanglier » de resources/classes.cfg.
##
## Sa meute (BoarPack) décide des charges (#43) : il fonce avec elle sur
## l'humain qui entre dans la zone, et rentre quand elle renonce.
##
## Sans meute (sanglier posé à la main, pour les tests), il erre autour de
## l'endroit où il est apparu et n'attaque jamais le premier.

## Errance : entre 0,6 et 1,5 tuile du centre de son coin (jamais sur le
## tronc de l'arbre).
const WANDER_MIN_TILES: float = 0.6
const WANDER_TILES: float = 1.5
## Carte de 20 × 20 tuiles : il ne s'en écarte pas.
const MAP_SIZE: Vector2i = Vector2i(20, 20)

## Dessins (#41) : pour chaque activité, une bande d'images 64 × 48 par
## direction dessinée (est, sud-est, sud, nord-est, nord) ; le jeu retourne
## les autres. Au nouveau style (docs/12-direction-artistique.md), tirés de
## tools/pixel-art/make_animals_v2.py ; ils se retouchent dans l'atelier
## (tools/pixel-editor).
const DIR_NAMES: Array[String] = ["e", "se", "s", "ne", "n"]
const IDLE_FRAMES: int = 2
const IDLE_FPS: float = 2.0
const WALK_FRAMES: int = 4
const WALK_FPS: float = 8.0
const ATTACK_FRAMES: int = 4
const ATTACK_FPS: float = 12.0
const HURT_FRAMES: int = 2
const HURT_FPS: float = 12.0
const DEATH_FRAMES: int = 4
const DEATH_FPS: float = 8.0
## Cadrage du dessin (lu aussi par l'atelier) : le point au sol est en
## (32, 33) dans l'image, montrée à l'échelle 1 (pixels réguliers).
const SPRITE_SCALE: float = 1.0
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -9.0)
## Zone de clic sur le corps (en plus du losange au sol), calée sur le dessin.
const HIT_RECT: Rect2 = Rect2(-22.0, -22.0, 44.0, 26.0)

## Nourriture de sa carcasse, si sa fiche n'en donne pas (#52).
const DEFAULT_FOOD: int = 100

## Sa chute finie (le dessin de mort joué), il laisse sa carcasse : le jeu
## la pose à sa place (#52).
signal fallen(boar: Boar)

## Un seul jeu d'animations, partagé par tous les sangliers ; un autre pour
## les marcassins (#69).
static var _shared_anims: UnitAnimations = null
static var _young_anims: UnitAnimations = null

## Sa meute, ou null.
var pack: BoarPack = null
var _fallen: bool = false

func _init() -> void:
	super()  # réglages de l'animal (faction sauvage)
	class_id = "sanglier"
	sprite_scale = SPRITE_SCALE
	sprite_offset = SPRITE_OFFSET
	hit_rect = HIT_RECT

func _make_animations() -> UnitAnimations:
	if is_young():
		if _young_anims == null:
			_young_anims = _build_anims("boarlet")
		return _young_anims
	if _shared_anims == null:
		_shared_anims = UnitAnimations.new()
		_shared_anims.add_clip(UnitAnimations.IDLE, textures("idle"), IDLE_FRAMES, IDLE_FPS)
		_shared_anims.add_clip(UnitAnimations.WALK, textures("walk"), WALK_FRAMES, WALK_FPS)
		_shared_anims.add_clip(UnitAnimations.ATTACK, textures("attack"), ATTACK_FRAMES, ATTACK_FPS, false)
		_shared_anims.add_clip(UnitAnimations.HURT, textures("hurt"), HURT_FRAMES, HURT_FPS, false)
		_shared_anims.add_clip(UnitAnimations.DEATH, textures("death"), DEATH_FRAMES, DEATH_FPS, false)
	return _shared_anims

static func _build_anims(art: String) -> UnitAnimations:
	var a := UnitAnimations.new()
	a.add_clip(UnitAnimations.IDLE, textures("idle", art), IDLE_FRAMES, IDLE_FPS)
	a.add_clip(UnitAnimations.WALK, textures("walk", art), WALK_FRAMES, WALK_FPS)
	a.add_clip(UnitAnimations.ATTACK, textures("attack", art), ATTACK_FRAMES, ATTACK_FPS, false)
	a.add_clip(UnitAnimations.HURT, textures("hurt", art), HURT_FRAMES, HURT_FPS, false)
	a.add_clip(UnitAnimations.DEATH, textures("death", art), DEATH_FRAMES, DEATH_FPS, false)
	return a

## Rentrer à l'arbre : au trot, pas à toute allure.
const HOMEWARD_PACE: float = 0.7

## Il rejoint la charge de sa meute (#43) : il fonce sur la cible et ne la
## lâche qu'au signal de la meute (la laisse), pas à la limite de sa vue.
func join_charge(who: Unit) -> void:
	if is_dead() or get_attack_target() == who:
		return
	if attack(who, false):
		_chase_limit = INF
		alerted.emit(self, true)

## Sa meute renonce : il rentre à son arbre, puis reprend son errance.
func go_home() -> void:
	if is_dead():
		return
	move_to(random_spot(home))
	speed_factor = HOMEWARD_PACE

## Nourriture de sa carcasse : « nourriture » dans sa fiche (classes.cfg).
func carcass_food() -> int:
	return roundi(float(UnitStats.class_sheet(class_id).get("nourriture", DEFAULT_FOOD)) * food_share())

## Comment sa carcasse est couchée : [direction dessinée, retournée].
func carcass_look() -> Array:
	return UnitAnimations.MIRROR_5[_sector]

func _update_death(delta: float) -> void:
	super._update_death(delta)
	if not _fallen and _death_time >= float(DEATH_FRAMES) / DEATH_FPS:
		_fallen = true
		fallen.emit(self)

## Les 5 bandes d'une activité (« idle », « walk »… ou « carcass »).
## art : « boar », ou « boarlet » pour le marcassin (#69).
static func textures(activity: String, art: String = "boar") -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for d: String in DIR_NAMES:
		out.append(load("res://assets/shared/units/%s_%s_%s.png" % [art, activity, d]) as Texture2D)
	return out

## Un point au hasard autour de son coin, en tuiles puis à l'écran : la vue
## isométrique transforme le cercle en ellipse couchée. Avec `from` (#131),
## un point libre que l'on voit d'ici, en ligne droite : on flâne autour de
## son arbre sans faire le tour d'un bosquet. Sans point possible, `from`.
static func random_spot(center: Vector2, rng: RandomNumberGenerator = null, reach: float = WANDER_TILES,
		from: Vector2 = Vector2.INF) -> Vector2:
	var home_tile: Vector2 = IsoUtils.screen_to_tile(center)
	var grid: PathGrid = PathGrid.current if from != Vector2.INF else null
	for attempt in 12:
		var a: float = (rng.randf() if rng != null else randf()) * TAU
		var u: float = rng.randf() if rng != null else randf()
		var r: float = sqrt(lerpf(WANDER_MIN_TILES * WANDER_MIN_TILES, reach * reach, u))
		var t: Vector2 = home_tile + Vector2(cos(a), sin(a)) * r
		if not IsoUtils.in_bounds(IsoUtils.round_tile(t), MAP_SIZE):
			continue
		var spot: Vector2 = IsoUtils.tile_to_screen(t.x, t.y)
		if grid != null and (grid.is_blocked_at(spot)
				or not grid.line_clear(PathGrid.cell_space(from), PathGrid.cell_space(spot), true)):
			continue
		return spot
	return center if grid == null else from

## Distance en tuiles entre deux points de l'écran.
static func tile_distance(a: Vector2, b: Vector2) -> float:
	return IsoUtils.screen_to_tile(a).distance_to(IsoUtils.screen_to_tile(b))

## La nuit, il s'éloigne davantage de son arbre (#57) : jusqu'à 2,1 tuiles.
const NIGHT_WANDER: float = 1.4

func _wander() -> void:
	if _follow_parent():
		return
	var reach: float = WANDER_TILES * lerpf(1.0, NIGHT_WANDER, Conditions.darkness)
	var spot: Vector2 = random_spot(home, null, reach, position)
	if spot == position:
		# son arbre au milieu d'un bosquet serré (#131) : il se faufile entre
		# les troncs, tout droit, comme avant
		move_to(random_spot(home, null, reach))
		direct_walk = true
	else:
		move_to(spot)
	speed_factor = wander_pace
