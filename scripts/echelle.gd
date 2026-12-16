extends RefCounted

class_name Echelle

## L'échelle du monde (#124) : le jeu pense en mètres, l'écran en pixels.
## Les réglages sont lus une seule fois dans resources/echelle.cfg.
##
## Une tuile de la grille isométrique (128 × 64 pixels) fait
## metres_par_tuile de côté sur le terrain (3 m). Une distance au sol se
## mesure donc dans l'espace des tuiles, jamais en pixels d'écran : un pas
## vers le bas de l'écran couvre deux fois plus de terrain qu'un pas vers
## la droite.

const PATH: String = "res://resources/echelle.cfg"

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Échelle illisible (%s) : erreur %d" % [PATH, err])
	return _cfg

## Hauteur à l'écran d'un mètre, au zoom 1 (30 : un humain de 1,65 m fait 50 px).
static func pixels_per_metre() -> float:
	return float(cfg().get_value("echelle", "pixels_par_metre", 30.0))

## Côté d'une tuile sur le terrain, en mètres (3).
static func metres_per_tile() -> float:
	return float(cfg().get_value("echelle", "metres_par_tuile", 3.0))

## Taille de la carte, en tuiles. Une partie peut la forcer (tests) avec
## map_override.
static var map_override: Vector2i = Vector2i.ZERO

static func map_size() -> Vector2i:
	if map_override != Vector2i.ZERO:
		return map_override
	return Vector2i(int(cfg().get_value("carte", "largeur", 20)), int(cfg().get_value("carte", "hauteur", 20)))

## Des mètres en tuiles, et l'inverse.
static func tiles(metres: float) -> float:
	return metres / metres_per_tile()

static func metres(tile_count: float) -> float:
	return tile_count * metres_per_tile()

## Une hauteur en mètres, en pixels d'écran au zoom 1.
static func height_px(metres_tall: float) -> float:
	return metres_tall * pixels_per_metre()

## Longueur au sol, en mètres, d'un déplacement à l'écran (en pixels).
static func ground_metres(screen_delta: Vector2) -> float:
	return IsoUtils.screen_to_tile(screen_delta).length() * metres_per_tile()

## Distance au sol entre deux points de l'écran, en mètres.
static func ground_distance(a: Vector2, b: Vector2) -> float:
	return ground_metres(b - a)

## Pixels d'écran parcourus pour un mètre au sol dans la direction `dir`
## (environ 30 vers la droite, 15 vers le bas).
static func pixels_per_ground_metre(dir: Vector2) -> float:
	if dir.length_squared() < 1e-12:
		return 0.0
	return 1.0 / ground_metres(dir.normalized())

## Vitesse à l'écran (pixels par seconde) d'un pas de `speed_mps` mètres par
## seconde au sol, vers `dir` : la même vitesse au sol dans toutes les
## directions.
static func screen_velocity(dir: Vector2, speed_mps: float) -> Vector2:
	if dir.length_squared() < 1e-12:
		return Vector2.ZERO
	return dir.normalized() * speed_mps * pixels_per_ground_metre(dir)
