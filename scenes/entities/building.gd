extends Node2D

class_name Building

## Base commune des bâtiments (#53) : emprise au sol, points de vie (#38),
## sélection avec anneau et zone de clic (#33), états de dégâts (#45),
## réparation, file de production, et chantier. Le Town Center en hérite ;
## les autres bâtiments sont décrits dans resources/batiments.cfg.
##
## Un bâtiment posé par le joueur commence en chantier : fondations, puis
## échafaudage à partir de la moitié du travail, puis terminé. Ses points
## de vie montent avec l'avancement. Chaque bâtisseur fournit du travail
## selon sa force de construction ; le chantier retient ce que chacun a
## fourni pour calculer la qualité des fondations (#55).

## Détruit (#38) : il devient une ruine (un chantier, lui, disparaît).
signal destroyed
## Son état de dégâts change (#45) : intact, endommagé, en feu, ruine.
signal damage_state_changed(state: DamageStates.State)
## Une unité sort de sa file de production.
signal unit_produced(building: Building, class_id: String)
## Le chantier est terminé.
signal completed(building: Building)
## Usure (#55) : il passe sous le seuil où il a l'air négligé (50 %).
signal neglected(building: Building)
## Usure : il passe sous le seuil où il menace de s'effondrer (25 %).
signal crumbling(building: Building)
## Usure : l'entretien est à 0, il s'effondrera dans COLLAPSE_WARNING secondes.
signal collapse_warning(building: Building)
## Il s'effondre (juste avant de devenir une ruine) : la file qu'il
## emporte, pour la rembourser.
signal collapsed(building: Building, queue: Array[String])

## Groupe des bâtiments : les personnages les contournent (Unit._steer).
const GROUP: StringName = &"buildings"
## Anneau de sélection au sol, à la taille d'une tuile (dessiné sous le bâtiment).
const TEX_RING: Texture2D = preload("res://assets/shared/ui/selection_ring_building.png")
## Le chantier : fondations, puis échafaudage (dessins d'une tuile tirés par
## tools/pixel-art/make_construction_site.py, à l'échelle du Town Center).
const TEX_FOUNDATION: Texture2D = preload("res://assets/shared/buildings/site_foundation.png")
const TEX_SCAFFOLD: Texture2D = preload("res://assets/shared/buildings/site_scaffold.png")
const SITE_SCALE: float = 0.6
const SITE_OFFSET: Vector2 = Vector2(0.0, -50.0)
## Zones de clic du chantier, pour une tuile (générées par tools/hit_shapes.py).
const HIT_FOUNDATION: Array[Vector2] = [Vector2(-65.4, -9.0), Vector2(0.6, -41.4), Vector2(66.0, -8.4), Vector2(66.0, 1.2), Vector2(1.2, 33.6), Vector2(-0.6, 33.6), Vector2(-66.0, 0.6)]
const HIT_SCAFFOLD: Array[Vector2] = [Vector2(-61.2, -58.8), Vector2(-1.2, -88.8), Vector2(1.8, -88.8), Vector2(62.4, -58.2), Vector2(64.2, 0.6), Vector2(1.2, 32.4), Vector2(-11.4, 34.8), Vector2(-32.4, 35.4), Vector2(-39.0, 32.4), Vector2(-64.2, 9.0), Vector2(-64.8, -17.4)]
## Étapes du chantier : l'échafaudage remplace les fondations à la moitié.
enum Stage { FOUNDATION, SCAFFOLD, DONE }
const STAGE_LABELS: Array[String] = ["fondations", "échafaudage", "terminé"]
const SCAFFOLD_FROM: float = 0.5
## Points de vie d'un chantier tout juste posé ; ils montent ensuite avec
## le travail, jusqu'au maximum.
const SITE_START_HP: float = 1.0
## Réparation (#45), comme dans Age of Empires II : remettre 100 % de ses PV
## coûte la moitié de ses matériaux (pas l'or), payés au fur et à mesure.
const REPAIR_COST_SHARE: float = 0.5
## Sans dessin, un bâtiment est un bloc de sa couleur (principe du PO : le
## jeu n'attend pas les dessins) ; sa hauteur à l'écran, pour une tuile.
const BLOCK_HEIGHT: float = 44.0
const RUIN_BLOCK_HEIGHT: float = 8.0
const RUIN_TINT: Color = Color(0.35, 0.32, 0.3)
## Barre d'avancement du chantier.
const PROGRESS_COLOR: Color = Color(1.0, 0.85, 0.35)

## --- Usure et entretien (#55) -------------------------------------------------
## Décision du PO : l'usure suit le calendrier (#57), pas les minutes réelles.
## En attendant l'horloge, un mois dure 30 minutes de jeu à vitesse normale.
const MONTH_SECONDS: float = 1800.0
## Usure par mois, selon le matériau : bois −30 %, pierre −12 % (décision du
## PO). Un bâtiment mêlé s'use selon sa composition (la part de chaque
## matériau dans son prix, l'or ne compte pas).
const WEAR_PER_MONTH: Dictionary = {"bois": 0.30, "pierre": 0.12}
## L'usure est multipliée par 1 pour des fondations parfaites, jusqu'à 3
## pour les pires.
const WEAR_WORST_FOUNDATIONS: float = 3.0
## Coefficient de destruction : ×1 à 100 % d'entretien, montée régulière
## jusqu'à ×3 à 0 %. À 50 %, un coup de 10 en fait 20.
const DESTRUCTION_MAX: float = 3.0
## Sous 50 % : il a l'air négligé (sa couleur se ternit et verdit).
const NEGLECTED_BELOW: float = 0.5
const NEGLECTED_TINT: Color = Color(0.78, 0.86, 0.68)
## Sous 25 % : il perd lentement des points de vie (0,1 % de ses PV par
## seconde, provisoire) et une alerte prévient le joueur.
const CRUMBLING_BELOW: float = 0.25
const CRUMBLE_HP_PER_SECOND: float = 0.001
## À 0 % : une alerte, puis il s'effondre quelques secondes plus tard.
const COLLAPSE_WARNING: float = 5.0
## L'effondrement blesse les unités à moins d'une tuile de son emprise :
## 20 dégâts pour une tuile, 10 de plus par tuile de côté, 40 au plus.
const COLLAPSE_DAMAGE_MIN: float = 20.0
const COLLAPSE_DAMAGE_PER_TILE: float = 10.0
const COLLAPSE_DAMAGE_MAX: float = 40.0
const COLLAPSE_REACH_TILES: float = 1.0
## Entretenir : remettre de 0 à 100 % coûte 20 % de ses matériaux (hors or),
## payés au fur et à mesure.
const UPKEEP_COST_SHARE: float = 0.2
## Reprise des fondations, par un artisan : un quart du prix du bâtiment,
## payé d'avance, puis la moitié du travail du chantier (provisoire).
const REFOUND_COST_SHARE: float = 0.25
const REFOUND_WORK_SHARE: float = 0.5
## Elle n'est proposée que pour des fondations fragiles : sous 70 %
## (provisoire ; un artisan en fait environ 80 %).
const REFOUND_BELOW: float = 0.7
## Les intempéries (#58) accéléreront l'usure : ce facteur viendra de la météo.
const WEATHER_WEAR_FACTOR: float = 1.0

## Bâtiment du catalogue (resources/batiments.cfg), ou « town_center ».
var type_id: String = ""
## Son matériau (#70) : « bois » ou « pierre ». Il change le prix, les PV, la
## durée du chantier et le dessin.
var build_material: String = "bois"
## Tuiles qu'il occupe sur la carte (le jeu les remplit à la pose).
var tiles: Array[Vector2i] = []
## Faux tant que le chantier n'est pas fini.
var built: bool = true
var work_done: float = 0.0
var work_needed: float = 1.0
## Travail fourni par chaque bâtisseur : id → [travail, maîtrise].
var contributions: Dictionary = {}
## Qualité des fondations, de 0 à 1, fixée à la fin du chantier (#55).
var foundation_quality: float = 1.0
var health: Health = null
var damage_state: DamageStates.State = DamageStates.State.INTACT
var is_selected: bool = false
## Matériaux déjà payés pour la réparation, pas encore employés (#45).
var repair_credit: Dictionary = {}
## Entretien (#55), de 0 à 1 : il baisse avec le temps une fois le bâtiment
## terminé, et remonte quand on l'entretient.
var upkeep: float = 1.0
## Matériaux déjà payés pour l'entretien, pas encore employés.
var upkeep_credit: Dictionary = {}
## Reprise des fondations (#55) : travail restant (0 = aucune en cours), et
## travail fourni par chaque artisan : id → [travail, maîtrise].
var refound_left: float = 0.0
var refound_needed: float = 0.0
var refound_contributions: Dictionary = {}
## Vrai s'il s'est effondré (plutôt que détruit par des coups).
var has_collapsed: bool = false
var _neglected_sent: bool = false
var _crumbling_sent: bool = false
## Secondes avant l'effondrement (négatif : pas d'effondrement annoncé).
var _collapse_timer: float = -1.0

## Le jeu dit si une unité de cette classe peut sortir (#90) : sans place
## de population, elle attend, prête, dans la file.
var room_check: Callable = Callable()
var _queue: Array[String] = []
var _time_left: float = 0.0
var _ruined: bool = false
var _sprite: Sprite2D = null
var _block: _Block = null
var _ring: Sprite2D = null
var _flames: Flames = null
var _hp_bar: HealthBar = null
var _progress_bar: HealthBar = null

## Un bâtiment du catalogue, terminé ou en chantier (à appeler avant de
## l'ajouter à la scène).
func setup(id: String, as_site: bool = false, mat: String = "bois") -> void:
	type_id = id
	build_material = mat
	built = not as_site
	work_needed = maxf(1.0, BuildingCatalog.work(id, mat))
	work_done = 0.0 if as_site else work_needed
	if as_site:
		foundation_quality = 0.0

func _ready() -> void:
	add_to_group(GROUP)
	health = Health.new()
	health.name = "Health"
	health.setup(get_max_hp())
	if not built:
		health.hp = minf(SITE_START_HP, health.max_hp)
	add_child(health)
	health.died.connect(_on_destroyed)
	health.hurt.connect(_on_hurt)
	_build_visual()

# -------------------------------------------------------------------------------
# Ce qui change d'un bâtiment à l'autre (le Town Center redéfinit tout cela)
# -------------------------------------------------------------------------------
func display_name() -> String:
	return BuildingCatalog.display_name(type_id)

## Nom propre (« Town Center ») : pas de minuscule après l'article.
func is_proper_noun() -> bool:
	return false

func is_feminine() -> bool:
	return BuildingCatalog.is_feminine(type_id)

func get_cost() -> Dictionary:
	return BuildingCatalog.cost(type_id, build_material)

func get_max_hp() -> float:
	return BuildingCatalog.max_hp(type_id, build_material)

func get_footprint_tiles() -> int:
	return BuildingCatalog.footprint_tiles(type_id)

## Les classes qu'il produit (#53) : leur prix, leur durée et leurs places
## sont dans resources/classes.cfg.
func get_products() -> Array[String]:
	return []

## Dessins des états de dégâts (intact, endommagé, en feu, ruine), ou rien :
## il est alors dessiné comme un bloc de sa couleur.
func _state_textures() -> Array[Texture2D]:
	return []

func _sprite_scale() -> float:
	return SITE_SCALE

func _sprite_offset() -> Vector2:
	return Vector2.ZERO

## Foyers des flammes quand il est en feu, en pixels du dessin.
func _fire_spots() -> Array[Vector2]:
	return []

## Zone de clic du dessin terminé, en coordonnées locales.
func _hit_polygon() -> Array[Vector2]:
	var half: Vector2 = get_footprint_half()
	var h: float = (RUIN_BLOCK_HEIGHT if _ruined else BLOCK_HEIGHT) * get_footprint_tiles()
	return [Vector2(-half.x, 0.0), Vector2(-half.x, -h), Vector2(0.0, -half.y - h),
		Vector2(half.x, -h), Vector2(half.x, 0.0), Vector2(0.0, half.y)]

## Hauteur de la barre de vie au-dessus du centre de l'emprise.
func _bar_height() -> float:
	return (BLOCK_HEIGHT + 20.0) * get_footprint_tiles() + get_footprint_half().y

## Places de population qu'il donne (#90) : terminé et debout seulement.
func get_places() -> int:
	return BuildingCatalog.places(type_id) if built and not _ruined else 0

## Les peureux s'y abritent (#39) : le Town Center seulement, pour l'instant.
func is_refuge() -> bool:
	return false

# -------------------------------------------------------------------------------
# Noms
# -------------------------------------------------------------------------------
## « la maison », « le Town Center » ; capital : « La maison ».
func the_name(capital: bool = false) -> String:
	var noun: String = display_name() if is_proper_noun() else display_name().to_lower()
	var article: String = "l'" if noun.left(1).to_lower() in ["a", "e", "é", "i", "o", "u"] \
		else ("la " if is_feminine() else "le ")
	var text: String = article + noun
	return text.left(1).to_upper() + text.substr(1) if capital else text

## Accord : « e » au féminin (« terminée », « détruite »).
func e() -> String:
	return "e" if is_feminine() else ""

# -------------------------------------------------------------------------------
# Affichage
# -------------------------------------------------------------------------------
func _build_visual() -> void:
	var tiles: float = float(get_footprint_tiles())
	_ring = Sprite2D.new()
	_ring.texture = TEX_RING
	_ring.scale = Vector2(tiles, tiles)
	_ring.visible = false
	add_child(_ring)
	_sprite = Sprite2D.new()
	add_child(_sprite)
	_block = _Block.new()
	_block.half = get_footprint_half()
	add_child(_block)
	_flames = Flames.new()
	var spots: Array[Vector2] = []
	var textures: Array[Texture2D] = _state_textures()
	if not textures.is_empty():
		var half: Vector2 = textures[0].get_size() / 2.0
		for px: Vector2 in _fire_spots():
			spots.append((px - half + _sprite_offset()) * _sprite_scale())
	_flames.setup(spots, _sprite_scale())
	_flames.visible = false
	add_child(_flames)
	_hp_bar = HealthBar.new(96.0 * minf(tiles, 1.5))
	_hp_bar.position = Vector2(0.0, -_bar_height())
	_hp_bar.visible = false
	add_child(_hp_bar)
	_progress_bar = HealthBar.new(80.0)
	_progress_bar.fixed_color = PROGRESS_COLOR
	_progress_bar.position = Vector2(0.0, -_bar_height() + 7.0)
	_progress_bar.visible = false
	add_child(_progress_bar)
	_refresh_look()

## Le dessin du moment : chantier (fondations, échafaudage), ou bâtiment
## selon son état de dégâts.
func _refresh_look() -> void:
	var tiles: float = float(get_footprint_tiles())
	var textures: Array[Texture2D] = _state_textures()
	_block.visible = false
	_sprite.visible = true
	if not built:
		_sprite.texture = TEX_SCAFFOLD if stage() == Stage.SCAFFOLD else TEX_FOUNDATION
		_sprite.scale = Vector2(SITE_SCALE, SITE_SCALE) * tiles
		_sprite.offset = SITE_OFFSET
		_sprite.modulate = Color.WHITE
	elif not textures.is_empty():
		_sprite.texture = textures[damage_state]
		_sprite.scale = Vector2(_sprite_scale(), _sprite_scale())
		_sprite.offset = _sprite_offset()
		# négligé (#55) : sa couleur se ternit (en attendant ses dessins)
		_sprite.modulate = NEGLECTED_TINT if is_neglected() else Color.WHITE
	else:
		_sprite.visible = false
		_block.visible = true
		_block.color = BuildingCatalog.color(type_id)
		_block.height = (RUIN_BLOCK_HEIGHT if _ruined else BLOCK_HEIGHT) * tiles
		_block.tint = RUIN_TINT if _ruined else (NEGLECTED_TINT if is_neglected() else Color.WHITE)
		_block.queue_redraw()
	_flames.visible = built and damage_state == DamageStates.State.BURNING

func _process(delta: float) -> void:
	# barre de vie : quand il est sélectionné ou abîmé ; barre d'avancement
	# pendant le chantier
	_hp_bar.visible = not _ruined and (is_selected or health.is_wounded())
	if _hp_bar.visible:
		_hp_bar.set_ratio(health.ratio())
	_progress_bar.visible = not built and not _ruined
	if _progress_bar.visible:
		_progress_bar.set_ratio(progress())
	_update_production(delta)
	wear(delta)

func set_selected(value: bool) -> void:
	is_selected = value
	_ring.visible = value

func is_ring_visible() -> bool:
	return _ring.visible

func are_flames_visible() -> bool:
	return _flames.visible

func get_flames() -> Flames:
	return _flames

## Dessin affiché (null s'il est dessiné en bloc).
func get_texture() -> Texture2D:
	return _sprite.texture if _sprite.visible else null

func is_block() -> bool:
	return _block.visible

# -------------------------------------------------------------------------------
# Emprise et zone de clic
# -------------------------------------------------------------------------------
## Emprise au sol : losange de get_footprint_tiles() tuiles de côté
## (demi-largeur, demi-hauteur).
func get_footprint_half() -> Vector2:
	return Vector2(64.0, 32.0) * float(get_footprint_tiles())

## Vrai si le point touche le bâtiment : emprise au sol ou dessin.
func contains_point(world_pos: Vector2) -> bool:
	var local: Vector2 = world_pos - global_position
	var half: Vector2 = get_footprint_half()
	if (absf(local.x) / half.x + absf(local.y) / half.y) <= 1.0:
		return true
	var poly: Array[Vector2] = _hit_polygon()
	if not built:
		var tiles: float = float(get_footprint_tiles())
		poly = []
		for p: Vector2 in (HIT_SCAFFOLD if stage() == Stage.SCAFFOLD else HIT_FOUNDATION):
			poly.append(p * tiles)
	return Geometry2D.is_point_in_polygon(local, PackedVector2Array(poly))

# -------------------------------------------------------------------------------
# Chantier
# -------------------------------------------------------------------------------
## Avancement du chantier, de 0 à 1 (1 une fois terminé).
func progress() -> float:
	return 1.0 if built else clampf(work_done / work_needed, 0.0, 1.0)

func stage() -> Stage:
	if built:
		return Stage.DONE
	return Stage.SCAFFOLD if progress() >= SCAFFOLD_FROM else Stage.FOUNDATION

## Un chantier qui attend encore du travail (pas détruit).
func needs_work() -> bool:
	return not built and not _ruined and is_inside_tree()

## Du travail fourni par un bâtisseur, avec sa maîtrise (0 à 1). Les points
## de vie montent d'autant. Renvoie vrai si le chantier vient d'être terminé.
func add_work(builder: Node, amount: float, mastery: float) -> bool:
	if not needs_work() or amount <= 0.0:
		return false
	var w: float = minf(amount, work_needed - work_done)
	var before: Stage = stage()
	work_done += w
	var key: int = builder.get_instance_id() if builder != null else 0
	var c: Array = contributions.get(key, [0.0, mastery])
	contributions[key] = [float(c[0]) + w, mastery]
	health.heal(health.max_hp * w / work_needed)
	if work_done >= work_needed - 0.0001:
		_complete()
		return true
	if stage() != before:
		_refresh_look()
	return false

## Travail fourni par ce bâtisseur sur ce chantier.
func work_of(builder: Node) -> float:
	return float(contributions.get(builder.get_instance_id(), [0.0])[0])

## Qualité des fondations : la moyenne des maîtrises des bâtisseurs,
## pondérée par le travail de chacun.
func compute_quality() -> float:
	var total: float = 0.0
	var weighted: float = 0.0
	for c: Array in contributions.values():
		total += float(c[0])
		weighted += float(c[0]) * float(c[1])
	return weighted / total if total > 0.0 else 0.0

func _complete() -> void:
	built = true
	work_done = work_needed
	upkeep = 1.0
	foundation_quality = compute_quality()
	damage_state = DamageStates.state_for(health)
	_refresh_look()
	completed.emit(self)

## Ce que rend l'annulation du chantier : la part du prix qui n'a pas
## encore été bâtie (un chantier fait à 40 % rend 60 %), arrondie au-dessous.
func cancel_refund() -> Dictionary:
	if built:
		return {}
	return Costs.scaled_down(get_cost(), 1.0 - progress())

# -------------------------------------------------------------------------------
# Points de vie, dégâts, ruine
# -------------------------------------------------------------------------------
## Un coup reçu (attaque, météo, apocalypse) : multiplié par le coefficient
## de destruction (#55).
func take_damage(amount: float, source: Node = null) -> float:
	return health.take_damage(amount * destruction_factor(), source)

func is_ruined() -> bool:
	return _ruined

## À 0 PV, il devient une ruine : plus de production ni de dépôt. Il reste
## un obstacle sur la carte, et ne se répare pas (décision du PO).
func _on_destroyed(_source: Node) -> void:
	_ruined = true
	_queue.clear()
	damage_state = DamageStates.State.RUIN
	_refresh_look()
	damage_state_changed.emit(damage_state)
	destroyed.emit()

## Un coup reçu : son dessin suit ses points de vie. À 0, c'est la ruine
## qui s'en charge (pas de « en feu » juste avant).
func _on_hurt(_amount: float, _source: Node) -> void:
	if health.hp > 0.0:
		_update_damage_state()

func _update_damage_state() -> void:
	if not built:
		return  # un chantier n'a pas d'états de dégâts
	var state: DamageStates.State = DamageStates.state_for(health)
	if state == damage_state:
		return
	damage_state = state
	_refresh_look()
	damage_state_changed.emit(state)

# -------------------------------------------------------------------------------
# Usure, entretien et effondrement (#55)
# -------------------------------------------------------------------------------
## Le bâtiment s'use : terminé et debout seulement (un chantier ne s'use pas).
func wears() -> bool:
	return built and not _ruined

## Usure par seconde de jeu à fondations parfaites : la moyenne de l'usure
## de ses matériaux, pondérée par leur part dans son prix (hors or).
func material_wear_per_second() -> float:
	var total: float = 0.0
	var weighted: float = 0.0
	var cost: Dictionary = get_cost()
	for res: String in cost:
		if WEAR_PER_MONTH.has(res):
			total += float(cost[res])
			weighted += float(cost[res]) * float(WEAR_PER_MONTH[res])
	var per_month: float = weighted / total if total > 0.0 else float(WEAR_PER_MONTH["bois"])
	return per_month / MONTH_SECONDS

## Multiplicateur d'usure des fondations : ×1 parfaites, ×3 les pires.
func foundation_wear_factor() -> float:
	return 1.0 + (WEAR_WORST_FOUNDATIONS - 1.0) * (1.0 - clampf(foundation_quality, 0.0, 1.0))

## Entretien perdu par seconde de jeu.
func wear_per_second() -> float:
	return material_wear_per_second() * foundation_wear_factor() * WEATHER_WEAR_FACTOR

## Coefficient de destruction : ×1 bien entretenu, jusqu'à ×3 à 0 %.
func destruction_factor() -> float:
	if not built:
		return 1.0
	return 1.0 + (DESTRUCTION_MAX - 1.0) * (1.0 - clampf(upkeep, 0.0, 1.0))

func is_neglected() -> bool:
	return built and not _ruined and upkeep < NEGLECTED_BELOW

## Sous 25 % : il menace de s'effondrer.
func is_crumbling() -> bool:
	return built and not _ruined and upkeep < CRUMBLING_BELOW

## L'effondrement est annoncé : il tombera dans quelques secondes.
func is_collapsing() -> bool:
	return _collapse_timer >= 0.0

func collapse_time_left() -> float:
	return maxf(_collapse_timer, 0.0)

## Le temps passe (delta secondes de jeu) : l'entretien baisse ; sous 25 %,
## il perd des PV ; à 0, l'effondrement est annoncé, puis a lieu.
func wear(delta: float) -> void:
	if not wears() or delta <= 0.0:
		return
	var was_neglected: bool = is_neglected()
	upkeep = maxf(0.0, upkeep - wear_per_second() * delta)
	if is_neglected() != was_neglected:
		_refresh_look()
	if is_neglected() and not _neglected_sent:
		_neglected_sent = true
		neglected.emit(self)
	if is_crumbling():
		if not _crumbling_sent:
			_crumbling_sent = true
			crumbling.emit(self)
		# une perte directe : le coefficient de destruction ne s'y applique pas
		health.take_damage(health.max_hp * CRUMBLE_HP_PER_SECOND * delta)
		if _ruined:
			return
	if upkeep <= 0.0:
		if _collapse_timer < 0.0:
			_collapse_timer = COLLAPSE_WARNING
			collapse_warning.emit(self)
		else:
			_collapse_timer -= delta
			if _collapse_timer <= 0.0:
				collapse()

## L'effondrement : la file est emportée (le jeu la rembourse et blesse les
## unités proches), puis il devient une ruine.
func collapse() -> void:
	if _ruined:
		return
	has_collapsed = true
	_collapse_timer = -1.0
	var lost: Array[String] = _queue.duplicate()
	collapsed.emit(self, lost)
	health.take_damage(health.hp)

## Dégâts de l'effondrement : selon la taille du bâtiment.
func collapse_damage() -> float:
	return clampf(COLLAPSE_DAMAGE_MIN + COLLAPSE_DAMAGE_PER_TILE * float(get_footprint_tiles() - 1),
		COLLAPSE_DAMAGE_MIN, COLLAPSE_DAMAGE_MAX)

## Vrai si ce point est à moins d'une tuile de son emprise : là, un
## effondrement blesse.
func in_collapse_reach(world_pos: Vector2) -> bool:
	var local: Vector2 = world_pos - global_position
	var half: Vector2 = get_footprint_half() + Vector2(64.0, 32.0) * COLLAPSE_REACH_TILES
	return absf(local.x) / half.x + absf(local.y) / half.y <= 1.0

## On peut l'entretenir : terminé, debout, et pas à 100 %.
func needs_upkeep() -> bool:
	return built and not _ruined and upkeep < 0.999

## Matériaux à payer pour 100 % d'entretien : 20 % de son prix, hors or.
func upkeep_cost_full() -> Dictionary:
	var out: Dictionary = {}
	var cost: Dictionary = get_cost()
	for res: String in cost:
		if res != "or":
			out[res] = float(cost[res]) * UPKEEP_COST_SHARE
	return out

## Remonte l'entretien (les matériaux sont payés par le jeu) ; renvoie ce
## qui a vraiment été rendu.
func maintain(amount: float) -> float:
	if not needs_upkeep():
		return 0.0
	var before: float = upkeep
	var was_neglected: bool = is_neglected()
	upkeep = minf(1.0, upkeep + maxf(0.0, amount))
	if upkeep > 0.0:
		_collapse_timer = -1.0
	if upkeep >= CRUMBLING_BELOW:
		_crumbling_sent = false
	if upkeep >= NEGLECTED_BELOW:
		_neglected_sent = false
	if is_neglected() != was_neglected:
		_refresh_look()
	return upkeep - before

## Reprise des fondations : possible s'il est debout, sans reprise en
## cours, et si ses fondations sont fragiles (sous 70 %).
func can_refound() -> bool:
	return built and not _ruined and refound_left <= 0.0 and foundation_quality < REFOUND_BELOW

## Le prix d'une reprise : un quart du prix du bâtiment.
func refound_cost() -> Dictionary:
	var out: Dictionary = {}
	var cost: Dictionary = get_cost()
	for res: String in cost:
		out[res] = ceili(float(cost[res]) * REFOUND_COST_SHARE - 0.0001)
	return out

## La reprise est payée : elle attend le travail d'artisans.
func start_refound() -> void:
	refound_needed = maxf(1.0, work_needed * REFOUND_WORK_SHARE)
	refound_left = refound_needed
	refound_contributions = {}

func refound_pending() -> bool:
	return built and not _ruined and refound_left > 0.0

## Avancement de la reprise, de 0 à 1.
func refound_progress() -> float:
	return 1.0 - refound_left / refound_needed if refound_needed > 0.0 else 0.0

## Un humain peut-il y travailler (#53, #55) ? Un chantier : tout le monde.
## Une reprise de fondations : un artisan seulement.
func accepts_work(worker: Node) -> bool:
	if needs_work():
		return true
	return refound_pending() and worker != null and str(worker.get("class_id")) == "artisan"

## Du travail de reprise : à la fin, les fondations prennent la maîtrise des
## artisans qui l'ont faite (jamais moins qu'avant). Renvoie vrai si elle
## vient de se terminer.
func add_refound_work(worker: Node, amount: float, mastery: float) -> bool:
	if not refound_pending() or amount <= 0.0:
		return false
	var w: float = minf(amount, refound_left)
	refound_left -= w
	var key: int = worker.get_instance_id() if worker != null else 0
	var c: Array = refound_contributions.get(key, [0.0, mastery])
	refound_contributions[key] = [float(c[0]) + w, mastery]
	if refound_left > 0.0001:
		return false
	refound_left = 0.0
	var total: float = 0.0
	var weighted: float = 0.0
	for k: Array in refound_contributions.values():
		total += float(k[0])
		weighted += float(k[0]) * float(k[1])
	if total > 0.0:
		foundation_quality = maxf(foundation_quality, weighted / total)
	refound_contributions = {}
	return true

# -------------------------------------------------------------------------------
# Réparation (#45)
# -------------------------------------------------------------------------------
## Réparable : terminé, abîmé, mais pas en ruine.
func can_be_repaired() -> bool:
	return built and not _ruined and health.is_wounded()

## Matériaux à payer par point de vie réparé : la moitié de son prix, hors or.
func repair_cost_per_hp() -> Dictionary:
	var out: Dictionary = {}
	var cost: Dictionary = get_cost()
	for res: String in cost:
		if res != "or":
			out[res] = float(cost[res]) * REPAIR_COST_SHARE / health.max_hp
	return out

## Remonte ses points de vie (les matériaux sont payés par le jeu) ;
## renvoie les PV vraiment rendus.
func repair(hp: float) -> float:
	if not can_be_repaired():
		return 0.0
	var before: float = health.hp
	health.heal(hp)
	_update_damage_state()
	return health.hp - before

# -------------------------------------------------------------------------------
# File de production (#53)
# -------------------------------------------------------------------------------
func can_produce() -> bool:
	return built and not _ruined and not get_products().is_empty()

## Ajoute une unité à la file (le jeu a déjà vérifié et payé le prix).
func enqueue(class_id: String) -> void:
	if not can_produce():
		return
	if _queue.is_empty():
		_time_left = UnitStats.production_time(class_id)
	_queue.append(class_id)

func get_queue() -> Array[String]:
	return _queue

func get_queue_size() -> int:
	return _queue.size()

## Places de population réservées par la file.
func queued_places() -> int:
	var n: int = 0
	for id: String in _queue:
		n += UnitStats.production_places(id)
	return n

func get_time_left() -> float:
	return _time_left if not _queue.is_empty() else 0.0

## Durée de production de l'unité en cours.
func current_duration() -> float:
	return UnitStats.production_time(_queue[0]) if not _queue.is_empty() else 0.0

func _update_production(delta: float) -> void:
	if _queue.is_empty():
		return
	_time_left = maxf(_time_left - delta, 0.0)
	if _time_left <= 0.0:
		if room_check.is_valid() and not room_check.call(_queue[0]):
			return  # pas de place : elle attend, prête (#90)
		var id: String = _queue.pop_front()
		if not _queue.is_empty():
			_time_left = UnitStats.production_time(_queue[0])
		unit_produced.emit(self, id)

## Bloc de couleur d'un bâtiment sans dessin : un pavé posé sur l'emprise,
## dessus clair, faces plus sombres.
class _Block extends Node2D:
	var half: Vector2 = Vector2(64.0, 32.0)
	var height: float = 44.0
	var color: Color = Color(0.6, 0.55, 0.45)
	var tint: Color = Color.WHITE

	func _draw() -> void:
		var c: Color = color * tint
		var h := Vector2(0.0, -height)
		var left := PackedVector2Array([Vector2(-half.x, 0.0), Vector2(0.0, half.y), Vector2(0.0, half.y) + h, Vector2(-half.x, 0.0) + h])
		var right := PackedVector2Array([Vector2(0.0, half.y), Vector2(half.x, 0.0), Vector2(half.x, 0.0) + h, Vector2(0.0, half.y) + h])
		var top := PackedVector2Array([Vector2(-half.x, 0.0) + h, Vector2(0.0, -half.y) + h, Vector2(half.x, 0.0) + h, Vector2(0.0, half.y) + h])
		draw_colored_polygon(left, c.darkened(0.2))
		draw_colored_polygon(right, c.darkened(0.4))
		draw_colored_polygon(top, c.lightened(0.15))
		var outline: Color = c.darkened(0.7)
		for poly: PackedVector2Array in [left, right, top]:
			var closed: PackedVector2Array = poly.duplicate()
			closed.append(poly[0])
			draw_polyline(closed, outline, 1.0)
