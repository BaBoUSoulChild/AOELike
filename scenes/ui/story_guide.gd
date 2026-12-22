extends Tutorial

class_name StoryGuide

## Le guide du mode Histoire (demande du PO du 22/12) : les missions l'une
## après l'autre, dans le cadre du tutoriel, avec sa flèche. Il ajoute
## « Montrer », qui ramène la vue sur le but, et « Prendre l'armée ».
## Textes et réglages : resources/histoire.cfg. Une mission passée laisse de
## quoi faire la suivante (l'or et le métal qu'il faut).

const TECHNIQUE: String = "forge_metal"
## Secondes entre le début de la mission et les signes dans le ciel, le temps
## que la vue arrive ; puis, après la pluie, pour voir les cratères.
const SKY_DELAY: float = 3.0
const SKY_REST: float = 6.0
## La vue prend du recul pour embrasser la forêt, puis revient sur le métal.
const SKY_ZOOM: float = 0.5
const ZOOM_RATE: float = 2.5
## Les arbres tombent aussi à tant de tuiles autour du métal, pour le voir.
const CLEARING: float = 3.0
## Secondes pour regarder la ville avant que la flèche emmène la vue au port.
const WELCOME: float = 7.0
## Le métal de la mission tombe à tant de tuiles au plus du centre.
const METAL_TILES: float = 12.0
## La mine d'or du village : à tant de tuiles au plus de son milieu.
const MINE_TILES: float = 6.0
## La vue reste sur l'ordre donné avant de partir vers la mission suivante.
const LINGER: float = 2.5
## La place à dégager à l'image autour du métal, en pixels : on voit le gisement
## et ceux qui l'exploitent.
const OPEN_VIEW: Vector2 = Vector2(320.0, 200.0)
## Secondes pour voir tomber le dernier bâtiment avant l'écran de fin.
const VICTORY_REST: float = 3.0
## La vue rejoint l'armée d'un glissement si elle en est à plus de tant de
## pixels, puis la suit.
const FAR: float = 400.0
const FOLLOW_RATE: float = 1.5
## Ce que raconte quand même le narrateur.
const TALES: Array[String] = ["victoire", "decouverte"]

var show_button: Button
var army_button: Button
## Une partie reprise : muet jusqu'à la mission enregistrée (resume).
var waiting: bool = false
var _boat: FishingBoat = null
## Ceux qui minaient déjà l'or avant la mission.
var _miners: Array[Human] = []
## La sélection pour qui les panneaux ont été réduits.
var _folded_for: Array = []
## La pluie de la mission : 0 à venir, 1 en route, 2 finie.
var _sky: int = 0
var _sky_time: float = 0.0
## Le temps qui reste avant que la vue parte vers la mission.
var _glide_wait: float = 0.0
## La marche de l'armée : en cours, suivie par la vue, l'attente avant de la
## suivre et la dernière place posée.
var _marching: bool = false
var _following: bool = false
var _march_wait: float = 0.0
var _march_last: Vector2 = Vector2.INF
## Depuis combien de secondes la ville ennemie est tombée.
var _fallen: float = 0.0
## Le zoom visé (0 : aucun) et le dernier posé.
var _zoom_to: float = 0.0
var _zoom_last: float = 0.0
## Le zoom d'avant les météorites, où la vue revient ensuite.
var _zoom_home: float = 0.0
## Le temps qui reste avant que la flèche se montre.
var _hold: float = 0.0

func texts() -> ConfigFile:
	return StoryVillage.cfg()

func tale_prefix() -> String:
	return "histoire_"

func lets_tell(event: String) -> bool:
	return not waiting and (super.lets_tell(event) or event in TALES)

func _ready() -> void:
	super._ready()
	quit_button.text = "Quitter l'histoire"
	skip_button.text = "Passer"
	skip_button.tooltip_text = "Passer cette mission"
	show_button = _add_button("Montrer", "Ramener la vue sur le but de la mission", show_goal)
	army_button = _add_button("Prendre l'armée", "Sélectionner tous vos soldats, archers et chevaliers", _take_army)

func _add_button(text: String, tip: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	Charte.style_hud_button(b)
	b.pressed.connect(action)
	_buttons.add_child(b)
	_buttons.move_child(b, 0)
	return b

## Une partie reprise : à la même mission ; -1 : l'histoire était quittée.
func resume(i: int) -> void:
	waiting = false
	if i < 0 or i >= steps.size():
		active = false
		visible = false
		pointer.clear()
		game.push_toasts_below(-1.0)
		_release_toasts()
		return
	index = i
	_enter_step()

func _enter_step() -> void:
	show_button.visible = true
	army_button.visible = current() == "assaut"
	# la flèche passe devant le panneau des recherches
	pointer.z_index = 1 if current() == "recherche" else 0
	_hold = 0.0
	_glide_wait = 0.0
	match current():
		"peche":
			_hold = WELCOME
			_boat = null
			for b: Boat in game.marine.boats:
				if b is FishingBoat and b.has_crew() and (b as FishingBoat).job == FishingBoat.Job.NONE:
					_boat = b
					break
		"or":
			_miners = _gold_miners()
		"meteorite":
			_sky = 2 if _vein() != null else 0
			_sky_time = LINGER + SKY_DELAY
			_glide_wait = LINGER
		"metal":
			_zoom_to = _zoom_home
			_zoom_home = 0.0
			if _vein() == null and game._metal < _metal_wanted():
				game._drop_metal(_impact(), game.map_rng("histoire"))
			_open_way()
		"recherche":
			_glide_wait = LINGER
			_provide(Techniques.cost(TECHNIQUE))
	super._enter_step()
	# les boutons de la mission changent la largeur du cadre ; sa hauteur suit,
	# une fois le texte replié à cette largeur
	for i in 2:
		await get_tree().process_frame
	_panel.reset_size()

func next() -> void:
	if current() == "recherche" and game.research_panel != null:
		game.research_panel.close_panel()
	super.next()

func skip() -> void:
	# la recherche passée est faite : la suite de l'histoire en parle
	if current() == "recherche" and not Techniques.is_known(TECHNIQUE):
		Techniques.discover(TECHNIQUE)
	super.skip()

func _process(delta: float) -> void:
	if game != null and not game.get_tree().paused:
		_hold = maxf(0.0, _hold - delta)
		_run_zoom(delta)
		_run_march(delta)
		_fallen = _fallen + delta if game.enemy_camp.finished else 0.0
		_clear_view()
		if active and _glide_wait > 0.0:
			_glide_wait -= delta
			if _glide_wait <= 0.0:
				_travel()
		if active and current() == "meteorite":
			_run_sky(delta)
	super._process(delta)

## Un villageois choisi pour aller chercher l'or ou le métal : sa fiche et le
## menu « Construire » se réduisent d'eux-mêmes, on voit où l'envoyer. Son ▸
## les rouvre.
func _clear_view() -> void:
	var picked: Array = game._selected_units.duplicate() if active and current() in ["or", "metal"] else []
	if picked == _folded_for:
		return
	_folded_for = picked
	if not picked.is_empty():
		game.fold_panels()

## Complète les réserves pour payer ce prix.
func _provide(cost: Dictionary) -> void:
	for res: String in cost:
		var lack: int = int(cost[res]) - int(game.stock(res))
		if lack > 0:
			game._add_stock(res, lack)
	game._update_resource_label()

# --- Le ciel ----------------------------------------------------------------------
func _impact() -> Vector2:
	var t: Vector2i = StoryVillage.meteor_tile()
	return IsoUtils.tile_to_screen(t.x, t.y)

func _run_sky(delta: float) -> void:
	_sky_time -= delta
	if _sky_time > 0.0:
		return
	if _sky == 0:
		_sky = 1
		game.apocalypses.trigger("meteores", true, int(texts().get_value("carte", "force", 2)), _impact())
	elif _sky == 1 and _vein() != null and game.get_showers().is_empty():
		_sky = 2
		_sky_time = SKY_REST
		_open_way()
		game.glide_camera(_vein().position)
		_zoom_to = 1.0

## La vue part vers la mission.
func _travel() -> void:
	game._deselect_all()
	if current() == "meteorite":
		_zoom_home = game._camera.zoom.x
		_zoom_to = SKY_ZOOM
	show_goal()

## L'armée partie, la vue l'accompagne jusqu'à la ville ennemie, tant que le
## joueur ne la reprend pas.
func _run_march(delta: float) -> void:
	var marching: bool = active and current() == "assaut" and _is_marching()
	if marching != _marching:
		_marching = marching
		_march_wait = LINGER
		_march_last = Vector2.INF
		_following = marching
	if not _following or game.is_gliding():
		return
	_march_wait -= delta
	if _march_wait > 0.0:
		return
	var cam: Camera2D = game._camera
	if cam.call("is_held") or (_march_last != Vector2.INF and not cam.position.is_equal_approx(_march_last)):
		_following = false
		return
	var goal: Vector2 = game.clamp_camera(_vanguard())
	if _march_last == Vector2.INF and cam.position.distance_to(goal) > FAR:
		game.glide_camera(goal)
		_march_wait = 0.0
		_march_last = goal
		return
	cam.position = cam.position.lerp(goal, 1.0 - exp(-FOLLOW_RATE * delta))
	_march_last = cam.position

## Le milieu des cinq combattants en ordre d'attaque les plus près du but.
func _vanguard() -> Vector2:
	var goal: Building = _next_producer()
	var men: Array[Human] = _attackers()
	if goal == null or men.is_empty():
		return game._camera.position
	men.sort_custom(func(a: Human, b: Human) -> bool:
		return a.position.distance_squared_to(goal.position) < b.position.distance_squared_to(goal.position))
	var sum: Vector2 = Vector2.ZERO
	var front: Array[Human] = men.slice(0, 5)
	for h: Human in front:
		sum += h.position
	return sum / front.size()

func _attackers() -> Array[Human]:
	return game._villagers.filter(func(h: Human) -> bool:
		return h.get_siege_target() != null or h.get_attack_target() != null)

## La vue recule ou se rapproche en douceur, tant que le joueur n'y touche pas.
func _run_zoom(delta: float) -> void:
	if _zoom_to <= 0.0:
		return
	var z: float = game._camera.zoom.x
	if game.is_zooming_on() or (_zoom_last > 0.0 and not is_equal_approx(z, _zoom_last)):
		_zoom_to = 0.0
		_zoom_last = 0.0
		return
	z = lerpf(z, _zoom_to, 1.0 - exp(-ZOOM_RATE * delta))
	if absf(z - _zoom_to) < 0.005:
		z = _zoom_to
	game._camera.zoom = Vector2(z, z)
	_zoom_last = z
	if z == _zoom_to:
		_zoom_to = 0.0
		_zoom_last = 0.0

func _metal_wanted() -> int:
	return int(texts().get_value("general", "metal", 20))

## Le métal tombé dans la forêt : le gisement le plus proche du village.
func _vein() -> ResourceNode:
	var best: ResourceNode = null
	var home: Vector2 = game._town_center.position
	for r: ResourceNode in game._resource_nodes:
		if not is_instance_valid(r) or r.is_depleted() or r.resource_type != ResourceNode.Type.METAL \
				or Boar.tile_distance(r.position, _impact()) > METAL_TILES:
			continue
		if best == null or r.position.distance_squared_to(home) < best.position.distance_squared_to(home):
			best = r
	return best

## Les arbres serrés pourraient enfermer le métal, et leur feuillage le
## cacher : tombent ceux qui barrent la ligne droite vers le village, ceux qui
## l'entourent et ceux dont le dessin le couvre.
func _open_way() -> void:
	var vein: ResourceNode = _vein()
	if vein == null:
		return
	var from: Vector2 = IsoUtils.screen_to_tile(vein.position)
	var to: Vector2 = IsoUtils.screen_to_tile(game._town_center.position)
	var view := Rect2(vein.position - OPEN_VIEW * Vector2(0.5, 0.6), OPEN_VIEW)
	for r: ResourceNode in game._resource_nodes.duplicate():
		if not r.is_tree() or r.is_depleted():
			continue
		var t: Vector2 = IsoUtils.screen_to_tile(r.position)
		if t.distance_to(Geometry2D.get_closest_point_to_segment(t, from, to)) < 1.1 \
				or t.distance_to(from) < CLEARING \
				or (r.position.y > vein.position.y and _drawn_rect(r).intersects(view)):
			r.topple()

## La place du dessin d'un arbre, sur la carte.
func _drawn_rect(r: ResourceNode) -> Rect2:
	var sprite: Sprite2D = r._sprite
	if sprite == null or sprite.texture == null:
		return Rect2(r.position, Vector2.ZERO)
	return Transform2D(0.0, r.position) * (sprite.transform * sprite.get_rect())

# --- Les missions : faites ? ----------------------------------------------------------
func missing(_id: String) -> Dictionary:
	return {}

func site_progress(_id: String) -> int:
	return -1

func progress_note(id: String) -> String:
	var note: String = str(texts().get_value(id, "suivi", ""))
	match id:
		"metal":
			return note.replace("{nombre}", str(mini(game._metal, _metal_wanted()))).replace("{total}", str(_metal_wanted()))
		"recherche":
			if Techniques.current != TECHNIQUE:
				return ""
			return note.replace("{nombre}", str(floori(Techniques.ratio() * 100.0)))
		"assaut":
			return note.replace("{nombre}", str(game.enemy_camp.producers_left()))
	return note

## L'or de la mine du village, pas un rocher perdu plus loin.
func _in_mine(r: ResourceNode) -> bool:
	var at: Array = texts().get_value("carte", "mine", [0, 0])
	return r.resource_type == ResourceNode.Type.GOLD \
		and IsoUtils.screen_to_tile(r.position).distance_to(Vector2(float(at[0]), float(at[1]))) < MINE_TILES

func _gold_miners() -> Array[Human]:
	var out: Array[Human] = []
	for h: Human in game._villagers:
		var r: ResourceNode = h._target_resource
		if r != null and is_instance_valid(r) and r.resource_type == ResourceNode.Type.GOLD:
			out.append(h)
	return out

func is_step_done(id: String) -> bool:
	match id:
		"peche":
			return _boat == null or not is_instance_valid(_boat) or _boat.job == FishingBoat.Job.FISHING
		"or":
			return _gold_miners().any(func(h: Human) -> bool: return not _miners.has(h))
		"meteorite":
			return _sky == 2 and _sky_time <= 0.0
		"metal":
			return game._metal >= _metal_wanted()
		"recherche":
			return Techniques.is_known(TECHNIQUE)
		"assaut":
			return game.enemy_camp.finished and _fallen >= VICTORY_REST
	return false

# --- Ce qu'il faut toucher ------------------------------------------------------------
func target() -> Variant:
	var selected: Array = game._selected_units
	if _hold > 0.0:
		return null
	match current():
		"peche":
			if _boat == null:
				return null
			return _boat if not game.marine.selected.has(_boat) else game.marine.nearest_shoal(_boat.position, INF)
		"or":
			return _resource_target(selected, _in_mine)
		"meteorite":
			return _vein() if _sky == 2 else null
		"metal":
			return _a_villager() if selected.is_empty() else _vein()
		"recherche":
			return _research_target()
		"assaut":
			var goal: Building = _next_producer()
			if goal == null or _is_marching():
				return null
			return goal if not selected.is_empty() else army_button
	return null

## Un volontaire d'abord : la vue va le chercher s'il est hors de l'écran,
## plutôt que de montrer un récolteur déjà au travail.
func _a_villager() -> Human:
	var idle: Array[Human] = game.idle_villagers()
	idle = idle.filter(func(h: Human) -> bool: return h.class_id == "villageois" and h.can_be_picked())
	if idle.is_empty():
		return super._a_villager()
	for h: Human in idle:
		if _can_point_at(h):
			return h
	return idle[0]

func _research_target() -> Variant:
	if Techniques.current == TECHNIQUE:
		return null
	var panel: ResearchPanel = game.research_panel
	if panel.visible:
		var b: Button = panel.get_button(TECHNIQUE)
		var p: Node = b.get_parent()
		while p != null and not p is ScrollContainer:
			p = p.get_parent()
		if p != null:
			(p as ScrollContainer).ensure_control_visible(b)
		return b
	var libs: Array[Library] = game.libraries()
	if libs.is_empty():
		return null
	return game._building_panel.get_research_button() if game._selected_building == libs[0] else libs[0]

func _next_producer() -> Building:
	for b: Building in game.enemy_camp.producers:
		if is_instance_valid(b) and not b.is_ruined():
			return b
	return null

## L'armée est en route vers la ville ennemie, ou s'y bat.
func _is_marching() -> bool:
	return _attackers().size() >= 3

func _take_army() -> void:
	game.select_army()
	show_goal()

## « Montrer » : la vue va sur le but de la mission.
func show_goal() -> void:
	_hold = 0.0
	var goal: Node2D = null
	match current():
		"peche":
			goal = _boat
		"or":
			goal = _a_villager() if game._selected_units.is_empty() else _pick_resource(game._selected_units, _in_mine)
		"metal":
			goal = _vein()
		"recherche":
			goal = game.libraries()[0] if not game.libraries().is_empty() else null
		"assaut":
			goal = _next_producer()
	if current() == "meteorite":
		game.glide_camera(_impact())
	elif goal != null:
		game.glide_camera(goal.position)
