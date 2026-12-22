extends RefCounted

class_name Climate

## Le climat de la carte (#72) : il décide des saisons, de leur météo, de
## leur froid et du décor (herbe, arbres, insectes). Tout vient de
## resources/climats.cfg ; une saison dure GameClock.MONTHS_PER_SEASON mois.
##
## Le passage d'une saison à l'autre est doux : pendant le premier mois de
## la saison, l'herbe change de teinte peu à peu et les arbres changent un
## par un.

const PATH: String = "res://resources/climats.cfg"
const DEFAULT: String = "tempere"
## L'aspect des arbres, dans l'ordre de ResourceNode.Look.
const TREE_LOOKS: Array[String] = ["vert", "roux", "nus", "fleuri"]

static var _cfg: ConfigFile = null

var id: String = DEFAULT
var seasons: Array = []

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		_cfg.load(PATH)
	return _cfg

## Les climats de l'écran titre, dans l'ordre.
static func ids() -> Array:
	return cfg().get_value("climats", "liste", [DEFAULT])

static func name_of(climate_id: String) -> String:
	return str(cfg().get_value(climate_id, "nom", climate_id))

## Vrai si le climat est déjà jouable ; les autres sont annoncés « bientôt ».
static func is_available(climate_id: String) -> bool:
	return cfg().has_section(climate_id) and bool(cfg().get_value(climate_id, "disponible", false)) \
		and not (cfg().get_value(climate_id, "saisons", []) as Array).is_empty()

## Le climat choisi, ou le tempéré si celui-là n'est pas jouable.
static func make(climate_id: String) -> Climate:
	var c := Climate.new()
	c.id = climate_id if is_available(climate_id) else DEFAULT
	c.seasons = cfg().get_value(c.id, "saisons", [])
	return c

func display_name() -> String:
	return name_of(id)

func season_count() -> int:
	return seasons.size()

## L'indice de la saison dans la liste du climat, depuis l'indice de
## saison de l'horloge (qui compte de 0 à 3 dans l'année).
func season_at(clock_season: int) -> int:
	return posmod(clock_season, maxi(1, seasons.size()))

func _value(season: int, key: String, fallback: Variant) -> Variant:
	if seasons.is_empty():
		return fallback
	return cfg().get_value("%s/%s" % [id, seasons[season_at(season)]], key, fallback)

func season_id(season: int) -> String:
	return str(seasons[season_at(season)]) if not seasons.is_empty() else ""

func season_name(season: int) -> String:
	return str(_value(season, "nom", ""))

func announce(season: int) -> String:
	return str(_value(season, "annonce", season_name(season)))

func cold_day(season: int) -> float:
	return float(_value(season, "froid_jour", 0.0))

func cold_night(season: int) -> float:
	return float(_value(season, "froid_nuit", 1.0))

## Le froid du moment : celui du jour, puis celui de la nuit à mesure que
## la nuit tombe (darkness de 0 à 1).
func cold(season: int, darkness: float) -> float:
	return lerpf(cold_day(season), cold_night(season), clampf(darkness, 0.0, 1.0))

## Les fréquences de la météo pour la saison (Weather.season_weights).
func weather_weights(season: int) -> Dictionary:
	return _value(season, "meteo", {})

func grass_tint(season: int) -> Color:
	return _value(season, "herbe", Color(1, 1, 1, 0))

## L'aspect des arbres : 0 vert, 1 roux, 2 nus, 3 fleuri (ResourceNode.Look).
func tree_look(season: int) -> int:
	return maxi(0, TREE_LOOKS.find(str(_value(season, "arbres", "vert"))))

## La neige de la saison sur les toits et le décor : 0 aucune, 1 tout
## enneigé (clé « neige »).
func snow(season: int) -> float:
	return float(_value(season, "neige", 0.0))

## La neige pendant le passage d'une saison à l'autre.
func snow_at(season: int, progress: float) -> float:
	return lerpf(snow(season - 1), snow(season), smoothstep(0.0, 1.0, progress))

func insects(season: int) -> bool:
	return bool(_value(season, "insectes", true))

## Les fermes donnent-elles en cette saison (#71) ? Rien ne pousse en
## hiver en climat tempéré.
func crops_grow(season: int) -> bool:
	return bool(_value(season, "cultures", true))

## La cueillette des baies en cette saison (#71) : plus abondantes l'été.
func berry_factor(season: int) -> float:
	return float(_value(season, "baies", 1.0))

## La vitesse des prises en cette saison (#224) : l'hiver, le poisson est rare.
func fish_factor(season: int) -> float:
	return float(_value(season, "peche", 1.0))

func falling_leaves(season: int) -> bool:
	return bool(_value(season, "feuilles", false))

## Où en est le passage à la saison en cours, de 0 à 1 : il dure le premier
## mois de la saison (months_into : mois écoulés depuis son début, avec la
## fraction du mois en cours). La première saison de la partie est déjà là.
static func change_progress(months_into: float, first_season: bool) -> float:
	if first_season:
		return 1.0
	return clampf(months_into, 0.0, 1.0)

## La teinte de l'herbe, entre la saison d'avant et celle-ci.
func grass_tint_at(season: int, progress: float) -> Color:
	return grass_tint(season - 1).lerp(grass_tint(season), smoothstep(0.0, 1.0, progress))

## L'aspect d'un arbre pendant le passage : chaque arbre a son tour
## (turn de 0 à 1), il change quand le passage l'atteint.
func tree_look_at(season: int, progress: float, turn: float) -> int:
	return tree_look(season) if turn < progress else tree_look(season - 1)
