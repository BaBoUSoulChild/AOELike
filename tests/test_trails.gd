extends "res://tests/base_test.gd"

## Les sentiers (#97) : l'herbe s'use là où l'on passe souvent, puis
## repousse quand plus personne n'y passe.

func run() -> void:
	game.clock.running = false
	game.clock.skip_to(0.3)
	var t: Trails = game.trails
	_check_rules(t)
	await _check_walk(t)
	await _check_states(t)
	await _check_regrow(t)
	await _check_look(t)

func _check_rules(t: Trails) -> void:
	check(Trails.THRESHOLDS == [10, 33, 83], "herbe foulée à 10 passages, sentier à 33, terre battue à 83 (décision du PO)")
	check(Trails.state_for(9) == Trails.State.GRASS and Trails.state_for(10) == Trails.State.TRODDEN
		and Trails.state_for(33) == Trails.State.PATH and Trails.state_for(999) == Trails.State.DIRT,
		"chaque seuil fait passer à l'état suivant")
	check(t.width == game.MAP_W and t.height == game.MAP_H and not t.any_wear(), "au début, toute la carte est en herbe")
	# au printemps, le sol ne dessine que la teinte d'herbe tendre de la saison
	check(game._ground.visible == (game._ground.get_season().a > 0.0),
		"sans usure ni météo, le sol ne dessine que la teinte de la saison")

## Un villageois qui marche compte un passage par tuile où il entre.
func _check_walk(t: Trails) -> void:
	var v: Human = game._villagers[0]
	var from: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(v.position))
	var target: Vector2i = from + Vector2i(4, 0)
	var before: int = 0
	for k in range(1, 5):
		before += t.passes_at(from + Vector2i(k, 0))
	v.move_to(game._tile_to_screen(target.x, target.y))
	await wait_until(func() -> bool: return IsoUtils.round_tile(IsoUtils.screen_to_tile(v.position)) == target, 10.0)
	await frames(15)
	var after: int = 0
	for k in range(1, 5):
		after += t.passes_at(from + Vector2i(k, 0))
	check(after - before >= 3, "un villageois qui traverse quatre tuiles y laisse ses passages (%d)" % (after - before))
	# sur place, rien ne compte ; un pas sur la tuile voisine, un passage
	# (un compteur à part, que les autres villageois ne dérangent pas)
	var solo := Trails.new()
	solo.setup(game.MAP_W, game.MAP_H)
	var here: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(v.position))
	solo.scan([v])
	solo.scan([v])
	check(solo.passes_at(here) == 0, "rester sur place ne compte pas de passage")
	var keep: Vector2 = v.position
	v.position = game._tile_to_screen(here.x + 1, here.y)
	solo.scan([v])
	v.position = keep
	check(solo.passes_at(here + Vector2i(1, 0)) == 1, "entrer sur une autre tuile compte un passage")
	solo.free()

func _check_states(t: Trails) -> void:
	var tile := Vector2i(10, 4)
	for i in 9:
		t.step(tile)
	check(t.state_at(tile) == Trails.State.GRASS, "9 passages : encore de l'herbe")
	t.step(tile)
	await frames(2)
	check(t.state_at(tile) == Trails.State.TRODDEN and game._ground.visible, "au 10e, l'herbe est foulée, et le sol la dessine")
	check(absf(t._image.get_pixel(tile.x, tile.y).r - 1.0 / 3.0) < 0.01,
		"l'image de l'usure garde l'état de la tuile")
	for i in 23:
		t.step(tile)
	check(t.state_at(tile) == Trails.State.PATH, "au 33e, c'est un sentier")
	var said: bool = false
	for e: Narrator.Entry in game._narrator.chronicle:
		said = said or e.event == "sentier"
	check(said, "le narrateur explique le premier sentier")
	for i in 50:
		t.step(tile)
	check(t.state_at(tile) == Trails.State.DIRT, "au 83e, de la terre battue")
	await _check_speed(t, tile)
	t.step(Vector2i(-1, 3))
	t.step(Vector2i(game.MAP_W, 3))
	check(t.passes_at(Vector2i(-1, 3)) == 0, "hors de la carte, rien ne compte")

## On marche 10 % plus vite sur un sentier ou de la terre battue (décision du PO).
func _check_speed(t: Trails, tile: Vector2i) -> void:
	var on_path: Vector2 = game._tile_to_screen(tile.x, tile.y)
	var on_grass: Vector2 = game._tile_to_screen(tile.x, tile.y + 3)
	check(t.state_at(IsoUtils.round_tile(IsoUtils.screen_to_tile(on_grass))) == Trails.State.GRASS
		and is_equal_approx(Trails.speed_at(on_path), 1.1) and is_equal_approx(Trails.speed_at(on_grass), 1.0),
		"sur la terre battue, on marche 10 % plus vite ; sur l'herbe, à vitesse normale")
	# sa vitesse de marche, sur l'herbe puis sur le sentier
	var v: Human = game._villagers[1]
	var home: Vector2 = v.position  # remis en place avant le prochain relevé des passages
	var dist: Array[float] = []
	for start: Vector2 in [on_grass, on_path]:
		v.position = start
		v.move_to(start + Vector2(0, 300))
		# tout droit, quels que soient les arbres tirés au hasard (#131)
		v.direct_walk = true
		v._move_towards(start + Vector2(0, 300), 0.1, Vector2.ZERO)
		dist.append(v.velocity.length())
		v.stop()
	v.position = home
	check(dist[1] > dist[0] * 1.08 and dist[1] < dist[0] * 1.12, "un villageois avance plus vite sur le sentier (%.0f contre %.0f px/s)" % [dist[1], dist[0]])
	await frames(1)

func _check_regrow(t: Trails) -> void:
	var worn := Vector2i(10, 4)        # terre battue, plus personne n'y passe
	var busy := Vector2i(12, 4)
	for i in 33:
		t.step(busy)
	# le mois se termine : busy vient d'être parcouru ; worn aussi, ce mois-ci
	game.clock.advance(GameClock.LIFE_PERIOD_SECONDS)
	await frames(2)
	check(t.state_at(worn) == Trails.State.DIRT and t.state_at(busy) == Trails.State.PATH,
		"une tuile parcourue pendant le mois ne repousse pas")
	t.step(busy)
	game.clock.advance(GameClock.LIFE_PERIOD_SECONDS)
	await frames(2)
	check(t.state_at(worn) == Trails.State.PATH and t.passes_at(worn) == Trails.THRESHOLDS[1],
		"un mois sans passage : la terre battue redevient sentier")
	check(t.state_at(busy) == Trails.State.PATH, "le sentier encore parcouru reste")
	game.clock.advance(GameClock.LIFE_PERIOD_SECONDS)
	await frames(2)
	check(t.state_at(worn) == Trails.State.TRODDEN and t.state_at(busy) == Trails.State.TRODDEN,
		"un état par mois : le mois suivant, sentier et sentier délaissé redeviennent herbe foulée")
	game.clock.advance(GameClock.LIFE_PERIOD_SECONDS)
	await frames(2)
	check(t.state_at(worn) == Trails.State.GRASS and t.passes_at(worn) == 0 and not t.any_wear(),
		"puis l'herbe revient partout")
	game.clock.skip_to(0.3)

## Un chemin de la Maison commune vers l'est, de la terre battue à l'herbe
## foulée, pour la capture.
func _check_look(t: Trails) -> void:
	var tc: Vector2i = game.TC_TILE
	var path: Array[Vector2i] = []
	for k in range(2, 10):
		path.append(tc + Vector2i(k, 0))
	path.append(tc + Vector2i(9, 1))
	path.append(tc + Vector2i(9, 2))
	for i in path.size():
		var n: int = 90 if i < 3 else (40 if i < 7 else 15)
		for j in n:
			t.step(path[i])
	await frames(2)
	check(t.state_at(path[0]) == Trails.State.DIRT and t.state_at(path[5]) == Trails.State.PATH
		and t.state_at(path[9]) == Trails.State.TRODDEN, "un chemin : terre battue, sentier, herbe foulée")
	await shot("chemin", game._tile_to_screen(tc.x + 5, tc.y + 1), 0.9)
