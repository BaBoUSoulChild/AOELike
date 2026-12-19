extends Node

class_name ForestWitch

## La sorcière de la forêt (#183) : une entité indépendante du village. On
## ne la produit pas : elle s'installe seule dans une hutte au milieu d'une
## forêt, comme la faune (camp « sauvage »). Selon son humeur, elle vient au
## village, va de personne en personne et les amadoue (resources/sorciere.cfg
## [emprise]) : plus un personnage est intelligent, mieux il résiste. Un
## amadoué est de mauvaise humeur, perd son courage et refuse parfois un
## ordre ; assez d'amadoués, et c'est la grève, puis les départs : c'est
## ainsi qu'elle cherche à renverser le village.
##
## Elle « crie à l'apocalypse » : quand une vraie apocalypse approche (une
## journée de jeu), elle vient l'annoncer au village (la prévision, #60),
## avec de fausses alertes (Human.mood : « fausse_alerte » quand l'une
## d'elles passe sans rien).
##
## On peut la chasser (un coup suffit : elle ne meurt pas, elle s'enfuit) ou
## casser sa hutte : elle part, puis s'installe dans une forêt plus loin du
## village pour recommencer.

signal settled(hut: WitchHut)
signal visit_started
signal charmed(h: Human)
signal chased(by_hut: bool)

enum State { ABSENT, HOME, VISIT, FLEE }

const PATH: String = "res://resources/sorciere.cfg"
const HUT: String = "hutte_sorciere"
## Une forêt se compte par carrés de CELL × CELL tuiles.
const CELL: int = 6
const TICK: float = 1.0
const FLEE_TIME: float = 6.0

static var _cfg: ConfigFile = null

var game: Node = null
var rng: RandomNumberGenerator = null
var state: State = State.ABSENT
var witch: Witch = null
var hut: WitchHut = null
## Avant sa (prochaine) installation, en secondes.
var absent_left: float = 0.0
## Avant sa prochaine visite au village.
var visit_in: float = 0.0
## Ce qui reste de la visite en cours, une fois arrivée (-1 : en chemin).
var visit_left: float = -1.0
var flee_left: float = 0.0
## La distance de sa hutte à la Maison commune, en mètres : la suivante sera
## plus loin.
var distance: float = 0.0
## Combien de fois elle s'est installée, et combien de fois chassée.
var settled_count: int = 0
var chased_count: int = 0
var _tick: float = 0.0
var _wander: float = 0.0
## Les tuiles des arbres, le temps de chercher une forêt.
var _tree_tiles: Dictionary = {}

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		_cfg.load(PATH)
	return _cfg

static func num(section: String, key: String, fallback: float = 0.0) -> float:
	return float(cfg().get_value(section, key, fallback))

func setup(g: Node, random: RandomNumberGenerator) -> void:
	game = g
	rng = random
	absent_left = num("foret", "apparition", 300.0)

func _process(delta: float) -> void:
	tick(delta)

func tick(delta: float) -> void:
	match state:
		State.ABSENT:
			absent_left -= delta
			if absent_left <= 0.0 and not settle():
				absent_left = 30.0  # pas de forêt libre : elle réessaie plus tard
		State.HOME:
			_home(delta)
		State.VISIT:
			_visit(delta)
		State.FLEE:
			flee_left -= delta
			if flee_left <= 0.0 or witch == null or not is_instance_valid(witch):
				_vanish()
	_tick -= delta
	if _tick <= 0.0:
		_tick = TICK
		spread_charm(TICK)

## Mise au point (touche F5) : absente, elle s'installe tout de suite ; chez
## elle, elle part au village.
func skip_to_next() -> void:
	match state:
		State.ABSENT:
			absent_left = 0.0
		State.HOME:
			start_visit()

## Là, dans la forêt, ou en visite (pas absente ni en fuite).
func is_present() -> bool:
	return (state == State.HOME or state == State.VISIT) and witch != null and is_instance_valid(witch)

## Au village : elle y crie les apocalypses à venir (la prévision).
func is_crying() -> bool:
	return state == State.VISIT and visit_left >= 0.0 and is_present()

## Ce qu'elle annonce (Apocalypses.seer) : rien tant qu'elle n'est pas au
## village.
func seer_info() -> Dictionary:
	if not is_crying():
		return {}
	return {"nom": "La sorcière", "avance": num("prophetie", "avance", 600.0), "fausses": num("prophetie", "fausses", 0.4)}

# -------------------------------------------------------------------------------
# Sa forêt
# -------------------------------------------------------------------------------
## Le centre de la Maison commune, en tuiles.
func _home_tile() -> Vector2:
	return IsoUtils.screen_to_tile(game._town_center.position) if game._town_center != null \
		else Vector2(game.MAP_W, game.MAP_H) / 2.0

## Le coin d'emprise d'une hutte au milieu d'une forêt, à `min_m` mètres au
## moins de la Maison commune, ou (-1, -1). La forêt la plus dense, en
## préférant la plus proche de cette distance.
func find_site(min_m: float) -> Vector2i:
	var counts: Dictionary = {}
	_tree_tiles.clear()
	for n: ResourceNode in game._resource_nodes:
		if not is_instance_valid(n) or n.resource_type != ResourceNode.Type.WOOD or n.is_depleted() or n.farm != null:
			continue
		var t: Vector2i = SaveGame.tile_of(n)
		_tree_tiles[t] = true
		var key := Vector2i(t.x / CELL, t.y / CELL)
		counts[key] = int(counts.get(key, 0)) + 1
	var home: Vector2 = _home_tile()
	var need: int = int(num("foret", "arbres", 12.0))
	var best := Vector2i(-1, -1)
	var best_score: float = -INF
	for key: Vector2i in counts:
		if int(counts[key]) < need:
			continue
		var centre := Vector2i(key.x * CELL + CELL / 2, key.y * CELL + CELL / 2)
		var metres: float = Echelle.metres(Vector2(centre).distance_to(home))
		if metres < min_m:
			continue
		var score: float = float(counts[key]) - 0.1 * (metres - min_m)
		if score > best_score:
			var top: Vector2i = _clear_spot(centre)
			if top.x >= 0:
				best_score = score
				best = centre
	return best

## Le coin d'emprise de la hutte près de ce centre, sur la carte, hors des
## bâtiments (les arbres seront abattus), ou (-1, -1).
func _clear_spot(centre: Vector2i) -> Vector2i:
	var n: int = BuildingCatalog.footprint_tiles(HUT)
	for r: int in 3:
		for dy: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				var top: Vector2i = centre + Vector2i(dx, dy) - Vector2i(n / 2, n / 2)
				if top.x < 3 or top.y < 3 or top.x + n + 4 > game.MAP_W or top.y + n + 4 > game.MAP_H:
					continue
				var free: bool = true
				for t: Vector2i in game.footprint_tiles(top, n):
					if game._occupied_tiles.has(t) and not _tree_at(t):
						free = false
						break
				if free:
					return top
	return Vector2i(-1, -1)

func _tree_at(t: Vector2i) -> bool:
	return _tree_tiles.has(t)

## Elle s'installe : une petite clairière au milieu de la forêt, sa hutte,
## et elle devant. Faux s'il n'y a aucune forêt assez loin.
func settle() -> bool:
	var min_m: float = num("foret", "distance", 60.0)
	if settled_count > 0:
		min_m = maxf(min_m, distance + num("foret", "plus_loin", 40.0))
	var centre: Vector2i = find_site(min_m)
	if centre.x < 0 and settled_count > 0:
		centre = find_site(num("foret", "distance", 60.0))  # la carte est trop petite
	if centre.x < 0:
		return false
	var top: Vector2i = _clear_spot(centre)
	if top.x < 0:
		return false
	clearing(top)
	place(top)
	settled_count += 1
	settled.emit(hut)
	return true

## Sa clairière : la hutte, deux tuiles autour, et trois devant (vers le
## bas de l'écran), pour qu'aucun arbre ne la cache.
func clearing(top: Vector2i) -> void:
	var n: int = BuildingCatalog.footprint_tiles(HUT)
	game.clear_area(top - Vector2i(2, 2), Vector2i(n + 5, n + 5))

## Sa hutte à ce coin, et elle devant (aussi au chargement d'une partie).
func place(top: Vector2i) -> void:
	hut = game.add_camp_building(HUT, top, Unit.Faction.WILD) as WitchHut
	distance = Echelle.ground_distance(hut.position, game._town_center.position) if game._town_center != null else 0.0
	_spawn_witch(game.footprint_center(top + Vector2i(0, BuildingCatalog.footprint_tiles(HUT)), 1))
	state = State.HOME
	visit_in = _visit_gap()
	visit_left = -1.0

func _spawn_witch(at: Vector2) -> void:
	witch = game._make_human("sorciere") as Witch
	witch.faction = Unit.Faction.WILD
	witch.has_life = false
	witch.position = at
	game._units_container.add_child(witch)
	witch.attacked.connect(_on_attacked)

func _visit_gap() -> float:
	var gap: Array = cfg().get_value("visite", "intervalle", [240.0, 480.0])
	return rng.randf_range(float(gap[0]), float(gap[1]))

# -------------------------------------------------------------------------------
# Chez elle, et au village
# -------------------------------------------------------------------------------
func _home(delta: float) -> void:
	if witch == null or not is_instance_valid(witch):
		_vanish()
		return
	visit_in -= delta
	if visit_in <= 0.0 or prophecy_due():
		start_visit()
		return
	# elle se promène autour de sa hutte
	_wander -= delta
	if _wander <= 0.0 and witch.is_idle():
		_wander = rng.randf_range(6.0, 12.0)
		var r: float = Echelle.tiles(num("foret", "errance", 8.0))
		var a: float = rng.randf() * TAU
		var t: Vector2 = IsoUtils.screen_to_tile(hut.position if hut != null and is_instance_valid(hut) else witch.position)
		witch.move_to(IsoUtils.tile_to_screen(t.x + cos(a) * r, t.y + sin(a) * r))

## Une vraie apocalypse approche, qu'elle n'a pas encore criée.
func prophecy_due() -> bool:
	var ap: Apocalypses = game.apocalypses
	if ap == null:
		return false
	var e: Apocalypses.Event = ap.next_real()
	return e != null and not e.forecast_told and ap.elapsed >= e.at - num("prophetie", "avance", 600.0)

## Elle sort de la forêt et marche vers la Maison commune.
func start_visit() -> void:
	if not is_present() or game._town_center == null:
		return
	state = State.VISIT
	visit_left = -1.0
	witch.move_to(game._town_center.position + Vector2(rng.randf_range(-60.0, 60.0), 50.0))
	visit_started.emit()

func _visit(delta: float) -> void:
	if not is_present():
		_vanish()
		return
	if visit_left < 0.0:
		var near: float = num("visite", "arrivee", 20.0)
		if Echelle.ground_distance(witch.position, game._town_center.position) <= near:
			visit_left = num("visite", "duree", 60.0)
		elif witch.is_idle():
			witch.move_to(game._town_center.position)
		return
	visit_left -= delta
	if visit_left <= 0.0:
		_go_home()
		return
	# au contact des gens : elle va vers le plus proche qu'elle ne tient pas encore
	_wander -= delta
	if _wander <= 0.0:
		_wander = 3.0
		var target: Human = _next_prey()
		if target != null:
			witch.move_to(target.position)

func _next_prey() -> Human:
	var best: Human = null
	var best_d: float = INF
	for v: Human in game._villagers:
		if not is_instance_valid(v) or v.is_dead() or v.is_sheltered() or v.is_charmed():
			continue
		var d: float = Echelle.ground_distance(v.position, witch.position)
		if d < best_d:
			best_d = d
			best = v
	return best

func _go_home() -> void:
	state = State.HOME
	visit_left = -1.0
	visit_in = _visit_gap()
	if hut != null and is_instance_valid(hut):
		witch.move_to(game.footprint_center(hut.tiles[0] + Vector2i(0, BuildingCatalog.footprint_tiles(HUT)), 1)
			if not hut.tiles.is_empty() else hut.position)

# -------------------------------------------------------------------------------
# L'emprise
# -------------------------------------------------------------------------------
## Chaque seconde : ceux qui sont près d'elle tombent sous son emprise
## (moins vite s'ils sont intelligents), les autres s'en libèrent peu à peu.
func spread_charm(dt: float) -> void:
	var reach: float = Echelle.tiles(num("emprise", "portee", 6.0))
	var gain: float = num("emprise", "gain", 0.05)
	var fade: float = num("emprise", "baisse", 0.004)
	var power: float = witch.stats.get_stat("intelligence") if is_present() and witch.stats != null else 0.0
	for v: Human in game._villagers:
		if not is_instance_valid(v) or v.is_dead():
			continue
		var near: bool = is_present() and power > 0.0 and not v.is_sheltered() \
			and Boar.tile_distance(v.position, witch.position) <= reach
		if near:
			var was: bool = v.is_charmed()
			v.charm = minf(1.0, v.charm + gain * resistance_factor(v, power) * dt)
			if not was and v.is_charmed():
				charmed.emit(v)
		elif v.charm > 0.0:
			v.charm = maxf(0.0, v.charm - fade * dt)

## La part de son emprise qui passe : 1 sans intelligence, moins pour un
## esprit vif (jamais moins de 5 %).
static func resistance_factor(v: Human, power: float) -> float:
	var smart: float = v.stats.get_stat("intelligence") if v.stats != null else 0.0
	return clampf(1.0 - smart / power, 0.05, 1.0)

## Ceux qu'elle tient.
func charmed_people() -> Array[Human]:
	var out: Array[Human] = []
	for v: Human in game._villagers:
		if is_instance_valid(v) and not v.is_dead() and v.is_charmed():
			out.append(v)
	return out

# -------------------------------------------------------------------------------
# Chassée
# -------------------------------------------------------------------------------
func _on_attacked(_unit: Unit, attacker: Unit) -> void:
	if state == State.HOME or state == State.VISIT:
		chase(attacker)

## Frappée, elle s'enfuit loin de qui l'a frappée, puis disparaît.
func chase(from: Node2D = null, by_hut: bool = false) -> void:
	if state == State.FLEE or state == State.ABSENT:
		return
	state = State.FLEE
	flee_left = FLEE_TIME
	chased_count += 1
	if witch != null and is_instance_valid(witch) and not witch.is_dead():
		var away: Vector2 = witch.position - (from.position if from != null else game._town_center.position)
		if away.length() < 1.0:
			away = Vector2(1.0, 0.0)
		witch.stop()
		witch.move_to(witch.position + away.normalized() * 600.0)
	chased.emit(by_hut)

## Sa hutte est cassée : elle s'en va.
func on_hut_lost(b: Building) -> void:
	if b != hut:
		return
	hut = null
	chase(b, true)

## Hors de vue : elle quitte la carte ; sa hutte, si elle tient encore,
## est abandonnée (en ruine) ; elle reviendra plus loin.
func _vanish() -> void:
	if witch != null and is_instance_valid(witch):
		witch.queue_free()
	witch = null
	if hut != null and is_instance_valid(hut) and not hut.is_ruined():
		var h: WitchHut = hut
		hut = null
		h.health.take_damage(h.health.hp)
	hut = null
	state = State.ABSENT
	absent_left = num("foret", "absence", 240.0)

# -------------------------------------------------------------------------------
# Sauvegarde
# -------------------------------------------------------------------------------
func to_dict() -> Dictionary:
	var d: Dictionary = {"etat": int(state), "absente": absent_left, "visite_dans": visit_in, "visite": visit_left,
		"distance": distance, "installee": settled_count, "chassee": chased_count}
	if hut != null and is_instance_valid(hut) and not hut.tiles.is_empty():
		d["hutte"] = [hut.tiles[0].x, hut.tiles[0].y]
		d["hutte_pv"] = hut.health.hp
	if witch != null and is_instance_valid(witch):
		d["p"] = [witch.position.x, witch.position.y]
		d["prenom"] = witch.first_name
	return d

## Une partie reprise : sa hutte et elle, là où elles étaient. Une fuite en
## cours se termine (elle est déjà partie).
func load_dict(d: Dictionary) -> void:
	if d.is_empty():
		return
	settled_count = int(d.get("installee", 0))
	chased_count = int(d.get("chassee", 0))
	distance = float(d.get("distance", 0.0))
	var s: State = int(d.get("etat", State.ABSENT)) as State
	var spot: Array = d.get("hutte", [])
	if (s == State.HOME or s == State.VISIT) and spot.size() == 2:
		var top := Vector2i(int(spot[0]), int(spot[1]))
		clearing(top)
		place(top)
		distance = float(d.get("distance", distance))
		hut.health.hp = minf(float(d.get("hutte_pv", hut.health.max_hp)), hut.health.max_hp)
		var p: Array = d.get("p", [])
		if p.size() == 2:
			witch.position = Vector2(float(p[0]), float(p[1]))
		witch.first_name = str(d.get("prenom", witch.first_name))
		visit_in = float(d.get("visite_dans", visit_in))
		if s == State.VISIT:
			start_visit()
			visit_left = float(d.get("visite", -1.0))
		return
	state = State.ABSENT
	absent_left = float(d.get("absente", absent_left)) if s == State.ABSENT else num("foret", "absence", 240.0)
