extends Boat

class_name WarShip

## Le navire de guerre (#227). Son équipage, des soldats, fait sa force : sans
## personne, il ne se bat pas ; chaque soldat ajoute l'attaque de la fiche. Il
## tire des volées à distance sur les ennemis, leurs bâtiments et leurs
## bateaux, sans jamais quitter l'eau : une cible trop loin dans les terres,
## il l'abandonne.

## Une volée part vers ce point (Marine la montre, le jeu fait le bruit).
signal fired(ship: WarShip, to: Vector2)

const FLIGHT_TIME: float = 0.7
## Entre deux flèches d'une même volée, en secondes.
const STAGGER: float = 0.09
const ARROW: Color = Color(0.42, 0.26, 0.2)
const FLAME: Color = Color(1.0, 0.66, 0.24)
const GLOW: Color = Color(1.0, 0.9, 0.55)

## Les volées en l'air : {de, vers, cible, degats, temps, fleches}.
var _volleys: Array[Dictionary] = []

func _init() -> void:
	super._init("guerre")

func get_attack() -> float:
	return super.get_attack() * passengers.size()

func can_attack() -> bool:
	return has_crew() and not aground and super.can_attack()

func refusal_text() -> String:
	return "Un navire de guerre n'embarque que des soldats"

func empty_hint() -> String:
	return "Sans équipage, il ne se bat pas : sélectionnez des soldats, puis visez le navire."

func shot_reach() -> Vector2:
	return TILE_DIAMOND * Echelle.tiles(sheet_value("portee", 18.0))

func siege_reach(b: Node2D) -> Vector2:
	return (b as Building).get_footprint_half() + shot_reach()

## Peut-il l'atteindre sans quitter l'eau ?
func in_range_from_water(at: Vector2, extra: Vector2 = Vector2.ZERO) -> bool:
	var reach: Vector2 = shot_reach() + extra
	return _diamond_norm(at - position, reach) <= 1.0 \
		or _diamond_norm(at - Marine.water_point(at, position), reach) <= 1.0

func attack(target: Unit, ordered: bool = true) -> bool:
	if not _is_valid_target(target) or not in_range_from_water(target.position):
		return false
	return super.attack(target, ordered)

func attack_building(b: Node2D, ordered: bool = true) -> bool:
	if not b is Building or not in_range_from_water(b.position, (b as Building).get_footprint_half()):
		return false
	return super.attack_building(b, ordered)

## Vigilant : l'ennemi le plus proche parmi ceux qu'il peut atteindre.
func enemy_in_sight() -> Unit:
	if crowd == null:
		return null
	return crowd.nearest(position, sight_tiles(), func(o: Object) -> bool:
		var u := o as Unit
		return u != null and u.visible and u.faction != Faction.WILD and _is_valid_target(u) \
			and in_range_from_water(u.position)) as Unit

## Arrivé au bord de l'eau sans être à portée : il abandonne.
func _update_attack(delta: float) -> void:
	super._update_attack(delta)
	if _stuck and _state == State.ATTACKING:
		_end_attack()

func _update_siege(delta: float) -> void:
	super._update_siege(delta)
	if _stuck and _state == State.SIEGING:
		_end_siege()

func _strike(target: Unit) -> void:
	var damage: float = UnitStats.damage(get_attack(), target.get_defense())
	if target is Boat:
		damage *= sheet_value("contre_bateaux", 1.0)
	_shoot(target, target.position, damage)

func _strike_building(b: Node2D) -> void:
	_shoot(b, b.position, building_damage())

func _shoot(target: Node2D, to: Vector2, damage: float) -> void:
	_volleys.append({"de": position, "vers": to, "cible": target, "degats": damage, "temps": 0.0,
		"fleches": maxi(1, passengers.size()) * 2})
	fired.emit(self, to)

func _process(delta: float) -> void:
	super._process(delta)
	for v: Dictionary in _volleys.duplicate():
		v["temps"] = float(v["temps"]) + delta
		var target: Variant = v["cible"]
		if is_instance_valid(target) and target is Unit:
			v["vers"] = (target as Unit).position
		if float(v["temps"]) >= FLIGHT_TIME and not v.has("fini"):
			v["fini"] = true
			_land_volley(target, float(v["degats"]))
		if float(v["temps"]) >= FLIGHT_TIME + STAGGER * int(v["fleches"]):
			_volleys.erase(v)
	if not _volleys.is_empty():
		queue_redraw()

func _land_volley(target: Variant, damage: float) -> void:
	if not is_instance_valid(target):
		return
	if target is Unit and not (target as Unit).is_dead():
		(target as Unit).take_damage(damage, self)
	elif target is Building and not (target as Building).is_ruined():
		(target as Building).take_damage(damage, self)

func is_shooting() -> bool:
	return not _volleys.is_empty()

func _draw() -> void:
	super._draw()
	for v: Dictionary in _volleys:
		var from: Vector2 = (v["de"] as Vector2) + Vector2(0.0, -46.0) - position
		var to: Vector2 = (v["vers"] as Vector2) + Vector2(0.0, -16.0) - position
		var high: float = 30.0 + from.distance_to(to) * 0.22
		for i in int(v["fleches"]):
			var f: float = (float(v["temps"]) - STAGGER * i) / FLIGHT_TIME
			if f <= 0.0 or f >= 1.0:
				continue
			var aside := Vector2((i % 3 - 1) * 12.0, (i % 2) * 8.0 - 4.0)
			var at: Vector2 = _arc(from, to + aside, high, f)
			var tail: Vector2 = _arc(from, to + aside, high, maxf(0.0, f - 0.05))
			var dir: Vector2 = (at - tail).normalized()
			draw_line(at - dir * 13.0, at, ARROW, 2.0)
			draw_circle(at, 4.0, Color(FLAME, 0.75))
			draw_circle(at, 2.0, GLOW)
			for k in range(1, 4):
				draw_circle(_arc(from, to + aside, high, maxf(0.0, f - 0.05 * k)), 3.0 - 0.7 * k, Color(FLAME, 0.4 - 0.1 * k))

static func _arc(a: Vector2, b: Vector2, high: float, f: float) -> Vector2:
	return a.lerp(b, f) - Vector2(0.0, high * 4.0 * f * (1.0 - f))
