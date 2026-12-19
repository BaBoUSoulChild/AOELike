extends "res://tests/base_test.gd"

## Les arbres à l'échelle (#126) : jeune (7 m), adulte (14 m), grand (20 m),
## avec leur bois, tirés au hasard selon leur part. Leurs espèces (#136) :
## chêne, sapin, pin parasol, bouleau, saule pleureur, érable roux, en bosquets, chacune
## avec ses dessins de saison, sa zone de clic, sa coupe et sa souche.

const NEW_SPECIES: Array[String] = ["chene", "sapin", "pin", "bouleau", "saule", "erable"]

func wants_tree_sizes() -> bool:
	return true

func run() -> void:
	_check_catalog()
	_check_species_catalog()
	_check_map()
	_check_drawing()
	_check_species_drawing()
	_check_species_hit_zones()
	_check_seasons()
	await _check_species_cut()
	await _show_species()

func _check_catalog() -> void:
	check(TreeSizes.ids() == ["jeune", "adulte", "grand"], "trois tailles d'arbres (resources/arbres.cfg)")
	check(is_equal_approx(TreeSizes.height("jeune"), 7.0) and is_equal_approx(TreeSizes.height("adulte"), 14.0)
		and is_equal_approx(TreeSizes.height("grand"), 20.0),
		"jeune arbre 7 m, arbre adulte 14 m, grand arbre 20 m (décision du PO : réalisme lisible)")
	check(TreeSizes.wood("jeune") == 50 and TreeSizes.wood("adulte") == 100 and TreeSizes.wood("grand") == 200,
		"plus il est grand, plus il donne de bois : 50, 100, 200")
	var total: float = 0.0
	for id: String in TreeSizes.ids():
		total += TreeSizes.share(id)
	check(is_equal_approx(total, 1.0) and TreeSizes.share("grand") < TreeSizes.share("jeune"),
		"les parts font le tout ; le grand arbre est rare")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var count: Dictionary = {"jeune": 0, "adulte": 0, "grand": 0}
	for i in 2000:
		count[TreeSizes.pick(rng)] += 1
	check(absf(count["jeune"] / 2000.0 - TreeSizes.share("jeune")) < 0.05
		and absf(count["grand"] / 2000.0 - TreeSizes.share("grand")) < 0.03,
		"le tirage suit les parts (%s)" % [count])

func _check_species_catalog() -> void:
	check(TreeSizes.species_ids() == ["chene", "sapin", "pin", "bouleau", "saule", "erable"],
		"six espèces : chêne, sapin, pin parasol, bouleau, saule pleureur, érable roux")
	var total: float = 0.0
	for sp: String in TreeSizes.species_ids():
		total += TreeSizes.species_share(sp)
	check(is_equal_approx(total, 1.0), "les parts des espèces font le tout")
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var seen: Dictionary = {}
	for i in 500:
		seen[TreeSizes.pick_species(rng)] = true
	check(seen.size() == 6, "le tirage donne toutes les espèces")
	check(TreeSizes.display_name("jeune", "sapin") == "Jeune sapin" and TreeSizes.display_name("adulte", "pin") == "Pin parasol"
		and TreeSizes.display_name("grand", "saule") == "Grand saule pleureur" and TreeSizes.display_name("grand") == "Grand chêne"
		and TreeSizes.display_name("adulte", "erable") == "Érable roux",
		"leur nom dit la taille et l'espèce : « Jeune sapin », « Pin parasol », « Grand saule pleureur », « Grand chêne », « Érable roux »")
	var all_drawn: bool = true
	for sp: String in NEW_SPECIES:
		for size: String in TreeSizes.ids():
			all_drawn = all_drawn and TreeSizes.stump_texture(sp, size) != null
			for look: int in 3:
				all_drawn = all_drawn and TreeSizes.texture(sp, look, size) != null
	check(all_drawn, "chaque espèce a, à chaque taille, ses trois dessins de saison et sa souche (nouveau style)")

func _trees() -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	for n: ResourceNode in game._resource_nodes:
		if n.resource_type == ResourceNode.Type.WOOD:
			out.append(n)
	return out

func _check_map() -> void:
	var ok: bool = true
	var species: Dictionary = {}
	for t: ResourceNode in _trees():
		ok = ok and TreeSizes.ids().has(t.tree_size) and t.quantity == TreeSizes.wood(t.tree_size) \
			and TreeSizes.species_ids().has(t.tree_species)
		species[t.tree_species] = true
	check(not _trees().is_empty() and ok, "chaque arbre de la carte a sa taille, son espèce et le bois qui va avec")
	check(species.size() >= 2, "plusieurs espèces sur la carte (%s)" % ", ".join(species.keys()))
	var hidden: bool = false
	for n: ResourceNode in game._resource_nodes:
		hidden = hidden or game.is_behind_town_center(n.position)
	check(not hidden, "aucune ressource n'est cachée derrière la Maison commune")
	# bosquets : un arbre posé tout près d'un sapin est le plus souvent un sapin
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var t0: ResourceNode = _trees()[0]
	# sur sa propre tuile : un autre arbre, d'une autre espèce, pourrait être
	# aussi près d'une tuile voisine
	var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(t0.position))
	var same: int = 0
	for i in 200:
		if game._pick_species(tile, rng) == t0.tree_species:
			same += 1
	check(same > 200 * game.GROVE_SAME_SPECIES * 0.85,
		"les espèces se regroupent en bosquets : à côté d'un %s, %d arbres sur 200 en sont aussi" % [
			TreeSizes.species_name(t0.tree_species), same])

func _make_tree(species: String, size: String, at: Vector2) -> ResourceNode:
	var t := ResourceNode.new()
	t.resource_type = ResourceNode.Type.WOOD
	t.tree_size = size
	t.tree_species = species
	t.quantity = TreeSizes.wood(size)
	t.position = at
	game._units_container.add_child(t)
	return t

func _check_drawing() -> void:
	for id: String in TreeSizes.ids():
		var t: ResourceNode = _make_tree("chene", id, Vector2(-4000, 0))
		var drawn: float = TreeSizes.drawn_height("chene", id) * t._sprite.scale.y
		check(absf(drawn - Echelle.height_px(TreeSizes.height(id))) < 1.0 and t._sprite.scale == Vector2.ONE,
			"%s : %d pixels de haut au zoom 1, soit %s m, dessiné à l'échelle 1" % [t.tree_name(), roundi(drawn),
				SelectionPanel._decimal(TreeSizes.height(id), 1)])
		t.queue_free()
	var top: Vector2 = Vector2(0.0, -Echelle.height_px(15.0))
	var big: ResourceNode = _make_tree("chene", "grand", Vector2(-4000, 0))
	check(big.contains_point(big.position + top), "on touche le grand chêne jusque dans sa cime")
	big.queue_free()
	var young: ResourceNode = _make_tree("chene", "jeune", Vector2(-4000, 0))
	check(not young.contains_point(young.position + top), "le jeune arbre s'arrête bien plus bas")
	young.queue_free()

## Plus haut pixel opaque du dessin, en pixels du dessin depuis le pied.
func _image_top(tex: Texture2D, foot: Vector2) -> float:
	var img: Image = tex.get_image()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a >= TreeSizes.HIT_ALPHA:
				return foot.y - y
	return 0.0

func _check_species_drawing() -> void:
	var heights_ok: bool = true
	var cfg_ok: bool = true
	var foot_ok: bool = true
	var details: Array[String] = []
	for sp: String in NEW_SPECIES:
		var tex: Texture2D = TreeSizes.texture(sp, 0, "adulte")
		cfg_ok = cfg_ok and absf(_image_top(tex, TreeSizes.foot(sp, "adulte")) - TreeSizes.drawn_height(sp, "adulte")) < 1.0
		var t: ResourceNode = _make_tree(sp, "adulte", Vector2(-4000, 0))
		var drawn: float = TreeSizes.drawn_height(sp, "adulte") * t._sprite.scale.y
		heights_ok = heights_ok and absf(drawn - Echelle.height_px(14.0)) < 1.0
		# le pied du tronc tombe sur le nœud
		var foot_local: Vector2 = (t._sprite.offset - tex.get_size() / 2.0 + TreeSizes.foot(sp, "adulte")) * t._sprite.scale
		foot_ok = foot_ok and foot_local.length() < 1.0
		details.append("%s %d px" % [t.tree_name(), roundi(drawn)])
		t.queue_free()
	check(cfg_ok, "le dessin va du pied au plus haut pixel, à TOP_MARGIN pixels du haut de l'image")
	check(heights_ok, "adultes, toutes les espèces font 14 m à l'écran (%s)" % ", ".join(details))
	check(foot_ok, "le pied de chaque espèce est posé au centre de sa tuile")

func _check_species_hit_zones() -> void:
	var covered: bool = true
	var where: String = ""
	for sp: String in NEW_SPECIES:
		var shape: PackedVector2Array = TreeSizes.hit_shape(sp, "adulte")
		for look: int in 3:
			var img: Image = TreeSizes.texture(sp, look, "adulte").get_image()
			var f: Vector2 = TreeSizes.foot(sp, "adulte")
			for y in range(0, img.get_height(), 2):
				for x in range(0, img.get_width(), 2):
					if img.get_pixel(x, y).a < TreeSizes.HIT_ALPHA:
						continue
					var p: Vector2 = Vector2(x + 0.5, y + 0.5) - f
					if not Geometry2D.is_point_in_polygon(p, shape):
						covered = false
						where = "%s (%d, %d)" % [sp, x, y]
	check(covered, "la zone de clic de chaque espèce couvre tous ses dessins %s" % where)
	var t: ResourceNode = _make_tree("saule", "grand", Vector2(-4000, 0))
	var near_top: Vector2 = Vector2(0.0, -Echelle.height_px(20.0) * 0.9)
	check(t.contains_point(t.position + near_top) and not t.contains_point(t.position + near_top * 1.2),
		"on touche le grand saule pleureur jusqu'en haut de son dôme, pas au-dessus")
	check(Ambience.perch_height(t) < -Echelle.height_px(20.0) * 0.6, "l'oiseau se pose en haut du feuillage")
	t.queue_free()

func _check_seasons() -> void:
	var sapin: ResourceNode = _make_tree("sapin", "adulte", Vector2(-4000, 0))
	var bouleau: ResourceNode = _make_tree("bouleau", "adulte", Vector2(-4400, 0))
	var ok: bool = true
	for look: int in 3:
		sapin.set_look(look)
		bouleau.set_look(look)
		ok = ok and sapin._sprite.texture == TreeSizes.texture("sapin", look, "adulte") \
			and bouleau._sprite.texture == TreeSizes.texture("bouleau", look, "adulte")
	check(ok, "chaque saison change le dessin : sapin sous la neige, bouleau nu en hiver")
	sapin.queue_free()
	bouleau.queue_free()

func _check_species_cut() -> void:
	var t: ResourceNode = _make_tree("sapin", "jeune", Vector2(-4000, 0))
	var tex: Texture2D = t._sprite.texture
	t.collect(10)
	check(t.cut_stage() == 1 and t._sprite.texture == tex and is_zero_approx(t._sprite.rotation),
		"un sapin entaillé garde son dessin")
	t.collect(20)
	check(t.cut_stage() == 2 and is_equal_approx(t._sprite.rotation, ResourceNode.LEAN_ANGLE),
		"sous la moitié de son bois, il penche autour de son pied")
	t.collect(20)
	var falling: bool = t.is_falling() and t._falling.texture == tex and t._falling.position == Vector2.ZERO
	var stump: Texture2D = TreeSizes.stump_texture("sapin", "jeune")
	check(falling and t._sprite.texture == stump and is_zero_approx(t._sprite.rotation)
		and t._sprite.scale == Vector2.ONE and t._sprite.offset == TreeSizes.offset_of(stump),
		"au dernier coup, il tombe tout entier depuis son pied et laisse sa souche, à l'échelle 1")
	var start_angle: float = t._falling.rotation
	await wait_until(func() -> bool: return not t.is_falling(), 2.0)
	check(start_angle < ResourceNode.FALL_ANGLE and not t.is_falling(), "puis le tronc tombé s'efface")
	t.queue_free()

## Capture pour le PO : les six espèces, adultes, côte à côte, en été, avec
## un villageois pour l'échelle.
func _show_species() -> void:
	game._narrator_box.close()
	var at: Vector2 = game._tile_to_screen(20, 20)
	for n: ResourceNode in game._resource_nodes:
		if n.position.distance_to(at) < 1400.0:
			n.visible = false
	var made: Array[ResourceNode] = []
	var x: float = -950.0
	for sp: String in TreeSizes.species_ids():
		made.append(_make_tree(sp, "adulte", at + Vector2(x, 0)))
		x += 360.0
	made.append(_make_tree("sapin", "grand", at + Vector2(x - 80.0, 80)))
	made.append(_make_tree("bouleau", "jeune", at + Vector2(-1200, 80)))
	var v: Human = game._villagers[0]
	v.position = at + Vector2(-600, 60)
	v.move_to(v.position)
	await shot("especes", at + Vector2(0, -280), 0.4)
	for t: ResourceNode in made:
		t.queue_free()

func suite_name() -> String:
	return "test_trees"
