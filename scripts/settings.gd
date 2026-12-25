extends RefCounted

class_name Settings

## Réglages du joueur, choisis à l'écran titre et gardés d'une partie à
## l'autre (fichier user://reglages.cfg, dans le navigateur pour la version
## web).

## Narration (#82) : complète, réduite (les premières fois et les grands
## événements) ou coupée. La chronique garde tout, quel que soit le choix.
enum Narration { FULL, REDUCED, OFF }
const NARRATION_LABELS: Array[String] = ["Complète", "Réduite", "Coupée"]
## Une nouvelle installation commence en narration réduite (#150, bilan avant
## la V1 : le narrateur revenait trop souvent).
const DEFAULT_NARRATION: Narration = Narration.REDUCED

## Bulles des personnages (#83) : toutes, seulement les importantes
## (douleur, peur, deuil, réponse à un clic), ou aucune.
enum BubbleMode { ALL, IMPORTANT, NONE }
const BUBBLES_LABELS: Array[String] = ["Toutes", "Importantes", "Aucune"]

## Vitesse de jeu (#57, décision du PO) : elle accélère tout le jeu à la
## fois, personnages, production et calendrier, comme dans Age of Empires II.
## Un mois dure 1 heure (lente), 30 minutes (normale) ou 15 minutes (rapide).
enum Speed { SLOW, NORMAL, FAST }
const SPEED_LABELS: Array[String] = ["Lente", "Normale", "Rapide"]
const SPEED_SCALES: Array[float] = [0.5, 1.0, 2.0]

## Ambiance (#51) : le décor vivant (nuages, vent, oiseaux, petite faune,
## détails). Coupée, le monde reste immobile ; l'intensité dose le nombre
## d'oiseaux, la fréquence des nuages et la force du vent.
enum Intensity { LOW, MEDIUM, HIGH }
const INTENSITY_LABELS: Array[String] = ["Discrète", "Moyenne", "Forte"]
const INTENSITY_SCALES: Array[float] = [0.5, 1.0, 1.6]

## Musique et bruitages (8 bits, demande du PO du 19/12/2026) : coupés,
## doux, normaux ou forts. Chacun a son propre volume.
const SOUND_LABELS: Array[String] = ["Coupée", "Douce", "Normale", "Forte"]
const SFX_LABELS: Array[String] = ["Coupés", "Doux", "Normaux", "Forts"]
const SOUND_SCALES: Array[float] = [0.0, 0.35, 0.7, 1.0]
const DEFAULT_SOUND_LEVEL: int = 2

## Climat de la carte (#72), choisi à l'écran titre : son identifiant dans
## resources/climats.cfg. Seul le tempéré est jouable pour l'instant.
const DEFAULT_CLIMATE: String = "tempere"

const PATH: String = "user://reglages.cfg"

static var narration: Narration = DEFAULT_NARRATION
static var bubbles: BubbleMode = BubbleMode.ALL
static var game_speed: Speed = Speed.NORMAL
static var ambience: bool = true
static var intensity: Intensity = Intensity.MEDIUM
## Volume de la musique et des bruitages : un indice de SOUND_SCALES.
static var music_level: int = DEFAULT_SOUND_LEVEL
static var sfx_level: int = DEFAULT_SOUND_LEVEL
## Les sons de la nature (#59) : oiseaux, grillons, pluie, vent.
static var nature_level: int = DEFAULT_SOUND_LEVEL
static var climate: String = DEFAULT_CLIMATE
## La graine de la prochaine carte (#132) : 0, une carte au hasard. Elle se
## choisit dans les réglages de l'écran titre, ou par « Rejouer cette carte »
## dans le menu de la partie. Elle n'est pas gardée d'une session à l'autre.
static var map_seed: int = 0
## Le mode de jeu (#79, #145, #80), choisi à l'écran titre : « survie » (les
## vagues d'attaque), « conquete » (le camp ennemi à détruire) ou
## « paisible » (un village à faire grandir) ou « cataclysme » (les
## cataclysmes déclenchés à la demande, pour les voir).
const MODES: Array[String] = ["histoire", "survie", "conquete", "paisible", "cataclysme"]
static var mode: String = "survie"
## La difficulté du mode Survie (#79) : une section de resources/vagues.cfg.
static var difficulty: String = "facile"
## Les apocalypses (#60) : jamais, rares, normales, fréquentes
## (resources/apocalypses.cfg) ; « rare » par défaut.
static var apocalypses: String = "rare"
## Le tutoriel (#149) : demandé par « Apprendre à jouer » pour la partie qui
## démarre (pas gardé) ; et déjà proposé au premier lancement (gardé).
## Icônes d'action au-dessus des villageois (#151) : affichées par défaut.
static var action_icons: bool = true
## La fiche d'un personnage (#173) : courte par défaut (PV, tâche, humeur),
## détaillée si le joueur l'a dépliée ; son choix est gardé.
static var sheet_detailed: bool = false
## Défilement de la caméra quand la souris touche un bord de l'écran,
## comme dans Age of Empires (ordinateur) : actif par défaut.
static var edge_scroll: bool = true
## Taille de l'interface (UiScale.Size) : moyenne par défaut.
static var ui_size: int = 1
## Couleurs vives (saturation et contraste un peu relevés) : par défaut.
static var vivid_colors: bool = true
static var tutorial_requested: bool = false
static var tutorial_offered: bool = false

## Lit une graine tapée par le joueur : des chiffres, sinon 0 (au hasard).
static func parse_seed(text: String) -> int:
	var digits: String = ""
	for ch: String in text.strip_edges():
		if ch >= "0" and ch <= "9":
			digits += ch
	return clampi(int(digits), 0, 999999999) if digits != "" else 0
static var _loaded: bool = false

static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	_add_symbol_font()
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	narration = clampi(int(cfg.get_value("recits", "narration", DEFAULT_NARRATION)), 0, Narration.OFF) as Narration
	bubbles = clampi(int(cfg.get_value("recits", "bulles", BubbleMode.ALL)), 0, BubbleMode.NONE) as BubbleMode
	game_speed = clampi(int(cfg.get_value("jeu", "vitesse", Speed.NORMAL)), 0, Speed.FAST) as Speed
	ambience = bool(cfg.get_value("ambiance", "active", true))
	intensity = clampi(int(cfg.get_value("ambiance", "intensite", Intensity.MEDIUM)), 0, Intensity.HIGH) as Intensity
	climate = str(cfg.get_value("jeu", "climat", DEFAULT_CLIMATE))
	music_level = clampi(int(cfg.get_value("son", "musique", DEFAULT_SOUND_LEVEL)), 0, SOUND_SCALES.size() - 1)
	sfx_level = clampi(int(cfg.get_value("son", "bruitages", DEFAULT_SOUND_LEVEL)), 0, SOUND_SCALES.size() - 1)
	nature_level = clampi(int(cfg.get_value("son", "nature", DEFAULT_SOUND_LEVEL)), 0, SOUND_SCALES.size() - 1)
	mode = str(cfg.get_value("jeu", "mode", "survie"))
	if not mode in MODES:
		mode = "survie"
	difficulty = str(cfg.get_value("jeu", "difficulte", "facile"))
	apocalypses = str(cfg.get_value("jeu", "apocalypses", Apocalypses.default_frequency()))
	if not apocalypses in Apocalypses.FREQUENCIES:
		apocalypses = Apocalypses.default_frequency()
	tutorial_offered = bool(cfg.get_value("jeu", "tutoriel_propose", false))
	action_icons = bool(cfg.get_value("affichage", "icones_action", true))
	sheet_detailed = bool(cfg.get_value("affichage", "fiche_detaillee", false))
	edge_scroll = bool(cfg.get_value("commandes", "defilement_bords", true))
	vivid_colors = bool(cfg.get_value("affichage", "couleurs_vives", true))
	ui_size = clampi(int(cfg.get_value("affichage", "taille_interface", 1)), 0, 2)

static func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("recits", "narration", int(narration))
	cfg.set_value("recits", "bulles", int(bubbles))
	cfg.set_value("jeu", "vitesse", int(game_speed))
	cfg.set_value("ambiance", "active", ambience)
	cfg.set_value("ambiance", "intensite", int(intensity))
	cfg.set_value("jeu", "climat", climate)
	cfg.set_value("son", "musique", music_level)
	cfg.set_value("son", "bruitages", sfx_level)
	cfg.set_value("son", "nature", nature_level)
	cfg.set_value("jeu", "mode", mode)
	cfg.set_value("jeu", "difficulte", difficulty)
	cfg.set_value("jeu", "apocalypses", apocalypses)
	cfg.set_value("jeu", "tutoriel_propose", tutorial_offered)
	cfg.set_value("affichage", "icones_action", action_icons)
	cfg.set_value("affichage", "fiche_detaillee", sheet_detailed)
	cfg.set_value("commandes", "defilement_bords", edge_scroll)
	cfg.set_value("affichage", "taille_interface", ui_size)
	cfg.set_value("affichage", "couleurs_vives", vivid_colors)
	cfg.save(PATH)

static func set_narration(value: Narration) -> void:
	ensure_loaded()
	narration = value
	save()

static func set_action_icons(on: bool) -> void:
	ensure_loaded()
	action_icons = on
	save()

static func set_sheet_detailed(on: bool) -> void:
	ensure_loaded()
	sheet_detailed = on
	save()

static func set_edge_scroll(on: bool) -> void:
	ensure_loaded()
	edge_scroll = on
	save()

static func set_vivid_colors(on: bool) -> void:
	ensure_loaded()
	vivid_colors = on
	save()

static func set_ui_size(value: int) -> void:
	ensure_loaded()
	ui_size = clampi(value, 0, 2)
	save()

static func set_bubbles(value: BubbleMode) -> void:
	ensure_loaded()
	bubbles = value
	save()

static func set_game_speed(value: Speed) -> void:
	ensure_loaded()
	game_speed = value
	save()

## Multiplicateur du temps de la vitesse choisie (Engine.time_scale).
static func speed_scale() -> float:
	return SPEED_SCALES[int(game_speed)]

static func set_ambience(value: bool) -> void:
	ensure_loaded()
	ambience = value
	save()

static func set_intensity(value: Intensity) -> void:
	ensure_loaded()
	intensity = value
	save()

static func set_music_level(value: int) -> void:
	ensure_loaded()
	music_level = clampi(value, 0, SOUND_SCALES.size() - 1)
	save()

static func set_sfx_level(value: int) -> void:
	ensure_loaded()
	sfx_level = clampi(value, 0, SOUND_SCALES.size() - 1)
	save()

static func set_nature_level(value: int) -> void:
	ensure_loaded()
	nature_level = clampi(value, 0, SOUND_SCALES.size() - 1)
	save()

## Volume de la musique, de 0 (coupée) à 1 (forte).
static func music_scale() -> float:
	return SOUND_SCALES[music_level]

## Volume des bruitages, de 0 (coupés) à 1 (forts).
static func sfx_scale() -> float:
	return SOUND_SCALES[sfx_level]

## Volume de la nature, de 0 (coupée) à 1 (forte).
static func nature_scale() -> float:
	return SOUND_SCALES[nature_level]

## Dose de l'ambiance : 0 coupée, puis 0,5, 1 ou 1,6 selon l'intensité.
static func ambience_scale() -> float:
	return INTENSITY_SCALES[int(intensity)] if ambience else 0.0

static func set_mode(value: String) -> void:
	ensure_loaded()
	mode = value if value in MODES else "survie"
	save()

static func set_difficulty(value: String) -> void:
	ensure_loaded()
	difficulty = value
	save()

static func set_apocalypses(value: String) -> void:
	ensure_loaded()
	apocalypses = value if value in Apocalypses.FREQUENCIES else Apocalypses.default_frequency()
	save()

static func set_climate(value: String) -> void:
	ensure_loaded()
	climate = value
	save()

## Les symboles de l'interface (★ ☆ ♥ ↑ ↓ ✕…) : la police par défaut ne
## les a pas dans la version web, qui n'a pas les polices du système. Une
## police de secours, tirée de DejaVu Sans (licence libre), les fournit
## (recette du sprint 13).
const SYMBOL_FONT: String = "res://assets/fonts/symboles.ttf"

static func _add_symbol_font() -> void:
	var base: Font = ThemeDB.fallback_font
	var symbols: Font = load(SYMBOL_FONT) as Font
	if base == null or symbols == null or base.fallbacks.has(symbols):
		return
	var list: Array[Font] = base.fallbacks.duplicate()
	list.append(symbols)
	base.fallbacks = list
