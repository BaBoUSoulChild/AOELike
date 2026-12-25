extends Human

class_name Archer

## L'archer (#248) : la première unité à pied qui frappe de loin, produite à la
## caserne. Il s'arrête à portée et tire ; sa flèche vole en cloche (Volley,
## #247), passe par-dessus les murs et l'eau, et ne blesse qu'à l'arrivée. Il
## ne va pas au contact de lui-même ; un ennemi qui l'y rejoint, il le combat
## au couteau, bien moins fort. Fragile et moins fort qu'un soldat, il se garde
## derrière un mur ou d'autres combattants. Ses valeurs viennent de sa fiche
## (resources/classes.cfg).

## La corde claque : le jeu fait le bruit.
signal loosed(archer: Archer)
## Sa flèche a touché, ou manqué.
signal arrow_landed(at: Vector2, hit: bool)

const TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/archer/archer.png")
const TEX_CARRY_WOOD: Texture2D = preload("res://assets/civilizations/bretons/units/archer/archer_carry_wood.png")
const TEX_CARRY_GOLD: Texture2D = preload("res://assets/civilizations/bretons/units/archer/archer_carry_gold.png")
const TEX_CARRY_METAL: Texture2D = preload("res://assets/civilizations/bretons/units/archer/archer_carry_metal.png")
const TEX_CARRY_STONE: Texture2D = preload("res://assets/civilizations/bretons/units/archer/archer_carry_stone.png")
const TEX_CARRY_MEAT: Texture2D = preload("res://assets/civilizations/bretons/units/archer/archer_carry_meat.png")
const TEX_CARRY_BERRIES: Texture2D = preload("res://assets/civilizations/bretons/units/archer/archer_carry_berries.png")
const TEX_CARRY_FISH: Texture2D = preload("res://assets/civilizations/bretons/units/archer/archer_carry_fish.png")
## Mêmes bandes et même ordre des directions que le villageois.
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/archer/archer_walk_e.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_walk_se.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_walk_s.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_walk_sw.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_walk_w.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_walk_nw.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_walk_n.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_walk_ne.png"),
]
## Le tir : il bande l'arc, puis lâche la corde (tools/pixel-art/make_humans_v2.py).
const ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/archer/archer_attack_e.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_attack_se.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_attack_s.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_attack_sw.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_attack_w.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_attack_nw.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_attack_n.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_attack_ne.png"),
]
## Le coup de couteau, quand l'ennemi est au contact.
const KNIFE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/archer/archer_knife_e.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_knife_se.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_knife_s.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_knife_ne.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_knife_n.png"),
]
## Coup de pioche (21/12), sur la pierre, l'or et le métal céleste : 5
## directions dessinées, le jeu retourne les 3 autres.
const MINE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/archer/archer_mine_e.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_mine_se.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_mine_s.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_mine_ne.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_mine_n.png"),
]
## Coup de marteau (22/12), pour bâtir et réparer : 5
## directions dessinées, le jeu retourne les 3 autres.
const BUILD_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/archer/archer_build_e.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_build_se.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_build_s.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_build_ne.png"),
	preload("res://assets/civilizations/bretons/units/archer/archer_build_n.png"),
]
const DEATH_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/archer/archer_death.png")
## Coucou de la main, de face (21/12).
const WAVE_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/archer/archer_wave.png")
## Portrait : bouton de production et toast d'arrivée.
const PORTRAIT: Texture2D = preload("res://assets/civilizations/bretons/units/archer/portrait_archer.png")

## Le tir, image par image : prise de la flèche, arc bandé, corde lâchée (là où
## la flèche part), puis retour en garde. Pas d'éclat : c'est la flèche qui
## touche.
const SHOOT_TIMES: Array[float] = [0.14, 0.22, 0.06, 0.12, 0.12, 0.1]
const SHOOT_LEAD: int = 2
## D'où part la flèche, depuis le pied, par vue (e, se, s, ne, n) : donné par
## make_humans_v2.py --coups.
const SHOT_POINTS: Array[Vector2] = [Vector2(16, -25), Vector2(16, -19), Vector2(10, -15), Vector2(16, -28), Vector2(13, -31)]
## Où tombe le couteau, de même.
const KNIFE_POINTS: Array[Vector2] = [Vector2(20, -13), Vector2(20, -5), Vector2(14, -5), Vector2(27, -31), Vector2(17, -42)]
## La durée du vol : un minimum, plus une part de la distance (en pixels).
const FLIGHT_BASE: float = 0.3
const FLIGHT_PER_PIXEL: float = 0.0014
## La hauteur où elle touche un corps, un mur.
const BODY_LIFT: float = 22.0
const WALL_LIFT: float = 26.0

static var _shared_anims: UnitAnimations = null

func _init() -> void:
	class_id = "archer"
	sprite_scale = Villager.SPRITE_SCALE
	sprite_offset = Villager.SPRITE_OFFSET
	hit_rect = Villager.HIT_RECT
	tool = &"knife"
	impact_points = KNIFE_POINTS
	carry_textures = {
		ResourceNode.Type.WOOD: TEX_CARRY_WOOD,
		ResourceNode.Type.GOLD: TEX_CARRY_GOLD,
		ResourceNode.Type.METAL: TEX_CARRY_METAL,
		ResourceNode.Type.STONE: TEX_CARRY_STONE,
		ResourceNode.Type.FOOD: TEX_CARRY_MEAT,
		ResourceNode.CARRY_BERRIES: TEX_CARRY_BERRIES,
		Shoal.CARRY_FISH: TEX_CARRY_FISH,
	}

func _make_animations() -> UnitAnimations:
	if _shared_anims == null:
		_shared_anims = UnitAnimations.new()
		_shared_anims.add_clip(UnitAnimations.IDLE, [TEXTURE])
		_shared_anims.add_clip(UnitAnimations.WALK, WALK_TEXTURES, Villager.WALK_FRAMES, Villager.WALK_FPS)
		Villager.add_carry_walks(_shared_anims, "archer")
		_shared_anims.add_gaits("archer").add_training("archer")
		_shared_anims.add_swing(UnitAnimations.ATTACK, ATTACK_TEXTURES, SHOOT_TIMES, SHOOT_LEAD, -1)
		_shared_anims.add_swing(UnitAnimations.KNIFE, KNIFE_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		_shared_anims.add_swing(UnitAnimations.MINE, MINE_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		Villager.add_food_swings(_shared_anims, "archer")
		_shared_anims.add_swing(UnitAnimations.BUILD, BUILD_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		_shared_anims.add_clip(UnitAnimations.DEATH, [DEATH_TEXTURE], Villager.DEATH_FRAMES, Villager.DEATH_FPS, false)
		_shared_anims.add_clip(UnitAnimations.WAVE, [WAVE_TEXTURE], Villager.WAVE_FRAMES, Villager.WAVE_FPS)
	return _shared_anims

# -------------------------------------------------------------------------------
# À portée, au contact
# -------------------------------------------------------------------------------
## Vrai si l'ennemi est assez près pour le couteau.
func is_close_to(target: Unit) -> bool:
	return _diamond_norm(target.position - position, MELEE_REACH + target.body_reach()) <= 1.0

func _in_reach(at: Vector2, extra: Vector2 = Vector2.ZERO) -> bool:
	return _diamond_norm(at - position, get_reach() + extra) <= 1.0

## L'eau n'arrête pas une flèche : une cible d'une autre terre se vise si elle
## est à portée d'ici ; un bateau, s'il l'est aussi depuis la rive.
func _is_valid_target(t: Variant) -> bool:
	if not is_instance_valid(t) or not (t is Unit) or t == self:
		return false
	var u := t as Unit
	if not u.is_targetable() or not is_hostile_to(u) or not u.can_be_reached_by(self):
		return false
	if _in_reach(u.position, u.body_reach()):
		return true
	if is_cut_off(u.position):
		return false
	if u is Boat and PathGrid.current != null:
		var shore: Vector2 = PathGrid.current.dry_point(u.position, position)
		return not is_cut_off(shore) and _diamond_norm(u.position - shore, get_reach() + u.body_reach()) <= 1.0
	return true

func can_siege(b: Variant) -> bool:
	if super.can_siege(b):
		return true
	# de l'autre côté de l'eau, mais à portée
	if not is_instance_valid(b) or not (b is Building) or faction == Faction.WILD:
		return false
	var wall := b as Building
	return int(wall.faction) != int(faction) and not wall.is_ruined() and wall.health != null \
		and not wall.health.dead and _in_reach(wall.position, wall.get_footprint_half())

## Il tire aussi sur les bâtiments d'où il est, sans aller au mur.
func siege_reach(b: Node2D) -> Vector2:
	return (b as Building).get_footprint_half() + get_reach()

# -------------------------------------------------------------------------------
# Le tir
# -------------------------------------------------------------------------------
func attack(target: Unit, ordered: bool = true) -> bool:
	var fresh: bool = _state != State.ATTACKING
	var ok: bool = super.attack(target, ordered)
	if ok and fresh:
		_draw_bow()
	return ok

func attack_building(b: Node2D, ordered: bool = true) -> bool:
	var fresh: bool = _state != State.SIEGING
	var ok: bool = super.attack_building(b, ordered)
	if ok and fresh:
		_draw_bow()
	return ok

## Il lui faut le temps de bander son arc avant la première flèche.
func _draw_bow() -> void:
	if anims != null:
		_cooldown = maxf(_cooldown, anims.get_clip(UnitAnimations.ATTACK).lead_time())

## En marche, il n'a pas encore bandé son arc.
func _update_attack(delta: float) -> void:
	if _is_valid_target(_attack_target) and not _in_reach(_attack_target.position, _attack_target.body_reach()):
		_draw_bow()
	super._update_attack(delta)

func _update_siege(delta: float) -> void:
	if can_siege(_siege_target) and _diamond_norm(_siege_target.position - position, siege_reach(_siege_target)) > 1.0:
		_draw_bow()
	super._update_siege(delta)

func _work_clip() -> StringName:
	if _state == State.ATTACKING and is_instance_valid(_attack_target) and is_close_to(_attack_target):
		return UnitAnimations.KNIFE
	return super._work_clip()

func _strike(target: Unit) -> void:
	if is_close_to(target):
		_start_swing(target.position - position)
		target.take_damage(UnitStats.damage(knife_attack(), target.get_defense()), self)
		return
	_shoot(target, target.position, BODY_LIFT, UnitStats.damage(get_attack(), target.get_defense()))

## Au couteau, une part seulement de son attaque (« couteau », classes.cfg).
func knife_attack() -> float:
	return get_attack() * float(UnitStats.class_sheet(class_id).get("couteau", 0.4))

func _strike_building(b: Node2D) -> void:
	# elle touche le mur tourné vers lui, pas le milieu du bâtiment
	var out: Vector2 = position - b.position
	var edge: float = _diamond_norm(out, (b as Building).get_footprint_half())
	_shoot(b, b.position + out * (minf(1.0, 0.8 / edge) if edge > 0.0 else 0.0), WALL_LIFT, building_damage())

func _shoot(target: Node2D, to: Vector2, lift: float, damage: float) -> void:
	_start_swing(target.position - position)
	var view: Array = UnitAnimations.MIRROR_5[_sector]
	var at: Vector2 = SHOT_POINTS[view[0]]
	var v: Volley = Volley.make(self, target, damage, position + Vector2(-at.x if view[1] else at.x, 0.0))
	v.to = to
	v.from_lift = -at.y
	v.to_lift = lift
	var span: float = v.from.distance_to(to)
	v.flight_time = FLIGHT_BASE + span * FLIGHT_PER_PIXEL
	v.base_height = minf(Volley.BASE_HEIGHT, span * 0.3)
	v.landed.connect(_on_arrow_landed)
	v.launch(get_parent())
	loosed.emit(self)

func _on_arrow_landed(v: Volley, hit: bool) -> void:
	arrow_landed.emit(v.to, hit)

## Rejoint au contact pendant qu'il tire au loin de lui-même, il se retourne
## contre celui qui le frappe. Un ordre du joueur, lui, est tenu.
func _react_to_attack(attacker: Unit) -> void:
	if _state == State.ATTACKING and not _attack_ordered and is_close_to(attacker) \
			and is_instance_valid(_attack_target) and attacker != _attack_target and not is_close_to(_attack_target):
		attack(attacker, false)
		return
	super._react_to_attack(attacker)
