extends "res://tests/base_test.gd"

## Caméra et lisibilité (#128) : zoom de 0,2 à 2,5 ; de loin, pastilles de
## couleur pour les personnages et icônes pour les petites ressources ; un
## arbre ou un bâtiment devant un des siens s'efface en partie.

func run() -> void:
	game._narrator_box.close()
	_check_zoom_range()
	await _check_far_view()
	await _check_see_through_tree()
	await _check_see_through_building()

func _wheel(up: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
	e.pressed = true
	e.position = get_viewport().get_visible_rect().size / 2.0
	cam._handle_mouse_button(e)

func _check_zoom_range() -> void:
	check(is_equal_approx(cam.zoom_min, 0.2) and is_equal_approx(cam.zoom_max, 2.5), "zoom de 0,2 à 2,5")
	cam.zoom = Vector2.ONE
	_wheel(true)
	var in_once: float = cam.zoom.x
	cam.zoom = Vector2(0.3, 0.3)
	_wheel(false)
	var out_far: float = cam.zoom.x
	check(is_equal_approx(in_once, 1.15) and is_equal_approx(out_far, 0.3 / 1.15),
		"chaque cran de molette multiplie ou divise le zoom par 1,15, de près comme de loin (%s, %s)" % [
			SelectionPanel._decimal(in_once, 2), SelectionPanel._decimal(out_far, 2)])
	for i in 30:
		_wheel(false)
	var view: Vector2 = get_viewport().get_visible_rect().size / cam.zoom.x / Echelle.pixels_per_metre()
	check(is_equal_approx(cam.zoom.x, 0.2) and view.x > 150.0,
		"au plus loin (0,2), on voit environ %d × %d m" % [roundi(view.x), roundi(view.y)])
	cam.zoom = Vector2.ONE

func _check_far_view() -> void:
	var v: Human = game._villagers[0]
	cam.zoom = Vector2.ONE
	await frames(2)
	check(not game._lod.visible, "de près, ni pastilles ni icônes")
	cam.zoom = Vector2.ONE * (game.START_ZOOM / 1.15)
	await frames(2)
	check(not game._lod.visible, "un cran plus loin que le zoom de départ, pas encore de pastilles")
	cam.zoom = Vector2(0.25, 0.25)
	await frames(2)
	check(game._lod.visible, "de loin (sous 0,3), la vue de loin s'affiche")
	check(LodLayer.dot_color(v) == LodLayer.COLOR_OWN, "les siens : une pastille bleue")
	v.set_selected(true)
	check(LodLayer.dot_color(v) == LodLayer.COLOR_SELECTED, "sélectionné : sa pastille s'éclaircit")
	v.set_selected(false)
	var gold: ResourceNode = nearest_resource(ResourceNode.Type.GOLD, v.position)
	var wood: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, v.position)
	check(LodLayer.icon_for(gold) != null and LodLayer.icon_for(wood) == null,
		"un rocher d'or a son icône ; un arbre, assez grand pour se voir, n'en a pas")
	var boar := Boar.new()
	check(LodLayer.dot_color(boar) == LodLayer.COLOR_HOSTILE, "un sanglier : une pastille rouge")
	check(LodLayer.head_for(boar) == LodLayer.HEADS["sanglier"], "un sanglier vu de loin : sa tête")
	boar.free()
	# chaque humain montre sa tête dans un médaillon (choix du PO du 19/12/2026)
	check(LodLayer.head_for(v) == LodLayer.HEADS["villageois"], "un villageois vu de loin : sa tête")
	var heads_ok: bool = true
	for id: String in ["villageois", "artisan", "intellectuel", "soldat", "pillard", "chevalier", "sorciere", "sanglier", "cerf", "lapin"]:
		var tex: Texture2D = LodLayer.HEADS.get(id, null)
		heads_ok = heads_ok and tex != null and tex.get_size() == Vector2(28, 38)
	for id: String in ["sanglier", "cerf", "lapin"]:
		var young: Texture2D = LodLayer.YOUNG_HEADS.get(id, null)
		heads_ok = heads_ok and young != null and young.get_size() == Vector2(28, 38)
	check(heads_ok, "une tête de 28 × 38 pour chaque humain (pillard compris), chaque animal et chaque petit")
	var raider := Raider.new()
	raider.faction = Unit.Faction.ENEMY
	check(LodLayer.head_for(raider) == LodLayer.HEADS["soldat"] and LodLayer.dot_color(raider) == LodLayer.COLOR_HOSTILE,
		"un pillard : la tête du soldat, dans un médaillon rouge")
	raider.free()
	var feet: float = v.position.y - LodLayer.medal_center(v, 0.25).y
	check(is_equal_approx(feet * 0.25, LodLayer.MEDAL_RADIUS + LodLayer.MEDAL_RIM),
		"le médaillon se pose sur les pieds, à la même taille à l'écran")
	await shot("vue_de_loin", game._town_center.position + Vector2(300, 200), 0.25)
	cam.zoom = Vector2.ONE

## Un jeune chêne isolé, loin de tout : on enlève d'abord ce que la carte
## aléatoire a posé autour (un rocher ou un buisson passerait avant lui au clic).
func _lone_tree() -> ResourceNode:
	var t := ResourceNode.new()
	t.resource_type = ResourceNode.Type.WOOD
	t.position = game._tile_to_screen(26, 26)
	for n: ResourceNode in game._resource_nodes.duplicate():
		if n.position.distance_to(t.position) < 200.0:
			game._resource_nodes.erase(n)
			n.queue_free()
	game._units_container.add_child(t)
	game._resource_nodes.append(t)
	return t

func _check_see_through_tree() -> void:
	var t: ResourceNode = _lone_tree()
	await frames(1)
	var v: Human = game._villagers[0]
	v.position = t.position + Vector2(0, -30)
	v.move_to(v.position)
	await wait_until(func() -> bool: return t._sprite.modulate.a < game.SEE_THROUGH_ALPHA + 0.01, 2.0)
	check(t._sprite.modulate.a < game.SEE_THROUGH_ALPHA + 0.01,
		"un villageois derrière un arbre : l'arbre s'efface en partie (opacité %s)" % SelectionPanel._decimal(t._sprite.modulate.a, 2))
	check(game._find_resource_at(v.position + Vector2(0, -22)) == t, "le clic, lui, vise toujours l'arbre de devant")
	check(v.has_silhouette() and v._ghost.z_index > 0 and v._ghost.texture == v._sprite.texture
		and v._ghost.frame == v._sprite.frame, "caché, il a sa silhouette par-dessus l'arbre, de la forme de son dessin (#168)")
	var tint: Color = (v._ghost.material as ShaderMaterial).get_shader_parameter("tint")
	check(tint.is_equal_approx(Color(LodLayer.COLOR_OWN, Unit.SILHOUETTE_ALPHA)), "bleue, à 60 %% d'opacité")
	game._deselect_all()
	await shot("transparence_arbre", t.position + Vector2(0, -100), 1.0)
	v.position = t.position + Vector2(0, 60)
	v.move_to(v.position)
	await wait_until(func() -> bool: return is_equal_approx(t._sprite.modulate.a, 1.0), 2.0)
	check(is_equal_approx(t._sprite.modulate.a, 1.0), "devant l'arbre : il redevient opaque")
	check(not v.has_silhouette(), "devant l'arbre : plus de silhouette")
	game._resource_nodes.erase(t)
	t.queue_free()

func _check_see_through_building() -> void:
	var tc: TownCenter = game._town_center
	var v: Human = game._villagers[0]
	v.position = tc.position + Vector2(0, -TownCenter.FOOTPRINT_HALF.y - 20.0)
	v.move_to(v.position)
	await wait_until(func() -> bool: return tc._sprite.modulate.a < 0.6, 2.0)
	check(tc._sprite.modulate.a < 0.6, "derrière la Maison commune : il s'efface en partie")
	v.position = tc.position + Vector2(0, TownCenter.FOOTPRINT_HALF.y + 40.0)
	v.move_to(v.position)
	await wait_until(func() -> bool: return is_equal_approx(tc._sprite.modulate.a, 1.0), 2.0)
	check(is_equal_approx(tc._sprite.modulate.a, 1.0), "devant : il redevient opaque")

func suite_name() -> String:
	return "test_far_view"
