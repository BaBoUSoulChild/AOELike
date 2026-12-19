extends "res://tests/base_test.gd"

## Début de partie (#36) : zone libre autour de la Maison commune, aucune ressource
## coincée sous l'interface, extérieur de la carte sombre, villageois de
## départ autour de la Maison commune.

const MAPS: int = 5  # parties générées pour vérifier le placement au hasard

func run() -> void:
	await shot("depart", cam.position, 1.0)
	_check_start_villagers()
	_check_outside_color()
	await _check_resources_clear_of_ui()
	await _check_free_zone()
	_check_title_screen()

## #107 : l'écran d'accueil ne parle plus du chantier (« Sprint 1 »).
func _check_title_screen() -> void:
	var main: Node = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	var texts: Array[String] = []
	for node: Node in main.find_children("*", "Label", true, false):
		texts.append((node as Label).text)
	main.free()
	check(not texts.is_empty() and texts.all(func(t: String) -> bool:
		return not t.contains("Sprint") and not t.contains("Pipeline")),
		"l'écran d'accueil ne parle plus de sprint ni de pipeline %s" % [texts])

func _check_start_villagers() -> void:
	var tc: TownCenter = game._town_center
	var core: Vector2 = TownCenter.FOOTPRINT_HALF + Villager.BODY_HALF * 0.5
	var around: bool = game._villagers.size() == 3
	for v: Villager in game._villagers:
		var d: Vector2 = v.position - tc.position
		var norm: float = absf(d.x) / core.x + absf(d.y) / core.y
		if Echelle.ground_metres(d) > Echelle.metres(TownCenter.FOOTPRINT_TILES) or norm < 1.0 or d.y <= 0.0:
			around = false
			log_line("villageois de départ à %s de la Maison commune" % d)
	check(around, "les 3 villageois de départ sont autour de la Maison commune, devant lui, hors de son emprise")
	var canvas: Transform2D = game.get_viewport().get_canvas_transform()
	var view: Rect2 = game.get_viewport().get_visible_rect()
	var visible: bool = true
	for v: Villager in game._villagers:
		visible = visible and view.has_point(canvas * v.position)
	check(visible, "ils sont visibles dès le démarrage")

func _check_outside_color() -> void:
	var c: Color = RenderingServer.get_default_clear_color()
	check(c.is_equal_approx(game.COLOR_OUTSIDE_MAP) and c.get_luminance() > 0.5 and c.b > c.g,
		"l'extérieur de la carte est une brume lilas unie, sans noir (%s)" % c.to_html(false))

## Pour chaque ressource : la caméra centrée dessus (dans ses limites), son
## dessin est entièrement à l'écran et ne touche aucun élément d'interface.
func _check_resources_clear_of_ui() -> void:
	var ui: Array[Rect2] = _ui_rects()
	var stuck: Array[String] = []
	cam.zoom = Vector2.ONE
	for res: ResourceNode in game._resource_nodes:
		cam.position = Vector2(
			clampf(res.position.x, cam.cam_limit_left, cam.cam_limit_right),
			clampf(res.position.y, cam.cam_limit_top, cam.cam_limit_bottom))
		await frames(1)
		var sprite: Sprite2D = res._sprite
		var xf: Transform2D = sprite.get_global_transform_with_canvas()
		var rect: Rect2 = xf * sprite.get_rect()
		if not get_viewport().get_visible_rect().encloses(rect):
			stuck.append(str(res.position))
			continue
		for r: Rect2 in ui:
			if r.intersects(rect):
				stuck.append(str(res.position))
				break
	cam.position = game._town_center.position
	check(stuck.is_empty(), "les %d ressources peuvent toutes être dégagées de l'interface %s" % [game._resource_nodes.size(), stuck])

## Zone libre : vérifiée sur plusieurs cartes tirées au hasard.
func _check_free_zone() -> void:
	var too_close: int = 0
	var under_ui: int = 0
	var counts_ok: bool = true
	for i in MAPS:
		if i > 0:
			game.queue_free()
			await frames(1)
			await start_game()
		var wood: int = 0
		var gold: int = 0
		var stone: int = 0
		under_ui += await _count_under_ui_at_start(i)
		for res: ResourceNode in game._resource_nodes:
			var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(res.position))
			if game.tc_free_distance(tile) <= game.TC_FREE_RADIUS:
				too_close += 1
				log_line("carte %d : ressource sur la tuile %s, trop près de la Maison commune" % [i, tile])
			match res.resource_type:
				ResourceNode.Type.WOOD:
					wood += 1
				ResourceNode.Type.GOLD:
					gold += 1
				ResourceNode.Type.STONE:
					stone += 1
		counts_ok = counts_ok and wood == game.WOOD_COUNT and gold == game.GOLD_COUNT and stone == game.STONE_COUNT
	check(too_close == 0, "%d cartes : aucune ressource à %d tuiles ou moins de la Maison commune" % [MAPS, game.TC_FREE_RADIUS])
	check(counts_ok, "toujours %d arbres, %d rochers d'or et %d carrières de pierre"
		% [game.WOOD_COUNT, game.GOLD_COUNT, game.STONE_COUNT])
	check(under_ui == 0, "%d cartes : au démarrage, aucune ressource sous l'interface" % MAPS)

func _ui_rects() -> Array[Rect2]:
	var ui: Array[Rect2] = []
	for child: Node in game.get_node("UILayer").get_children():
		if child.is_in_group(NarratorBox.TRANSIENT_GROUP):
			continue  # narrateur, chronique : passagers, ils se referment
		if child is Control and (child as Control).get_global_rect().has_area():
			ui.append((child as Control).get_global_rect())  # même cachés : le pire cas
	return ui

## Ressources dont le dessin touche l'interface, caméra de départ.
func _count_under_ui_at_start(map_index: int) -> int:
	cam.position = game._town_center.position
	cam.zoom = Vector2.ONE
	await frames(1)
	var n: int = 0
	for res: ResourceNode in game._resource_nodes:
		var rect: Rect2 = res._sprite.get_global_transform_with_canvas() * res._sprite.get_rect()
		for r: Rect2 in _ui_rects():
			if r.intersects(rect):
				n += 1
				log_line("carte %d : ressource %s sous l'interface au démarrage (%s %s %s, %s)" % [map_index, res.position, res.resource_type, res.tree_species, res.tree_size, rect])
				break
	return n
