extends RefCounted

class_name Life

## La vie d'un personnage (sprint 13) : son âge et son expérience (#64).
## Tous les personnages en ont une, humains et animaux.
##
## Le temps se compte en périodes de vie de 30 minutes de jeu
## (GameClock.LIFE_PERIOD_SECONDS, 6 mois du calendrier), appelées « mois »
## ci-dessous et dans resources/vie.cfg : la vitesse
## de jeu l'accélère avec tout le reste (#57). Chaque personnage compte ses
## propres mois, depuis son arrivée.
##
## - Âge : il avance avec le temps de jeu. Espérance de vie tirée à la
##   création, entre 8 et 12 mois. Les 2 derniers mois, il est « âgé ».
##   À la fin, il meurt de vieillesse.
## - Vieillissement : tous les 6 mois, −5 % d'attaque et de défense (de la
##   valeur de départ), jamais sous la moitié.
## - Expérience : à la fin de chacun de ses mois, l'intelligence gagne
##   « potentiel × intelligence de départ », et chaque activité pratiquée
##   fait progresser sa caractéristique : gain = potentiel × part du mois
##   passée à l'activité × valeur de départ.
##
## - Fatigue (#65) : de 0 (frais) à 100 (épuisé). Elle monte avec l'effort,
##   moins vite avec une bonne endurance, et redescend au repos, plus ou
##   moins bien selon le lieu et l'heure. Au-dessus de 50, puis de 80, elle
##   freine la vitesse, le rendement et l'attaque.
## - Santé (#68) : la forme physique, de 0 à 100, au fil des mois. Le repos
##   régulier et la nourriture la font monter ; la faim, l'âge et la
##   souffrance la font baisser. Elle joue sur les forces, la récupération
##   et le vieillissement.
## - En souffrance (#68) : blessé, épuisé ou en mauvaise santé.
##
## Les réglages sont dans resources/vie.cfg (LifeRules).

## Il entre dans ses derniers mois : il faudra le remplacer (#89).
signal became_old
## Son espérance de vie est atteinte : il meurt de vieillesse.
signal lifespan_reached
## Fin d'un de ses mois : ce qui a progressé (clé → gain), pour l'affichage.
signal month_passed(gains: Dictionary)

## Activités comptées pour l'apprentissage (#64) et la fatigue (#65).
const REST: String = "repos"
const WALK: String = "marche"
const HARVEST: String = "recolte"
const BUILD: String = "construction"
const FIGHT: String = "combat"
const FLEE: String = "fuite"
const TRAIN: String = "entrainement"
## Chercher à la bibliothèque (#85).
const RESEARCH: String = "recherche"
## Tout sauf le repos : les efforts en général (endurance).
const EFFORT: String = "effort"
## Caractéristiques qui vieillissent.
const AGING_KEYS: Array[String] = ["attaque", "defense"]
## Écart (en part de la valeur de départ) à partir duquel une flèche montre
## qu'une caractéristique a monté ou baissé.
const TREND_MIN: float = 0.005

## Faux : les jauges (fatigue, et plus tard santé et faim) ne bougent pas.
## Les tests les coupent par défaut, pour garder des rendements exacts.
static var gauges: bool = true

var stats: UnitStats = null
## Fatigue (#65), de 0 à 100.
var fatigue: float = 0.0
## Santé (#68), de 0 à 100.
var fitness: float = 80.0
## Points de vie restants (0 à 1), donnés par son porteur à chaque image.
var hp_ratio: float = 1.0
## Nourri ce mois-ci (#68) ; mois de faim d'affilée.
var fed: bool = true
var hunger: int = 0
## Santé gagnée ou perdue par mois, au dernier calcul (flèche du panneau).
var fitness_rate: float = 0.0
## Âge en mois de jeu.
var age: float = 0.0
## Espérance de vie en mois, tirée à la création.
var lifespan: float = 10.0
## Les valeurs de départ de sa fiche (pour l'apprentissage, le plancher du
## vieillissement et les flèches du panneau).
var base: Dictionary = {}
## Secondes passées à chaque activité depuis le début de son mois.
var practice: Dictionary = {}
## Périodes de vieillissement déjà appliquées.
var aging_steps: int = 0
var _month_time: float = 0.0
var _old_told: bool = false
var _end_told: bool = false

func _init(sheet: UnitStats = null, rng: RandomNumberGenerator = null) -> void:
	stats = sheet
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	lifespan = rng.randf_range(LifeRules.num("age", "esperance_min", 8.0), LifeRules.num("age", "esperance_max", 12.0))
	fitness = rng.randf_range(LifeRules.num("sante", "depart_min", 70.0), LifeRules.num("sante", "depart_max", 90.0))
	if stats != null:
		base = stats.values.duplicate()

## Durée d'un mois de jeu, en secondes de jeu.
static func month_seconds() -> float:
	return GameClock.LIFE_PERIOD_SECONDS

func potential() -> float:
	return stats.potential if stats != null else 0.0

## Le temps passe : delta secondes de jeu, passées à cette activité.
## rest : l'efficacité du repos là où il se trouve (#65).
func tick(delta: float, activity: String = REST, rest: float = 1.0) -> void:
	if delta <= 0.0 or _end_told:
		return
	if gauges:
		_tire(delta, activity, rest)
		_care(delta, activity)
	var month: float = month_seconds()
	while delta > 0.0 and not _end_told:
		# on s'arrête à chaque fin de mois, pour compter le mois écoulé
		var step: float = minf(delta, month - _month_time)
		_count(activity, step)
		age += step / month
		_month_time += step
		delta -= step
		if _month_time >= month - 0.0001:
			_month_time = 0.0
			_end_month()
		_check_age()

## La fatigue de l'activité (#65) : l'effort la fait monter (moins vite
## avec une bonne endurance, plus vite la nuit et par canicule), le repos la
## fait descendre, selon l'efficacité du lieu.
func _tire(delta: float, activity: String, rest: float) -> void:
	var rate: float = fatigue_rate(activity, rest)
	if rate < 0.0:
		rate *= recovery_factor()
	fatigue = clampf(fatigue + rate * delta / 60.0, 0.0, 100.0)

## La santé au fil du temps (#68), en points par mois de jeu.
func _care(delta: float, activity: String) -> void:
	fitness_rate = health_rate(activity)
	fitness = clampf(fitness + fitness_rate * delta / month_seconds(), 0.0, 100.0)

## Santé gagnée (ou perdue) par mois, à cette activité : le repos, la
## nourriture ou la faim, l'âge, la souffrance.
func health_rate(activity: String) -> float:
	var rate: float = 0.0
	if activity == REST:
		rate += LifeRules.num("sante", "repos", 8.0)
	elif activity == TRAIN:
		# l'entraînement (#66) : bon en forme, néfaste en souffrance
		rate += LifeRules.num("entrainement", "sante_souffrance" if is_suffering() else "sante_forme", 0.0)
	if fed:
		rate += LifeRules.num("sante", "nourri", 3.0)
	else:
		rate -= LifeRules.num("sante", "faim", 5.0) * maxi(1, hunger)
	if age >= LifeRules.num("sante", "age_debut", 6.0):
		rate -= LifeRules.num("sante", "age", 2.0)
	if is_suffering():
		# trois journées de 10 minutes par période de vie, comme avant le
		# calendrier rapide
		rate -= LifeRules.num("sante", "souffrance_par_jour", 2.0) * 3.0
	return rate

## Une période d'entraînement réussie, en forme (#66) : +1 % de la valeur de
## départ en attaque et en défense, jusqu'à +25 %. Renvoie le gain d'attaque.
func train() -> float:
	var gain: float = LifeRules.num("entrainement", "gain", 0.01)
	var cap: float = 1.0 + LifeRules.num("entrainement", "plafond", 0.25)
	var won: float = 0.0
	for key: String in AGING_KEYS:
		var b: float = float(base.get(key, 0.0))
		var now: float = stats.get_stat(key)
		var after: float = maxf(now, minf(now + gain * b, b * cap))
		stats.values[key] = after
		if key == "attaque":
			won = after - now
	return won

## Un mois de nourriture (#68) : nourri ou pas. La faim qui dure fait
## baisser la santé de plus en plus vite.
func eat(enough: bool) -> void:
	fed = enough
	hunger = 0 if enough else hunger + 1

# --- En souffrance (#68) -----------------------------------------------------------------
func is_wounded() -> bool:
	return hp_ratio < LifeRules.num("souffrance", "blesse", 0.5)

func is_worn_out() -> bool:
	return fatigue > LifeRules.num("souffrance", "epuise", 80.0)

func is_unhealthy() -> bool:
	return fitness < LifeRules.num("sante", "mauvaise", 30.0)

## En souffrance : blessé, épuisé ou en mauvaise santé (#68).
func is_suffering() -> bool:
	return gauges and (is_wounded() or is_worn_out() or is_unhealthy())

## Les causes de sa souffrance, dans l'ordre : « blessé », « épuisé »,
## « en mauvaise santé » (accordées au féminin).
func suffering_causes(female: bool = false) -> Array[String]:
	var out: Array[String] = []
	if not gauges:
		return out
	if is_wounded():
		out.append("blessée" if female else "blessé")
	if is_worn_out():
		out.append("épuisée" if female else "épuisé")
	if is_unhealthy():
		out.append("en mauvaise santé")
	return out

## La récupération (#68) : meilleure en bonne santé, deux fois plus lente
## en souffrance. Pour le repos et la guérison des blessures.
func recovery_factor() -> float:
	var f: float = 1.0
	if fitness >= LifeRules.num("sante", "bonne", 70.0):
		f *= LifeRules.num("sante", "repos_bonne_sante", 1.2)
	if is_suffering():
		f *= LifeRules.num("souffrance", "recuperation", 0.5)
	return f

## PV qui guérissent par seconde (#68, #119) : en assez bonne santé, les
## blessures guérissent seules, d'un PV toutes les 10 secondes ; deux fois
## moins en souffrance. « boost » : le repos (×2) ou l'hôpital (×5). Soigné
## à l'hôpital (« cared »), il guérit même en mauvaise santé.
func healing_per_second(boost: float = 1.0, cared: bool = false) -> float:
	if not gauges or (not cared and fitness < LifeRules.num("sante", "guerison_min", 50.0)):
		return 0.0
	# la technique « Médecine » (#85) : on guérit plus vite, partout
	return LifeRules.num("sante", "guerison", 6.0) / 60.0 * recovery_factor() * boost * Techniques.factor("guerison")

## L'effet de la santé sur les forces (#68) : −20 % sous 30 ; de ×1 à 70
## jusqu'à ×1,1 à 100.
func health_factor() -> float:
	if not gauges:
		return 1.0
	if fitness < LifeRules.num("sante", "mauvaise", 30.0):
		return 1.0 - LifeRules.num("sante", "malus_mauvaise", 0.2)
	var good: float = LifeRules.num("sante", "bonne", 70.0)
	if fitness > good:
		return 1.0 + LifeRules.num("sante", "bonus_max", 0.1) * (fitness - good) / maxf(1.0, 100.0 - good)
	return 1.0

## Fatigue gagnée par minute à cette activité (négative au repos).
func fatigue_rate(activity: String, rest: float = 1.0) -> float:
	var rate: float = LifeRules.num("fatigue", activity, 0.0)
	if rate > 0.0:
		var endurance: float = maxf(0.5, stats.get_stat("endurance")) if stats != null else 5.0
		return rate * LifeRules.num("fatigue", "endurance_reference", 5.0) / endurance * Conditions.fatigue
	return rate * rest

## Le malus de la fatigue (#65) : ×1 jusqu'à 50, ×0,9 au-dessus, ×0,7
## au-dessus de 80. Sur la vitesse, le rendement et l'attaque.
func fatigue_factor() -> float:
	if fatigue > LifeRules.num("fatigue", "seuil_2", 80.0):
		return 1.0 - LifeRules.num("fatigue", "malus_2", 0.3)
	if fatigue > LifeRules.num("fatigue", "seuil_1", 50.0):
		return 1.0 - LifeRules.num("fatigue", "malus_1", 0.1)
	return 1.0

## Épuisé : il doit s'arrêter et se reposer (#65).
func is_exhausted() -> bool:
	return fatigue >= 100.0

## Assez reposé pour reprendre sa tâche (50 par défaut).
func is_rested() -> bool:
	return fatigue <= LifeRules.num("fatigue", "reprise", 50.0)

## Ce qui freine ou aide ses forces en ce moment : vitesse, rendement,
## attaque. Les bonus et malus se multiplient, jamais sous un quart (#62).
func efficiency() -> float:
	return maxf(0.25, fatigue_factor() * health_factor())

## Espérance de vie, avec le bonus d'une très bonne santé (#68) : jusqu'à
## +2 mois à 100 de santé, à partir de 80.
func effective_lifespan() -> float:
	if not gauges:
		return lifespan
	var top: float = LifeRules.num("sante", "tres_bonne", 80.0)
	var bonus: float = clampf((fitness - top) / maxf(1.0, 100.0 - top), 0.0, 1.0)
	return lifespan + LifeRules.num("sante", "vie_bonus", 2.0) * bonus

## Fait passer le temps d'un coup (débogage F8, tests), au repos.
func advance(seconds: float, activity: String = REST) -> void:
	tick(seconds, activity)

func _count(activity: String, seconds: float) -> void:
	practice[activity] = float(practice.get(activity, 0.0)) + seconds
	if activity != REST:
		practice[EFFORT] = float(practice.get(EFFORT, 0.0)) + seconds

## Fin d'un de ses mois : l'intelligence et l'apprentissage par la pratique.
func _end_month() -> void:
	var gains: Dictionary = {}
	if stats != null:
		var p: float = potential()
		_gain("intelligence", p * float(base.get("intelligence", 0.0)), gains)
		for activity: String in practice:
			var share: float = clampf(float(practice[activity]) / month_seconds(), 0.0, 1.0)
			for key: String in LifeRules.trained_by(activity):
				_gain(key, p * share * float(base.get(key, 0.0)), gains)
	practice.clear()
	month_passed.emit(gains)

func _gain(key: String, amount: float, gains: Dictionary) -> void:
	if amount <= 0.0:
		return
	stats.values[key] = stats.get_stat(key) + amount
	gains[key] = float(gains.get(key, 0.0)) + amount

## Vieillissement, « âgé », mort de vieillesse.
func _check_age() -> void:
	var period: float = LifeRules.num("age", "vieillissement_periode", 6.0)
	while stats != null and period > 0.0 and floori(age / period) > aging_steps:
		aging_steps += 1
		_grow_older()
	if not _old_told and is_old():
		_old_told = true
		became_old.emit()
	if not _end_told and age >= effective_lifespan():
		_end_told = true
		lifespan_reached.emit()

## −5 % de la valeur de départ en attaque et en défense, sans passer sous la
## moitié de la valeur de départ.
func _grow_older() -> void:
	var loss: float = LifeRules.num("age", "vieillissement_perte", 0.05)
	# en très bonne santé, la perte est réduite de moitié (#68)
	if gauges and fitness > LifeRules.num("sante", "tres_bonne", 80.0):
		loss *= 0.5
	var floor_share: float = LifeRules.num("age", "vieillissement_plancher", 0.5)
	for key: String in AGING_KEYS:
		var b: float = float(base.get(key, 0.0))
		stats.values[key] = maxf(b * floor_share, stats.get_stat(key) - loss * b)

## Dans ses derniers mois (2 par défaut) : « âgé ».
func is_old() -> bool:
	return age >= effective_lifespan() - LifeRules.num("age", "age_avance", 2.0)

## Trop vieux (#89, décision du PO du 14 décembre) : dans ses derniers
## mois, il ne produit plus qu'une part de son rendement (un quart).
func work_factor() -> float:
	return LifeRules.num("age", "rendement_vieux", 0.25) if is_old() else 1.0

## Mois qui lui restent à vivre.
func months_left() -> float:
	return maxf(0.0, effective_lifespan() - age)

## +1 si la caractéristique a monté depuis sa création, −1 si elle a baissé.
func trend(key: String) -> int:
	if stats == null or not base.has(key):
		return 0
	var b: float = float(base[key])
	var d: float = stats.get_stat(key) - b
	if absf(d) <= maxf(0.001, absf(b) * TREND_MIN):
		return 0
	return 1 if d > 0.0 else -1

## Potentiel en étoiles (0 à 5) : une étoile par 0,02.
func stars() -> int:
	return clampi(roundi(potential() / 0.02), 0, 5)
