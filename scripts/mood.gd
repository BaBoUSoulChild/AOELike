extends RefCounted

class_name Mood

## Humeur d'un personnage (#83) : de 0 (mécontent) à 100 (content). Elle
## résume ses ressentis du moment. Ses conséquences sur le jeu (#88) : le
## rendement (work_factor), le refus, la grève, le départ (voir game.gd).
##
## Les ressentis d'aujourd'hui :
## - la douleur, tant qu'il est blessé (d'autant plus forte que la blessure) ;
## - la peur, après une attaque ;
## - le deuil, après la mort d'un camarade ;
## - la joie, après une victoire.
## Depuis #88, ses états du moment (CONDITIONS, réglés par le personnage à
## chaque image) : la faim, l'épuisement, le froid, la maladie, le
## surmenage, la chaleur d'une maison ; deux ressentis de plus, la fierté et
## la fête ; et la contagion des voisins. Réglages : [humeur] de vie.cfg.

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
	"fierte": {"effet": 10.0, "duree": 60.0},
	"fete": {"effet": 40.0, "duree": 120.0},
	# une alerte de la sorcière qui ne s'est pas réalisée (#183)
	"fausse_alerte": {"effet": -15.0, "duree": 180.0},
}
## Ressentis réglés dans vie.cfg [humeur] (effet, et « _duree »).
const TUNED_FEELINGS: Array[String] = ["fierte", "fete", "fausse_alerte"]
## États qui durent tant que la cause dure (#88), effet dans vie.cfg.
## « amadoue » : sous l'emprise de la sorcière de la forêt (#183).
## « isolement » : un intellectuel dont personne ne s'occupe (25/12).
const CONDITIONS: Array[String] = ["faim", "epuisement", "froid", "maladie", "surmenage", "chaleur", "amadoue", "isolement",
	"impots_lourds", "impots_legers"]
const MAX_STACK: float = 2.0

## Part des PV perdus (0 = indemne, 1 = mort).
var wounded: float = 0.0
var _left: Dictionary = {}
var _scale: Dictionary = {}
## Ce qui accompagne un ressenti (le deuil : le prénom du camarade).
var _about: Dictionary = {}
## États du moment (#88) : nom → vrai tant qu'il dure.
var conditions: Dictionary = {}
## Contagion (#88) : points venus des voisins.
var contagion: float = 0.0
## Secondes passées mécontent d'affilée (le départ, #88).
var unhappy_time: float = 0.0

static func effect(feeling: String) -> float:
	if TUNED_FEELINGS.has(feeling):
		return LifeRules.num("humeur", feeling, float(FEELINGS[feeling]["effet"]))
	return float(FEELINGS[feeling]["effet"])

static func duration(feeling: String) -> float:
	if TUNED_FEELINGS.has(feeling):
		return LifeRules.num("humeur", feeling + "_duree", float(FEELINGS[feeling]["duree"]))
	return float(FEELINGS[feeling]["duree"])

static func condition_effect(name: String) -> float:
	return LifeRules.num("humeur", name, 0.0)

## L'effet d'un état en ce moment : il vaut vrai ou faux, ou sa force de 0 à
## 1 (les impôts, #87).
func condition_now(name: String) -> float:
	return condition_effect(name) * float(conditions.get(name, 0.0))

## Un ressenti passager. scale : sa force (1 = normale).
func feel(feeling: String, scale: float = 1.0, about: String = "") -> void:
	assert(FEELINGS.has(feeling), "ressenti inconnu : %s" % feeling)
	var was: float = float(_scale.get(feeling, 0.0)) if _left.has(feeling) else 0.0
	_scale[feeling] = minf(was + scale, MAX_STACK)
	_left[feeling] = duration(feeling)
	if about != "":
		_about[feeling] = about

func update(delta: float) -> void:
	if level() == Level.UNHAPPY:
		unhappy_time += delta
	else:
		unhappy_time = 0.0
	for feeling: String in _left.keys():
		_left[feeling] -= delta
		if _left[feeling] <= 0.0:
			_left.erase(feeling)
			_scale.erase(feeling)
			_about.erase(feeling)

func value() -> float:
	return clampf(own_value() + contagion, 0.0, 100.0)

## Son humeur à lui, sans la contagion des voisins.
func own_value() -> float:
	var v: float = BASE - PAIN_WEIGHT * wounded
	for feeling: String in _left:
		v += effect(feeling) * float(_scale[feeling])
	for c: String in conditions:
		if conditions[c]:
			v += condition_now(c)
	return clampf(v, 0.0, 100.0)

## Le rendement selon l'humeur (#88) : +10 % très content (scénario 1),
## −10 à −30 % mécontent (scénario 2).
func work_factor() -> float:
	var v: float = value()
	if v >= LifeRules.num("humeur", "tres_content", 75.0):
		return 1.0 + LifeRules.num("humeur", "bonus_content", 0.10)
	if v < UNHAPPY_BELOW:
		var t: float = 1.0 - v / UNHAPPY_BELOW
		return 1.0 - lerpf(LifeRules.num("humeur", "malus_min", 0.10), LifeRules.num("humeur", "malus_max", 0.30), t)
	return 1.0

## La cause principale d'un mécontentement : le ressenti négatif le plus
## fort, ou "" (#88, le refus et la grève le disent).
func main_grievance() -> String:
	for f: String in feelings():
		var e: float = -PAIN_WEIGHT * wounded if f == "douleur" else (condition_now(f) if CONDITIONS.has(f) else effect(f))
		if e < 0.0:
			return f
	return ""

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
		strength[feeling] = absf(effect(feeling) * float(_scale[feeling]))
	for c: String in conditions:
		if conditions[c]:
			strength[c] = absf(condition_now(c))
	var out: Array[String] = []
	out.assign(strength.keys())
	out.sort_custom(func(a: String, b: String) -> bool: return strength[a] > strength[b])
	return out

func has_feeling(feeling: String) -> bool:
	return feelings().has(feeling)

func about(feeling: String) -> String:
	return str(_about.get(feeling, ""))
