extends Node

class_name Wildlife

## La faune se renouvelle (#69). Les animaux meurent de vieillesse comme les
## humains (#64) : pour que la carte ne se vide pas, des petits naissent et
## de nouveaux animaux arrivent par le bord de la carte.
##
## - Naissances, à chaque nouveau mois : un marcassin par meute de sangliers,
##   un petit par couple de lapins ou de cerfs, tant que le groupe n'est pas
##   plein et que la carte n'a pas atteint son plafond.
## - Arrivées, à la tombée de la nuit : de temps en temps, un petit groupe
##   entre par le bord de la carte et s'installe ; plus souvent quand la
##   faune a fondu de moitié.
##
## Réglages : section [faune] de resources/vie.cfg.

## Un petit est né (le jeu le raconte).
signal born(young: Animal)
## Un groupe est arrivé par le bord : son espèce (« lapin », « cerf »,
## « sanglier ») et ses membres.
signal arrived(kind: String, animals: Array[Animal])

var game: Node2D = null
var rng := RandomNumberGenerator.new()
## Animaux au début de la partie : la mesure de « la faune a fondu ».
var start_count: int = 0

func _init(owner_game: Node2D = null) -> void:
	game = owner_game
	rng.randomize()

# --- Recensement -------------------------------------------------------------
## Tous les animaux vivants de la carte.
func animals() -> Array[Animal]:
	var out: Array[Animal] = []
	for node: Node in game.get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		var a := node as Animal
		if a != null and not a.is_dead() and not a.is_queued_for_deletion():
			out.append(a)
	return out

func count() -> int:
	return animals().size()

func cap() -> int:
	return int(LifeRules.num("faune", "plafond", 40.0))

func is_full() -> bool:
	return count() >= cap()

## Les vivants d'une espèce (« lapin », « cerf »).
func of_kind(kind: String) -> Array[Animal]:
	var out: Array[Animal] = []
	for a: Animal in animals():
		if a.class_id == kind:
			out.append(a)
	return out

static func adults(group: Array) -> Array[Animal]:
	var out: Array[Animal] = []
	for a: Variant in group:
		if is_instance_valid(a) and not (a as Animal).is_dead() and not (a as Animal).is_young():
			out.append(a as Animal)
	return out

# --- Naissances --------------------------------------------------------------
## Le nouveau mois : les naissances. Renvoie les petits nés.
func monthly_births() -> Array[Animal]:
	var out: Array[Animal] = []
	var need: int = int(LifeRules.num("faune", "adultes_min", 2.0))
	for pack: BoarPack in game.get_packs():
		if is_full():
			return out
		var alive: Array[Boar] = pack.alive()
		var grown: Array[Animal] = adults(alive)
		if grown.size() >= need and alive.size() < int(LifeRules.num("faune", "meute_max", 6.0)):
			out.append(birth_boar(pack, grown[rng.randi() % grown.size()] as Boar))
	for kind: String in ["lapin", "cerf"]:
		var all: Array[Animal] = of_kind(kind)
		var grown: Array[Animal] = adults(all)
		var room: int = int(LifeRules.num("faune", "lapins_max" if kind == "lapin" else "cerfs_max", 8.0)) - all.size()
		var pairs: int = mini(grown.size() / maxi(1, need) if grown.size() >= need else 0, room)
		for i in pairs:
			if is_full():
				return out
			out.append(birth_small(kind, grown[rng.randi() % grown.size()] as SmallGame))
	return out

## Un marcassin naît dans la meute, à côté de sa mère.
func birth_boar(pack: BoarPack, mother: Boar) -> Boar:
	var cub := Boar.new()
	cub.growth = 0.0
	cub.pack = pack
	cub.parent = mother
	cub.position = _beside(mother.position)
	game._units_container.add_child(cub)
	cub.home = pack.position
	cub.attacked.connect(pack._on_member_attacked)
	pack.members.append(cub)
	game._watch_boar(cub)
	born.emit(cub)
	return cub

## Un lapereau ou un faon naît à côté de sa mère.
func birth_small(kind: String, mother: SmallGame) -> SmallGame:
	var young: SmallGame = game.spawn_small_game(kind, _beside(mother.position), true)
	young.parent = mother
	young.home = mother.home
	born.emit(young)
	return young

func _beside(pos: Vector2) -> Vector2:
	var t: Vector2 = IsoUtils.screen_to_tile(pos) + Vector2(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.6, 0.6))
	t.x = clampf(t.x, 0.0, float(game.MAP_W - 1))
	t.y = clampf(t.y, 0.0, float(game.MAP_H - 1))
	return IsoUtils.tile_to_screen(t.x, t.y)

# --- Arrivées ----------------------------------------------------------------
## La chance qu'un groupe arrive cette nuit.
func arrival_chance() -> float:
	if is_full():
		return 0.0
	if start_count > 0 and count() * 2 <= start_count:
		return LifeRules.num("faune", "arrivee_chance_rare", 0.5)
	return LifeRules.num("faune", "arrivee_chance", 0.15)

## La tombée de la nuit : peut-être une arrivée.
func on_night() -> Array[Animal]:
	if rng.randf() >= arrival_chance():
		return []
	var kinds: Array[String] = ["lapin", "cerf", "sanglier"]
	return arrive(kinds[rng.randi() % kinds.size()])

## Un petit groupe entre par le bord de la carte et va s'installer. Pour les
## sangliers, il faut un arbre libre, loin du village et des autres meutes.
func arrive(kind: String) -> Array[Animal]:
	var out: Array[Animal] = []
	var room: int = cap() - count()
	var n: int = mini(rng.randi_range(int(LifeRules.num("faune", "arrivee_min", 2.0)),
		int(LifeRules.num("faune", "arrivee_max", 3.0))), room)
	if n <= 0:
		return out
	var edge: Vector2 = _edge_point()
	if kind == "sanglier":
		var den: ResourceNode = _free_den()
		if den == null:
			return out
		var pack: BoarPack = game.add_pack(den, 0)
		for i in n:
			var boar := Boar.new()
			boar.pack = pack
			boar.position = _beside(edge)
			game._units_container.add_child(boar)
			boar.home = pack.position
			boar.attacked.connect(pack._on_member_attacked)
			pack.members.append(boar)
			game._watch_boar(boar)
			boar.go_home()
			out.append(boar)
	else:
		var dest: Vector2 = _settle_point(kind)
		for i in n:
			var a: SmallGame = game.spawn_small_game(kind, _beside(edge))
			a.home = dest
			a.move_to(_beside(dest))
			a.speed_factor = a.wander_pace
			out.append(a)
	arrived.emit(kind, out)
	return out

## Un point du bord de la carte, au hasard.
func _edge_point() -> Vector2:
	var w: int = game.MAP_W - 1
	var h: int = game.MAP_H - 1
	var t: Vector2
	# pas depuis la mer (#73) : on tire un autre point du bord
	for attempt in 12:
		match rng.randi() % 4:
			0: t = Vector2(0.0, rng.randf_range(0.0, h))
			1: t = Vector2(w, rng.randf_range(0.0, h))
			2: t = Vector2(rng.randf_range(0.0, w), 0.0)
			_: t = Vector2(rng.randf_range(0.0, w), h)
		if not game.is_water_tile(IsoUtils.round_tile(t)):
			break
	return IsoUtils.tile_to_screen(t.x, t.y)

## Où s'installent lapins et cerfs : une tuile libre loin du village (à
## côté d'un arbre pour les cerfs).
func _settle_point(kind: String) -> Vector2:
	var trees: Array[Vector2i] = []
	if kind == "cerf":
		for n: ResourceNode in game._resource_nodes:
			if is_instance_valid(n) and n.is_tree():
				trees.append(IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)))
	var tile := Vector2i(-1, -1)
	for attempt in 10:
		tile = game._free_game_tile(rng, trees)
		if tile.x >= 2 and tile.y >= 2 and tile.x <= game.MAP_W - 3 and tile.y <= game.MAP_H - 3:
			break  # loin du bord : ils traversent un peu la carte pour s'installer
	if tile.x < 0:
		return IsoUtils.tile_to_screen(rng.randf_range(2.0, game.MAP_W - 3.0), rng.randf_range(2.0, game.MAP_H - 3.0))
	return IsoUtils.tile_to_screen(float(tile.x), float(tile.y))

## Un arbre debout, loin de la Maison commune et des autres meutes, ou null.
func _free_den() -> ResourceNode:
	var dens: Array[Vector2i] = []
	for pack: BoarPack in game.get_packs():
		if not pack.alive().is_empty():
			dens.append(IsoUtils.round_tile(IsoUtils.screen_to_tile(pack.position)))
	var options: Array[ResourceNode] = []
	for n: ResourceNode in game._resource_nodes:
		if not is_instance_valid(n) or not n.is_tree() or n.is_depleted():
			continue
		var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position))
		if tile.x < 1 or tile.y < 1 or tile.x > game.MAP_W - 2 or tile.y > game.MAP_H - 2:
			continue
		if game.is_den_tile_allowed(tile, dens):
			options.append(n)
	return options[rng.randi() % options.size()] if not options.is_empty() else null
