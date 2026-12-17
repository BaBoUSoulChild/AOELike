extends "res://tests/base_test.gd"

## Le narrateur discret (#150, bilan avant la V1) : un encadré compact, le
## début du texte seulement, « En savoir plus » pour la suite, une croix pour
## fermer ; il ne couvre jamais la fiche, le menu « Construire » ni la
## mini-carte, sur un écran d'ordinateur (1280 × 720, 1920 × 1080) comme sur
## un téléphone en paysage ; sans place, il attend. Le message de fluidité
## n'est plus dit au joueur (voir test_big_map).

const LONG_TEXT: String = "Cet arbre est entièrement coupé : il n'en reste qu'une souche. Les villageois qui y travaillaient passent d'eux-mêmes à un arbre voisin, à 12 m au plus. S'il n'y en a pas, ils rapportent leur bois à la Maison commune et attendent vos ordres."

func run() -> void:
	_check_default_setting()
	_check_summary()
	await _check_more_and_close()
	var size_before: Vector2i = get_window().size
	for screen: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(844, 390)]:
		get_window().size = screen
		await frames(4)
		await _check_screen(screen)
	get_window().size = size_before
	await frames(3)

func _box() -> NarratorBox:
	return game._narrator_box

func _entry(text: String, first: bool = true, article: String = "") -> Narrator.Entry:
	var e := Narrator.Entry.new()
	e.event = "essai"
	e.text = text
	e.first = first
	e.article = article
	return e

func _clear() -> void:
	while _box().current_text() != "":
		_box().close()

func _check_default_setting() -> void:
	check(Settings.DEFAULT_NARRATION == Settings.Narration.REDUCED,
		"une nouvelle installation commence en narration « Réduite »")

func _check_summary() -> void:
	var short: String = NarratorBox.summary_of(LONG_TEXT)
	check(short.begins_with("Cet arbre est entièrement coupé") and short.length() <= NarratorBox.SUMMARY_CHARS
		and short.length() < LONG_TEXT.length(), "le début du texte : ses premières phrases (« %s »)" % short)
	check(NarratorBox.summary_of("Le jour se lève.") == "Le jour se lève.", "un texte court s'affiche en entier")
	check(NarratorBox.summary_of("À 12 m. Puis 3 h.").length() > 0, "un texte avec des chiffres se coupe sans erreur")

func _check_more_and_close() -> void:
	_clear()
	var box: NarratorBox = _box()
	box.say(_entry(LONG_TEXT, true, "bois"))
	await frames(3)
	check(box.visible and box.shown_text().length() < LONG_TEXT.length() and box.has_more() and box._more.visible
		and box._more.text == NarratorBox.MORE_TEXT, "un long texte : son début, et « En savoir plus »")
	check(box._label.get_visible_line_count() <= NarratorBox.SUMMARY_LINES,
		"l'encadré reste petit : %d lignes de texte" % box._label.get_visible_line_count())
	box._more.pressed.emit()
	await frames(3)
	check(box.visible and box.is_expanded() and box.shown_text().length() >= LONG_TEXT.length() - 4,
		"« En savoir plus » déplie toute la suite")
	check(box._more.visible and box._more.text == NarratorBox.ARTICLE_TEXT, "puis propose l'article de l'encyclopédie")
	box._close.pressed.emit()
	check(not box.visible and box.current_text() == "", "la croix ferme l'encadré")
	box.say(_entry("Le jour se lève sur le village."))
	await frames(2)
	check(box.visible and not box._more.visible, "un texte court sans article : ni lien ni suite")
	_clear()

## L'encadré ne touche ni les fiches, ni le menu, ni la mini-carte.
func _clear_of_ui(screen: Vector2i, what: String) -> void:
	var box: NarratorBox = _box()
	var r: Rect2 = box.get_global_rect()
	var view: Vector2 = box.get_viewport_rect().size
	if box.spot() == NarratorBox.Spot.WAITING:
		check(not box.visible, "%s, %d × %d : pas de place, l'encadré attend" % [what, screen.x, screen.y])
		return
	var hit: String = ""
	for c: Control in box.blockers:
		if is_instance_valid(c) and c.is_visible_in_tree() and c.get_global_rect().intersects(r):
			hit = c.name
	check(box.visible and hit == "" and Rect2(Vector2.ZERO, view).encloses(r),
		"%s, %d × %d : l'encadré (%s) ne couvre rien%s" % [what, screen.x, screen.y,
			"en bas" if box.spot() == NarratorBox.Spot.BOTTOM else "en haut", "" if hit == "" else " (couvre %s)" % hit])

func _check_screen(screen: Vector2i) -> void:
	_clear()
	var box: NarratorBox = _box()
	game._deselect_all()
	await frames(2)
	box.say(_entry(LONG_TEXT, true, "bois"))
	await frames(3)
	check(box.visible and box.spot() == NarratorBox.Spot.BOTTOM, "%d × %d, rien de sélectionné : l'encadré en bas" % [screen.x, screen.y])
	_clear_of_ui(screen, "rien de sélectionné")
	await shot("rien_%dx%d" % [screen.x, screen.y], game._town_center.position, 0.5)
	# un villageois : sa fiche et le menu « Construire »
	var v: Human = game._villagers[0]
	game._select_unit(v)
	game._on_villager_selected(v)
	await frames(4)
	check(game._build_menu.visible, "%d × %d : un villageois sélectionné, le menu « Construire » est ouvert" % [screen.x, screen.y])
	_clear_of_ui(screen, "un villageois et le menu")
	await shot("villageois_%dx%d" % [screen.x, screen.y], game._town_center.position, 0.5)
	# la Maison commune : sa fiche et ses boutons de production
	game._deselect_all()
	game._select_building(game._town_center)
	await frames(4)
	_clear_of_ui(screen, "la Maison commune")
	await shot("town_center_%dx%d" % [screen.x, screen.y], game._town_center.position, 0.5)
	game._select_building(null)
	game._deselect_all()
	await frames(3)
	check(box.visible, "%d × %d : la sélection fermée, l'encadré se montre" % [screen.x, screen.y])
	_clear()
	# sans place nulle part : il attend, et son temps ne passe pas
	var wall := Panel.new()
	wall.position = Vector2.ZERO
	wall.size = box.get_viewport_rect().size
	game.get_node("UILayer").add_child(wall)
	box.blockers.append(wall)
	box.say(_entry("Le jour se lève sur le village."))
	await frames(2)
	var left: float = box._left
	await frames(10)
	check(not box.visible and box.spot() == NarratorBox.Spot.WAITING and box._left == left,
		"%d × %d : sans aucune place, l'encadré attend, son temps de lecture arrêté" % [screen.x, screen.y])
	box.blockers.erase(wall)
	wall.queue_free()
	await frames(3)
	check(box.visible and box.current_text() == "Le jour se lève sur le village.", "la place revenue, il se montre")
	_clear()
