extends "res://tests/base_test.gd"

## Ce qui bouge sur les bâtiments : les draps de l'hôpital et la bannière de
## la caserne au vent, les chevaux de l'écurie, la lunette de l'observatoire
## quand un astronome y est ; rien sur un chantier ni une
## ruine, plus de chevaux dans une écurie en feu, tout s'arrête en pause.

func run() -> void:
	game._narrator_box.close()
	var spots: Dictionary = {"hopital": 1, "ecurie": 2, "caserne": 1}
	for id: String in spots:
		await _check(id, int(spots[id]))
	_check_enemy()
	await _check_observatory()

func _make(id: String, site: bool = false, side: int = Unit.Faction.PLAYER) -> Building:
	var b: Building = BuildingCatalog.instantiate(id)
	b.setup(id, site)
	b.faction = side
	b.position = cam.position
	game._units_container.add_child(b)
	return b

func _shown(b: Building) -> int:
	var n: int = 0
	for m: BuildingMotion in b._motions:
		n += 1 if m.is_visible_in_tree() and m.texture != null else 0
	return n

## Les images montrées pendant quelques secondes, morceau par morceau.
func _watch(b: Building, seconds: float) -> Array[Dictionary]:
	var seen: Array[Dictionary] = []
	for m: BuildingMotion in b._motions:
		seen.append({})
	var t: float = 0.0
	while t < seconds:
		await get_tree().process_frame
		t += get_process_delta_time()
		for i: int in b._motions.size():
			seen[i][b._motions[i].frame] = true
	return seen

func _check(id: String, expected: int) -> void:
	var b: Building = _make(id)
	check(_shown(b) == expected, "%s : %d morceau(x) qui bougent" % [id, expected])
	var inside: bool = true
	for m: BuildingMotion in b._motions:
		var size := Vector2(m.texture.get_width() / float(m.hframes), m.texture.get_height())
		inside = inside and m.texture.get_width() % m.hframes == 0 \
			and Rect2(Vector2.ZERO, b.get_texture().get_size()).encloses(Rect2(m.corner, size))
		for s: Vector2 in m.steps:
			inside = inside and s.x < m.hframes and s.y > 0.0
	check(inside, "%s : la bande tient dans le dessin, ses poses existent" % id)
	var seen: Array[Dictionary] = await _watch(b, 3.5)
	check(seen.all(func(s: Dictionary) -> bool: return s.size() >= 3), "%s : les images se suivent" % id)
	game.set_paused(true)
	var still: Array = b._motions.map(func(m: BuildingMotion) -> int: return m._step)
	for i: int in 40:
		await get_tree().process_frame
	check(still == b._motions.map(func(m: BuildingMotion) -> int: return m._step), "%s : rien ne bouge en pause" % id)
	game.set_paused(false)
	b.health.take_damage(b.health.max_hp * 0.8)
	b._update_damage_state()
	check(b.damage_state == DamageStates.State.BURNING and _shown(b) == (0 if id == "ecurie" else 1),
		"%s en feu : le tissu roussi flotte, les chevaux ont fui" % id)
	b.health.take_damage(b.health.max_hp)
	check(b.is_ruined() and _shown(b) == 0, "%s en ruine : plus rien ne bouge" % id)
	b.queue_free()
	var site: Building = _make(id, true)
	check(_shown(site) == 0, "%s en chantier : rien ne bouge" % id)
	site.queue_free()

func _check_enemy() -> void:
	var b: Building = _make("caserne", false, Unit.Faction.ENEMY)
	check(b._motions[0].texture == Barracks.TEX_FLAG_ENEMY, "la caserne ennemie a sa bannière rouille")
	b.queue_free()
	var s: Building = _make("ecurie", false, Unit.Faction.ENEMY)
	check(_shown(s) == 3, "l'écurie ennemie : deux chevaux et une bannière")
	s.queue_free()

## L'observatoire : la sphère tourne et l'étoile scintille toujours ; la
## lunette ne bouge que si un astronome observe, et revient au repos sans lui.
func _check_observatory() -> void:
	var b := _make("observatoire") as Observatory
	check(_shown(b) == 3, "observatoire : la lunette, la sphère et l'étoile")
	for m: BuildingMotion in b._motions:
		var size := Vector2(m.texture.get_width() / float(m.hframes), m.texture.get_height())
		check(m.texture.get_width() % m.hframes == 0 and Rect2(Vector2.ZERO, Observatory.CANVAS).encloses(Rect2(m.corner, size))
			and m.steps.all(func(s: Vector2) -> bool: return s.x >= 0.0 and s.x < m.hframes and s.y > 0.0),
			"observatoire : la bande tient dans le dessin, ses poses existent")
	var seen: Array[Dictionary] = await _watch(b, 4.5)
	check(seen[0].keys() == [Observatory.LUNETTE_REST], "sans astronome, la lunette reste au repos")
	check(seen[1].size() > 12 and seen[2].size() >= 3, "la sphère tourne, l'étoile scintille")
	var t: Vector2i = game._find_free_tile_near(game.TC_TILE + Vector2i(4, 4))
	var h: Human = game._spawn_villager_at(t.x, t.y, "artisan")
	b.workers.append(h)
	seen = await _watch(b, 5.0)
	check(b.is_watching() and seen[0].size() > 6, "un astronome observe : la lunette bouge")
	b.workers.clear()
	var lunette: BuildingMotion = b._motions[0]
	await wait_until(func() -> bool: return lunette._step == 0, 15.0)
	seen = await _watch(b, 2.0)
	check(lunette._step == 0 and seen[0].keys() == [Observatory.LUNETTE_REST], "l'astronome parti, elle revient au repos")
	b.health.take_damage(b.health.max_hp * 0.5)
	b._update_damage_state()
	check(b.damage_state == DamageStates.State.DAMAGED and _shown(b) == 3, "endommagé : tout bouge encore")
	b.health.take_damage(b.health.max_hp * 0.3)
	b._update_damage_state()
	check(b.damage_state == DamageStates.State.BURNING and _shown(b) == 0, "en feu : tout est figé dans le dessin")
	b.queue_free()
	var site: Building = _make("observatoire", true)
	check(_shown(site) == 0, "observatoire en chantier : rien ne bouge")
	site.queue_free()
