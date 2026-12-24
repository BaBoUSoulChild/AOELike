extends "res://tests/test_story_kevin.gd"

## Le mode Histoire : la bannière reçoit l'ordre quoi qu'il y ait à son pied
## (partie du PO du 24/12, quête « Six voiles grises » : un buisson déjà
## cueilli recouvrait le pied, chaque tap répondait « Ressource épuisée »).

func run() -> void:
	guide = game.tutorial as StoryGuide
	hero = guide.hero()
	await frames(3)
	guide.index = guide.steps.find("kevin")
	guide._enter_step()
	await frames(3)
	game.sound_alarm()
	await wait_until(func() -> bool: return guide._joined, 5.0)
	var bushes: Array[ResourceNode] = []
	# les mêmes places que sur sa capture
	for t: Vector2i in [Vector2i(117, 136), Vector2i(116, 136), Vector2i(115, 136), Vector2i(116, 137), Vector2i(117, 137), Vector2i(118, 136)]:
		game.clear_area(t, Vector2i.ONE)
		bushes.append(game._add_resource(ResourceNode.Type.FOOD, t, true))
	await _reach("un buisson plein à son pied")
	for b: ResourceNode in bushes:
		b.collect(100000)
	await frames(3)
	check(bushes[0].is_depleted() and game._depleted_resource_at(guide._flag.position) != null, "les baies sont cueillies, le buisson couvre le pied")
	await _reach("un buisson cueilli à son pied")
	var house: Building = game.add_camp_building("maison", Vector2i(115, 135), Unit.Faction.PLAYER)
	await frames(3)
	check(PathGrid.current.is_blocked_at(guide._flag.position), "une maison bâtie sur la bannière")
	await _reach("une maison à sa place")
	house.queue_free()

## Ewen, deux tuiles plus loin, reçoit un tap sur le tissu, et arrive.
func _reach(what: String) -> void:
	hero.stop()
	hero.position = guide._flag.position + IsoUtils.tile_to_screen(3.0, -4.0)
	await frames(3)
	check(not guide._near_flag(), "Ewen est loin : %s" % what)
	guide._select_hero()
	game.fold_panels()
	await frames(2)
	game._handle_tap(guide._flag.position + Vector2(0.0, -60.0))
	check(hero.is_move_ordered(), "un tap sur la bannière : il y va")
	check(await wait_until(func() -> bool: return not hero._moving and guide._near_flag(), 15.0), "et il y est (%.2f tuile)" % Boar.tile_distance(hero.position, guide._flag.position))
