extends RefCounted

class_name Trade

## L'échange au marché (décision du PO du 22/12) : du bois ou de la
## nourriture contre de l'or, par lots. Chaque achat fait monter le prix du
## suivant, quelle que soit la ressource donnée ; il redescend d'un cran à la
## fois, avec le temps. Réglages : [marche] de resources/batiments.cfg.
##
## Le cours est commun à tout le village (variables de classe, comme
## Techniques) : bâtir un second marché ne le fait pas baisser. La partie le
## remet à zéro à son lancement (reset), et la sauvegarde le garde.

## Ce qu'on peut donner contre de l'or, dans l'ordre des boutons.
const GIVEN: Array[String] = ["bois", "nourriture"]

## Les crans de hausse, et le temps passé vers la prochaine baisse.
static var level: int = 0
static var cooling: float = 0.0

static func _num(key: String, fallback: float) -> float:
	return float(BuildingCatalog.sheet("marche").get(key, fallback))

## L'or d'un lot.
static func lot() -> int:
	return maxi(1, int(_num("lot", 20.0)))

## La hausse d'un achat, en part du prix de base.
static func rise() -> float:
	return _num("hausse", 0.15)

## Secondes de jeu pour que le prix redescende d'un cran.
static func cooldown() -> float:
	return maxf(1.0, _num("baisse", 120.0))

## Le prix d'un lot quand personne n'a acheté.
static func base_price(res: String) -> int:
	return maxi(1, int(_num("prix_" + res, 100.0)))

## Le prix d'un lot en ce moment, arrondi à 5 au-dessus : {"bois": 115}.
static func price(res: String) -> Dictionary:
	return {res: ceili(float(base_price(res)) * (1.0 + rise() * float(level)) / 5.0 - 0.0001) * 5}

## Un lot est acheté : le prix monte d'un cran.
static func bought() -> void:
	level += 1

## Le temps passe : le prix redescend, cran par cran.
static func advance(delta: float) -> void:
	if level <= 0:
		cooling = 0.0
		return
	cooling += delta
	while level > 0 and cooling >= cooldown():
		cooling -= cooldown()
		level -= 1
	if level == 0:
		cooling = 0.0

## Secondes avant la prochaine baisse (0 : au plus bas).
static func next_drop() -> float:
	return maxf(0.0, cooldown() - cooling) if level > 0 else 0.0

## Pour la fiche : « au plus bas », « +30 %, baisse dans 1:20 ».
static func rate_text() -> String:
	if level <= 0:
		return "au plus bas"
	var s: int = ceili(next_drop())
	@warning_ignore("integer_division")
	return "+%d %%, baisse dans %d:%02d" % [roundi(rise() * float(level) * 100.0), s / 60, s % 60]

static func reset() -> void:
	level = 0
	cooling = 0.0

static func to_dict() -> Dictionary:
	return {"cran": level, "temps": cooling}

static func load_dict(d: Dictionary) -> void:
	level = maxi(0, int(d.get("cran", 0)))
	cooling = maxf(0.0, float(d.get("temps", 0.0)))
