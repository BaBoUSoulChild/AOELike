extends Unit

class_name Human

## Famille des humains (#37) : récolte et dépôt à la Maison commune. Décision du
## PO : tous les humains savent tout faire ; villageois, artisan, soldat et
## chevalier ne diffèrent que par leurs valeurs de départ (#62) et leurs
## dessins.

signal collected(resource_type: int, amount: int)
signal collecting_started
## Chaque coup de hache ou de pioche (#51) : copeaux de bois, éclats de roche.
signal struck(human: Human, resource: ResourceNode)
## Réparation (#45) : un coup de marteau sur le bâtiment, qui vaut hp points
## de vie. Le jeu fait payer le bois et remonte les PV (ou l'arrête).
signal repair_tick(human: Human, building: Node2D, hp: float)
## Construction (#53) : un coup de marteau sur le chantier, qui vaut work
## de travail. Le jeu l'ajoute au chantier.
signal build_tick(human: Human, site: Node2D, work: float)

@export var collect_interval: float = 1.5
@export var collect_per_tick: int = 10
@export var carry_capacity: int = 30

## Dépôt : dès que son pied touche l'emprise de la Maison commune.
const DEPOT_REACH: Vector2 = TownCenter.FOOTPRINT_HALF + BODY_HALF
## Réparation (#45) : 0,5 PV par seconde et par point de force de
## construction (#62), un coup par seconde. Villageois : 0,5 PV/s.
const REPAIR_PER_POINT: float = 0.5
const REPAIR_TICK: float = 1.0
## Construction (#53) : 1 de travail par seconde et par point de force de
## construction (#62), un coup par seconde. Villageois : 1 par seconde.
const BUILD_PER_POINT: float = 1.0
const BUILD_TICK: float = 1.0

## Coup de hache : la hache porte à cette distance ; au-delà, il fait un pas
## vers le tronc, de CHOP_STEP pixels au plus.
const CHOP_REACH: float = 32.0
const CHOP_STEP: float = 20.0

## Ressource suivante (#102) : rayon de recherche autour de la ressource
## épuisée, en tuiles (12 m dans resources/distances.cfg, #129).
static var NEXT_RESOURCE_TILES: float = Distances.tiles("village", "voisinage", 12.0)

## Image fixe montrée quand il rapporte une charge, par type de ressource
## (ResourceNode.Type), ou ResourceNode.CARRY_BERRIES. Sans image pour ce type, il garde son animation.
var carry_textures: Dictionary = {}

var _target_resource: ResourceNode = null
## Il pêche (#224) : son banc épuisé, il en cherche un autre, pas de la viande.
var _fishes: bool = false
var _gather_type: int = 0
var _last_resource_pos: Vector2 = Vector2.ZERO
var _depot_pos: Vector2 = Vector2.ZERO
## Jusqu'où il s'approche du dépôt (son emprise et un demi-corps).
var _depot_reach: Vector2 = DEPOT_REACH
## Vrai : il choisit lui-même le dépôt le plus proche qui accepte sa charge
## (#135) ; faux : celui que le joueur a visé.
var _auto_depot: bool = true
var _carry_amount: int = 0
var _carry_type: int = 0
## Le dessin de sa charge : le type, ou ResourceNode.CARRY_BERRIES (#103).
var _carry_look: Variant = 0
## Après un dépôt : vrai = reprendre la récolte, faux = attendre (dépôt
## demandé par un clic droit sur la Maison commune).
var _resume_after_depot: bool = true
var _collect_timer: float = 0.0
## Récolte interrompue par une riposte ou une fuite (#39).
var _saved_resource: ResourceNode = null
var _saved_resume_after_depot: bool = true
## Le bâtiment qu'il répare (#45), et son rythme.
var _repair_target: Node2D = null
var _repair_timer: float = 0.0
var _saved_repair: Node2D = null
## Le chantier qu'il bâtit (#53), et son rythme.
var _build_target: Node2D = null
var _build_timer: float = 0.0
var _saved_build: Node2D = null
## Travail de construction fourni depuis sa naissance : il compte pour son
## expérience (#64), même si le chantier est annulé.
var build_work: float = 0.0

## Prénom breton (#83), tiré à la naissance : garçon ou fille, une chance
## sur deux (liste dans resources/recits.cfg, section [prenoms]).
var first_name: String = ""
var female: bool = false
## Humeur (#83) : résume ses ressentis.
var mood: Mood = Mood.new()
## Repos dans une maison (#65) : celle qu'il rejoint, épuisé, ou où il est.
var _rest_house: Node2D = null
var _resting_inside: bool = false
## Groupe des humains qui se reposent dans une maison (places comptées).
const HOUSE_REST_GROUP: StringName = &"repos_maison"
## Entraînement (#66) : secondes depuis la dernière période complète, et
## la séance en cours (training_clip).
var _train_timer: float = 0.0
var _train_time: float = 0.0
## Une période se termine : gain (en forme) ou blessure (en souffrance).
signal trained(unit: Human, hurt: bool)
## Retraité (#89), il a quitté la carte par le bord : le jeu le retire.
signal left_map(unit: Human)
## Un atelier (#85, #86) : arrivé à la porte, il l'a trouvé plein.
signal workshop_full(unit: Human, workshop: Workshop)
## Un bateau (#223) : arrivé sur la rive, il n'y a plus de place à bord.
signal boat_full(unit: Human, boat: Boat)
## Sur un îlot, chargé, sans dépôt de ce côté de la mer (#228).
signal no_depot(unit: Human)
## La forge (#86) : il y a pris une arme ou une armure en métal céleste.
signal equipped(unit: Human, weapon: bool, armor: bool)

func _ready() -> void:
	if first_name == "":
		female = randf() < 0.5
		first_name = pick_name(female, _names_in_use())
	super._ready()

func _process(delta: float) -> void:
	if retired:
		_update_retired(delta)
		return
	super._process(delta)
	_update_fishing_line()
	mood.wounded = 0.0 if health.dead else 1.0 - health.ratio()
	_update_mood_conditions(delta)
	mood.update(delta)

## Un prénom de la liste, de préférence pas encore porté au village.
static func pick_name(girl: bool, used: Array) -> String:
	var names: Array[String] = Recits.all("prenoms", "filles" if girl else "garcons")
	if names.is_empty():
		return "Villageoise" if girl else "Villageois"
	var free: Array[String] = []
	for n: String in names:
		if not used.has(n):
			free.append(n)
	return str((free if not free.is_empty() else names).pick_random())

func _names_in_use() -> Array:
	var used: Array = []
	if is_inside_tree():
		for node: Node in get_tree().get_nodes_in_group(UNIT_GROUP):
			if node is Human and node != self:
				used.append((node as Human).first_name)
	return used

func get_display_name() -> String:
	return first_name if first_name != "" else super.get_display_name()

func get_class_label() -> String:
	if female and stats != null and stats.display_name_f != "":
		return stats.display_name_f
	return super.get_class_label()

## Sait-il faire cette tâche (classes.cfg, clé `interdits`) ?
func can_do(task: String) -> bool:
	return UnitStats.can_do(class_id, task)

func is_female() -> bool:
	return female

## Ce qu'il répond quand on clique sur lui : ses ressentis du moment, du
## plus fort au plus faible, ou une phrase de « bien ».
func how_i_feel(rng: RandomNumberGenerator = null) -> String:
	var parts: Array[String] = []
	var vars: Dictionary = name_vars()
	vars["camarade"] = mood.about("deuil")
	for feeling: String in mood.feelings():
		var part: String = str(Recits.value("bulles.etat", feeling, ""))
		if part != "":
			parts.append(part.format(vars))
	if parts.is_empty():
		if rng == null:
			rng = RandomNumberGenerator.new()
			rng.randomize()
		return Recits.pick("bulles.etat", "bien", rng).format(vars)
	var text: String = parts[0] if parts.size() == 1 \
		else ", ".join(PackedStringArray(parts.slice(0, parts.size() - 1))) + " et " + parts[-1]
	return text.left(1).to_upper() + text.substr(1) + "."

## Force de récolte : directement la quantité prise à chaque coup (#62).
func _apply_stats() -> void:
	super._apply_stats()
	collect_per_tick = maxi(1, roundi(stats.get_stat("recolte")))

# -------------------------------------------------------------------------------
# Le repos selon le lieu (#65)
# -------------------------------------------------------------------------------
## Efficacité du repos : ×2 dans une maison, ×1 près de la Maison commune (à
## moins de 3 tuiles de son centre), ×0,5 ailleurs ; ×1,5 la nuit.
func rest_factor() -> float:
	var place: float
	if _resting_inside:
		place = LifeRules.num("fatigue", "repos_maison", 2.0)
	elif _near_town_center():
		place = LifeRules.num("fatigue", "repos_pres_tc", 1.0)
	else:
		place = LifeRules.num("fatigue", "repos_ailleurs", 0.5)
	return place * super.rest_factor()

func _near_town_center() -> bool:
	var tc: Node2D = _town_center()
	if tc == null:
		return false
	var d: Vector2 = (position - tc.position) / TILE_DIAMOND
	return absf(d.x) + absf(d.y) <= LifeRules.num("fatigue", "pres_tc", 3.0)

func _town_center() -> Node2D:
	for node: Node in get_tree().get_nodes_in_group(Building.GROUP):
		if node is TownCenter and not (node as Building).is_ruined():
			return node as Node2D
	return null

## Épuisé : il rejoint la maison libre la plus proche (à moins de 5 tuiles)
## pour s'y reposer, sinon il s'assoit sur place.
func start_rest() -> void:
	super.start_rest()
	_rest_house = _free_house_near()
	if _rest_house != null:
		add_to_group(HOUSE_REST_GROUP)

## Maison terminée et debout, à moins de 5 tuiles, où il reste une place
## de repos (autant que ses places de population), ou null.
func _free_house_near() -> Node2D:
	var best: Node2D = null
	var limit: float = LifeRules.num("fatigue", "maison_distance", 5.0)
	for node: Node in get_tree().get_nodes_in_group(Building.GROUP):
		var house := node as House
		if house == null or not house.built or house.is_ruined():
			continue
		var d: Vector2 = (house.position - position) / TILE_DIAMOND
		if absf(d.x) + absf(d.y) > limit or resters_in(house) >= house.get_places():
			continue
		if best == null or position.distance_squared_to(house.position) < position.distance_squared_to(best.position):
			best = house
	return best

## Personnages qui se reposent dans cette maison ou qui s'y rendent.
func resters_in(house: Node2D) -> int:
	var n: int = 0
	for node: Node in get_tree().get_nodes_in_group(HOUSE_REST_GROUP):
		if node != self and (node as Human)._rest_house == house:
			n += 1
	return n

## Le bâtiment qui l'abrite : la maison où il se repose, le refuge de
## l'alarme, l'hôpital, sinon celui de sa fuite. Une grotte n'est pas un
## bâtiment et ne tombe pas en ruine.
func shelter_building() -> Building:
	if not _sheltered:
		return null
	if _resting_inside and is_instance_valid(_rest_house):
		return _rest_house as Building
	if _in_refuge != null and is_instance_valid(_in_refuge):
		return _in_refuge
	if _in_hospital != null and is_instance_valid(_in_hospital):
		return _in_hospital
	return super.shelter_building()

func is_resting_inside() -> bool:
	return _resting_inside

func get_rest_house() -> Node2D:
	return _rest_house

## Une digue le sépare de la maison où il allait dormir : il se repose là.
func _blocked_by_wall(wall: Building) -> void:
	if _state == State.RESTING:
		_wall_spot = Vector2.INF
		_rest_house = null
		remove_from_group(HOUSE_REST_GROUP)
		return
	super._blocked_by_wall(wall)

func _update_rest(delta: float) -> void:
	if _rest_house != null and not _resting_inside:
		if not is_instance_valid(_rest_house) or (_rest_house as Building).is_ruined():
			_rest_house = null
			remove_from_group(HOUSE_REST_GROUP)
		elif _move_towards(_rest_house.position, delta, reach_of(_rest_house)):
			# entré : invisible et hors d'atteinte, comme à l'abri
			_resting_inside = true
			_sheltered = true
			visible = false
			velocity = Vector2.ZERO
			remove_from_group(UNIT_GROUP)
			return
		else:
			return
	super._update_rest(delta)

## Il sort de la maison ou de la grotte (tout ordre, ou repos terminé). La
## grotte l'oublie et il ressort devant l'entrée (#133).
func _leave_shelter() -> void:
	_stop_ruin_view()
	if _in_refuge != null:
		var refuge: Building = _in_refuge
		_in_refuge = null
		position = refuge_door(refuge)
		if refuge is Shelter:
			(refuge as Shelter).forget(self)
	if _in_hospital != null:
		var hospital: Hospital = _in_hospital
		_in_hospital = null
		position = hospital.exit_point(0)
		hospital.forget(self)
	if _in_workshop != null:
		var w: Workshop = _in_workshop
		_in_workshop = null
		_workshop_resting = false
		position = w.exit_point(0)
		w.forget(self)
	if _in_cave != null:
		var cave: Cave = _in_cave
		_in_cave = null
		position = cave.entrance()
		cave.forget(self)
	if _in_boat != null:
		var boat: Boat = _in_boat
		_in_boat = null
		position = boat.landing_place(0)
		boat.forget(self)
	if _rest_house != null:
		_rest_house = null
		remove_from_group(HOUSE_REST_GROUP)
	if _resting_inside:
		_resting_inside = false
		# il ressort au bord de la maison, pas au milieu
		_sheltered = true
	super._leave_shelter()

# -------------------------------------------------------------------------------
# Entraînement (#66)
# -------------------------------------------------------------------------------
## Ordre « S'entraîner » : il fait de la gym sur place (pas de
## côté, sauts en étoile, marche, genoux hauts). Il ne récolte ni ne bâtit pendant ce temps. Tout autre ordre, ou
## une attaque, l'arrête. Renvoie faux s'il ne peut pas (mort).
func start_training() -> bool:
	if is_dead() or not can_do("entrainement"):
		return false
	_leave_shelter()
	_attack_target = null
	_has_task_saved = false
	_target_resource = null
	_repair_target = null
	_build_target = null
	_moving = false
	velocity = Vector2.ZERO
	_train_timer = 0.0
	_train_time = 0.0
	_state = State.TRAINING
	return true

func is_training() -> bool:
	return _state == State.TRAINING

## Toutes les 30 secondes sans interruption : en forme, +1 % d'attaque et
## de défense ; en souffrance, aucun gain et un risque de se blesser.
func _update_training(delta: float) -> void:
	_train_time += delta
	_train_timer += delta
	var period: float = LifeRules.num("entrainement", "periode", 30.0)
	if _train_timer < period:
		return
	_train_timer -= period
	if life == null:
		return
	if life.is_suffering():
		var hurt: bool = randf() < LifeRules.num("entrainement", "risque", 0.3)
		if hurt:
			health.take_damage(health.max_hp * LifeRules.num("entrainement", "blessure", 0.05))
		trained.emit(self, true)
	else:
		life.train()
		trained.emit(self, false)

## Sa séance (#299) : les secondes de chaque exercice (UnitAnimations.TRAINING).
## Un tour dure une période, 30 secondes : un tour fini, un progrès.
const CIRCUIT: Array = [[0, 4.0], [1, 7.0], [0, 4.0], [2, 4.0], [3, 7.0], [2, 4.0]]

## L'exercice du moment. En souffrance, il s'en tient aux deux plus doux.
func training_clip() -> StringName:
	var total: float = 0.0
	for step: Array in CIRCUIT:
		total += step[1]
	var t: float = fmod(_train_time, total)
	var now: int = 0
	for step: Array in CIRCUIT:
		now = step[0]
		t -= step[1]
		if t < 0.0:
			break
	if life != null and life.is_suffering():
		now = 0 if now < 2 else 2
	return UnitAnimations.TRAINING[now]

## Sans dessins d'entraînement (le chevalier, en selle) : il saute sur place,
## plus lentement s'il souffre.
func training_bounce() -> float:
	if anims != null and anims.has_clip(training_clip()):
		return 0.0
	var pace: float = 4.0 if life != null and life.is_suffering() else 7.0
	return absf(sin(_train_time * pace)) * 7.0

## Ses métiers, pour l'expérience (#64) : récolter, bâtir, réparer et
## entretenir ; aller et venir compte comme de la marche.
func current_activity() -> String:
	# dans un atelier (#85, #86) : il cherche ou il forge, ou il souffle un
	# peu, épuisé
	if _in_workshop != null:
		return Life.REST if _workshop_resting else _in_workshop.activity()
	# à bord (#223) : le pêcheur pêche, l'équipage se bat, les autres soufflent
	if _in_boat != null:
		return _in_boat.crew_activity()
	match _state:
		State.COLLECTING:
			return Life.HARVEST
		State.BUILDING, State.REPAIRING:
			return Life.BUILD
		State.TRAINING:
			return Life.TRAIN
		State.GOING_TO_RES, State.GOING_TO_DEPOT, State.GOING_TO_BUILD, State.GOING_TO_REPAIR:
			return Life.WALK
	return super.current_activity()

## Dans un atelier, l'épuisement ne le fait pas sortir : il souffle sur
## place (_check_workshop).
func can_collapse_from_fatigue() -> bool:
	return _in_workshop == null and _in_boat == null and super.can_collapse_from_fatigue()

## Arrêté (libre, sans ordre en cours) ou en train de récolter.
func is_settled() -> bool:
	return super.is_settled() or _state == State.COLLECTING or _state == State.REPAIRING \
		or _state == State.BUILDING

func _update_state(delta: float) -> void:
	_check_cave_arrival()
	_check_hospital()
	_check_workshop()
	_check_equip()
	_check_refuge()
	_check_boat()
	match _state:
		State.GOING_TO_RES:
			if not _has_resource():
				_find_next_resource()
				return
			# chaque récolteur a sa place autour de la ressource
			var slot: Vector2 = _target_resource.position + _target_resource.claim_slot(self)
			if _move_towards(slot, delta, Vector2.ZERO):
				_collect_timer = 0.0
				_bite_in = Shoal.bite_time()
				# une charge d'un autre type est jetée quand il se met au travail
				if _carry_type != _gather_type:
					_carry_amount = 0
				_state = State.COLLECTING
				if _gathers_with_gesture():
					_face_work(_target_resource)
				emit_signal("collecting_started")
		State.COLLECTING:
			if not _has_resource():
				_find_next_resource()
				return
			# pendant l'orage (#224), le pêcheur rentre sa ligne et attend
			if _target_resource.fish and not Shoal.open:
				_collect_timer = 0.0
				return
			# la pluie et la canicule ralentissent la récolte (#58)
			_collect_timer += delta * Conditions.harvest
			if _collect_timer >= _gather_interval():
				_collect_timer = 0.0
				_bite_in = Shoal.bite_time()
				# jamais plus que ce qu'il peut porter
				var room: int = carry_capacity - _carry_amount
				struck.emit(self, _target_resource)
				var haul: int = harvest_per_tick()
				if _target_resource.fish:
					haul = maxi(1, roundi(haul * Shoal.CATCH_SHARE))
				_carry_amount += _target_resource.collect(mini(haul, room))
				_carry_type = _gather_type
				_carry_look = _target_resource.carry_look()
				if _gathers_with_gesture():
					_chop(_target_resource)
				if _line != null:
					_line.catch_fish()
				if _carry_amount >= carry_capacity:
					_head_to_depot()
				elif _target_resource.is_depleted():
					_find_next_resource()
		State.GOING_TO_DEPOT:
			# arrivée mesurée depuis le centre du bâtiment (jamais sur son emprise),
			# le décalage propre au personnage ne change que l'endroit visé
			if _move_towards(_depot_pos, delta, _depot_reach, _spread):
				if not _depot_open():
					# un autre dépôt debout (#135) : il y va
					if _choose_depot():
						return
					# Maison commune en ruine (#38) : il garde sa charge et attend
					_target_resource = null
					_state = State.FREE
					return
				if _carry_amount > 0:
					emit_signal("collected", _carry_type, _carry_amount)
					Marine.brought_to(_depot_pos, _carry_amount)
					_carry_amount = 0
				# Boucle de récolte : on retourne à la même ressource, ou à une
				# voisine du même type si elle est épuisée (#102).
				if not _resume_after_depot:
					_target_resource = null
					_state = State.FREE
				elif _has_resource():
					_state = State.GOING_TO_RES
				else:
					_find_next_resource()
		State.GOING_TO_REPAIR:
			if not _can_repair(_repair_target):
				_end_repair()
				return
			if _move_towards(_repair_target.position, delta, reach_of(_repair_target), _spread):
				# au passage, il dépose ce qu'il porte (la Maison commune est un dépôt)
				if _carry_amount > 0 and _repair_target is TownCenter:
					emit_signal("collected", _carry_type, _carry_amount)
					_carry_amount = 0
				_repair_timer = 0.0
				_state = State.REPAIRING
				_face_work(_repair_target)
		State.REPAIRING:
			if not _can_repair(_repair_target):
				_end_repair()
				return
			_repair_timer += delta
			if _repair_timer >= REPAIR_TICK:
				_repair_timer = 0.0
				_hammer(_repair_target)
				repair_tick.emit(self, _repair_target, repair_rate() * REPAIR_TICK)
		State.GOING_TO_BUILD:
			if not _can_build(_build_target):
				_end_build()
				return
			# un chantier posé sous ses pieds : il en sort d'abord
			if is_inside(_build_target):
				_move_towards(exit_point(_build_target), delta, Vector2.ZERO)
				return
			if _move_towards(_build_target.position, delta, reach_of(_build_target), _spread):
				_build_timer = 0.0
				_state = State.BUILDING
				_face_work(_build_target)
		State.BUILDING:
			if not _can_build(_build_target):
				_end_build()
				return
			_build_timer += delta
			if _build_timer >= BUILD_TICK:
				_build_timer = 0.0
				_hammer(_build_target)
				var work: float = build_rate() * BUILD_TICK
				build_work += work
				build_tick.emit(self, _build_target, work)
		State.TRAINING:
			_update_training(delta)
		_:
			super._update_state(delta)

## Le temps d'une prise à la ligne (#224), tiré au sort à chaque lancer.
var _bite_in: float = 0.0
var _line: FishingLine = null

func _gather_interval() -> float:
	return _bite_in if _is_fishing() else collect_interval

func _is_fishing() -> bool:
	return is_instance_valid(_target_resource) and _target_resource.fish

## Quantité prise à chaque coup : sa force de récolte, moins 10 % dans le
## froid de la nuit, loin des bâtiments (#57) ; plus avec la technique
## « Outils » (#85).
func harvest_per_tick() -> int:
	return maxi(1, roundi(float(collect_per_tick) * Conditions.force_factor_at(position) * work_efficiency()
		* Techniques.factor("recolte")))

## Force d'attaque : moins 10 % dans le froid, loin des bâtiments (#57).
func get_attack() -> float:
	return super.get_attack() * Conditions.force_factor_at(position) * (Forge.bonus("arme") if sky_weapon else 1.0)

## Défense : +30 % avec une armure en métal céleste (#86).
func get_defense() -> float:
	return super.get_defense() * (Forge.bonus("armure") if sky_armor else 1.0)

## Vrai s'il a froid : la nuit (ou l'hiver), loin de tout bâtiment (#57).
func feels_cold() -> bool:
	return Conditions.force_factor_at(position) < 1.0

## Points de vie rendus par seconde de réparation.
func repair_rate() -> float:
	var force: float = stats.get_stat("construction") if stats != null else 1.0
	return force * REPAIR_PER_POINT * work_efficiency()

## Arrivé au bâtiment : son pied touche l'emprise (agrandie d'un demi-corps).
func reach_of(building: Node2D) -> Vector2:
	if building.has_method("get_footprint_half"):
		return building.get_footprint_half() + BODY_HALF
	return DEPOT_REACH

## Travail de construction fourni par seconde (#53).
func build_rate() -> float:
	var force: float = stats.get_stat("construction") if stats != null else 1.0
	return force * BUILD_PER_POINT * work_efficiency()

## Ordre de construction (#53) : il va au chantier et le bâtit. Renvoie faux
## s'il n'y a rien à bâtir (terminé, détruit).
func go_build(site: Node2D) -> bool:
	if is_dead() or not _can_build(site):
		return false
	_leave_shelter()
	_attack_target = null
	_has_task_saved = false
	_target_resource = null
	_repair_target = null
	_build_target = site
	_moving = false
	_state = State.GOING_TO_BUILD
	return true

## Il arrête de bâtir (chantier fini ou annulé) et attend.
func stop_build() -> void:
	if _state == State.GOING_TO_BUILD or _state == State.BUILDING:
		_end_build()

func _end_build() -> void:
	_build_target = null
	_state = State.FREE
	_moving = false
	velocity = Vector2.ZERO

func is_building() -> bool:
	return _state == State.BUILDING

func get_build_target() -> Node2D:
	return _build_target

func _can_build(site: Node2D) -> bool:
	if not can_do("construire"):
		return false
	if not (is_instance_valid(site) and site.has_method("needs_work") and site.needs_work()):
		return false
	# reprendre des fondations (#55) : c'est le métier de l'artisan
	return not site.built or can_rework()

## Peut-il reprendre des fondations (#55) ? L'artisan seulement.
func can_rework() -> bool:
	return class_id == "artisan"

## Entretien remonté par seconde (#55) : 0,1 % par point de force de construction.
func maintain_rate() -> float:
	var force: float = stats.get_stat("construction") if stats != null else 1.0
	return force * Upkeep.PER_POINT * work_efficiency()

## La règle (#108) : la vitesse de réparation de sa classe, sans l'écart
## propre à chacun (±10 %). C'est elle que le narrateur annonce.
func class_repair_rate() -> float:
	var sheet: Dictionary = UnitStats.class_sheet(class_id) if class_id != "" else {}
	return float(sheet.get("construction", 1.0)) * REPAIR_PER_POINT

## Ordre de réparation (#45) : clic droit sur un bâtiment abîmé. Renvoie
## faux s'il n'y a rien à réparer (intact, ou en ruine).
func go_repair(building: Node2D) -> bool:
	if is_dead() or not _can_repair(building):
		return false
	_leave_shelter()
	_attack_target = null
	_has_task_saved = false
	_target_resource = null
	_build_target = null
	_repair_target = building
	_moving = false
	_state = State.GOING_TO_REPAIR
	return true

## Il arrête de réparer (fini, en ruine, ou plus de bois) et attend.
func stop_repair() -> void:
	if _state == State.GOING_TO_REPAIR or _state == State.REPAIRING:
		_end_repair()

func _end_repair() -> void:
	_repair_target = null
	_state = State.FREE
	_moving = false
	velocity = Vector2.ZERO

func is_repairing() -> bool:
	return _state == State.REPAIRING

func get_repair_target() -> Node2D:
	return _repair_target

func _can_repair(building: Node2D) -> bool:
	return can_do("construire") and is_instance_valid(building) and building.has_method("can_be_repaired") \
		and building.can_be_repaired()

## Un coup de marteau : le même geste que le coup de hache, tourné vers le
## bâtiment.
func _hammer(building: Node2D) -> void:
	var to: Vector2 = building.position - position
	_face(to)
	_start_swing(to)

## Il part déposer sa charge, au dépôt le plus proche qui l'accepte (#135).
func _head_to_depot() -> void:
	_choose_depot()
	if is_cut_off(_depot_pos):
		stop()  # il garde sa charge
		no_depot.emit(self)
		return
	_state = State.GOING_TO_DEPOT

## Choisit le dépôt le plus proche qui accepte sa charge (Maison commune ou
## camp). Vrai s'il en a changé. Rien ne change si le joueur a visé un dépôt.
func _choose_depot() -> bool:
	if not _auto_depot or not is_inside_tree():
		return false
	var depot: Building = Building.nearest_depot(get_tree(), position, _carry_type)
	if depot == null or depot.position == _depot_pos:
		return false
	_depot_pos = depot.position
	_depot_reach = reach_of(depot)
	return true

## Le dépôt visé, ou null (tests).
func get_depot_position() -> Vector2:
	return _depot_pos

## Ce que fait ce personnage, pour l'icône au-dessus de sa tête (#151). Elle
## montre ce qu'il vise plutôt que son outil (choix du PO du 19/12/2026) :
## « bois », « pierre », « or », « metal », « baies », « ble » (un champ), « viande »
## (une bête abattue, ou chassée), « chantier », « reparation » (réparer ou
## entretenir), « ennemi », « siege » (un bâtiment), « entrainement »,
## « repos », ou "" (sans ordre, ou en marche).
func activity() -> String:
	match _state:
		State.GOING_TO_RES, State.COLLECTING, State.GOING_TO_DEPOT:
			var kind: int = _carry_type if _state == State.GOING_TO_DEPOT and _carry_amount > 0 else _gather_type
			match kind:
				ResourceNode.Type.WOOD:
					return "bois"
				ResourceNode.Type.GOLD:
					return "or"
				ResourceNode.Type.METAL:
					return "metal"
				ResourceNode.Type.STONE:
					return "pierre"
				_:
					return _food_activity()
		State.GOING_TO_BUILD, State.BUILDING:
			return "chantier"
		State.GOING_TO_REPAIR, State.REPAIRING:
			return "reparation"
		State.RESTING:
			return "repos"
		State.ATTACKING:
			var prey: Unit = _attack_target
			if is_instance_valid(prey) and (prey is Animal or prey.is_game()):
				return "viande"
			return "ennemi"
		State.SIEGING:
			return "siege"
		State.TRAINING:
			return "entrainement"
	return ""

## La nourriture visée : le buisson de baies, le champ, ou la viande d'une
## bête. Sans ressource visée (elle est épuisée), d'après ce qu'il porte.
func _food_activity() -> String:
	if is_instance_valid(_target_resource) and _target_resource.resource_type == ResourceNode.Type.FOOD:
		if _target_resource.farm != null:
			return "ble"
		if _target_resource.fish or _target_resource.is_beached():
			return "poisson"
		return "baies" if _target_resource.berries else "viande"
	if _carry_look is StringName and _carry_look == Shoal.CARRY_FISH:
		return "poisson"
	return "baies" if _carry_look is StringName and _carry_look == ResourceNode.CARRY_BERRIES else "viande"

func get_carry_type() -> int:
	return _carry_type

## La distance de son dernier trajet de la ressource au dépôt, en mètres.
func last_haul_metres() -> float:
	return Echelle.ground_distance(_last_resource_pos, _depot_pos)

## Le bâtiment de dépôt accepte-t-il encore les ressources ? (Pas une ruine.)
func _depot_open() -> bool:
	for node: Node in get_tree().get_nodes_in_group(Building.GROUP):
		var building := node as Node2D
		if building.position.distance_to(_depot_pos) < 1.0 and building.has_method("is_ruined"):
			return not building.is_ruined()
	return true

## Sa charge tombe avec lui.
func _on_died(source: Node) -> void:
	_carry_amount = 0
	super._on_died(source)

func _has_resource() -> bool:
	return is_instance_valid(_target_resource) and not _target_resource.is_depleted()

## Ressource suivante (#102), comme dans Age of Empires II : la ressource
## visée est épuisée, il prend la plus proche du même type, mais seulement
## dans un rayon court autour de l'ancienne, et jamais dans la zone d'alerte
## d'une meute. Rien autour : il rapporte ce qu'il porte, puis il attend.
## Pas de longue traversée de la carte sans ordre.
func _find_next_resource() -> void:
	var best: ResourceNode = next_resource(get_tree(), _gather_type, _last_resource_pos, _fishes)
	if best != null:
		_target_resource = best
		_last_resource_pos = best.position
		_state = State.GOING_TO_RES
	elif _carry_amount > 0:
		_target_resource = null
		_head_to_depot()
	else:
		_target_resource = null
		stop()

## La ressource du type donné la plus proche de from, à NEXT_RESOURCE_TILES
## tuiles au plus, hors des zones d'alerte des meutes ; null s'il n'y en a pas.
## Un pêcheur (fish) ne cherche que les bancs à portée de sa ligne ; les
## autres n'en veulent pas.
static func next_resource(tree: SceneTree, type: int, from: Vector2, fishing: bool = false) -> ResourceNode:
	var ok := func(res: Object) -> bool:
		var r := res as ResourceNode
		return r != null and not r.is_depleted() and int(r.resource_type) == type \
			and r.fish == fishing and (PathGrid.current == null or not PathGrid.current.sundered(from, r.position)) \
			and (not fishing or (r as Shoal).in_reach_of_shore()) \
			and not BoarPack.guards(tree, r.position)
	# l'index spatial (#130) ne fouille que les cases voisines
	if ResourceNode.index != null:
		return ResourceNode.index.nearest(from, NEXT_RESOURCE_TILES, ok) as ResourceNode
	var best: ResourceNode = null
	var best_dist: float = NEXT_RESOURCE_TILES
	for node: Node in tree.get_nodes_in_group(ResourceNode.GROUP):
		var d: float = Boar.tile_distance(from, (node as Node2D).position)
		if d <= best_dist and ok.call(node):
			best_dist = d
			best = node as ResourceNode
	return best

## Tant qu'il porte quelque chose (hors récolte et combat), on voit sa charge.
func _shows_load() -> bool:
	return _carry_amount > 0 and _state != State.COLLECTING and _state != State.ATTACKING

## En marche, chargé (#48) : la marche avec cette charge, si elle est dessinée.
func _loaded_walk() -> StringName:
	if anims == null or not _shows_load() or velocity.length_squared() <= 1.0:
		return &""
	for look: Variant in [_carry_look, _carry_type]:
		if anims.has_clip(UnitAnimations.walk_with(look)):
			return UnitAnimations.walk_with(look)
	return &""

func _current_clip() -> StringName:
	var clip: StringName = super._current_clip()
	if _state == State.TRAINING and clip == UnitAnimations.IDLE and anims.has_clip(training_clip()):
		return training_clip()
	if clip == UnitAnimations.WALK or clip == UnitAnimations.RUN:
		var loaded: StringName = _loaded_walk()
		return loaded if loaded != &"" else clip
	return clip

## Arrêté, il se tient de face avec sa charge.
func _static_override() -> Texture2D:
	if _shows_load() and _loaded_walk() == &"":
		return carry_textures.get(_carry_look, carry_textures.get(_carry_type, null))
	return null

## Ordre de déplacement : la récolte s'arrête, mais il garde sa charge ; il
## la déposera à son prochain passage à la Maison commune.
func move_to(world_pos: Vector2) -> void:
	_target_resource = null
	_repair_target = null
	_build_target = null
	_cave_target = null
	_hospital_target = null
	_workshop_target = null
	_equip_target = null
	_refuge_target = null
	_boat_target = null
	super.move_to(world_pos)

# -------------------------------------------------------------------------------
# S'abriter dans une grotte (#133)
# -------------------------------------------------------------------------------
## La grotte vers laquelle il marche, ou celle où il est à l'abri.
var _cave_target: Cave = null
var _in_cave: Cave = null

## Ordre : aller s'abriter dans la grotte. Faux si elle refuse (une meute y
## vit, ou elle est pleine).
func go_shelter(cave: Cave) -> bool:
	if is_dead() or cave == null or not cave.can_shelter():
		return false
	move_to(cave.entrance())
	_cave_target = cave
	return true

## La grotte vers laquelle il marche pour s'abriter, ou null.
func get_cave_target() -> Cave:
	return _cave_target

func is_in_cave() -> bool:
	return _in_cave != null

func get_cave() -> Cave:
	return _in_cave

## Il ressort, à ce point devant l'entrée.
func leave_cave(at: Vector2) -> void:
	if _in_cave == null:
		return
	_in_cave = null
	position = at
	_leave_shelter()
	stop()

# -------------------------------------------------------------------------------
# L'alarme des apocalypses (#60) : tous à l'abri
# -------------------------------------------------------------------------------
## Le refuge vers lequel il court (un abri, ou la Maison commune), ou celui
## où il est à l'abri.
var _refuge_target: Building = null
var _in_refuge: Building = null
## Envoyé par l'alarme : il reprendra sa tâche à la fin de l'alerte.
var alarmed: bool = false
## Arrivé à un refuge plein ou tombé : il attend dehors la fin de l'alerte.
var _alarm_outside: bool = false

## Devant l'entrée du refuge : la porte de l'abri, le pied de la Maison commune.
static func refuge_door(b: Building) -> Vector2:
	if b is Shelter:
		return (b as Shelter).door()
	return b.position + Vector2(0.0, b.get_footprint_half().y + 14.0)

## Ordre de l'alarme : il garde sa tâche et court au refuge. Faux s'il ne
## peut pas (mort, déjà soigné à l'hôpital ou à l'abri dans une grotte).
func go_refuge(b: Building) -> bool:
	if is_dead() or b == null or _in_hospital != null or _in_cave != null or _in_workshop != null or _in_boat != null:
		return false
	if _in_refuge == b:
		alarmed = true
		return true
	var keep: bool = not is_resting() and not is_training()
	if keep:
		_save_task()
	move_to(refuge_door(b))
	_has_task_saved = keep
	_refuge_target = b
	_alarm_outside = false
	alarmed = true
	return true

func get_refuge_target() -> Building:
	return _refuge_target

func is_in_refuge() -> bool:
	return _in_refuge != null

func get_refuge() -> Building:
	return _in_refuge

## Fin de l'alerte : il sort (s'il était entré) et reprend sa tâche.
func end_alarm() -> void:
	if not alarmed:
		return
	alarmed = false
	# un autre ordre depuis l'alarme : il garde ce nouvel ordre
	var obeys: bool = _in_refuge != null or _refuge_target != null or _alarm_outside
	_alarm_outside = false
	_refuge_target = null
	if not obeys:
		return
	var i: int = 0
	if _in_refuge is Shelter:
		i = maxi(0, (_in_refuge as Shelter).occupants.find(self))
	if _in_refuge != null:
		_stop_ruin_view()
		var refuge: Building = _in_refuge
		_in_refuge = null
		position = (refuge as Shelter).exit_point(i) if refuge is Shelter else refuge_door(refuge)
		if refuge is Shelter:
			(refuge as Shelter).forget(self)
		super._leave_shelter()
	if is_dead():
		return
	if _has_task_saved:
		_resume_task()
	else:
		stop()

func _check_refuge() -> void:
	if _refuge_target == null or _state != State.FREE or _moving:
		return
	var b: Building = _refuge_target
	_refuge_target = null
	if not is_instance_valid(b) or b.is_ruined() or Echelle.ground_distance(position, refuge_door(b)) > 4.5:
		_alarm_outside = alarmed
		return
	if b is Shelter and not (b as Shelter).admit(self):
		_alarm_outside = alarmed
		return
	_in_refuge = b
	set_selected(false)
	_enter_shelter()

# -------------------------------------------------------------------------------
# Se faire soigner à l'hôpital (#119)
# -------------------------------------------------------------------------------
## L'hôpital vers lequel il marche, ou celui où il est soigné.
var _hospital_target: Hospital = null
var _in_hospital: Hospital = null

## Ordre : aller se faire soigner. Faux s'il n'est pas blessé, ou si
## l'hôpital n'est pas ouvert.
func go_hospital(hospital: Hospital) -> bool:
	if is_dead() or hospital == null or not hospital.is_open() or not health.is_wounded():
		return false
	move_to(hospital.door())
	_hospital_target = hospital
	return true

func get_hospital_target() -> Hospital:
	return _hospital_target

func is_in_hospital() -> bool:
	return _in_hospital != null

func get_hospital() -> Hospital:
	return _in_hospital

## Soigné à l'hôpital : il guérit même en mauvaise santé.
func is_cared() -> bool:
	return _in_hospital != null

func healing_boost() -> float:
	if _in_hospital != null:
		return LifeRules.num("sante", "guerison_hopital", 5.0)
	return super.healing_boost()

## Il sort de l'hôpital, devant la porte, et attend.
func leave_hospital(at: Vector2 = Vector2.INF) -> void:
	if _in_hospital == null:
		return
	var hospital: Hospital = _in_hospital
	_in_hospital = null
	position = at if at != Vector2.INF else hospital.exit_point(hospital.patients.find(self))
	hospital.forget(self)
	_leave_shelter()
	stop()

## Entre à l'hôpital tout de suite (reprise d'une partie enregistrée).
func enter_hospital(hospital: Hospital) -> bool:
	if hospital == null or not hospital.admit(self):
		return false
	_hospital_target = null
	_in_hospital = hospital
	set_selected(false)
	_enter_shelter()
	return true

func _check_hospital() -> void:
	if _in_hospital != null:
		# guéri, ou l'hôpital tombe : il sort de lui-même
		if not health.is_wounded() or not is_instance_valid(_in_hospital) or not _in_hospital.is_open():
			leave_hospital()
		return
	if _hospital_target == null or _state != State.FREE or _moving:
		return
	var hospital: Hospital = _hospital_target
	_hospital_target = null
	if not is_instance_valid(hospital) or Echelle.ground_distance(position, hospital.door()) > 4.5:
		return
	if not health.is_wounded():
		return
	enter_hospital(hospital)

# -------------------------------------------------------------------------------
# Travailler dans un atelier : chercher à la bibliothèque (#85), forger (#86)
# -------------------------------------------------------------------------------
## L'atelier vers lequel il marche, ou celui où il travaille.
var _workshop_target: Workshop = null
var _in_workshop: Workshop = null
## Épuisé dans l'atelier (#65) : il pose ses outils et souffle jusqu'à être
## reposé, sans sortir ; il n'apporte rien pendant ce temps.
var _workshop_resting: bool = false

## Ordre : aller travailler dans cet atelier. Faux s'il n'est pas ouvert.
func go_workshop(w: Workshop) -> bool:
	if is_dead() or w == null or not w.is_open() or _in_workshop == w:
		return false
	if w is Forge and not can_do("forger"):
		return false
	move_to(w.door())
	_workshop_target = w
	return true

func get_workshop_target() -> Workshop:
	return _workshop_target

func get_workshop() -> Workshop:
	return _in_workshop

func is_in_workshop() -> bool:
	return _in_workshop != null

func is_workshop_resting() -> bool:
	return _workshop_resting

## La bibliothèque (#85).
func go_library(library: Library) -> bool:
	return go_workshop(library)

func get_library_target() -> Library:
	return _workshop_target as Library

func is_in_library() -> bool:
	return _in_workshop is Library

func get_library() -> Library:
	return _in_workshop as Library

func is_library_resting() -> bool:
	return _workshop_resting and _in_workshop is Library

## La forge (#86).
func is_in_forge() -> bool:
	return _in_workshop is Forge

func get_forge() -> Forge:
	return _in_workshop as Forge

## Le savoir qu'il apporte par seconde (#85) : son intelligence, freinée par
## la fatigue, la santé, l'humeur et le grand âge (comme son rendement).
func research_rate() -> float:
	if not _in_workshop is Library or _workshop_resting or is_dead():
		return 0.0
	return UnitStats.knowledge(class_id, stats.get_stat("intelligence")) * work_efficiency()

## Le travail de forge qu'il fournit par seconde (#86) : sa force de
## construction (#62), freinée comme son rendement.
func forge_rate() -> float:
	if not _in_workshop is Forge or _workshop_resting or is_dead():
		return 0.0
	return maxf(0.0, stats.get_stat("construction")) * work_efficiency()

## Il sort de l'atelier, devant la porte, et attend.
func leave_workshop(at: Vector2 = Vector2.INF) -> void:
	if _in_workshop == null:
		return
	var w: Workshop = _in_workshop
	_in_workshop = null
	_workshop_resting = false
	position = at if at != Vector2.INF else w.exit_point(w.workers.find(self))
	w.forget(self)
	_leave_shelter()
	stop()

func leave_library(at: Vector2 = Vector2.INF) -> void:
	if _in_workshop is Library:
		leave_workshop(at)

## Entre dans l'atelier tout de suite (à la porte, reprise d'une partie).
func enter_workshop(w: Workshop) -> bool:
	if w == null or not w.admit(self):
		return false
	_workshop_target = null
	_in_workshop = w
	_workshop_resting = false
	set_selected(false)
	_enter_shelter()
	return true

func enter_library(library: Library) -> bool:
	return enter_workshop(library)

func _check_workshop() -> void:
	if _in_workshop != null:
		# l'atelier tombe : il sort de lui-même
		if not is_instance_valid(_in_workshop) or not _in_workshop.is_open():
			leave_workshop()
			return
		if life != null and Life.gauges:
			if not _workshop_resting and life.is_exhausted():
				_workshop_resting = true
			elif _workshop_resting and life.is_rested():
				_workshop_resting = false
		return
	if _workshop_target == null or _state != State.FREE or _moving:
		return
	var w: Workshop = _workshop_target
	_workshop_target = null
	if not is_instance_valid(w) or Echelle.ground_distance(position, w.door()) > 4.5:
		return
	if not enter_workshop(w):
		workshop_full.emit(self, w)

# -------------------------------------------------------------------------------
# Monter à bord d'un bateau (#223)
# -------------------------------------------------------------------------------
## Le bateau qu'il va rejoindre, ou celui où il est.
var _boat_target: Boat = null
var _in_boat: Boat = null
## Noyé : il a coulé avec son bateau, trop loin de la rive.
var drowned: bool = false

## Ordre : aller à ce point de la rive et monter à bord. Faux si le bateau
## n'a pas de place pour lui.
func go_board(boat: Boat, spot: Vector2) -> bool:
	if is_dead() or boat == null or not boat.can_board(self):
		return false
	move_to(spot)
	_boat_target = boat
	return true

func get_boat_target() -> Boat:
	return _boat_target

func get_boat() -> Boat:
	return _in_boat

func is_aboard() -> bool:
	return _in_boat != null

## À bord, il se bat avec son navire (WarShip) : même vigilant, il ne saute
## pas à terre devant un ennemi.
func can_attack() -> bool:
	return _in_boat == null and can_do("combattre") and super.can_attack()

## Monte à bord tout de suite (arrivé sur la rive, reprise d'une partie).
func enter_boat(boat: Boat) -> bool:
	if boat == null or not boat.admit(self):
		return false
	_boat_target = null
	_in_boat = boat
	position = boat.position
	set_selected(false)
	_enter_shelter()
	return true

## Il descend à terre, à ce point de la rive, et attend.
func leave_boat(at: Vector2) -> void:
	if _in_boat == null:
		return
	var boat: Boat = _in_boat
	_in_boat = null
	position = at
	boat.forget(self)
	_leave_shelter()
	stop()

## Il se noie avec son bateau : son corps ne reparaît pas.
func drown() -> void:
	_in_boat = null
	drowned = true
	health.kill()
	visible = false

func _check_boat() -> void:
	if _in_boat != null:
		if not is_instance_valid(_in_boat) or _in_boat.is_dead():
			_in_boat = null
			_leave_shelter()
		return
	if _boat_target == null or _state != State.FREE or _moving:
		return
	var boat: Boat = _boat_target
	if not is_instance_valid(boat) or boat.is_dead():
		_boat_target = null
		return
	if boat.takes_from(position):
		_boat_target = null
		if not enter_boat(boat):
			boat_full.emit(self, boat)
	elif not boat.is_coming():
		_boat_target = null  # il est reparti

# -------------------------------------------------------------------------------
# L'équipement en métal céleste (#86)
# -------------------------------------------------------------------------------
## Arme et armure en métal céleste : +30 % d'attaque, +30 % de défense
## (resources/batiments.cfg, [forge]). Seuls les soldats, les archers et les chevaliers
## en portent.
var sky_weapon: bool = false
var sky_armor: bool = false
## La forge où il va chercher son équipement.
var _equip_target: Forge = null

## Peut-il porter l'équipement de la forge (soldat, chevalier) ?
func can_wear_gear() -> bool:
	return class_id in Forge.WEARERS

## Il lui manque une arme ou une armure.
func lacks_gear() -> bool:
	return can_wear_gear() and (not sky_weapon or not sky_armor)

## Ordre : aller chercher à la forge ce qui lui manque.
func go_equip(forge: Forge) -> bool:
	if is_dead() or forge == null or not forge.is_open() or not lacks_gear():
		return false
	move_to(forge.pickup_spot(self))
	_equip_target = forge
	return true

func get_equip_target() -> Forge:
	return _equip_target

## Il porte ce que la forge lui donne (arrivé à la porte, sauvegarde).
func wear(weapon: bool, armor: bool) -> void:
	var got_weapon: bool = weapon and not sky_weapon
	var got_armor: bool = armor and not sky_armor
	sky_weapon = sky_weapon or weapon
	sky_armor = sky_armor or armor
	_refresh_gear_glow()
	if got_weapon or got_armor:
		equipped.emit(self, got_weapon, got_armor)

func _check_equip() -> void:
	if _equip_target == null or _state != State.FREE or _moving:
		return
	var forge: Forge = _equip_target
	_equip_target = null
	if not is_instance_valid(forge) or not forge.is_open() \
			or Echelle.ground_distance(position, forge.door()) > 4.5:
		return
	var got: Array[bool] = forge.hand_out(not sky_weapon, not sky_armor)
	wear(got[0], got[1])

## La lueur bleutée du métal céleste (#86), dessinée par le code en
## attendant des dessins dans l'atelier.
var _gear_glow: GearGlow = null

func _refresh_gear_glow() -> void:
	if not sky_weapon and not sky_armor:
		if _gear_glow != null:
			_gear_glow.queue_free()
			_gear_glow = null
		return
	if _gear_glow == null:
		_gear_glow = GearGlow.new()
		_gear_glow.height = Echelle.height_px(1.65)
		add_child(_gear_glow)
	_gear_glow.weapon = sky_weapon
	_gear_glow.armor = sky_armor
	_gear_glow.queue_redraw()

## Une lueur bleu glacier : un halo autour du corps (l'armure) et une
## étincelle qui palpite à hauteur de main (l'arme).
class GearGlow extends Node2D:
	const COLOR: Color = Color(0.55, 0.82, 1.0)
	var weapon: bool = false
	var armor: bool = false
	var height: float = 50.0

	func _ready() -> void:
		show_behind_parent = true
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat

	func _process(_delta: float) -> void:
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		var t: float = Time.get_ticks_msec() / 1000.0
		var pulse: float = 0.5 + 0.5 * sin(t * 3.0)
		if armor:
			for i in 3:
				var k: float = 1.0 - i * 0.28
				Pixels.disc(self, Vector2(0.0, -height * 0.45), height * 0.31 * k, height * 0.5 * k, Color(COLOR, 0.12 + 0.06 * pulse))
			# un anneau bleuté au sol, bien visible même sur l'herbe claire
			Pixels.ring(self, Vector2(0.0, -2.0), height * 0.42, height * 0.18, 2.0, Color(COLOR, 0.45 + 0.25 * pulse))
		if weapon:
			var at := Vector2(height * 0.32, -height * 0.5)
			var r: float = 3.0 + 2.0 * pulse
			Pixels.disc(self, at, r * 2.2, r * 2.2, Color(COLOR, 0.18))
			Pixels.line(self, at - Vector2(r * 2.0, 0.0), at + Vector2(r * 2.0, 0.0), Color(COLOR, 0.8))
			Pixels.line(self, at - Vector2(0.0, r * 2.0), at + Vector2(0.0, r * 2.0), Color(COLOR, 0.8))
			Pixels.disc(self, at + Vector2(0.5, 0.5), 1.5, 1.5, Color(1.0, 1.0, 1.0, 0.9))

func _check_cave_arrival() -> void:
	if _cave_target == null or _state != State.FREE or _moving:
		return
	var cave: Cave = _cave_target
	_cave_target = null
	if not is_instance_valid(cave) or Echelle.ground_distance(position, cave.entrance()) > 4.5:
		return
	if cave.admit(self):
		_in_cave = cave
		set_selected(false)
		_enter_shelter()

func stop() -> void:
	_boat_target = null
	_hospital_target = null
	_workshop_target = null
	_equip_target = null
	_target_resource = null
	_repair_target = null
	_build_target = null
	super.stop()

## Le geste de récolte, tourné vers la ressource : la hache sur l'arbre (#44),
## qui tremble à l'impact, la pioche, la faucille ou la main.
func _chop(resource: ResourceNode) -> void:
	var to: Vector2 = resource.position - position
	_face(to)
	# un tronc est mince : il fait un pas vers lui pour l'atteindre. Au buisson
	# et à la carcasse, il se tient déjà à portée (ResourceNode._slot) et ne bouge pas
	_start_swing(to, clampf(to.length() - CHOP_REACH, 0.0, CHOP_STEP) if resource.is_tree() else 0.0)

## Arrivé, il se tourne vers l'ouvrage avant son premier coup.
func _face_work(work: Node2D) -> void:
	var to: Vector2 = work.position - position
	_face(to)
	if to.length_squared() > 0.01:
		_strike_dir = to.normalized()

## Il récolte avec un geste : le bois à la hache, la pierre, l'or et le métal
## céleste à la pioche, le blé à la faucille, les baies et ce que la mer a laissé
## sur la plage à la main, la viande au couteau (22/12). Sans dessin (le chevalier), il récolte sans geste.
func _gathers_with_gesture() -> bool:
	return _gather_type == ResourceNode.Type.WOOD or _is_mining() or _food_clip() != &""

## Le geste pour la nourriture visée, ou "".
func _food_clip() -> StringName:
	if _gather_type != ResourceNode.Type.FOOD or not is_instance_valid(_target_resource) or anims == null:
		return &""
	var clip: StringName = &""
	if _target_resource.farm != null:
		clip = UnitAnimations.REAP
	elif _target_resource.fish:
		clip = UnitAnimations.FISH
	elif _target_resource.berries or _target_resource.is_beached():
		clip = UnitAnimations.GATHER
	else:
		clip = UnitAnimations.BUTCHER
	return clip if anims.has_clip(clip) else &""

## Le bout de sa canne à cet instant, depuis son pied (#224).
func rod_tip() -> Vector2:
	var view: Array = UnitAnimations.MIRROR_5[_sector]
	var at: Vector2 = Villager.ROD_TIPS[view[0]][clampi(_sprite.frame, 0, Villager.ATTACK_FRAMES - 1)]
	return Vector2(-at.x, at.y) if view[1] else at

## Le fil et le bouchon, tant qu'il pêche avec une canne.
func _update_fishing_line() -> void:
	var on: bool = _is_fishing() and Shoal.open and is_instance_valid(_target_resource) \
		and _clip_name == UnitAnimations.FISH
	if not on:
		if _line != null:
			_line.queue_free()
			_line = null
		return
	if _line == null:
		_line = FishingLine.new(self)
		add_child(_line)
		var to: Vector2 = _target_resource.position - position
		_line.spot = position + to * clampf(1.0 - 26.0 / maxf(1.0, to.length()), 0.35, 1.0) \
			+ Vector2(float(get_instance_id() % 5) * 5.0 - 10.0, 0.0)
	_line.bite_in = _next_blow_in()

func _is_mining() -> bool:
	return _gather_type in [ResourceNode.Type.STONE, ResourceNode.Type.GOLD, ResourceNode.Type.METAL]

func _work_clip() -> StringName:
	var wanted: StringName = UnitAnimations.ATTACK
	match _state:
		State.COLLECTING:
			if _is_mining():
				wanted = UnitAnimations.MINE
			elif _food_clip() != &"":
				wanted = _food_clip()
		State.BUILDING, State.REPAIRING:
			wanted = UnitAnimations.BUILD
	return wanted if anims != null and anims.has_clip(wanted) else super._work_clip()

func _swing_tool() -> StringName:
	match _swing_name:
		UnitAnimations.MINE:
			return &"pick"
		UnitAnimations.BUILD:
			return &"hammer"
		UnitAnimations.REAP:
			return &"sickle"
		UnitAnimations.GATHER:
			return &"berry"
		UnitAnimations.BUTCHER:
			return &"knife"
		UnitAnimations.FISH:
			return &""  # pas d'éclat : le poisson sort de l'eau (FishingLine)
	return super._swing_tool()

func _impact_points() -> Array[Vector2]:
	match _swing_name:
		UnitAnimations.REAP:
			return Villager.REAP_POINTS
		UnitAnimations.GATHER:
			return Villager.GATHER_POINTS
		UnitAnimations.BUTCHER:
			return Villager.BUTCHER_POINTS
	return super._impact_points()

## Au travail aussi, il reste tourné vers l'ouvrage entre deux coups.
func _is_striking() -> bool:
	match _state:
		State.COLLECTING:
			return _gathers_with_gesture()
		State.BUILDING, State.REPAIRING:
			return true
	return super._is_striking()

func _next_blow_in() -> float:
	match _state:
		State.COLLECTING:
			return (_gather_interval() - _collect_timer) / maxf(0.01, Conditions.harvest)
		State.BUILDING:
			return BUILD_TICK - _build_timer
		State.REPAIRING:
			return REPAIR_TICK - _repair_timer
	return super._next_blow_in()

## Ordre de récolte. Même type : il garde sa charge et continue de la remplir
## (pleine, il passe d'abord la déposer). Autre type, comme dans Age of
## Empires II : il va directement à la ressource et jette ce qu'il porte au
## moment où il commence à récolter (voir _update_state).
func go_collect(resource: ResourceNode, depot_pos: Vector2) -> void:
	if is_dead():
		return
	_leave_shelter()
	_attack_target = null
	_has_task_saved = false
	_repair_target = null
	_build_target = null
	_target_resource = resource
	_gather_type = int(resource.resource_type)
	_fishes = resource.fish
	_last_resource_pos = resource.position
	_depot_pos = depot_pos
	_depot_reach = DEPOT_REACH
	_auto_depot = true
	_moving = false
	_collect_timer = 0.0
	_resume_after_depot = true
	if _carry_amount >= carry_capacity and _carry_type == _gather_type:
		_head_to_depot()
	else:
		_state = State.GOING_TO_RES

## Clic droit sur la Maison commune : il va y déposer ce qu'il porte, puis
## attend. Renvoie faux s'il ne porte rien.
func deposit_at(depot_pos: Vector2, depot: Node2D = null) -> bool:
	if _carry_amount <= 0 or is_dead():
		return false
	_auto_depot = false
	_depot_reach = reach_of(depot) if depot != null else DEPOT_REACH
	_leave_shelter()
	_attack_target = null
	_has_task_saved = false
	_target_resource = null
	_repair_target = null
	_build_target = null
	_depot_pos = depot_pos
	_moving = false
	_resume_after_depot = false
	_state = State.GOING_TO_DEPOT
	return true

func get_carry_amount() -> int:
	return _carry_amount

## Ordre d'attaque du joueur : il abandonne sa récolte (#39).
func attack(target: Unit, ordered: bool = true) -> bool:
	var ok: bool = super.attack(target, ordered)
	if ok and ordered:
		_target_resource = null
		_repair_target = null
		_build_target = null
	return ok

## Ordre d'attaquer un bâtiment ennemi (#56) : il quitte son travail.
func attack_building(b: Node2D, ordered: bool = true) -> bool:
	var ok: bool = super.attack_building(b, ordered)
	if ok and ordered:
		_target_resource = null
		_repair_target = null
		_build_target = null
	return ok

func _save_task() -> void:
	super._save_task()
	_saved_resource = _target_resource
	_saved_resume_after_depot = _resume_after_depot
	_saved_repair = _repair_target
	_saved_build = _build_target

## Après une riposte ou une fuite : il retourne à sa ressource, ou va
## déposer ce qu'il rapportait.
func _resume_task() -> void:
	var state: State = _saved_state
	var resource: ResourceNode = _saved_resource
	var repair: Node2D = _saved_repair
	var site: Node2D = _saved_build
	_saved_resource = null
	_saved_repair = null
	_saved_build = null
	super._resume_task()
	if state == State.GOING_TO_REPAIR or state == State.REPAIRING:
		go_repair(repair)
		return
	if state == State.GOING_TO_BUILD or state == State.BUILDING:
		go_build(site)
		return
	if (state == State.GOING_TO_RES or state == State.COLLECTING) \
			and is_instance_valid(resource) and not resource.is_depleted():
		go_collect(resource, _depot_pos)
	elif state == State.GOING_TO_DEPOT:
		_target_resource = resource
		_resume_after_depot = _saved_resume_after_depot
		_state = State.GOING_TO_DEPOT

# -------------------------------------------------------------------------------
# Retraite (#89)
# -------------------------------------------------------------------------------
## Vrai une fois mis à la retraite : il quitte la carte et ne compte plus.
var retired: bool = false

## Rendement au travail : la fatigue et la santé (#65, #68), l'âge : trop
## vieux, il ne produit plus qu'un quart (#89), et l'humeur (#88).
func work_efficiency() -> float:
	return efficiency() * (life.work_factor() if life != null else 1.0) * mood.work_factor()

## Vrai dans ses derniers mois : il faudra le remplacer.
func is_too_old() -> bool:
	return life != null and life.is_old()

## À la retraite : il lâche tout et part vers ce point du bord de la carte.
func retire(exit: Vector2) -> void:
	if retired or is_dead():
		return
	stop()
	_leave_shelter()
	_carry_amount = 0
	set_selected(false)
	retired = true
	_target = exit
	_moving = true
	speed_factor = 1.0

func is_targetable() -> bool:
	return not retired and super.is_targetable()

func _update_retired(delta: float) -> void:
	# d'un îlot, une barque de passage l'emmène (#228)
	if _moving and is_cut_off(_target):
		_moving = false
		left_map.emit(self)
		return
	if _moving and _move_towards(_target, delta, Vector2.ZERO):
		_moving = false
		left_map.emit(self)
	_update_sprite(delta)
	_update_overlays()

# -------------------------------------------------------------------------------
# Ce qui fait l'humeur (#88)
# -------------------------------------------------------------------------------
## Secondes de travail d'affilée, et de pause en cours (le surmenage).
var work_streak: float = 0.0
var _pause_streak: float = 0.0

const WORK_ACTIVITIES: Array[String] = [Life.HARVEST, Life.BUILD, "entrainement", "combat"]

func _update_mood_conditions(delta: float) -> void:
	var activity: String = current_activity()
	if WORK_ACTIVITIES.has(activity):
		work_streak += delta
		_pause_streak = 0.0
	elif activity == Life.REST:
		_pause_streak += delta
		if _pause_streak >= LifeRules.num("humeur", "pause", 30.0):
			work_streak = 0.0
	var c: Dictionary = mood.conditions
	c["surmenage"] = work_streak >= LifeRules.num("humeur", "surmenage_minutes", 15.0) * 60.0
	c["froid"] = feels_cold()
	c["chaleur"] = is_resting() and is_resting_inside()
	c["amadoue"] = is_charmed()
	# les impôts (#87) : ceux du village seulement
	c["impots_lourds"] = Taxes.heavy() if faction == Unit.Faction.PLAYER else 0.0
	c["impots_legers"] = Taxes.light() if faction == Unit.Faction.PLAYER else 0.0
	if Life.gauges and life != null:
		c["faim"] = life.hunger > 0
		c["epuisement"] = life.fatigue >= 80.0
		c["maladie"] = life.is_unhealthy()
	else:
		c["faim"] = false
		c["epuisement"] = false
		c["maladie"] = false

# -------------------------------------------------------------------------------
# L'emprise de la sorcière de la forêt (#183)
# -------------------------------------------------------------------------------
## De 0 (libre) à 1 : monte à son contact (moins vite s'il est
## intelligent), redescend loin d'elle (ForestWitch).
var charm: float = 0.0

## Amadoué : au-dessus du seuil. Il est de mauvaise humeur, n'est plus
## courageux et refuse parfois un ordre pénible.
func is_charmed() -> bool:
	return charm >= ForestWitch.num("emprise", "seuil", 0.5)

## Courageux, sauf s'il est amadoué : la sorcière lui a pris son courage.
func is_brave() -> bool:
	return super() and not is_charmed()

## Mécontent (#88) : l'humeur sous 35.
func is_unhappy() -> bool:
	return mood.level() == Mood.Level.UNHAPPY
