extends Node

class_name EnemyCamp

## Le camp ennemi (#80), deuxième étape de l'ennemi : le mode « Conquête ».
## Un camp de pillards, à l'autre bout de la carte, derrière une palissade :
## sa caserne forme les pillards, son écurie les chevaliers. Il n'a pas
## d'économie : ses attaques sortent à intervalles réguliers (calendrier de
## resources/camp_ennemi.cfg, selon la difficulté), et un bâtiment détruit ne
## forme plus sa classe. Quelques gardes le défendent ; la caserne remplace
## ceux qui tombent. Quand sa caserne et son écurie sont détruites, le camp
## est vaincu (signal fallen) : la partie est gagnée.
##
## Le camp est un camp comme les autres (Unit.Faction) : ses bâtiments sont
## ceux du catalogue, à la couleur de son camp. Aucune règle n'est écrite
## pour « l'ennemi » seul (#56).

## Une attaque est annoncée (annonce secondes avant son départ).
signal warned(index: int, composition: Dictionary)
## Une attaque sort du camp et marche sur la Maison commune.
signal launched(index: int, group: Array)
## Une attaque est repoussée : son dernier homme est tombé.
signal repelled(index: int)
## Une attaque part de son port (#230), vers cette plage.
signal sailed(index: int, group: Array, landing: Vector2)
## Son port est détruit : ses attaques viendront toutes à pied.
signal port_lost
## Un bâtiment de production du camp est détruit.
signal producer_lost(building: Building)
## Tous ses bâtiments de production sont détruits : le camp est vaincu.
signal fallen

const PATH: String = "res://resources/camp_ennemi.cfg"
const DEFAULT: String = "facile"
## Le camp, en tuiles : la palissade en fait le tour.
const SIZE: Vector2i = Vector2i(17, 13)
## Ses bâtiments de production (coin du haut de leur emprise, dans le camp).
const PRODUCERS: Array[Array] = [["caserne", Vector2i(2, 4)], ["ecurie", Vector2i(10, 4)]]
## Les portes : trois tuiles au milieu des côtés qui regardent le village.
const GATE_HALF: int = 1
## Le camp reste à quelques tuiles du bord de la carte.
const MAP_MARGIN: int = 3
## Les gardes regardent autour de leur poste toutes les secondes.
const GUARD_CHECK: float = 1.0
## Un garde à plus d'une tuile de son poste y retourne.
const POST_SLACK_TILES: float = 1.0

static var _cfg: ConfigFile = null

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Camp ennemi illisible (%s) : erreur %d" % [PATH, err])
	return _cfg

static func num(key: String, fallback: float) -> float:
	return float(cfg().get_value("general", key, fallback))

## Où poser le camp (coin du haut) : vers le coin de la carte le plus éloigné
## de la Maison commune, à `distance` mètres de son centre si la carte le
## permet.
static func site_for(tc: Vector2i, map_size: Vector2i) -> Vector2i:
	var far := Vector2i.ZERO
	for c: Vector2i in [Vector2i.ZERO, Vector2i(map_size.x - 1, 0), Vector2i(0, map_size.y - 1), map_size - Vector2i.ONE]:
		if Vector2(c - tc).length() > Vector2(far - tc).length():
			far = c
	var dir: Vector2 = Vector2(far - tc).normalized()
	var centre: Vector2 = Vector2(tc) + dir * Echelle.tiles(num("distance", 210.0))
	var top := Vector2i((centre - Vector2(SIZE) / 2.0).round())
	var lo := Vector2i.ONE * MAP_MARGIN
	var hi: Vector2i = map_size - SIZE - Vector2i.ONE * MAP_MARGIN
	return top.clamp(lo, Vector2i(maxi(lo.x, hi.x), maxi(lo.y, hi.y)))

## Le côté où s'ouvre chaque porte, vers le village : (±1, 0) et (0, ±1).
static func gate_sides(top: Vector2i, tc: Vector2i) -> Array[Vector2i]:
	var d: Vector2 = Vector2(tc) - (Vector2(top) + Vector2(SIZE - Vector2i.ONE) / 2.0)
	return [Vector2i(1 if d.x >= 0.0 else -1, 0), Vector2i(0, 1 if d.y >= 0.0 else -1)]

## Les tuiles de la palissade, coin du camp en (0, 0) : le tour du camp,
## sans les portes.
static func ring_tiles(sides: Array[Vector2i]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	@warning_ignore("integer_division")
	var mid := Vector2i(SIZE.x / 2, SIZE.y / 2)
	for x in SIZE.x:
		for y in SIZE.y:
			if x != 0 and y != 0 and x != SIZE.x - 1 and y != SIZE.y - 1:
				continue
			var gate: bool = false
			for s: Vector2i in sides:
				if s.x != 0 and x == (SIZE.x - 1 if s.x > 0 else 0) and absi(y - mid.y) <= GATE_HALF \
						and y != 0 and y != SIZE.y - 1:
					gate = true
				if s.y != 0 and y == (SIZE.y - 1 if s.y > 0 else 0) and absi(x - mid.x) <= GATE_HALF \
						and x != 0 and x != SIZE.x - 1:
					gate = true
			if not gate:
				out.append(Vector2i(x, y))
	return out

## Les postes des gardes, dans le camp : devant chaque porte d'abord, puis
## entre les bâtiments et dans les coins.
static func post_tiles(sides: Array[Vector2i]) -> Array[Vector2i]:
	@warning_ignore("integer_division")
	var mid := Vector2i(SIZE.x / 2, SIZE.y / 2)
	var out: Array[Vector2i] = []
	for s: Vector2i in sides:
		if s.x != 0:
			var x: int = SIZE.x - 2 if s.x > 0 else 1
			out.append(Vector2i(x, mid.y - 1))
			out.append(Vector2i(x, mid.y + 1))
		else:
			var y: int = SIZE.y - 2 if s.y > 0 else 1
			out.append(Vector2i(mid.x - 1, y))
			out.append(Vector2i(mid.x + 1, y))
	for t: Vector2i in [mid, Vector2i(mid.x, 2), Vector2i(mid.x, SIZE.y - 3), Vector2i(1, 2),
			Vector2i(SIZE.x - 2, SIZE.y - 3), Vector2i(SIZE.x - 2, 2), Vector2i(1, SIZE.y - 3)]:
		if not out.has(t):
			out.append(t)
	return out

## Les difficultés : les mêmes que celles des vagues (Waves).
static func section_of(difficulty: String) -> String:
	return difficulty if cfg().has_section(difficulty) else DEFAULT

## Une valeur de la section d'une difficulté.
static func value(difficulty: String, key: String, fallback: Variant) -> Variant:
	return cfg().get_value(section_of(difficulty), key, fallback)

## Les compositions des attaques d'une difficulté, dans l'ordre.
static func attacks_of(difficulty: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Variant in value(difficulty, "attaques", []):
		var comp: Dictionary = {}
		for k: Variant in (c as Dictionary):
			comp[str(k)] = int((c as Dictionary)[k])
		out.append(comp)
	return out

var game: Node2D = null
var faction: int = Unit.Faction.ENEMY
var difficulty: String = DEFAULT
## Coin du haut du camp, en tuiles.
var top: Vector2i = Vector2i.ZERO
var sides: Array[Vector2i] = []
## Ses bâtiments de production (caserne, écurie) et sa palissade.
var producers: Array[Building] = []
var palisade: Array[Building] = []
## Les maisons de la ville ennemie (mode Histoire) : un décor, qu'on peut
## abattre ou laisser debout.
var houses: Array[Building] = []
## Son port (#230), sur la côte, loin du village et du camp : une partie de
## ses attaques en part en barque. Null : pas de place, ou retiré.
var port: Port = null
## Les attaques qui partent du port, par leur rang (0 = la première).
var by_sea: Array[int] = []
var _sea_rng := RandomNumberGenerator.new()
## Les gardes vivants et leur poste (Human → Vector2).
var guards: Dictionary = {}
var guards_wanted: int = 0
var posts: Array[Vector2] = []
## Secondes de jeu écoulées (la vitesse de jeu les accélère, #57).
var elapsed: float = 0.0
## La prochaine attaque à sortir (0 = la première).
var next: int = 0
var _warned: int = -1
var first: float = 600.0
var interval: float = 300.0
var compositions: Array[Dictionary] = []
## Les hommes encore debout de chaque attaque sortie.
var _alive: Dictionary = {}
var repelled_count: int = 0
## Attaques sorties du camp depuis le début.
var launched_count: int = 0
var finished: bool = false
var _guard_timer: float = 0.0
## Secondes avant la relève d'un garde tombé (négatif : personne à relever).
var relief_left: float = -1.0

func setup(g: Node2D, diff: String, camp_top: Vector2i, tc_tile: Vector2i) -> void:
	game = g
	difficulty = section_of(diff)
	top = camp_top
	sides = gate_sides(top, tc_tile)
	first = float(value(difficulty, "premiere", 600.0))
	interval = float(value(difficulty, "intervalle", 300.0))
	guards_wanted = int(value(difficulty, "gardes", 3))
	compositions = attacks_of(difficulty)
	by_sea = Waves.sea_ranks(value(difficulty, "mer", []))
	_sea_rng.seed = hash(str(game.map_seed) + ":port ennemi")

## Pose le camp sur la carte : ses bâtiments, terminés, sa palissade, et
## ses gardes à leur poste.
func build() -> void:
	game.clear_area(top - Vector2i.ONE, SIZE + Vector2i(2, 2))
	for p: Array in PRODUCERS:
		var b: Building = game.add_camp_building(str(p[0]), top + (p[1] as Vector2i), faction)
		b.destroyed.connect(_on_producer_destroyed.bind(b))
		producers.append(b)
	var ring: Array[Vector2i] = ring_tiles(sides)
	var lookup: Dictionary = {}
	for t: Vector2i in ring:
		lookup[t] = true
	for t: Vector2i in ring:
		palisade.append(game.add_camp_building("palissade", top + t, faction, Palisade.links_of(t, lookup)))
	for t: Variant in value(difficulty, "maisons", []):
		houses.append(game.add_camp_building("maison", top + Vector2i(int(t[0]), int(t[1])), faction, 3, "pierre"))
	posts.clear()
	for t: Vector2i in post_tiles(sides):
		var w: Vector2i = top + t
		posts.append(game._tile_to_screen(w.x, w.y))
	for i in guards_wanted:
		_add_guard(posts[i % posts.size()], posts[i % posts.size()])
	_build_port()

# --- Le port (#230) --------------------------------------------------------------
## Pose le port sur la mer : la place la plus proche du camp, assez loin du
## village. Le camp n'est jamais au bord de la mer (MapGen._sea_sides) : son
## port est un avant-poste sur la côte.
func _build_port() -> void:
	if game.plan == null or game.plan.sea_side < 0 or game._town_center == null or by_sea.is_empty():
		return
	var shore: PackedByteArray = game.plan.shore_distances(1)
	var half: float = (BuildingCatalog.footprint_tiles("chantier_naval") - 1) / 2.0
	var village: Vector2 = game._town_center.position
	var spots: Array[Array] = []
	for y in range(1, game.MAP_H - 4):
		for x in range(1, game.MAP_W - 4):
			var t := Vector2i(x, y)
			if shore[game.plan.index(t + Vector2i(1, 1))] != 1:
				continue
			var p: Vector2 = IsoUtils.tile_to_screen(x + half, y + half)
			if game.plan.on_island(t) or Echelle.ground_distance(p, village) < num("port_distance", 110.0):
				continue
			spots.append([Echelle.ground_distance(p, centre()), t, p])
	spots.sort()
	for s: Array in spots:
		var side: Vector2i = game.marine.site_side("chantier_naval", s[1])
		if side == Vector2i.ZERO:
			continue
		var quay: Vector2 = game.marine.quay_point(s[1], BuildingCatalog.footprint_tiles("chantier_naval"), side)
		if game.path_grid.sundered(s[2], village) or not game.marine.is_at_sea(quay):
			continue
		port = game.add_camp_building("chantier_naval", s[1], faction) as Port
		port.destroyed.connect(func() -> void: port_lost.emit())
		return

func has_port() -> bool:
	return port != null and is_instance_valid(port) and port.is_open() and port.quay != Vector2.INF

## Vrai si l'attaque i partira du port.
func goes_by_sea(i: int) -> bool:
	if not has_port() or by_sea.is_empty():
		return false
	var last: int = by_sea[-1]
	return by_sea.has(i) if i <= last else (i - last) % 2 == 0

## Une partie enregistrée avant ce port : la carte reste comme elle était.
func remove_port() -> void:
	if port == null or not is_instance_valid(port):
		return
	game._unregister_building(port)
	port.queue_free()
	port = null

func _process(delta: float) -> void:
	if finished or game == null:
		return
	elapsed += delta
	tick()
	_guard_timer -= delta
	if _guard_timer <= 0.0:
		_guard_timer = GUARD_CHECK
		watch_guards()
	if relief_left >= 0.0:
		relief_left -= delta
		if relief_left < 0.0:
			_relieve()

# --- Les attaques ----------------------------------------------------------------
## Secondes de jeu, depuis le début, avant la sortie de l'attaque i.
func time_of(i: int) -> float:
	return first + interval * float(i)

## Qui compose l'attaque i : la dernière composition revient ensuite.
func composition(i: int) -> Dictionary:
	if compositions.is_empty():
		return {}
	return compositions[clampi(i, 0, compositions.size() - 1)]

## Ce qui sortira vraiment : sans les classes dont le bâtiment est détruit.
func ready_composition(i: int) -> Dictionary:
	var out: Dictionary = {}
	var comp: Dictionary = composition(i)
	for k: String in comp:
		if producer_for(k) != null:
			out[k] = comp[k]
	return out

static func warning() -> float:
	return num("annonce", 60.0)

## Le bâtiment debout qui forme cette classe, ou null.
func producer_for(class_id: String) -> Building:
	var type: String = str((cfg().get_value("general", "production", {}) as Dictionary).get(class_id, ""))
	for b: Building in producers:
		if is_instance_valid(b) and b.type_id == type and not b.is_ruined():
			return b
	return null

## Ce que ce bâtiment forme pour le camp, en mots : « pillards ». Une classe
## qu'aucune attaque de cette difficulté n'envoie n'est pas annoncée (les
## archers en Facile, #248).
func forms_text(b: Building, link: String = " et ") -> String:
	var names: Array[String] = []
	var table: Dictionary = cfg().get_value("general", "production", {})
	for k: Variant in table:
		if str(table[k]) == b.type_id and compositions.any(func(c: Dictionary) -> bool: return int(c.get(str(k), 0)) > 0):
			names.append(str(UnitStats.class_sheet(str(k)).get("nom", k)).to_lower() + "s")
	return link.join(names)

## Les bâtiments de production encore debout.
func producers_left() -> int:
	var n: int = 0
	for b: Building in producers:
		if is_instance_valid(b) and not b.is_ruined():
			n += 1
	return n

## Annonce et lance les attaques dont l'heure est venue.
func tick() -> void:
	if finished:
		return
	while elapsed >= time_of(_warned + 1) - warning():
		_warned += 1
		warned.emit(_warned, ready_composition(_warned))
	while elapsed >= time_of(next):
		_launch(next)
		next += 1

## Avance le temps jusqu'à l'annonce, puis jusqu'au départ, de la
## prochaine attaque (touche de mise au point F10 et tests).
func skip_to_next() -> void:
	if finished:
		return
	if _warned < next:
		elapsed = maxf(elapsed, time_of(next) - warning())
	else:
		elapsed = maxf(elapsed, time_of(next))
	tick()

## Secondes avant la sortie de la prochaine attaque.
func time_to_next() -> float:
	return time_of(next) - elapsed

## Les attaquants encore debout, toutes attaques confondues (pas les gardes).
func attackers_left() -> int:
	var n: int = 0
	for i: int in _alive:
		n += (_alive[i] as Array).size()
	return n

func is_attack_alive(i: int) -> bool:
	return _alive.has(i)

func _launch(i: int) -> void:
	var group: Array = []
	var tc: Node2D = game._town_center
	var comp: Dictionary = ready_composition(i)
	if goes_by_sea(i) and not comp.is_empty():
		var landing: Vector2 = SeaRaid.find_landing(game, _sea_rng)
		if landing != Vector2.INF:
			group.assign(SeaRaid.launch(game, comp, port.quay, landing, faction))
			for u: Human in group:
				u.died.connect(_on_attacker_died.bind(i, u))
			_alive[i] = group
			launched_count += 1
			sailed.emit(i, group, landing)
			return
	# les plus rapides devant, les archers derrière
	for class_id: String in ["chevalier", "soldat", "pillard", "archer"]:
		var from: Building = producer_for(class_id)
		for n in int(comp.get(class_id, 0)):
			var u: Human = _spawn_from(from, class_id)
			if u == null:
				continue
			u.died.connect(_on_attacker_died.bind(i, u))
			if tc != null:
				u.raid(tc.position)
			group.append(u)
	if group.is_empty():
		return
	_alive[i] = group
	launched_count += 1
	launched.emit(i, group)

## Un homme qui sort de ce bâtiment, par devant.
func _spawn_from(b: Building, class_id: String) -> Human:
	if b == null or not is_instance_valid(b):
		return null
	return game.spawn_foe(class_id, _door(b), faction)

## La sortie de ce bâtiment : une case libre devant lui.
func _door(b: Building) -> Vector2:
	var t: Vector2i = game.spawn_tile(b)
	var pos: Vector2 = game._tile_to_screen(t.x, t.y)
	var grid: PathGrid = game.path_grid
	if grid != null:
		var c: Vector2i = grid.nearest_free(PathGrid.cell_of(pos))
		if grid.in_bounds(c):
			pos = PathGrid.cell_center(c)
	return pos

func _on_attacker_died(_unit: Unit, i: int, u: Human) -> void:
	if not _alive.has(i):
		return
	(_alive[i] as Array).erase(u)
	if (_alive[i] as Array).is_empty():
		_alive.erase(i)
		repelled_count += 1
		repelled.emit(i)

# --- Les gardes ------------------------------------------------------------------
## Un garde (un pillard, vigilant) posté à `post`, qui apparaît à `at`.
func _add_guard(at: Vector2, post: Vector2) -> Human:
	var g: Human = game.spawn_foe("pillard", at, faction)
	guards[g] = post
	g.died.connect(_on_guard_died.bind(g))
	if at.distance_to(post) > 1.0:
		g.move_to(post)
	return g

func _on_guard_died(_unit: Unit, g: Human) -> void:
	guards.erase(g)
	if relief_left < 0.0 and producer_for("pillard") != null:
		relief_left = num("releve", 90.0)

## Le premier poste sans garde.
func free_post() -> Vector2:
	for p: Vector2 in posts:
		if not guards.values().has(p):
			return p
	return posts[0] if not posts.is_empty() else Vector2.ZERO

## La caserne envoie un nouveau garde au poste vide ; s'il en manque encore,
## la relève suivante est lancée.
func _relieve() -> void:
	relief_left = -1.0
	var barracks: Building = producer_for("pillard")
	if barracks == null or guards.size() >= guards_wanted:
		return
	_add_guard(_door(barracks), free_post())
	if guards.size() < guards_wanted:
		relief_left = num("releve", 90.0)

## Les gardes restent près de leur poste : un garde arrêté loin de son
## poste, ou qui poursuit un ennemi au-delà de la laisse, y retourne.
func watch_guards() -> void:
	var leash: float = num("laisse", 24.0)
	for g: Human in guards.keys():
		if not is_instance_valid(g) or g.is_dead():
			guards.erase(g)
			continue
		var post: Vector2 = guards[g]
		var away: float = Echelle.ground_distance(g.position, post)
		if g.is_idle() and away > Echelle.metres(POST_SLACK_TILES):
			g.move_to(post)
		elif g.get_attack_target() != null and away > leash:
			g.move_to(post)

# --- Les bâtiments ---------------------------------------------------------------
func _on_producer_destroyed(b: Building) -> void:
	producer_lost.emit(b)
	if producers_left() == 0 and not finished:
		finished = true
		relief_left = -1.0
		fallen.emit()

## Les tuiles du camp (palissade comprise), pour la mini-carte et les tests.
func contains_tile(t: Vector2i) -> bool:
	return t.x >= top.x and t.y >= top.y and t.x < top.x + SIZE.x and t.y < top.y + SIZE.y

## Le centre du camp, à l'écran.
func centre() -> Vector2:
	var c: Vector2 = Vector2(top) + Vector2(SIZE - Vector2i.ONE) / 2.0
	return IsoUtils.tile_to_screen(c.x, c.y)
