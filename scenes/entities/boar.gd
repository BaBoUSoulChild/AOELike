extends Animal

class_name Boar

## Le sanglier (#42) : il vit en meute autour d'un arbre, son coin. Il s'y
## promène lentement, dans un rayon d'environ 1,5 tuile, avec des pauses.
## Sa fiche est la classe « sanglier » de resources/classes.cfg.
##
## Sans meute (sanglier posé à la main, pour les tests), il erre autour de
## l'endroit où il est apparu.

## Errance : entre 0,6 et 1,5 tuile du centre de son coin (jamais sur le
## tronc de l'arbre).
const WANDER_MIN_TILES: float = 0.6
const WANDER_TILES: float = 1.5
## Carte de 20 × 20 tuiles : il ne s'en écarte pas.
const MAP_SIZE: Vector2i = Vector2i(20, 20)

## Sa meute, ou null.
var pack: BoarPack = null

func _init() -> void:
	super()  # réglages de l'animal (faction sauvage, rectangle brun)
	class_id = "sanglier"

## Un point au hasard autour de son coin, en tuiles puis à l'écran : la vue
## isométrique transforme le cercle en ellipse couchée.
static func random_spot(center: Vector2, rng: RandomNumberGenerator = null) -> Vector2:
	var home_tile: Vector2 = IsoUtils.screen_to_tile(center)
	for attempt in 12:
		var a: float = (rng.randf() if rng != null else randf()) * TAU
		var u: float = rng.randf() if rng != null else randf()
		var r: float = sqrt(lerpf(WANDER_MIN_TILES * WANDER_MIN_TILES, WANDER_TILES * WANDER_TILES, u))
		var t: Vector2 = home_tile + Vector2(cos(a), sin(a)) * r
		if IsoUtils.in_bounds(IsoUtils.round_tile(t), MAP_SIZE):
			return IsoUtils.tile_to_screen(t.x, t.y)
	return center

## Distance en tuiles entre deux points de l'écran.
static func tile_distance(a: Vector2, b: Vector2) -> float:
	return IsoUtils.screen_to_tile(a).distance_to(IsoUtils.screen_to_tile(b))

func _wander() -> void:
	move_to(random_spot(home))
	speed_factor = wander_pace
