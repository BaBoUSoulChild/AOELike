extends Node2D

const MAP_W: int = 20
const MAP_H: int = 20

const TILE_W: int = 128
const TILE_H: int = 64

# Herbe : un seul pré continu découpé en losanges (tools/terrain/generate_grass.py).
# L'atlas contient GRASS_PERIOD x GRASS_PERIOD tuiles qui se raccordent entre elles.
const GRASS_ATLAS: Texture2D = preload("res://assets/shared/terrain/grass_atlas.png")
const GRASS_PERIOD: int = 8

const ICON_WOOD: Texture2D = preload("res://assets/shared/ui/icon_wood.png")
const ICON_GOLD: Texture2D = preload("res://assets/shared/ui/icon_gold.png")
const ICON_STONE: Texture2D = preload("res://assets/shared/ui/icon_stone.png")
const ICON_FOOD: Texture2D = preload("res://assets/shared/ui/icon_food.png")
const ICON_POP: Texture2D = preload("res://assets/shared/ui/icon_population.png")
const PORTRAIT_VILLAGER: Texture2D = preload("res://assets/shared/ui/portrait_villager.png")
const HUD_ICON_SIZE: float = 32.0

const WOOD_COUNT: int = 15
const GOLD_COUNT: int = 8
## Carrières de pierre (#70), placées comme les rochers d'or.
const STONE_COUNT: int = 8
const TC_TILE: Vector2i = Vector2i(5, 10)
## Zone libre autour du Town Center : aucune ressource à cette distance ou
## moins (en tuiles, diagonales comprises).
const TC_FREE_RADIUS: int = 2
## Marge autour de l'interface sans ressource dans la vue de départ (pixels).
const START_UI_MARGIN: float = 8.0
## Hors de la carte : couleur unie sombre.
const COLOR_OUTSIDE_MAP: Color = Color(0.07, 0.07, 0.08)
## Villageois de départ : autour du Town Center, côté écran (devant lui).
const START_OFFSETS: Array[Vector2i] = [Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 1)]

const VILLAGER_SCENE: PackedScene = preload("res://scenes/entities/villager.tscn")
## Plafond de la population (#90) : le Town Center donne 10 places, chaque
## maison 5 de plus, jamais plus de 50 en tout.
const POP_LIMIT: int = 50
const STARTING_WOOD: int = 100
const STARTING_VILLAGERS: int = 3
const MSG_DEPLETED: String = "Ressource épuisée"
const MSG_ATTACKED: String = "Un villageois est attaqué"
const MSG_NO_REPAIR_WOOD: String = "Plus de bois : la réparation s'arrête"
const MSG_RUIN_NO_REPAIR: String = "Une ruine ne se répare pas"
## Construction (#53) : le fantôme est rouge, la pose est refusée.
const MSG_NO_ROOM: String = "Emplacement occupé"
## Débogage (#45) : F4 inflige ces dégâts au Town Center, tant que la faction
## ennemie (#56) n'existe pas.
const DEBUG_TC_DAMAGE: float = 100.0
## Alerte d'attaque : au plus une toutes les 10 secondes de jeu.
const ATTACK_ALERT_COOLDOWN: float = 10.0
## Meutes de sangliers (#42) : chacune vit autour d'un arbre, loin du
## village. Ces arbres comptent parmi les WOOD_COUNT.
const PACK_COUNT: int = 3
## Buissons de baies (#103) : un bosquet, comme dans Age of Empires II,
## à quelques tuiles du Town Center et loin des meutes (provisoire).
const BERRY_COUNT: int = 6
const BERRY_MIN_TC_DISTANCE: int = 3
const BERRY_MAX_TC_DISTANCE: int = 5
## Distance minimale (tuiles) entre un buisson et l'arbre d'une meute.
const BERRY_DEN_DISTANCE: float = BoarPack.LEASH_TILES + 1.0
## Marge (pixels) entre un buisson et le bord de l'écran de départ.
const BERRY_VIEW_MARGIN: float = 60.0
## Places du bosquet autour de sa première tuile, dans l'ordre.
const BERRY_OFFSETS: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 0), Vector2i(0, -1),
	Vector2i(2, 0), Vector2i(0, 2), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(2, 1), Vector2i(1, 2),
]
## Un arbre de meute est à plus de 6 tuiles du Town Center (en carré)…
const DEN_MIN_TC_DISTANCE: int = 7
## … et à 5 tuiles au moins d'un autre.
const DEN_SPACING: float = 5.0
## Toutes les 0,5 s, on regarde si une meute apparaît à l'écran.
const PACK_SIGHT_INTERVAL: float = 0.5

const GROUP_OFFSETS: Array[Vector2] = [
	Vector2.ZERO, Vector2(44, 0), Vector2(-44, 0),
	Vector2(0, 22), Vector2(0, -22), Vector2(44, 22),
	Vector2(-44, -22), Vector2(44, -22), Vector2(-44, 22), Vector2(88, 0),
]

@onready var _camera: Camera2D          = $IsoCamera
@onready var _map_container: Node2D     = $MapContainer
@onready var _units_container: Node2D   = $UnitsContainer
@onready var _resource_label: Label     = $UILayer/ResourceLabel
@onready var _back_button: Button       = $UILayer/BackButton
@onready var _fullscreen_button: Button = $UILayer/FullscreenButton
@onready var _produce_button: Button    = $UILayer/ProduceButton
## Production de l'artisan (#54), sous celle du villageois.
var _produce_artisan_button: Button = null

var _villagers: Array[Villager] = []
var _selected_units: Array[Villager] = []
var _town_center: TownCenter = null
## Tous les bâtiments, Town Center compris, chantiers aussi (#53).
var _buildings: Array[Building] = []
var _selected_building: Building = null
## Construction (#53) : le menu, la fiche du bâtiment sélectionné, et la
## pose d'un chantier (bâtiment choisi, bâtisseurs, fantôme).
var _build_menu: BuildMenu = null
var _building_panel: BuildingPanel = null
var _placing: String = ""
## Le matériau choisi dans le menu (#70).
var _placing_material: String = "bois"
var _placing_builders: Array[Villager] = []
var _ghost: PlacementGhost = null
var _ghost_tile: Vector2i = Vector2i.ZERO
var _ghost_has_spot: bool = false
## Au doigt : un tap place le fantôme, puis on valide ou on annule.
var _place_confirm: Button = null
var _place_cancel: Button = null
## Coin de la colonne de gauche (fiches, menu, production), sous le bandeau.
var _left_column: Vector2 = Vector2.ZERO

var _wood: int = STARTING_WOOD
var _gold: int = 0
var _stone: int = 0
## Nourriture (#52) : récoltée sur les carcasses. Pas encore dépensée (elle
## paiera le soldat et le chevalier, #46, #47).
var _food: int = 0
var _resource_nodes: Array[ResourceNode] = []
var _occupied_tiles: Dictionary = {}

var _touch_moved: bool = false
var _touch_start_pos: Vector2 = Vector2.ZERO
const TOUCH_DRAG_THRESHOLD: float = 20.0

const DRAG_SELECT_THRESHOLD: float = 12.0
## Clics répétés à moins de ce rayon (pixels du monde) : on passe au
## villageois suivant de la pile.
const CYCLE_RADIUS: float = 8.0
## Appui long au doigt (millisecondes) : sélectionne toute la pile.
const LONG_PRESS_MS: int = 500
var _last_select_pos: Vector2 = Vector2.INF
var _skip_next_release: bool = false
var _touch_start_ms: int = 0
var _drag_select_active: bool = false
var _drag_select_start: Vector2 = Vector2.ZERO
var _select_rect: Panel = null
var _wood_value: Label = null
var _gold_value: Label = null
var _stone_value: Label = null
var _food_value: Label = null
var _pop_value: Label = null
## Instructions (en bas) et notifications (toasts, en haut à droite) : #61.
var _help: HelpBar = null
var _toasts: ToastStack = null
## Vrai si le joueur utilise le doigt : les instructions parlent de taps.
var _touch_mode: bool = false
var _production_bar: ProgressBar = null
## Fiche du personnage sélectionné (#62).
var _selection_panel: SelectionPanel = null
## Essai du combat (#39) : fait apparaître un sanglier (rectangle brun).
## Temps de jeu écoulé (secondes) et dernière alerte d'attaque.
var _clock: float = 0.0
var _last_attack_alert: float = -INF
var _queue_badge: Label = null
## Récits (#82) : le narrateur, son encadré et la chronique.
var _narrator: Narrator = null
var _narrator_box: NarratorBox = null
var _chronicle: ChroniclePanel = null
var _chronicle_button: Button = null
var _bubbles: Bubbles = null
var _encyclopedia: EncyclopediaPanel = null
var _encyclopedia_button: Button = null
## Faune sauvage (#42) : les tests la coupent avant d'ajouter la partie à
## l'arbre des scènes, pour que rien ne vienne gêner ce qu'ils vérifient.
var wildlife: bool = true
## Faux : une partie sans buissons de baies (#103) ; les tests s'en servent.
var berries: bool = true
var _packs: Array[BoarPack] = []
var _packs_seen: Dictionary = {}
var _pack_sight_timer: float = 0.0
## Deuil (#83) : un camarade à cette distance ou moins pleure le mort.
const MOURN_DISTANCE: float = 400.0
## Victoire (#83) : les villageois à cette distance se réjouissent.
const JOY_DISTANCE: float = 400.0

func _ready() -> void:
	RenderingServer.set_default_clear_color(COLOR_OUTSIDE_MAP)
	_generate_tilemap()
	_spawn_town_center()
	# l'interface avant les ressources : sa place est réservée
	_setup_produce_button()
	_build_resource_bar()
	_build_help_and_toasts()
	_build_narration()
	_spawn_resources()
	_spawn_starting_villagers()
	_setup_camera_limits()
	_update_help()
	_update_resource_label()
	_back_button.pressed.connect(_on_back_pressed)
	_fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	_produce_button.pressed.connect(_on_produce_pressed)
	_produce_artisan_button.pressed.connect(func() -> void: produce("artisan", _town_center))
	_build_select_rect()
	narrate("debut")
	if OS.has_feature("web"):
		JavaScriptBridge.eval("""
			(function(){
				var c = document.getElementById('canvas') || document.querySelector('canvas');
				if (!c) return;
				c.setAttribute('tabindex', '0');
				c.focus();
				document.addEventListener('click', function(){ c.focus(); });
				document.addEventListener('keydown', function(e){ e.stopPropagation(); });
			})();
		""")

func _on_back_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main/main.tscn")

func _on_fullscreen_pressed() -> void:
	var mode := DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		_fullscreen_button.text = "⛶ Plein écran"
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		_fullscreen_button.text = "✕ Fenêtré"

# -------------------------------------------------------------------------------
# Town Center
# -------------------------------------------------------------------------------
func _spawn_town_center() -> void:
	_town_center = TownCenter.new()
	_town_center.position = _tile_to_screen(TC_TILE.x, TC_TILE.y)
	_units_container.add_child(_town_center)
	_register_building(_town_center, [TC_TILE])

## Un bâtiment entre dans le village : ses tuiles sont prises, le jeu suit
## sa production, ses dégâts et sa destruction.
func _register_building(b: Building, tiles: Array[Vector2i]) -> void:
	b.tiles = tiles
	for t: Vector2i in tiles:
		_occupied_tiles[t] = true
	_buildings.append(b)
	b.unit_produced.connect(_on_unit_produced)
	b.room_check = _has_room
	b.destroyed.connect(_on_building_destroyed.bind(b))
	b.damage_state_changed.connect(_on_building_damage_state.bind(b))
	b.neglected.connect(_on_building_neglected)
	b.crumbling.connect(_on_building_crumbling)
	b.collapse_warning.connect(_on_collapse_warning)
	b.collapsed.connect(_on_building_collapsed)

## Il quitte le village (chantier annulé ou détruit) : ses tuiles se libèrent.
func _unregister_building(b: Building) -> void:
	for t: Vector2i in b.tiles:
		_occupied_tiles.erase(t)
	_buildings.erase(b)
	if _selected_building == b:
		_select_building(null)

func _set_tc_selected(value: bool) -> void:
	_select_building(_town_center if value else null)

## Sélectionne un bâtiment (ou aucun) : sa fiche s'affiche, et pour le Town
## Center, le bouton de production.
func _select_building(b: Building) -> void:
	if _selected_building != null and is_instance_valid(_selected_building):
		_selected_building.set_selected(false)
	_selected_building = b
	if b != null:
		b.set_selected(true)
	_produce_button.visible = b != null and b == _town_center and not b.is_ruined()
	_produce_artisan_button.visible = _produce_button.visible

func _on_produce_pressed() -> void:
	produce("villageois", _town_center)

## Production (#53) : une unité de cette classe entre dans la file du
## bâtiment, si la population et les réserves le permettent.
func produce(class_id: String, b: Building) -> bool:
	if b.is_ruined():
		notify(ToastStack.Category.REFUSAL, "%s est en ruine" % b.the_name(true))
		return false
	if _population_total() + UnitStats.production_places(class_id) > pop_capacity():
		if pop_capacity() >= POP_LIMIT:
			notify(ToastStack.Category.REFUSAL, "Population maximum atteinte (%d)" % POP_LIMIT)
		else:
			notify(ToastStack.Category.REFUSAL, "Population maximum : construisez une maison")
		narrate("population_max", {"max": pop_capacity(), "plafond": POP_LIMIT})
		return false
	var cost: Dictionary = UnitStats.production_cost(class_id)
	if not can_afford(cost):
		notify(ToastStack.Category.REFUSAL, _missing_text(cost))
		return false
	pay(cost)
	b.enqueue(class_id)
	return true

## Une unité sort d'un bâtiment.
func _on_unit_produced(b: Building, class_id: String) -> void:
	if class_id == "villageois":
		_on_villager_produced(b)
	elif class_id == "artisan":
		_on_artisan_produced(b)

func _on_villager_produced(from: Building = null) -> void:
	var near: Vector2i = TC_TILE if from == null or from.tiles.is_empty() else from.tiles[0]
	var tile: Vector2i = _find_free_tile_near(near)
	var v: Villager = _spawn_villager_at(tile.x, tile.y)
	_update_resource_label()
	notify(ToastStack.Category.PRODUCTION, "Nouveau villageois", v.position, PORTRAIT_VILLAGER)
	narrate("villageois_produit", {}, v)
	speak(v, "arrivee")

## Un artisan sort du Town Center (#54) : « Nouvel artisan » ou « Nouvelle
## artisane » ; la première fois, le narrateur présente son métier.
func _on_artisan_produced(from: Building = null) -> void:
	var near: Vector2i = TC_TILE if from == null or from.tiles.is_empty() else from.tiles[0]
	var tile: Vector2i = _find_free_tile_near(near)
	var a: Villager = _spawn_villager_at(tile.x, tile.y, "artisan")
	_update_resource_label()
	notify(ToastStack.Category.PRODUCTION, "Nouvelle artisane" if a.is_female() else "Nouvel artisan",
		a.position, Artisan.PORTRAIT)
	narrate("artisan_produit", {"vitesse": SelectionPanel._decimal(a.class_repair_rate(), 2),
		"maitrise": roundi(BuildingCatalog.class_mastery("artisan") * 100.0)}, a)
	speak(a, "arrivee_artisan")

## Son état de dégâts change (#45) : le narrateur l'explique ; en feu, un
## toast d'alerte. Le Town Center a ses propres récits.
func _on_building_damage_state(state: DamageStates.State, b: Building) -> void:
	var prefix: String = "town_center" if b == _town_center else "batiment"
	var vars: Dictionary = {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e()}
	match state:
		DamageStates.State.DAMAGED:
			if b.health.ratio() < 1.0 and not _is_repairing(b):
				narrate(prefix + "_endommage", vars)
		DamageStates.State.BURNING:
			notify(ToastStack.Category.ALERT, "%s est en feu" % b.the_name(true), b.position)
			narrate(prefix + "_en_feu", vars)

func _is_repairing(b: Building) -> bool:
	for v: Villager in _villagers:
		if is_instance_valid(v) and v.get_repair_target() == b:
			return true
	return false

## Débogage : des dégâts au bâtiment sélectionné, sinon au Town Center (F4).
func debug_damage_town_center() -> void:
	var b: Building = _selected_building if _selected_building != null else _town_center
	b.take_damage(DEBUG_TC_DAMAGE)

# -------------------------------------------------------------------------------
# Réparation (#45)
# -------------------------------------------------------------------------------
## Un coup de marteau : le bois est payé au fur et à mesure (une unité à la
## fois, d'avance), puis les PV remontent. Sans bois, il s'arrête.
func _on_repair_tick(h: Human, building: Node2D, hp: float) -> void:
	var b := building as Building
	if b == null or not b.can_be_repaired():
		h.stop_repair()
		return
	hp = minf(hp, b.health.max_hp - b.health.hp)
	var per_hp: Dictionary = b.repair_cost_per_hp()
	for res: String in per_hp:
		var cost: float = hp * float(per_hp[res])
		while float(b.repair_credit.get(res, 0.0)) < cost:
			if stock(res) < 1:
				_stop_repairs(b)
				var msg: String = MSG_NO_REPAIR_WOOD if res == "bois" \
					else "Plus de %s : la réparation s'arrête" % res
				notify(ToastStack.Category.REFUSAL, msg, b.position, _resource_icon(res))
				narrate("reparation_sans_bois")
				return
			_add_stock(res, -1)
			b.repair_credit[res] = float(b.repair_credit.get(res, 0.0)) + 1.0
			_update_resource_label()
	for res: String in per_hp:
		b.repair_credit[res] = float(b.repair_credit[res]) - hp * float(per_hp[res])
	b.repair(hp)
	# la première fois, le narrateur explique la règle ; ensuite il se tait
	var full: Dictionary = {}
	for res: String in per_hp:
		full[res] = roundi(float(per_hp[res]) * b.health.max_hp)
	narrate("reparation", {"vitesse": SelectionPanel._decimal(h.class_repair_rate(), 2),
		"pv_mot": "point de vie" if h.class_repair_rate() < 2.0 else "points de vie",
		"cout": Costs.text(full), "batiment": b.the_name()}, h)
	if not b.can_be_repaired():
		_stop_repairs(b)
		notify(ToastStack.Category.PRODUCTION, "%s est réparé%s" % [b.the_name(true), b.e()], b.position)
		speak(h, "reparation_finie")

func _stop_repairs(building: Node2D) -> void:
	for v: Villager in _villagers:
		if is_instance_valid(v) and v.get_repair_target() == building:
			v.stop_repair()

# -------------------------------------------------------------------------------
# Usure et entretien (#55)
# -------------------------------------------------------------------------------
## Variables des récits pour un bâtiment usé.
func _upkeep_vars(b: Building) -> Dictionary:
	return {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e(),
		"entretien": floori(b.upkeep * 100.0), "qualite": roundi(b.foundation_quality * 100.0),
		"coef": SelectionPanel._decimal(b.destruction_factor(), 1),
		"usure": SelectionPanel._decimal(b.wear_per_second() * 60.0 * 100.0, 1),
		"cout": Costs.text(_rounded(b.upkeep_cost_full()))}

## Des montants arrondis à l'unité (au moins 1), pour les textes.
static func _rounded(cost: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for res: String in cost:
		out[res] = maxi(1, roundi(float(cost[res])))
	return out

## Sous 50 % : il a l'air négligé ; le narrateur explique l'usure.
func _on_building_neglected(b: Building) -> void:
	narrate("batiment_neglige", _upkeep_vars(b))

## Sous 25 % : toast d'alerte et narrateur.
func _on_building_crumbling(b: Building) -> void:
	notify(ToastStack.Category.ALERT, "%s menace de s'effondrer" % b.the_name(true), b.position)
	narrate("menace_effondrement", _upkeep_vars(b))

## À 0 % : quelques secondes pour s'écarter.
func _on_collapse_warning(b: Building) -> void:
	notify(ToastStack.Category.ALERT, "%s va s'effondrer : écartez-vous !" % b.the_name(true), b.position)

## L'effondrement : les unités proches sont blessées, la file est remboursée.
func _on_building_collapsed(b: Building, queue: Array[String]) -> void:
	var dmg: float = b.collapse_damage()
	var hurt: int = 0
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		var u := node as Unit
		if u != null and not u.is_dead() and b.in_collapse_reach(u.position):
			u.take_damage(dmg)
			hurt += 1
	var back: Dictionary = {}
	for id: String in queue:
		for res: String in UnitStats.production_cost(id):
			back[res] = int(back.get(res, 0)) + int(UnitStats.production_cost(id)[res])
	refund(back)
	var vars: Dictionary = _upkeep_vars(b)
	vars["degats"] = roundi(dmg)
	vars["blesses"] = hurt
	narrate("effondrement", vars)

## Un coup de marteau d'entretien : les matériaux sont payés au fur et à
## mesure (une unité à la fois, d'avance), puis l'entretien remonte. Sans
## matériaux, il s'arrête.
func _on_upkeep_tick(h: Human, building: Node2D, amount: float) -> void:
	var b := building as Building
	if b == null or not b.needs_upkeep():
		h.stop_maintain()
		return
	amount = minf(amount, 1.0 - b.upkeep)
	var full: Dictionary = b.upkeep_cost_full()
	for res: String in full:
		var cost: float = amount * float(full[res])
		while float(b.upkeep_credit.get(res, 0.0)) < cost:
			if stock(res) < 1:
				_stop_upkeeps(b)
				notify(ToastStack.Category.REFUSAL, "Plus %s : l'entretien s'arrête" % Costs.of_word(res),
					b.position, _resource_icon(res))
				narrate("entretien_sans_materiaux", {"ressource": res})
				return
			_add_stock(res, -1)
			b.upkeep_credit[res] = float(b.upkeep_credit.get(res, 0.0)) + 1.0
			_update_resource_label()
	for res: String in full:
		b.upkeep_credit[res] = float(b.upkeep_credit[res]) - amount * float(full[res])
	b.maintain(amount)
	# la première fois, le narrateur explique la règle
	var vars: Dictionary = _upkeep_vars(b)
	vars["vitesse"] = SelectionPanel._decimal(h.class_maintain_rate() * 100.0, 1)
	narrate("entretien", vars, h)
	if not b.needs_upkeep():
		_stop_upkeeps(b)
		notify(ToastStack.Category.PRODUCTION, "%s est entretenu%s" % [b.the_name(true), b.e()], b.position)
		speak(h, "entretien_fini")

func _stop_upkeeps(building: Node2D) -> void:
	for v: Villager in _villagers:
		if is_instance_valid(v) and v.get_maintain_target() == building:
			v.stop_maintain()

## Bouton « Reprendre les fondations » (#55) : un quart du prix, payé
## d'avance ; puis un artisan doit faire le travail. Le plus proche des
## artisans libres y va de lui-même.
func start_refound(b: Building) -> bool:
	if b == null or not b.can_refound():
		return false
	var cost: Dictionary = b.refound_cost()
	if not can_afford(cost):
		notify(ToastStack.Category.REFUSAL, _missing_text(cost))
		return false
	pay(cost)
	b.start_refound()
	var best: Villager = null
	for v: Villager in _villagers:
		if v is Artisan and not v.is_dead() and v._state == Unit.State.FREE \
				and (best == null or v.position.distance_squared_to(b.position) < best.position.distance_squared_to(b.position)):
			best = v
	var vars: Dictionary = {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e(),
		"cout": Costs.text(cost), "qualite": roundi(b.foundation_quality * 100.0),
		"maitrise": roundi(BuildingCatalog.class_mastery("artisan") * 100.0)}
	if best != null and best.go_build(b):
		vars["nom"] = best.first_name
		notify(ToastStack.Category.PRODUCTION, "Reprise des fondations : %s s'en charge" % best.first_name, b.position)
		speak(best, "ordre_construction")
	else:
		notify(ToastStack.Category.REFUSAL, "Reprise payée : envoyez un artisan (clic droit sur %s)" % b.the_name(), b.position)
	narrate("reprise_fondations", vars)
	return true

## La reprise est finie : les fondations sont meilleures.
func _on_refound_done(b: Building, last: Human, before: float) -> void:
	_stop_builds(b)
	notify(ToastStack.Category.PRODUCTION, "Fondations reprises : %d %% → %d %%"
		% [roundi(before * 100.0), roundi(b.foundation_quality * 100.0)], b.position)
	speak(last, "construction_finie")

# -------------------------------------------------------------------------------
# Construction (#53)
# -------------------------------------------------------------------------------
## Les tuiles couvertes par un bâtiment de n tuiles de côté posé sur `tile`
## (son coin du haut).
static func footprint_tiles(tile: Vector2i, n: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dx in range(n):
		for dy in range(n):
			out.append(tile + Vector2i(dx, dy))
	return out

## Centre de l'emprise de n tuiles posée sur `tile`.
static func footprint_center(tile: Vector2i, n: int) -> Vector2:
	var c: float = (n - 1) / 2.0
	return IsoUtils.tile_to_screen(tile.x + c, tile.y + c)

## Peut-on poser ce bâtiment ici ? Toute son emprise sur la carte, sur des
## tuiles libres (pas de ressource ni d'autre bâtiment).
func can_place(type_id: String, tile: Vector2i) -> bool:
	for t: Vector2i in footprint_tiles(tile, BuildingCatalog.footprint_tiles(type_id)):
		if not IsoUtils.in_bounds(t, Vector2i(MAP_W, MAP_H)) or _occupied_tiles.has(t):
			return false
	return true

## Bouton du menu : le fantôme du bâtiment suit la souris (ou attend un tap).
func start_placement(type_id: String, material: String = "bois") -> void:
	var cost: Dictionary = BuildingCatalog.cost(type_id, material)
	if not can_afford(cost):
		notify(ToastStack.Category.REFUSAL, _missing_text(cost))
		return
	_placing = type_id
	_placing_material = material
	_placing_builders = _selected_units.duplicate()
	_ghost.setup(type_id)
	_ghost_has_spot = false
	_ghost.visible = false
	if _touch_mode:
		move_ghost(_camera.get_screen_center_position())
	else:
		move_ghost(_screen_to_world(get_viewport().get_mouse_position()))
	_update_place_buttons()

## Le fantôme se cale sur la tuile visée : vert si l'emplacement est libre.
func move_ghost(world_pos: Vector2) -> void:
	if _placing == "":
		return
	var n: int = BuildingCatalog.footprint_tiles(_placing)
	var c: float = (n - 1) / 2.0
	var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(world_pos) - Vector2(c, c))
	_ghost_tile = tile
	_ghost_has_spot = true
	_ghost.position = footprint_center(tile, n)
	_ghost.set_valid(can_place(_placing, tile))
	_ghost.visible = true

## Clic (ou bouton de validation) : le chantier est posé là où est le fantôme.
func confirm_placement() -> void:
	if _placing == "" or not _ghost_has_spot:
		return
	if not can_place(_placing, _ghost_tile):
		notify(ToastStack.Category.REFUSAL, MSG_NO_ROOM)
		return
	var cost: Dictionary = BuildingCatalog.cost(_placing, _placing_material)
	if not can_afford(cost):
		notify(ToastStack.Category.REFUSAL, _missing_text(cost))
		cancel_placement()
		return
	var id: String = _placing
	var mat: String = _placing_material
	var tile: Vector2i = _ghost_tile
	var builders: Array[Villager] = _placing_builders
	cancel_placement()
	place_building(id, tile, builders, mat)

## Clic droit, Échap ou bouton d'annulation : plus de fantôme.
func cancel_placement() -> void:
	_placing = ""
	_placing_builders = []
	_ghost.visible = false
	_ghost_has_spot = false
	_update_place_buttons()

func is_placing() -> bool:
	return _placing != ""

## Pose un chantier : son prix est retiré, les bâtisseurs s'y mettent.
func place_building(type_id: String, tile: Vector2i, builders: Array[Villager] = [],
		material: String = "bois") -> Building:
	var cost: Dictionary = BuildingCatalog.cost(type_id, material)
	pay(cost)
	var n: int = BuildingCatalog.footprint_tiles(type_id)
	var b: Building = BuildingCatalog.instantiate(type_id, material)
	b.setup(type_id, true, material)
	b.position = footprint_center(tile, n)
	_units_container.add_child(b)
	_register_building(b, footprint_tiles(tile, n))
	_clear_footprint(b, builders)
	var workers: Array[Villager] = []
	for v: Villager in builders:
		if is_instance_valid(v) and v.go_build(b):
			workers.append(v)
	if not workers.is_empty():
		_order_reply("ordre_construction", workers)
	narrate("chantier_pose", {"batiment": b.the_name(), "be": b.e(), "cout": Costs.text(cost),
		"travail": roundi(b.work_needed)})
	return b

## Les humains arrêtés sur l'emplacement s'en écartent (les bâtisseurs en
## sortent d'eux-mêmes avant de se mettre au travail).
func _clear_footprint(b: Building, builders: Array[Villager]) -> void:
	for v: Villager in _villagers:
		if not builders.has(v) and not v.is_dead() and v.is_inside(b) and v.is_settled():
			v.move_to(v.exit_point(b))

## Un coup de marteau sur un chantier : son travail s'ajoute, avec la
## maîtrise du bâtisseur (pour la qualité des fondations).
func _on_build_tick(h: Human, site: Node2D, work: float) -> void:
	var b := site as Building
	if b == null or not b.accepts_work(h):
		h.stop_build()
		return
	# une reprise de fondations (#55), par un artisan
	if b.built:
		var before: float = b.foundation_quality
		if b.add_refound_work(h, work, BuildingCatalog.mastery(h.stats)):
			_on_refound_done(b, h, before)
		return
	if b.add_work(h, work, BuildingCatalog.mastery(h.stats)):
		_on_building_completed(b, h)

## Chantier terminé : les bâtisseurs s'arrêtent, le village est prévenu.
func _on_building_completed(b: Building, last: Human) -> void:
	_stop_builds(b)
	var places: int = b.get_places()
	var vars: Dictionary = {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e(),
		"qualite": roundi(b.foundation_quality * 100.0), "places": places, "max": pop_capacity(),
		"plafond": POP_LIMIT}
	if places > 0:
		notify(ToastStack.Category.PRODUCTION, "%s est terminé%s : +%d places" % [b.the_name(true), b.e(), places],
			b.position)
		narrate("maison_finie", vars, last)
		speak(last, "maison_finie")
	else:
		notify(ToastStack.Category.PRODUCTION, "%s est terminé%s" % [b.the_name(true), b.e()], b.position)
		narrate("construction_finie", vars, last)
		speak(last, "construction_finie")
	_update_resource_label()

func _stop_builds(b: Building) -> void:
	for v: Villager in _villagers:
		if is_instance_valid(v) and v.get_build_target() == b:
			v.stop_build()

## Les humains qui bâtissent ce chantier (ou y vont).
func builders_of(b: Building) -> Array[Villager]:
	var out: Array[Villager] = []
	for v: Villager in _villagers:
		if is_instance_valid(v) and v.get_build_target() == b:
			out.append(v)
	return out

## Annulation (#53) : on récupère la part du prix pas encore bâtie ; les
## bâtisseurs gardent le travail fourni (leur expérience, #64).
func cancel_site(b: Building) -> void:
	if b == null or b.built or b.is_ruined():
		return
	var back: Dictionary = b.cancel_refund()
	_stop_builds(b)
	refund(back)
	_unregister_building(b)
	b.queue_free()
	notify(ToastStack.Category.PRODUCTION, ("Chantier annulé : %s rendus" % Costs.text(back)) if not back.is_empty()
		else "Chantier annulé", b.position)
	narrate("chantier_annule", {"batiment": b.the_name(), "rendu": Costs.text(back) if not back.is_empty() else "rien",
		"part": roundi((1.0 - b.progress()) * 100.0)})

## Au doigt : les boutons « Poser » et « Annuler » pendant la pose.
func _update_place_buttons() -> void:
	var on: bool = _placing != "" and _touch_mode
	_place_confirm.visible = on
	_place_cancel.visible = on

## Le menu de construction, la fiche du bâtiment, et les boutons de pose.
func _build_construction_ui() -> void:
	_left_column = Vector2(_produce_button.offset_left, _produce_button.offset_top)
	_build_menu = BuildMenu.new()
	_build_menu.position = Vector2(_produce_button.offset_left, _produce_button.offset_top)
	$UILayer.add_child(_build_menu)
	_build_menu.build_requested.connect(start_placement)
	_building_panel = BuildingPanel.new()
	_building_panel.position = Vector2(_produce_button.offset_left, _produce_button.offset_top)
	$UILayer.add_child(_building_panel)
	_building_panel.cancel_requested.connect(func() -> void: cancel_site(_selected_building))
	_building_panel.refound_requested.connect(func() -> void: start_refound(_selected_building))
	# leur vraie taille tout de suite : les ressources s'écartent de leur place
	_build_menu.reset_size()
	_building_panel.reset_size()
	_ghost = PlacementGhost.new()
	_ghost.visible = false
	add_child(_ghost)
	var view: Vector2 = get_viewport().get_visible_rect().size
	_place_confirm = _make_place_button("✓ Poser", Vector2(view.x / 2.0 - 124.0, 52.0))
	_place_confirm.pressed.connect(confirm_placement)
	_place_cancel = _make_place_button("✕ Annuler", Vector2(view.x / 2.0 + 8.0, 52.0))
	_place_cancel.pressed.connect(cancel_placement)

func _make_place_button(text: String, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 18)
	b.position = pos
	b.custom_minimum_size = Vector2(116.0, 44.0)
	b.visible = false
	# passagers : ils n'existent que pendant la pose
	b.add_to_group(NarratorBox.TRANSIENT_GROUP)
	$UILayer.add_child(b)
	return b

## Fiche du personnage ou du bâtiment sélectionné, menu de construction et
## bouton de production, en colonne à gauche sous le bandeau des ressources.
func _layout_left_panels() -> void:
	var left: float = _left_column.x
	var y: float = _left_column.y
	_selection_panel.show_unit(_selected_units[0] if _selected_units.size() == 1 else null)
	if _selection_panel.visible:
		y = _selection_panel.position.y + _selection_panel.size.y + 6.0
	_build_menu.visible = not _selected_units.is_empty() and _placing == ""
	if _build_menu.visible:
		_build_menu.position = Vector2(left, y)
		_build_menu.refresh(can_afford)
	# des villageois sélectionnés passent avant : leur fiche et leur menu
	var b: Building = _selected_building if _selected_building != null and is_instance_valid(_selected_building) \
		and _selected_units.is_empty() else null
	_building_panel.show_building(b, builders_of(b).size() if b != null else 0, can_afford)
	if _building_panel.visible:
		_building_panel.position = _left_column
		_produce_button.position = Vector2(left, _building_panel.position.y + _building_panel.size.y + 6.0)
		_produce_artisan_button.position = _produce_button.position + Vector2(0.0, _produce_button.size.y + 4.0)

## Un bâtiment détruit (#38) : il reste en ruine ; un chantier, lui,
## disparaît.
func _on_building_destroyed(b: Building) -> void:
	_stop_repairs(b)
	_stop_builds(b)
	_stop_upkeeps(b)
	if b == _town_center:
		_on_town_center_destroyed()
		return
	if not b.built:
		notify(ToastStack.Category.ALERT, "Le chantier de %s est détruit" % b.the_name(), b.position)
		_unregister_building(b)
		b.queue_free()
		return
	var lost: int = BuildingCatalog.places(b.type_id)
	var vars: Dictionary = {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e(),
		"places": lost, "population": _villagers.size(), "max": pop_capacity()}
	var what: String = ("s'est effondré" if b.has_collapsed else "est détruit") + b.e()
	if lost > 0:
		notify(ToastStack.Category.ALERT, "%s %s : −%d places" % [b.the_name(true), what, lost], b.position)
	else:
		notify(ToastStack.Category.ALERT, "%s %s" % [b.the_name(true), what], b.position)
	if not b.has_collapsed:
		narrate("batiment_detruit", vars)
	if lost > 0 and _villagers.size() > pop_capacity():
		narrate("places_perdues", vars)
	_update_resource_label()

## Détruit (#38) : il reste en ruine, sans production ni dépôt.
func _on_town_center_destroyed() -> void:
	_produce_button.visible = false
	_produce_artisan_button.visible = false
	_update_resource_label()
	notify(ToastStack.Category.ALERT, "Le Town Center s'est effondré" if _town_center.has_collapsed
		else "Le Town Center est détruit", _town_center.position)
	narrate("town_center_detruit")

## Places de population (#90) : celles du Town Center et des maisons
## terminées et debout, jamais plus de POP_LIMIT.
func pop_capacity() -> int:
	var n: int = 0
	for b: Building in _buildings:
		n += b.get_places()
	return mini(n, POP_LIMIT)

## Une unité prête peut-elle sortir (#90) ? Il faut une place libre pour
## elle, sans compter le reste de la file.
func _has_room(class_id: String) -> bool:
	return _villagers.size() + UnitStats.production_places(class_id) <= pop_capacity()

func _population_total() -> int:
	var n: int = _villagers.size()
	for b: Building in _buildings:
		n += b.queued_places()
	return n

# -------------------------------------------------------------------------------
# Réserves (#53) : les prix sont des dictionnaires {"bois": 30, "or": 50}
# -------------------------------------------------------------------------------
func stock(res: String) -> int:
	match res:
		"bois":
			return _wood
		"or":
			return _gold
		"pierre":
			return _stone
		"nourriture":
			return _food
	return 0

func _add_stock(res: String, n: int) -> void:
	match res:
		"bois":
			_wood += n
		"or":
			_gold += n
		"pierre":
			_stone += n
		"nourriture":
			_food += n

func can_afford(cost: Dictionary) -> bool:
	for res: String in cost:
		if stock(res) < int(cost[res]):
			return false
	return true

func pay(cost: Dictionary) -> void:
	for res: String in cost:
		_add_stock(res, -int(cost[res]))
	_update_resource_label()

func refund(cost: Dictionary) -> void:
	for res: String in cost:
		_add_stock(res, int(cost[res]))
	_update_resource_label()

## « Pas assez de bois (30 nécessaires) » : la première ressource qui manque.
func _missing_text(cost: Dictionary) -> String:
	for res: String in Costs.ORDER:
		if cost.has(res) and stock(res) < int(cost[res]):
			return "Pas assez %s (%d nécessaires)" % [Costs.of_word(res), int(cost[res])]
	return ""

func _resource_icon(res: String) -> Texture2D:
	return {"bois": ICON_WOOD, "pierre": ICON_STONE, "or": ICON_GOLD, "nourriture": ICON_FOOD}.get(res, null)

## Prix d'un villageois en bois (resources/classes.cfg).
func villager_cost_wood() -> int:
	return int(UnitStats.production_cost("villageois").get("bois", 0))

func _find_free_tile_near(center: Vector2i) -> Vector2i:
	for offset: Vector2i in [
		Vector2i(1, 1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 1),
		Vector2i(1, -1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1),
		Vector2i(2, 2), Vector2i(0, 2), Vector2i(2, 0),
	]:
		var t: Vector2i = center + offset
		if IsoUtils.in_bounds(t, Vector2i(MAP_W, MAP_H)) and not _occupied_tiles.has(t):
			return t
	return center + Vector2i(1, 1)

# -------------------------------------------------------------------------------
# Ressources
# -------------------------------------------------------------------------------
func _spawn_resources() -> void:
	var dens: Array[ResourceNode] = []
	if wildlife:
		dens = _spawn_dens()
	if berries:
		_spawn_berries(dens)
	_spawn_resource_batch(ResourceNode.Type.WOOD, WOOD_COUNT - dens.size())
	_spawn_resource_batch(ResourceNode.Type.GOLD, GOLD_COUNT)
	_spawn_resource_batch(ResourceNode.Type.STONE, STONE_COUNT)
	_spawn_packs(dens)

func _spawn_resource_batch(type: ResourceNode.Type, count: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var spawned: int = 0
	var attempts: int = 0
	while spawned < count and attempts < 500:
		attempts += 1
		var tx: int = rng.randi_range(0, MAP_W - 1)
		var ty: int = rng.randi_range(0, MAP_H - 1)
		var tile := Vector2i(tx, ty)
		if _occupied_tiles.has(tile) or not _is_resource_tile_allowed(tile):
			continue
		if _is_under_start_ui(type, _tile_to_screen(tx, ty)):
			continue
		_add_resource(type, tile)
		spawned += 1

func _add_resource(type: ResourceNode.Type, tile: Vector2i, bush: bool = false) -> ResourceNode:
	_occupied_tiles[tile] = true
	var node := ResourceNode.new()
	node.resource_type = type
	if bush:
		node.berries = true
		node.quantity = ResourceNode.BERRY_FOOD
	node.position = _tile_to_screen(tile.x, tile.y)
	node.depleted.connect(_on_resource_depleted)
	_units_container.add_child(node)
	_resource_nodes.append(node)
	return node

## Le bosquet de baies (#103) : BERRY_COUNT buissons serrés, entre
## BERRY_MIN_TC_DISTANCE et BERRY_MAX_TC_DISTANCE tuiles du Town Center,
## jamais près d'une meute ni sous l'interface. Ils sont à l'écran dès le
## début : la première nourriture du village, sans danger.
func _spawn_berries(dens: Array[ResourceNode]) -> Array[ResourceNode]:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var starts: Array[Vector2i] = []
	for tx in MAP_W:
		for ty in MAP_H:
			var d: Vector2i = (Vector2i(tx, ty) - TC_TILE).abs()
			if maxi(d.x, d.y) >= BERRY_MIN_TC_DISTANCE and maxi(d.x, d.y) <= BERRY_MAX_TC_DISTANCE:
				starts.append(Vector2i(tx, ty))
	# le meilleur départ : celui qui loge le plus de buissons
	var best: Array[Vector2i] = []
	for start: Vector2i in _shuffled(starts, rng):
		var tiles: Array[Vector2i] = []
		for off: Vector2i in BERRY_OFFSETS:
			if tiles.size() < BERRY_COUNT and _is_berry_tile_allowed(start + off, dens):
				tiles.append(start + off)
		if tiles.size() > best.size():
			best = tiles
		if best.size() >= BERRY_COUNT:
			break
	var out: Array[ResourceNode] = []
	for tile: Vector2i in best:
		out.append(_add_resource(ResourceNode.Type.FOOD, tile, true))
	return out

func _shuffled(tiles: Array[Vector2i], rng: RandomNumberGenerator) -> Array[Vector2i]:
	var out: Array[Vector2i] = tiles.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var t: Vector2i = out[i]
		out[i] = out[j]
		out[j] = t
	return out

## Un buisson peut-il pousser là ? Dans la carte, sur une tuile libre, hors
## de la zone libre du Town Center et de l'interface, loin des meutes.
func _is_berry_tile_allowed(tile: Vector2i, dens: Array[ResourceNode]) -> bool:
	if not IsoUtils.in_bounds(tile, Vector2i(MAP_W, MAP_H)) or _occupied_tiles.has(tile):
		return false
	var d: Vector2i = (tile - TC_TILE).abs()
	if maxi(d.x, d.y) < BERRY_MIN_TC_DISTANCE or maxi(d.x, d.y) > BERRY_MAX_TC_DISTANCE + 1:
		return false
	var pos: Vector2 = _tile_to_screen(tile.x, tile.y)
	if _is_under_start_ui(ResourceNode.Type.FOOD, pos, true):
		return false
	# à l'écran dès le début : la caméra cadre le Town Center à l'échelle 1
	var view: Vector2 = get_viewport().get_visible_rect().size
	if not Rect2(_town_center.position - view / 2.0, view).grow(-BERRY_VIEW_MARGIN).has_point(pos):
		return false
	for den: ResourceNode in dens:
		if Boar.tile_distance(pos, den.position) < BERRY_DEN_DISTANCE:
			return false
	return true

## Les arbres des meutes (#42) : loin du Town Center, éloignés les uns des
## autres, à une tuile au moins du bord (les sangliers tournent autour), et
## hors de l'écran au début : le joueur les découvre en explorant.
func _spawn_dens() -> Array[ResourceNode]:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var dens: Array[ResourceNode] = []
	var tiles: Array[Vector2i] = []
	var attempts: int = 0
	while dens.size() < PACK_COUNT and attempts < 1000:
		attempts += 1
		var tile := Vector2i(rng.randi_range(1, MAP_W - 2), rng.randi_range(1, MAP_H - 2))
		if not is_den_tile_allowed(tile, tiles) or _occupied_tiles.has(tile):
			continue
		if _is_in_start_view(_tile_to_screen(tile.x, tile.y)):
			continue
		tiles.append(tile)
		dens.append(_add_resource(ResourceNode.Type.WOOD, tile))
	return dens

## Au début, la caméra cadre le Town Center à l'échelle 1. Un sanglier
## errant autour de pos serait-il à l'écran ?
func _is_in_start_view(pos: Vector2) -> bool:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var r: float = IsoUtils.TILE_WIDTH / 2.0 * Boar.WANDER_TILES * sqrt(2.0) + 32.0
	var area := Rect2(pos - Vector2(r, r / 2.0 + 32.0), Vector2(r, r / 2.0 + 32.0) * 2.0)
	return Rect2(_town_center.position - view / 2.0, view).intersects(area)

## Une meute peut-elle vivre là ? Loin du Town Center et des autres meutes.
static func is_den_tile_allowed(tile: Vector2i, others: Array[Vector2i]) -> bool:
	var d: Vector2i = (tile - TC_TILE).abs()
	if maxi(d.x, d.y) < DEN_MIN_TC_DISTANCE:
		return false
	for o: Vector2i in others:
		if Vector2(tile - o).length() < DEN_SPACING:
			return false
	return true

## De 2 à 4 sangliers autour de chaque arbre de meute.
func _spawn_packs(dens: Array[ResourceNode]) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for den: ResourceNode in dens:
		var pack := BoarPack.new()
		pack.name = "Meute%d" % (_packs.size() + 1)
		_map_container.add_child(pack)
		pack.setup(den, rng.randi_range(BoarPack.MIN_SIZE, BoarPack.MAX_SIZE), _units_container, rng)
		for boar: Boar in pack.members:
			_watch_boar(boar)
		pack.charged.connect(_on_pack_charged)
		_packs.append(pack)

## Les meutes de la carte (#42).
func get_packs() -> Array[BoarPack]:
	return _packs

## Une meute charge un humain (#43) : le narrateur l'explique.
func _on_pack_charged(_pack: BoarPack, target: Unit) -> void:
	narrate("meute_charge", {"alerte": int(BoarPack.ALERT_TILES), "laisse": int(BoarPack.LEASH_TILES)}, target)

## Débogage (#43) : F3 montre ou cache les zones des meutes.
func toggle_pack_zones() -> void:
	BoarPack.show_zones = not BoarPack.show_zones
	for pack: BoarPack in _packs:
		pack.queue_redraw()

## Le narrateur présente une meute la première fois qu'elle apparaît à
## l'écran (#42).
func _check_pack_sight(delta: float) -> void:
	_pack_sight_timer -= delta
	if _pack_sight_timer > 0.0 or _packs_seen.size() >= _packs.size():
		return
	_pack_sight_timer = PACK_SIGHT_INTERVAL
	var view := Rect2(_camera.get_screen_center_position() - get_viewport_rect().size / 2.0 / _camera.zoom,
		get_viewport_rect().size / _camera.zoom)
	for pack: BoarPack in _packs:
		if _packs_seen.has(pack):
			continue
		var alive: Array[Boar] = pack.alive()
		for boar: Boar in alive:
			if view.has_point(boar.position):
				_packs_seen[pack] = true
				narrate("sangliers_vus", {"nombre": alive.size()})
				break

## Une ressource peut-elle apparaître sur cette tuile ? Pas dans la zone libre
## autour du Town Center.
func _is_resource_tile_allowed(tile: Vector2i) -> bool:
	var d: Vector2i = (tile - TC_TILE).abs()
	return maxi(d.x, d.y) > TC_FREE_RADIUS

## Au démarrage, la caméra cadre le Town Center à l'échelle 1 : aucune
## ressource n'apparaît sous un élément d'interface, même caché (bouton de
## production), avec une petite marge.
func _is_under_start_ui(type: ResourceNode.Type, pos: Vector2, bush: bool = false) -> bool:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var rect: Rect2 = ResourceNode.sprite_rect(type, bush)
	rect.position += pos - _town_center.position + view / 2.0
	for child: Node in $UILayer.get_children():
		if child.is_in_group(NarratorBox.TRANSIENT_GROUP):
			continue  # narrateur, chronique, bulles : passagers, ils se referment
		var ctrl := child as Control
		if ctrl != null and ctrl.get_global_rect().grow(START_UI_MARGIN).intersects(rect):
			return true
	return false

func _on_resource_depleted(node: ResourceNode) -> void:
	var idx: int = _resource_nodes.find(node)
	if idx >= 0:
		_resource_nodes.remove_at(idx)
	var near: Dictionary = {"voisinage": SelectionPanel._decimal(Human.NEXT_RESOURCE_TILES, 1)}
	match node.resource_type:
		ResourceNode.Type.WOOD:
			narrate("arbre_abattu", near)
			# celui qui a donné le dernier coup de hache prévient (#44)
			var feller: Villager = _feller(node)
			if feller != null:
				speak(feller, "arbre_tombe")
		ResourceNode.Type.GOLD:
			narrate("or_epuise", near)
		ResourceNode.Type.STONE:
			narrate("pierre_epuisee", near)
		ResourceNode.Type.FOOD when node.berries:
			narrate("buisson_vide", near)
		ResourceNode.Type.FOOD:
			narrate("carcasse_vide", near)

## Le villageois qui récolte cet arbre, le plus proche, ou null.
func _feller(tree: ResourceNode) -> Villager:
	var best: Villager = null
	var best_d: float = INF
	for v: Villager in _villagers:
		if is_instance_valid(v) and not v.is_dead() and v._target_resource == tree \
				and v._state == Unit.State.COLLECTING:
			var d: float = v.position.distance_squared_to(tree.position)
			if d < best_d:
				best_d = d
				best = v
	return best

# -------------------------------------------------------------------------------
# Carcasses (#52)
# -------------------------------------------------------------------------------
## Une carcasse de nourriture, couchée dans une des 5 directions dessinées du
## sanglier (flip : retournée). Le jeu en pose une à la mort d'un sanglier ;
## les tests peuvent en poser une à la main.
func spawn_carcass(pos: Vector2, food: int, dir_index: int = 0, flip: bool = false) -> ResourceNode:
	var node := ResourceNode.new()
	node.resource_type = ResourceNode.Type.FOOD
	node.quantity = food
	node.food_textures = [Boar.textures("carcass")[dir_index], Boar.textures("carcass_eaten")[dir_index]]
	node.food_flip = flip
	node.food_offset = Boar.SPRITE_OFFSET
	node.food_scale = Boar.SPRITE_SCALE
	node.position = pos
	node.depleted.connect(_on_resource_depleted)
	_units_container.add_child(node)
	_resource_nodes.append(node)
	return node

## Sa chute finie, le sanglier laisse place à sa carcasse, couchée comme lui.
func _on_boar_fallen(boar: Boar) -> void:
	var look: Array = boar.carcass_look()
	spawn_carcass(boar.position, boar.carcass_food(), look[0], look[1])
	boar.queue_free()

# -------------------------------------------------------------------------------
# Villageois
# -------------------------------------------------------------------------------
func _spawn_starting_villagers() -> void:
	for i in range(mini(STARTING_VILLAGERS, START_OFFSETS.size())):
		var tile: Vector2i = TC_TILE + START_OFFSETS[i]
		_spawn_villager_at(tile.x, tile.y)

## Un humain du village : un villageois, ou un artisan (#54), qui se
## commande de la même façon.
func _spawn_villager_at(tx: int, ty: int, class_id: String = "villageois") -> Villager:
	var v: Villager = Artisan.new() if class_id == "artisan" else VILLAGER_SCENE.instantiate() as Villager
	v.position = _tile_to_screen(tx, ty)
	_units_container.add_child(v)
	v.selected.connect(_on_villager_selected)
	v.collected.connect(_on_villager_collected)
	v.repair_tick.connect(_on_repair_tick)
	v.build_tick.connect(_on_build_tick)
	v.upkeep_tick.connect(_on_upkeep_tick)
	v.died.connect(_on_villager_died)
	v.attacked.connect(_on_villager_attacked)
	v.sheltered.connect(func(u: Unit) -> void: narrate("abri", {}, u))
	# douleur (#83) : un coup qui ne le tue pas
	v.health.hurt.connect(func(_amount: float, _source: Node) -> void:
		if v.health.hp > 0.0:
			speak(v, "douleur"))
	_villagers.append(v)
	return v

## Attaqué (#39) : un toast d'alerte, qui mène à lui ; pas plus d'un toutes
## les 10 secondes, pour ne pas noyer le joueur pendant un combat.
func _on_villager_attacked(unit: Unit, _attacker: Unit) -> void:
	narrate("attaque", {}, unit)
	# peur (#83) : un courageux a moins peur
	(unit as Human).mood.feel("peur", 0.5 if unit.is_brave() else 1.0)
	speak(unit, "attaque")
	if _clock - _last_attack_alert < ATTACK_ALERT_COOLDOWN:
		return
	_last_attack_alert = _clock
	notify(ToastStack.Category.ALERT, MSG_ATTACKED, unit.position)

## Mort (#38) : il quitte la sélection et la population ; son corps reste
## quelques secondes au sol.
func _on_villager_died(unit: Unit) -> void:
	var v := unit as Villager
	_villagers.erase(v)
	_selected_units.erase(v)
	_update_resource_label()
	var who: String = "Un villageois est mort"
	if v is Artisan:
		who = "Une artisane est morte" if v.is_female() else "Un artisan est mort"
	notify(ToastStack.Category.ALERT, who, v.position)
	narrate("villageois_mort", {}, v)
	_mourn(v)

## Deuil (#83) : tout le village est triste ; le plus proche, s'il est assez
## près, pleure son camarade (s'il ne peut pas parler, le suivant).
func _mourn(dead: Villager) -> void:
	var near: Array[Villager] = []
	for w: Villager in _villagers:
		w.mood.feel("deuil", 1.0, dead.first_name)
		if w.position.distance_to(dead.position) <= MOURN_DISTANCE:
			near.append(w)
	near.sort_custom(func(a: Villager, b: Villager) -> bool:
		return a.position.distance_squared_to(dead.position) < b.position.distance_squared_to(dead.position))
	for w: Villager in near:
		if speak(w, "deuil", {"camarade": dead.first_name}) != null:
			return

## Victoire sur un animal (#83) : ceux qui sont près se réjouissent ; celui
## qui a porté le coup (ou le plus proche) le dit.
func _celebrate(animal: Unit, source: Node) -> void:
	var voice: Villager = source as Villager
	for w: Villager in _villagers:
		if w.position.distance_to(animal.position) <= JOY_DISTANCE:
			w.mood.feel("joie")
			if voice == null or voice.is_dead():
				voice = w
	if voice != null and not voice.is_dead():
		speak(voice, "victoire")

func _on_villager_selected(v: Villager) -> void:
	if not _selected_units.has(v):
		_selected_units.append(v)
	_select_building(null)

func _on_villager_collected(resource_type: int, amount: int) -> void:
	match resource_type:
		ResourceNode.Type.WOOD:
			_wood += amount
			notify(ToastStack.Category.HARVEST, "+%d bois déposé" % amount, Vector2.INF, ICON_WOOD)
		ResourceNode.Type.GOLD:
			_gold += amount
			notify(ToastStack.Category.HARVEST, "+%d or déposé" % amount, Vector2.INF, ICON_GOLD)
		ResourceNode.Type.STONE:
			_stone += amount
			notify(ToastStack.Category.HARVEST, "+%d pierre déposée" % amount, Vector2.INF, ICON_STONE)
		ResourceNode.Type.FOOD:
			_food += amount
			notify(ToastStack.Category.HARVEST, "+%d nourriture déposée" % amount, Vector2.INF, ICON_FOOD)
	_update_resource_label()

func _deselect_all() -> void:
	for v: Villager in _selected_units:
		if is_instance_valid(v):
			v.set_selected(false)
	_selected_units.clear()

# -------------------------------------------------------------------------------
# Interface : instructions, notifications, ressources
# -------------------------------------------------------------------------------
## Point d'entrée unique des notifications (#61) : récolte, production,
## alerte ou refus. world_pos : où la caméra se centre si l'on clique le
## toast (Vector2.INF = nulle part).
func notify(category: ToastStack.Category, text: String, world_pos: Vector2 = Vector2.INF,
		icon: Texture2D = null) -> void:
	_toasts.notify(category, text, world_pos, icon)

## Le narrateur raconte un événement (#82), avec les valeurs du moment.
## unit : le personnage dont il parle ({nom}, {e}, {il}, {Il}, #83).
func narrate(event: String, vars: Dictionary = {}, unit: Unit = null) -> Narrator.Entry:
	var all_vars: Dictionary = {
		"population": _population_total(), "max": pop_capacity(), "cout": villager_cost_wood(),
	}
	if unit != null:
		all_vars.merge(unit.name_vars(), true)
	all_vars.merge(vars, true)
	return _narrator.tell(event, all_vars)

## Un personnage dit une réplique (#83). Renvoie la bulle, ou null s'il se tait.
func speak(unit: Unit, kind: String, vars: Dictionary = {}, text: String = "") -> SpeechBubble:
	return _bubbles.say(unit, kind, vars, text)

## Réponse à un ordre de groupe : un seul répond, le premier qui peut parler.
func _order_reply(kind: String, units: Array[Villager]) -> void:
	for v: Villager in units:
		if speak(v, kind) != null:
			return

## Récits (#82) : l'encadré du narrateur en bas au centre, au-dessus des
## instructions ; le bouton « Chronique » en haut à droite.
func _build_narration() -> void:
	_narrator = Narrator.new()
	add_child(_narrator)
	_narrator_box = NarratorBox.new()
	$UILayer.add_child(_narrator_box)
	_narrator_box.place(-_help.offset_top + 8.0, get_viewport().get_visible_rect().size.x)
	_narrator.spoken.connect(_narrator_box.say)
	_chronicle_button = Button.new()
	_chronicle_button.text = "Chronique"
	_chronicle_button.tooltip_text = "Relire tout ce que le narrateur a raconté"
	_chronicle_button.focus_mode = Control.FOCUS_NONE
	_chronicle_button.add_theme_font_size_override("font_size", 14)
	_chronicle_button.anchor_left = 1.0
	_chronicle_button.anchor_right = 1.0
	_chronicle_button.offset_right = _fullscreen_button.offset_left - 8.0
	_chronicle_button.offset_left = _chronicle_button.offset_right - 96.0
	_chronicle_button.offset_top = _fullscreen_button.offset_top
	_chronicle_button.offset_bottom = _fullscreen_button.offset_bottom
	_chronicle_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	$UILayer.add_child(_chronicle_button)
	_chronicle = ChroniclePanel.new()
	$UILayer.add_child(_chronicle)
	_chronicle.place(get_viewport().get_visible_rect().size)
	_chronicle_button.pressed.connect(func() -> void: _chronicle.open(_narrator.chronicle))
	# encyclopédie (#84) : bouton à gauche de « Chronique », et liens « En
	# savoir plus » du narrateur et de la chronique
	_encyclopedia_button = Button.new()
	_encyclopedia_button.text = "Encyclopédie"
	_encyclopedia_button.tooltip_text = "Les règles du jeu, expliquées"
	_encyclopedia_button.focus_mode = Control.FOCUS_NONE
	_encyclopedia_button.add_theme_font_size_override("font_size", 14)
	_encyclopedia_button.anchor_left = 1.0
	_encyclopedia_button.anchor_right = 1.0
	_encyclopedia_button.offset_right = _chronicle_button.offset_left - 8.0
	_encyclopedia_button.offset_left = _encyclopedia_button.offset_right - 112.0
	_encyclopedia_button.offset_top = _fullscreen_button.offset_top
	_encyclopedia_button.offset_bottom = _fullscreen_button.offset_bottom
	_encyclopedia_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	$UILayer.add_child(_encyclopedia_button)
	_encyclopedia = EncyclopediaPanel.new()
	$UILayer.add_child(_encyclopedia)
	_encyclopedia.place(get_viewport().get_visible_rect().size)
	_encyclopedia_button.pressed.connect(func() -> void: _encyclopedia.open())
	_narrator_box.article_requested.connect(func(a: String) -> void: _encyclopedia.open(a))
	_chronicle.article_requested.connect(func(a: String) -> void: _encyclopedia.open(a))
	# bulles des personnages (#83) : tout au fond de l'interface
	_bubbles = Bubbles.new()
	$UILayer.add_child(_bubbles)
	$UILayer.move_child(_bubbles, 0)

func _build_help_and_toasts() -> void:
	_help = HelpBar.new()
	# toute la bande du bas, à droite du bouton Menu (la ligne s'y étend)
	_help.anchor_top = 1.0
	_help.anchor_bottom = 1.0
	_help.anchor_right = 1.0
	_help.offset_left = _back_button.offset_right + 8.0
	_help.offset_right = -8.0
	_help.offset_bottom = -8.0
	_help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	$UILayer.add_child(_help)
	# hauteur réelle dès maintenant : les ressources ne doivent pas naître dessous
	_help.offset_top = _help.offset_bottom - maxf(32.0, _help.get_combined_minimum_size().y)
	_toasts = ToastStack.new()
	# sous le bouton plein écran ; les toasts s'alignent sur le bord droit
	_toasts.anchor_left = 1.0
	_toasts.anchor_right = 1.0
	_toasts.offset_left = -8.0
	_toasts.offset_right = -8.0
	_toasts.offset_top = _fullscreen_button.offset_bottom + 8.0
	_toasts.offset_bottom = _toasts.offset_top
	$UILayer.add_child(_toasts)
	_toasts.focus_requested.connect(_focus_camera)
	_touch_mode = DisplayServer.is_touchscreen_available()
	# fiche du personnage sélectionné : à la place du bouton de production
	_selection_panel = SelectionPanel.new()
	_selection_panel.position = Vector2(_produce_button.offset_left, _produce_button.offset_top)
	$UILayer.add_child(_selection_panel)
	_selection_panel.reset_size()
	_build_construction_ui()

## Instructions selon la sélection (rien, des villageois, le Town Center) et
## selon la souris ou le doigt. Rien d'autre n'écrit dans cette zone.
func _update_help() -> void:
	_help.set_text(help_text())

func help_text() -> String:
	var tap: String = "Tap" if _touch_mode else "Clic"
	if _placing != "":
		var what: String = "%s (%s)" % [BuildingCatalog.display_name_with(_placing, _placing_material),
			Costs.text(BuildingCatalog.cost(_placing, _placing_material))]
		if _touch_mode:
			return "%s · Tap : choisir l'emplacement · ✓ Poser · ✕ Annuler" % what
		return "%s · Clic : poser le chantier · Clic droit ou Échap : annuler" % what
	var n: int = _selected_units.size()
	if n > 0:
		var who: String = "Villageois" if n == 1 else "%d villageois" % n
		if _touch_mode:
			return "%s · Tap : récolter, bâtir, réparer, entretenir, attaquer, déposer ou déplacer · Tap sur %s : désélectionner" \
				% [who, "lui" if n == 1 else "l'un d'eux"]
		return "%s · Clic droit : récolter, bâtir, réparer, entretenir, attaquer, déposer ou déplacer · Clic dans le vide : désélectionner" % who
	var b: Building = _selected_building
	if b != null and is_instance_valid(b):
		if b.is_ruined():
			return "%s en ruine · %s ailleurs : désélectionner" % [b.display_name(), tap]
		if not b.built:
			return "Chantier : %s · Villageois sélectionnés, %s : bâtir · Annuler : rend %d %% du prix" \
				% [b.the_name(), "tap dessus" if _touch_mode else "clic droit dessus", floori((1.0 - b.progress()) * 100.0)]
		if b == _town_center:
			return "Town Center · Produire : un villageois pour %d bois, un artisan pour %s · %s ailleurs : désélectionner" \
				% [villager_cost_wood(), Costs.text(UnitStats.production_cost("artisan")), tap]
		var upkeep: String = " · Entretien %d %%" % floori(b.upkeep * 100.0) if b.needs_upkeep() else ""
		return "%s%s · %s ailleurs : désélectionner" % [b.display_name(), upkeep, tap]
	if _touch_mode:
		return "Tap : sélectionner · Appui long : toute la pile · Glisser : caméra · Pincer : zoom"
	return "Clic : sélectionner · Glisser : rectangle · Double-clic : tous · ZQSD : caméra · Molette : zoom"

## Centre la caméra sur un point du monde (clic sur un toast).
func _focus_camera(world_pos: Vector2) -> void:
	_camera.position = Vector2(
		clampf(world_pos.x, _camera.get("cam_limit_left"), _camera.get("cam_limit_right")),
		clampf(world_pos.y, _camera.get("cam_limit_top"), _camera.get("cam_limit_bottom")))

func _update_resource_label() -> void:
	_resource_label.text = "Bois: %d   Pierre: %d   Or: %d   Nourriture: %d   Pop: %d/%d" \
		% [_wood, _stone, _gold, _food, _population_total(), pop_capacity()]
	if _wood_value != null:
		_wood_value.text = str(_wood)
		_stone_value.text = str(_stone)
		_gold_value.text = str(_gold)
		_food_value.text = str(_food)
		_pop_value.text = "%d/%d" % [_population_total(), pop_capacity()]

## Barre de ressources en haut à gauche : icône pixel art + valeur.
## Elle remplace l'affichage texte de ResourceLabel, gardé caché dans la scène.
func _build_resource_bar() -> void:
	var bar := HBoxContainer.new()
	bar.position = Vector2(8.0, 8.0)
	bar.add_theme_constant_override("separation", 6)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$UILayer.add_child(bar)
	_wood_value = _add_resource_entry(bar, ICON_WOOD, "Bois")
	_stone_value = _add_resource_entry(bar, ICON_STONE, "Pierre")
	_gold_value = _add_resource_entry(bar, ICON_GOLD, "Or")
	_food_value = _add_resource_entry(bar, ICON_FOOD, "Nourriture")
	_pop_value = _add_resource_entry(bar, ICON_POP, "Population")
	bar.reset_size()
	_resource_label.visible = false

func _add_resource_entry(bar: HBoxContainer, icon: Texture2D, hint: String) -> Label:
	var tex := TextureRect.new()
	tex.texture = icon
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.custom_minimum_size = Vector2(HUD_ICON_SIZE, HUD_ICON_SIZE)
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tex.tooltip_text = hint
	bar.add_child(tex)
	var value := Label.new()
	value.custom_minimum_size = Vector2(52.0, 0.0)
	value.add_theme_font_size_override("font_size", 16)
	value.add_theme_color_override("font_color", Color(1, 0.95, 0.55, 1))
	value.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.04, 1))
	value.add_theme_constant_override("outline_size", 4)
	bar.add_child(value)
	return value

## Le bouton de production affiche le portrait du villageois. Pendant la
## production, une barre se remplit en bas du bouton et une pastille donne
## le nombre de villageois en file (#61).
func _setup_produce_button() -> void:
	_produce_button.icon = PORTRAIT_VILLAGER
	_produce_button.expand_icon = true
	_produce_button.text = "Produire villageois (%d bois)" % villager_cost_wood()
	_produce_button.offset_bottom = _produce_button.offset_top + 52.0
	_produce_button.offset_right = _produce_button.offset_left + 270.0
	_production_bar = ProgressBar.new()
	_production_bar.show_percentage = false
	_production_bar.max_value = 1.0
	_production_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_production_bar.anchor_top = 1.0
	_production_bar.anchor_bottom = 1.0
	_production_bar.anchor_right = 1.0
	_production_bar.offset_left = 6.0
	_production_bar.offset_right = -6.0
	_production_bar.offset_top = -9.0
	_production_bar.offset_bottom = -4.0
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.0, 0.0, 0.0, 0.45)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(1.0, 0.85, 0.35)
	_production_bar.add_theme_stylebox_override("background", back)
	_production_bar.add_theme_stylebox_override("fill", fill)
	_production_bar.visible = false
	_produce_button.add_child(_production_bar)
	_queue_badge = Label.new()
	_queue_badge.anchor_left = 1.0
	_queue_badge.anchor_right = 1.0
	_queue_badge.offset_left = -34.0
	_queue_badge.offset_right = -6.0
	_queue_badge.offset_top = 4.0
	_queue_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_queue_badge.add_theme_font_size_override("font_size", 13)
	_queue_badge.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	_queue_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_queue_badge.visible = false
	_produce_button.add_child(_queue_badge)
	# l'artisan (#54) : même bouton, juste dessous
	_produce_artisan_button = Button.new()
	_produce_artisan_button.name = "ProduceArtisanButton"
	_produce_artisan_button.focus_mode = Control.FOCUS_NONE
	_produce_artisan_button.icon = Artisan.PORTRAIT
	_produce_artisan_button.expand_icon = true
	_produce_artisan_button.alignment = _produce_button.alignment
	_produce_artisan_button.add_theme_font_size_override("font_size",
		_produce_button.get_theme_font_size("font_size"))
	_produce_artisan_button.text = "Produire artisan (%s)" % Costs.text(UnitStats.production_cost("artisan"))
	_produce_artisan_button.position = Vector2(_produce_button.offset_left, _produce_button.offset_bottom + 4.0)
	_produce_artisan_button.size = Vector2(_produce_button.offset_right - _produce_button.offset_left,
		_produce_button.offset_bottom - _produce_button.offset_top)
	_produce_artisan_button.visible = _produce_button.visible
	$UILayer.add_child(_produce_artisan_button)

# -------------------------------------------------------------------------------
# Génération de la carte
# -------------------------------------------------------------------------------
func _generate_tilemap() -> void:
	for tx in range(MAP_W):
		for ty in range(MAP_H):
			var tile := Sprite2D.new()
			tile.texture = GRASS_ATLAS
			tile.hframes = GRASS_PERIOD
			tile.vframes = GRASS_PERIOD
			tile.frame = (ty % GRASS_PERIOD) * GRASS_PERIOD + (tx % GRASS_PERIOD)
			tile.position = _tile_to_screen(tx, ty)
			_map_container.add_child(tile)

# -------------------------------------------------------------------------------
# Caméra
# -------------------------------------------------------------------------------
func _setup_camera_limits() -> void:
	var corners: Array[Vector2] = [
		_tile_to_screen(0, 0), _tile_to_screen(MAP_W - 1, 0),
		_tile_to_screen(0, MAP_H - 1), _tile_to_screen(MAP_W - 1, MAP_H - 1),
	]
	var min_x: float = corners[0].x
	var max_x: float = corners[0].x
	var min_y: float = corners[0].y
	var max_y: float = corners[0].y
	for c: Vector2 in corners:
		min_x = minf(min_x, c.x)
		max_x = maxf(max_x, c.x)
		min_y = minf(min_y, c.y)
		max_y = maxf(max_y, c.y)
	var margin := 200.0
	# Au démarrage, la caméra cadre le Town Center (loin du HUD en haut à gauche).
	_camera.position = _town_center.position
	_camera.set("cam_limit_left",   min_x - margin)
	_camera.set("cam_limit_right",  max_x + margin)
	_camera.set("cam_limit_top",    min_y - margin)
	_camera.set("cam_limit_bottom", max_y + margin)

func _process(delta: float) -> void:
	_clock += delta
	_move_camera_keyboard(delta)
	_update_production_status()
	_update_help()
	_check_pack_sight(delta)
	_layout_left_panels()

## Barre de production sur le bouton, et nombre de villageois en file.
func _update_production_status() -> void:
	var queue: int = _town_center.get_queue_size()
	_production_bar.visible = queue > 0
	_queue_badge.visible = queue > 0
	if queue > 0:
		_production_bar.value = 1.0 - _town_center.get_time_left() / maxf(0.01, _town_center.current_duration())
		_queue_badge.text = "×%d" % queue

func _move_camera_keyboard(delta: float) -> void:
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A) or Input.is_action_pressed("ui_left"):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_action_pressed("ui_right"):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		dir.y += 1.0
	if dir == Vector2.ZERO:
		return
	var speed: float = 400.0 / _camera.zoom.x
	_camera.position += dir.normalized() * speed * delta
	_camera.position.x = clampf(_camera.position.x,
		_camera.get("cam_limit_left"), _camera.get("cam_limit_right"))
	_camera.position.y = clampf(_camera.position.y,
		_camera.get("cam_limit_top"), _camera.get("cam_limit_bottom"))

# -------------------------------------------------------------------------------
# Inputs
# -------------------------------------------------------------------------------
## Souris ou doigt : les instructions suivent le dernier utilisé (la souris
## émulée par un doigt ne compte pas). F3 : zones des meutes (débogage, #43) ;
## F4 : 100 dégâts au Town Center (débogage, #45).
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_touch_mode = true
	elif event is InputEventMouseButton and (event as InputEventMouseButton).device != -1:
		_touch_mode = false
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F3:
		toggle_pack_zones()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F4:
		debug_damage_town_center()
	elif event is InputEventKey and (event as InputEventKey).pressed and _placing != "" \
			and (event as InputEventKey).keycode == KEY_ESCAPE:
		cancel_placement()

## Sanglier isolé, pour les tests (#39) : sans meute, à droite du centre de
## l'écran. Attaqué, il charge ; il n'attaque jamais de lui-même.
func spawn_test_boar() -> Boar:
	var boar := Boar.new()
	var pos: Vector2 = _camera.position + Vector2(160.0, 40.0)
	var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(pos))
	if not IsoUtils.in_bounds(tile, Vector2i(MAP_W, MAP_H)):
		tile = tile.clamp(Vector2i.ZERO, Vector2i(MAP_W - 1, MAP_H - 1))
		pos = _tile_to_screen(tile.x, tile.y)
	boar.position = pos
	_units_container.add_child(boar)
	_watch_boar(boar)
	return boar

func _watch_boar(boar: Boar) -> void:
	boar.died.connect(func(_u: Unit) -> void:
		narrate("sanglier_abattu", {"nourriture": boar.carcass_food()}))
	boar.fallen.connect(_on_boar_fallen)
	watch_animal(boar)

## Un animal sur la carte (#83) : un symbole quand il charge ou fuit, et la
## joie des villageois quand il est abattu.
func watch_animal(animal: Animal) -> void:
	animal.alerted.connect(func(a: Animal, charging: bool) -> void:
		speak(a, "animal_charge" if charging else "animal_fuite"))
	animal.health.died.connect(func(source: Node) -> void: _celebrate(animal, source))

func _unhandled_input(event: InputEvent) -> void:
	if _placing != "":
		_placement_input(event)
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).device != -1:
		var mbe := event as InputEventMouseButton
		if mbe.button_index == MOUSE_BUTTON_LEFT:
			if mbe.pressed and mbe.double_click and _select_all_visible_from(_screen_to_world(mbe.position)):
				_drag_select_active = false
				_skip_next_release = true
			elif mbe.pressed:
				_drag_select_active = true
				_drag_select_start = mbe.position
			elif _skip_next_release:
				_skip_next_release = false
			elif _drag_select_active:
				_drag_select_active = false
				_select_rect.visible = false
				if mbe.position.distance_to(_drag_select_start) > DRAG_SELECT_THRESHOLD:
					_select_in_rect(_drag_select_start, mbe.position)
				else:
					_handle_select(_screen_to_world(mbe.position))
		elif mbe.button_index == MOUSE_BUTTON_RIGHT and mbe.pressed:
			_handle_right_action(_screen_to_world(mbe.position))

	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).device != -1:
		if _drag_select_active:
			if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
				_drag_select_active = false
				_select_rect.visible = false
			else:
				var mme := event as InputEventMouseMotion
				if mme.position.distance_to(_drag_select_start) > DRAG_SELECT_THRESHOLD:
					_update_select_rect(_drag_select_start, mme.position)

	elif event is InputEventScreenTouch:
		var ste := event as InputEventScreenTouch
		if ste.pressed:
			_touch_moved = false
			_touch_start_pos = ste.position
			_touch_start_ms = Time.get_ticks_msec()
		elif not _touch_moved:
			var world: Vector2 = _screen_to_world(ste.position)
			var long_press: bool = Time.get_ticks_msec() - _touch_start_ms >= LONG_PRESS_MS
			if not (long_press and _select_stack_at(world)):
				_handle_tap(world)

	elif event is InputEventScreenDrag:
		var sde := event as InputEventScreenDrag
		if sde.position.distance_to(_touch_start_pos) > TOUCH_DRAG_THRESHOLD:
			_touch_moved = true

## Pendant la pose d'un chantier (#53) : le fantôme suit la souris, un clic
## pose, un clic droit annule ; au doigt, un tap déplace le fantôme.
func _placement_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).device != -1:
		move_ghost(_screen_to_world((event as InputEventMouseMotion).position))
	elif event is InputEventMouseButton and (event as InputEventMouseButton).device != -1 \
			and (event as InputEventMouseButton).pressed:
		var mbe := event as InputEventMouseButton
		if mbe.button_index == MOUSE_BUTTON_LEFT:
			move_ghost(_screen_to_world(mbe.position))
			confirm_placement()
		elif mbe.button_index == MOUSE_BUTTON_RIGHT:
			cancel_placement()
	elif event is InputEventScreenTouch:
		var ste := event as InputEventScreenTouch
		if ste.pressed:
			_touch_moved = false
			_touch_start_pos = ste.position
		elif not _touch_moved:
			move_ghost(_screen_to_world(ste.position))
	elif event is InputEventScreenDrag:
		if (event as InputEventScreenDrag).position.distance_to(_touch_start_pos) > TOUCH_DRAG_THRESHOLD:
			_touch_moved = true

# -------------------------------------------------------------------------------
# Sélection au rectangle (souris uniquement)
# -------------------------------------------------------------------------------
func _build_select_rect() -> void:
	_select_rect = Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.4, 0.8, 1.0, 0.15)
	style.border_color = Color(0.4, 0.8, 1.0, 0.9)
	style.set_border_width_all(2)
	_select_rect.add_theme_stylebox_override("panel", style)
	_select_rect.visible = false
	_select_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$UILayer.add_child(_select_rect)

func _update_select_rect(a: Vector2, b: Vector2) -> void:
	_select_rect.visible = true
	_select_rect.position = Vector2(minf(a.x, b.x), minf(a.y, b.y))
	_select_rect.size = (b - a).abs()

func _select_in_rect(a: Vector2, b: Vector2) -> void:
	var rect := Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), (b - a).abs())
	var canvas: Transform2D = get_viewport().get_canvas_transform()
	_deselect_all()
	_select_building(null)
	for v: Villager in _villagers:
		if rect.has_point(canvas * v.position):
			v.set_selected(true)

# -------------------------------------------------------------------------------
# Logique d'action
# -------------------------------------------------------------------------------
## Ordre donné aux villageois sélectionnés (clic droit, ou tap au doigt) :
## récolter la ressource visée ; sur une souche ou une mine vide, aucun ordre ;
## sur un chantier, le bâtir (#53) ; sur un bâtiment abîmé, le réparer (#45) ;
## sur le Town Center intact, ceux qui portent quelque chose vont le
## déposer ; sur une ruine, aucun ordre ; ailleurs, déplacement.
func _handle_right_action(world_pos: Vector2) -> void:
	if _selected_units.is_empty():
		return
	# un ennemi visé : attaque (#39)
	var foe: Unit = _hostile_unit_at(world_pos)
	if foe != null:
		var attackers: Array[Villager] = []
		for v: Villager in _selected_units:
			if v.attack(foe):
				attackers.append(v)
		if not attackers.is_empty():
			foe.mark_as_target()
			_order_reply("ordre_attaque", attackers)
		return
	var res: ResourceNode = _find_resource_at(world_pos)
	if res != null:
		for v: Villager in _selected_units:
			v.go_collect(res, _town_center.get_deposit_position())
		var reply: String = ["ordre_bois", "ordre_or", "ordre_nourriture", "ordre_pierre"][res.resource_type]
		_order_reply("ordre_baies" if res.berries else reply, _selected_units)
		return
	if _depleted_resource_at(world_pos) != null:
		notify(ToastStack.Category.REFUSAL, MSG_DEPLETED)
		return
	var b: Building = _building_at(world_pos)
	if b != null and b.is_ruined():
		notify(ToastStack.Category.REFUSAL, MSG_RUIN_NO_REPAIR)
		return
	# un chantier : on le bâtit (#53)
	if b != null and not b.built:
		var builders: Array[Villager] = []
		for v: Villager in _selected_units:
			if v.go_build(b):
				builders.append(v)
		if not builders.is_empty():
			_order_reply("ordre_construction", builders)
			return
	# une reprise de fondations payée : les artisans s'y mettent (#55)
	if b != null and b.refound_pending():
		var refounders: Array[Villager] = []
		for v: Villager in _selected_units:
			if v.go_build(b):
				refounders.append(v)
		if not refounders.is_empty():
			_order_reply("ordre_construction", refounders)
			return
	# un bâtiment abîmé : on le répare (#45) ; ceux qui portent quelque
	# chose le déposent en arrivant au Town Center
	if b != null and b.can_be_repaired():
		var repairers: Array[Villager] = []
		for v: Villager in _selected_units:
			if v.go_repair(b):
				repairers.append(v)
		if not repairers.is_empty():
			_order_reply("ordre_reparation", repairers)
			return
	if b != null and b == _town_center:
		var others: Array[Villager] = []
		var carriers: Array[Villager] = []
		for v: Villager in _selected_units:
			if v.deposit_at(_town_center.get_deposit_position()):
				carriers.append(v)
			else:
				others.append(v)
		if not carriers.is_empty():
			if not others.is_empty():
				_handle_move(world_pos, others)
			_order_reply("ordre_depot", carriers)
			return
	# un bâtiment usé : on l'entretient (#55)
	if b != null and b.needs_upkeep():
		var keepers: Array[Villager] = []
		for v: Villager in _selected_units:
			if v.go_maintain(b):
				keepers.append(v)
		if not keepers.is_empty():
			_order_reply("ordre_entretien", keepers)
			return
	if _handle_move(world_pos):
		_order_reply("ordre_deplacement", _selected_units)

func _handle_tap(world_pos: Vector2) -> void:
	if _selected_units.is_empty():
		_handle_select(world_pos)
		return
	# Tap sur un villageois sélectionné, s'il est l'objet de devant : désélection.
	var touched: Villager = null
	for v: Villager in _selected_units:
		if v.hit_test(world_pos) and (touched == null or v.position.y > touched.position.y):
			touched = v
	if touched != null and not _is_hidden_at(touched, world_pos):
		_deselect_all()
		return
	_handle_right_action(world_pos)

## Vrai si une ressource ou le Town Center est dessiné devant le villageois à
## cet endroit : le tap vise alors cet objet, pas le villageois.
func _is_hidden_at(v: Villager, world_pos: Vector2) -> bool:
	var res: ResourceNode = _find_resource_at(world_pos)
	if res != null and res.position.y > v.position.y:
		return true
	return _cover_y(world_pos) > v.position.y

## Sélection au clic : l'objet le plus en avant à l'écran sous le point
## (villageois ou Town Center) ; un clic dans le vide désélectionne tout.
## Un nouveau clic au même endroit passe au villageois suivant de la pile.
func _handle_select(world_pos: Vector2) -> void:
	var stack: Array[Villager] = _villagers_at(world_pos)
	var picked: Villager = null
	if not stack.is_empty():
		picked = stack[0]
		if _selected_units.size() == 1 and world_pos.distance_to(_last_select_pos) <= CYCLE_RADIUS:
			var i: int = stack.find(_selected_units[0])
			if i >= 0:
				picked = stack[(i + 1) % stack.size()]
	_last_select_pos = world_pos
	_deselect_all()
	if picked != null:
		picked.set_selected(true)
		# un clic sur lui : il dit comment il va (#83)
		speak(picked, "etat", {}, picked.how_i_feel())
		return
	_select_building(_building_at(world_pos))

## Personnage hostile au joueur sous le point, le plus en avant ; ceux que
## le Town Center cache à cet endroit sont exclus.
func _hostile_unit_at(world_pos: Vector2) -> Unit:
	var hidden_below: float = _cover_y(world_pos)
	var picked: Unit = null
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		var u := node as Unit
		if u == null or u.faction == Unit.Faction.PLAYER or not u.is_targetable():
			continue
		if u.hit_test(world_pos) and u.position.y > hidden_below \
				and (picked == null or u.position.y > picked.position.y):
			picked = u
	return picked

## Villageois visibles sous le point, du plus en avant au plus en arrière.
## Ceux que le Town Center cache à cet endroit sont exclus.
func _villagers_at(world_pos: Vector2) -> Array[Villager]:
	var hidden_below: float = _cover_y(world_pos)
	var stack: Array[Villager] = []
	for v: Villager in _villagers:
		if v.hit_test(world_pos) and v.position.y > hidden_below:
			stack.append(v)
	stack.sort_custom(func(a: Villager, b: Villager) -> bool: return a.position.y > b.position.y)
	return stack

## Appui long sur une pile : la sélectionne toute. Faux s'il n'y a personne.
func _select_stack_at(world_pos: Vector2) -> bool:
	var stack: Array[Villager] = _villagers_at(world_pos)
	if stack.is_empty():
		return false
	_deselect_all()
	for v: Villager in stack:
		v.set_selected(true)
	return true

## Double-clic sur un villageois : sélectionne tous les villageois visibles à
## l'écran. Faux si le double-clic ne touche aucun villageois.
func _select_all_visible_from(world_pos: Vector2) -> bool:
	if _villagers_at(world_pos).is_empty():
		return false
	var view: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	_deselect_all()
	for v: Villager in _villagers:
		if view.has_point(v.position):
			v.set_selected(true)
	return true

## Déplacement de groupe vers la tuile visée (par défaut : la sélection).
## Renvoie faux si l'ordre est ignoré (hors de la carte).
func _handle_move(world_pos: Vector2, units: Array[Villager] = _selected_units) -> bool:
	if units.is_empty():
		return false
	var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(world_pos))
	if not IsoUtils.in_bounds(tile, Vector2i(MAP_W, MAP_H)):
		return false
	var base: Vector2 = _tile_to_screen(tile.x, tile.y)
	var places: Array[Vector2] = _arrival_places(base, units)
	for i in range(units.size()):
		units[i].move_to(places[i])
	return true

## Places d'arrivée d'un ordre de groupe : celles de GROUP_OFFSETS, puis un
## quadrillage d'un corps de pas, en évitant les personnages déjà arrêtés à
## cet endroit (hors du groupe) et l'emprise du Town Center.
func _arrival_places(base: Vector2, units: Array[Villager]) -> Array[Vector2]:
	var offsets: Array[Vector2] = GROUP_OFFSETS.duplicate()
	var grid: Array[Vector2] = []
	for a in range(-3, 4):
		for b in range(-3, 4):
			var o: Vector2 = Vector2(a, b) * Villager.PERSONAL_SPACE
			if not offsets.has(o):
				grid.append(o)
	grid.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.length_squared() < q.length_squared())
	offsets.append_array(grid)
	var free: Array[Vector2] = []
	var taken: Array[Vector2] = []
	for o: Vector2 in offsets:
		var p: Vector2 = base + o
		var ok: bool = true
		for b: Building in _buildings:
			if Villager._diamond_norm(p - b.position, b.get_footprint_half() + Villager.BODY_HALF) < 1.0:
				ok = false
		for v: Villager in _villagers:
			if ok and not units.has(v) and v.is_settled() \
					and Villager._diamond_norm(p - v.position, Villager.PERSONAL_SPACE) < 1.0:
				ok = false
		(free if ok else taken).append(p)
	free.append_array(taken)  # en dernier recours, des places occupées
	return free.slice(0, units.size())

## Ressource exploitable sous le point, la plus en avant à l'écran. Une
## ressource cachée derrière le Town Center à cet endroit n'est pas visée.
func _find_resource_at(world_pos: Vector2) -> ResourceNode:
	var picked: ResourceNode = null
	for node: ResourceNode in _resource_nodes:
		if is_instance_valid(node) and node.contains_point(world_pos) \
				and (picked == null or node.position.y > picked.position.y):
			picked = node
	if picked != null and _cover_y(world_pos) > picked.position.y:
		return null
	return picked

## Souche ou mine vide sous le point (sa tuile au sol), sauf si le Town
## Center est dessiné devant.
func _depleted_resource_at(world_pos: Vector2) -> ResourceNode:
	var picked: ResourceNode = null
	for child: Node in _units_container.get_children():
		var node := child as ResourceNode
		if node != null and node.is_depleted_at(world_pos) \
				and (picked == null or node.position.y > picked.position.y):
			picked = node
	if picked != null and _cover_y(world_pos) > picked.position.y:
		return null
	return picked

## Bâtiment sous le point, le plus en avant à l'écran, ou null.
func _building_at(world_pos: Vector2) -> Building:
	var picked: Building = null
	for b: Building in _buildings:
		if is_instance_valid(b) and b.contains_point(world_pos) \
				and (picked == null or b.position.y > picked.position.y):
			picked = b
	return picked

## Profondeur du bâtiment le plus en avant sous le point (-INF s'il n'y en a
## pas) : ce qui est dessiné derrière lui, à cet endroit, est caché.
func _cover_y(world_pos: Vector2) -> float:
	var b: Building = _building_at(world_pos)
	return b.position.y if b != null else -INF

# -------------------------------------------------------------------------------
# Coordonnées
# -------------------------------------------------------------------------------
func _tile_to_screen(tx: int, ty: int) -> Vector2:
	return IsoUtils.tile_to_screen(float(tx), float(ty))

func _screen_to_world(viewport_pos: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * viewport_pos
