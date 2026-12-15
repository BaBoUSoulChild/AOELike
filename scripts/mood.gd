extends RefCounted

class_name Mood

## Humeur d'un personnage (#83) : de 0 (mécontent) à 100 (content). Elle
## résume ses ressentis du moment. Ses conséquences sur le jeu viendront
## avec #88 ; pour l'instant, elle s'affiche dans le panneau de sélection.
##
## Les ressentis d'aujourd'hui :
## - la douleur, tant qu'il est blessé (d'autant plus forte que la blessure) ;
## - la peur, après une attaque ;
## - le deuil, après la mort d'un camarade ;
## - la joie, après une victoire.
## Les suivants s'ajouteront au fil des sprints : fatigue (#65), faim (#68),
## froid (#57), vieillesse (#64).

enum Level { CONTENT, NEUTRAL, UNHAPPY }

## Humeur sans aucun ressenti.
const BASE: float = 70.0
## Seuils : content à partir de 60, mécontent sous 35.
const CONTENT_MIN: float = 60.0
const UNHAPPY_BELOW: float = 35.0
## Douleur : jusqu'à -40 pour un personnage presque mort. Elle compte comme
## ressenti dès 10 % de PV perdus.
const PAIN_WEIGHT: float = 40.0
const PAIN_MIN: float = 0.1
## Ressentis passagers : effet sur l'humeur, durée en secondes de jeu. Un
## même ressenti qui revient relance sa durée et s'additionne, jusqu'à
## deux fois son effet.
const FEELINGS: Dictionary = {
	"peur": {"effet": -30.0, "duree": 20.0},
	"deuil": {"effet": -25.0, "duree": 60.0},
	"joie": {"effet": 20.0, "duree": 30.0},
}
const MAX_STACK: float = 2.0

## Part des PV perdus (0 = indemne, 1 = mort).
var wounded: float = 0.0
var _left: Dictionary = {}
var _scale: Dictionary = {}
## Ce qui accompagne un ressenti (le deuil : le prénom du camarade).
var _about: Dictionary = {}

## Un ressenti passager. scale : sa force (1 = normale).
func feel(feeling: String, scale: float = 1.0, about: String = "") -> void:
	assert(FEELINGS.has(feeling), "ressenti inconnu : %s" % feeling)
	var was: float = float(_scale.get(feeling, 0.0)) if _left.has(feeling) else 0.0
	_scale[feeling] = minf(was + scale, MAX_STACK)
	_left[feeling] = float(FEELINGS[feeling]["duree"])
	if about != "":
		_about[feeling] = about

func update(delta: float) -> void:
	for feeling: String in _left.keys():
		_left[feeling] -= delta
		if _left[feeling] <= 0.0:
			_left.erase(feeling)
			_scale.erase(feeling)
			_about.erase(feeling)

func value() -> float:
	var v: float = BASE - PAIN_WEIGHT * wounded
	for feeling: String in _left:
		v += float(FEELINGS[feeling]["effet"]) * float(_scale[feeling])
	return clampf(v, 0.0, 100.0)

func level() -> Level:
	var v: float = value()
	if v >= CONTENT_MIN:
		return Level.CONTENT
	return Level.NEUTRAL if v >= UNHAPPY_BELOW else Level.UNHAPPY

## Ressentis du moment, du plus fort au plus faible (en valeur absolue).
func feelings() -> Array[String]:
	var strength: Dictionary = {}
	if wounded >= PAIN_MIN:
		strength["douleur"] = PAIN_WEIGHT * wounded
	for feeling: String in _left:
		strength[feeling] = absf(float(FEELINGS[feeling]["effet"]) * float(_scale[feeling]))
	var out: Array[String] = []
	out.assign(strength.keys())
	out.sort_custom(func(a: String, b: String) -> bool: return strength[a] > strength[b])
	return out

func has_feeling(feeling: String) -> bool:
	return feelings().has(feeling)

func about(feeling: String) -> String:
	return str(_about.get(feeling, ""))
