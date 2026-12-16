extends RefCounted

class_name Conditions

## Ce que le ciel fait au jeu, en ce moment (#57, #58, #72) : la nuit, le
## froid, la météo. Le jeu les recalcule à chaque image (Game._update_world) ;
## les personnages et les bâtiments les lisent ici.
##
## Toutes les valeurs reviennent au neutre à chaque nouvelle partie (reset).

## Part de nuit : 0 en plein jour, 1 en pleine nuit (#57).
static var darkness: float = 0.0
## Couleur de la lumière (CanvasModulate du monde). Les signes qui doivent
## rester bien visibles la nuit (anneau de sélection) la compensent.
static var light: Color = Color.WHITE
## Froid : 0 aucun, 1 plein froid (nuit, neige, hiver, #57). Près du Town
## Center ou d'un bâtiment, on est à l'abri.
static var cold: float = 0.0
## Multiplicateurs de la météo (#58) : déplacement, récolte, vue, usure.
static var move: float = 1.0
static var harvest: float = 1.0
static var sight: float = 1.0
static var wear: float = 1.0
## Fatigue (#65, à venir) : la nuit et la canicule la font monter plus vite.
static var fatigue: float = 1.0
## Activité des animaux : la nuit, ils bougent davantage et les sangliers
## s'éloignent plus de leur arbre (#57).
static var animal_activity: float = 1.0
## Bâtiments debout : on y est à l'abri du froid (positions, en pixels).
static var shelters: Array[Vector2] = []

## Froid de la nuit : −10 % sur les forces (attaque et récolte), fatigue
## 1,5 fois plus rapide (décision du PO, valeurs 🟡 à régler avec #67).
const COLD_FORCE_MALUS: float = 0.10
const COLD_FATIGUE: float = 1.5
## À l'abri du froid à moins de 9 m du centre d'un bâtiment
## (resources/distances.cfg, #129).
static var SHELTER_TILES: float = Distances.tiles("village", "abri", 9.0)
## La nuit, les animaux bougent une fois et demie plus.
const NIGHT_ACTIVITY: float = 1.5

static func reset() -> void:
	darkness = 0.0
	light = Color.WHITE
	cold = 0.0
	move = 1.0
	harvest = 1.0
	sight = 1.0
	wear = 1.0
	fatigue = 1.0
	animal_activity = 1.0
	shelters = []

## Vrai si ce point est à l'abri du froid : près d'un bâtiment debout.
static func is_sheltered_at(pos: Vector2) -> bool:
	var here: Vector2 = IsoUtils.screen_to_tile(pos)
	for s: Vector2 in shelters:
		if here.distance_to(IsoUtils.screen_to_tile(s)) <= SHELTER_TILES:
			return true
	return false

## Multiplicateur des forces à cet endroit : 0,9 en plein froid, loin des
## bâtiments ; 1 sinon.
static func force_factor_at(pos: Vector2) -> float:
	if cold <= 0.0 or is_sheltered_at(pos):
		return 1.0
	return 1.0 - COLD_FORCE_MALUS * clampf(cold, 0.0, 1.0)

## Couleur qui annule la lumière de la nuit : un signe qui la porte reste
## aussi vif qu'en plein jour.
static func compensation() -> Color:
	return Color(1.0 / maxf(0.2, light.r), 1.0 / maxf(0.2, light.g), 1.0 / maxf(0.2, light.b))
