extends "res://tests/base_test.gd"

## Bulles des personnages, prénoms bretons et humeur (#83).

var _saved_bubbles: Settings.BubbleMode
var _saved_narration: Settings.Narration

func run() -> void:
	_saved_bubbles = Settings.bubbles
	_saved_narration = Settings.narration
	Settings.bubbles = Settings.BubbleMode.ALL
	Settings.narration = Settings.Narration.FULL
	game._narrator_box.close()
	_check_names()
	await _check_click_and_panel()
	await _check_order_reply()
	await _check_attack_pain_fear()
	await _check_animal_and_victory()
	await _check_anti_chatter()
	await _check_settings()
	await _check_mourning()
	await _check_chronicle_names()
	await _check_title_setting()
	Settings.bubbles = _saved_bubbles
	Settings.narration = _saved_narration

func _bubbles() -> Bubbles:
	return game._bubbles

## Toutes les phrases possibles d'une réplique, accordées pour ce personnage.
func _lines(kind: String, key: String, u: Unit, vars: Dictionary = {}) -> Array[String]:
	var all_vars: Dictionary = u.name_vars()
	all_vars.merge(vars, true)
	var out: Array[String] = []
	for t: String in Recits.all("bulles." + kind, key):
		out.append(t.format(all_vars))
	return out

func _own_key(u: Unit) -> String:
	return "courageux" if u.is_brave() else "peureux"

# --- Prénoms -------------------------------------------------------------------
func _check_names() -> void:
	var boys: Array[String] = Recits.all("prenoms", "garcons")
	var girls: Array[String] = Recits.all("prenoms", "filles")
	check(boys.size() == 21 and girls.size() == 17 and boys.has("Erwan") and girls.has("Nolwenn"),
		"la liste du PO : 21 prénoms de garçons, 17 de filles")
	var names: Array[String] = []
	var ok: bool = true
	for v: Villager in game._villagers:
		names.append(v.first_name)
		ok = ok and (girls.has(v.first_name) if v.female else boys.has(v.first_name))
	check(ok and names.size() == 3, "chaque villageois a un prénom breton, de fille ou de garçon (%s)" % [names])
	check(names[0] != names[1] and names[1] != names[2] and names[0] != names[2], "pas deux fois le même prénom au village")
	var used: Array = girls.duplicate()
	used.erase("Awen")
	check(Human.pick_name(true, used) == "Awen", "un prénom déjà porté n'est repris que si tous le sont")
	var girls_count: int = 0
	for i in 400:
		var h := Human.new()
		h.class_id = "villageois"
		h.position = game._town_center.position + Vector2(4000, 4000)
		game._units_container.add_child(h)
		if h.female:
			girls_count += 1
		h.queue_free()
	await frames(1)
	check(girls_count > 150 and girls_count < 250, "garçon ou fille : une chance sur deux (%d filles sur 400)" % girls_count)
	var v: Villager = game._villagers[0]
	v.female = true
	var label_f: String = v.get_class_label()
	v.female = false
	check(label_f == "Villageoise" and v.get_class_label() == "Villageois", "une fille est « Villageoise »")

# --- Clic : comment je vais ; le panneau ----------------------------------------
func _check_click_and_panel() -> void:
	var v: Villager = game._villagers[0]
	game._deselect_all()
	game._handle_select(v.position)
	await frames(2)
	var b: SpeechBubble = _bubbles().bubble_of(v)
	check(b != null and _lines("etat", "bien", v).has(b.text()),
		"un clic sur un villageois : il dit comment il va (« %s »)" % (b.text() if b != null else ""))
	var panel: SelectionPanel = game._selection_panel
	check(panel._title.text == v.first_name and panel._face.visible
		and panel.get_value_text("humeur") == ("contente" if v.female else "content")
		and panel._face.level == Mood.Level.CONTENT,
		"le panneau : son prénom, un visage souriant, humeur « %s »" % panel.get_value_text("humeur"))
	check(_ignores_mouse(b), "une bulle ne prend jamais un clic")
	# elle suit sa tête
	v.position += Vector2(40, 20)
	await frames(2)
	var head: Vector2 = _bubbles()._head(v)
	check(absf(b.position.x + b.size.x * 0.5 - head.x) < 2.0 and absf(b.position.y + b.size.y + SpeechBubble.TAIL.y - head.y) < 2.0,
		"la bulle suit le personnage, sa pointe sur sa tête")
	await shot("bulle_clic", v.position, 1.0)
	_bubbles().clear()

func _ignores_mouse(c: Control) -> bool:
	if c == null or c.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		return false
	for child: Node in c.get_children():
		if child is Control and not _ignores_mouse(child as Control):
			return false
	return true

# --- Réponse à un ordre ---------------------------------------------------------
func _check_order_reply() -> void:
	game._deselect_all()
	for v: Villager in game._villagers:
		v.set_selected(true)
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._town_center.position)
	game._handle_right_action(tree.position)
	await frames(1)
	var replies: Array[SpeechBubble] = []
	for b: SpeechBubble in _bubbles().shown():
		if b.kind == "ordre_bois":
			replies.append(b)
	check(replies.size() == 1 and _lines("ordre_bois", "texte", replies[0].unit).has(replies[0].text()),
		"ordre à trois villageois : un seul répond (« %s »)" % (replies[0].text() if replies.size() == 1 else "?"))
	game._handle_right_action(tree.position)
	game._handle_right_action(game._town_center.position + Vector2(300, 150))
	await frames(1)
	check(_bubbles().shown().size() == 1 and _bubbles().shown()[0] == replies[0],
		"des ordres en rafale : pas de nouvelle réponse avant 3 secondes")
	_bubbles().clear()
	for v: Villager in game._villagers:
		v.stop()
	game._deselect_all()

# --- Attaque, douleur, peur -----------------------------------------------------
func _check_attack_pain_fear() -> void:
	var v: Villager = game._villagers[1]
	var boar: Animal = game.spawn_test_boar()
	boar.wander_pause_min = 600.0
	boar.wander_pause_max = 600.0
	await frames(1)
	v.take_damage(5.0, boar)
	var b: SpeechBubble = _bubbles().bubble_of(v)
	check(b != null and b.kind == "attaque" and _lines("attaque", _own_key(v), v).has(b.text()),
		"attaqué : il crie, selon son caractère (%s : « %s »)" % [_own_key(v), b.text() if b != null else ""])
	check(v.mood.has_feeling("peur"), "il a peur")
	await frames(1)
	var says: String = v.how_i_feel()
	check(says == "J'ai peur et j'ai mal.", "un clic sur lui : « %s »" % says)
	var expected: Mood.Level = Mood.Level.UNHAPPY if not v.is_brave() else Mood.Level.NEUTRAL
	check(v.mood.level() == expected,
		"son humeur baisse : %s (%d)" % ["mécontent" if expected == Mood.Level.UNHAPPY else "neutre", roundi(v.mood.value())])
	# un nouveau coup : la douleur prend le relais du cri
	_bubbles().clear()
	v.take_damage(2.0, boar)
	b = _bubbles().bubble_of(v)
	check(b != null and b.kind == "douleur" and _lines("douleur", _own_key(v), v).has(b.text()),
		"un coup de plus : « %s »" % (b.text() if b != null else ""))
	v.stop()
	boar.queue_free()
	await frames(1)
	_bubbles().clear()
	v.health.heal(100.0)
	v.mood = Mood.new()

# --- Animaux et victoire --------------------------------------------------------
func _check_animal_and_victory() -> void:
	var boar: Animal = game.spawn_test_boar()
	boar.wander_pause_min = 600.0
	boar.wander_pause_max = 600.0
	await frames(1)
	var v: Villager = game._villagers[0]
	boar._react_to_attack(v)
	var b: SpeechBubble = _bubbles().bubble_of(boar)
	check(b != null and b.text() == "!!", "un sanglier qui charge : « !! » au-dessus de lui")
	boar.stop()
	_bubbles().clear()
	v.position = boar.position + Vector2(-60, 0)
	v.stop()
	boar.take_damage(1000.0, v)
	b = _bubbles().bubble_of(v)
	check(b != null and b.kind == "victoire" and v.mood.has_feeling("joie"),
		"le sanglier abattu : « %s », et la joie de ceux qui sont près" % (b.text() if b != null else ""))
	await wait_until(func() -> bool: return false, 0.3)  # fin du fondu
	await shot("bulles_victoire", v.position, 1.0)
	_bubbles().clear()

# --- Pas de bavardage -----------------------------------------------------------
func _check_anti_chatter() -> void:
	var v: Villager = game._villagers[0]
	var first: SpeechBubble = game.speak(v, "victoire")
	check(first == null, "la même réplique n'est pas redite avant sa pause")
	# cinq personnages veulent parler : quatre bulles au plus
	var tc: Vector2i = game.TC_TILE
	game._spawn_villager_at(tc.x + 2, tc.y + 2)
	game._spawn_villager_at(tc.x - 1, tc.y + 2)
	await frames(1)
	var spoken: int = 0
	for u: Villager in game._villagers:
		u.stop()
		if game.speak(u, "arrivee") != null:
			spoken += 1
	check(game._villagers.size() == 5 and spoken == 4 and _bubbles().shown().size() == Bubbles.MAX_SHOWN,
		"cinq veulent parler : %d bulles seulement" % _bubbles().shown().size())
	var last: Villager = game._villagers[4]
	var urgent: SpeechBubble = game.speak(last, "douleur")
	check(urgent != null and _bubbles().shown().size() == Bubbles.MAX_SHOWN,
		"une bulle importante prend la place d'une autre")
	await wait_until(func() -> bool: return false, 0.3)  # fin du fondu
	await shot("bulles_quatre", game._town_center.position, 1.0)
	_bubbles().clear()
	# hors de l'écran, ou à l'abri : il ne parle pas
	var far: Villager = game._villagers[3]
	far.position = game._town_center.position + Vector2(2000, 0)
	check(game.speak(far, "douleur") == null, "un personnage hors de l'écran ne parle pas")
	far.visible = false
	far.position = game._town_center.position + Vector2(300, 150)
	check(game.speak(far, "douleur") == null, "ni à l'abri dans la Maison commune")
	far.visible = true

# --- Réglage --------------------------------------------------------------------
func _check_settings() -> void:
	var v: Villager = game._villagers[2]
	Settings.bubbles = Settings.BubbleMode.IMPORTANT
	var minor: SpeechBubble = game.speak(v, "ordre_deplacement")
	var major: SpeechBubble = game.speak(v, "deuil", {"camarade": "Yann"})
	check(minor == null and major != null and major.text().contains("Yann"),
		"réglage « Importantes » : pas de réponse aux ordres, mais le deuil oui")
	_bubbles().clear()
	Settings.bubbles = Settings.BubbleMode.NONE
	check(game.speak(game._villagers[1], "douleur") == null, "réglage « Aucune » : personne ne parle")
	Settings.bubbles = Settings.BubbleMode.ALL

# --- Deuil ----------------------------------------------------------------------
func _check_mourning() -> void:
	_bubbles().clear()
	var dead: Villager = game._villagers[0]
	var name: String = dead.first_name
	dead.take_damage(1000.0)
	await frames(1)
	var sad: bool = true
	var mourner: SpeechBubble = null
	for w: Villager in game._villagers:
		sad = sad and w.mood.has_feeling("deuil")
		var b: SpeechBubble = _bubbles().bubble_of(w)
		if b != null and b.kind == "deuil":
			mourner = b
	check(sad, "un villageois meurt : tout le village est en deuil")
	check(mourner != null and mourner.text().contains(name), "le plus proche pleure %s (« %s »)" % [name, mourner.text() if mourner != null else ""])
	var w0: Villager = game._villagers[0]
	check(w0.how_i_feel().contains("je pense à " + name) or w0.how_i_feel().begins_with("Je pense à " + name),
		"un clic sur un autre : « %s »" % w0.how_i_feel())
	_bubbles().clear()

# --- La chronique dit les prénoms ------------------------------------------------
func _check_chronicle_names() -> void:
	var n: Narrator = game._narrator
	game._wood = 500
	game._on_villager_produced()
	var e1: Narrator.Entry = n.chronicle.back()
	game._on_villager_produced()
	var e2: Narrator.Entry = n.chronicle.back()
	var newcomer: Villager = game._villagers.back()
	check(e1.event == "villageois_produit" and e1.shown and e1.first, "une naissance : le narrateur l'annonce la première fois")
	check(e2.event == "villageois_produit" and not e2.shown and e2.text == "%s rejoint le village." % newcomer.first_name,
		"les suivantes vont dans la chronique sans s'afficher (« %s »)" % e2.text)
	var b: SpeechBubble = _bubbles().bubble_of(newcomer)
	check(b != null and b.kind == "arrivee", "le nouveau venu se présente (« %s »)" % (b.text() if b != null else ""))
	game._narrator_box.close()
	game._narrator_box.close()

# --- Écran titre ----------------------------------------------------------------
func _check_title_setting() -> void:
	var menu: Control = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(menu)
	await frames(1)
	menu._bubbles_choice.select(1)
	menu._bubbles_choice.item_selected.emit(1)
	var cfg := ConfigFile.new()
	cfg.load(Settings.PATH)
	check(Settings.bubbles == Settings.BubbleMode.IMPORTANT and int(cfg.get_value("recits", "bulles", -1)) == 1,
		"écran titre : le réglage « Bulles » se choisit et se garde")
	Settings.set_bubbles(_saved_bubbles)
	menu.queue_free()
	await frames(1)
