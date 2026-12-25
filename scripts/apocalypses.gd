extends Node

class_name Apocalypses

## Le socle des apocalypses (#60) : il tire le moment, le type, l'épicentre
## et la force de chaque apocalypse, selon le réglage « Apocalypses » de
## l'écran titre (jamais, rare, normale, fréquente : resources/apocalypses.cfg).
## Il les annonce : d'abord la prévision, si le village a de quoi les voir
## venir (la sorcière de la forêt, au village, #183 ; l'observatoire et son
## astronome, #78), puis les signes naturels juste avant le choc,
## enfin le choc lui-même. Ce que fait chaque apocalypse (le séisme, #74)
## est l'affaire de la partie, qui écoute ses signaux.
##
## La prévision ne rate jamais une vraie apocalypse (décision du PO) ; elle
## peut donner de fausses alertes : chaque vraie annonce en entraîne une
## fausse avec la probabilité qui donne le bon taux (4 sur 10 pour la
## sorcière, #183 ; 1 sur 10 pour l'observatoire, #78).

## Une apocalypse annoncée par la prévision (vraie ou fausse).
signal forecast(event: Event)
## Les signes naturels, juste avant le choc (vraie apocalypse seulement).
signal signs(event: Event)
## Le choc.
signal struck(event: Event)
## Une fausse alerte arrive à son terme : rien ne se passe.
signal false_alarm(event: Event)

const CFG_PATH: String = "res://resources/apocalypses.cfg"
const FREQUENCIES: Array[String] = ["jamais", "rare", "normale", "frequente"]
const FREQUENCY_NAMES: Dictionary = {"jamais": "Jamais", "rare": "Rares", "normale": "Normales",
	"frequente": "Fréquentes"}
## Les types d'apocalypse en jeu (le catalogue de #60 en prévoit d'autres) :
## le séisme (#74), la tornade (#75), la pluie de météorites (#77).
const KINDS: Array[String] = ["seisme", "tornade", "meteores", "tsunami"]

## Une apocalypse à venir.
class Event:
	var kind: String = "seisme"
	## Le moment du choc, en secondes de jeu depuis le début de la partie.
	var at: float = 0.0
	## L'épicentre (coordonnées du monde) et le rayon de la zone, en mètres.
	var center: Vector2 = Vector2.ZERO
	var radius: float = 0.0
	var magnitude: int = 1
	## Faux : une fausse alerte de la prévision.
	var real: bool = true
	## Une réplique (#74) : elle suit le choc principal, déjà annoncé.
	var aftershock: bool = false
	var forecast_told: bool = false
	var signs_told: bool = false
	## Qui l'a annoncée (« La sorcière »), et quand.
	var seer: String = ""
	var told_at: float = -1.0
	## Annoncée avec sa zone exacte et sa force (l'observatoire, #78).
	var precise: bool = false

	func to_dict() -> Dictionary:
		return {"type": kind, "t": at, "x": center.x, "y": center.y, "rayon": radius, "magnitude": magnitude,
			"vraie": real, "replique": aftershock, "annoncee": forecast_told, "signes": signs_told,
			"voyant": seer, "dite": told_at, "precise": precise}

	static func from_dict(d: Dictionary) -> Event:
		var e := Event.new()
		e.kind = str(d.get("type", "seisme"))
		e.at = float(d.get("t", 0.0))
		e.center = Vector2(float(d.get("x", 0.0)), float(d.get("y", 0.0)))
		e.radius = float(d.get("rayon", 0.0))
		e.magnitude = int(d.get("magnitude", 1))
		e.real = bool(d.get("vraie", true))
		e.aftershock = bool(d.get("replique", false))
		e.forecast_told = bool(d.get("annoncee", false))
		e.signs_told = bool(d.get("signes", false))
		e.seer = str(d.get("voyant", ""))
		e.told_at = float(d.get("dite", -1.0))
		e.precise = bool(d.get("precise", false))
		return e

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		_cfg.load(CFG_PATH)
	return _cfg

static func num(section: String, key: String, fallback: float = 0.0) -> float:
	return float(cfg().get_value(section, key, fallback))

static func default_frequency() -> String:
	return str(cfg().get_value("frequence", "defaut", "rare"))

## L'écart entre deux apocalypses, en minutes de jeu : [min, max].
static func gap_minutes(frequency: String) -> Array:
	var v: Variant = cfg().get_value("frequence", frequency, [40.0, 60.0])
	return v if v is Array and (v as Array).size() == 2 else [40.0, 60.0]

## Le nom d'un type d'apocalypse : « séisme ».
static func kind_name(kind: String) -> String:
	return str(cfg().get_value(kind, "nom", kind))

## Avec son article : « un séisme », « une tornade ».
static func kind_with_article(kind: String) -> String:
	return str(cfg().get_value(kind, "un", "un " + kind_name(kind)))

## « le séisme annoncé », « la tornade annoncée ».
static func kind_announced(kind: String) -> String:
	return str(cfg().get_value(kind, "annonce", "le %s annoncé" % kind_name(kind)))

## Le toast des signes naturels : « Le ciel s'assombrit au nord : une tornade se forme ».
static func alert_text(kind: String, where: String) -> String:
	var t: String = str(cfg().get_value(kind, "alerte", "Les bêtes fuient {ou} : %s approche" % kind_with_article(kind)))
	return t.replace("{ou}", where)

var game: Node2D = null
var frequency: String = "rare"
var rng: RandomNumberGenerator = null
## Secondes de jeu écoulées (la vitesse de jeu les accélère, #57).
var elapsed: float = 0.0
## Les apocalypses à venir, vraies et fausses, dans l'ordre du moment.
var events: Array[Event] = []
## Le moment de la prochaine vraie apocalypse tirée au sort (-1 : à tirer).
var next_at: float = -1.0
## Qui voit venir les apocalypses (#78) : une fonction qui rend
## {"nom": "La sorcière", "avance": secondes, "fausses": taux 0 à 1,
## "precis": vrai si elle connaît la zone et la force}, ou {}.
var seer: Callable = Callable()
## Les apocalypses déjà arrivées, et les fausses alertes.
var count: int = 0
var false_count: int = 0

func setup(g: Node2D, freq: String, random: RandomNumberGenerator) -> void:
	game = g
	frequency = freq if FREQUENCIES.has(freq) else default_frequency()
	rng = random

func is_on() -> bool:
	return frequency != "jamais"

func _process(delta: float) -> void:
	elapsed += delta
	tick()

## Tire, annonce et déclenche ce dont l'heure est venue.
func tick() -> void:
	if is_on() and next_real() == null:
		_plan_next()
	var info: Dictionary = seer.call() if seer.is_valid() else {}
	for e: Event in events.duplicate():
		if not events.has(e):
			continue
		# la prévision : toute vraie apocalypse, sans exception (#78)
		if e.real and not e.forecast_told and not info.is_empty() \
				and elapsed >= e.at - float(info.get("avance", 0.0)):
			_tell(e, info)
		if e.real and not e.signs_told and elapsed >= e.at - num("signes", "avance", 10.0):
			e.signs_told = true
			signs.emit(e)
		if elapsed >= e.at:
			events.erase(e)
			if e.real:
				if not e.aftershock:
					count += 1
				struck.emit(e)
			else:
				false_count += 1
				false_alarm.emit(e)

## La prochaine vraie apocalypse : son moment, son type, sa zone, sa force.
func _plan_next() -> void:
	var gap: Array = gap_minutes(frequency)
	var minutes: float = rng.randf_range(float(gap[0]), float(gap[1]))
	next_at = maxf(elapsed + minutes * 60.0, num("frequence", "premiere", 20.0) * 60.0)
	var e: Event = make_event(pick_kind(), next_at)
	_insert(e)

## Un type d'apocalypse tiré au sort, parmi ceux que la carte permet : pas
## de tsunami sans mer (#76).
func pick_kind() -> String:
	var kinds: Array[String] = possible_kinds()
	return kinds[rng.randi() % kinds.size()]

func possible_kinds() -> Array[String]:
	var out: Array[String] = []
	for k: String in KINDS:
		if k == "tsunami" and (game == null or not game.has_method("has_sea") or not game.has_sea()):
			continue
		out.append(k)
	return out

## Une apocalypse de ce type à ce moment : épicentre près du village, force
## tirée au sort.
func make_event(kind: String, at: float, magnitude: int = -1) -> Event:
	var e := Event.new()
	e.kind = kind
	e.at = at
	e.magnitude = magnitude if magnitude > 0 else rng.randi_range(int(num(kind, "magnitude_min", 2.0)),
		int(num(kind, "magnitude_max", 5.0)))
	e.radius = num(kind, "rayon_par_magnitude", 24.0) * e.magnitude
	e.center = epicenter()
	return e

## Un point tiré au hasard à « zone village » mètres au plus de la Maison
## commune, sur la carte. Rarement sur elle (décision du PO du 20/12 : un
## séisme peut faire perdre la partie, mais la chance qu'il tombe sur le
## centre du village doit être faible) : à « zone loin_du_centre » mètres
## au moins, sauf une fois sur « 1 / pres_du_centre ».
func epicenter() -> Vector2:
	var home: Vector2 = game._town_center.position if game != null and game._town_center != null else Vector2.ZERO
	var t: Vector2 = IsoUtils.screen_to_tile(home) + epicenter_offset()
	if game != null:
		t.x = clampf(t.x, 2.0, float(game.MAP_W - 3))
		t.y = clampf(t.y, 2.0, float(game.MAP_H - 3))
	return IsoUtils.tile_to_screen(t.x, t.y)

## Le décalage de l'épicentre depuis la Maison commune, en tuiles, avant
## de le ramener sur la carte : dans l'anneau entre « loin_du_centre » et
## « village » mètres, ou, rarement, dans le disque du centre, à surface égale.
func epicenter_offset() -> Vector2:
	var reach: float = Echelle.tiles(num("zone", "village", 120.0))
	var near: float = clampf(Echelle.tiles(num("zone", "loin_du_centre", 40.0)), 0.0, reach)
	var a: float = rng.randf() * TAU
	var lo: float = near
	var hi: float = reach
	if rng.randf() < num("zone", "pres_du_centre", 0.1):
		lo = 0.0
		hi = near
	return Vector2(cos(a), sin(a)) * sqrt(lerpf(lo * lo, hi * hi, rng.randf()))

func _insert(e: Event) -> void:
	events.append(e)
	events.sort_custom(func(a: Event, b: Event) -> bool: return a.at < b.at)

## La prévision dit une vraie apocalypse ; puis, peut-être, une fausse
## alerte, pour que la part des fausses soit celle de la voyante.
func _tell(e: Event, info: Dictionary) -> void:
	e.forecast_told = true
	e.seer = str(info.get("nom", ""))
	e.told_at = elapsed
	e.precise = bool(info.get("precis", false))
	forecast.emit(e)
	var rate: float = clampf(float(info.get("fausses", 0.0)), 0.0, 0.9)
	# p / (1 − p) fausses par vraie : sur dix alertes, p × 10 sont fausses
	var extra: float = rate / (1.0 - rate)
	while extra > 0.0:
		if rng.randf() < minf(1.0, extra):
			_false_alert(info)
		extra -= 1.0

## Une fausse alerte : annoncée tout de suite, pour un moment à venir.
func _false_alert(info: Dictionary) -> void:
	var lead: float = maxf(30.0, float(info.get("avance", 60.0)))
	var e: Event = make_event(pick_kind(), elapsed + rng.randf_range(lead * 0.5, lead))
	e.real = false
	e.forecast_told = true
	e.seer = str(info.get("nom", ""))
	e.told_at = elapsed
	e.precise = bool(info.get("precis", false))
	_insert(e)
	forecast.emit(e)

## Les apocalypses à venir déjà annoncées par la prévision.
func announced() -> Array[Event]:
	var out: Array[Event] = []
	for e: Event in events:
		if e.forecast_told:
			out.append(e)
	return out

## La prochaine vraie apocalypse (pas une réplique), ou null.
func next_real() -> Event:
	for e: Event in events:
		if e.real and not e.aftershock:
			return e
	return null

## Une apocalypse tout de suite (touche de mise au point, tests) : avec ses
## signes (dans « signes avance » secondes), ou sans (le choc sur-le-champ).
func trigger(kind: String = "seisme", with_signs: bool = true, magnitude: int = -1, at: Vector2 = Vector2.INF) -> Event:
	var delay: float = num("signes", "avance", 10.0) if with_signs else 0.0
	var e: Event = make_event(kind, elapsed + delay, magnitude)
	if at != Vector2.INF:
		e.center = at
	if not with_signs:
		e.signs_told = true
	e.forecast_told = true  # la mise au point ne passe pas par la prévision
	_insert(e)
	tick()
	return e

## Une réplique (#74) dans « dans » secondes : plus faible, déjà annoncée.
func add_aftershock(main: Event, delay: float, magnitude: int) -> Event:
	var e := Event.new()
	e.kind = main.kind
	e.at = elapsed + delay
	e.magnitude = maxi(1, magnitude)
	e.radius = num(main.kind, "rayon_par_magnitude", 24.0) * e.magnitude
	e.center = main.center
	e.aftershock = true
	e.forecast_told = true
	_insert(e)
	return e

# --- Sauvegarde (#152) -------------------------------------------------------------------
func to_dict() -> Dictionary:
	var list: Array = []
	for e: Event in events:
		list.append(e.to_dict())
	return {"temps": elapsed, "prochaine": next_at, "a_venir": list, "nombre": count, "fausses": false_count}

func load_dict(d: Dictionary) -> void:
	elapsed = float(d.get("temps", 0.0))
	next_at = float(d.get("prochaine", -1.0))
	count = int(d.get("nombre", 0))
	false_count = int(d.get("fausses", 0))
	events.clear()
	for v: Variant in d.get("a_venir", []):
		if v is Dictionary:
			events.append(Event.from_dict(v))
