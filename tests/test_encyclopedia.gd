extends "res://tests/base_test.gd"

## L'encyclopédie du jeu (#84).

const SECTIONS: Array[String] = ["## Ce que c'est", "## Comment ça marche", "## Ce que ça change", "## Comment en tirer parti"]

func run() -> void:
	_check_files()
	_check_values()
	await _check_narrator_link()
	await _check_game_button_and_links()
	await _check_chronicle_link()
	await _check_title_screen()

# --- Les fichiers ---------------------------------------------------------------
func _check_files() -> void:
	var ids: Array[String] = Encyclopedia.article_ids()
	var themes: Array[String] = []
	for t: Dictionary in Encyclopedia.themes():
		themes.append(t["titre"])
	check(themes.size() >= 5 and ids.size() >= 10, "le sommaire : %d thèmes, %d articles (%s)" % [themes.size(), ids.size(), ", ".join(PackedStringArray(themes))])
	var missing: Array[String] = []
	for id: String in ids:
		if not Encyclopedia.has_article(id):
			missing.append(id)
	check(missing.is_empty(), "chaque article du sommaire a son fichier %s" % [missing])
	var orphans: Array[String] = []
	for f: String in DirAccess.get_files_at(Encyclopedia.DIR):
		if f.ends_with(".md") and not ids.has(f.get_basename()):
			orphans.append(f)
	check(orphans.is_empty(), "aucun fichier oublié hors du sommaire %s" % [orphans])
	var bad_shape: Array[String] = []
	var bad_values: Array[String] = []
	var bad_links: Array[String] = []
	var bad_images: Array[String] = []
	var link_re := RegEx.create_from_string("\\]\\(([a-z0-9-]+)\\)")
	var img_re := RegEx.create_from_string("!\\[[^\\]]*\\]\\(([^)]+)\\)")
	for id: String in ids:
		var src: String = Encyclopedia.source(id)
		var ok: bool = src.begins_with("# ")
		for s: String in SECTIONS:
			ok = ok and src.contains(s)
		if not ok:
			bad_shape.append(id)
		for v: String in Encyclopedia.unknown_values(id):
			bad_values.append("%s:{%s}" % [id, v])
		for m: RegExMatch in link_re.search_all(src):
			if not Encyclopedia.has_article(m.get_string(1)):
				bad_links.append("%s→%s" % [id, m.get_string(1)])
		for m: RegExMatch in img_re.search_all(src):
			if not ResourceLoader.exists(m.get_string(1)):
				bad_images.append(m.get_string(1))
		if Encyclopedia.to_bbcode(id).contains("{"):
			bad_values.append(id)
	check(bad_shape.is_empty(), "chaque article : un titre, puis ce que c'est, comment ça marche, ce que ça change, comment en tirer parti %s" % [bad_shape])
	check(bad_values.is_empty(), "tous les chiffres entre accolades sont connus %s" % [bad_values])
	check(bad_links.is_empty() and bad_images.is_empty(), "les liens mènent à des articles, les illustrations existent %s %s" % [bad_links, bad_images])
	var narrator_links: Array[String] = []
	for section: String in Recits.sections(Narrator.PREFIX):
		var a: String = str(Recits.value(section, "article", ""))
		if a == "" or not Encyclopedia.has_article(a):
			narrator_links.append(section)
	check(narrator_links.is_empty(), "chaque texte du narrateur mène à un article %s" % [narrator_links])
	# #105 : une légende sur sa propre ligne, sous l'image, jamais à côté
	var lines: PackedStringArray = Encyclopedia.to_bbcode("sanglier").split("\n")
	var img_line: int = -1
	for i in lines.size():
		if lines[i].contains("[img"):
			img_line = i
			break
	check(img_line >= 0 and lines[img_line].ends_with("[/img]")
		and lines[img_line + 1] == "[i]La charge, en quatre temps[/i]",
		"la légende d'une image est sous elle, sur sa propre ligne (« La charge, en quatre temps »)")

## Les chiffres viennent des fichiers de réglages.
func _check_values() -> void:
	var sheet: Dictionary = UnitStats.class_sheet("villageois")
	check(Encyclopedia.value_text("villageois.pv") == str(sheet["pv"])
		and Encyclopedia.value_text("villageois.cadence") == "1,5"
		and Encyclopedia.value_text("jeu.cout_villageois") == Costs.text(game.villager_cost())
		and Encyclopedia.value_text("villageois.charge") == "30"
		and Encyclopedia.value_text("ressource.quantite") == "100",
		"les chiffres sont lus dans les réglages : PV %s, cadence %s, prix %s, charge %s"
		% [Encyclopedia.value_text("villageois.pv"), Encyclopedia.value_text("villageois.cadence"),
			Encyclopedia.value_text("jeu.cout_villageois"), Encyclopedia.value_text("villageois.charge")])
	var text: String = Encyclopedia.to_bbcode("combat")
	check(text.contains("ne lui retire que %d points" % roundi(UnitStats.damage(float(sheet["attaque"]), float(UnitStats.class_sheet("sanglier")["defense"])))),
		"les dégâts d'un villageois sur un sanglier sont calculés (attaque moins défense)")
	# un « » » ne reste jamais seul en début de ligne (recette du sprint 12)
	var cal: String = Encyclopedia.to_bbcode("calendrier")
	check(not cal.contains(" »") and not cal.contains("« ") and cal.contains("«" + Encyclopedia.NBSP + "Jour 2 · Mois 3 · An 1" + Encyclopedia.NBSP + "»"),
		"guillemets et deux-points tiennent au mot par une espace insécable")
	# sur le web, Godot coupe à toute espace, même insécable : on écrit un
	# caractère qui n'en est pas une, que la police des symboles dessine
	# (recette du sprint 13)
	var symbols: Font = load(Settings.SYMBOL_FONT) as Font
	check(symbols != null and symbols.has_char(Encyclopedia.NBSP.unicode_at(0)),
		"la police des symboles dessine l'espace insécable")

# --- En jeu ---------------------------------------------------------------------
func _check_narrator_link() -> void:
	var box: NarratorBox = game._narrator_box
	var enc: EncyclopediaPanel = game._encyclopedia
	check(box.visible and box.current_article() == "bien-commencer" and box._more.visible,
		"le premier texte du narrateur propose « En savoir plus »")
	# le narrateur discret (#150) : le premier clic déplie la suite, le second
	# ouvre l'article
	box._more.pressed.emit()
	await frames(1)
	check(box.visible and box.is_expanded() and not enc.is_open(), "« En savoir plus » déplie d'abord tout le texte")
	box._more.pressed.emit()
	await frames(1)
	check(enc.is_open() and enc.current_article() == "bien-commencer" and get_tree().paused and not box.visible,
		"« En savoir plus » : l'article s'ouvre, le jeu est en pause, l'encadré se ferme")
	check(enc.page_text().contains("%d villageois, %d nourriture et %d bois" % [game.STARTING_VILLAGERS, game.STARTING_FOOD, game.STARTING_WOOD]),
		"l'article donne les vrais chiffres du jeu")
	await shot("encyclopedie_bien_commencer", game._town_center.position, 1.0)
	enc.close()
	check(not enc.is_open() and not get_tree().paused, "Fermer : le jeu reprend")
	var e: Narrator.Entry = game.narrate("sanglier_abattu")
	box.close()
	e = game.narrate("sanglier_abattu")
	check(not e.first and box.current_article() == "", "les fois suivantes, le texte est bref et sans lien")
	box.close()

func _check_game_button_and_links() -> void:
	var enc: EncyclopediaPanel = game._encyclopedia
	game._encyclopedia_button.pressed.emit()
	await frames(1)
	check(enc.is_open() and get_tree().paused, "le bouton « Encyclopédie » l'ouvre en jeu, la partie en pause")
	enc._text.meta_clicked.emit("town-center")
	check(enc.current_article() == "town-center" and enc._title.text == "La Maison commune",
		"un lien dans un article mène à un autre article")
	# un titre long du sommaire passe à la ligne au lieu d'être coupé (#115)
	var long: TreeItem = enc._items["construction"]
	check(long.get_text(0) == "Construire un bâtiment" and long.get_autowrap_mode(0) == TextServer.AUTOWRAP_WORD_SMART
		and long.get_text_overrun_behavior(0) == TextServer.OVERRUN_NO_TRIMMING,
		"sommaire : « %s » passe à la ligne au lieu d'être coupé" % long.get_text(0))
	var item: TreeItem = enc._items["bois"]
	item.select(0)
	check(enc.current_article() == "bois" and enc.page_text().contains("%d bois" % 50),
		"le sommaire à gauche : un clic ouvre l'article")
	await frames(2)
	await shot("encyclopedie_bois", game._town_center.position, 1.0)
	enc.show_article("villageois")
	await frames(2)
	await shot("encyclopedie_villageois", game._town_center.position, 1.0)
	enc.close()
	check(not get_tree().paused, "refermée, la partie reprend")

func _check_chronicle_link() -> void:
	var enc: EncyclopediaPanel = game._encyclopedia
	var chronicle: ChroniclePanel = game._chronicle
	game._chronicle_button.pressed.emit()
	await frames(2)
	var line: RichTextLabel = null
	for child: Node in chronicle._list.get_children():
		if child is RichTextLabel and not child.is_queued_for_deletion():
			line = child
			break
	check(line != null and line.get_parsed_text().contains("En savoir plus"), "dans la chronique, chaque texte a son lien")
	line.meta_clicked.emit("bien-commencer")
	await frames(1)
	check(enc.is_open() and chronicle.is_open() and enc.current_article() == "bien-commencer",
		"le lien de la chronique ouvre l'article par-dessus")
	enc.close()
	check(chronicle.is_open() and get_tree().paused, "l'article refermé, on retrouve la chronique, toujours en pause")
	chronicle.close()
	check(not get_tree().paused, "la chronique refermée, la partie reprend")

func _check_title_screen() -> void:
	var menu: Control = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(menu)
	await frames(1)
	var buttons: Array[String] = []
	for child: Node in menu.get_node("CenterContainer/VBoxContainer").get_children():
		# « Continuer » (#152) n'est là qu'avec une partie enregistrée
		if child is Button and child != menu.continue_button:
			buttons.append((child as Button).text)
		elif child is HBoxContainer and child.name == "Secondaires":
			for b: Node in child.get_children():
				buttons.append((b as Button).text)
	check(buttons == ["Jouer", "Apprendre à jouer", "Encyclopédie", "Réglages"], "écran titre : Jouer, Apprendre à jouer (#149), Encyclopédie, Réglages (%s)" % [buttons])
	menu._encyclopedia_button.pressed.emit()
	await frames(1)
	check(menu._encyclopedia.is_open() and not get_tree().paused and menu._encyclopedia.page_text().length() > 200,
		"l'encyclopédie se lit dès l'écran titre, en entier")
	menu._encyclopedia.close()
	menu.queue_free()
	await frames(1)
