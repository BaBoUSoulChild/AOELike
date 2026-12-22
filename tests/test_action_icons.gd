extends "res://tests/base_test.gd"

## L'icône d'action (#151) : au-dessus de chaque villageois, ce qu'il fait ;
## la même taille à l'écran à tous les zooms, vue de loin comprise ; un
## réglage la cache. Et le zoom de départ, plus proche (0,7).

func wants_berries() -> bool:
	return true

func run() -> void:
	# les dessins : ce que vise le personnage, 18 × 18, montrés à l'échelle 1
	var sizes_ok: bool = ActionIcons.TEXTURES.size() == 14
	for key: String in ActionIcons.TEXTURES:
		sizes_ok = sizes_ok and (ActionIcons.TEXTURES[key] as Texture2D).get_size() == Vector2(18, 18)
		sizes_ok = sizes_ok and SelectionPanel.TASK_WORDS.has(key)
	check(sizes_ok, "quatorze icônes de 18 × 18, chacune avec sa tâche en mots dans la fiche")
	check(is_equal_approx(game.START_ZOOM, 0.45), "zoom de départ : 0,45 (audit de la V1, #166)")
	var icons: ActionIcons = game._action_icons
	check(icons != null and icons.is_inside_tree(), "la couche des icônes d'action est en place")
	var tc: TownCenter = game._town_center
	var v: Human = game._villagers[0]
	check(v.activity() == "" and ActionIcons.icon_for(v) == null, "un villageois sans ordre : pas d'icône")
	await _check_gather(v, nearest_resource(ResourceNode.Type.WOOD, tc.position), "bois", "du bois")
	await _check_gather(v, nearest_resource(ResourceNode.Type.GOLD, tc.position), "or", "de l'or")
	await _check_gather(v, nearest_resource(ResourceNode.Type.STONE, tc.position), "pierre", "de la pierre")
	var spot: Vector2i = free_site("maison", game.TC_TILE + Vector2i(6, 2))
	var vein: ResourceNode = game._add_resource(ResourceNode.Type.METAL, spot, false, TreeSizes.DEFAULT, TreeSizes.DEFAULT_SPECIES, 0, 60)
	await _check_gather(v, vein, "metal", "du métal céleste")
	game._resource_nodes.erase(vein)
	vein.queue_free()
	v.stop()
	await frames(1)
	var bush: ResourceNode = null
	for n: ResourceNode in game._resource_nodes:
		if n.berries and not n.is_depleted() and (bush == null or n.position.distance_to(tc.position) < bush.position.distance_to(tc.position)):
			bush = n
	await _check_gather(v, bush, "baies", "des baies")
	# construire : la charpente
	var site_tile: Vector2i = free_site("maison", game.TC_TILE + Vector2i(5, 5))
	var site: Building = game.place_building("maison", site_tile)
	check(site != null, "un chantier de maison est posé")
	if site != null:
		v.go_build(site)
		await frames(2)
		check(v.activity() == "chantier" and ActionIcons.icon_for(v) == ActionIcons.TEXTURES["chantier"],
			"un bâtisseur : la charpente")
	# l'entraînement : le mannequin
	v.stop_build()
	v.move_to(v.position)
	await frames(2)
	if v.start_training():
		await frames(2)
		check(v.activity() == "entrainement", "à l'entraînement : le mannequin")
	# taille à l'écran : la même à tous les zooms, au-dessus de la tête ou, en
	# vue de loin, en haut à droite du médaillon
	var near: Vector2 = ActionIcons.badge_center(v, 1.0)
	var far: Vector2 = ActionIcons.badge_center(v, 0.2)
	check(v.position.y - near.y >= ActionIcons.HEAD, "au zoom 1, la pastille est au-dessus de la tête")
	var medal: Vector2 = LodLayer.medal_center(v, 0.2)
	check(far.x > medal.x and far.y < medal.y,
		"vue de loin (zoom 0,2) : la pastille se pose en haut à droite du médaillon")
	cam.zoom = Vector2(0.2, 0.2)
	await frames(2)
	check(icons.visible and game._lod.visible, "vue de loin : les icônes restent affichées")
	await shot("loin", v.position, 0.2)
	cam.zoom = Vector2.ONE
	await shot("pres", v.position, 1.0)
	# le réglage
	var keep: bool = Settings.action_icons
	Settings.action_icons = false
	await frames(2)
	check(not icons.visible, "le réglage « Icônes d'action » les cache")
	Settings.action_icons = keep
	await frames(2)
	check(icons.visible == keep, "et les remontre")
	game._game_menu.open()
	check(game._game_menu.icons_check.button_pressed == keep, "le menu de la partie montre le réglage")
	game._game_menu.close()

func _check_gather(v: Human, node: ResourceNode, icon: String, what: String) -> void:
	if node == null:
		check(false, "une ressource pour récolter %s" % what)
		return
	v.go_collect(node, game._town_center.get_deposit_position())
	var ok: bool = await wait_until(func() -> bool: return v.activity() == icon, 5.0)
	check(ok and ActionIcons.icon_for(v) == ActionIcons.TEXTURES[icon], "récolter %s : l'icône « %s »" % [what, icon])
