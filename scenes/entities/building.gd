extends Node2D

class_name Building

## Base commune des bâtiments (#53) : emprise au sol, points de vie (#38),
## sélection avec anneau et zone de clic (#33), états de dégâts (#45),
## réparation, file de production, et chantier. La Maison commune en hérite ;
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
## Usure (#55) : l'entretien passe sous le seuil de menace (25 %).
signal upkeep_threat(building: Building)
## L'entretien est à 0 % : il s'effondrera dans Upkeep.COLLAPSE_WARNING secondes.
signal collapse_warning(building: Building)
## Il s'effondre (juste avant de tomber en ruine) : le jeu blesse les unités
## proches et rembourse la file de production.
signal collapsed(building: Building)
## La reprise des fondations par les artisans est finie.
signal rework_finished(building: Building)
## Frappé par un personnage d'un autre camp (#56) : le jeu prévient le joueur.
signal attacked(building: Building, attacker: Node)

## Groupe des bâtiments : les personnages les contournent (Unit._steer).
const GROUP: StringName = &"buildings"
## Anneau de sélection au sol, à la taille d'une tuile (dessiné sous le bâtiment).
const TEX_RING: Texture2D = preload("res://assets/shared/ui/selection_ring_building.png")
## Le chantier : fondations, puis échafaudage (dessins d'une tuile tirés par
## tools/pixel-art/make_construction_site.py, à l'échelle de la Maison commune).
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

## Bâtiment du catalogue (resources/batiments.cfg), ou « town_center ».
var type_id: String = ""
## Son camp (#56, Unit.Faction) : les personnages des autres camps
## l'attaquent. Le camp ennemi (#80) a les siens.
var faction: int = 0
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
## Entretien (#55), de 1 (100 %) à 0 : il baisse avec le temps si wears est
## vrai (le jeu le règle ; les tests l'éteignent pour garder des dégâts exacts).
var upkeep: float = 1.0
var wears: bool = false
## Matériaux payés pour l'entretien, pas encore employés.
var upkeep_credit: Dictionary = {}
## Reprise des fondations (#55) : travail demandé, fait, et ce que chaque
## artisan a fourni (id → [travail, maîtrise]).
var rework_needed: float = 0.0
var rework_done: float = 0.0
var rework_contributions: Dictionary = {}
## Ce que l'artisan fait en ce moment : "" la reprise des fondations (#55),
## "renfort" le renfort contre les séismes (#74).
var rework_kind: String = ""
## Fondations renforcées contre les séismes (#74).
var reinforced: bool = false
## Le dernier petit chantier d'artisan terminé ("" ou "renfort").
var finished_kind: String = ""
var _threat_told: bool = false
## Compte à rebours de l'effondrement (négatif : pas commencé).
var _collapse_left: float = -1.0
## Vrai s'il est tombé en ruine par effondrement (et non sous les coups).
var has_collapsed: bool = false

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
# Ce qui change d'un bâtiment à l'autre (la Maison commune redéfinit tout cela)
# -------------------------------------------------------------------------------
func display_name() -> String:
	var name: String = BuildingCatalog.display_name(type_id)
	# un bâtiment d'un autre camp (#80) : « Caserne ennemie »
	var adj: String = Factions.adjective(faction, is_feminine())
	return name + " " + adj if adj != "" else name

## Vrai s'il est au joueur (#80) : seuls ses bâtiments s'entretiennent, se
## réparent, produisent à la demande et donnent l'alerte.
func is_own() -> bool:
	return faction == Unit.Faction.PLAYER

## Nom propre (« Maison commune ») : pas de minuscule après l'article.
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
	return BuildingCatalog.products(type_id)

## Dessins des états de dégâts (intact, endommagé, en feu, ruine), ou rien :
## il est alors dessiné comme un bloc de sa couleur.
func _state_textures() -> Array[Texture2D]:
	return []

## Dessin négligé (#55), montré à la place du dessin intact sous 50 %
## d'entretien ; null : pas de dessin négligé.
func _neglected_texture() -> Texture2D:
	return null

func _sprite_scale() -> float:
	return SITE_SCALE

## Côté, en tuiles, de l'emprise pour laquelle le dessin a été fait. Le
## dessin est agrandi à l'emprise réelle (#125) : il reste provisoire tant
## qu'il n'est pas redessiné à la bonne taille.
func _drawing_tiles() -> int:
	return get_footprint_tiles()

## Agrandissement du dessin pour couvrir l'emprise réelle (1 : dessiné à la
## bonne taille).
func look_scale() -> float:
	return float(get_footprint_tiles()) / float(maxi(1, _drawing_tiles()))

## Échelle du dessin à l'écran.
func display_scale() -> float:
	return _sprite_scale() * look_scale()

## Zone de clic du dessin, en coordonnées locales, à la taille du dessin
## d'origine ; vide : pas de dessin (bloc de couleur).
func _drawing_hit_polygon() -> Array[Vector2]:
	return []

## Hauteur de la barre de vie pour le dessin d'origine ; 0 : pas de dessin.
func _drawing_bar_height() -> float:
	return 0.0

static func scaled_polygon(poly: Array[Vector2], k: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p: Vector2 in poly:
		out.append(p * k)
	return out

func _sprite_offset() -> Vector2:
	return Vector2.ZERO

## Foyers des flammes quand il est en feu, en pixels du dessin.
func _fire_spots() -> Array[Vector2]:
	return []

## Zone de clic du dessin terminé, en coordonnées locales.
func _hit_polygon() -> Array[Vector2]:
	var drawn: Array[Vector2] = _drawing_hit_polygon()
	if not drawn.is_empty():
		return scaled_polygon(drawn, look_scale())
	var half: Vector2 = get_footprint_half()
	var h: float = (RUIN_BLOCK_HEIGHT if _ruined else BLOCK_HEIGHT) * get_footprint_tiles()
	return [Vector2(-half.x, 0.0), Vector2(-half.x, -h), Vector2(0.0, -half.y - h),
		Vector2(half.x, -h), Vector2(half.x, 0.0), Vector2(0.0, half.y)]

## Hauteur de la barre de vie au-dessus du centre de l'emprise.
func _bar_height() -> float:
	if _drawing_bar_height() > 0.0:
		return _drawing_bar_height() * look_scale()
	return (BLOCK_HEIGHT + 20.0) * get_footprint_tiles() + get_footprint_half().y

## Vrai si l'on marche à travers (un champ, #71) : il n'est pas un obstacle.
func is_walkable() -> bool:
	return false

## Places de population qu'il donne (#90) : terminé et debout seulement.
func get_places() -> int:
	return BuildingCatalog.places(type_id) if built and not _ruined else 0

## Dépôt (#135) : accepte-t-il cette ressource (ResourceNode.Type) ? Le
## Maison commune accepte tout, un camp ce que dit sa fiche.
func accepts(_resource_type: int) -> bool:
	return false

## Le dépôt le plus proche de `from` qui accepte cette ressource (terminé et
## debout), ou null.
static func nearest_depot(tree: SceneTree, from: Vector2, resource_type: int) -> Building:
	var best: Building = null
	var best_d: float = INF
	for node: Node in tree.get_nodes_in_group(GROUP):
		var b := node as Building
		if b == null or not b.accepts(resource_type):
			continue
		var d: float = Echelle.ground_distance(from, b.position)
		if d < best_d:
			best_d = d
			best = b
	return best

## Les peureux s'y abritent (#39) : la Maison commune seulement, pour l'instant.
func is_refuge() -> bool:
	return false

# -------------------------------------------------------------------------------
# Noms
# -------------------------------------------------------------------------------
## « la maison », « la Maison commune » ; capital : « La maison ».
func the_name(capital: bool = false) -> String:
	var noun: String = display_name() if is_proper_noun() else display_name().to_lower()
	# « l'hôpital » (#119) : le h muet s'élide comme une voyelle
	var article: String = "l'" if noun.left(1).to_lower() in ["a", "e", "é", "i", "o", "u"] or noun.to_lower().begins_with("hô") \
		else ("la " if is_feminine() else "le ")
	var text: String = article + noun
	return text.left(1).to_upper() + text.substr(1) if capital else text

## « du camp », « de la maison », « de l'écurie » (de + article contracté).
func of_the_name() -> String:
	var the: String = the_name()
	if the.begins_with("le "):
		return "du " + the.substr(3)
	return "de " + the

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
			spots.append((px - half + _sprite_offset()) * display_scale())
	_flames.setup(spots, display_scale())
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
		if damage_state == DamageStates.State.INTACT and is_neglected() and _neglected_texture() != null:
			_sprite.texture = _neglected_texture()
		_sprite.scale = Vector2(display_scale(), display_scale())
		_sprite.offset = _sprite_offset()
	else:
		_sprite.visible = false
		_block.visible = true
		_block.color = BuildingCatalog.color(type_id)
		_block.height = (RUIN_BLOCK_HEIGHT if _ruined else BLOCK_HEIGHT) * tiles
		_block.tint = RUIN_TINT if _ruined else Color.WHITE
		_block.queue_redraw()
	_flames.visible = built and damage_state == DamageStates.State.BURNING

func _process(delta: float) -> void:
	# barre de vie : quand il est sélectionné ou abîmé ; barre d'avancement
	# pendant le chantier
	_hp_bar.visible = not _ruined and (is_selected or health.is_wounded())
	if _hp_bar.visible:
		_hp_bar.set_ratio(health.ratio())
	_progress_bar.visible = (not built or is_reworking()) and not _ruined
	if _progress_bar.visible:
		_progress_bar.set_ratio(progress() if not built else rework_done / rework_needed)
	_update_production(delta)
	# la nuit (#57), l'anneau de sélection garde sa couleur du jour
	if _ring.visible:
		_ring.self_modulate = Conditions.compensation()
	if wears and built and not _ruined:
		wear(delta)

func set_selected(value: bool) -> void:
	is_selected = value
	_ring.visible = value
	_ring.self_modulate = Conditions.compensation()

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

## Un chantier qui attend encore du travail (pas détruit), ou des
## fondations en cours de reprise (#55).
func needs_work() -> bool:
	return (not built or is_reworking()) and not _ruined and is_inside_tree()

## Du travail fourni par un bâtisseur, avec sa maîtrise (0 à 1). Les points
## de vie montent d'autant. Renvoie vrai si le chantier vient d'être terminé.
func add_work(builder: Node, amount: float, mastery: float) -> bool:
	if not needs_work() or amount <= 0.0:
		return false
	if built:
		return _add_rework(builder, amount, mastery)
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
## Un coup : multiplié par le coefficient de destruction (#55).
func take_damage(amount: float, source: Node = null) -> float:
	var lost: float = health.take_damage(amount * destruction_coefficient(), source)
	if lost > 0.0 and source is Unit and int((source as Unit).faction) != faction:
		attacked.emit(self, source)
	return lost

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
# Réparation (#45)
# -------------------------------------------------------------------------------
## Réparable : terminé, abîmé ou à entretenir (#55), mais pas en ruine.
## Le même ordre répare d'abord les PV, puis remonte l'entretien.
func can_be_repaired() -> bool:
	return built and not _ruined and (health.is_wounded() or needs_upkeep())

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
# Usure et entretien (#55)
# -------------------------------------------------------------------------------
## Entretien à remonter.
func needs_upkeep() -> bool:
	return upkeep < 0.9999

func is_neglected() -> bool:
	return upkeep < Upkeep.NEGLECTED_BELOW

func is_threatened() -> bool:
	return upkeep < Upkeep.THREAT_BELOW

## Dégâts subis multipliés par ce coefficient (×1 à ×3).
func destruction_coefficient() -> float:
	return Upkeep.destruction(upkeep)

## Usure par seconde de jeu, selon ses matériaux et ses fondations.
func wear_per_second() -> float:
	return Upkeep.per_second(get_cost(), foundation_quality)

## Matériaux à payer par point d'entretien (1.0 = 100 %).
func upkeep_cost_per_unit() -> Dictionary:
	return Upkeep.cost_per_unit(get_cost())

## Le temps passe : l'entretien baisse ; sous 25 %, il perd des PV ; à 0 %,
## l'alerte, puis l'effondrement.
func wear(delta: float) -> void:
	var was_neglected: bool = is_neglected()
	upkeep = maxf(0.0, upkeep - wear_per_second() * delta)
	if is_neglected() != was_neglected:
		_refresh_look()
	if is_threatened():
		if not _threat_told:
			_threat_told = true
			upkeep_threat.emit(self)
		health.take_damage(health.max_hp * Upkeep.DECAY_PER_MINUTE / 60.0 * delta)
		if _ruined:
			return
	if upkeep <= 0.0:
		if _collapse_left < 0.0:
			_collapse_left = Upkeep.COLLAPSE_WARNING
			collapse_warning.emit(self)
		else:
			_collapse_left -= delta
			if _collapse_left <= 0.0:
				collapse()

## Secondes avant l'effondrement (négatif : aucun en cours).
func collapse_time_left() -> float:
	return _collapse_left

## Il s'effondre : le jeu blesse les unités proches et rembourse la file,
## puis il tombe en ruine.
func collapse() -> void:
	if _ruined:
		return
	_collapse_left = -1.0
	has_collapsed = true
	collapsed.emit(self)
	health.take_damage(health.hp + 1.0)

## Remonte l'entretien (les matériaux sont payés par le jeu) ; renvoie ce
## qui a vraiment été remonté.
func maintain(amount: float) -> float:
	if not built or _ruined:
		return 0.0
	var before: float = upkeep
	var was_neglected: bool = is_neglected()
	upkeep = minf(1.0, upkeep + amount)
	if not is_threatened():
		_threat_told = false
	if upkeep > 0.0:
		_collapse_left = -1.0
	if is_neglected() != was_neglected:
		_refresh_look()
	return upkeep - before

## Reprise des fondations (#55) : commandée et payée par le jeu, faite par
## des artisans comme un petit chantier.
func start_rework() -> void:
	rework_kind = ""
	rework_needed = maxf(1.0, work_needed * Upkeep.REWORK_WORK_SHARE)
	rework_done = 0.0
	rework_contributions = {}

## Le renfort contre les séismes (#74) : un petit chantier d'artisan, comme
## la reprise des fondations.
func start_reinforce() -> void:
	rework_kind = "renfort"
	rework_needed = maxf(1.0, work_needed * Apocalypses.num("renfort", "travail", 0.25))
	rework_done = 0.0
	rework_contributions = {}

func is_reinforcing() -> bool:
	return is_reworking() and rework_kind == "renfort"

## Le prix du renfort : une part du prix du bâtiment, moitié bois, moitié
## pierre, un minimum de chacun.
static func reinforce_cost(cost: Dictionary) -> Dictionary:
	var total: float = 0.0
	for res: String in cost:
		total += float(cost[res])
	var low: int = int(Apocalypses.num("renfort", "min", 10.0))
	var half: int = maxi(low, ceili(total * Apocalypses.num("renfort", "part", 0.2) / 2.0 - 0.0001))
	return {"bois": half, "pierre": half}

## Ce que le séisme lui fait, en plus de la distance (#74) : son matériau,
## ses fondations renforcées, son entretien (coefficient de destruction).
func quake_factor() -> float:
	var k: float = Apocalypses.num("seisme", "pierre" if build_material == "pierre" else "bois", 1.0)
	if reinforced:
		k *= Apocalypses.num("seisme", "renfort", 0.5)
	return k * destruction_coefficient()

func is_reworking() -> bool:
	return rework_needed > 0.0

func _add_rework(builder: Node, amount: float, mastery: float) -> bool:
	var w: float = minf(amount, rework_needed - rework_done)
	rework_done += w
	var key: int = builder.get_instance_id() if builder != null else 0
	var c: Array = rework_contributions.get(key, [0.0, mastery])
	rework_contributions[key] = [float(c[0]) + w, mastery]
	if rework_done < rework_needed - 0.0001:
		return false
	var total: float = 0.0
	var weighted: float = 0.0
	for k: Array in rework_contributions.values():
		total += float(k[0])
		weighted += float(k[0]) * float(k[1])
	if rework_kind == "renfort":
		reinforced = true
	elif total > 0.0:
		foundation_quality = maxf(foundation_quality, weighted / total)
	finished_kind = rework_kind
	rework_kind = ""
	rework_needed = 0.0
	rework_done = 0.0
	rework_contributions = {}
	rework_finished.emit(self)
	return true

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
