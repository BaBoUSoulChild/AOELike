extends RefCounted

class_name Trade

## Le cours des ressources (#87, sprint 26), au marché comme chez le marchand
## de passage : l'offre et la demande. Le cours d'une ressource vaut 1 quand
## tout est normal ; il se calcule, il ne se garde pas :
##
##     cours = rareté(réserve, habitants) × (1 + écart) × (1 + effet × peur)
##
## - la rareté se lit dans les réserves : abondante, une ressource vaut
##   moins ; rare, elle vaut plus ;
## - l'écart est la trace des échanges passés : il monte quand on achète la
##   ressource, baisse quand on la vend, et s'efface de moitié à chaque
##   demi-vie ;
## - la peur, de 0 à 1, vient de la guerre (shock) : l'or et les vivres
##   montent, le bois et la pierre s'effondrent. Au-dessus d'un seuil, c'est le
##   krach. Elle retombe avec le calme.
##
## Les écarts, la peur et l'historique de la courbe sont le seul état du marché.
##
## Le cours est commun à tout le village (variables de classe, comme
## Techniques) : bâtir un second marché n'y change rien. La partie le remet à
## zéro à son lancement (reset), et la sauvegarde le garde. Réglages : [cours]
## de resources/marchand.cfg ; les lots, [marche] de resources/batiments.cfg.

## Les ressources qui ont un cours, dans l'ordre de la fiche.
const RESOURCES: Array[String] = ["bois", "pierre", "nourriture", "or"]
## Ce qu'on peut donner contre de l'or, dans l'ordre des boutons.
const GIVEN: Array[String] = ["bois", "nourriture"]

## L'écart de chaque ressource (0,15 : +15 %) ; absente : 0.
static var gaps: Dictionary = {}
## Les derniers relevés du cours, en %, du plus ancien au plus récent.
static var history: Dictionary = {}
## La peur du marché, de 0 à 1, et si le krach est là.
static var panic: float = 0.0
static var crash: bool = false
## Secondes depuis le dernier relevé.
static var sampling: float = 0.0
## stock_of(ressource) et heads() : les réserves et les habitants (la partie
## les donne). Sans partie, les réserves sont normales.
static var stock_of: Callable = Callable()
static var heads: Callable = Callable()

static func _num(key: String, fallback: float) -> float:
	return float(BuildingCatalog.sheet("marche").get(key, fallback))

static func _rule(key: String, fallback: float) -> float:
	return float(Caravan.cfg().get_value("cours", key, fallback))

# -------------------------------------------------------------------------------
# Le cours
# -------------------------------------------------------------------------------
## La réserve normale d'une ressource, selon le nombre d'habitants.
static func need(res: String) -> float:
	var n: float = float(heads.call()) if heads.is_valid() else 0.0
	return maxf(1.0, _rule("besoin_" + res, 100.0) + _rule("besoin_habitant_" + res, 20.0) * n)

## 1 à la réserve normale, plus en dessous, moins au-dessus.
static func rarity(res: String) -> float:
	if not stock_of.is_valid():
		return 1.0
	var normal: float = need(res)
	var held: float = maxf(0.0, float(stock_of.call(res)))
	return maxf(_rule("rarete_min", 0.75), pow(2.0 * normal / (normal + held), _rule("elasticite", 0.4)))

static func gap(res: String) -> float:
	return float(gaps.get(res, 0.0))

## Le cours : 1 est le prix de base. Une marchandise sans cours reste à 1.
static func index(res: String) -> float:
	return rarity(res) * (1.0 + gap(res)) * (1.0 + _fear("peur_" + res, 0.0) * panic) if RESOURCES.has(res) else 1.0

static func percent(res: String) -> int:
	return roundi(index(res) * 100.0)

# -------------------------------------------------------------------------------
# Les échanges
# -------------------------------------------------------------------------------
## L'or d'un lot.
static func lot() -> int:
	return maxi(1, int(_num("lot", 20.0)))

## La hausse du cours d'une ressource achetée.
static func rise() -> float:
	return _num("hausse", 0.15)

## La baisse du cours d'une ressource vendue.
static func fall() -> float:
	return _rule("vente", 0.05)

## Secondes de jeu pour que l'écart s'efface de moitié.
static func half_life() -> float:
	return maxf(1.0, _num("baisse", 120.0))

## Le prix d'un lot d'or au cours de base.
static func base_price(res: String) -> int:
	return maxi(1, int(_num("prix_" + res, 100.0)))

## Le prix d'un lot d'or en ce moment, arrondi à 5 au-dessus : {"bois": 115}.
static func price(res: String) -> Dictionary:
	return {res: maxi(5, ceili(float(base_price(res)) * index("or") / index(res) / 5.0 - 0.0001) * 5)}

## Le village achète cette ressource : elle devient plus chère.
static func bought(res: String) -> void:
	_push(res, rise())

## Le village vend cette ressource : elle vaut moins.
static func sold(res: String) -> void:
	_push(res, -fall())

static func _push(res: String, by: float) -> void:
	if RESOURCES.has(res):
		gaps[res] = clampf(gap(res) + by, _rule("ecart_min", -0.5), _rule("ecart_max", 6.0))

# -------------------------------------------------------------------------------
# La peur et le krach
# -------------------------------------------------------------------------------
static func _fear(key: String, fallback: float) -> float:
	return float(Caravan.cfg().get_value("krach", key, fallback))

## Une mauvaise nouvelle (une clé de [krach]). Elle prend une part du calme
## qu'il reste : la peur ne dépasse jamais 1, et l'ordre ne compte pas.
static func shock(key: String, times: float = 1.0) -> void:
	var force: float = _fear(key, 0.0) * times
	if key == "mort":
		force = minf(force, _fear("mort_max", 0.2))
	panic += (1.0 - panic) * clampf(force, 0.0, 1.0)
	_watch()

## L'attaque est repoussée : on respire.
static func relief() -> void:
	panic *= _fear("soulagement", 0.5)
	_watch()

## Le krach commence au seuil et ne cesse que bien plus bas : il ne clignote pas.
static func _watch() -> void:
	crash = panic >= _fear("seuil", 0.5) if not crash else panic >= _fear("fin", 0.25)

# -------------------------------------------------------------------------------
# Le temps
# -------------------------------------------------------------------------------
## Le temps passe : chaque écart se referme, et le cours est relevé de temps
## en temps. Le résultat ne dépend pas de la taille des pas. war : des ennemis
## marchent sur le village, la peur retombe bien plus lentement.
static func advance(delta: float, war: bool = false) -> void:
	panic *= pow(0.5, delta / maxf(1.0, _fear("accalmie", 90.0) * (_fear("guerre", 4.0) if war else 1.0)))
	if panic < 0.001:
		panic = 0.0
	_watch()
	var keep: float = pow(0.5, delta / half_life())
	for res: String in gaps.keys():
		gaps[res] *= keep
		if absf(gaps[res]) < 0.001:
			gaps.erase(res)
	sampling += delta
	if sampling >= sample_every():
		sampling = fmod(sampling, sample_every())
		record()

static func sample_every() -> float:
	return maxf(1.0, _rule("releve", 75.0))

## Un relevé de plus ; le plus ancien s'en va.
static func record() -> void:
	var most: int = maxi(2, int(_rule("releves", 24.0)))
	for res: String in RESOURCES:
		var past: Array = history.get(res, [])
		past.append(percent(res))
		history[res] = past.slice(-most)

## Les relevés, puis le cours du moment : la courbe de la fiche.
static func curve(res: String) -> Array:
	return (history.get(res, []) as Array) + [percent(res)]

## 1 : il monte, −1 : il baisse, 0 : il ne bouge guère, par rapport au cours
## d'il y a « tendance » relevés.
static func trend(res: String) -> int:
	var past: Array = history.get(res, [])
	if past.is_empty():
		return 0
	var before: int = int(past[maxi(0, past.size() - int(_rule("tendance", 2.0)))])
	var change: int = percent(res) - before
	return signi(change) if absi(change) >= int(_rule("tendance_min", 3.0)) else 0

# -------------------------------------------------------------------------------
# La sauvegarde
# -------------------------------------------------------------------------------
static func reset() -> void:
	gaps = {}
	history = {}
	sampling = 0.0
	panic = 0.0
	crash = false

static func to_dict() -> Dictionary:
	return {"ecarts": gaps.duplicate(), "releves": history.duplicate(true), "temps_releve": sampling,
		"peur": panic, "krach": crash}

## Une partie d'avant le sprint 26 gardait un nombre de crans de hausse :
## chacun devient l'écart d'un achat d'or.
static func load_dict(d: Dictionary) -> void:
	reset()
	if d.has("cran"):
		_push("or", rise() * maxf(0.0, float(d["cran"])))
	var kept: Dictionary = d.get("ecarts", {})
	var past: Dictionary = d.get("releves", {})
	for res: String in RESOURCES:
		if kept.has(res):
			_push(res, float(kept[res]))
		if past.has(res):
			var points: Array = []
			for p: Variant in past[res]:
				points.append(int(p))
			history[res] = points
	sampling = maxf(0.0, float(d.get("temps_releve", 0.0)))
	panic = clampf(float(d.get("peur", 0.0)), 0.0, 1.0)
	crash = bool(d.get("krach", false))
