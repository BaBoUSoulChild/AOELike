extends "res://tests/marine_test.gd"

## L'anneau de sélection : un filet d'or tracé au sol, aussi fin sous un
## bateau que sous un villageois, qui épouse la coque et tourne avec elle.

func run() -> void:
	game._narrator_box.close()
	marine = game.marine
	await _check_people()
	await _check_buildings()
	await _check_boats()

func _bounds(ring: SelectionRing) -> Rect2:
	var pts: PackedVector2Array = ring.outline()
	var r := Rect2(pts[0], Vector2.ZERO)
	for p: Vector2 in pts:
		r = r.expand(p)
	return r

func _check_people() -> void:
	var v: Human = game._villagers[0]
	check(not v._ring.visible and not v._ring.is_processing(), "pas choisi : pas d'anneau, et rien à calculer")
	v.set_selected(true)
	await wait_until(func() -> bool: return v._ring._appear >= 1.0, 2.0)
	check(v._ring.visible and v._ring._appear >= 1.0, "choisi : l'anneau se resserre autour de lui")
	var r: Rect2 = _bounds(v._ring)
	check(absf(r.size.x - 50.0) < 1.0 and absf(r.size.y - 25.0) < 1.0, "un cercle au sol, deux fois plus large que haut (%s)" % r.size)
	v.set_selected(false)
	await frames(2)
	check(not v._ring.visible and not v._ring.is_processing(), "la sélection vidée, l'anneau s'en va")

func _check_buildings() -> void:
	var tc: Building = game._town_center
	var half: float = 64.0 * tc.get_footprint_tiles()
	var r: Rect2 = _bounds(tc._ring)
	check(r.end.x > half and r.end.y > half / 2.0 and r.end.x < half * 1.15,
		"l'anneau d'un bâtiment passe juste au large de ses coins (%.0f pour %.0f)" % [r.end.x, half])

func _check_boats() -> void:
	var port: Port = build_port("port_peche", shore_site("port_peche", true))
	var b: Boat = marine.add_boat("transport", offshore_point(port.position))
	crew(b)
	b._sector = 0
	await frames(2)
	b.set_selected(true)
	await frames(2)
	var east: Rect2 = _bounds(b._ring)
	check(east.size.x > east.size.y * 3.0, "cap à l'est : un anneau allongé comme la coque (%s)" % east.size)
	b._sector = 2
	await frames(2)
	await wait_until(func() -> bool: return absf(b._ring._turn_left()) < 0.006, 3.0)
	var south: Rect2 = _bounds(b._ring)
	check(south.size.x < east.size.x * 0.6 and south.size.y > east.size.y * 1.5, "cap au sud : il a tourné avec elle (%s)" % south.size)
	b._sector = 6
	await frames(3)
	check(_bounds(b._ring).is_equal_approx(south), "demi-tour vers le nord : l'anneau ne bouge pas")
	gone(b)
