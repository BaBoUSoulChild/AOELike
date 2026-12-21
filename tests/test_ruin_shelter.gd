extends "res://tests/base_test.gd"

## À l'abri dans une ruine (demande du PO, 21/12) : une maison qui tombe en
## ruine n'a plus de toit et presque plus de murs. Ceux qui s'y reposaient
## se voient : ils errent au hasard sur le sol de la ruine, restent hors
## d'atteinte et continuent leur repos. On peut les sélectionner ; un ordre
## les fait sortir par où ils étaient entrés. Les jumelles comptent tout le
## monde, à l'abri compris.

var house: House
var w: Human
var z: Human

func wants_gauges() -> bool:
	return true

func run() -> void:
	game._narrator_box.close()
	park_others([])
	await _rest_inside()
	await _ruin()
	await _wander()
	await _order_out()
	await _rested_out()

func _house_tile() -> Vector2i:
	for r: int in range(3, 10):
		for dx: int in range(-r, r + 1):
			var t: Vector2i = game.TC_TILE + Vector2i(dx, -r)
			if game.can_place("maison", t):
				return t
	return Vector2i(-1, -1)

func _inside(h: Human, area: float) -> bool:
	return Unit._diamond_norm(h.position - house.position, house.get_footprint_half() * area) <= 1.0

# --- Deux villageois se reposent dans la maison ------------------------------------------
func _rest_inside() -> void:
	var site: Building = game.place_building("maison", _house_tile())
	game._on_build_tick(game._villagers[0], site, site.work_needed)
	await frames(2)
	house = site as House
	var t: Vector2i = game._find_free_tile_near(IsoUtils.round_tile(IsoUtils.screen_to_tile(house.position)) + Vector2i(2, 1))
	w = game._spawn_villager_at(t.x, t.y)
	z = game._spawn_villager_at(t.x, t.y)
	await frames(2)
	w.life.fatigue = 100.0
	z.life.fatigue = 100.0
	var both: bool = await wait_until(func() -> bool: return w.is_resting_inside() and z.is_resting_inside(), 20.0)
	check(both and not w.visible and not z.visible, "deux villageois se reposent dans la maison, invisibles")
	check(w.shelter_building() == house, "la maison est leur abri")
	check(not w.is_in_ruin(), "la maison est debout : on ne les voit pas")

# --- La maison tombe en ruine ---------------------------------------------------------------
func _ruin() -> void:
	var outside: Vector2 = w.position
	house.health.kill()
	await frames(3)
	check(house.is_ruined(), "la maison tombe en ruine")
	check(w.is_in_ruin() and w.visible and z.is_in_ruin() and z.visible, "sans toit ni murs, on les voit dedans")
	check(_inside(w, Unit.RUIN_AREA + 0.01) and _inside(z, Unit.RUIN_AREA + 0.01), "ils sont sur le sol de la ruine, loin des murs")
	check(w.is_sheltered() and not w.is_targetable(), "ils restent à l'abri, hors d'atteinte")
	check(w.is_resting() and w.is_resting_inside(), "leur repos continue")
	check(w.can_be_picked(), "on peut les sélectionner")
	check(w.outside_position() == outside, "l'enregistrement garde leur place dehors")
	check(w.z_index == (1 if w.position.y < house.position.y else 0),
		"derrière le centre de la ruine, ils sont dessinés devant son sol")
	await wait_until(func() -> bool: return false, game.SEE_THROUGH_EVERY + 0.2)
	check(not game.is_see_through(house._sprite) and not game._hidden_humans.has(w),
		"la ruine ne s'efface pas pour eux, pas de silhouette : on les voit déjà")
	await shot("ruine_habitee", house.position, 1.5)

# --- Ils errent au hasard ---------------------------------------------------------------------
func _wander() -> void:
	var start: Vector2 = w.position
	var moved: bool = await wait_until(func() -> bool: return w.position.distance_to(start) > 6.0, 8.0)
	check(moved, "il se déplace dans la ruine")
	var stays: bool = true
	for i in 20:
		await frames(3)
		stays = stays and _inside(w, Unit.RUIN_AREA + 0.01) and _inside(z, Unit.RUIN_AREA + 0.01)
	check(stays, "sans jamais en sortir")

# --- Un ordre les fait sortir ------------------------------------------------------------------
func _order_out() -> void:
	var home: Vector2 = w.outside_position()
	var dest: Vector2 = home + (home - house.position).normalized() * 120.0
	w.order_move(dest)
	await frames(2)
	check(not w.is_in_ruin() and not w.is_sheltered() and w.visible, "un ordre : il sort de la ruine")
	check(w.z_index == 0 and not w.is_resting_inside(), "il redevient un passant ordinaire")
	check(not _inside(w, 0.9), "il ressort par où il était entré, pas au milieu des décombres")

# --- Reposé, il sort de lui-même --------------------------------------------------------------
func _rested_out() -> void:
	z.life.fatigue = 50.0
	await frames(3)
	check(not z.is_resting() and not z.is_in_ruin() and z.visible and not z.is_sheltered(), "reposé, le second sort de lui-même")
	check(not _inside(z, 0.9), "lui aussi au bord de la ruine")
