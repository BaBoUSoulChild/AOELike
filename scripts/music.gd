extends Node

class_name Music

## La musique et les bruitages, en 8 bits (demande du PO du 19/12/2026).
##
## Les sons sont fabriqués par du code, pas enregistrés : tools/music/
## (partitions.py, puis build.py) rend chaque section et chaque bruitage en
## OGG et écrit resources/musique.cfg. Ce nœud est le chef d'orchestre : il
## écoute les événements de la partie et change de section, soit
## « brutalement » (coupure nette, au milieu de la phrase), soit « à la
## mesure » (à la fin de la mesure en cours, pour que ça reste musical).
##
## Sections : paix (le jour), nuit, alerte (une vague est annoncée, une
## mesure de sirène), tension (l'attente de la vague), combat, victoire
## (une fois, puis le calme revient), quête réussie (de même), défaite (une fois, puis le silence).
##
## Le temps compté ici est le temps réel : la musique ne s'arrête pas avec la
## pause et n'accélère pas avec la vitesse de jeu.

const CFG_PATH: String = "res://resources/musique.cfg"
const MUSIC_BUS: String = "Musique"
const SFX_BUS: String = "Bruitages"
## Les sons de la nature (AmbientSound).
const NATURE_BUS: String = "Nature"
## La section « suite » qui veut dire : paix le jour, nuit la nuit.
const CALM: String = "calme"
## Sans coup porté depuis ce nombre de secondes, et sans vague en cours, le
## combat s'arrête et le calme revient (à la mesure).
const FIGHT_CALM: float = 15.0
## Bruitages joués en même temps, au plus (les autres sont sautés).
const SFX_VOICES: int = 8
## Un même bruitage ne repart pas avant ce délai (secondes) : dix villageois
## qui coupent du bois ne font pas un mur de bruit.
const SFX_COOLDOWN: Dictionary = {
	"hache": 0.12, "pioche": 0.12, "marteau": 0.15, "epee": 0.1, "coup": 0.15, "arc": 0.08, "fleche": 0.08,
	"piece": 0.3, "foudre": 1.0, "ecroulement": 0.5, "grondement": 0.5, "fracas": 0.8, "meteorite": 0.15,
}
## Après le choc d'un séisme, sa musique dure ce nombre de secondes, puis le
## calme revient (à la mesure) ; une réplique la relance.
const QUAKE_MUSIC: float = 20.0
## Distance (pixels du monde) au-delà de laquelle un bruitage ne s'entend
## plus : on entend ce qui se passe à l'écran.
const SFX_RANGE: float = 1400.0

static var _cfg: ConfigFile = null

## La section qui joue (vide : silence).
var current: String = ""
## La section qui attend la fin de la mesure (vide : rien en attente).
var pending: String = ""
## Toutes les sections lancées, dans l'ordre (pour les tests et le débogage).
var history: Array[String] = []
var night: bool = false
var wave_active: bool = false
## Une vague est annoncée et pas encore là : après un séisme, on revient à
## la tension plutôt qu'au calme.
var wave_coming: bool = false
var over: bool = false
## Pour les tests : un temps imposé (secondes) ; négatif, le temps réel.
var fake_time: float = -1.0

var _player: AudioStreamPlayer = null
var _started: float = 0.0
var _pending_at: float = -1.0
var _last_fight: float = -INF
var _quake_at: float = -INF
var _sfx_ui: AudioStreamPlayer = null
var _sfx_pool: Array[AudioStreamPlayer2D] = []
var _last_sfx: Dictionary = {}
var _streams: Dictionary = {}

## Le fichier des sections, lu une fois.
static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		_cfg.load(CFG_PATH)
	return _cfg

## Les trois bus de son (Musique, Bruitages, Nature), créés au premier besoin, avec le
## volume choisi dans les réglages.
static func ensure_buses() -> void:
	for bus: String in [MUSIC_BUS, SFX_BUS, NATURE_BUS]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			var i: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bus)
			AudioServer.set_bus_send(i, "Master")
	apply_volumes()

## Applique les volumes des réglages aux trois bus.
static func apply_volumes() -> void:
	Settings.ensure_loaded()
	_set_bus_level(MUSIC_BUS, Settings.music_scale())
	_set_bus_level(SFX_BUS, Settings.sfx_scale())
	_set_bus_level(NATURE_BUS, Settings.nature_scale())

static func _set_bus_level(bus: String, scale: float) -> void:
	var i: int = AudioServer.get_bus_index(bus)
	if i == -1:
		return
	AudioServer.set_bus_mute(i, scale <= 0.0)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(scale, 0.0001)))

func _ready() -> void:
	# la musique continue pendant la pause et les menus
	process_mode = Node.PROCESS_MODE_ALWAYS
	ensure_buses()
	_player = AudioStreamPlayer.new()
	_player.bus = MUSIC_BUS
	add_child(_player)
	_sfx_ui = AudioStreamPlayer.new()
	_sfx_ui.bus = SFX_BUS
	add_child(_sfx_ui)
	for i in SFX_VOICES:
		var p := AudioStreamPlayer2D.new()
		p.bus = SFX_BUS
		p.max_distance = SFX_RANGE
		p.attenuation = 1.5
		# les bruitages, eux, s'arrêtent avec la pause
		p.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(p)
		_sfx_pool.append(p)

## Le temps réel, en secondes.
func now() -> float:
	return fake_time if fake_time >= 0.0 else Time.get_ticks_msec() / 1000.0

static func has_section(section: String) -> bool:
	return cfg().has_section(section) and section != "bruitages"

## La durée d'une mesure de cette section (secondes).
static func bar_of(section: String) -> float:
	return float(cfg().get_value(section, "mesure", 2.0))

## Le temps à attendre, depuis « elapsed » secondes de jeu de la section,
## jusqu'à la fin de la mesure en cours (0 pile sur une barre de mesure).
static func wait_to_bar(elapsed: float, bar: float) -> float:
	if bar <= 0.0:
		return 0.0
	var into: float = fmod(maxf(elapsed, 0.0), bar)
	return 0.0 if into < 0.001 else bar - into

## Paix le jour, nuit la nuit.
func calm_section() -> String:
	return "nuit" if night else "paix"

## Lance une section : « brutal » coupe tout de suite, « mesure » attend la
## fin de la mesure de la section en cours.
func play(section: String, mode: String = "brutal") -> void:
	if section == CALM:
		section = calm_section()
	if section != "" and not has_section(section):
		push_warning("Musique : section inconnue « %s »" % section)
		return
	if mode == "mesure" and current != "":
		if section == current and pending == "":
			return
		pending = section
		_pending_at = now() + wait_to_bar(now() - _started, bar_of(current))
		return
	_start(section)

func _start(section: String) -> void:
	pending = ""
	_pending_at = -1.0
	current = section
	_started = now()
	history.append(section)
	if section == "":
		_player.stop()
		return
	var stream: AudioStream = _stream(str(cfg().get_value(section, "fichier", "")))
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = bool(cfg().get_value(section, "boucle", true))
	_player.stream = stream
	_player.play()

func _stream(path: String) -> AudioStream:
	if not _streams.has(path):
		_streams[path] = load(path) if path != "" and ResourceLoader.exists(path) else null
	return _streams[path]

func _process(_delta: float) -> void:
	var t: float = now()
	if pending != "" and t >= _pending_at:
		_start(pending)
		return
	if current == "":
		return
	# une phrase jouée une fois (alerte, victoire, défaite) : sa suite
	if not bool(cfg().get_value(current, "boucle", true)):
		if t - _started >= float(cfg().get_value(current, "longueur", 0.0)) and pending == "":
			_start(str(cfg().get_value(current, "suite", "")).replace(CALM, calm_section()))
		return
	# le séisme est passé : le calme revient (ou la tension, si une vague
	# est annoncée)
	if current == "seisme" and t - _quake_at > QUAKE_MUSIC and pending == "":
		play("tension" if wave_coming else CALM, "mesure")
		return
	# plus personne ne se bat : le calme revient
	if current == "combat" and not wave_active and not over and t - _last_fight > FIGHT_CALM and pending == "":
		play(CALM, "mesure")

# -----------------------------------------------------------------------------
# Les événements de la partie
# -----------------------------------------------------------------------------
## Début de partie : le calme.
func start(is_night: bool = false) -> void:
	night = is_night
	play(CALM)

## La nuit tombe ou le jour se lève : le calme change, à la mesure.
func set_night(on: bool) -> void:
	night = on
	if current == "paix" or current == "nuit" or pending == "paix" or pending == "nuit":
		play(CALM, "mesure")

## Une vague est annoncée : la sirène coupe tout, puis la tension.
func wave_warned() -> void:
	if over:
		return
	wave_coming = true
	play("alerte")

## La vague arrive : le combat, tout de suite.
func wave_started() -> void:
	if over:
		return
	wave_active = true
	wave_coming = false
	_last_fight = now()
	if current != "combat":
		play("combat")

## La vague est repoussée : la fanfare, à la mesure, puis le calme.
func wave_repelled() -> void:
	wave_active = false
	wave_coming = false
	if over:
		return
	play("victoire", "mesure")

## Les signes d'un séisme (demande du PO du 20/12 : « une musique qui
## montre l'alerte ») : la sirène coupe tout, puis la tension jusqu'au choc.
## Pendant un combat, la musique du combat reste.
func quake_warned() -> void:
	if over or wave_active or current == "combat":
		return
	play("alerte")

## Le choc d'un séisme (ou d'une réplique) : sa musique, tout de suite ; le
## calme revient QUAKE_MUSIC secondes plus tard. Pendant un combat, la
## musique du combat reste.
func quake_struck() -> void:
	if over or wave_active or current == "combat":
		return
	_quake_at = now()
	if current != "seisme" or pending != "":
		play("seisme")

## Un coup porté entre le village et un ennemi : le combat, tout de suite.
func fight() -> void:
	if over:
		return
	_last_fight = now()
	if current != "combat" and current != "alerte" and pending != "combat":
		play("combat")

## Une quête du mode Histoire est réussie (demande du PO du 23/12) : sa petite
## musique de victoire, tout de suite, puis le calme.
func quest_done() -> void:
	if not over:
		play("quete")

## Fin de partie : fanfare ou défaite, tout de suite.
func game_over(won: bool) -> void:
	over = true
	wave_active = false
	play("victoire" if won else "defaite")

# -----------------------------------------------------------------------------
# Bruitages
# -----------------------------------------------------------------------------
## Un bruitage. Avec une position du monde, il s'entend selon la distance au
## centre de l'écran ; sans (Vector2.INF), il s'entend partout (naissance,
## foudre). volume_db l'adoucit (le grondement d'un petit séisme, des
## signes). Renvoie vrai s'il a été joué.
func sfx(sound: String, at: Vector2 = Vector2.INF, volume_db: float = 0.0) -> bool:
	var path: String = str(cfg().get_value("bruitages", sound, ""))
	if path == "":
		return false
	var t: float = now()
	if t - float(_last_sfx.get(sound, -INF)) < float(SFX_COOLDOWN.get(sound, 0.1)):
		return false
	var stream: AudioStream = _stream(path)
	if stream == null:
		return false
	if at == Vector2.INF:
		_last_sfx[sound] = t
		_sfx_ui.stream = stream
		_sfx_ui.volume_db = volume_db
		_sfx_ui.play()
		return true
	var vp: Viewport = get_viewport()
	if vp != null:
		# trop loin de ce qu'on regarde : on ne l'entend pas (et il ne prend
		# pas de voix)
		var center: Vector2 = vp.get_canvas_transform().affine_inverse() * (vp.get_visible_rect().size * 0.5)
		if center.distance_to(at) > SFX_RANGE:
			return false
	for p: AudioStreamPlayer2D in _sfx_pool:
		if not p.playing:
			_last_sfx[sound] = t
			p.global_position = at
			p.stream = stream
			p.volume_db = volume_db
			p.play()
			return true
	return false
