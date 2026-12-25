extends Node

class_name AmbientSound

## Les sons de la nature (#59) : le vent, la pluie, les grillons la nuit, et
## de temps en temps un oiseau ou un hibou. Ils suivent l'heure, le temps
## qu'il fait et la saison ; quand le danger approche, les bêtes se taisent.
##
## Les sons sont fabriqués par tools/music/ambiances.py ; les volumes et les
## rythmes se règlent dans resources/ambiance_sonore.cfg. Ils ont leur propre
## bus, « Nature », et leur propre volume dans les réglages. Comme les
## bruitages, ils s'arrêtent avec la pause.

const CFG_PATH: String = "res://resources/ambiance_sonore.cfg"
const DIR: String = "res://assets/shared/audio/ambiance/%s.ogg"
const LOOPS: Array[String] = ["vent", "pluie", "grillons"]
## Un son qui monte ou descend met ce nombre de secondes réelles, de rien à
## plein : l'averse arrive, elle ne s'allume pas.
const FADE: float = 3.0
## En dessous, une boucle ne s'entend plus : elle s'arrête.
const SILENT: float = 0.002

static var _cfg: ConfigFile = null

## Ce que la nature écoute ; donnés par la partie.
var clock: GameClock = null
var weather: Weather = null
var music: Music = null
## Le volume du moment de chaque boucle, de 0 à 1.
var levels: Dictionary = {}
## Le dernier cri entendu (pour les tests).
var last_call: String = ""

var _players: Dictionary = {}
var _voice: AudioStreamPlayer = null
var _wait: float = 0.0
var _rng := RandomNumberGenerator.new()

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		_cfg.load(CFG_PATH)
	return _cfg

static func stream_of(sound: String) -> AudioStream:
	return load(DIR % sound) as AudioStream

func _ready() -> void:
	# les sons s'arrêtent avec la pause, comme les bruitages
	process_mode = Node.PROCESS_MODE_PAUSABLE
	Music.ensure_buses()
	# son propre hasard : il ne change rien au déroulement de la partie
	_rng.randomize()
	for id: String in LOOPS:
		var p := AudioStreamPlayer.new()
		p.bus = Music.NATURE_BUS
		var stream: AudioStream = stream_of(id)
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
		p.stream = stream
		add_child(p)
		_players[id] = p
		levels[id] = 0.0
	_voice = AudioStreamPlayer.new()
	_voice.bus = Music.NATURE_BUS
	add_child(_voice)
	_wait = _next_wait(1.0, false)

## La valeur d'un réglage du temps qu'il fait, mêlée pendant la transition.
static func _of_weather(w: Weather, key: String) -> float:
	var after: float = _of_kind(w.current, key)
	return after if w.previous == w.current else lerpf(_of_kind(w.previous, key), after, w.blend)

static func _of_kind(kind: Weather.Kind, key: String) -> float:
	var d: Dictionary = cfg().get_value("temps", Weather.id_of(kind), {})
	return float(d.get(key, 0.0))

static func _of_season(key: String, season: int) -> float:
	var shares: Array = cfg().get_value("saisons", key, [1.0, 1.0, 1.0, 1.0])
	return float(shares[posmod(season, shares.size())])

## Un danger est là (la musique le dit) : les bêtes se taisent.
func in_danger() -> bool:
	return music != null and music.current in (cfg().get_value("musique", "sections", []) as Array)

## La part des bêtes qui chantent en ce moment, de 0 à 1 : les grillons la
## nuit (« grillons »), les oiseaux le jour (« oiseaux »).
func animals(who: String) -> float:
	if in_danger() or clock.is_night() != (who == "grillons"):
		return 0.0
	return _of_weather(weather, "betes") * _of_season(who, clock.season_index())

## Le volume que chaque boucle doit atteindre, de 0 à 1.
func targets() -> Dictionary:
	var calm: float = float(cfg().get_value("musique", "danger", 1.0)) if in_danger() else 1.0
	return {
		"vent": _of_weather(weather, "vent") * calm,
		"pluie": _of_weather(weather, "pluie") * calm,
		"grillons": animals("grillons"),
	}

## Le temps réel qui passe (la vitesse de jeu ne presse pas les oiseaux).
func _process(delta: float) -> void:
	if clock == null or weather == null:
		return
	advance(delta / maxf(0.01, Engine.time_scale))

func advance(seconds: float) -> void:
	var goal: Dictionary = targets()
	for id: String in LOOPS:
		levels[id] = move_toward(levels[id], goal[id], seconds / FADE)
		var p: AudioStreamPlayer = _players[id]
		if levels[id] <= SILENT:
			if p.playing:
				p.stop()
			continue
		p.volume_db = linear_to_db(levels[id] * float(cfg().get_value("boucles", id, 1.0)))
		if not p.playing:
			p.play()
	_wait -= seconds
	if _wait > 0.0:
		return
	var night: bool = clock.is_night()
	# le hibou, lui, chante aussi en hiver : seul le temps le fait taire
	var share: float = animals("oiseaux")
	if night:
		share = 0.0 if in_danger() else _of_weather(weather, "betes")
	_wait = _next_wait(share, night)
	if share > 0.0:
		_call(night)

## Le temps jusqu'au prochain cri : plus long quand peu de bêtes chantent.
func _next_wait(share: float, night: bool) -> float:
	var wait: float = _rng.randf_range(float(cfg().get_value("cris", "attente_min", 4.0)),
		float(cfg().get_value("cris", "attente_max", 11.0)))
	if night:
		wait *= float(cfg().get_value("cris", "nuit_attente", 1.0))
	return wait / clampf(share, 0.2, 1.0) if share > 0.0 else wait

## Les bêtes qu'on peut entendre : le coucou, à la belle saison seulement.
func callers(night: bool) -> Array[String]:
	var found: Array[String] = []
	found.assign(cfg().get_value("cris", "nuit" if night else "jour", []) as Array)
	if clock.season_index() >= 2:
		for id: String in cfg().get_value("cris", "belle_saison", []) as Array:
			found.erase(id)
	return found

func _call(night: bool) -> void:
	var choices: Array[String] = callers(night)
	# jamais deux fois de suite le même chant
	if choices.size() > 1:
		choices.erase(last_call)
	if choices.is_empty():
		return
	last_call = choices[_rng.randi_range(0, choices.size() - 1)]
	_voice.stream = stream_of(last_call)
	_voice.pitch_scale = _rng.randf_range(0.94, 1.06)
	# plus ou moins loin
	_voice.volume_db = linear_to_db(float(cfg().get_value("cris", "volume", 0.5)) * _rng.randf_range(0.45, 1.0))
	_voice.play()
