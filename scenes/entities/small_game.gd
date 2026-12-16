extends Animal

class_name SmallGame

## Le petit gibier (#51) : le lapin et le cerf. Craintifs, ils broutent en
## errant autour de leur coin et s'enfuient quand un humain approche ou les
## attaque. Décision du PO : ils ne fuient que sur environ 3 tuiles, puis
## s'arrêtent pour brouter ; un chasseur finit donc par les rattraper.
##
## Tués (#39), ils laissent une carcasse de nourriture (#52) : « nourriture »
## dans leur fiche (resources/classes.cfg). Ils ne bloquent pas les humains.
##
## Dessins de profil, tournés vers la droite (le jeu les retourne) :
## tools/pixel-art/make_small_game.py, à retoucher dans l'atelier.

## Sa chute finie, il laisse sa carcasse : le jeu la pose à sa place.
signal fallen(animal: SmallGame)

## Fuite : 9 m (décision du PO : « environ 3 tuiles ») ; un humain à moins de
## 6 m l'inquiète (resources/distances.cfg, #129). Il regarde autour de lui
## deux fois par seconde.
static var FLEE_TILES: float = Distances.tiles("gibier", "fuite", 9.0)
static var ALERT_TILES: float = Distances.tiles("gibier", "alerte", 6.0)
const SCAN_INTERVAL: float = 0.5
## Après une fuite, il broute un moment sans se soucier des humains qui
## approchent (un coup le fait fuir de nouveau).
const CALM_AFTER_FLEE: float = 6.0
const IDLE_FPS: float = 2.0
const WALK_FPS: float = 8.0
const DEATH_FPS: float = 6.0
const DEATH_FRAMES: int = 3
const IDLE_FRAMES: int = 2
const WALK_FRAMES: int = 4

var _scan: float = 0.0
var _calm_left: float = 0.0
var _fallen: bool = false

func _init() -> void:
	super()
	temper = Temper.SHY
	wander_pace = 0.35

func _ready() -> void:
	super._ready()
	_scan = randf() * SCAN_INTERVAL

## À redéfinir : « rabbit » ou « deer », le début du nom de ses dessins.
func art_name() -> String:
	return ""

func _make_animations() -> UnitAnimations:
	var a := UnitAnimations.new()
	var base: String = "res://assets/shared/units/%s_" % (young_art_name() if is_young() else art_name())
	a.add_clip(UnitAnimations.IDLE, [load(base + "idle.png") as Texture2D], IDLE_FRAMES, IDLE_FPS)
	a.add_clip(UnitAnimations.WALK, [load(base + "walk.png") as Texture2D], WALK_FRAMES, WALK_FPS)
	a.add_clip(UnitAnimations.DEATH, [load(base + "death.png") as Texture2D], DEATH_FRAMES, DEATH_FPS, false)
	return a

## À redéfinir : le début du nom des dessins du petit (#69).
func young_art_name() -> String:
	return art_name()

func is_game() -> bool:
	return true

## Petit gibier : il ne pousse personne, et personne ne le pousse.
func crowds_with(_other: Unit) -> bool:
	return false

func _update_state(delta: float) -> void:
	super._update_state(delta)
	if is_dead():
		return
	_calm_left = maxf(0.0, _calm_left - delta)
	_scan -= delta
	if _scan <= 0.0:
		_scan = SCAN_INTERVAL
		if _calm_left <= 0.0:
			var h: Human = _nearest_human()
			if h != null:
				react_to_threat(h)

## L'humain le plus proche à moins de 2 tuiles, ou null.
func _nearest_human() -> Human:
	var best: Human = null
	var best_d: float = ALERT_TILES
	for node: Node in get_tree().get_nodes_in_group(UNIT_GROUP):
		var h := node as Human
		if h == null or h.is_dead() or h.is_sheltered():
			continue
		var d: float = Boar.tile_distance(position, h.position)
		if d < best_d:
			best_d = d
			best = h
	return best

## Il fuit 3 tuiles à l'opposé de la menace (comptées sur la carte, quelle
## que soit la direction à l'écran), puis broute un moment.
func react_to_threat(source: Node2D) -> void:
	if is_dead() or source == null:
		return
	var here: Vector2 = IsoUtils.screen_to_tile(position)
	var away: Vector2 = here - IsoUtils.screen_to_tile(source.position)
	if away.length_squared() < 0.0001:
		away = Vector2.RIGHT.rotated(randf() * TAU)
	var t: Vector2 = here + away.normalized() * FLEE_TILES
	move_to(IsoUtils.tile_to_screen(t.x, t.y))
	speed_factor = 1.0
	alerted.emit(self, false)
	_target = _inside_map(_target)
	_calm_left = CALM_AFTER_FLEE
	_pause = randf_range(wander_pause_min, wander_pause_max)

## Il ne quitte pas la carte en fuyant.
func _inside_map(p: Vector2) -> Vector2:
	var t: Vector2 = IsoUtils.screen_to_tile(p)
	t.x = clampf(t.x, 0.0, float(Boar.MAP_SIZE.x - 1))
	t.y = clampf(t.y, 0.0, float(Boar.MAP_SIZE.y - 1))
	return IsoUtils.tile_to_screen(t.x, t.y)

func _wander() -> void:
	super._wander()
	_target = _inside_map(_target)

## Vrai pendant sa fuite.
func is_fleeing() -> bool:
	return _moving and speed_factor >= 1.0

## Nourriture de sa carcasse : « nourriture » dans sa fiche.
func carcass_food() -> int:
	return roundi(float(UnitStats.class_sheet(class_id).get("nourriture", 0)) * food_share())

## Sa carcasse : entière, puis entamée.
func carcass_textures() -> Array[Texture2D]:
	var base: String = "res://assets/shared/units/%s_" % art_name()
	return [load(base + "carcass.png") as Texture2D, load(base + "carcass_eaten.png") as Texture2D]

func _update_death(delta: float) -> void:
	super._update_death(delta)
	if not _fallen and _death_time >= float(DEATH_FRAMES) / DEATH_FPS:
		_fallen = true
		fallen.emit(self)
