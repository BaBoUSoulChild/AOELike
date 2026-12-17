extends Node

class_name GameClock

## L'horloge du jeu (#57) : l'heure du jour, la date et la lumière du soleil.
##
## Elle compte en secondes de jeu : la vitesse de jeu (Settings.game_speed)
## accélère tout le jeu à la fois, horloge comprise, comme dans Age of
## Empires II. En vitesse normale, un mois dure 30 minutes ; en rapide 15,
## en lente une heure (décision du PO).
##
## Un mois compte 3 journées ; une journée, 2/3 de jour et 1/3 de nuit. Une
## saison dure 3 mois (climat tempéré, #72), une année 12 mois.
##
## Les autres systèmes écoutent ses signaux : aube, midi, crépuscule, nuit,
## nouveau jour, nouveau mois, nouvelle saison.

signal dawn
signal noon
signal dusk
signal night
signal new_day(day: int)
signal new_month(month: int, year: int)
signal new_season(season: int)

enum Phase { DAWN, DAY, DUSK, NIGHT }

## Une journée en secondes de jeu : 10 minutes (un mois de 3 journées =
## 30 minutes en vitesse normale).
const DAY_SECONDS: float = 600.0
const DAYS_PER_MONTH: int = 3
const MONTH_SECONDS: float = DAY_SECONDS * DAYS_PER_MONTH
const MONTHS_PER_SEASON: int = 3
const MONTHS_PER_YEAR: int = 12
## Moments de la journée, en part de la journée (0 = lever du jour).
## L'aube dure les premiers 6 % ; le crépuscule commence à 58 % ; la nuit
## tombe aux 2/3 et dure jusqu'au lever suivant.
const DAWN_END: float = 0.06
const NOON: float = 1.0 / 3.0
const DUSK_START: float = 0.58
const NIGHT_START: float = 2.0 / 3.0
## La partie commence au matin, le premier jour du premier mois.
const START_TIME: float = 0.1

## Lumière du soleil au fil de la journée : [moment, couleur]. Aube rosée,
## jour neutre, crépuscule orangé, nuit bleutée. La nuit n'est jamais noire :
## les unités et les ressources restent bien visibles.
const LIGHT_KEYS: Array = [
	[0.0, Color(1.0, 0.86, 0.86)],
	[DAWN_END, Color(1.0, 1.0, 1.0)],
	[DUSK_START, Color(1.0, 1.0, 1.0)],
	[0.63, Color(1.0, 0.8, 0.62)],
	[NIGHT_START + 0.02, Color(0.62, 0.68, 0.92)],
	[0.97, Color(0.62, 0.68, 0.92)],
	[1.0, Color(1.0, 0.86, 0.86)],
]

## Secondes de jeu depuis le lever du premier jour.
var elapsed: float = START_TIME * DAY_SECONDS
## Faux : l'horloge est arrêtée (les tests la font avancer à la main).
var running: bool = true

func _process(delta: float) -> void:
	if running:
		advance(delta)

## Fait passer le temps : émet, dans l'ordre, chaque signal franchi.
func advance(seconds: float) -> void:
	if seconds <= 0.0:
		return
	var from: float = elapsed
	elapsed += seconds
	var day0: int = int(floor(from / DAY_SECONDS))
	var day1: int = int(floor(elapsed / DAY_SECONDS))
	for d in range(day0, day1 + 1):
		var base: float = float(d) * DAY_SECONDS
		if d > day0:
			_on_new_day(d)
			dawn.emit()
		for mark: Array in [[NOON, noon], [DUSK_START, dusk], [NIGHT_START, night]]:
			var at: float = base + float(mark[0]) * DAY_SECONDS
			if from < at and at <= elapsed:
				(mark[1] as Signal).emit()

func _on_new_day(day_index: int) -> void:
	new_day.emit(day_index + 1)
	if day_index % DAYS_PER_MONTH == 0:
		var m: int = day_index / DAYS_PER_MONTH
		new_month.emit(m % MONTHS_PER_YEAR + 1, m / MONTHS_PER_YEAR + 1)
		if m % MONTHS_PER_SEASON == 0:
			new_season.emit((m % MONTHS_PER_YEAR) / MONTHS_PER_SEASON)

## Heure du jour : 0 au lever, 2/3 à la tombée de la nuit, 1 au lever suivant.
func time_of_day() -> float:
	return fposmod(elapsed, DAY_SECONDS) / DAY_SECONDS

## Numéro du jour depuis le début de la partie (1 = premier jour).
func day_number() -> int:
	return int(floor(elapsed / DAY_SECONDS)) + 1

## Jour dans le mois : 1 à 3.
func day_of_month() -> int:
	return (day_number() - 1) % DAYS_PER_MONTH + 1

## Mois écoulés depuis le début de la partie (0 = premier mois).
func months_elapsed() -> int:
	return int(floor(elapsed / MONTH_SECONDS))

## Mois de l'année : 1 à 12.
func month() -> int:
	return months_elapsed() % MONTHS_PER_YEAR + 1

## Année : 1 la première.
func year() -> int:
	return months_elapsed() / MONTHS_PER_YEAR + 1

## Saison : 0 à 3 dans l'année (le climat leur donne un nom, #72).
func season_index() -> int:
	return (month() - 1) / MONTHS_PER_SEASON

## Part du mois écoulée (0 à 1).
## Saisons écoulées depuis le début de la partie (0 pendant la première).
func seasons_elapsed() -> int:
	return months_elapsed() / MONTHS_PER_SEASON

## Mois écoulés depuis le début de la saison en cours, avec la fraction du
## mois en cours (de 0 à MONTHS_PER_SEASON).
func months_into_season() -> float:
	return float(months_elapsed() % MONTHS_PER_SEASON) + month_progress()

func month_progress() -> float:
	return fposmod(elapsed, MONTH_SECONDS) / MONTH_SECONDS

func phase() -> Phase:
	var t: float = time_of_day()
	if t < DAWN_END:
		return Phase.DAWN
	if t < DUSK_START:
		return Phase.DAY
	if t < NIGHT_START:
		return Phase.DUSK
	return Phase.NIGHT

func is_night() -> bool:
	return phase() == Phase.NIGHT

## Part de nuit : 0 en plein jour, 1 en pleine nuit, avec une transition
## douce au crépuscule et à l'aube.
func darkness() -> float:
	return darkness_at(time_of_day())

static func darkness_at(t: float) -> float:
	var night_full: float = NIGHT_START + 0.02
	if t >= 0.97:
		return clampf((1.0 - t) / 0.03, 0.0, 1.0)
	if t >= night_full:
		return 1.0
	if t >= DUSK_START:
		return clampf((t - DUSK_START) / (night_full - DUSK_START), 0.0, 1.0)
	return 0.0

## Couleur de la lumière du soleil à cette heure.
func light_color() -> Color:
	return light_at(time_of_day())

static func light_at(t: float) -> Color:
	for i in range(1, LIGHT_KEYS.size()):
		var k1: Array = LIGHT_KEYS[i]
		if t <= float(k1[0]):
			var k0: Array = LIGHT_KEYS[i - 1]
			var w: float = (t - float(k0[0])) / maxf(0.0001, float(k1[0]) - float(k0[0]))
			return (k0[1] as Color).lerp(k1[1] as Color, clampf(w, 0.0, 1.0))
	return LIGHT_KEYS[-1][1]

## Débogage : passe au moment suivant (aube, midi, crépuscule, nuit), en
## émettant les signaux franchis.
func skip_to_next_phase() -> void:
	var t: float = time_of_day()
	var marks: Array[float] = [NOON, DUSK_START, NIGHT_START, 1.0]
	for m: float in marks:
		if t < m - 0.0001:
			advance((m - t) * DAY_SECONDS + 0.01)
			return

## Débogage et tests : avance jusqu'à l'heure t (0 à 1) du jour suivant ou
## du jour même si elle n'est pas encore passée.
func skip_to(t: float) -> void:
	var now: float = time_of_day()
	var wait: float = t - now
	if wait <= 0.0:
		wait += 1.0
	advance(wait * DAY_SECONDS)

## Date affichée : « Mois 3 · An 1 ».
## La date du bandeau, avec le jour (#175) : un mois dure longtemps, le jour
## montre que le temps passe. « Jour 2 · Mois 1 · An 1 ».
func day_date_text() -> String:
	return "Jour %d · %s" % [day_of_month(), date_text()]

func date_text() -> String:
	return "Mois %d · An %d" % [month(), year()]
