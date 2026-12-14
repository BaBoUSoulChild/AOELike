extends CharacterBody2D

class_name Unit

## Socle commun à tous les personnages (#37) : déplacement, orientation,
## contournement des bâtiments, écartement doux, sélection, camp, et
## affichage selon un jeu d'animations. Les familles Human (récolte, dépôt)
## et Animal (errance) s'appuient dessus ; une classe concrète (Villager…)
## ne fournit que ses dessins et ses valeurs.

signal selected(unit: Unit)
## Mort (#38) : le jeu le retire de la sélection et de la population.
signal died(unit: Unit)

## États. GDScript ne permet pas d'étendre une énumération dans une classe
## fille : les états propres aux familles (récolte, dépôt) sont déclarés ici.
enum State { FREE, GOING_TO_RES, COLLECTING, GOING_TO_DEPOT, DEAD }

## Camps (#39, #56, #93) : deux camps différents sont ennemis. Les règles ne
## sont jamais écrites pour un camp en particulier.
enum Faction { PLAYER, WILD, ENEMY }

@export var move_speed: float = 120.0
@export var faction: Faction = Faction.PLAYER
## Classe du personnage dans resources/classes.cfg (#62) ; vide = pas de
## fiche (unité de test), il garde alors les valeurs du code.
@export var class_id: String = ""

## Taille d'un personnage au sol (losange de collision, demi-largeur et
## demi-hauteur).
const BODY_HALF: Vector2 = Vector2(22.0, 11.0)
## Espace personnel : arrêtés ou au travail, deux personnages plus proches
## que ce losange (un corps) s'écartent doucement l'un de l'autre.
const PERSONAL_SPACE: Vector2 = BODY_HALF * 2.0
const SEPARATION_SPEED: float = 40.0
## Groupe de tous les personnages (pour l'écartement doux).
const UNIT_GROUP: StringName = &"units"
## Contournement des bâtiments : le pied n'entre jamais dans l'emprise agrandie
## d'un demi-corps (il serait dessiné sur les murs ou le toit). Il passe par
## les coins de l'emprise agrandie d'un corps entier et d'une petite marge.
const AVOID_CORE_BODY: float = 0.5
const AVOID_MARGIN: Vector2 = Vector2(4.0, 2.0)
## Couches physiques : les personnages ne se bloquent pas entre eux, mais
## resteront arrêtés par les futurs obstacles placés sur la couche 1.
const LAYER_OBSTACLES: int = 1
const LAYER_UNITS: int = 2

const TEX_RING: Texture2D = preload("res://assets/shared/ui/selection_ring.png")

## Coup reçu (#38) : bref clignotement rouge.
const FLASH_TIME: float = 0.15
const FLASH_COLOR: Color = Color(1.0, 0.35, 0.35)
## Mort (#38) : sans dessin de mort, il tombe sur le côté ; le corps reste au
## sol, puis s'efface.
const FALL_TIME: float = 0.4
const CORPSE_TIME: float = 10.0
const CORPSE_FADE: float = 1.0
const CORPSE_TINT: Color = Color(0.7, 0.66, 0.66)

## Zone de clic sur le corps (en plus du losange au sol), calée sur le dessin.
var hit_rect: Rect2 = Rect2(-16.0, -50.0, 32.0, 54.0)
var sprite_scale: float = 0.7
var sprite_offset: Vector2 = Vector2(0.0, -40.0)
## Sans aucun dessin, le personnage est un rectangle de cette couleur, posé
## sur ses pieds (principe du PO : le jeu n'attend pas les dessins).
var placeholder_color: Color = Color(0.55, 0.55, 0.6)
var placeholder_size: Vector2 = Vector2(24.0, 40.0)
## PV d'une unité sans fiche (unité de test).
var default_hp: float = 10.0

## Allure : 1 = vitesse normale (un animal qui erre marche plus lentement).
var speed_factor: float = 1.0
var is_selected: bool = false
## Sa fiche de caractéristiques, tirée une seule fois à sa création.
var stats: UnitStats = null
## Ses points de vie (#38).
var health: Health = null
var anims: UnitAnimations = null
var _state: State = State.FREE
var _target: Vector2 = Vector2.ZERO
var _moving: bool = false
## Petit décalage propre à chaque personnage : deux personnages envoyés au
## même endroit n'empruntent pas exactement le même chemin.
var _spread: Vector2 = Vector2.ZERO

var _sprite: Sprite2D
var _ring: Sprite2D
var _placeholder: Polygon2D = null
var _clip_name: StringName = &""
var _anim_time: float = 0.0
var _facing_left: bool = false
## Dernière direction de marche (secteur de 45°, 0 = est, sens horaire).
var _sector: int = 2
var _hp_bar: HealthBar
var _flash: float = 0.0
var _death_time: float = 0.0

func _ready() -> void:
	collision_layer = LAYER_UNITS
	collision_mask = LAYER_OBSTACLES
	add_to_group(UNIT_GROUP)
	_spread = Vector2(randf_range(-12.0, 12.0), randf_range(-6.0, 6.0))
	if stats == null and class_id != "":
		stats = UnitStats.roll(class_id)
	if stats != null:
		_apply_stats()
	if health == null:
		health = Health.new()
		health.name = "Health"
		health.setup(stats.get_stat("pv") if stats != null else default_hp)
		add_child(health)
		health.hurt.connect(_on_hurt)
		health.died.connect(_on_died)
	if anims == null:
		anims = _make_animations()
	_build_visuals()

## Les systèmes lisent la fiche au lieu de chiffres écrits dans le code.
func _apply_stats() -> void:
	move_speed = stats.get_stat("vitesse")

## Nom affiché (panneau de sélection).
func get_display_name() -> String:
	return stats.display_name if stats != null else "Unité"

## À redéfinir : le jeu d'animations de la classe (null = rectangle).
func _make_animations() -> UnitAnimations:
	return null

func _build_visuals() -> void:
	_ring = Sprite2D.new()
	_ring.texture = TEX_RING
	_ring.visible = false
	add_child(_ring)

	_sprite = Sprite2D.new()
	_sprite.scale = Vector2(sprite_scale, sprite_scale)
	_sprite.offset = sprite_offset
	add_child(_sprite)

	if anims == null or not anims.has_clip(UnitAnimations.IDLE):
		var h: Vector2 = Vector2(placeholder_size.x / 2.0, placeholder_size.y)
		_placeholder = Polygon2D.new()
		_placeholder.color = placeholder_color
		_placeholder.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y),
			Vector2(h.x, 0.0), Vector2(-h.x, 0.0)])
		add_child(_placeholder)
		_sprite.visible = false
		hit_rect = Rect2(-h.x, -h.y, placeholder_size.x, h.y + 4.0)

	var coll := CollisionPolygon2D.new()
	coll.polygon = _make_diamond(BODY_HALF.x, BODY_HALF.y)
	add_child(coll)

	_hp_bar = HealthBar.new(32.0)
	_hp_bar.position = Vector2(0.0, hit_rect.position.y - 8.0)
	_hp_bar.visible = false
	add_child(_hp_bar)

func _make_diamond(half_w: float, half_h: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.0, -half_h), Vector2(half_w, 0.0),
		Vector2(0.0, half_h), Vector2(-half_w, 0.0),
	])

func _process(delta: float) -> void:
	if _state == State.DEAD:
		_update_death(delta)
		return
	_flash = maxf(0.0, _flash - delta)
	_update_state(delta)
	_separate(delta)
	_update_sprite(delta)
	_update_hp_bar()

## Arrêté : libre, sans ordre en cours. Les familles ajoutent leurs états
## « au travail » (récolte).
func is_settled() -> bool:
	return _state == State.FREE and not _moving

## Vrai si l'autre personnage est d'un camp ennemi.
func is_hostile_to(other: Unit) -> bool:
	return other != null and other.faction != faction

# -------------------------------------------------------------------------------
# Points de vie et mort (#38)
# -------------------------------------------------------------------------------
## Un coup : renvoie les PV vraiment retirés (0 s'il est déjà mort).
func take_damage(amount: float, source: Node = null) -> float:
	return health.take_damage(amount, source)

func is_dead() -> bool:
	return _state == State.DEAD

func _on_hurt(_amount: float, _source: Node) -> void:
	_flash = FLASH_TIME

## Il s'arrête, quitte la foule et la sélection ; le corps reste au sol.
func _on_died(_source: Node) -> void:
	stop()
	_state = State.DEAD
	_death_time = 0.0
	_flash = 0.0
	remove_from_group(UNIT_GROUP)
	collision_layer = 0
	set_selected(false)
	_hp_bar.visible = false
	_clip_name = &""
	died.emit(self)

## Barre de vie : quand il est sélectionné ou blessé.
func _update_hp_bar() -> void:
	_hp_bar.visible = is_selected or health.is_wounded()
	if _hp_bar.visible:
		_hp_bar.set_ratio(health.ratio())

## Chute (ou dessin de mort), corps au sol, puis effacement.
func _update_death(delta: float) -> void:
	_death_time += delta
	velocity = Vector2.ZERO
	var body: Node2D = _placeholder if _placeholder != null else _sprite
	if _placeholder == null and anims.has_clip(UnitAnimations.DEATH):
		var clip: UnitAnimations.Clip = anims.get_clip(UnitAnimations.DEATH)
		var picked: Array = UnitAnimations.pick(clip, _sector, _facing_left)
		_show(picked[0], clip.frames, UnitAnimations.frame_at(clip, _death_time), picked[1])
	else:
		var fall: float = ease(clampf(_death_time / FALL_TIME, 0.0, 1.0), 0.5)
		body.rotation = (-1.0 if _facing_left else 1.0) * PI / 2.0 * fall
	body.modulate = CORPSE_TINT
	if _death_time > CORPSE_TIME:
		modulate.a = clampf(1.0 - (_death_time - CORPSE_TIME) / CORPSE_FADE, 0.0, 1.0)
		if modulate.a <= 0.0:
			queue_free()

# -------------------------------------------------------------------------------
# Machine d'états commune
# -------------------------------------------------------------------------------
func _update_state(delta: float) -> void:
	if _state == State.FREE and _moving:
		if _move_towards(_target, delta, Vector2.ZERO):
			_moving = false

## Ordre de déplacement : toute tâche en cours s'arrête.
func move_to(world_pos: Vector2) -> void:
	if is_dead():
		return
	_state = State.FREE
	_target = _outside_buildings(world_pos)
	_moving = true

## Arrête tout mouvement et toute tâche.
func stop() -> void:
	if is_dead():
		return
	_state = State.FREE
	_moving = false
	velocity = Vector2.ZERO

# -------------------------------------------------------------------------------
# Écartement doux
# -------------------------------------------------------------------------------
## Un personnage arrêté s'éloigne des autres personnages arrêtés trop
## proches. En marche, on se croise librement (jamais de blocage).
func _separate(delta: float) -> void:
	if not is_settled():
		return
	var push: Vector2 = Vector2.ZERO
	for node: Node in get_tree().get_nodes_in_group(UNIT_GROUP):
		var other := node as Unit
		if other == null or other == self or not other.is_settled():
			continue
		var d: Vector2 = position - other.position
		var norm: float = _diamond_norm(d, PERSONAL_SPACE)
		if norm >= 1.0:
			continue
		if d.length_squared() < 0.01:
			# exactement au même endroit : directions opposées, propres au couple
			var pair_angle: float = fmod(float(mini(get_instance_id(), other.get_instance_id())) * 0.618, TAU)
			d = Vector2.RIGHT.rotated(pair_angle) * (1.0 if get_instance_id() < other.get_instance_id() else -1.0)
		push += d.normalized() * (1.0 - norm)
	if push.length_squared() < 0.0001:
		return
	var step: Vector2 = push.normalized() * SEPARATION_SPEED * delta
	if _is_in_building(position + step):
		return
	position += step

# -------------------------------------------------------------------------------
# Déplacement et contournement des bâtiments
# -------------------------------------------------------------------------------
## Avance vers dest. Avec reach nul, on vise le point exact ; sinon on
## s'arrête en entrant dans le losange de demi-taille reach autour de dest
## (en visant dest + aim_offset).
func _move_towards(dest: Vector2, delta: float, reach: Vector2, aim_offset: Vector2 = Vector2.ZERO) -> bool:
	var speed: float = move_speed * speed_factor
	var to: Vector2 = dest - position
	var arrived: bool
	if reach == Vector2.ZERO:
		arrived = to.length() <= maxf(1.0, speed * delta)
		if arrived:
			position = dest
	else:
		arrived = absf(to.x) / reach.x + absf(to.y) / reach.y <= 1.0
	if arrived:
		velocity = Vector2.ZERO
		return true
	var goal: Vector2 = dest + aim_offset
	var aim: Vector2 = _steer(goal)
	if aim != goal and position.distance_to(aim) <= speed * delta:
		position = aim  # coin du contournement atteint, sans le dépasser
		return false
	velocity = (aim - position).normalized() * speed
	_face(velocity)
	move_and_slide()
	return false

## Oriente le personnage vers une direction (secteur et gauche/droite).
func _face(dir: Vector2) -> void:
	if dir.length_squared() < 0.0001:
		return
	_sector = posmod(int(round(dir.angle() / (PI / 4.0))), 8)
	if absf(dir.normalized().x) > 0.01:
		_facing_left = dir.x < 0.0

## Prochain point à viser pour aller à dest sans marcher sur un bâtiment :
## dest elle-même si la ligne droite est libre, sinon un coin du bâtiment.
## Un bâtiment qui contient dest (dépôt) ou le personnage (il en sort) est
## ignoré.
func _steer(dest: Vector2) -> Vector2:
	for node: Node in get_tree().get_nodes_in_group(TownCenter.GROUP):
		var building := node as Node2D
		var half: Vector2 = building.get_footprint_half()
		var core: Vector2 = half + BODY_HALF * AVOID_CORE_BODY
		var c: Vector2 = building.position
		if _diamond_norm(position - c, core) < 1.0 or _diamond_norm(dest - c, core) < 1.0:
			continue
		if _crosses_diamond(position, dest, c, core):
			return _detour(dest, c, core, half + BODY_HALF + AVOID_MARGIN)
	return dest

## Plus court chemin par un ou deux coins voisins du losange `outer` ;
## renvoie le premier point de ce chemin.
func _detour(dest: Vector2, c: Vector2, core: Vector2, outer: Vector2) -> Vector2:
	var corners: Array[Vector2] = [c + Vector2(-outer.x, 0.0), c + Vector2(0.0, -outer.y),
		c + Vector2(outer.x, 0.0), c + Vector2(0.0, outer.y)]
	var best: Vector2 = dest
	var best_len: float = INF
	for i in 4:
		var k: Vector2 = corners[i]
		if _crosses_diamond(position, k, c, core):
			continue
		var to_k: float = position.distance_to(k)
		if not _crosses_diamond(k, dest, c, core) and to_k + k.distance_to(dest) < best_len:
			best_len = to_k + k.distance_to(dest)
			best = k if to_k > 0.5 else dest
		for j: int in [(i + 1) % 4, (i + 3) % 4]:
			var k2: Vector2 = corners[j]
			var length: float = to_k + k.distance_to(k2) + k2.distance_to(dest)
			if not _crosses_diamond(k2, dest, c, core) and length < best_len:
				best_len = length
				best = k if to_k > 0.5 else k2
	return best

## Distance « losange » : 1 sur le bord du losange de demi-taille half.
static func _diamond_norm(d: Vector2, half: Vector2) -> float:
	return absf(d.x) / half.x + absf(d.y) / half.y

## Vrai si le segment a-b passe à l'intérieur du losange (centre c). Dans le
## repère s = u + v, t = u - v, le losange devient un carré : on découpe le
## segment par ses deux bandes (méthode de Liang-Barsky).
static func _crosses_diamond(a: Vector2, b: Vector2, c: Vector2, half: Vector2) -> bool:
	var ua: Vector2 = (a - c) / half
	var ub: Vector2 = (b - c) / half
	var pa: Vector2 = Vector2(ua.x + ua.y, ua.x - ua.y)
	var d: Vector2 = Vector2(ub.x + ub.y, ub.x - ub.y) - pa
	var lim: float = 0.999
	var t0: float = 0.0
	var t1: float = 1.0
	for axis in 2:
		if absf(d[axis]) < 1e-9:
			if absf(pa[axis]) >= lim:
				return false
			continue
		var ta: float = (-lim - pa[axis]) / d[axis]
		var tb: float = (lim - pa[axis]) / d[axis]
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
		if t0 >= t1:
			return false
	return true

## Vrai si le point est sur l'emprise d'un bâtiment (agrandie d'un demi-corps).
func _is_in_building(p: Vector2) -> bool:
	for node: Node in get_tree().get_nodes_in_group(TownCenter.GROUP):
		var building := node as Node2D
		var core: Vector2 = building.get_footprint_half() + BODY_HALF * AVOID_CORE_BODY
		if _diamond_norm(p - building.position, core) < 1.0:
			return true
	return false

## Une destination sur un bâtiment est ramenée à son bord, du côté du
## personnage.
func _outside_buildings(dest: Vector2) -> Vector2:
	for node: Node in get_tree().get_nodes_in_group(TownCenter.GROUP):
		var building := node as Node2D
		var half: Vector2 = building.get_footprint_half()
		var core: Vector2 = half + BODY_HALF * AVOID_CORE_BODY
		var c: Vector2 = building.position
		if _diamond_norm(dest - c, core) >= 1.0 or _diamond_norm(position - c, core) < 1.0:
			continue
		var from_c: Vector2 = position - c
		return c + from_c / _diamond_norm(from_c, half + BODY_HALF)
	return dest

# -------------------------------------------------------------------------------
# Affichage
# -------------------------------------------------------------------------------
## Activité à montrer : à redéfinir par les familles (attaque…). Un coup
## reçu montre son dessin s'il existe ; sinon il garde son activité.
func _current_clip() -> StringName:
	if _flash > 0.0 and anims.has_clip(UnitAnimations.HURT):
		return UnitAnimations.HURT
	return UnitAnimations.WALK if velocity.length_squared() > 1.0 else UnitAnimations.IDLE

## Image fixe qui remplace l'animation (par exemple la charge portée), ou null.
func _static_override() -> Texture2D:
	return null

func _update_sprite(delta: float) -> void:
	var tint: Color = Color.WHITE.lerp(FLASH_COLOR, _flash / FLASH_TIME)
	if _placeholder != null:
		_placeholder.scale.x = -1.0 if _facing_left else 1.0
		_placeholder.modulate = tint
		return
	_sprite.modulate = tint
	var override: Texture2D = _static_override()
	if override != null:
		_clip_name = &""
		_show(override, 1, 0, _facing_left)
		return
	var wanted: StringName = _current_clip()
	var clip_name: StringName = _available_clip(wanted)
	if clip_name != _clip_name:
		_clip_name = clip_name
		_anim_time = 0.0
	else:
		_anim_time += delta
	var clip: UnitAnimations.Clip = anims.get_clip(clip_name)
	var picked: Array = UnitAnimations.pick(clip, _sector, _facing_left)
	_show(picked[0], clip.frames, UnitAnimations.frame_at(clip, _anim_time), picked[1])

## Repli : une activité sans dessin prend l'image de repos.
func _available_clip(wanted: StringName) -> StringName:
	return wanted if anims.has_clip(wanted) else UnitAnimations.IDLE

func _show(tex: Texture2D, frames: int, frame: int, flip: bool) -> void:
	_sprite.texture = tex
	_sprite.hframes = frames
	_sprite.frame = frame
	_sprite.flip_h = flip

# -------------------------------------------------------------------------------
# Sélection
# -------------------------------------------------------------------------------
func set_selected(value: bool) -> void:
	is_selected = value
	# Seul l'anneau au sol signale la sélection : le dessin garde ses couleurs.
	_ring.visible = value
	if value:
		emit_signal("selected", self)

## Vrai si le point (coordonnées monde) touche le personnage : son losange
## au sol ou son corps. Un corps au sol ne se sélectionne pas.
func hit_test(world_pos: Vector2) -> bool:
	if is_dead():
		return false
	var local: Vector2 = world_pos - position
	if absf(local.x) / BODY_HALF.x + absf(local.y) / BODY_HALF.y <= 1.0:
		return true
	return hit_rect.has_point(local)
