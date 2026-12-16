extends "res://tests/base_test.gd"

## Les arbres à l'échelle (#126) : jeune arbre (7 m), arbre adulte (14 m),
## grand chêne (20 m), avec leur bois, tirés au hasard selon leur part.

func wants_tree_sizes() -> bool:
	return true

func run() -> void:
	_check_catalog()
	_check_map()
	_check_drawing()
	await shot("arbres", game._town_center.position + Vector2(400, 0), 0.5)

func _check_catalog() -> void:
	check(TreeSizes.ids() == ["jeune", "adulte", "grand_chene"], "trois tailles d'arbres (resources/arbres.cfg)")
	check(is_equal_approx(TreeSizes.height("jeune"), 7.0) and is_equal_approx(TreeSizes.height("adulte"), 14.0)
		and is_equal_approx(TreeSizes.height("grand_chene"), 20.0),
		"jeune arbre 7 m, arbre adulte 14 m, grand chêne 20 m (décision du PO : réalisme lisible)")
	check(TreeSizes.wood("jeune") == 50 and TreeSizes.wood("adulte") == 100 and TreeSizes.wood("grand_chene") == 200,
		"plus il est grand, plus il donne de bois : 50, 100, 200")
	var total: float = 0.0
	for id: String in TreeSizes.ids():
		total += TreeSizes.share(id)
	check(is_equal_approx(total, 1.0) and TreeSizes.share("grand_chene") < TreeSizes.share("jeune"),
		"les parts font le tout ; le grand chêne est rare")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var count: Dictionary = {"jeune": 0, "adulte": 0, "grand_chene": 0}
	for i in 2000:
		count[TreeSizes.pick(rng)] += 1
	check(absf(count["jeune"] / 2000.0 - TreeSizes.share("jeune")) < 0.05
		and absf(count["grand_chene"] / 2000.0 - TreeSizes.share("grand_chene")) < 0.03,
		"le tirage suit les parts (%s)" % [count])

func _trees() -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	for n: ResourceNode in game._resource_nodes:
		if n.resource_type == ResourceNode.Type.WOOD:
			out.append(n)
	return out

func _check_map() -> void:
	var ok: bool = true
	for t: ResourceNode in _trees():
		ok = ok and TreeSizes.ids().has(t.tree_size) and t.quantity == TreeSizes.wood(t.tree_size)
	check(not _trees().is_empty() and ok, "chaque arbre de la carte a sa taille et le bois qui va avec")
	var hidden: bool = false
	for n: ResourceNode in game._resource_nodes:
		hidden = hidden or game.is_behind_town_center(n.position)
	check(not hidden, "aucune ressource n'est cachée derrière le Town Center")

func _check_drawing() -> void:
	var t: ResourceNode = _trees()[0]
	for id: String in TreeSizes.ids():
		t.tree_size = id
		t._sprite.scale = Vector2(t.wood_scale(), t.wood_scale())
		var drawn: float = TreeSizes.DRAWN_HEIGHT * t._sprite.scale.y
		check(absf(drawn - Echelle.height_px(TreeSizes.height(id))) < 1.0,
			"%s : %d pixels de haut au zoom 1, soit %s m" % [TreeSizes.display_name(id), roundi(drawn),
				SelectionPanel._decimal(TreeSizes.height(id), 1)])
	t.tree_size = "grand_chene"
	var top: Vector2 = Vector2(0.0, -Echelle.height_px(15.0))
	check(t.contains_point(t.position + top), "on touche le grand chêne jusque dans sa cime")
	t.tree_size = "jeune"
	check(not t.contains_point(t.position + top), "le jeune arbre s'arrête bien plus bas")

func suite_name() -> String:
	return "test_trees"
