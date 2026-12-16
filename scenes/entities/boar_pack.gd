extends Node2D

class_name BoarPack

## Une meute de sangliers (#42) : de 2 à 4 sangliers qui vivent autour d'un
## arbre, leur coin. Ils restent autour de lui, même s'il est abattu.
##
## Comportement sauvage (#43) : un humain qui entre dans la zone d'alerte
## fait charger toute la meute sur l'humain le plus proche de l'arbre. Si la
## cible s'éloigne trop de l'arbre (la laisse), la meute renonce et rentre.
## Un sanglier attaqué : toute la meute se défend.

const MIN_SIZE: int = 2
const MAX_SIZE: int = 4

# --- Réglages du comportement sauvage (#43), en tuiles depuis l'arbre --------
# (en mètres dans resources/distances.cfg, #129)
## Zone d'alerte : un humain plus près que ça déclenche la charge.
static var ALERT_TILES: float = Distances.tiles("meute", "alerte", 9.0)
## Laisse : une cible plus loin que ça, la meute renonce et rentre.
static var LEASH_TILES: float = Distances.tiles("meute", "laisse", 18.0)
## La meute regarde autour d'elle 4 fois par seconde.
const SCAN_INTERVAL: float = 0.25
## Débogage : la touche F3 montre les zones (alerte en orange, laisse en rouge).
const ALERT_COLOR: Color = Color(1.0, 0.6, 0.1, 0.9)
const LEASH_COLOR: Color = Color(0.9, 0.15, 0.1, 0.7)
static var show_zones: bool = false

## La meute charge un humain (le jeu le fait raconter au narrateur).
signal charged(pack: BoarPack, target: Unit)

## Groupe des meutes : les villageois évitent leur zone d'alerte quand ils
## cherchent seuls une ressource (#102).
const GROUP: StringName = &"meutes"

## L'arbre de la meute.
var den: ResourceNode = null
var members: Array[Boar] = []
## L'humain qu'elle charge, ou null.
var target: Unit = null
var _scan: float = 0.0

## Pose la meute autour de son arbre : count sangliers, ajoutés à container.
func _ready() -> void:
	add_to_group(GROUP)

## Vrai si pos est dans la zone d'alerte d'une meute encore en vie.
static func guards(tree: SceneTree, pos: Vector2) -> bool:
	for node: Node in tree.get_nodes_in_group(GROUP):
		var pack := node as BoarPack
		if pack != null and not pack.alive().is_empty() and pack.tiles_from_den(pos) <= ALERT_TILES:
			return true
	return false

func setup(den_tree: ResourceNode, count: int, container: Node, rng: RandomNumberGenerator) -> void:
	den = den_tree
	setup_at(den_tree.position, count, container, rng)

## La grotte de la meute (#133), ou null (elle vit autour d'un arbre).
var cave: Cave = null

## Une meute qui vit dans une grotte : elle tourne devant l'entrée.
func setup_in_cave(home_cave: Cave, count: int, container: Node, rng: RandomNumberGenerator) -> void:
	cave = home_cave
	home_cave.pack = self
	setup_at(home_cave.lair(), count, container, rng)

func setup_at(home: Vector2, count: int, container: Node, rng: RandomNumberGenerator) -> void:
	position = home
	for i in count:
		var boar := Boar.new()
		boar.position = Boar.random_spot(position, rng)
		boar.pack = self
		container.add_child(boar)
		boar.home = position
		boar.attacked.connect(_on_member_attacked)
		members.append(boar)

## Les sangliers encore en vie.
func alive() -> Array[Boar]:
	var out: Array[Boar] = []
	for b: Boar in members:
		if is_instance_valid(b) and not b.is_dead():
			out.append(b)
	return out

## Distance d'un point à l'arbre de la meute, en tuiles.
func tiles_from_den(pos: Vector2) -> float:
	return Boar.tile_distance(pos, position)

func _process(delta: float) -> void:
	_scan -= delta
	if _scan > 0.0:
		return
	_scan = SCAN_INTERVAL
	var pack_alive: Array[Boar] = alive()
	if pack_alive.is_empty():
		target = null
		return
	if target != null:
		if not _can_hunt(target) or tiles_from_den(target.position) > LEASH_TILES:
			_give_up(pack_alive)
		else:
			for b: Boar in pack_alive:
				b.join_charge(target)  # ceux qui n'y sont pas encore (après un coup)
			return
	var intruder: Unit = _nearest_intruder()
	if intruder != null:
		_charge(intruder, pack_alive)

## Un humain qu'elle peut charger : vivant, dehors (pas à l'abri).
func _can_hunt(u: Variant) -> bool:
	return is_instance_valid(u) and u is Human and (u as Unit).is_targetable()

## L'humain le plus proche de l'arbre, dans la zone d'alerte.
func _nearest_intruder() -> Unit:
	var best: Unit = null
	var best_d: float = ALERT_TILES
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		if not _can_hunt(node):
			continue
		var d: float = tiles_from_den((node as Unit).position)
		if d <= best_d:
			best_d = d
			best = node as Unit
	return best

func _charge(who: Unit, pack_alive: Array[Boar]) -> void:
	target = who
	for b: Boar in pack_alive:
		b.join_charge(who)
	charged.emit(self, who)

## La cible est morte, à l'abri ou trop loin : chacun rentre à l'arbre.
func _give_up(pack_alive: Array[Boar]) -> void:
	target = null
	for b: Boar in pack_alive:
		b.go_home()

## Défense collective : on attaque un des leurs, toute la meute répond.
func _on_member_attacked(_boar: Unit, attacker: Unit) -> void:
	if target == null and _can_hunt(attacker) and tiles_from_den(attacker.position) <= LEASH_TILES:
		_charge(attacker, alive())

# --- Débogage : les zones -----------------------------------------------------
func _draw() -> void:
	if not show_zones:
		return
	# un cercle en tuiles devient une ellipse couchée à l'écran
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	var k: float = IsoUtils.TILE_WIDTH / 2.0 * sqrt(2.0)
	draw_arc(Vector2.ZERO, ALERT_TILES * k, 0.0, TAU, 72, ALERT_COLOR, 3.0)
	draw_arc(Vector2.ZERO, LEASH_TILES * k, 0.0, TAU, 96, LEASH_COLOR, 2.0)
