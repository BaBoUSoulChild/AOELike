extends RefCounted

class_name Taxes

## Les impôts (#87, sprint 26) : une fois la monnaie découverte, chaque
## échange du marché ou du marchand rapporte une part de sa valeur au trésor.
## Le joueur règle le taux dans la fiche du marché, de 0 à 30 %, 10 % au
## départ. Lourds, ils fâchent le village ; légers, ils lui plaisent (Mood,
## « impots_lourds » et « impots_legers »).
##
## Les habitants n'oublient pas tout de suite : le taux ressenti monte d'un
## coup avec le taux, mais redescend lentement. Monter les impôts juste le
## temps d'un échange ne trompe donc personne.
##
## La fraction de pièce due attend l'échange suivant : rien ne se perd.
## Réglages : [impots] de resources/marchand.cfg.

static var rate: int = 10
static var felt: float = 10.0
static var due: float = 0.0
## Les pièces perçues depuis le début de la partie.
static var total: int = 0

static func _rule(key: String, fallback: float) -> float:
	return float(Caravan.cfg().get_value("impots", key, fallback))

static func normal() -> int:
	return int(_rule("normal", 10.0))

static func most() -> int:
	return maxi(1, int(_rule("max", 30.0)))

static func step() -> int:
	return maxi(1, int(_rule("pas", 5.0)))

static func set_rate(percent: int) -> void:
	rate = clampi(percent, 0, most())

## Un échange de cette valeur, en pièces : ce qui entre au trésor.
static func collect(value: float) -> int:
	due += value * float(rate) / 100.0
	var coins: int = floori(due + 0.0001)
	due = maxf(0.0, due - float(coins))
	total += coins
	return coins

## La valeur en pièces d'une quantité d'or.
static func gold_value(gold: int) -> float:
	return float(gold) / maxf(1.0, _rule("or_par_piece", 6.0))

## Le temps passe. levied : les impôts sont-ils levés en ce moment (monnaie
## connue, marché ouvert) ? Sinon, le village revient à la normale.
static func advance(delta: float, levied: bool) -> void:
	var target: float = float(rate if levied else normal())
	if target >= felt:
		felt = target
	else:
		felt = move_toward(felt, target, _rule("oubli", 4.0) * delta / 60.0)

## Ce que pèsent les impôts sur l'humeur, de 0 à 1.
static func heavy() -> float:
	return clampf((felt - normal()) / maxf(1.0, most() - normal()), 0.0, 1.0)

static func light() -> float:
	return clampf((normal() - felt) / maxf(1.0, normal()), 0.0, 1.0)

static func reset() -> void:
	rate = normal()
	felt = float(rate)
	due = 0.0
	total = 0

static func to_dict() -> Dictionary:
	return {"taux": rate, "ressenti": felt, "du": due, "total": total}

## Une partie d'avant les impôts prend le taux de départ.
static func load_dict(d: Dictionary) -> void:
	reset()
	set_rate(int(d.get("taux", rate)))
	felt = clampf(float(d.get("ressenti", rate)), 0.0, most())
	due = maxf(0.0, float(d.get("du", 0.0)))
	total = maxi(0, int(d.get("total", 0)))
