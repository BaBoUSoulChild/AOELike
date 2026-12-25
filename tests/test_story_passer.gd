extends "res://tests/test_story_fumee.gd"

## Les quêtes 5 à 8 du chapitre 2 (#269) passées sans y toucher, ou reprises au
## milieu : la suivante trouve toujours ce qu'il lui faut.

func run() -> void:
	guide = game.tutorial as StoryGuide
	hero = guide.hero()
	await frames(3)
	guide._open_site()
	guide._site("forge").add_work(hero, INF, 1.0)
	_start("porte_banniere")
	await frames(3)
	guide.skip()
	await frames(3)
	check(guide.current() == "embarquement" and Extra.find(get_tree(), "corentin") != null and not guide.corentin().is_seated(),
		"le porte-bannière passé, Corentin est guéri")
	guide.scene.skip()
	await frames(3)
	guide.skip()
	await frames(3)
	check(game.world_map.visible and game.world_map.chosen == "ilot" and guide.quest_elsewhere() == "camp_vide", "l'embarquement passé, la carte s'ouvre")
	game.world_map.close()
	await frames(3)
	check(game.world_button.visible, "refermée, le bouton de la carte reste")
	await _sail_to("ilot")
	await _check_resumed_camp()
	guide.skip()
	await frames(3)
	check(game.world_map.visible and guide.islet().left() == 0, "le camp passé, les tentes sont tombées")
	await _sail_to("ville")
	await _check_resumed_fire()
	guide.skip()
	await frames(3)
	check(_burning() == 0 and guide.current() == "sorciere", "les feux passés, la ville est réparée")
	guide.skip()
	await frames(3)
	check(guide.current() == "duel" and guide.in_scene(), "la sorcière passée, le duel commence")
	SaveGame.delete()

func _sail_to(place: String) -> void:
	var gone: Array = [false]
	game.leave_scene = func() -> void: gone[0] = true
	if not game.world_map.visible:
		game.open_world_map()
	check(game.world_map.chosen == place, "le voyage vers %s est proposé" % place)
	game.world_map.travel_button.pressed.emit()
	await wait_until(func() -> bool: return gone[0], 8.0)
	await _reopen()

## La partie enregistrée ici, puis reprise.
func _save_and_resume() -> void:
	SaveGame.pending = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	await _reopen()

func _check_resumed_camp() -> void:
	var before: int = game._villagers.size()
	await _save_and_resume()
	check(StoryWorld.here == "ilot" and guide.current() == "camp_vide" and guide.islet().left() == 4, "reprise sur l'îlot : le camp est debout")
	check(game._villagers.size() == before, "avec toute l'armée (%d)" % game._villagers.size())

func _burning() -> int:
	return game._buildings.filter(func(b: Building) -> bool: return b.are_flames_visible()).size()

func _check_resumed_fire() -> void:
	guide.scene.skip()
	await frames(3)
	check(_burning() == 3, "trois feux")
	(guide.quest as QuestLooted).burnt[0].health.heal(INF)
	(guide.quest as QuestLooted).burnt[0]._update_damage_state()
	game._stone = 333
	var artisans: int = guide._artisans().size()
	await _save_and_resume()
	check(guide.current() == "pillage" and guide.quest.count() == 1 and _burning() == 2, "reprise la nuit du pillage : ce qui est sauvé le reste")
	check(game._stone >= 333 and guide._artisans().size() == artisans, "on ne pille pas deux fois")
	guide.scene.skip()
	await frames(3)
