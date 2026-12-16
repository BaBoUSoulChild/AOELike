extends Unit

class_name Animal

## Famille des animaux (#37) : ils errent au pas autour de leur coin, puis
## fuient ou chargent quand on les menace (sanglier, lapin, cerf). La charge
## s'appuiera sur l'attaque (#39).

## Réaction à une menace : le lapin et le cerf fuient, le sanglier charge.
enum Temper { SHY, AGGRESSIVE }

## Il réagit à une menace : il charge (charging) ou il fuit (#83 : un
## symbole s'affiche au-dessus de lui, « !! » ou « ! »).
signal alerted(animal: Animal, charging: bool)

@export var temper: Temper = Temper.SHY
## Errance : rayon autour du point de départ (en pixels, sur l'axe x ; deux
## fois moins sur l'axe y, à cause de la vue isométrique).
@export var wander_radius: float = 96.0
@export var wander_pause_min: float = 2.0
@export var wander_pause_max: float = 5.0
## Allure de l'errance, par rapport à la vitesse de course.
@export var wander_pace: float = 0.4
## Distance parcourue en fuyant une menace.
@export var flee_distance: float = 192.0

## Coin de l'animal : il erre autour de ce point.
var home: Vector2 = Vector2.ZERO
var _pause: float = 0.0

## Le petit devient adulte (#69) : le jeu le raconte.
signal grew_up(animal: Animal)

## Croissance (#69) : 0 à la naissance, 1 adulte. Un petit est plus petit,
## n'attaque pas, fuit, et suit un adulte (parent). Le jeu met growth à 0
## avant de le poser sur la carte, pour qu'il ait les dessins des petits.
var growth: float = 1.0
var parent: Animal = null
var _adult_scale: float = 0.0
var _adult_hit: Rect2 = Rect2()
var _adult_hp: float = 0.0

func _init() -> void:
	faction = Faction.WILD
	falls_over = false
	placeholder_color = Color(0.45, 0.3, 0.18)
	placeholder_size = Vector2(36.0, 24.0)

func _ready() -> void:
	super._ready()
	if stats != null and stats.temper != "":
		temper = Temper.AGGRESSIVE if stats.temper == "agressif" else Temper.SHY
	home = position
	_pause = randf_range(wander_pause_min, wander_pause_max)
	_adult_scale = sprite_scale
	_adult_hit = hit_rect
	_adult_hp = health.max_hp
	if is_young():
		temper = Temper.SHY
		_apply_growth()

## Le nom du petit (« petit » dans sa fiche) tant qu'il grandit.
func get_class_label() -> String:
	if is_young():
		var young: String = str(UnitStats.class_sheet(class_id).get("petit", ""))
		if young != "":
			return young
	return super.get_class_label()

## Vrai tant que c'est un petit (marcassin, lapereau, faon).
func is_young() -> bool:
	return growth < 1.0

## Sa taille par rapport à l'adulte : taille_petit à la naissance, puis 1.
func size_share() -> float:
	return lerpf(LifeRules.num("faune", "taille_petit", 0.6), 1.0, clampf(growth, 0.0, 1.0))

## Part de la nourriture d'un adulte que donne sa carcasse.
func food_share() -> float:
	return lerpf(LifeRules.num("faune", "nourriture_petit", 0.3), 1.0, clampf(growth, 0.0, 1.0))

func _apply_growth() -> void:
	var k: float = size_share()
	sprite_scale = _adult_scale * k
	hit_rect = Rect2(_adult_hit.position * k, _adult_hit.size * k)
	var ratio: float = health.ratio()
	health.max_hp = _adult_hp * lerpf(LifeRules.num("faune", "pv_petit", 0.4), 1.0, clampf(growth, 0.0, 1.0))
	health.hp = health.max_hp * ratio

## Il grandit : adulte en « croissance » mois (#69). Ses caractéristiques
## montent avec lui ; adulte, il prend les dessins et le tempérament des
## adultes.
func grow(delta: float) -> void:
	if not is_young() or is_dead():
		return
	growth = minf(1.0, growth + delta / (LifeRules.num("faune", "croissance", 2.0) * Life.month_seconds()))
	_apply_growth()
	if not is_young():
		parent = null
		if stats != null and stats.temper != "":
			temper = Temper.AGGRESSIVE if stats.temper == "agressif" else Temper.SHY
		anims = _make_animations()
		grew_up.emit(self)

func _update_state(delta: float) -> void:
	super._update_state(delta)
	grow(delta)
	if not is_settled():
		return
	speed_factor = 1.0
	# la nuit, les animaux bougent davantage (#57)
	_pause -= delta * Conditions.animal_activity
	if _pause <= 0.0:
		_pause = randf_range(wander_pause_min, wander_pause_max)
		_wander()

## Épuisé (#65) : il s'allonge et s'endort, même en pleine charge.
func can_collapse_from_fatigue() -> bool:
	return _state != State.RESTING and _state != State.DEAD and _state != State.FLEEING

## Endormi, il ne répond pas à l'appel de sa meute : seul un coup le
## réveille (#65, proposition du 14 décembre).
func attack(target: Unit, ordered: bool = true) -> bool:
	if _state == State.RESTING or is_young():
		return false  # un petit n'attaque pas, il fuit (#69)
	return super.attack(target, ordered)

## Fait quelques pas au hasard autour de son coin.
func _wander() -> void:
	if _follow_parent():
		return
	var a: float = randf() * TAU
	var r: float = sqrt(randf()) * wander_radius
	move_to(home + Vector2(cos(a) * r, sin(a) * r * 0.5))
	speed_factor = wander_pace

## Attaqué (#39) : le craintif fuit, l'agressif charge son attaquant, puis
## retourne errer quand il est mort ou parti.
func _react_to_attack(attacker: Unit) -> void:
	if temper == Temper.SHY:
		react_to_threat(attacker)
	elif _state != State.ATTACKING:
		if attack(attacker, false):
			alerted.emit(self, true)

## Une menace approche : il fuit à toute allure dans la direction opposée
## (lapin, cerf). Le sanglier, lui, tient bon.
func react_to_threat(source: Node2D) -> void:
	if temper != Temper.SHY or source == null:
		return
	var away: Vector2 = position - source.position
	if away.length_squared() < 0.01:
		away = Vector2.RIGHT.rotated(randf() * TAU)
	move_to(position + away.normalized() * flee_distance)
	speed_factor = 1.0
	alerted.emit(self, false)

## Un petit suit son parent (#69) : il trotte à côté de lui.
func _follow_parent() -> bool:
	if not is_young() or parent == null or not is_instance_valid(parent) or parent.is_dead():
		return false
	var a: float = randf() * TAU
	move_to(parent.position + Vector2(cos(a) * 22.0, sin(a) * 11.0))
	speed_factor = maxf(wander_pace, 0.6)
	return true
