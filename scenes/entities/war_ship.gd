extends Boat

class_name WarShip

## Le navire de guerre (#227). Son équipage, des soldats et des archers, fait sa force : sans
## personne, il ne se bat pas ; chacun ajoute l'attaque de la fiche. Il
## tire des volées à distance sur les ennemis, leurs bâtiments et leurs
## bateaux, sans jamais quitter l'eau : une cible trop loin dans les terres,
## il l'abandonne.

## Une volée part vers ce point (Marine la montre, le jeu fait le bruit).
signal fired(ship: WarShip, to: Vector2)

## Le pont d'où partent les flèches, en pixels au-dessus de l'eau.
const DECK: float = 46.0

## Ses volées en l'air (Volley, #247).
var _volleys: Array[Volley] = []

func _init() -> void:
	super._init("guerre")

## Un archer à bord tire mieux qu'un soldat (« tir_archer », classes.cfg).
func get_attack() -> float:
	var hands: float = 0.0
	for h: Human in passengers:
		hands += sheet_value("tir_archer", 1.0) if h is Archer else 1.0
	return super.get_attack() * hands

## Sur le pont, on voit qui est à bord : des soldats, des archers, ou les deux.
func _look_state() -> String:
	var bows: int = passengers.filter(func(h: Human) -> bool: return h is Archer).size()
	if bows == 0:
		return super._look_state()
	return "archers" if bows == passengers.size() else "melange"

func can_attack() -> bool:
	return has_crew() and not aground and super.can_attack()

func refusal_text() -> String:
	return "Un navire de guerre n'embarque que des soldats et des archers"

func empty_hint() -> String:
	return "Sans équipage, il ne se bat pas : sélectionnez des soldats ou des archers, puis visez le navire."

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
	var v: Volley = Volley.make(self, target, damage, position, passengers.size() * 2)
	v.fire = true
	v.from_lift = DECK
	_volleys.append(v.launch(get_parent()))
	fired.emit(self, to)

func is_shooting() -> bool:
	_volleys.assign(_volleys.filter(func(v: Variant) -> bool: return is_instance_valid(v) and v.is_flying()))
	return not _volleys.is_empty()
