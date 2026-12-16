extends RefCounted

class_name MapGen

## La génération de la grande carte (#132). À partir d'une graine, elle
## dessine un paysage : massifs de forêt (bruit), trouées et clairières,
## petits bosquets dans les prés, collines, groupes de rochers d'or et de
## pierre, et un départ équitable autour du Town Center. Une même graine
## donne toujours la même carte.
##
## Elle ne pose rien dans la scène : elle remplit un plan (sols, arbres,
## rochers) que la partie lit ensuite. Le plan se teste donc sans jouer.
## Réglages : resources/carte.cfg (Carte).

## Le sol de chaque tuile. L'eau (#73) a déjà sa valeur, sans être posée.
enum Ground { GRASS, FOREST, HILL, WATER }

## Ce qui occupe une tuile du plan.
enum Thing { NONE, TREE, GOLD, STONE, RESERVED }

var width: int = 0
var height: int = 0
var seed_value: int = 0
var tc_tile: Vector2i = Vector2i.ZERO
## Côté de l'emprise du Town Center, en tuiles (elle est réservée), et son
## demi-côté.
var tc_size: int = 6
var tc_half: int = 3
var ground := PackedByteArray()
var things := PackedByteArray()
## Arbres : la taille et l'espèce de chaque tuile boisée.
var tree_size: Dictionary = {}
var tree_species: Dictionary = {}
## Statistiques du dernier tirage (tests, mesure).
var carved: int = 0
var filled: int = 0

var _rng := RandomNumberGenerator.new()

## Un plan pour cette graine. `tc_footprint` : côté de l'emprise du Town
## Center, en tuiles.
func generate(map_w: int, map_h: int, map_seed: int, tc_footprint: int = 6) -> void:
	width = map_w
	height = map_h
	seed_value = map_seed
	_rng.seed = map_seed
	tc_size = tc_footprint
	@warning_ignore("integer_division")
	tc_half = tc_footprint / 2
	ground.resize(width * height)
	ground.fill(Ground.GRASS)
	things.resize(width * height)
	things.fill(Thing.NONE)
	tree_size.clear()
	tree_species.clear()
	_place_town_center()
	_paint_hills()
	_paint_forests()
	_scatter_groves()
	_place_water()
	_place_deposits()
	_fair_start()
	_connect()

# --- Outils --------------------------------------------------------------------
func index(t: Vector2i) -> int:
	return t.y * width + t.x

func in_bounds(t: Vector2i) -> bool:
	return t.x >= 0 and t.y >= 0 and t.x < width and t.y < height

func ground_at(t: Vector2i) -> int:
	return ground[index(t)] if in_bounds(t) else Ground.GRASS

func thing_at(t: Vector2i) -> int:
	return things[index(t)] if in_bounds(t) else Thing.RESERVED

## Distance au centre du Town Center, en tuiles (au sol).
func tc_distance(t: Vector2i) -> float:
	return Vector2(t - tc_tile).length()

## Coin du haut de l'emprise du Town Center (comme game.tc_origin()).
func tc_origin() -> Vector2i:
	@warning_ignore("integer_division")
	return tc_tile - Vector2i.ONE * ((tc_size - 1) / 2)

## Vrai si un personnage passe par là (rien n'y pousse, sauf l'emprise du
## Town Center, d'où l'on part).
func walkable(t: Vector2i) -> bool:
	if not in_bounds(t):
		return false
	var k: int = things[index(t)]
	return k == Thing.NONE or k == Thing.RESERVED

func _noise(frequency_tiles: float, salt: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.seed = seed_value + salt
	n.frequency = 1.0 / maxf(1.0, frequency_tiles)
	n.fractal_type = FastNoiseLite.FRACTAL_FBM
	n.fractal_octaves = 3
	return n

## Le seuil au-dessus duquel une part `share` des tuiles tombe (quantile).
func _threshold(values: PackedFloat32Array, share: float) -> float:
	if share <= 0.0:
		return INF
	var sorted: PackedFloat32Array = values.duplicate()
	sorted.sort()
	var i: int = clampi(int(float(sorted.size()) * (1.0 - share)), 0, sorted.size() - 1)
	return sorted[i]

func _field(n: FastNoiseLite) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(width * height)
	for y in height:
		for x in width:
			out[y * width + x] = n.get_noise_2d(x, y)
	return out

# --- Étapes --------------------------------------------------------------------
## Le Town Center, tiré au hasard dans le milieu de la carte.
func _place_town_center() -> void:
	var share: float = clampf(Carte.num("carte", "centre", 0.4), 0.0, 1.0)
	var margin := Vector2(width, height) * (1.0 - share) * 0.5
	var lo := Vector2i(maxi(tc_half + 2, int(margin.x)), maxi(tc_half + 2, int(margin.y)))
	var hi := Vector2i(mini(width - tc_half - 3, int(width - margin.x)), mini(height - tc_half - 3, int(height - margin.y)))
	tc_tile = Vector2i(_rng.randi_range(lo.x, maxi(lo.x, hi.x)), _rng.randi_range(lo.y, maxi(lo.y, hi.y)))
	for dx in tc_size:
		for dy in tc_size:
			var t: Vector2i = tc_origin() + Vector2i(dx, dy)
			if in_bounds(t):
				things[index(t)] = Thing.RESERVED

func _paint_hills() -> void:
	var f: PackedFloat32Array = _field(_noise(Carte.num("collines", "echelle", 34.0), 11))
	var cut: float = _threshold(f, Carte.num("collines", "part", 0.12))
	for i in f.size():
		if f[i] >= cut:
			ground[i] = Ground.HILL

## Massifs de forêt : là où le bruit dépasse le seuil ; des trouées tirées
## au hasard et des clairières (un second bruit) laissent passer.
func _paint_forests() -> void:
	var f: PackedFloat32Array = _field(_noise(Carte.num("foret", "echelle", 26.0), 23))
	var cut: float = _threshold(f, Carte.num("foret", "couverture", 0.27))
	var clear: PackedFloat32Array = _field(_noise(Carte.num("foret", "echelle", 26.0) * 0.35, 37))
	var clear_cut: float = _threshold(clear, Carte.num("foret", "clairieres", 0.1))
	var density: float = Carte.num("foret", "densite", 0.82)
	for y in height:
		for x in width:
			var i: int = y * width + x
			if f[i] < cut:
				continue
			ground[i] = Ground.FOREST
			if clear[i] >= clear_cut or _rng.randf() > density:
				continue  # clairière ou trouée
			_plant(Vector2i(x, y))

## Petits bosquets dans les prés.
func _scatter_groves() -> void:
	var count: int = roundi(Carte.num("foret", "bosquets", 25.0) * float(width * height) / 10000.0)
	var lo: int = Carte.whole("foret", "bosquet_min", 3)
	var hi: int = Carte.whole("foret", "bosquet_max", 8)
	for g in count:
		var c := Vector2i(_rng.randi_range(0, width - 1), _rng.randi_range(0, height - 1))
		_grow_cluster(c, _rng.randi_range(lo, hi), Thing.TREE)

## Préparé pour l'eau (#73) : rien n'est posé tant que la part est nulle.
func _place_water() -> void:
	if Carte.num("eau", "part", 0.0) <= 0.0:
		return
	push_warning("L'eau (#73) n'est pas encore jouable : carte.cfg [eau] part ignorée")

## Groupes de rochers d'or et de pierre ; la pierre préfère les collines.
func _place_deposits() -> void:
	var area: float = float(width * height) / 10000.0
	for kind: int in [Thing.GOLD, Thing.STONE]:
		var key: String = "or" if kind == Thing.GOLD else "pierre"
		var n: int = maxi(1, roundi(Carte.num("gisements", key, 3.0) * area))
		for g in n:
			var c: Vector2i = _deposit_spot(kind == Thing.STONE)
			if c.x >= 0:
				_grow_cluster(c, _rng.randi_range(Carte.whole("gisements", "rochers_min", 4),
					Carte.whole("gisements", "rochers_max", 7)), kind)

func _deposit_spot(prefer_hill: bool) -> Vector2i:
	var fallback := Vector2i(-1, -1)
	for attempt in 60:
		var t := Vector2i(_rng.randi_range(2, width - 3), _rng.randi_range(2, height - 3))
		if things[index(t)] != Thing.NONE or ground[index(t)] == Ground.FOREST:
			continue
		if tc_distance(t) < Carte.num("depart", "zone_libre", 7.0) + 4.0:
			continue
		if not prefer_hill or ground[index(t)] == Ground.HILL:
			return t
		if fallback.x < 0:
			fallback = t
	return fallback

## Un départ équitable : rien près du Town Center ; un bois, un groupe d'or
## et un groupe de pierre à distance raisonnable, quoi qu'ait tiré le bruit.
func _fair_start() -> void:
	var free_r: float = Carte.num("depart", "zone_libre", 7.0)
	for y in range(tc_tile.y - ceili(free_r) - 1, tc_tile.y + ceili(free_r) + 2):
		for x in range(tc_tile.x - ceili(free_r) - 1, tc_tile.x + ceili(free_r) + 2):
			var t := Vector2i(x, y)
			if in_bounds(t) and tc_distance(t) <= free_r and things[index(t)] != Thing.RESERVED:
				_clear(t)
	var wood_lo: float = Carte.num("depart", "bois_min", 9.0)
	var wood_hi: float = Carte.num("depart", "bois_max", 15.0)
	var want: int = Carte.whole("depart", "bois_arbres", 14)
	if count_near(Thing.TREE, wood_lo, wood_hi) < want:
		_grow_cluster(_ring_spot(wood_lo + 1.0, wood_hi - 1.0), want, Thing.TREE)
	var dep_lo: float = Carte.num("depart", "gisement_min", 12.0)
	var dep_hi: float = Carte.num("depart", "gisement_max", 20.0)
	for kind: int in [Thing.GOLD, Thing.STONE]:
		if count_near(kind, dep_lo, dep_hi) < Carte.whole("gisements", "rochers_min", 4):
			_grow_cluster(_ring_spot(dep_lo + 1.0, dep_hi - 1.0), Carte.whole("gisements", "rochers_min", 4) + 1, kind)

## Combien de tuiles de ce genre entre lo et hi tuiles du Town Center.
func count_near(kind: int, lo: float, hi: float) -> int:
	var n: int = 0
	for y in range(tc_tile.y - ceili(hi), tc_tile.y + ceili(hi) + 1):
		for x in range(tc_tile.x - ceili(hi), tc_tile.x + ceili(hi) + 1):
			var t := Vector2i(x, y)
			if in_bounds(t) and things[index(t)] == kind:
				var d: float = tc_distance(t)
				if d >= lo and d <= hi:
					n += 1
	return n

## Une tuile libre à une distance du Town Center comprise entre lo et hi.
func _ring_spot(lo: float, hi: float) -> Vector2i:
	for attempt in 200:
		var a: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(lo, hi)
		var t: Vector2i = tc_tile + Vector2i(roundi(cos(a) * r), roundi(sin(a) * r))
		if in_bounds(t) and things[index(t)] == Thing.NONE:
			return t
	return tc_tile + Vector2i(roundi(lo), 0)

## Un amas de `n` tuiles qui se touchent, autour de c.
func _grow_cluster(c: Vector2i, n: int, kind: int) -> void:
	if not in_bounds(c):
		return
	var free_r: float = Carte.num("depart", "zone_libre", 7.0)
	var open: Array[Vector2i] = [c]
	var placed: int = 0
	var tries: int = 0
	while placed < n and not open.is_empty() and tries < n * 12:
		tries += 1
		var i: int = _rng.randi() % open.size()
		var t: Vector2i = open[i]
		open.remove_at(i)
		if not in_bounds(t) or things[index(t)] != Thing.NONE or tc_distance(t) <= free_r:
			continue
		if kind == Thing.TREE:
			_plant(t)
		else:
			things[index(t)] = kind
		placed += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			open.append(t + d)

func _plant(t: Vector2i) -> void:
	things[index(t)] = Thing.TREE
	tree_size[t] = TreeSizes.pick(_rng)
	tree_species[t] = _species_for(t)

## Les espèces se regroupent (#136) : chaque coin de 8 × 8 tuiles a son
## espèce ; un arbre la prend 7 fois sur 10, sinon une espèce au hasard.
func _species_for(t: Vector2i) -> String:
	var region := RandomNumberGenerator.new()
	region.seed = hash(Vector3i(seed_value, t.x / 8, t.y / 8))
	var local: String = TreeSizes.pick_species(region)
	return local if _rng.randf() < 0.7 else TreeSizes.pick_species(_rng)

func _clear(t: Vector2i) -> void:
	things[index(t)] = Thing.NONE
	tree_size.erase(t)
	tree_species.erase(t)

# --- Tout est relié --------------------------------------------------------------
## Chaque pré, chaque clairière doit être joignable depuis le Town Center :
## une petite poche fermée se remplit d'arbres, une grande s'ouvre par un
## passage taillé tout droit vers le village.
const POCKET_FILL: int = 6

func _connect() -> void:
	carved = 0
	filled = 0
	var reached: PackedByteArray = reach_from_tc()
	# toutes les poches d'un seul passage, puis chacune à son tour
	var pockets: Array = []
	var seen := PackedByteArray()
	seen.resize(width * height)
	seen.fill(0)
	for y in height:
		for x in width:
			var t := Vector2i(x, y)
			var i: int = index(t)
			if reached[i] == 0 and seen[i] == 0 and walkable(t):
				var pocket: Array[Vector2i] = _flood(t)
				for k: Vector2i in pocket:
					seen[index(k)] = 1
				pockets.append(pocket)
	for pocket: Array[Vector2i] in pockets:
		if reached[index(pocket[0])] == 1:
			continue  # reliée en taillant le passage d'une autre poche
		if pocket.size() <= POCKET_FILL:
			for t: Vector2i in pocket:
				_plant(t)
			filled += pocket.size()
		else:
			var opened: Array[Vector2i] = _carve_from(pocket[0], reached)
			_spread_reach(opened, reached)

## Les tuiles libres que l'on rejoint maintenant depuis `starts` deviennent
## joignables (un passage vient d'être taillé).
func _spread_reach(starts: Array[Vector2i], reached: PackedByteArray) -> void:
	var queue: Array[Vector2i] = []
	for t: Vector2i in starts:
		if in_bounds(t) and walkable(t) and reached[index(t)] == 0:
			reached[index(t)] = 1
			queue.append(t)
	var head: int = 0
	while head < queue.size():
		var t: Vector2i = queue[head]
		head += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var k: Vector2i = t + d
			if in_bounds(k) and reached[index(k)] == 0 and walkable(k):
				reached[index(k)] = 1
				queue.append(k)

## Les tuiles joignables depuis le Town Center (1), à quatre voisins.
func reach_from_tc() -> PackedByteArray:
	var seen := PackedByteArray()
	seen.resize(width * height)
	seen.fill(0)
	var queue: Array[Vector2i] = [tc_tile]
	seen[index(tc_tile)] = 1
	var head: int = 0
	while head < queue.size():
		var t: Vector2i = queue[head]
		head += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var k: Vector2i = t + d
			if in_bounds(k) and seen[index(k)] == 0 and walkable(k):
				seen[index(k)] = 1
				queue.append(k)
	return seen

func _flood(start: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = [start]
	var seen: Dictionary = {start: true}
	var head: int = 0
	while head < out.size():
		var t: Vector2i = out[head]
		head += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var k: Vector2i = t + d
			if in_bounds(k) and not seen.has(k) and walkable(k):
				seen[k] = true
				out.append(k)
	return out

## Taille un passage tout droit de `from` vers le Town Center, jusqu'à la
## première tuile déjà joignable.
func _carve_from(from: Vector2i, reached: PackedByteArray) -> Array[Vector2i]:
	var opened: Array[Vector2i] = [from]
	var to: Vector2 = Vector2(tc_tile)
	var p: Vector2 = Vector2(from)
	var steps: int = maxi(1, ceili(p.distance_to(to)) * 2)
	var prev: Vector2i = from
	for k in steps + 1:
		var t: Vector2i = Vector2i(p.lerp(to, float(k) / steps).round())
		# pas de diagonale : on taille aussi la tuile du coin
		if t.x != prev.x and t.y != prev.y:
			_open(Vector2i(t.x, prev.y))
			opened.append(Vector2i(t.x, prev.y))
		_open(t)
		opened.append(t)
		prev = t
		if reached[index(t)] == 1:
			break
	return opened

func _open(t: Vector2i) -> void:
	if in_bounds(t) and not walkable(t):
		_clear(t)
		carved += 1

# --- Lecture ---------------------------------------------------------------------
## Le nombre de tuiles de ce genre sur toute la carte.
func count(kind: int) -> int:
	var n: int = 0
	for k: int in things:
		if k == kind:
			n += 1
	return n

## Une image d'un pixel par tuile pour le shader du sol : rouge = forêt,
## vert = colline, bleu = eau.
func ground_image() -> Image:
	var img := Image.create(width, height, false, Image.FORMAT_RGB8)
	for y in height:
		for x in width:
			match ground[y * width + x]:
				Ground.FOREST:
					img.set_pixel(x, y, Color(1, 0, 0))
				Ground.HILL:
					img.set_pixel(x, y, Color(0, 1, 0))
				Ground.WATER:
					img.set_pixel(x, y, Color(0, 0, 1))
				_:
					img.set_pixel(x, y, Color(0, 0, 0))
	return img
