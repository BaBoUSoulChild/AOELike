extends "res://tests/test_story_fumee.gd"

## Le cadre de la quête (demande du PO du 25/12) : le blason garde sa taille,
## tout le reste se fait petit ; « Passer cette quête » et « Quitter
## l'histoire » se rangent derrière « ⋯ ».

const QUESTS: Array[String] = ["entrainement", "digue", "debarquement"]
## Le cadre d'avant : 652 × 120 au débarquement.
const MAX_WIDTH: float = 345.0
const MAX_HEIGHT: float = 135.0

func run() -> void:
	var size_before: Vector2i = get_window().size
	get_window().size = Vector2i(1920, 1080)
	guide = game.tutorial as StoryGuide
	hero = guide.hero()
	await frames(5)
	bao = guide.puppy()
	for quest: String in QUESTS:
		_start(quest)
		await frames(5)
		if guide.in_scene():
			await _end_scene()
		await _pause(0.5)
		await _picture(quest)
		_check_frame(quest)
	await _check_longest()
	await _check_more()
	get_window().size = size_before
	await frames(3)

func _check_frame(what: String) -> void:
	var frame: Rect2 = guide._panel.get_global_rect()
	check(frame.size.x <= MAX_WIDTH and frame.size.y <= MAX_HEIGHT, "%s : un petit cadre (%s)" % [what, frame.size])
	check(get_viewport().get_visible_rect().encloses(frame), "%s : tout entier à l'écran" % what)
	check(guide._crest.size == guide.CREST.get_size(), "%s : le blason garde sa taille" % what)
	check(game._toasts.offset_top >= frame.end.y, "%s : les notifications passent dessous" % what)
	for b: Button in [guide.hero_button, guide.show_button, guide.army_button]:
		if b.visible:
			check(frame.encloses(b.get_global_rect()) and b.size.y >= StoryGuide.BUTTON_HEIGHT, "%s : « %s » se touche au doigt" % [what, b.text])

## La plus longue consigne du chapitre, au doigt et à la souris.
func _check_longest() -> void:
	var longest: String = ""
	for quest: String in guide.steps:
		for key: String in ["souris", "doigt"]:
			var said: Variant = guide.texts().get_value(quest, key, "")
			for line: Variant in (said if said is Array else [said]):
				if str(line).length() > longest.length():
					longest = str(line)
	guide.set_process(false)
	guide._text.text = longest
	await frames(2)
	guide._place_panel()
	await frames(2)
	_check_frame("la plus longue consigne")
	await _picture("longue")
	guide.set_process(true)
	guide._refresh_text()
	await frames(3)

func _check_more() -> void:
	var closed: float = guide._panel.size.y
	check(not guide.skip_button.is_visible_in_tree() and not guide.quit_button.is_visible_in_tree(), "passer et quitter sont rangés")
	guide.more_button.pressed.emit()
	await frames(3)
	check(guide.skip_button.is_visible_in_tree() and guide.quit_button.is_visible_in_tree(), "« ⋯ » les montre")
	check(guide._panel.get_global_rect().encloses(guide.quit_button.get_global_rect()) and guide._panel.size.x <= MAX_WIDTH, "dans le cadre")
	check(game._toasts.offset_top >= guide._panel.get_global_rect().end.y, "les notifications descendent")
	await _picture("ouvert")
	guide.more_button.pressed.emit()
	await frames(3)
	check(not guide.skip_button.is_visible_in_tree() and is_equal_approx(guide._panel.size.y, closed), "un second tap les range")
	guide.more_button.pressed.emit()
	guide.skip_button.pressed.emit()
	await frames(3)
	check(not guide.skip_button.is_visible_in_tree(), "la quête suivante les trouve rangés")
