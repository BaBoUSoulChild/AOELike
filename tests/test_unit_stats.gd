extends "res://tests/base_test.gd"

## Fiche de caractéristiques (#62) : chaque classe a une fiche complète dans
## resources/classes.cfg ; chaque individu varie de ±10 % ; courage et
## potentiel sont tirés une seule fois ; le villageois lit sa vitesse et sa
## récolte dans sa fiche ; le panneau de sélection l'affiche.

const CLASSES: Array[String] = ["villageois", "artisan", "intellectuel", "soldat", "chevalier", "sanglier", "lapin", "cerf"]

func run() -> void:
	_check_sheets_complete()
	_check_variation()
	_check_courage_and_potential()
	_check_damage_formula()
	await _check_villager_reads_sheet()
	await _check_carry_never_exceeds()
	await _check_panel()

func _check_sheets_complete() -> void:
	var missing: Array[String] = []
	for id: String in CLASSES:
		var sheet: Dictionary = UnitStats.class_sheet(id)
		if sheet.is_empty():
			missing.append(id)
			continue
		for key: String in UnitStats.KEYS + ["nom", "famille"]:
			if not sheet.has(key):
				missing.append("%s.%s" % [id, key])
	check(missing.is_empty(), "les 8 classes ont une fiche complète dans resources/classes.cfg %s" % [missing])
	var v: Dictionary = UnitStats.class_sheet("villageois")
	check(v.get("pv") == 25 and v.get("recolte") == 10 and is_equal_approx(float(v.get("vitesse")), 4.0),
		"fiche du villageois : 25 PV, récolte 10, vitesse 4 m/s")

func _check_variation() -> void:
	var outside: int = 0
	var differ: bool = false
	var first: Dictionary = {}
	for id: String in CLASSES:
		var sheet: Dictionary = UnitStats.class_sheet(id)
		for i in 100:
			var s: UnitStats = UnitStats.roll(id)
			for key: String in UnitStats.KEYS:
				var base: float = float(sheet[key])
				var val: float = s.get_stat(key)
				var rounding: float = 0.51 if key in UnitStats.INTEGER_KEYS else 0.051
				if val < base * 0.9 - rounding or val > base * 1.1 + rounding:
					outside += 1
			if id == "villageois":
				if first.is_empty():
					first = s.values
				elif s.values != first:
					differ = true
	check(outside == 0, "700 individus tirés : toutes les valeurs restent entre −10 % et +10 % de leur classe")
	check(differ, "deux villageois n'ont pas les mêmes valeurs")

func _check_courage_and_potential() -> void:
	var brave: int = 0
	var middle: int = 0
	var out_of_range: int = 0
	for i in 500:
		var s: UnitStats = UnitStats.roll("villageois")
		brave += 1 if s.brave else 0
		if s.potential < 0.0 or s.potential > 0.10:
			out_of_range += 1
		if s.potential >= 0.03 and s.potential <= 0.05:
			middle += 1
	check(brave > 200 and brave < 300, "villageois : courageux une fois sur deux (%d sur 500)" % brave)
	check(out_of_range == 0 and middle > 250, "potentiel entre 0 et 0,10, la plupart entre 0,03 et 0,05 (%d sur 500)" % middle)
	var always: bool = true
	for i in 50:
		always = always and UnitStats.roll("soldat").brave and UnitStats.roll("chevalier").brave
	check(always, "soldats et chevaliers sont toujours courageux")

func _check_damage_formula() -> void:
	check(UnitStats.damage(3, 0) == 3.0 and UnitStats.damage(9, 4) == 5.0 and UnitStats.damage(3, 4) == 1.0,
		"dégâts = attaque − défense, au moins 1 (3−0 = 3 ; 9−4 = 5 ; 3−4 → 1)")

func _check_villager_reads_sheet() -> void:
	var v: Villager = game._villagers[0]
	check(v.stats != null and v.stats.class_id == "villageois", "le villageois a sa fiche")
	check(v.move_speed == v.stats.get_stat("vitesse") and v.collect_per_tick == roundi(v.stats.get_stat("recolte")),
		"sa vitesse (%d) et sa récolte (%d) viennent de sa fiche" % [v.move_speed, v.collect_per_tick])
	var before: Dictionary = v.stats.values.duplicate()
	var brave: bool = v.stats.brave
	var potential: float = v.stats.potential
	var parent: Node = v.get_parent()
	parent.remove_child(v)
	parent.add_child(v)
	await frames(1)
	check(v.stats.values == before and v.stats.brave == brave and v.stats.potential == potential,
		"courage, potentiel et valeurs sont tirés une seule fois")

## Avec une récolte de 11, trois coups donneraient 33 : il s'arrête à 30.
func _check_carry_never_exceeds() -> void:
	var v: Villager = game._villagers[1]
	v.collect_per_tick = 11
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, v.position)
	v.go_collect(tree, game._town_center.get_deposit_position())
	Engine.time_scale = 4.0
	var full: bool = await wait_until(func() -> bool: return v._state == Villager.State.GOING_TO_DEPOT, 60.0)
	Engine.time_scale = 1.0
	check(full and v.get_carry_amount() == v.carry_capacity, "récolte de 11 : il porte 30, jamais plus (%d)" % v.get_carry_amount())
	v.move_to(v.position)

func _check_panel() -> void:
	var panel: SelectionPanel = game._selection_panel
	var v: Villager = game._villagers[0]
	# un potentiel tiré sous 0,005 s'afficherait « 0 » : on en fixe un
	v.stats.potential = 0.37
	game._deselect_all()
	game._handle_select(v.position)
	await frames(2)
	check(panel.visible and panel.unit == v and panel._title.text == v.first_name
		and panel._class_label.text == ("Villageoise" if v.female else "Villageois"),
		"un villageois sélectionné : le panneau montre sa fiche, avec son prénom et sa classe (%s, %s)" % [panel._title.text, panel._class_label.text])
	var max_hp: int = roundi(v.stats.get_stat("pv"))
	check(panel.get_value_text("pv") == "%d / %d" % [max_hp, max_hp]
		and panel.get_value_text("vitesse") == "%s m/s" % SelectionPanel._decimal(v.move_speed, 1),
		"ses PV (%s) et sa vitesse (%s) sont affichés" % [panel.get_value_text("pv"), panel.get_value_text("vitesse")])
	check(panel.get_value_text("potentiel").begins_with(SelectionPanel._decimal(v.stats.potential, 2) + " ")
		and panel.get_value_text("potentiel").begins_with("0,") and SelectionPanel._decimal(0.04, 2) == "0,04",
		"son potentiel s'affiche avec deux décimales (%s)" % panel.get_value_text("potentiel"))
	# la fiche courte par défaut (#173) : PV, tâche, humeur ; « Détails ▸ » montre le reste
	panel.set_detailed(false)
	await frames(2)
	check(panel._values["pv"].visible and panel._values["tache"].visible and panel._values["humeur"].visible
		and not panel._values["attaque"].visible and not panel._values["potentiel"].visible,
		"fiche courte : PV, tâche et humeur seulement")
	check(panel.get_value_text("tache") == "attend" and panel.get_details_button().text == "Détails ▸",
		"il attend ; le bouton « Détails ▸ » (%s)" % panel.get_value_text("tache"))
	var short_h: float = panel.get_combined_minimum_size().y
	panel.get_details_button().pressed.emit()
	await frames(2)
	check(Settings.sheet_detailed and panel._values["attaque"].visible and panel._values["potentiel"].visible
		and panel.get_combined_minimum_size().y > short_h + 60.0, "« Détails ▸ » déplie toutes les caractéristiques, et le jeu s'en souvient")
	v.go_collect(nearest_resource(ResourceNode.Type.WOOD, v.position), game._town_center.get_deposit_position())
	await frames(3)
	check(panel.get_value_text("tache") == "coupe du bois", "il part couper du bois : « coupe du bois »")
	v.move_to(v.position)
	await shot("fiche_villageois", v.position + Vector2(-200, 80), 1.0)
	panel.set_detailed(false)
	game._select_all_visible_from(v.position)
	await frames(2)
	# un groupe (#121) : pas de fiche, le résumé par classe
	var several: bool = panel.visible and not panel._grid.visible and panel._group_label.text.contains("villageois")
	game._deselect_all()
	game._handle_select(game._town_center.position + Vector2(0, -40))
	await frames(2)
	check(several and not panel.visible, "plusieurs villageois : le résumé du groupe, sans fiche ; la Maison commune : pas de fiche")
	game._set_tc_selected(false)
