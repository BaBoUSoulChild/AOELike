extends Node

class_name Narrator

## Le narrateur (#82) : il raconte ce qui arrive, puis ce que cela change.
##
## Chaque événement a ses textes dans resources/recits.cfg ([narrateur.<nom>]).
## La première fois dans la partie, il explique la règle en entier ; ensuite,
## il se fait bref, ou se tait. Selon le réglage (Settings.narration), un
## texte est affiché ou seulement gardé dans la chronique : la chronique
## garde tout ce qui a été raconté, daté.

signal spoken(entry: Entry)

## Un texte raconté.
class Entry:
	var event: String = ""
	var text: String = ""
	## Temps de jeu (secondes) depuis le début de la partie.
	var time: float = 0.0
	## Date du calendrier (#57) : « Mois 1, jour 2, 14 h 05 » ; vide sans
	## horloge (le temps de jeu sert alors de date).
	var stamp: String = ""
	var first: bool = false
	## Affiché à l'écran (sinon seulement gardé dans la chronique).
	var shown: bool = false
	## L'article de l'encyclopédie qui explique la règle (#84), ou "".
	var article: String = ""
	## Les événements que ce texte rend faux (#106) : l'encadré ne les
	## affiche plus (ils restent dans la chronique).
	var replaces: Array[String] = []

	## La date du calendrier, ou « 2 min 05 » de temps de jeu sans horloge.
	func date() -> String:
		if stamp != "":
			return stamp
		var s: int = int(time)
		return "%d min %02d" % [s / 60, s % 60]

const PREFIX: String = "narrateur."

## Tout ce qui a été raconté, dans l'ordre.
var chronicle: Array[Entry] = []
var _seen: Dictionary = {}
var _last_said: Dictionary = {}
var _time: float = 0.0
var _rng := RandomNumberGenerator.new()
## Donne la date du calendrier (#57) ; sans elle, le temps de jeu.
var date_source: Callable = Callable()

func _ready() -> void:
	_rng.randomize()
	Settings.ensure_loaded()

func _process(delta: float) -> void:
	_time += delta

## Temps de jeu écoulé depuis le début de la partie.
func game_time() -> float:
	return _time

## Raconte un événement. vars : valeurs à mettre à la place des {…}.
## Renvoie le texte raconté, ou null s'il se tait.
func tell(event: String, vars: Dictionary = {}) -> Entry:
	var section: String = PREFIX + event
	if not Recits.has_section(section):
		push_warning("Narrateur : pas de texte pour « %s »" % event)
		return null
	var first: bool = not _seen.has(event)
	var text: String = Recits.pick(section, "premiere" if first else "texte", _rng)
	if text == "":
		return null  # les fois suivantes, le toast suffit
	var pause: float = float(Recits.value(section, "pause", 0.0))
	if not first and _time - float(_last_said.get(event, -INF)) < pause:
		return null  # pas de rabâchage
	_seen[event] = true
	_last_said[event] = _time
	var entry := Entry.new()
	entry.event = event
	entry.text = text.format(vars)
	entry.time = _time
	if date_source.is_valid():
		entry.stamp = str(date_source.call())
	entry.first = first
	entry.article = str(Recits.value(section, "article", ""))
	for e: Variant in Recits.value(section, "remplace", []):
		entry.replaces.append(str(e))
	# discret : les fois suivantes, seulement dans la chronique
	var quiet: bool = not first and bool(Recits.value(section, "discret", false))
	entry.shown = not quiet and _shown(first, bool(Recits.value(section, "important", false)))
	chronicle.append(entry)
	if entry.shown:
		spoken.emit(entry)
	return entry

## Complète : tout. Réduite : les premières fois et les grands événements.
func _shown(first: bool, important: bool) -> bool:
	match Settings.narration:
		Settings.Narration.FULL:
			return true
		Settings.Narration.REDUCED:
			return first or important
		_:
			return false
