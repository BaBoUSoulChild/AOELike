extends "res://tests/base_test.gd"

## Génération de la grande carte (#132) : taille réglable dans carte.cfg,
## forêts en massifs, clairières, bosquets, collines, gisements groupés,
## départ équitable, tout relié au village ; une graine affichée et
## rejouable ; l'eau (#73) posée (voir test_water).

func wants_landscape() -> bool:
	return true

func wants_wildlife() -> bool:
	return true

func wants_berries() -> bool:
	return true

func wants_small_game() -> bool:
	return true

## Une carte moyenne : assez grande pour un paysage, assez petite pour aller vite.
func test_map_size() -> Vector2i:
	return Vector2i(96, 96)

func test_seed() -> int:
	return 4242

func run() -> void:
	game._narrator_box.close()
	_check_settings()
	_check_plan_rules()
	_check_determinism()
	_check_game()
	await _check_menu_and_story()

func _check_settings() -> void:
	check(Carte.size() == Vector2i(192, 192) and Echelle.map_override == Vector2i(96, 96),
		"carte.cfg : 192 × 192 tuiles par défaut (576 m) ; les tests forcent leur taille")
	check(MapGen.Ground.has("WATER") and Carte.num("eau", "mer", -1.0) == 1.0 and Carte.num("eau", "lacs", -1.0) > 0.0,
		"l'eau (#73) : la mer et des lacs (voir test_water)")

func _check_plan_rules() -> void:
	var g := MapGen.new()
	g.generate(192, 192, 777)
	var forest: int = 0
	var hill: int = 0
	for v: int in g.ground:
		if v == MapGen.Ground.FOREST:
			forest += 1
		elif v == MapGen.Ground.HILL:
			hill += 1
	# la mer et ses îlots (#228) mangent une part du pays : on compte sur la terre
	var total: float = 192.0 * 192.0 - g.count(MapGen.Thing.WATER)
	check(absf(forest / total - Carte.num("foret", "couverture", 0.27)) < 0.03,
		"massifs de forêt sur %d %% de la terre" % roundi(forest / total * 100.0))
	var trees: int = g.count(MapGen.Thing.TREE)
	check(trees > forest * 0.6 and trees < forest * 1.1,
		"dans les massifs, des arbres serrés avec des trouées et des clairières (%d arbres)" % trees)
	check(hill > total * 0.05, "des collines (%d tuiles)" % hill)
	check(g.count(MapGen.Thing.GOLD) >= 4 * 9 and g.count(MapGen.Thing.STONE) >= 4 * 9,
		"l'or et la pierre en groupes de rochers (%d et %d rochers)" % [g.count(MapGen.Thing.GOLD), g.count(MapGen.Thing.STONE)])
	# départ équitable
	var free_r: float = Carte.num("depart", "zone_libre", 7.0)
	var clear: bool = true
	for y in range(g.tc_tile.y - 8, g.tc_tile.y + 9):
		for x in range(g.tc_tile.x - 8, g.tc_tile.x + 9):
			var t := Vector2i(x, y)
			if g.tc_distance(t) <= free_r and g.thing_at(t) != MapGen.Thing.NONE and g.thing_at(t) != MapGen.Thing.RESERVED:
				clear = false
	check(clear, "rien ne pousse à moins de %d m de la Maison commune" % roundi(Echelle.metres(free_r)))
	# pas de grande cime sur la Maison commune (#167)
	var narrow_r: float = Carte.num("depart", "zone_sans_grand_arbre", 11.0)
	var wide: int = 0
	var near: int = 0
	for t: Vector2i in g.tree_size.keys():
		if g.tc_distance(t) <= narrow_r:
			near += 1
			if g.tree_size[t] == "grand" or g.tree_species.get(t, "") == "saule":
				wide += 1
	check(narrow_r == 11.0 and near > 0 and wide == 0,
		"ni saule ni grand arbre à moins de 11 tuiles de la Maison commune (%d arbres proches)" % near)
	var wood: int = g.count_near(MapGen.Thing.TREE, Carte.num("depart", "bois_min", 9.0), Carte.num("depart", "bois_max", 15.0))
	var lo: float = Carte.num("depart", "gisement_min", 12.0)
	var hi: float = Carte.num("depart", "gisement_max", 20.0)
	check(wood >= Carte.whole("depart", "bois_arbres", 14), "un bois à distance raisonnable du village (%d arbres)" % wood)
	# décision du PO (22/12) : une toute petite part vers 50 m, le reste isolé
	for map_seed: int in [777, 1, 2, 3]:
		var m: MapGen = g
		if map_seed != 777:
			m = MapGen.new()
			# une carte sur deux avec un camp ennemi (#80)
			m.generate(192, 192, map_seed, 6, EnemyCamp.SIZE if map_seed % 2 == 1 else Vector2i.ZERO)
		for kind: int in [MapGen.Thing.GOLD, MapGen.Thing.STONE]:
			var name: String = "or" if kind == MapGen.Thing.GOLD else "pierre"
			var close: int = m.count_near(kind, lo, hi)
			var share: float = 100.0 * close / m.count(kind)
			check(close == 3 and m.count_near(kind, 0.0, hi) == 3 and share < 8.0,
				"graine %d, %s : 3 rochers entre %d et %d m, soit %.1f %% de la carte" % [map_seed, name,
					roundi(Echelle.metres(lo)), roundi(Echelle.metres(hi)), share])
			check(m.count_near(kind, hi + 0.01, m.deposit_min_distance() - 0.01) == _cave_rocks_near(m, kind),
				"aucun autre groupe à moins de %d m, sauf la pierre des grottes" % roundi(Echelle.metres(m.deposit_min_distance())))
	var c: Vector2 = Vector2(g.tc_tile) / 192.0
	check(c.x > 0.25 and c.x < 0.75 and c.y > 0.25 and c.y < 0.75, "la Maison commune est dans le milieu de la carte")
	# tout est relié
	var reached: PackedByteArray = g.reach_from_tc()
	var cut_off: int = 0
	for y in 192:
		for x in 192:
			# les îlots (#228), eux, ne se rejoignent qu'en bateau
			if g.walkable(Vector2i(x, y)) and not g.on_island(Vector2i(x, y)) and reached[y * 192 + x] == 0:
				cut_off += 1
	check(cut_off == 0, "chaque pré, chaque clairière est relié au village (%d tuiles de poches comblées, %d tuiles taillées)" % [g.filled, g.carved])

## Les rochers de pierre qui entourent une grotte, plus près que les groupes.
func _cave_rocks_near(m: MapGen, kind: int) -> int:
	var n: int = 0
	if kind != MapGen.Thing.STONE:
		return n
	for top: Vector2i in m.caves:
		for dy in range(-1, Cave.SIZE.y + 1):
			for dx in range(-1, Cave.SIZE.x + 1):
				var t: Vector2i = top + Vector2i(dx, dy)
				if m.thing_at(t) == MapGen.Thing.STONE and m.tc_distance(t) < m.deposit_min_distance():
					n += 1
	return n

func _check_determinism() -> void:
	var a := MapGen.new()
	a.generate(64, 64, 1234)
	var b := MapGen.new()
	b.generate(64, 64, 1234)
	var other := MapGen.new()
	other.generate(64, 64, 1235)
	check(a.things == b.things and a.ground == b.ground and a.tc_tile == b.tc_tile and a.tree_species == b.tree_species,
		"la même graine donne la même carte")
	check(a.things != other.things, "une autre graine, une autre carte")

func _check_game() -> void:
	var g: MapGen = game.plan
	check(g != null and game.map_seed == 4242 and game.TC_TILE == g.tc_tile and game._town_center.tiles.has(g.tc_tile),
		"la partie pose sa Maison commune où le plan l'a mis")
	var trees: int = 0
	var gold: int = 0
	var full: bool = true
	for n: ResourceNode in game._resource_nodes:
		if n.resource_type == ResourceNode.Type.WOOD:
			trees += 1
		elif n.resource_type == ResourceNode.Type.GOLD:
			gold += 1
			full = full and n.quantity == 100
	check(full and gold == g.count(MapGen.Thing.GOLD), "tous les rochers d'or du plan sont là, 100 or chacun")
	check(trees >= g.count(MapGen.Thing.TREE) * 0.95 and gold >= g.count(MapGen.Thing.GOLD) * 0.9,
		"les arbres et les rochers du plan sont sur la carte (%d arbres, %d rochers d'or)" % [trees, gold])
	check(game._ground.has_terrain() and game._ground.visible, "le sol montre le sous-bois et les collines")
	check(game.get_packs().size() == Carte.whole("faune", "meutes", 6), "%d meutes au départ" % game.get_packs().size())

func _check_menu_and_story() -> void:
	game._game_menu.open()
	check(game._game_menu.seed_label.text == "Graine : 4242", "le menu de la partie affiche la graine (« Graine : 4242 »)")
	game._game_menu.close()
	check(Settings.parse_seed(" 12 34a") == 1234 and Settings.parse_seed("") == 0,
		"une graine tapée : ses chiffres ; vide, une carte au hasard")
	# la caméra s'éloigne : le narrateur présente la carte et sa graine
	cam.position = game._town_center.position + Vector2(4000, 0)
	await frames(3)
	var told: Array = game._narrator.chronicle.filter(func(e: Narrator.Entry) -> bool: return e.event == "exploration")
	check(told.size() == 1 and (told[0] as Narrator.Entry).text.contains("4242") and (told[0] as Narrator.Entry).text.contains("288 m"),
		"loin du village, le narrateur présente la carte (288 m) et sa graine")
	# un ordre lointain : « On part en exploration ! »
	var v: Human = game._villagers[0]
	var far: Vector2 = v.position + IsoUtils.tile_to_screen(22, 0)
	var who: Array[Human] = [v]
	game._handle_move(far, who)
	check(game.last_move_far, "un ordre à plus de 60 m : ils le disent (bulle « exploration »)")
	cam.position = game._town_center.position
