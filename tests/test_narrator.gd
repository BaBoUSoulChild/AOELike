extends "res://tests/base_test.gd"

## Le narrateur, la chronique et le réglage de la narration (#82).

## Événements que le jeu raconte aujourd'hui.
const EVENTS: Array[String] = [
	"debut", "villageois_produit", "population_max", "arbre_abattu", "or_epuise",
	"attaque", "abri", "villageois_mort", "sanglier_abattu", "town_center_detruit",
	"sangliers_vus", "carcasse_vide", "buisson_vide", "meute_charge",
	"town_center_endommage", "town_center_en_feu", "reparation", "reparation_sans_bois",
	"chantier_pose", "construction_finie", "chantier_annule",
	"batiment_endommage", "batiment_en_feu", "batiment_detruit", "maison_finie", "places_perdues", "pierre_epuisee",
	"artisan_produit", "entretien", "entretien_sans_materiaux", "menace_effondrement", "effondrement",
	"reprise_fondations",
]

var _saved_mode: Settings.Narration

func run() -> void:
	_saved_mode = Settings.narration
	Settings.narration = Settings.Narration.FULL
	_check_texts_file()
	await _check_start_and_box()
	await _check_first_then_brief()
	await _check_real_events()
	_check_outdated_texts()
	_check_modes_and_pause()
	await _check_chronicle_panel()
	await _check_title_settings()
	Settings.narration = _saved_mode

func _check_texts_file() -> void:
	var missing: Array[String] = []
	var unknown: Array[String] = []
	var vars: Dictionary = {"population": 3, "max": 10, "cout": 50, "nom": "Nolwenn", "e": "e",
		"il": "elle", "Il": "Elle", "nourriture": 100,
		"alerte": 3, "laisse": 6, "vitesse": "0,5",
		"batiment": "la maison", "Batiment": "La maison", "du_batiment": "de la maison", "be": "e", "qualite": 25, "rendu": "18 bois",
		"part": 60, "travail": 60, "voisinage": 4, "places": 5, "plafond": 50, "artisan": "artisane",
		"il_batiment": "elle", "ressource": "bois", "degats": 20, "baies": ""}
	for e: String in EVENTS:
		var section: String = Narrator.PREFIX + e
		if Recits.all(section, "premiere").is_empty():
			missing.append(e)
		for key: String in ["premiere", "texte"]:
			for t: String in Recits.all(section, key):
				if t.format(vars).contains("{"):
					unknown.append(e)
	check(missing.is_empty(), "chaque événement raconté a son texte de première fois dans recits.cfg %s" % [missing])
	check(unknown.is_empty(), "les textes n'utilisent que des valeurs connues ({population}, {nom}, {e}…) %s" % [unknown])

func _check_start_and_box() -> void:
	var n: Narrator = game._narrator
	var box: NarratorBox = game._narrator_box
	check(n.chronicle.size() >= 1 and n.chronicle[0].event == "debut" and n.chronicle[0].first,
		"en début de partie, le narrateur présente le village")
	check(box.visible and box.current_text() == n.chronicle[0].text, "son texte s'affiche dans l'encadré, en bas")
	await shot("narrateur_debut", game._town_center.position, 1.0)
	check(not get_tree().paused, "le narrateur ne met pas le jeu en pause")
	# un clic le ferme
	var center: Vector2 = box.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = center
		ev.global_position = center
		get_viewport().push_input(ev, true)
		await frames(1)
	check(not box.visible, "un clic sur l'encadré le ferme")
	# il se ferme aussi seul, après le temps de lecture
	var e: Narrator.Entry = game.narrate("sanglier_abattu")
	check(box.visible and box.current_text() == e.text, "un nouveau texte rouvre l'encadré")
	var closed: bool = await wait_until(func() -> bool: return not box.visible,
		NarratorBox.reading_time(e.text) + 0.5)
	check(closed, "il se ferme seul après %d s de lecture" % int(NarratorBox.reading_time(e.text)))

## #106 : un texte devenu faux n'est plus affiché. La Maison commune détruite, le
## narrateur ne dit plus qu'il est endommagé (ni en feu), affiché ou en
## attente ; la chronique, elle, garde tout.
func _check_outdated_texts() -> void:
	var n: Narrator = game._narrator
	var box: NarratorBox = game._narrator_box
	while box.visible:
		box.close()
	var other: Narrator.Entry = n.tell("sangliers_vus", {"nombre": 3})
	var damaged: Narrator.Entry = n.tell("town_center_endommage")
	check(other != null and damaged != null and box.current_text() == other.text and box.waiting_count() == 1,
		"« endommagé » attend derrière un texte d'un autre sujet")
	var burning: Narrator.Entry = n.tell("town_center_en_feu")
	check(box.current_text() == other.text and box.waiting_count() == 1 and box._waiting[0] == burning,
		"« en feu » retire « endommagé » de la file, sans couper le texte de l'autre sujet")
	box.close()
	check(box.current_text() == burning.text, "puis « en feu » s'affiche")
	var destroyed: Narrator.Entry = n.tell("town_center_detruit")
	check(box.current_text() == destroyed.text and box.waiting_count() == 0,
		"la Maison commune détruite : « détruit » prend aussitôt la place de « en feu »")
	check(n.chronicle.has(damaged) and n.chronicle.has(burning), "la chronique garde tout")
	while box.visible:
		box.close()

## La première fois il explique ; ensuite il est bref. Tout est daté.
func _check_first_then_brief() -> void:
	var n: Narrator = game._narrator
	var box: NarratorBox = game._narrator_box
	var dead1: Villager = game._villagers[2]
	dead1.take_damage(1000.0)
	await frames(2)
	var first: Narrator.Entry = n.chronicle.back()
	check(first.event == "villageois_mort" and first.first
		and first.text == Recits.pick("narrateur.villageois_mort", "premiere", RandomNumberGenerator.new()).format(dead1.name_vars()),
		"premier mort : le narrateur l'appelle par son prénom et explique ce que cela change (« %s… »)" % first.text.left(40))
	var dead2: Villager = game._villagers[1]
	dead2.take_damage(1000.0)
	await frames(2)
	var second: Narrator.Entry = n.chronicle.back()
	var briefs: Array[String] = []
	var vars: Dictionary = dead2.name_vars()
	vars["population"] = game._population_total()
	for t: String in Recits.all("narrateur.villageois_mort", "texte"):
		briefs.append(t.format(vars))
	check(second.event == "villageois_mort" and not second.first and briefs.has(second.text),
		"le suivant : une phrase brève (« %s »)" % second.text)
	check(box.current_text() == first.text and box.waiting_count() == 1,
		"un texte qui arrive pendant un autre attend son tour")
	box.close()
	check(box.current_text() == second.text, "puis s'affiche à la fermeture du premier")
	box.close()

## Les événements du jeu passent bien par le narrateur.
func _check_real_events() -> void:
	var n: Narrator = game._narrator
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._town_center.position)
	tree.collect(tree.quantity)
	var boar: Animal = game.spawn_test_boar()
	await frames(1)
	game._villagers[0].take_damage(1.0, boar)
	await frames(1)
	var events: Array[String] = []
	for e: Narrator.Entry in n.chronicle:
		events.append(e.event)
	check(events.has("arbre_abattu") and events.has("attaque"),
		"un arbre abattu, un villageois attaqué : le narrateur le raconte")
	boar.queue_free()
	game._narrator_box.close()
	game._narrator_box.close()

func _check_modes_and_pause() -> void:
	var n: Narrator = game._narrator
	var box: NarratorBox = game._narrator_box
	box.close()
	var a: Narrator.Entry = n.tell("abri")
	var b: Narrator.Entry = n.tell("abri")
	check(a != null and b == null, "un même événement n'est pas redit avant sa pause (30 s pour l'abri)")
	Settings.narration = Settings.Narration.REDUCED
	var size_before: int = n.chronicle.size()
	var brief: Narrator.Entry = n.tell("sanglier_abattu")
	var important: Narrator.Entry = n.tell("villageois_mort")
	var first_time: Narrator.Entry = n.tell("or_epuise")
	check(brief != null and not brief.shown and important.shown and first_time.shown,
		"narration réduite : les premières fois et les grands événements seulement")
	Settings.narration = Settings.Narration.OFF
	var silent: Narrator.Entry = n.tell("population_max")
	check(silent != null and not silent.shown and n.chronicle.size() == size_before + 4,
		"narration coupée : rien ne s'affiche, mais la chronique garde tout")
	Settings.narration = Settings.Narration.FULL
	while box.visible:
		box.close()

func _check_chronicle_panel() -> void:
	var n: Narrator = game._narrator
	var panel: ChroniclePanel = game._chronicle
	game._chronicle_button.pressed.emit()
	await frames(2)
	var lines: Array[String] = panel.lines()
	check(panel.is_open() and get_tree().paused, "le bouton Chronique ouvre la chronique et met le jeu en pause")
	check(lines.size() == n.chronicle.size() and lines[0].begins_with("Mois 1, an 1, ") and lines[0].contains(" · Votre village"),
		"elle liste tout ce qui a été raconté, daté (« %s… »)" % lines[0].left(30))
	await shot("chronique", game._town_center.position, 1.0)
	panel.close()
	check(not panel.is_open() and not get_tree().paused, "Fermer : le jeu reprend")

## Écran titre : le réglage se choisit et se garde.
func _check_title_settings() -> void:
	var menu: Control = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(menu)
	await frames(1)
	menu._settings_button.pressed.emit()
	check(menu._settings_panel.visible, "écran titre : le bouton Réglages ouvre les réglages")
	menu._narration_choice.select(1)
	menu._narration_choice.item_selected.emit(1)
	var cfg := ConfigFile.new()
	cfg.load(Settings.PATH)
	check(Settings.narration == Settings.Narration.REDUCED and int(cfg.get_value("recits", "narration", -1)) == 1,
		"choisir « Réduite » : réglage appliqué et gardé pour les prochaines parties")
	Settings.set_narration(_saved_mode)
	menu.queue_free()
	await frames(1)
