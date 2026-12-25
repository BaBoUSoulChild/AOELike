extends "res://tests/base_test.gd"

## Le limon fertile (#285) : quand le tsunami se retire, les fermes que l'eau
## a atteintes et qui tiennent debout donnent plus de nourriture pendant un
## temps, sans que leur champ se vide plus vite ; la fiche, le bilan et le
## narrateur le disent ; la sauvegarde le garde, et une ancienne sauvegarde
## se charge sans lui.

func wants_landscape() -> bool:
	return true

func test_map_size() -> Vector2i:
	return Vector2i(128, 128)

func test_seed() -> int:
	return 777

var coast: Vector2i = Vector2i.ZERO
var inland: Vector2i = Vector2i.ZERO
var wet: Farm = null
var ruin: Farm = null
var dry: Farm = null

func run() -> void:
	game._narrator_box.close()
	coast = game.coast_tile_for(game._town_center.position)
	inland = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)][game.plan.sea_side]
	# la plage dégagée : arbres et rochers enlevés, leurs tuiles libérées
	for n: ResourceNode in game._resource_nodes.duplicate():
		if Vector2(SaveGame.tile_of(n) - coast).length() < 32.0:
			SaveGame._remove_resource(game, n)
	wet = _farm()
	ruin = _farm()
	dry = game.restore_building("ferme", free_site("ferme", coast + inland * 45), "bois", true) as Farm
	_check_settings()
	_check_harvest_before()
	await _check_wave()
	_check_harvest()
	await _check_sheet()
	_check_time()
	await _check_save()

## Une ferme bâtie sur la plage, au plus près de l'eau : la première place
## libre en s'éloignant du rivage, puis de la tuile de côte.
func _farm() -> Farm:
	var n: int = BuildingCatalog.footprint_tiles("ferme")
	var side := Vector2i(absi(inland.y), absi(inland.x))
	for back in range(0, 24):
		for along in range(-14, 15):
			var top: Vector2i = coast + side * along + inland * back
			if game.can_place("ferme", top) and not game.footprint_tiles(top, n).any(
					func(t: Vector2i) -> bool: return game.is_water_tile(t)):
				return game.restore_building("ferme", top, "bois", true) as Farm
	return null

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _check_settings() -> void:
	check(is_equal_approx(Farm.silt_bonus(), 0.5) and is_equal_approx(Farm.silt_seconds(), 600.0),
		"réglages : 50 %% de plus pendant 2 mois (%d s)" % roundi(Farm.silt_seconds()))
	check(Encyclopedia.unknown_values("ferme").is_empty() and Encyclopedia.unknown_values("tsunami").is_empty()
		and int(Encyclopedia.values().get("tsunami.limon_minutes")) == 10, "l'encyclopédie lit ces réglages")

func _check_harvest_before() -> void:
	var q: int = wet.field.quantity
	check(wet.field.collect(12) == 3 and wet.field.quantity == q - 3 and not wet.is_silted(),
		"sans limon : 3 moissonnés, 3 de moins au champ")

func _check_wave() -> void:
	var ts := Tsunami.new()
	ts.setup(game, coast, game.plan.sea_side, 3)
	game._add_tsunami(ts)
	ts.set_process(false)
	ts.start()
	var guard: int = 0
	while ts.phase == Tsunami.Phase.WAVE and guard < 200:
		ts.advance(ts.ring_period())
		guard += 1
	check(wet.tiles.any(func(k: Vector2i) -> bool: return ts.flooded.has(k))
		and ruin.tiles.any(func(k: Vector2i) -> bool: return ts.flooded.has(k))
		and not dry.tiles.any(func(k: Vector2i) -> bool: return ts.flooded.has(k)),
		"deux fermes dans l'eau, une au sec")
	check(not wet.is_ruined() and not wet.is_silted(), "la ferme inondée tient debout ; pas de limon tant que l'eau est là")
	ruin.collapse()
	ts.advance(Tsunami.num("reste", 6.0) + 0.01)
	check(wet.is_silted() and is_equal_approx(wet.silt_left, Farm.silt_seconds()), "l'eau se retire : son limon enrichit la ferme")
	check(not dry.is_silted(), "la ferme restée au sec n'a rien")
	check(not ruin.is_silted() and int(ts.tally["limon"]) == 1, "la ferme en ruine non plus ; le bilan compte 1 ferme")
	ts.advance(Tsunami.num("retrait", 6.0) + 0.01)
	check(game._toasts.find_toast("Limon fertile sur 1 ferme : 50 % de récolte en plus pendant 10 min") != null, "un toast le dit")
	var told: Narrator.Entry = _told("tsunami_limon")
	check(told != null and told.text.contains("1 ferme") and told.text.contains("50 %") and not told.text.contains("{"),
		"le narrateur l'explique")
	game._narrator_box.close()
	ts._set_soggy(false)
	ts.queue_free()
	await frames(2)

func _check_harvest() -> void:
	var q: int = wet.field.quantity
	var got: int = 0
	for i in 10:
		got += wet.field.collect(12)
	check(got == 45 and q - wet.field.quantity == 30, "dix coups de faucille : 45 de nourriture, 30 de moins au champ (%d, %d)" % [
		got, q - wet.field.quantity])
	# un panier presque plein : jamais plus que ce qu'il peut porter
	var most: int = 0
	for i in 6:
		most = maxi(most, wet.field.collect(1))
	check(most == 1, "un panier où il reste une place n'en reçoit qu'une")
	var d: int = dry.field.quantity
	check(dry.field.collect(12) == 3 and dry.field.quantity == d - 3, "au sec, la moisson ne change pas")
	ResourceNode.crops_grow = false
	check(wet.field.collect(12) == 0, "en hiver, rien ne pousse, même avec du limon")
	ResourceNode.crops_grow = true

func _check_sheet() -> void:
	game._deselect_all()
	wet.silt_left = 500.0
	game._select_building(wet)
	game._layout_left_panels()
	var text: String = game._building_panel.get_value_text("limon")
	check(text == "+50 %, encore 8:20", "la fiche de la ferme : « Limon fertile : %s »" % text)
	await frames(2)
	await shot("fiche", wet.position, 0.8)
	game._select_building(dry)
	game._layout_left_panels()
	check(game._building_panel.get_value_text("limon") == "", "rien sur la fiche d'une ferme sans limon")
	game._select_building(null)

func _check_time() -> void:
	wet.silt_left = 10.0
	wet._process(4.0)
	check(is_equal_approx(wet.silt_left, 6.0), "le temps passe : 10 s, puis 6")
	wet.enrich()
	check(is_equal_approx(wet.silt_left, Farm.silt_seconds()), "un second tsunami remet le temps à neuf, sans cumul")
	wet.silt_left = 1.0
	wet._process(2.0)
	var q: int = wet.field.quantity
	check(not wet.is_silted() and wet.field.collect(12) == 3 and wet.field.quantity == q - 3, "le limon épuisé, la moisson redevient normale")

func _check_save() -> void:
	wet.silt_left = 321.0
	var at: Vector2i = SaveGame.tile_of(wet)
	var left: int = wet.field.quantity
	var data: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	var old: Dictionary = data.duplicate(true)
	for e: Dictionary in old["batiments"]:
		e.erase("limon")
	var back: Farm = await _reload(data, at)
	check(back != null and back.silt_left > 300.0 and back.silt_left <= 321.0 and back.field.quantity == left,
		"la sauvegarde garde le limon et le temps qu'il reste (%.0f s)" % (back.silt_left if back != null else -1.0))
	back = await _reload(old, at)
	check(back != null and not back.is_silted() and back.field.quantity == left, "une ancienne sauvegarde se charge, sans limon")

func _reload(data: Dictionary, at: Vector2i) -> Farm:
	game.queue_free()
	await frames(2)
	SaveGame.pending = data
	await start_game()
	await frames(2)
	for f: Farm in game.farms():
		if SaveGame.tile_of(f) == at:
			return f
	return null
