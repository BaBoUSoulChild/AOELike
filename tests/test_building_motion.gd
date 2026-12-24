extends "res://tests/base_test.gd"

## Ce qui bouge sur les bâtiments : les draps de l'hôpital et la bannière de
## la caserne au vent, les chevaux de l'écurie ; rien sur un chantier ni une
## ruine, plus de chevaux dans une écurie en feu, tout s'arrête en pause.

func run() -> void:
	game._narrator_box.close()
	var spots: Dictionary = {"hopital": 1, "ecurie": 2, "caserne": 1}
	for id: String in spots:
		await _check(id, int(spots[id]))
	_check_enemy()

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
