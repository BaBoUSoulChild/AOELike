extends "res://tests/test_story_fumee.gd"

## Ewen vient prendre l'épée du ciel : la forge touche le champ d'une ferme
## (retour du PO du 25/12). Il ne se confond ni avec la clôture, ni avec le
## métal posé dans la cour, ni avec l'artisan déjà à la porte ; et la terre
## d'un champ ne cache jamais les pieds de celui qui y marche.

var forge: Forge

func run() -> void:
	guide = game.tutorial as StoryGuide
	hero = guide.hero()
	await frames(3)
	guide._open_site()
	guide._site("forge").add_work(hero, INF, 1.0)
	await frames(3)
	_start("epee")
	forge = guide._the_forge()
	await _check_door()
	await _check_field()
	SaveGame.delete()

func _view(shot_name: String, at: Vector2, zoom: float) -> void:
	game.get_node("UILayer").visible = false
	guide.visible = false
	await shot(shot_name, at, zoom)
	guide.visible = true
	game.get_node("UILayer").visible = true

func _check_door() -> void:
	var smith: Human = guide._artisans()[0]
	for a: Human in guide._artisans():
		a.leave_workshop()
		a.stop()
	smith.position = forge.door()
	forge.stock["arme"] = 1
	hero.position = forge.door() + Vector2(260.0, 60.0)
	check(hero.go_equip(forge), "Ewen va prendre l'épée")
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return hero.sky_weapon, 30.0), "il porte l'épée du ciel")
	await _pause(3.0)
	Engine.time_scale = 1.0
	check(absf(hero.position.x - smith.position.x) > 32.0, "il se tient à côté de l'artisan, sans le couvrir (%d px)"
		% roundi(absf(hero.position.x - smith.position.x)))
	for who: Human in [hero, smith]:
		check(game.farms().all(func(f: Farm) -> bool: return not f.contains_point(who.position)), "%s n'est pas dans le champ voisin" % who.first_name)
		check(who.position.x - forge.position.x > 60.0, "%s n'est pas devant le métal de la cour" % who.first_name)
	hero.set_selected(true)
	await _view("porte", forge.position + Vector2(40.0, 60.0), 1.8)
	# le côté droit bouché : on passe par la pointe
	var right: Vector2 = forge.door()
	var cells: Array[Vector2i] = [PathGrid.cell_of(right)]
	PathGrid.current.block_cells(cells, 1)
	check(forge.door() != right and not PathGrid.current.is_blocked_at(forge.door()), "le côté droit bouché, on entre par la pointe")
	PathGrid.current.block_cells(cells, -1)
	check(forge.door() == right, "libéré, on y revient")

func _check_field() -> void:
	var farm: Farm = game.farms()[0]
	var h: Vector2 = farm.get_footprint_half()
	# dans la moitié haute du champ, et juste derrière la clôture
	hero.position = farm.position + Vector2(40.0, -h.y * 0.7)
	hero.stop()
	var other: Human = guide._artisans()[0]
	other.position = farm.position + Vector2(h.x * 0.4, -h.y * 0.6 - 10.0)
	other.stop()
	await frames(5)
	check(farm.y_sort_enabled and farm._soil.global_position.y < hero.position.y, "la terre du champ est dessinée sous Ewen")
	var at: float = hero.position.x - farm.position.x
	for who: Human in [hero, other]:
		at = who.position.x - farm.position.x
		var part: Sprite2D = farm._fence[floori((at + Farm.CANVAS.x * 0.5) / Farm.FENCE_STEP)]
		check((part.global_position.y > who.position.y) == (who == other), "la clôture passe %s %s"
			% ["devant" if who == other else "derrière", who.first_name])
	check(game._villagers_at(hero.position + Vector2(0.0, -25.0)).has(hero), "et on le sélectionne d'un clic")
	await _view("champ", farm.position + Vector2(100.0, -h.y * 0.65), 1.8)
