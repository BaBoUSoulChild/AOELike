extends Unit

class_name Boat

## Un bateau (#223). C'est un personnage qui ne marche que sur l'eau : il a
## sa fiche (resources/classes.cfg, famille « bateau »), ses points de vie, son
## anneau et ses ordres, mais il cherche son chemin sur la grille de l'eau
## (PathGrid.sea) et n'a ni âge, ni faim, ni fatigue.
##
## Il n'avance qu'avec quelqu'un à bord. Ses occupants viennent du village :
## ils montent depuis la rive, disparaissent de la carte comme à l'abri, et
## redescendent sur la rive. Coulé, ses occupants nagent jusqu'à la rive si
## elle est à moins de SWIM_METRES ; sinon, ils se noient.
##
## Ce fichier ne connaît que le bateau ; les ordres du joueur, les ports et la
## rive sont l'affaire de Marine.

signal boarded(boat: Boat, human: Human)
signal landed(boat: Boat, humans: Array[Human])
## Il coule : ceux qui ont rejoint la rive, ceux qui se sont noyés.
signal sunk(boat: Boat, saved: Array[Human], drowned: Array[Human])

## La rive à cette distance ou moins : on monte à bord, on en descend.
const BOARD_METRES: float = 7.5
## Naufrage : à cette distance de la rive ou moins, on la rejoint à la nage.
const SWIM_METRES: float = 15.0
## Le roulis au repos : hauteur en pixels et durée d'une oscillation.
const BOB_PIXELS: float = 2.0
const BOB_TIME: float = 2.8
## Le temps de couler, puis l'épave disparaît.
## La vague qui le jette à terre, en pixels par seconde.
const STRAND_SPEED: float = 260.0
const SINK_TIME: float = 3.5
const SINK_DEPTH: float = 46.0
## Le sillage : un point toutes les tant de secondes, qui s'efface.
const WAKE_EVERY: float = 0.12
const WAKE_LIFE: float = 1.6
## L'anneau de sélection épouse la coque et tourne avec elle : sa largeur pour
## une longueur de 1, et l'eau laissée tout autour, en pixels.
const RING_BEAM: float = 0.44
const RING_MARGIN: float = 12.0

## Il regarde si la place où il va est libre à partir de cette distance, en mètres.
const PLACE_METRES: float = 12.0

## La barque d'Ewen, le héros du mode Histoire : lui à la barre.
const HERO_LOOKS: Dictionary = {
	"peche": [
		preload("res://assets/story/ewen/barque_peche_ewen_e.png"),
		preload("res://assets/story/ewen/barque_peche_ewen_se.png"),
		preload("res://assets/story/ewen/barque_peche_ewen_s.png"),
		preload("res://assets/story/ewen/barque_peche_ewen_ne.png"),
		preload("res://assets/story/ewen/barque_peche_ewen_n.png"),
	],
	"filet": [
		preload("res://assets/story/ewen/barque_filet_ewen_e.png"),
		preload("res://assets/story/ewen/barque_filet_ewen_se.png"),
		preload("res://assets/story/ewen/barque_filet_ewen_s.png"),
		preload("res://assets/story/ewen/barque_filet_ewen_ne.png"),
		preload("res://assets/story/ewen/barque_filet_ewen_n.png"),
	],
}

## Dessins (tools/pixel-art/make_boats.py), à la taille du jeu : cinq vues
## par état, et la ligne de flottaison au point d'ancrage.
const LOOKS: Dictionary = {
	"barque": {
		"offset": Vector2(0.0, -45.0), "zone": Rect2(-66.0, -95.0, 132.0, 122.0),
		"vide": [
			preload("res://assets/civilizations/bretons/boats/barque/barque_vide_e.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_vide_se.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_vide_s.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_vide_ne.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_vide_n.png"),
		],
		"peche": [
			preload("res://assets/civilizations/bretons/boats/barque/barque_peche_e.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_peche_se.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_peche_s.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_peche_ne.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_peche_n.png"),
		],
		"filet": [
			preload("res://assets/civilizations/bretons/boats/barque/barque_filet_e.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_filet_se.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_filet_s.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_filet_ne.png"),
			preload("res://assets/civilizations/bretons/boats/barque/barque_filet_n.png"),
		],
	},
	"transport": {
		"offset": Vector2(0.0, -80.0), "zone": Rect2(-105.0, -190.0, 210.0, 240.0),
		"vide": [
			preload("res://assets/civilizations/bretons/boats/transport/transport_vide_e.png"),
			preload("res://assets/civilizations/bretons/boats/transport/transport_vide_se.png"),
			preload("res://assets/civilizations/bretons/boats/transport/transport_vide_s.png"),
			preload("res://assets/civilizations/bretons/boats/transport/transport_vide_ne.png"),
			preload("res://assets/civilizations/bretons/boats/transport/transport_vide_n.png"),
		],
		"monte": [
			preload("res://assets/civilizations/bretons/boats/transport/transport_monte_e.png"),
			preload("res://assets/civilizations/bretons/boats/transport/transport_monte_se.png"),
			preload("res://assets/civilizations/bretons/boats/transport/transport_monte_s.png"),
			preload("res://assets/civilizations/bretons/boats/transport/transport_monte_ne.png"),
			preload("res://assets/civilizations/bretons/boats/transport/transport_monte_n.png"),
		],
	},
	"guerre": {
		"offset": Vector2(0.0, -90.0), "zone": Rect2(-115.0, -205.0, 230.0, 255.0),
		"vide": [
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_vide_e.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_vide_se.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_vide_s.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_vide_ne.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_vide_n.png"),
		],
		"monte": [
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_monte_e.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_monte_se.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_monte_s.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_monte_ne.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_monte_n.png"),
		],
		"archers": [
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_archers_e.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_archers_se.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_archers_s.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_archers_ne.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_archers_n.png"),
		],
		"melange": [
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_melange_e.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_melange_se.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_melange_s.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_melange_ne.png"),
			preload("res://assets/civilizations/bretons/boats/guerre/guerre_melange_n.png"),
		],
	},
}

const PORTRAITS: Dictionary = {
	"barque": preload("res://assets/civilizations/bretons/boats/barque/portrait_barque.png"),
	"transport": preload("res://assets/civilizations/bretons/boats/transport/portrait_transport.png"),
	"guerre": preload("res://assets/civilizations/bretons/boats/guerre/portrait_guerre.png"),
}

## La couleur du losange d'un bateau sans dessin.
const PLACEHOLDER: Color = Color(0.72, 0.5, 0.34)

var passengers: Array[Human] = []
## Le barreur : il évite les autres bateaux.
var helm := Helm.new(self)
## Le port où il rentre (le sien, ou le plus proche s'il est tombé).
var home: Port = null
## Débarque ses occupants dès qu'il touche ce rivage : le point visé à terre.
var landing_goal: Vector2 = Vector2.INF
## Il rejoint le bord pour laisser monter quelqu'un.
var fetching: bool = false
## Ce qui a coulé le bateau l'a jeté sur la plage (#229) : pas de noyé.
var beached: bool = false
## L'eau s'est retirée sous lui (#229) : posé sur le sable, il ne bouge plus.
var aground: bool = false
## Jeté à terre par un tsunami (#229) : le point d'eau où il retournera quand
## son équipage l'aura poussé ; INF s'il flotte.
var refloat_goal: Vector2 = Vector2.INF
## Où la vague l'a laissé, et la part du chemin déjà refaite vers l'eau (0 à 1).
var _beach: Vector2 = Vector2.INF
var _pushed: float = 0.0
## À quai d'un chantier naval, on le répare (#226) ; Marine le règle.
var repairing: bool = false

var _goal_for: Vector2 = Vector2.INF
var _goal: Vector2 = Vector2.INF
## Arrivé au point d'eau le plus proche, mais pas à portée.
var _stuck: bool = false
var _bob: float = 0.0
var _wake: Array[Array] = []
var _wake_in: float = 0.0
var _hull: PackedVector2Array = PackedVector2Array()

func _init(id: String = "barque") -> void:
	class_id = id
	has_life = false
	falls_over = false

## Une fiche de bateau : la barque pêche, le navire de guerre tire.
static func make(id: String) -> Boat:
	match id:
		"barque":
			return FishingBoat.new()
		"guerre":
			return WarShip.new()
		"barque_pillards":
			return RaidBoat.new()
	return Boat.new(id)

static func is_boat_class(id: String) -> bool:
	return str(UnitStats.class_sheet(id).get("famille", "")) == "bateau"

func sheet_value(key: String, default: float) -> float:
	return float(UnitStats.class_sheet(class_id).get(key, default))

func _ready() -> void:
	super._ready()
	collision_layer = 0
	collision_mask = 0
	_bob = randf() * BOB_TIME

func is_female() -> bool:
	return bool(UnitStats.class_sheet(class_id).get("feminin", false))

## « la barque de pêche », « le navire de transport ».
func the_name(capital: bool = false) -> String:
	var text: String = ("la " if is_female() else "le ") + get_class_label().to_lower()
	return text.left(1).to_upper() + text.substr(1) if capital else text

# -------------------------------------------------------------------------------
# À bord
# -------------------------------------------------------------------------------
func capacity() -> int:
	return int(sheet_value("a_bord", 1.0))

func has_room() -> bool:
	return passengers.size() < capacity()

func room_left() -> int:
	return maxi(0, capacity() - passengers.size())

## Cette classe est-elle admise à bord ?
func admits(id: String) -> bool:
	var crew: Variant = UnitStats.class_sheet(class_id).get("equipage", null)
	return not crew is Array or (crew as Array).has(id)

func can_board(h: Human) -> bool:
	return h != null and not h.is_dead() and not is_dead() and has_room() and admits(h.class_id)

func has_crew() -> bool:
	return not passengers.is_empty()

func admit(h: Human) -> bool:
	if not can_board(h) or passengers.has(h):
		return false
	passengers.append(h)
	boarded.emit(self, h)
	return true

func forget(h: Human) -> void:
	passengers.erase(h)

## Le port du village au quai duquel il est, ou null.
func _quay_port() -> Port:
	return Marine.port_beside(position) if not is_stranded() else null

## Le point de la terre ferme le plus proche de lui ; à quai, le pied du port.
func shore_point(toward: Vector2 = Vector2.INF) -> Vector2:
	var port: Port = _quay_port()
	if port != null:
		return port.gate()
	var land: PathGrid = PathGrid.current
	if land == null:
		return position
	var c: Vector2i = land.nearest_free(PathGrid.cell_of(position), 96,
		PathGrid.cell_space(toward) if toward != Vector2.INF else Vector2.INF)
	return PathGrid.cell_center(c) if c.x >= 0 else position

## Sa distance à la rive, en mètres au sol ; nulle à quai, si grand que soit
## le port.
func shore_metres() -> float:
	if _quay_port() != null:
		return 0.0
	return Echelle.ground_distance(position, shore_point())

func is_ashore() -> bool:
	return is_stranded() or _quay_port() != null or shore_metres() <= BOARD_METRES

## Quelqu'un peut-il monter à bord d'ici ? Il est au bord de l'eau, face au
## bateau (ou au pied du port), et le bateau est à la rive.
func takes_from(at: Vector2) -> bool:
	if _moving or not is_ashore():
		return false
	return Echelle.ground_distance(at, shore_point(at)) <= 4.5 or Echelle.ground_distance(at, position) <= BOARD_METRES

## Il vient à la rive chercher quelqu'un.
func is_coming() -> bool:
	return fetching and _moving

## Va chercher quelqu'un sur la rive, à ce point d'eau.
func fetch(at: Vector2) -> void:
	move_to(at)
	fetching = true

## Ce que font ses occupants, pour l'expérience et la fatigue.
func crew_activity() -> String:
	return Life.FIGHT if _state == State.ATTACKING or _state == State.SIEGING else Life.REST

## Pourquoi quelqu'un ne peut pas monter.
func refusal_text() -> String:
	return "Personne dans la sélection ne peut monter à bord"

## Ce qu'il faut faire d'un bateau vide, en une phrase.
func empty_hint() -> String:
	if is_stranded():
		return "Échoué : envoyez des habitants à bord, ils le pousseront à l'eau."
	return "Personne à bord : sélectionnez des habitants, puis visez le bateau."

## Une place sur la rive pour chacun de ceux qui descendent.
func landing_place(i: int) -> Vector2:
	var foot: Vector2 = shore_point(landing_goal)
	var land: PathGrid = PathGrid.current
	if land == null or i == 0:
		return foot
	var at: Vector2 = foot + Vector2(((i + 1) / 2) * 30.0 * (1.0 if i % 2 == 1 else -1.0), 0.0)
	var c: Vector2i = land.nearest_free(PathGrid.cell_of(at), 8, PathGrid.cell_space(foot))
	return PathGrid.cell_center(c) if c.x >= 0 else foot

## Tout le monde descend ici, si la rive est là. Renvoie ceux qui descendent.
func disembark() -> Array[Human]:
	var out: Array[Human] = []
	if is_dead() or passengers.is_empty() or not is_ashore():
		return out
	var goal: Vector2 = landing_goal
	for h: Human in passengers.duplicate():
		if is_instance_valid(h) and not h.is_dead():
			h.leave_boat(landing_place(out.size()))
			out.append(h)
	passengers.clear()
	landing_goal = Vector2.INF
	stop()
	if goal != Vector2.INF:
		for i in out.size():
			out[i].order_move(goal + Vector2((i % 4 - 1.5) * 26.0, (i / 4) * 18.0))
	landed.emit(self, out)
	return out

func _prune() -> void:
	for h: Variant in passengers:
		if not is_instance_valid(h) or (h as Human).is_dead() or (h as Human).get_boat() != self:
			passengers.assign(passengers.filter(func(o: Variant) -> bool:
				return is_instance_valid(o) and not (o as Human).is_dead() and (o as Human).get_boat() == self))
			return

# -------------------------------------------------------------------------------
# Déplacement
# -------------------------------------------------------------------------------
func _grid() -> PathGrid:
	return PathGrid.sea

## Le point d'eau où il ira pour ce but : le but lui-même, ou le plus proche
## du même plan d'eau.
func water_goal(dest: Vector2) -> Vector2:
	if _goal_for == Vector2.INF or _goal_for.distance_to(dest) > REPLAN_PX:
		_goal_for = dest
		_goal = Marine.water_point(dest, position)
	return _goal

## Il ne prend la mer qu'avec quelqu'un à bord, et pas échoué.
func can_sail() -> bool:
	return has_crew() and not aground and not is_dead()

func move_to(world_pos: Vector2) -> void:
	if is_dead():
		return
	_attack_target = null
	_siege_target = null
	_has_task_saved = false
	_state = State.FREE
	landing_goal = Vector2.INF
	fetching = false
	_target = Marine.water_point(world_pos, position)
	helm.reset()
	_moving = true
	_move_ordered = false
	_forget_path()

func stop() -> void:
	landing_goal = Vector2.INF
	fetching = false
	super.stop()

func _forget_path() -> void:
	_goal_for = Vector2.INF
	_stuck = false
	super._forget_path()

func _move_towards(dest: Vector2, delta: float, reach: Vector2, _aim_offset: Vector2 = Vector2.ZERO) -> bool:
	if reach != Vector2.ZERO and _diamond_norm(dest - position, reach) <= 1.0:
		velocity = Vector2.ZERO
		return true
	if not can_sail():
		velocity = Vector2.ZERO
		return false
	var goal: Vector2 = water_goal(dest)
	var mps: float = move_speed * speed_factor * Conditions.move
	var to: Vector2 = goal - position
	var left: float = Helm.ground(to).length()
	if reach == Vector2.ZERO and left < PLACE_METRES and left > 0.5:
		if helm.gives_up() and landing_goal == Vector2.INF and not fetching:
			velocity = Vector2.ZERO
			return true
		if helm.is_taken(goal):
			# la place visée est prise : il se range à côté, ou reste là
			var place: Vector2 = helm.free_place(goal)
			if place == Vector2.INF:
				velocity = Vector2.ZERO
				return true
			_target = place
			_forget_path()
			return false
	if reach != Vector2.ZERO and helm.blocked > Helm.ASK_AFTER and may_stop_short() \
			and _diamond_norm(dest - position, reach) <= 2.0:
		velocity = Vector2.ZERO
		return true
	if to.length() <= maxf(1.0, mps * Echelle.pixels_per_ground_metre(to) * delta):
		if helm.fits(goal):
			position = goal
		velocity = Vector2.ZERO
		_stuck = reach != Vector2.ZERO
		return reach == Vector2.ZERO
	var aim: Vector2 = _steer(goal)
	helm.advance(aim, goal, mps, delta)
	return false

# -------------------------------------------------------------------------------
# Jeté à terre par un tsunami (#229)
# -------------------------------------------------------------------------------
func is_stranded() -> bool:
	return refloat_goal != Vector2.INF

## Où la vague l'a laissé.
func beach_point() -> Vector2:
	return _beach

## La vague le porte jusqu'à ce point de la terre ; il repartira de `sea`.
func strand(beach: Vector2, sea: Vector2) -> void:
	stop()
	refloat_goal = sea
	aground = true
	_beach = beach
	_pushed = 0.0
	velocity = Vector2.ZERO

## Son équipage le pousse : plus ils sont nombreux, plus il va vite. Vrai
## quand il flotte de nouveau.
func push_to_sea(seconds: float) -> bool:
	if not is_stranded() or not has_crew():
		return false
	_pushed = minf(1.0, _pushed + seconds * passengers.size() / maxf(1.0, sheet_value("remise_a_l_eau", 30.0)))
	if _pushed < 1.0:
		return false
	position = refloat_goal
	refloat_goal = Vector2.INF
	aground = false
	_pushed = 0.0
	return true

## Il glisse vers sa place : porté par la vague, puis poussé vers l'eau.
func _slide(delta: float) -> void:
	var at: Vector2 = _beach.lerp(refloat_goal, _pushed)
	position = position.move_toward(at, STRAND_SPEED * delta)

## Deux bateaux à l'arrêt ne restent pas l'un sur l'autre (Helm).
func _separate(delta: float) -> void:
	if is_settled() and not aground and not is_dead():
		helm.settle(delta)

## Autour d'un but encombré, s'arrête-t-il un peu avant ? Non : un tireur
## attend d'être à portée.
func may_stop_short() -> bool:
	return false

## Écarté de sa route, il cherche de nouveau le plus court.
func replan() -> void:
	if _path.size() > 1:
		_path_goal = Vector2.INF

## Sa demi-longueur, en mètres : l'anneau de sélection l'épouse.
func half_length() -> float:
	return sheet_value("coque", 2.0) * 0.5

## Tient-il de la place sur l'eau ? Pas s'il coule ou gît sur le sable.
func takes_room() -> bool:
	return not is_dead() and not is_stranded()

## A-t-il un endroit où aller, même s'il attend qu'on lui laisse la place ?
func is_under_way() -> bool:
	return _moving and can_sail()

## La mer ne le sépare de rien : c'est son chemin.
func is_cut_off(_from: Vector2) -> bool:
	return false

func crowds_with(other: Unit) -> bool:
	return other is Boat

func _update_state(delta: float) -> void:
	if is_stranded():
		_slide(delta)
	_prune()
	for h: Human in passengers:
		h.position = position
	super._update_state(delta)
	if _state != State.FREE or _moving:
		return
	fetching = false
	if landing_goal != Vector2.INF:
		if is_ashore():
			disembark()
		else:
			landing_goal = Vector2.INF

# -------------------------------------------------------------------------------
# Coups
# -------------------------------------------------------------------------------
## Depuis la terre, on ne le frappe que tout près de la plage.
func can_be_reached_by(attacker: Unit) -> bool:
	return attacker is Boat or attacker.get_reach().x > TILE_DIAMOND.x or is_ashore()

func body_reach() -> Vector2:
	return TILE_DIAMOND * Echelle.tiles(BOARD_METRES if is_ashore() else sheet_value("coque", 2.0))

func can_siege(b: Variant) -> bool:
	return can_attack() and super.can_siege(b)

## Un coup ne le fait pas fuir ; armé, il riposte.
func _react_to_attack(attacker: Unit) -> void:
	if can_attack() and _state == State.FREE and not is_move_ordered():
		attack(attacker, false)

## Trop lourd : ni secousse, ni vol. La tornade lui prend des points de vie.
func stun(_seconds: float) -> bool:
	return false

func fling(_to: Vector2, _seconds: float) -> bool:
	return false

func _on_died(source: Node) -> void:
	var near: bool = beached or shore_metres() <= SWIM_METRES
	var saved: Array[Human] = []
	var drowned: Array[Human] = []
	for h: Human in passengers.duplicate():
		if not is_instance_valid(h) or h.is_dead():
			continue
		if near:
			h.leave_boat(landing_place(saved.size()))
			h.stun(1.5)
			saved.append(h)
		else:
			drowned.append(h)
	passengers.clear()
	for h: Human in drowned:
		h.drown()
	super._on_died(source)
	if crowd != null:
		crowd.remove(self)
	sunk.emit(self, saved, drowned)

# -------------------------------------------------------------------------------
# Dessin
# -------------------------------------------------------------------------------
## Le dessin de ce moment, par vue (e, se, s, ne, n) ; vide : un losange.
func _views() -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	if LOOKS.has(class_id):
		var state: String = _look_state()
		var led: bool = class_id == "barque" and HERO_LOOKS.has(state) and passengers.any(func(h: Human) -> bool: return h is Hero)
		out.assign(HERO_LOOKS[state] if led else LOOKS[class_id][state])
	return out

func _look_state() -> String:
	return "monte" if has_crew() else "vide"

func _build_visuals() -> void:
	var half: Vector2 = TILE_DIAMOND * Echelle.tiles(sheet_value("coque", 2.0))
	_hull = PackedVector2Array([Vector2(-half.x, 0.0), Vector2(0.0, -half.y), Vector2(half.x, 0.0), Vector2(0.0, half.y)])
	super._build_visuals()
	hit_rect = Rect2(-half.x * 0.8, -half.y * 2.0, half.x * 1.6, half.y * 3.0)
	if LOOKS.has(class_id):
		hit_rect = LOOKS[class_id]["zone"]
		_sprite.offset = LOOKS[class_id]["offset"]
		_sprite.scale = Vector2.ONE
	_hp_bar.position = Vector2(0.0, bar_height())
	# la demi-coque vue de dessus : un losange de tuile est mesuré en diagonale
	var length: float = half.x / sqrt(2.0)
	_ring.radii = Vector2(length, length * RING_BEAM) + Vector2(RING_MARGIN, RING_MARGIN)
	_ring.band = SelectionRing.THICK
	if _placeholder != null:
		_placeholder.visible = false

func bar_height() -> float:
	return hit_rect.position.y - 10.0

func _update_sprite(delta: float) -> void:
	_bob = fmod(_bob + delta, BOB_TIME)
	_update_wake(delta)
	queue_redraw()
	var views: Array[Texture2D] = _views()
	_sprite.visible = views.size() == 5
	if not _sprite.visible:
		return
	var pick: Array = UnitAnimations.MIRROR_5[_sector]
	_sprite.modulate = Color.WHITE.lerp(FLASH_COLOR, _flash / FLASH_TIME)
	_sprite.position = Vector2(0.0, 0.0 if aground else bob_height())
	_ring.heading = _sector * PI / 4.0
	_sprite.rotation = 0.05 if aground else sin(_bob / BOB_TIME * TAU) * 0.012
	_show(views[pick[0]], 1, 0, pick[1])

## Le balancement sur les vagues, en pixels.
func bob_height() -> float:
	return sin(_bob / BOB_TIME * TAU) * BOB_PIXELS

## La direction de la proue, à l'écran.
func heading() -> Vector2:
	return Vector2.RIGHT.rotated(_sector * PI / 4.0) * Vector2(1.0, 0.5)

func _update_wake(delta: float) -> void:
	for w: Array in _wake:
		w[1] = float(w[1]) - delta
	while not _wake.is_empty() and float(_wake[0][1]) <= 0.0:
		_wake.pop_front()
	_wake_in -= delta
	if velocity.length_squared() > 1.0 and _wake_in <= 0.0:
		_wake_in = WAKE_EVERY
		_wake.append([position, WAKE_LIFE, heading().orthogonal().normalized()])

## Sous la coque : le sillage derrière, l'eau qui s'écarte à la proue, ou
## quelques ronds autour d'un bateau arrêté ; sans dessin, un losange.
func _draw() -> void:
	var half: Vector2 = Vector2(_hull[2].x, _hull[3].y) if _hull.size() == 4 else Vector2(60.0, 30.0)
	if is_dead():
		_draw_sinking(half)
		return
	for i in _wake.size():
		var w: Array = _wake[i]
		var age: float = 1.0 - float(w[1]) / WAKE_LIFE
		var at: Vector2 = (w[0] as Vector2) - position
		var side: Vector2 = (w[2] as Vector2) * Vector2(1.0, 0.6) * (half.x * 0.28 + 26.0 * age)
		Foam.puff(self, at + side, age)
		Foam.puff(self, at - side, age)
	if not aground and velocity.length_squared() <= 1.0:
		for k in 2:
			var f: float = fmod(_bob / BOB_TIME + 0.5 * k, 1.0)
			Foam.ring(self, Vector2.ZERO, half.x * (0.62 + 0.4 * f), f, true)
	if _views().is_empty() and _hull.size() == 4:
		var pts := PackedVector2Array()
		for p: Vector2 in _hull:
			pts.append(p + Vector2(0.0, bob_height()))
		draw_colored_polygon(pts, PLACEHOLDER)
		draw_line(Vector2.ZERO, heading() * half.x, Color.WHITE, 3.0)

func _draw_sinking(half: Vector2) -> void:
	var k: float = clampf(_death_time / SINK_TIME, 0.0, 1.0)
	for i in 3:
		var f: float = fmod(k * 2.0 + i / 3.0, 1.0)
		Foam.ring(self, Vector2.ZERO, half.x * (0.3 + 0.9 * f), f)

## Il s'enfonce : le dessin descend et l'eau le recouvre peu à peu.
func _update_death(delta: float) -> void:
	_death_time += delta
	velocity = Vector2.ZERO
	queue_redraw()
	var k: float = clampf(_death_time / SINK_TIME, 0.0, 1.0)
	_sprite.position = Vector2(0.0, SINK_DEPTH * k)
	_sprite.rotation = 0.22 * k * (-1.0 if _facing_left else 1.0)
	_sprite.modulate = Color(Color.WHITE.lerp(Color(0.55, 0.7, 0.9), k), 1.0 - k * k)
	if k >= 1.0:
		queue_free()

# -------------------------------------------------------------------------------
# Fiche et sauvegarde
# -------------------------------------------------------------------------------
## Ce qu'il fait en ce moment, en mots.
func state_text() -> String:
	if is_stranded():
		return "échoué, remis à l'eau à %d %%" % floori(_pushed * 100.0) if has_crew() else "échoué sur la plage"
	if aground:
		return "posé sur le sable"
	if repairing:
		return "en réparation"
	if _state == State.ATTACKING or _state == State.SIEGING:
		return "au combat"
	if landing_goal != Vector2.INF:
		return "va débarquer"
	if fetching:
		return "vient à la rive"
	if _moving:
		return "en route"
	return "à l'arrêt" if has_crew() else "sans équipage"

func to_dict() -> Dictionary:
	var d: Dictionary = {"classe": class_id, "p": SaveGame.v2(position), "pv": health.hp, "cap": _sector,
		"port": SaveGame.vi(home.tiles[0]) if is_instance_valid(home) and not home.tiles.is_empty() else []}
	if is_stranded():
		d["echoue"] = {"plage": SaveGame.v2(_beach), "eau": SaveGame.v2(refloat_goal), "pousse": _pushed}
	return d

func load_dict(d: Dictionary) -> void:
	health.hp = clampf(float(d.get("pv", health.max_hp)), 1.0, health.max_hp)
	_sector = posmod(int(d.get("cap", _sector)), 8)
	if d.get("echoue") is Dictionary:
		strand(SaveGame.to_v2(d["echoue"].get("plage")), SaveGame.to_v2(d["echoue"].get("eau")))
		_pushed = clampf(float(d["echoue"].get("pousse", 0.0)), 0.0, 1.0)
