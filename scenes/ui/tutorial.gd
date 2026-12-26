extends Control

class_name Tutorial

## Le tutoriel « Apprendre à jouer » (#149) : six étapes, chacune validée
## toute seule dès que l'action est faite (cueillir des baies, produire un
## villageois, couper du bois, bâtir une maison, bâtir une caserne, former un
## soldat). Un cadre en haut de l'écran donne la consigne et la progression
## (« 3 / 6 ») ; une flèche montre ce qu'il faut toucher sur la carte, un
## cadre doré le bouton à cliquer. On peut passer une étape ou quitter le
## tutoriel à tout moment. Pendant le tutoriel, le narrateur ne parle que de
## l'étape en cours (Game.narrate). Textes et réglages : resources/tutoriel.cfg.

signal step_done(index: int)
signal finished
signal quit

const PATH: String = "res://resources/tutoriel.cfg"
## En haut à droite, sous l'horloge : la fiche et le menu « Construire »
## prennent la gauche de l'écran (recette du sprint 17). Les toasts passent
## dessous.
const WIDTH: float = 380.0
const TOP: float = 84.0
const MARGIN: float = 8.0
## Les étapes sont revues tous les combien, en secondes.
const CHECK_EVERY: float = 0.25
const GOLD: Color = Charte.OR

static var _cfg: ConfigFile = null

var game: Node2D = null
var steps: Array[String] = []
var index: int = 0
var active: bool = false
var touch: bool = false
var _check_timer: float = 0.0
## Au départ de l'étape « villageois » : les recrues déjà comptées.
var _recruits_at_start: int = 0

var _panel: PanelContainer
var _progress: Label
var _title: Label
var _text: Label
var skip_button: Button
var quit_button: Button
## La flèche au-dessus de la cible sur la carte, et le cadre autour d'un bouton.
var pointer: TutorialPointer
## Ce qui manque pour payer l'étape en cours, tel qu'affiché dans la consigne.
var _shortfall: Dictionary = {}
var _shown_note: String = ""
## La rangée des boutons, en bas du cadre.
var _buttons: HBoxContainer
## Les objets sur lesquels le tutoriel a déjà centré la vue pendant cette
## étape : une fois chacun, pas plus.
var _framed: Array[Node2D] = []
## La dernière ressource montrée par la flèche (baies, arbre).
var _last_resource: Object = null
## Où la vue a été posée la dernière fois, et combien de fois elle a été
## reposée pour le même objet.
var _framed_cam: Vector2 = Vector2.INF
var _reframes: int = 0
const MAX_REFRAMES: int = 2

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		if _cfg.load(PATH) != OK:
			push_error("Tutoriel illisible (%s)" % PATH)
	return _cfg

## Les textes et l'ordre des étapes de ce guide. Le mode Histoire (StoryGuide)
## donne les siens.
func texts() -> ConfigFile:
	return cfg()

## Le début du nom des récits du narrateur, un par étape.
func tale_prefix() -> String:
	return "tutoriel_"

## Le narrateur peut-il raconter cet événement pendant le guide ?
func lets_tell(event: String) -> bool:
	return event.begins_with(tale_prefix())

## Une ligne de plus sous la consigne : où en est l'étape ; vide : rien.
func progress_note(_id: String) -> String:
	return ""

static func step_ids() -> Array[String]:
	var out: Array[String] = []
	for s: Variant in cfg().get_value("general", "etapes", []):
		out.append(str(s))
	return out

static func bonus_gold() -> int:
	return int(cfg().get_value("general", "or", 0))

## Bois ajouté aux réserves du départ (#169) : la maison et la caserne sans
## attendre, même si le bûcheron part bâtir.
static func bonus_wood() -> int:
	return int(cfg().get_value("general", "bois", 0))

## Le travail des bâtisseurs est multiplié d'autant pendant le tutoriel
## (#169) : pas de longue attente devant un chantier.
static func build_factor() -> float:
	return maxf(1.0, float(cfg().get_value("general", "chantier", 1.0)))

static func title_of(id: String) -> String:
	return str(cfg().get_value(id, "titre", id))

func step_title(id: String) -> String:
	return str(texts().get_value(id, "titre", id))

## La consigne de l'étape en ce moment.
func instruction_text(id: String) -> String:
	return str(texts().get_value(id, "doigt" if touch else "souris", ""))

static func instruction(id: String, on_touch: bool) -> String:
	return str(cfg().get_value(id, "doigt" if on_touch else "souris", ""))

func _ready() -> void:
	# il se cache, sans compter les étapes, pendant la pause et la lecture
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	pointer = TutorialPointer.new()
	add_child(pointer)
	_panel = PanelContainer.new()
	# la charte (§ 12.7) : il reste sur la carte pendant qu'on joue, donc en
	# voile prune, bordé d'or comme le narrateur
	var style: StyleBoxFlat = Charte.veil_box(GOLD, 0.92, 10)
	style.set_border_width_all(2)
	style.set_content_margin_all(12.0)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)
	# la flèche par-dessus le cadre : sa queue peut le chevaucher
	move_child(pointer, -1)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_panel.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	box.add_child(head)
	_progress = Label.new()
	Charte.style_text(_progress, 15, GOLD, true)
	head.add_child(_progress)
	_title = Label.new()
	Charte.style_text(_title, 18, Charte.OR_CLAIR, true)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = WIDTH - 24.0
	_text.add_theme_font_size_override("font_size", 15)
	box.add_child(_text)
	var buttons := HBoxContainer.new()
	_buttons = buttons
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)
	skip_button = Button.new()
	skip_button.text = "Passer l'étape"
	skip_button.focus_mode = Control.FOCUS_NONE
	Charte.style_hud_button(skip_button)
	skip_button.pressed.connect(skip)
	buttons.add_child(skip_button)
	quit_button = Button.new()
	quit_button.text = "Quitter le tutoriel"
	quit_button.focus_mode = Control.FOCUS_NONE
	Charte.style_hud_button(quit_button)
	quit_button.pressed.connect(stop)
	buttons.add_child(quit_button)
	visible = false

## Lance le tutoriel sur cette partie.
func start(g: Node2D) -> void:
	game = g
	steps.clear()
	for s: Variant in texts().get_value("general", "etapes", []):
		steps.append(str(s))
	index = 0
	active = true
	visible = true
	_enter_step()

func current() -> String:
	return steps[index] if active and index < steps.size() else ""

func _enter_step() -> void:
	_framed.clear()
	_last_resource = null
	_recruits_at_start = int(game.tally["recrues"])
	_refresh_text()
	game.narrate(tale_prefix() + current())

func _refresh_text() -> void:
	if not active:
		return
	var id: String = current()
	_progress.text = "%d / %d" % [index + 1, steps.size()]
	_title.text = step_title(id)
	var text: String = instruction_text(id)
	_shortfall = missing(id)
	if not _shortfall.is_empty():
		text += "\n" + str(cfg().get_value("general", "manque", "")).replace("{manque}", Costs.text(_shortfall))
	_shown_progress = site_progress(id)
	if _shown_progress >= 0:
		text += "\n" + str(cfg().get_value("general", "avancement", "Chantier : {pourcent} %")).replace(
			"{pourcent}", str(_shown_progress))
	_shown_note = progress_note(id)
	if _shown_note != "":
		text += "\n" + _shown_note
	_text.text = Encyclopedia.french_spacing(text)
	_place_panel()

## Le cadre à sa taille, en haut à droite, et les toasts dessous.
func _place_panel() -> void:
	_panel.reset_size()
	var view: Vector2 = get_viewport_rect().size
	var top: float = TOP
	var clock: Variant = game.get("_clock_display")
	if clock != null:
		top = maxf(top, (clock as Control).get_global_rect().end.y + 6.0)
	_panel.position = Vector2(view.x - _panel.size.x - MARGIN, top)
	if game.has_method("push_toasts_below"):
		game.push_toasts_below(_panel.position.y + _panel.size.y + 4.0)

## L'étape suivante : le tutoriel se termine après la sixième.
func next() -> void:
	if not active:
		return
	step_done.emit(index)
	index += 1
	if index >= steps.size():
		visible = false
		pointer.clear()
		game.push_toasts_below(-1.0)
		_release_toasts()
		# encore actif pendant la fin : le narrateur ne parle que du tutoriel
		finished.emit()
		active = false
		return
	_enter_step()

## « Passer l'étape ».
func skip() -> void:
	next()

## « Quitter le tutoriel » : la partie continue, sans guide.
func stop() -> void:
	if not active:
		return
	active = false
	visible = false
	pointer.clear()
	game.push_toasts_below(-1.0)
	_release_toasts()
	quit.emit()

func set_touch(on: bool) -> void:
	if touch != on:
		touch = on
		_refresh_text()

## Un panneau ouvert par-dessus le jeu : le tutoriel s'efface derrière lui.
## Ce qui manque aux réserves pour payer ce que l'étape demande (la maison,
## la caserne, le soldat), ou {} : une caserne de 225 bois quand il en reste
## 170, le bouton est grisé et il faut le dire (recette du sprint 17).
func missing(id: String) -> Dictionary:
	var cost: Dictionary = {}
	match id:
		"maison", "caserne":
			if _site(id) != null or _finished(id) != null:
				return {}
			cost = BuildingCatalog.cost(id, "bois")
		"soldat":
			cost = UnitStats.production_cost("soldat")
	var out: Dictionary = {}
	for res: String in cost:
		var lack: int = int(cost[res]) - int(game.stock(res))
		if lack > 0:
			out[res] = lack
	return out

func _covered() -> bool:
	for p: Variant in [game.get("_encyclopedia"), game.get("_chronicle"), game.get("_game_menu"), game.get("_end_screen")]:
		if p != null and (p as Control).visible:
			return true
	return false

func _process(delta: float) -> void:
	if not active or game == null:
		return
	visible = not _covered()
	if game.get_tree().paused:
		pointer.clear()
		return
	set_touch(bool(game.get("_touch_mode")))
	_check_timer -= delta
	if _check_timer <= 0.0:
		_check_timer = CHECK_EVERY
		if missing(current()) != _shortfall or site_progress(current()) != _shown_progress \
				or progress_note(current()) != _shown_note:
			_refresh_text()
		if is_step_done(current()):
			next()
			if not active:
				return
		_aim(true)
	else:
		_aim(false)
	_toasts_yield()

## Les toasts que traverse la flèche s'effacent pour la laisser voir (#170).
func _toasts_yield() -> void:
	var toasts: ToastStack = game.get("_toasts") as ToastStack
	if toasts == null:
		return
	if pointer.kind != TutorialPointer.Kind.WORLD or not visible:
		toasts.yield_rect = Rect2()
		return
	var half: float = TutorialPointer.arrow_size().x * 0.5
	toasts.yield_rect = Rect2(pointer.tip.x - half, pointer.tip.y - TutorialPointer.LENGTH, half * 2.0,
		TutorialPointer.LENGTH + 8.0)

## Fin du tutoriel : les toasts reprennent leur place et leur nombre.
func _release_toasts() -> void:
	var toasts: ToastStack = game.get("_toasts") as ToastStack
	if toasts != null:
		toasts.yield_rect = Rect2()
		toasts.max_visible = ToastStack.MAX_VISIBLE

# -------------------------------------------------------------------------------
# Les étapes : faites ?
# -------------------------------------------------------------------------------
## Vrai quand l'action de l'étape est faite (ou en train de se faire).
func is_step_done(id: String) -> bool:
	match id:
		"baies":
			return _someone_on(func(r: ResourceNode) -> bool: return r.berries)
		"villageois":
			return int(game.tally["recrues"]) > _recruits_at_start \
				or game._town_center.get_queue().has("villageois")
		"bois":
			return _someone_on(func(r: ResourceNode) -> bool: return r.resource_type == ResourceNode.Type.WOOD)
		"maison":
			return _finished("maison") != null
		"caserne":
			return _finished("caserne") != null
		"soldat":
			for h: Human in game._villagers:
				if h.class_id == "soldat" and not h.is_dead():
					return true
			return false
	return false

## Un des villageois récolte (ou part récolter) une ressource de ce genre.
func _someone_on(kind: Callable) -> bool:
	for h: Human in game._villagers:
		var r: ResourceNode = h._target_resource
		if r != null and is_instance_valid(r) and not h.is_dead() and kind.call(r) \
				and h._state in [Unit.State.GOING_TO_RES, Unit.State.COLLECTING]:
			return true
	return false

## Un bâtiment de ce type terminé et debout, ou null.
func _finished(type_id: String) -> Building:
	for b: Building in game._buildings:
		if b.type_id == type_id and b.built and not b.is_ruined():
			return b
	return null

## Vrai si quelqu'un bâtit (ou part bâtir) ce chantier.
func _has_builders(site: Building) -> bool:
	for h: Human in game._villagers:
		if not h.is_dead() and h.get_build_target() == site:
			return true
	return false

## L'avancement du chantier de l'étape, en pour cent (#169), ou -1 s'il n'y
## en a pas : l'attente se voit dans la consigne.
var _shown_progress: int = -1

func site_progress(id: String) -> int:
	if id != "maison" and id != "caserne":
		return -1
	var b: Building = _site(id)
	return -1 if b == null else floori(b.progress() * 100.0)

## Un chantier de ce type en cours, ou null.
func _site(type_id: String) -> Building:
	for b: Building in game._buildings:
		if b.type_id == type_id and not b.built and not b.is_ruined():
			return b
	return null

# -------------------------------------------------------------------------------
# Ce qu'il faut toucher
# -------------------------------------------------------------------------------
## Ce que montre la flèche : revu 4 fois par seconde, ou tout de suite quand
## la sélection change ; chercher un arbre qu'on peut montrer coûte cher, pas
## à chaque image.
var _aimed: Variant = null
var _aim_key: Array = []

func _aim(refresh: bool) -> void:
	var units: Array = game._selected_units
	var key: Array = [index, units.size(), (units[0] as Object).get_instance_id() if not units.is_empty() else 0,
		game._selected_building.get_instance_id() if game._selected_building != null else 0,
		game._placing, game._selection_panel.collapsed]
	if refresh or key != _aim_key or (_aimed != null and not is_instance_valid(_aimed)):
		_aim_key = key
		_aimed = target()
	var t: Variant = _aimed
	if t is Control:
		pointer.point_ui(t)
	elif t is Node2D:
		pointer.point_world(game, t as Node2D)
		if t is Building and not _arrow_free():
			_aim_at_visible_wall(t as Building)
		# hors de l'écran ou sous l'interface : la vue se centre dessus, une
		# seule fois, puis la joueuse reste libre de la bouger (recette)
		# un panneau qui se pose après coup (le menu Construire à côté de la
		# fiche, #150) : la vue se recentre, tant que la joueuse ne l'a pas bougée
		var again: bool = _framed.has(t) and _framed_cam == game._camera.position and _reframes < MAX_REFRAMES
		# hors de l'écran, la flèche se pose au bord : ce n'est pas l'objet
		var hidden: bool = not _arrow_free() or (not t is Building and not _point_ok(TutorialPointer.tip_for(game, t as Node2D)))
		if hidden and (not _framed.has(t) or again):
			if again:
				_reframes += 1
			else:
				_framed.append(t as Node2D)
				_reframes = 0
			_bring_into_view(t as Node2D)
			_framed_cam = game.camera_goal()
			pointer.point_world(game, t as Node2D)
	else:
		pointer.clear()

## Ce que la joueuse doit toucher maintenant : un objet de la carte (Node2D),
## un bouton (Control), ou null (rien à montrer).
func target() -> Variant:
	var selected: Array = game._selected_units
	match current():
		"baies":
			return _resource_target(selected, func(r: ResourceNode) -> bool: return r.berries)
		"bois":
			return _resource_target(selected, func(r: ResourceNode) -> bool:
				return r.resource_type == ResourceNode.Type.WOOD and not r.berries)
		"villageois":
			if game._selected_building != game._town_center:
				return game._town_center
			return game._produce_button
		"maison", "caserne":
			var site: Building = _site(current())
			if site != null:
				return null if _has_builders(site) else site
			if game._placing != "":
				return null
			if selected.is_empty():
				return _a_villager()
			# trop cher pour l'instant : un arbre plutôt qu'un bouton grisé
			if _shortfall.has("bois"):
				return _resource_target(selected, func(r: ResourceNode) -> bool:
					return r.resource_type == ResourceNode.Type.WOOD and not r.berries)
			# au doigt, la fiche réduite après un ordre cache le menu : son ▸ le rouvre
			if game._selection_panel.collapsed:
				return game._selection_panel._fold
			var b: Button = game._build_menu.get_button(current())
			return b if b != null and b.is_visible_in_tree() else null
		"soldat":
			var barracks: Building = _finished("caserne")
			if barracks == null:
				return null
			if game._selected_building != barracks:
				return barracks
			var buttons: Array = game._product_buttons.get("soldat", [])
			return buttons[0] if not buttons.is_empty() else null
	return null

## La ressource de ce genre la plus proche du villageois sélectionné, de
## préférence à l'écran et pas sous l'interface (mini-carte, fiche, cadre du
## tutoriel, narrateur) : on doit pouvoir la toucher (recette du sprint 17).
func _resource_target(selected: Array, kind: Callable) -> Variant:
	if selected.is_empty():
		return _a_villager()
	# la flèche ne saute pas d'une ressource à l'autre pendant que la vue
	# glisse : celle qu'elle montre déjà reste la cible tant qu'on la voit,
	# ou tant que la vue se déplace pour la montrer
	var last := _last_resource as ResourceNode if is_instance_valid(_last_resource) else null
	if last != null and not last.is_depleted() and kind.call(last) and (_can_point_at(last) or _framed.has(last)):
		return last
	var found: Variant = _pick_resource(selected, kind)
	_last_resource = found as ResourceNode if found is ResourceNode else null
	return found

func _pick_resource(selected: Array, kind: Callable) -> Variant:
	var from: Vector2 = (selected[0] as Node2D).position
	var best: ResourceNode = null
	var best_seen: ResourceNode = null
	for r: ResourceNode in game._resource_nodes:
		if is_instance_valid(r) and not r.is_depleted() and kind.call(r):
			if best == null or from.distance_squared_to(r.position) < from.distance_squared_to(best.position):
				best = r
			if _can_point_at(r) and (best_seen == null
					or from.distance_squared_to(r.position) < from.distance_squared_to(best_seen.position)):
				best_seen = r
	if best_seen != null or best == null:
		return best_seen
	# aucune à l'écran : la plus proche que la vue peut montrer (une au bord
	# du pays resterait sous la mini-carte)
	var near: Array[ResourceNode] = []
	for r: ResourceNode in game._resource_nodes:
		if is_instance_valid(r) and not r.is_depleted() and kind.call(r):
			near.append(r)
	near.sort_custom(func(a: ResourceNode, b: ResourceNode) -> bool:
		return from.distance_squared_to(a.position) < from.distance_squared_to(b.position))
	for r: ResourceNode in near.slice(0, 8):
		if _framed.has(r) or (not _hidden_behind_tree(r) and _view_for(r) != null):
			return r
	return best

## Déplace la vue pour que cet objet et sa flèche tombent dans un coin libre
## de l'écran, le plus près possible du centre : le centre lui-même est
## souvent sous le menu Construire (recette du sprint 17).
func _bring_into_view(t: Node2D) -> void:
	var cam: Variant = _view_for(t)
	if cam != null:
		game.glide_camera(cam)

## Les points de l'écran, tous les 24 pixels, du centre vers les bords :
## gardés tant que l'écran garde sa taille.
var _spots_cache: Array[Vector2] = []
var _spots_view: Vector2 = Vector2.ZERO

func _spots() -> Array[Vector2]:
	var view: Vector2 = get_viewport_rect().size
	if view != _spots_view:
		_spots_view = view
		_spots_cache.clear()
		var y: float = 80.0
		while y < view.y:
			var x: float = 40.0
			while x < view.x:
				_spots_cache.append(Vector2(x, y))
				x += 24.0
			y += 24.0
		_spots_cache.sort_custom(func(a: Vector2, b: Vector2) -> bool:
			return a.distance_squared_to(view * 0.5) < b.distance_squared_to(view * 0.5))
	return _spots_cache

## La position de la caméra qui montre cet objet et sa flèche hors de
## l'interface, le plus près du centre de l'écran, ou null : un arbre au bord
## du pays ne peut pas toujours venir au milieu (la caméra s'arrête au bord).
func _view_for(t: Node2D) -> Variant:
	var canvas: Transform2D = game.get_viewport().get_canvas_transform()
	var zoom: float = canvas.get_scale().x
	var cam: Vector2 = game._camera.position
	# la pointe de la flèche, là où l'on clique ; le pied peut sortir de l'écran
	var tip: Vector2 = TutorialPointer.tip_for(game, t)
	for p: Vector2 in _spots():
		var to: Vector2 = game.clamp_camera(cam + (tip - p) / zoom)
		if _point_ok(tip - (to - cam) * zoom):
			return to
	return null

## Vrai si la flèche entière se voit, hors de l'interface.
func _arrow_free() -> bool:
	return _point_ok(pointer.tip)

## Vrai si une flèche dont la pointe est ici se voit : la pointe, là où l'on
## clique, hors de l'interface ; la flèche passe par-dessus les panneaux,
## le cadre du tutoriel compris.
func _point_ok(tip: Vector2) -> bool:
	return _free_on_screen(tip) and tip.y - TutorialPointer.LENGTH > 0.0

## Un bâtiment à moitié caché par l'interface (la Maison commune sous le menu
## Construire ou sous ce cadre) : la flèche sur un morceau de mur visible, le
## plus près possible du pied (recette du sprint 17). Rien de visible : la
## flèche reste où elle est, la consigne suffit.
func _aim_at_visible_wall(b: Building) -> void:
	var sprite: Sprite2D = b.get("_sprite") as Sprite2D
	if sprite == null or not is_instance_valid(sprite) or sprite.texture == null:
		return
	var canvas: Transform2D = game.get_viewport().get_canvas_transform()
	var r: Rect2 = canvas * (sprite.get_global_transform() * sprite.get_rect())
	var ideal: Vector2 = pointer.tip
	var best: Variant = null
	# le cœur du dessin, sans ses coins transparents
	var x0: float = r.position.x + r.size.x * 0.2
	var x1: float = r.end.x - r.size.x * 0.2
	var y0: float = r.position.y + r.size.y * 0.3
	var y1: float = r.end.y - r.size.y * 0.15
	var y: float = y0
	while y <= y1:
		var x: float = x0
		while x <= x1:
			var p := Vector2(x, y)
			if _point_ok(p) \
					and (best == null or p.distance_squared_to(ideal) < (best as Vector2).distance_squared_to(ideal)):
				best = p
			x += 20.0
		y += 20.0
	if best != null:
		pointer.tip = best

## Vrai si cet objet et sa flèche sont à l'écran, hors de l'interface : son
## pied, qu'on touche, et la flèche posée en haut de son dessin (un arbre au
## pied libre peut avoir la cime sous le narrateur).
func _can_point_at(node: Node2D) -> bool:
	return _point_ok(TutorialPointer.tip_for(game, node)) and not _hidden_behind_tree(node)

## Vrai si la pointe de la flèche tombe sur une autre ressource dessinée devant
## cet objet : un buisson caché par le feuillage d'un grand arbre (recette du
## sprint 17).
func _hidden_behind_tree(node: Node2D) -> bool:
	if not node is ResourceNode or ResourceNode.index == null:
		return false
	var at: Vector2 = game.get_viewport().get_canvas_transform().affine_inverse() * TutorialPointer.tip_for(game, node)
	at.y += TutorialPointer.GAP + 2.0
	for o: Variant in ResourceNode.index.near(node.position, 4.0):
		var r := o as ResourceNode
		if r == null or r == node or not is_instance_valid(r) or r.is_depleted() or r.position.y <= node.position.y:
			continue
		# un arbre derrière un arbre : on clique un arbre quand même
		var me := node as ResourceNode
		if r.berries == me.berries and r.resource_type == me.resource_type:
			continue
		var sprite: Sprite2D = r._sprite
		if sprite != null and sprite.visible and sprite.texture != null \
				and (sprite.get_global_transform() * TutorialPointer._drawn_rect(sprite)).has_point(at):
			return true
	return false

## Vrai si ce point de l'écran est visible, hors de l'interface. `covers` : à
## donner pour juger beaucoup de points d'affilée.
func _free_on_screen(p: Vector2, covers: Array[Rect2] = _covers()) -> bool:
	var view: Rect2 = get_viewport_rect().grow(-24.0)
	# sous le bandeau des ressources ou sous la barre d'aide, rien à toucher
	if not view.has_point(p) or p.y < 60.0 or p.y > get_viewport_rect().size.y - 60.0:
		return false
	for r: Rect2 in covers:
		if r.has_point(p):
			return false
	return true

## Ce que l'interface cache de l'écran en ce moment.
func _covers() -> Array[Rect2]:
	var out: Array[Rect2] = [_panel.get_global_rect().grow(16.0)]
	for key: String in ["_mini_map", "_selection_panel", "_building_panel", "_build_menu", "_narrator_box",
			"_place_confirm", "_place_cancel"]:
		var c: Variant = game.get(key)
		# la mini-carte rangée (touche M) garde son cadre, mais ne cache rien
		if c != null and (c as Object).has_method("is_shown") and not c.is_shown():
			continue
		if c != null and (c as Control).is_visible_in_tree():
			out.append((c as Control).get_global_rect().grow(16.0))
	# la fiche du bateau choisi
	var marine: Variant = game.get("marine")
	if marine != null and marine.panel != null and marine.panel.is_visible_in_tree():
		out.append(marine.panel.get_global_rect().grow(16.0))
	# les toasts du moment (« Étape réussie… »), à leur place finale : ils
	# glissent depuis la droite de l'écran
	var toasts: Variant = game.get("_toasts")
	if toasts != null:
		var right: float = (toasts as Control).get_global_rect().end.x
		for t: Node in (toasts as Node).get_children():
			var c := t as Control
			if c != null and c.is_visible_in_tree():
				out.append(Rect2(right - c.size.x, c.global_position.y, c.size.x, c.size.y).grow(8.0))
	# le bouton « Carte ▾ », posé hors du cadre de la mini-carte
	var mini: Variant = game.get("_mini_map")
	var toggle: Variant = (mini as Node).get("_toggle") if mini != null else null
	if toggle != null and (toggle as Control).is_visible_in_tree():
		out.append((toggle as Control).get_global_rect().grow(16.0))
	return out

## Un villageois à sélectionner : un inactif d'abord, et de préférence un
## qu'on voit, hors de l'interface.
func _a_villager() -> Human:
	var candidates: Array[Human] = []
	for h: Human in game.idle_villagers():
		candidates.append(h)
	for h: Human in game._villagers:
		if h.class_id == "villageois" and h.can_be_picked() and not candidates.has(h):
			candidates.append(h)
	for h: Human in candidates:
		if _can_point_at(h):
			return h
	return candidates[0] if not candidates.is_empty() else null

## Le bord gauche du cadre, ou INF s'il n'est pas affiché.
func frame_left() -> float:
	return _panel.global_position.x if is_visible_in_tree() else INF

func get_title() -> String:
	return _title.text

func get_text() -> String:
	return _text.text

func get_progress() -> String:
	return _progress.text
