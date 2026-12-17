extends "res://tests/base_test.gd"

## On bâtit là où la forêt a été coupée (retour de la session de test de la
## V1) : une souche ne prend plus la place, et disparaît sous le chantier.

func run() -> void:
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._town_center.position)
	var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(tree.position))
	check(not game.can_place("maison", tile), "un arbre debout prend sa place : pas de maison dessus")
	tree.collect(tree.quantity)
	await frames(2)
	check(tree.is_depleted() and is_instance_valid(tree), "l'arbre est abattu : il reste la souche")
	# une maison de 3 × 3 tuiles posée avec la souche dans un coin, si le reste est libre
	var spot: Vector2i = Vector2i(-1, -1)
	var n: int = BuildingCatalog.footprint_tiles("maison")
	for dx in range(-(n - 1), 1):
		for dy in range(-(n - 1), 1):
			if spot.x < 0 and game.can_place("maison", tile + Vector2i(dx, dy)):
				spot = tile + Vector2i(dx, dy)
	check(spot.x >= 0, "on peut bâtir par-dessus la souche")
	if spot.x < 0:
		return
	game._wood = 1000
	var site: Building = game.place_building("maison", spot)
	await frames(2)
	check(site != null and (not is_instance_valid(tree) or tree.is_queued_for_deletion()),
		"la souche disparaît sous le chantier")
	check(game._occupied_tiles.has(tile), "la tuile de la souche est maintenant celle de la maison")
