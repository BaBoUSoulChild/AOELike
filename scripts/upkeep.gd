extends RefCounted

class_name Upkeep

## Usure et entretien des bâtiments (#55) : les règles et leurs réglages.
##
## Deux jauges distinctes : les points de vie (coups, réparation) et
## l'entretien, de 100 % à 0 %, qui baisse avec le temps, même sans
## attaque. Plus l'entretien est bas, plus le bâtiment subit de dégâts
## (coefficient de destruction). Sous 50 % il a l'air négligé ; sous 25 %
## il perd lentement des PV ; à 0 % il s'effondre.

## L'usure suit le calendrier (décision du PO) : bois −30 % par mois, pierre
## −12 % par mois. Un mois du calendrier (#57) dure 30 minutes de jeu
## (secondes de jeu : la vitesse de jeu l'accélère) : −1 % et −0,4 % par
## minute.
const MINUTES_PER_MONTH: float = GameClock.LIFE_PERIOD_SECONDS / 60.0
const WEAR_PER_MONTH: Dictionary = {"bois": 0.30, "pierre": 0.12}
## Fondations : l'usure est multipliée par 1 (parfaites) jusqu'à 3 (les pires).
const FOUNDATION_FACTOR_MAX: float = 3.0
## Coefficient de destruction : ×1 à 100 % d'entretien, jusqu'à ×3 à 0 %.
const DESTRUCTION_MAX: float = 3.0
## Seuils : négligé, puis menace d'effondrement.
const NEGLECTED_BELOW: float = 0.5
const THREAT_BELOW: float = 0.25
## Sous le seuil de menace : part de ses PV maximum perdue par minute.
const DECAY_PER_MINUTE: float = 0.05
## À 0 % : l'alerte précède l'effondrement de quelques secondes.
const COLLAPSE_WARNING: float = 5.0
## Effondrement : dégâts aux unités à moins d'une tuile de l'emprise, de 20
## (une tuile) à 40 (trois tuiles et plus).
const COLLAPSE_DAMAGE_MIN: float = 20.0
const COLLAPSE_DAMAGE_MAX: float = 40.0
const COLLAPSE_REACH_TILES: float = 1.0
## Entretenir : remettre de 0 à 100 % coûte 20 % de ses matériaux (pas l'or).
const COST_SHARE: float = 0.2
## Vitesse d'entretien par point de force de construction : 0,1 % par
## seconde. Villageois (1) : 0,1 %/s, 17 minutes de 0 à 100 % ; artisan (10) :
## 1 %/s, moins de 2 minutes.
const PER_POINT: float = 0.001
## Reprise des fondations par un artisan : un quart du prix du bâtiment, et
## la moitié du travail du chantier.
const REWORK_COST_SHARE: float = 0.25
const REWORK_WORK_SHARE: float = 0.5
## La reprise n'est proposée que si un artisan ferait au moins 1 point de
## mieux (#114).
const REWORK_MIN_GAIN: float = 0.01

## Usure par minute de jeu, sans les fondations : la moyenne des matériaux,
## pondérée par la composition du bâtiment (l'or ne s'use pas).
static func base_per_minute(cost: Dictionary) -> float:
	var total: float = 0.0
	var weighted: float = 0.0
	for res: String in cost:
		if WEAR_PER_MONTH.has(res):
			total += float(cost[res])
			weighted += float(cost[res]) * float(WEAR_PER_MONTH[res])
	if total <= 0.0:
		return 0.0
	return weighted / total / MINUTES_PER_MONTH

## Multiplicateur des fondations : 1 à 100 %, 3 à 0 %.
static func foundation_factor(quality: float) -> float:
	return 1.0 + (FOUNDATION_FACTOR_MAX - 1.0) * (1.0 - clampf(quality, 0.0, 1.0))

## Usure par seconde de jeu ; les intempéries (#58) l'accélèrent
## (Conditions.wear : orage, neige).
static func per_second(cost: Dictionary, quality: float) -> float:
	return base_per_minute(cost) / 60.0 * foundation_factor(quality) * Conditions.wear

## Coefficient de destruction : à 50 %, un coup de 10 en fait 20.
static func destruction(upkeep: float) -> float:
	return 1.0 + (DESTRUCTION_MAX - 1.0) * (1.0 - clampf(upkeep, 0.0, 1.0))

## Matériaux à payer par point d'entretien (1.0 = 100 %), hors or.
static func cost_per_unit(cost: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for res: String in cost:
		if res != "or":
			out[res] = float(cost[res]) * COST_SHARE
	return out

## Dégâts de l'effondrement selon la taille de l'emprise : le minimum pour
## une maison (3 tuiles, 9 m, #125), 5 de plus par tuile de côté en plus.
static func collapse_damage(footprint_tiles: int) -> float:
	return clampf(COLLAPSE_DAMAGE_MIN + 5.0 * float(footprint_tiles - 3), COLLAPSE_DAMAGE_MIN, COLLAPSE_DAMAGE_MAX)

## Prix de la reprise des fondations : un quart du prix, arrondi au-dessus.
static func rework_cost(cost: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for res: String in cost:
		var n: int = ceili(float(cost[res]) * REWORK_COST_SHARE - 0.0001)
		if n > 0:
			out[res] = n
	return out
