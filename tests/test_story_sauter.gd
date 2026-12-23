extends "res://tests/test_story_duel.gd"

## Les quêtes 9 à 11 du chapitre 2 (#269) passées sans y toucher, ou reprises au
## milieu : la suivante trouve toujours ce qu'il lui faut.

func run() -> void:
	await _wake("duel")
	await _check_resumed_duel()
	await _pass_to("digue_ronde")
	check(SkyIslet.holds(hero.position) and not hero.is_aboard() and guide.sky_islet().hood == null, "le duel passé, Ewen est sur l'îlot et le guide est loin")
	await _check_resumed_ring()
	await _pass_to("sil_te_plait")
	check(DikeLine.path_tiles("digue_ronde").all(func(t: Vector2i) -> bool: return game.dike_at(t) != null and game.dike_at(t).holds_water()), "la digue en rond passée, elle est bâtie")
	await _check_resumed_quay()
	guide.scene.skip()
	await frames(3)
	check(not game._villagers.any(func(h: Human) -> bool: return Boar.tile_distance(h.position, SkyIslet.spot("milieu")) < 9.0), "personne n'est oublié sur l'îlot, même debout sur le mur")
	guide.skip()
	await frames(3)
	check(game.game_over and guide.saved_index() == guide.steps.size() and not hero.is_aboard(), "« À suivre… », Ewen à terre")
	SaveGame.delete()

func _pass_to(quest: String) -> void:
	guide.scene.skip()
	await frames(3)
	guide.skip()
	await frames(5)
	check(guide.current() == quest, "la suite : %s" % quest)

func _save_and_resume() -> void:
	SaveGame.pending = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	await _reopen()

func _named(who: String) -> int:
	return game._villagers.filter(func(h: Human) -> bool: return h.first_name == who and h.class_id == "artisan").size()

## Reprise à bord, au large : le navire, l'équipage et les gardes sont là.
func _check_resumed_duel() -> void:
	guide.scene.skip()
	await frames(3)
	var q: QuestDuel = guide.quest
	hero.enter_boat(q.ship)
	await frames(3)
	var people: int = game._villagers.size()
	await _save_and_resume()
	q = guide.quest as QuestDuel
	check(q != null and q.aboard() and q.ship.passengers.size() == 4 and q.guards.size() == 2, "reprise à bord : quatre à bord, deux gardes devant")
	check(game._villagers.size() == people and _named("Tanguy") == 1, "un seul Tanguy, personne en plus")
	check(game.marine.boats.filter(func(b: Boat) -> bool: return b is WarShip).size() == 1, "un seul navire de guerre")

## Reprise en plein chantier : la mer est toujours loin, le tracé est posé.
func _check_resumed_ring() -> void:
	guide.scene.skip()
	await frames(3)
	guide._select_hero()
	guide.quest.takes_order(IsoUtils.tile_to_screen(124.0, 185.0))
	await _pause(1.0)
	await _save_and_resume()
	var q: QuestRing = guide.quest as QuestRing
	check(q != null and q.line.is_laid() and game.get_tsunamis().size() == 1, "reprise au chantier : le tracé est posé, une seule vague attend")
	check(_named("Tanguy") == 1 and guide.sky_islet().soldiers().size() == 3 and SkyIslet.holds(hero.position), "les mêmes, sur l'îlot")
	guide.scene.skip()
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return q.count() > 0, 30.0), "on y retourne")
	Engine.time_scale = 1.0

## Reprise sur le quai : tout le monde y est.
func _check_resumed_quay() -> void:
	guide.scene.skip()
	await _pause(1.5)
	await _save_and_resume()
	var q: QuestPlease = guide.quest as QuestPlease
	guide.scene.skip()
	await _pause(0.5)
	check(q != null and q.kevin != null and Boar.tile_distance(hero.position, q.spot("ewen")) < 4.0, "reprise sur le quai : Kevin attend")
	check(not game._villagers.any(func(h: Human) -> bool: return SkyIslet.holds(h.position)), "personne n'est resté sur l'îlot")
