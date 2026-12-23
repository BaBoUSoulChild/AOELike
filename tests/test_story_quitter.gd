extends "res://tests/test_story_duel.gd"

## L'histoire quittée sur l'îlot, la mer au loin (quête 10) : la vague passe,
## les figurants s'en vont, et la partie continue.

func run() -> void:
	await _wake("digue_ronde")
	guide.scene.skip()
	await frames(3)
	var wave: Tsunami = (guide.quest as QuestRing)._wave
	var people: int = game._villagers.size()
	guide.stop()
	await frames(5)
	check(not guide.active and wave.phase != Tsunami.Phase.SIGNS, "la mer revient")
	check(Extra.find(get_tree(), "kevin") == null and Extra.find(get_tree(), "lancier") == null, "Kevin et ses Hérons sont partis")
	Engine.time_scale = 4.0
	check(await wait_until(func() -> bool: return wave.phase == Tsunami.Phase.MUD, 30.0), "puis elle se retire")
	check(game._villagers.size() == people, "personne n'est mort")
	check(not game.marine.boats.any(func(b: Boat) -> bool: return b.aground), "les bateaux flottent")
	Engine.time_scale = 1.0
