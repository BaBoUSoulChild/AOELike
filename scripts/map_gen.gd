extends RefCounted

class_name MapGen

## La génération de la grande carte (#132). À partir d'une graine, elle
## dessine un paysage : massifs de forêt (bruit), trouées et clairières,
## petits bosquets dans les prés, collines, groupes de rochers d'or et de
## pierre, et un départ équitable autour de la Maison commune. Une même graine
## donne toujours la même carte.
##
## Elle ne pose rien dans la scène : elle remplit un plan (sols, arbres,
## rochers) que la partie lit ensuite. Le plan se teste donc sans jouer.
## Réglages : resources/carte.cfg (Carte).

## Le sol de chaque tuile.
enum Ground { GRASS, FOREST, HILL, WATER }

## Ce qui occupe une tuile du plan.
## CAVE : l'emprise d'une grotte (#133). WATER : la mer ou un lac (#73) ;
## personne n'y passe, rien n'y pousse.
enum Thing { NONE, TREE, GOLD, STONE, RESERVED, CAVE, WATER, METAL }

var width: int = 0
var height: int = 0
var seed_value: int = 0
var tc_tile: Vector2i = Vector2i.ZERO
## Côté de l'emprise de la Maison commune, en tuiles (elle est réservée), et son
## demi-côté.
var tc_size: int = 6
var tc_half: int = 3
var ground := PackedByteArray()
var things := PackedByteArray()
## Arbres : la taille et l'espèce de chaque tuile boisée.
var tree_size: Dictionary = {}
var tree_species: Dictionary = {}
## Les grottes (#133) : le coin du haut de chaque emprise.
var caves: Array[Vector2i] = []
## Le camp ennemi de la Conquête (#80) : le coin du haut de sa place
## réservée, (-1, -1) s'il n'y en a pas, et sa taille.
var camp_top: Vector2i = Vector2i(-1, -1)
var camp_size: Vector2i = Vector2i.ZERO
## L'eau (#73, décision 90) : le bord de la mer (0 : x = 0, 1 : y = 0,
## 2 : x = largeur - 1, 3 : y = hauteur - 1 ; -1 : pas de mer) et le centre
## de chaque lac.
var sea_side: int = -1
var lakes: Array[Vector2i] = []
## Les îlots au large (#228) : le centre et le rayon de chacun, et leurs
## tuiles (tuile -> rang de l'îlot).
var islands: Array[Vector2i] = []
var island_radius: Array[int] = []
var island_tiles: Dictionary = {}
## Combien d'îlots poser (-1 : le réglage). Une partie enregistrée avant les
## îlots retrouve sa carte sans eux.
var islands_wanted: int = -1
## La part de la carte que prend la mer, depuis son bord (-1 : le réglage) :
## un lieu du mode Histoire peut être un port, tout près de l'eau (#270).
var sea_share: float = -1.0
## Tuiles dégagées autour du camp : derrière et sur les côtés, devant (vers
## le bas de l'écran), et la bande devant lui sans grand arbre.
const CAMP_MARGIN: int = 2
const CAMP_FRONT: int = 4
const CAMP_NARROW: int = 10
## Statistiques du dernier tirage (tests, mesure).
var carved: int = 0
var filled: int = 0

var _rng := RandomNumberGenerator.new()

## Un plan pour cette graine. `tc_footprint` : côté de l'emprise du Town
## Center, en tuiles. `camp` : la taille du camp ennemi à réserver (#80), ou
## zéro.
func generate(map_w: int, map_h: int, map_seed: int, tc_footprint: int = 6, camp: Vector2i = Vector2i.ZERO) -> void:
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
	caves.clear()
	lakes.clear()
	islands.clear()
	island_radius.clear()
	island_tiles.clear()
	sea_side = -1
	camp_size = camp
	camp_top = Vector2i(-1, -1)
	_place_town_center()
	_paint_hills()
	_paint_forests()
	_scatter_groves()
	_reserve_camp()
	_place_water()
	_place_deposits()
	_place_caves()
	_fair_start()
	_narrow_start_trees()
	_connect()
	_link_caves()

# --- Outils --------------------------------------------------------------------
func index(t: Vector2i) -> int:
	return t.y * width + t.x

func in_bounds(t: Vector2i) -> bool:
	return t.x >= 0 and t.y >= 0 and t.x < width and t.y < height

func ground_at(t: Vector2i) -> int:
	return ground[index(t)] if in_bounds(t) else Ground.GRASS

func thing_at(t: Vector2i) -> int:
	return things[index(t)] if in_bounds(t) else Thing.RESERVED

## Distance au centre de la Maison commune, en tuiles (au sol).
func tc_distance(t: Vector2i) -> float:
	return Vector2(t - tc_tile).length()

## Coin du haut de l'emprise de la Maison commune (comme game.tc_origin()).
func tc_origin() -> Vector2i:
	@warning_ignore("integer_division")
	return tc_tile - Vector2i.ONE * ((tc_size - 1) / 2)

## Vrai si un personnage passe par là (rien n'y pousse, sauf l'emprise du
## Maison commune, d'où l'on part).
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
## La Maison commune, tiré au hasard dans le milieu de la carte.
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

# --- L'eau (#73) ----------------------------------------------------------------
## La mer sur un bord et quelques lacs (décision 90 du PO). Un tirage à part :
## l'eau ne change pas le tirage des forêts et des collines. Ce qui poussait
## là est noyé.
func _place_water() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(seed_value) + ":eau")
	if Carte.num("eau", "mer", 1.0) > 0.0:
		_place_sea()
	_place_lakes(rng)

## Les bords que la mer peut prendre : tous, sauf ceux qui touchent le coin
## du camp ennemi (#80).
func _sea_sides() -> Array[int]:
	var out: Array[int] = [0, 1, 2, 3]
	if camp_size == Vector2i.ZERO:
		return out
	var far: Vector2 = Vector2(camp_top) + Vector2(camp_size) / 2.0
	out.erase(0 if far.x < width / 2.0 else 2)
	out.erase(1 if far.y < height / 2.0 else 3)
	return out

## La distance d'une tuile à ce bord, et sa place le long de ce bord.
func edge_distance(t: Vector2i, side: int) -> int:
	match side:
		0: return t.x
		1: return t.y
		2: return width - 1 - t.x
		_: return height - 1 - t.y

## La profondeur de la mer à cet endroit du bord, en tuiles depuis le bord :
## la côte ondule.
func coast_depth(along: int) -> float:
	var side_len: float = float(width if sea_side % 2 == 1 else height)
	var share: float = sea_share if sea_share >= 0.0 else Carte.num("eau", "mer_profondeur", 0.08)
	var base: float = share * side_len
	var wave: float = Carte.num("eau", "mer_ondulation", 5.0) * _sea_noise.get_noise_1d(float(along))
	return maxf(base + wave, _island_depth(along) + absf(wave))

var _sea_noise: FastNoiseLite = null

## Le bord le plus proche de la Maison commune (on la voit depuis le village).
func _place_sea() -> void:
	var best: int = -1
	for side: int in _sea_sides():
		if best < 0 or edge_distance(tc_tile, side) < edge_distance(tc_tile, best):
			best = side
	sea_side = best
	_sea_noise = _noise(Carte.num("eau", "mer_echelle", 24.0), 51)
	_choose_islands()
	for y in height:
		for x in width:
			var t := Vector2i(x, y)
			if is_sea(t):
				_flood_tile(t)
	_raise_islands()

## Vrai si cette tuile est dans la mer.
func is_sea(t: Vector2i) -> bool:
	if sea_side < 0 or island_tiles.has(t):
		return false
	var along: int = t.y if sea_side % 2 == 0 else t.x
	return float(edge_distance(t, sea_side)) < coast_depth(along)

# --- Les îlots (#228) -------------------------------------------------------------
## Au large, de l'eau tout autour : la mer s'élargit là où il y a un îlot,
## pour qu'il reste loin de la côte. Un tirage à part, comme l'eau.
var _island_rng := RandomNumberGenerator.new()

## Combien d'îlots cette carte demande.
func island_count() -> int:
	if sea_side < 0:
		return 0
	if islands_wanted >= 0:
		return islands_wanted
	var side_len: int = width if sea_side % 2 == 1 else height
	return Carte.whole("ilots", "nombre", 2) if side_len >= Carte.whole("ilots", "carte_min", 160) else 0

## La place d'une tuile à `along` le long de la mer, à `depth` du bord.
func at_sea(along: int, depth: int) -> Vector2i:
	match sea_side:
		0: return Vector2i(depth, along)
		1: return Vector2i(along, depth)
		2: return Vector2i(width - 1 - depth, along)
		_: return Vector2i(along, height - 1 - depth)

## Leur place et leur taille, avant de creuser la mer : chacun dans sa part
## de la côte. Trop près du village, la mer élargie gênerait le départ : pas
## d'îlot.
func _choose_islands() -> void:
	islands.clear()
	island_radius.clear()
	_island_rng.seed = hash(str(seed_value) + ":ilots")
	var n: int = island_count()
	var side_len: float = float(width if sea_side % 2 == 1 else height)
	var village: Vector2i = Vector2i(tc_tile.y if sea_side % 2 == 0 else tc_tile.x, edge_distance(tc_tile, sea_side))
	for i in n:
		var r: int = _island_rng.randi_range(Carte.whole("ilots", "rayon_min", 4), Carte.whole("ilots", "rayon_max", 5))
		var part: float = 0.12 + 0.76 * (float(i) + _island_rng.randf_range(0.2, 0.8)) / float(n)
		var along: int = roundi(side_len * part)
		var depth: int = Carte.whole("ilots", "bord", 4) + r
		# la côte la plus avancée, face à lui
		var shore: float = _needed_depth(r) + Carte.num("eau", "mer_ondulation", 5.0)
		if float(village.y) - shore < Carte.num("ilots", "village_min", 26.0):
			continue
		islands.append(at_sea(along, depth))
		island_radius.append(r)

## La mer qu'il faut autour d'un îlot de ce rayon, en tuiles depuis le bord.
func _needed_depth(r: int) -> float:
	return Carte.num("ilots", "bord", 4.0) + 2.0 * r + 1.0 + Carte.num("ilots", "cote_min", 14.0)

## La profondeur que les îlots demandent à cet endroit : entière face à eux,
## puis de moins en moins.
func _island_depth(along: int) -> float:
	var out: float = 0.0
	for i in islands.size():
		var c: Vector2i = islands[i]
		var off: float = absf(float(along - (c.y if sea_side % 2 == 0 else c.x)))
		var flat: float = island_radius[i] + 1.0 + Carte.num("ilots", "cote_min", 14.0)
		var k: float = clampf((off - flat) / Carte.num("ilots", "raccord", 26.0), 0.0, 1.0)
		out = maxf(out, _needed_depth(island_radius[i]) * (1.0 - smoothstep(0.0, 1.0, k)))
	return out

## Les îlots sortent de l'eau : une tache d'herbe au bord ondulé, des
## rochers (de l'or partout, avec de la pierre sur le premier, du métal
## céleste sur le deuxième, et ainsi de suite) et quelques arbres.
func _raise_islands() -> void:
	var wobble: FastNoiseLite = _noise(5.0, 83)
	for i in islands.size():
		var c: Vector2i = islands[i]
		var r: int = island_radius[i]
		var tiles: Array[Vector2i] = []
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var t: Vector2i = c + Vector2i(dx, dy)
				if in_bounds(t) and is_water(t) \
						and Vector2(dx, dy).length() / float(r) + 0.3 * absf(wobble.get_noise_2d(t.x, t.y)) <= 1.0:
					tiles.append(t)
		for t: Vector2i in tiles:
			island_tiles[t] = i
			things[index(t)] = Thing.NONE
			ground[index(t)] = Ground.GRASS
		# les rochers d'un côté, pour laisser de la place à un camp
		var by_place: Array[Vector2i] = tiles.duplicate()
		by_place.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x + a.y < b.x + b.y)
		var loot: Array[int] = []
		for k in (Carte.whole("ilots", "pierre", 5) if i % 2 == 0 else 0):
			loot.append(Thing.STONE)
		for k in (Carte.whole("ilots", "metal", 3) if i % 2 == 1 else 0):
			loot.append(Thing.METAL)
		for k in Carte.whole("ilots", "or", 5):
			loot.append(Thing.GOLD)
		for t: Vector2i in by_place:
			if loot.is_empty():
				break
			things[index(t)] = loot.pop_back()
		# les arbres au bord de l'eau, de l'autre côté
		var trees: int = Carte.whole("ilots", "arbres", 3)
		by_place.reverse()
		for t: Vector2i in by_place:
			if trees <= 0:
				break
			var edge: bool = false
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				edge = edge or is_water(t + d)
			if edge and things[index(t)] == Thing.NONE and _island_rng.randf() < 0.6:
				things[index(t)] = Thing.TREE
				tree_size[t] = NARROW_SIZE
				tree_species[t] = NARROW_SPECIES
				trees -= 1

## Vrai si cette tuile est sur un îlot.
func on_island(t: Vector2i) -> bool:
	return island_tiles.has(t)

## Les lacs : loin de la Maison commune, de la mer et les uns des autres ;
## une tache ronde dont le bord ondule.
func _place_lakes(rng: RandomNumberGenerator) -> void:
	var area: float = float(width * height) / 10000.0
	var n: int = roundi(Carte.num("eau", "lacs", 0.7) * area)
	var r_lo: int = Carte.whole("eau", "lac_rayon_min", 3)
	var r_hi: int = Carte.whole("eau", "lac_rayon_max", 6)
	var min_tc: float = Carte.num("eau", "lac_distance_min", 26.0)
	var spacing: float = Carte.num("eau", "lac_espacement", 30.0)
	var wobble: FastNoiseLite = _noise(5.0, 67)
	for l in n:
		for attempt in 60:
			var r: int = rng.randi_range(r_lo, r_hi)
			var c := Vector2i(rng.randi_range(r + 4, width - r - 5), rng.randi_range(r + 4, height - r - 5))
			if Vector2(c - tc_tile).length() < min_tc + r:
				continue
			if sea_side >= 0 and float(edge_distance(c, sea_side)) - coast_depth(c.y if sea_side % 2 == 0 else c.x) < r + 8:
				continue
			var ok: bool = true
			for o: Vector2i in lakes:
				if Vector2(c - o).length() < spacing:
					ok = false
					break
			if not ok or _touches_reserved(c - Vector2i.ONE * (r + 3), Vector2i.ONE * (2 * r + 7)):
				continue
			var tiles: Array[Vector2i] = []
			for dy in range(-r - 2, r + 3):
				for dx in range(-r - 2, r + 3):
					var d: float = Vector2(dx, dy).length() / float(r)
					if d - 0.35 * wobble.get_noise_2d(c.x + dx, c.y + dy) < 1.0:
						tiles.append(c + Vector2i(dx, dy))
			for t: Vector2i in tiles:
				_flood_tile(t)
			lakes.append(c)
			break

## Cette tuile devient de l'eau : ce qui y poussait disparaît.
func _flood_tile(t: Vector2i) -> void:
	if not in_bounds(t) or things[index(t)] == Thing.RESERVED or things[index(t)] == Thing.CAVE:
		return
	_clear(t)
	things[index(t)] = Thing.WATER
	ground[index(t)] = Ground.WATER

## Vrai si cette tuile est de l'eau.
func is_water(t: Vector2i) -> bool:
	return in_bounds(t) and things[index(t)] == Thing.WATER

## Les tuiles d'eau.
func water_tiles() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in height:
		for x in width:
			if things[y * width + x] == Thing.WATER:
				out.append(Vector2i(x, y))
	return out

## Pour chaque tuile, sa distance à l'autre rive (à huit voisins), jusqu'à
## `cap` : sur la terre, la distance à l'eau ; dans l'eau, la distance à la
## terre. 0 : au-delà.
func shore_distances(cap: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(width * height)
	out.fill(0)
	var front: Array[Vector2i] = []
	for y in height:
		for x in width:
			var t := Vector2i(x, y)
			var wet: bool = is_water(t)
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
					Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
				var k: Vector2i = t + d
				if in_bounds(k) and is_water(k) != wet:
					out[index(t)] = 1
					front.append(t)
					break
	for step in range(2, cap + 1):
		var next: Array[Vector2i] = []
		for t: Vector2i in front:
			var wet: bool = is_water(t)
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
					Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
				var k: Vector2i = t + d
				if in_bounds(k) and out[index(k)] == 0 and is_water(k) == wet:
					out[index(k)] = step
					next.append(k)
		front = next
	return out

## Groupes de rochers d'or et de pierre ; la pierre préfère les collines.
## Décision du PO (22/12) : ils sont loin du village, dans les zones
## inhabitées ; seul le petit groupe du départ est proche (_fair_start).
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

## Un groupe pousse autour de son centre : il peut s'en approcher d'autant.
const CLUSTER_REACH: float = 6.0

## Aucun groupe de rochers à moins de tant de tuiles de la Maison commune, le
## groupe du départ mis à part (moins sur une petite carte).
func deposit_min_distance() -> float:
	return minf(Carte.num("gisements", "distance_min", 40.0), 0.3 * float(mini(width, height)))

## Vrai si ce point est trop près du camp ennemi (#80), qui est habité.
func _near_camp(t: Vector2i) -> bool:
	if camp_top.x < 0:
		return false
	var centre: Vector2 = Vector2(camp_top) + Vector2(camp_size) / 2.0
	return Vector2(t).distance_to(centre) < Carte.num("gisements", "distance_camp", 20.0)

func _deposit_spot(prefer_hill: bool) -> Vector2i:
	var fallback := Vector2i(-1, -1)
	var far: float = deposit_min_distance() + CLUSTER_REACH
	for attempt in 200:
		var t := Vector2i(_rng.randi_range(2, width - 3), _rng.randi_range(2, height - 3))
		if things[index(t)] != Thing.NONE or ground[index(t)] == Ground.FOREST or on_island(t):
			continue
		if tc_distance(t) < far or _near_camp(t):
			continue
		if not prefer_hill or ground[index(t)] == Ground.HILL:
			return t
		if fallback.x < 0:
			fallback = t
	return fallback

## Un départ équitable : rien près de la Maison commune ; un bois, un petit
## groupe d'or et un petit groupe de pierre à une cinquantaine de mètres.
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
	var dep_lo: float = Carte.num("depart", "gisement_min", 14.0)
	var dep_hi: float = Carte.num("depart", "gisement_max", 20.0)
	var dep_n: int = Carte.whole("depart", "gisement_rochers", 3)
	for kind: int in [Thing.GOLD, Thing.STONE]:
		# la place peut manquer autour du point tiré : on recommence, quelques fois
		for attempt in 20:
			var missing: int = dep_n - count_near(kind, 0.0, dep_hi)
			if missing <= 0:
				break
			# l'amas reste dans l'anneau : sans cette borne, un rocher poussait
			# parfois à moins de « gisement_min » de la Maison commune
			_grow_cluster(_ring_spot(dep_lo + 1.0, dep_hi - float(dep_n)), missing, kind, dep_lo, dep_hi)

## Près de la Maison commune, pas de grande cime qui le recouvre (audit de la V1,
## #167) : à moins de « zone_sans_grand_arbre » tuiles, un saule devient un
## bouleau et un grand arbre un arbre adulte. Le bois reste à sa place.
const NARROW_SPECIES: String = "bouleau"
const WIDE_SPECIES: Array[String] = ["saule"]
const WIDE_SIZE: String = "grand"
const NARROW_SIZE: String = "adulte"

func _narrow_start_trees() -> void:
	var r: float = Carte.num("depart", "zone_sans_grand_arbre", 11.0)
	for t: Vector2i in tree_size.keys():
		if tc_distance(t) > r:
			continue
		if WIDE_SPECIES.has(String(tree_species.get(t, ""))):
			tree_species[t] = NARROW_SPECIES
		if String(tree_size[t]) == WIDE_SIZE:
			tree_size[t] = NARROW_SIZE

## Combien de tuiles de ce genre entre lo et hi tuiles de la Maison commune.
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

## Une tuile libre à une distance de la Maison commune comprise entre lo et hi.
func _ring_spot(lo: float, hi: float) -> Vector2i:
	for attempt in 200:
		var a: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(lo, hi)
		var t: Vector2i = tc_tile + Vector2i(roundi(cos(a) * r), roundi(sin(a) * r))
		if in_bounds(t) and things[index(t)] == Thing.NONE:
			return t
	return tc_tile + Vector2i(roundi(lo), 0)

## Un amas de `n` tuiles qui se touchent, autour de c ; avec `lo` et `hi`,
## seulement entre ces distances de la Maison commune.
func _grow_cluster(c: Vector2i, n: int, kind: int, lo: float = 0.0, hi: float = INF) -> void:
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
		if tc_distance(t) < lo or tc_distance(t) > hi:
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
## Chaque pré, chaque clairière doit être joignable depuis la Maison commune :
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
			if reached[i] == 0 and seen[i] == 0 and walkable(t) and not on_island(t):
				var pocket: Array[Vector2i] = _flood(t)
				for k: Vector2i in pocket:
					seen[index(k)] = 1
				pockets.append(pocket)
	for pocket: Array[Vector2i] in pockets:
		if reached[index(pocket[0])] == 1:
			continue  # reliée en taillant le passage d'une autre poche
		if pocket.size() <= POCKET_FILL and not _holds_cave_front(pocket):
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

## Les tuiles joignables depuis la Maison commune (1), à quatre voisins.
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

## Taille un passage tout droit de `from` vers la Maison commune, jusqu'à la
## première tuile déjà joignable.
func _carve_from(from: Vector2i, reached: PackedByteArray) -> Array[Vector2i]:
	if _line_hits_cave(from, tc_tile):
		return _link(from, reached)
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
	if in_bounds(t) and not walkable(t) and things[index(t)] != Thing.CAVE and things[index(t)] != Thing.WATER:
		_clear(t)
		carved += 1

## Vrai si la ligne droite passe par une grotte ou par l'eau : on la
## contourne alors (_link).
func _line_hits_cave(from: Vector2i, to: Vector2i) -> bool:
	var steps: int = maxi(1, ceili(Vector2(from).distance_to(Vector2(to))) * 2)
	for k in steps + 1:
		var t: Vector2i = Vector2i(Vector2(from).lerp(Vector2(to), float(k) / steps).round())
		if in_bounds(t) and (things[index(t)] == Thing.CAVE or things[index(t)] == Thing.WATER):
			return true
	return false

## Relie `from` à la tuile joignable la plus proche, en contournant les
## grottes : le chemin le plus court à travers tout le reste, que l'on taille.
func _link(from: Vector2i, reached: PackedByteArray) -> Array[Vector2i]:
	var parent: Dictionary = {from: from}
	var queue: Array[Vector2i] = [from]
	var head: int = 0
	var found := Vector2i(-1, -1)
	while head < queue.size():
		var t: Vector2i = queue[head]
		head += 1
		if reached[index(t)] == 1:
			found = t
			break
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var k: Vector2i = t + d
			if in_bounds(k) and not parent.has(k) and things[index(k)] != Thing.CAVE and things[index(k)] != Thing.WATER:
				parent[k] = t
				queue.append(k)
	var opened: Array[Vector2i] = []
	if found.x < 0:
		return opened
	var t: Vector2i = found
	while true:
		_open(t)
		opened.append(t)
		if t == from:
			break
		t = parent[t]
	return opened

# --- Le camp ennemi (#80) ---------------------------------------------------------
## La place du camp ennemi : vers le coin le plus éloigné de la Maison
## commune (EnemyCamp.site_for), dégagée avec un tour de CAMP_MARGIN tuiles.
## Réservée, elle reste joignable : on y passe, rien n'y pousse. Sans
## tirage : le reste de la carte ne change pas.
func _reserve_camp() -> void:
	if camp_size == Vector2i.ZERO:
		return
	camp_top = EnemyCamp.site_for(tc_tile, Vector2i(width, height))
	# devant le camp (vers le bas de l'écran), un peu plus large : les arbres
	# qui y poussent montent devant lui
	for dy in range(-CAMP_MARGIN, camp_size.y + CAMP_FRONT):
		for dx in range(-CAMP_MARGIN, camp_size.x + CAMP_FRONT):
			var t: Vector2i = camp_top + Vector2i(dx, dy)
			if in_bounds(t):
				_clear(t)
				things[index(t)] = Thing.RESERVED
	# plus loin devant, pas de grand arbre ni de saule (comme au départ, #167)
	for t: Vector2i in tree_size.keys():
		var d: Vector2i = t - camp_top
		if d.x < -CAMP_MARGIN or d.y < -CAMP_MARGIN or d.x >= camp_size.x + CAMP_NARROW or d.y >= camp_size.y + CAMP_NARROW:
			continue
		if WIDE_SPECIES.has(String(tree_species.get(t, ""))):
			tree_species[t] = NARROW_SPECIES
		if String(tree_size[t]) == WIDE_SIZE:
			tree_size[t] = NARROW_SIZE

# --- Les grottes (#133) ------------------------------------------------------------
## Grottes : loin de la Maison commune et les unes des autres, sur les collines de
## préférence. L'emprise et un tour d'une tuile sont dégagés ; devant
## l'entrée, une avancée libre ; autour, un anneau de rochers de pierre.
func _place_caves() -> void:
	# un tirage à part : les grottes ne changent pas le reste de la carte
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(seed_value) + ":grottes")
	var area: float = float(width * height) / 10000.0
	var n: int = roundi(Carte.num("grottes", "nombre", 1.0) * area)
	var min_tc: float = Carte.num("grottes", "distance_min", 30.0)
	var spacing: float = Carte.num("grottes", "espacement", 40.0)
	var size := Vector2i(10, 8)  # Cave.SIZE (le plan ne charge pas la scène)
	for g in n:
		var best := Vector2i(-1, -1)
		var best_score: float = -INF
		for attempt in 80:
			var top := Vector2i(rng.randi_range(3, width - size.x - 3), rng.randi_range(3, height - size.y - 5))
			var centre: Vector2 = Vector2(top) + Vector2(size) / 2.0
			if centre.distance_to(Vector2(tc_tile)) < min_tc:
				continue
			var ok: bool = true
			for c: Vector2i in caves:
				if centre.distance_to(Vector2(c) + Vector2(size) / 2.0) < spacing:
					ok = false
					break
			if not ok or _touches_reserved(top - Vector2i.ONE, size + Vector2i(2, 4)):
				continue
			# les collines d'abord, puis le moins d'arbres à abattre
			var score: float = 0.0
			for dy in size.y:
				for dx in size.x:
					var t: Vector2i = top + Vector2i(dx, dy)
					if ground[index(t)] == Ground.HILL:
						score += 1.0
					if things[index(t)] == Thing.TREE:
						score -= 0.3
			if score > best_score:
				best_score = score
				best = top
		if best.x >= 0:
			_carve_cave(best, size, rng)

func _touches_reserved(top: Vector2i, size: Vector2i) -> bool:
	if not islands.is_empty():
		for t: Vector2i in island_tiles:
			if Rect2i(top, size).has_point(t):
				return true
	for dy in size.y:
		for dx in size.x:
			var t: Vector2i = top + Vector2i(dx, dy)
			if not in_bounds(t):
				return true
			var k: int = things[index(t)]
			if k == Thing.RESERVED or k == Thing.CAVE or k == Thing.WATER:
				return true
	return false

func _carve_cave(top: Vector2i, size: Vector2i, rng: RandomNumberGenerator) -> void:
	caves.append(top)
	# un tour d'une tuile, et deux rangs devant l'entrée
	for dy in range(-1, size.y + 3):
		for dx in range(-1, size.x + 1):
			var t: Vector2i = top + Vector2i(dx, dy)
			if in_bounds(t):
				_clear(t)
	for dy in size.y:
		for dx in size.x:
			things[index(top + Vector2i(dx, dy))] = Thing.CAVE
	# l'anneau de pierre, sur le tour, loin de l'entrée (x 4 à 6 sur la face avant)
	var ring: Array[Vector2i] = []
	for dx in range(-1, size.x + 1):
		ring.append(top + Vector2i(dx, -1))
		if dx < 2 or dx > 8:
			ring.append(top + Vector2i(dx, size.y))
	for dy in size.y:
		ring.append(top + Vector2i(-1, dy))
		ring.append(top + Vector2i(size.x, dy))
	var want: int = rng.randi_range(Carte.whole("grottes", "pierre_min", 6), Carte.whole("grottes", "pierre_max", 10))
	for i in want:
		if ring.is_empty():
			break
		var t: Vector2i = ring[rng.randi() % ring.size()]
		ring.erase(t)
		if in_bounds(t):
			things[index(t)] = Thing.STONE

## Les tuiles devant l'entrée de cette grotte.
func cave_front(top: Vector2i) -> Array[Vector2i]:
	return [top + Vector2i(4, 8), top + Vector2i(5, 8)]

## Vrai si cette poche touche l'entrée d'une grotte (on ne la bouche pas).
func _holds_cave_front(pocket: Array[Vector2i]) -> bool:
	for top: Vector2i in caves:
		for f: Vector2i in cave_front(top):
			if pocket.has(f):
				return true
	return false

## Chaque grotte doit être joignable : on ouvre un passage jusqu'à son entrée.
func _link_caves() -> void:
	if caves.is_empty():
		return
	var reached: PackedByteArray = reach_from_tc()
	for top: Vector2i in caves:
		var front: Vector2i = cave_front(top)[0]
		if reached[index(front)] == 0:
			var opened: Array[Vector2i] = _link(front, reached)
			_spread_reach(opened, reached)

# --- Lecture ---------------------------------------------------------------------
## Le nombre de tuiles de ce genre sur toute la carte.
func count(kind: int) -> int:
	var n: int = 0
	for k: int in things:
		if k == kind:
			n += 1
	return n

## Une image d'un pixel par tuile pour le shader du sol : rouge = forêt,
## vert = colline, bleu = eau (#73). Le bleu vaut 1 dans l'eau, 0,5 puis 0,25
## sur les deux tuiles de la rive (la plage) ; dans l'eau, le rouge dit la
## profondeur (0 au bord, 1 au large).
const DEEP_TILES: int = 6

func ground_image() -> Image:
	var img := Image.create(width, height, false, Image.FORMAT_RGB8)
	var shore: PackedByteArray = shore_distances(DEEP_TILES)
	for y in height:
		for x in width:
			var i: int = y * width + x
			var d: int = shore[i]
			match ground[i]:
				Ground.WATER:
					var deep: float = 1.0 if d == 0 else float(d - 1) / float(DEEP_TILES - 1)
					img.set_pixel(x, y, Color(deep, 0, 1))
				Ground.FOREST:
					img.set_pixel(x, y, Color(1, 0, _beach(d)))
				Ground.HILL:
					img.set_pixel(x, y, Color(0, 1, _beach(d)))
				_:
					img.set_pixel(x, y, Color(0, 0, _beach(d)))
	return img

static func _beach(d: int) -> float:
	return 0.5 if d == 1 else (0.25 if d == 2 else 0.0)
