extends Node

class_name Weather

## La météo (#58) : tous les temps possibles, qui s'enchaînent au fil de
## l'horloge (#57), avec une transition douce. Chaque temps dure un moment,
## puis cède la place à l'un de ses voisins : jamais de neige juste après la
## canicule. Durées, voisins, fréquences et effets sont dans
## resources/meteo.cfg ; le climat (#72) donne les fréquences de la saison.
##
## La météo change le jeu (décision du PO) : effects() donne, à chaque
## instant, ce qu'elle change (déplacement, récolte, vue, usure, froid).

signal changed(kind: Kind)
## Un éclair pendant l'orage ; strike : il frappe (un arbre, un bâtiment).
signal lightning(strike: bool)

enum Kind { CLEAR, CLOUDY, WINDY, FOG, RAIN, STORM, SNOW, HEAT }

const PATH: String = "res://resources/meteo.cfg"
## Identifiants du fichier de réglages, dans l'ordre de Kind.
const IDS: Array[String] = ["soleil", "nuageux", "vent", "brouillard", "pluie", "orage", "neige", "canicule"]
const NAMES: Array[String] = ["Grand soleil", "Nuageux", "Vent fort", "Brouillard", "Pluie", "Orage", "Neige", "Canicule"]
## Le toast qui annonce le nouveau temps.
const ANNOUNCES: Array[String] = ["Le soleil revient", "Le ciel se couvre", "Le vent se lève", "Le brouillard tombe",
	"Il pleut", "L'orage éclate", "Il neige", "La canicule s'installe"]
const ICONS: Array[Texture2D] = [
	preload("res://assets/shared/ui/weather_clear.png"), preload("res://assets/shared/ui/weather_cloudy.png"),
	preload("res://assets/shared/ui/weather_wind.png"), preload("res://assets/shared/ui/weather_fog.png"),
	preload("res://assets/shared/ui/weather_rain.png"), preload("res://assets/shared/ui/weather_storm.png"),
	preload("res://assets/shared/ui/weather_snow.png"), preload("res://assets/shared/ui/weather_heat.png"),
]
## À l'écran : couverture du ciel (ombres de nuages), force du vent,
## assombrissement, teinte de la lumière.
const CLOUDINESS: Array[float] = [0.0, 1.0, 0.4, 0.5, 0.9, 1.0, 0.8, 0.0]
const WIND: Array[float] = [1.0, 1.1, 2.4, 0.4, 1.3, 2.2, 0.8, 0.6]
const TINTS: Array[Color] = [
	Color(1.0, 1.0, 1.0), Color(0.93, 0.94, 0.97), Color(0.97, 0.97, 0.98), Color(0.92, 0.93, 0.95),
	Color(0.82, 0.85, 0.92), Color(0.7, 0.72, 0.82), Color(0.95, 0.97, 1.02), Color(1.04, 0.98, 0.86),
]

static var _cfg: ConfigFile = null

var current: Kind = Kind.CLEAR
var previous: Kind = Kind.CLEAR
## Avancée de la transition, de 0 (encore l'ancien temps) à 1.
var blend: float = 1.0
## Secondes de jeu avant le prochain changement.
var time_left: float = 0.0
## Faux : le temps ne change plus de lui-même (tests).
var running: bool = true
## Fréquences de la saison, données par le climat (#72) ; vide = celles du
## fichier de réglages.
var season_weights: Dictionary = {}
## Neige au sol (0 à 1) : elle s'accumule pendant la neige et fond ensuite.
var snow_cover: float = 0.0
## Sol mouillé (0 à 1) : pluie et orage ; il sèche ensuite.
var wetness: float = 0.0
## Herbe jaunie par la canicule (0 à 1).
var dryness: float = 0.0
var _rng := RandomNumberGenerator.new()
var _next_flash: float = 8.0
## Secondes de jeu depuis la dernière frappe : au plus une par
## [foudre] ecart_min (recette du sprint 12 : six frappes dans un orage).
var _since_strike: float = INF

## Neige : 3 minutes de jeu pour blanchir, 5 pour fondre. Pluie : le sol
## se mouille en 1 minute et sèche en 4. Canicule : 4 minutes pour jaunir.
const SNOW_IN: float = 180.0
const SNOW_OUT: float = 300.0
const WET_IN: float = 60.0
const WET_OUT: float = 240.0
const DRY_IN: float = 240.0
const DRY_OUT: float = 360.0

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Météo : %s illisible (%s)" % [PATH, error_string(err)])
	return _cfg

## Pendant l'orage, un bateau en mer perd un PV toutes les tant de secondes (#229).
static func sea_storm_seconds() -> float:
	return maxf(0.1, float(cfg().get_value("mer", "orage_pv_secondes", 5.0)))

static func id_of(kind: Kind) -> String:
	return IDS[kind]

static func kind_of(id: String) -> Kind:
	var i: int = IDS.find(id)
	return Kind.CLEAR if i < 0 else i as Kind

func _ready() -> void:
	_rng.randomize()
	time_left = _duration(current)

## Durée tirée d'un temps, en secondes de jeu.
func _duration(kind: Kind) -> float:
	var d: Array = cfg().get_value("durees", id_of(kind), [5, 10])
	return _rng.randf_range(float(d[0]), float(d[1])) * 60.0

## Les temps qui peuvent suivre ce temps.
static func neighbors(kind: Kind) -> Array[Kind]:
	var out: Array[Kind] = []
	for id: Variant in cfg().get_value("voisins", id_of(kind), []):
		out.append(kind_of(str(id)))
	return out

## Fréquence d'un temps en ce moment (saison du climat, sinon le fichier).
func weight(kind: Kind) -> float:
	if season_weights.has(id_of(kind)):
		return float(season_weights[id_of(kind)])
	return float(cfg().get_value("frequences", id_of(kind), 0.0))

## Le temps suivant : un voisin, tiré selon les fréquences. Sans voisin
## possible en cette saison, le soleil (ou des nuages en hiver).
func pick_next() -> Kind:
	var options: Array[Kind] = neighbors(current)
	var total: float = 0.0
	for k: Kind in options:
		total += weight(k)
	if total <= 0.0:
		return Kind.CLOUDY if current == Kind.CLEAR else Kind.CLEAR
	var r: float = _rng.randf() * total
	for k: Kind in options:
		r -= weight(k)
		if r <= 0.0:
			return k
	return options[-1]

func _process(delta: float) -> void:
	advance(delta)

## Fait passer le temps : transition, changement, sol, éclairs.
func advance(delta: float) -> void:
	var trans: float = float(cfg().get_value("transition", "secondes", 30.0))
	blend = minf(1.0, blend + delta / maxf(0.01, trans))
	if running:
		time_left -= delta
		if time_left <= 0.0:
			set_kind(pick_next())
	snow_cover = _approach(snow_cover, 1.0 if amount(Kind.SNOW) > 0.5 else 0.0, delta, SNOW_IN, SNOW_OUT)
	wetness = _approach(wetness, 1.0 if amount(Kind.RAIN) + amount(Kind.STORM) > 0.5 else 0.0, delta, WET_IN, WET_OUT)
	dryness = _approach(dryness, 1.0 if amount(Kind.HEAT) > 0.5 else 0.0, delta, DRY_IN, DRY_OUT)
	_since_strike += delta
	if current == Kind.STORM and blend > 0.5:
		_next_flash -= delta
		if _next_flash <= 0.0:
			var iv: Array = cfg().get_value("foudre", "intervalle", [6, 14])
			_next_flash = _rng.randf_range(float(iv[0]), float(iv[1]))
			var strike: bool = _rng.randf() < float(cfg().get_value("foudre", "chance_frappe", 0.1)) \
				and _since_strike >= float(cfg().get_value("foudre", "ecart_min", 60.0))
			if strike:
				_since_strike = 0.0
			lightning.emit(strike)

static func _approach(v: float, target: float, delta: float, t_in: float, t_out: float) -> float:
	if target > v:
		return minf(target, v + delta / t_in)
	return maxf(target, v - delta / t_out)

## Change de temps, avec une transition douce.
func set_kind(kind: Kind) -> void:
	if kind == current:
		time_left = _duration(kind)
		return
	previous = current
	current = kind
	blend = 0.0
	time_left = _duration(kind)
	_next_flash = 3.0
	changed.emit(kind)

## Tests : change de temps sans transition.
func set_now(kind: Kind) -> void:
	set_kind(kind)
	blend = 1.0

## Débogage (F7) : le temps suivant dans la liste, tout de suite.
func cycle() -> void:
	set_now(((int(current) + 1) % Kind.size()) as Kind)

## Part de ce temps en ce moment (0 à 1), transition comprise.
func amount(kind: Kind) -> float:
	var a: float = blend if current == kind else 0.0
	if previous == kind and previous != current:
		a += 1.0 - blend
	return a

## Valeur d'un effet en ce moment : celle du temps actuel et de l'ancien,
## mêlées pendant la transition. 1 (ou 0 pour le froid) sans effet.
func effect(key: String) -> float:
	var neutral: float = 0.0 if key == "froid" else 1.0
	if previous == current:
		return _fx(current, key, neutral)
	return lerpf(_fx(previous, key, neutral), _fx(current, key, neutral), blend)

static func _fx(kind: Kind, key: String, neutral: float) -> float:
	var fx: Dictionary = cfg().get_value("effets", id_of(kind), {})
	return float(fx.get(key, neutral))

## Couverture du ciel, vent, teinte : mêlés pendant la transition.
func cloudiness() -> float:
	return _mix(CLOUDINESS)

func wind() -> float:
	return _mix(WIND)

func _mix(values: Array[float]) -> float:
	if previous == current:
		return values[current]
	return lerpf(values[previous], values[current], blend)

func tint() -> Color:
	if previous == current:
		return TINTS[current]
	return TINTS[previous].lerp(TINTS[current], blend)

## Épaisseur du brouillard : un voile qui se lève dans la matinée. Épais la
## nuit et à l'aube, il s'éclaircit jusqu'au milieu de la matinée.
static func fog_density(time_of_day: float) -> float:
	if time_of_day >= GameClock.NIGHT_START:
		return 1.0
	return 1.0 - 0.7 * smoothstep(0.04, 0.3, time_of_day)

func display_name() -> String:
	return NAMES[current]

func icon() -> Texture2D:
	return ICONS[current]
