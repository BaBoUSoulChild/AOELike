extends Tutorial

class_name StoryGuide

## Le guide du mode Histoire (demandes du PO du 22/12) : l'aventure d'Ewen,
## « le jeune guerrier », quête après quête, dans le cadre du tutoriel, avec
## sa flèche. Ewen est sélectionné au début de chaque quête : il ne reste qu'à
## montrer où aller ; la vue l'accompagne. Trois boutons de plus : « Où est
## Ewen ? », « Objectif » (la vue sur le but) et « Prendre l'armée ».
## Une quête avance par moments (phase) : à chacun sa consigne et sa flèche.
## Le chapitre 2 se joue aussi en scènes de dialogue (StoryScene) ; leurs
## gestes sont ici (_gesture), et Port-Héron débarque avec HeronLanding.
## Textes et réglages : resources/histoire.cfg. Une quête passée laisse de
## quoi faire la suivante (le métal, la forge, l'épée).

const TECHNIQUE: String = "forge_metal"
const CREST: Texture2D = preload("res://assets/shared/ui/blason_ewen.png")
## Secondes entre le début de la quête et les signes dans le ciel, le temps
## que la vue arrive ; puis, après la pluie, pour voir les cratères.
const SKY_DELAY: float = 3.0
const SKY_REST: float = 6.0
## La vue prend du recul pour embrasser la forêt, puis revient sur le métal.
const SKY_ZOOM: float = 0.5
const ZOOM_RATE: float = 2.5
## Les arbres tombent aussi à tant de tuiles autour du métal, pour le voir.
const CLEARING: float = 3.0
## Secondes pour regarder la ville avant que la flèche se montre.
const WELCOME: float = 4.0
## Ewen de tout près, puis la vue recule sur la ville.
const HELLO_ZOOM: float = 1.6
## La vue d'ensemble (demande du PO, 22/12) : assez loin pour voir à la fois
## Ewen et son but, entre ces deux zooms ; tous deux tiennent dans cette part
## de l'écran, loin des panneaux. Le zoom ne se corrige que d'un vrai écart.
const WIDE_NEAR: float = 0.75
const WIDE_FAR: float = 0.32
const WIDE_PART: Vector2 = Vector2(0.6, 0.55)
const WIDE_STEP: float = 0.08
## Elle est revue au plus toutes les tant de secondes pendant qu'il marche.
const REPLAN: float = 0.5
## « Où est Ewen ? » : de près quelques secondes, puis la vue recule.
const CLOSE_ZOOM: float = 1.3
const CLOSE_TIME: float = 2.5
## À chaque nouvelle quête (demande du PO, 23/12), la vue revient de près sur
## Ewen, qui fait coucou, puis recule vers le but : on sait toujours où il est.
## Le coucou attend que la vue soit arrivée. Ces durées sont en secondes
## réelles : en vitesse rapide, on a le même temps pour le voir.
const HELLO_DELAY: float = 0.8
## Après le coucou, la vue recule autour de lui, le temps de voir où il est,
## avant de partir vers le but.
const HELLO_BACK: float = 1.2
## La place de sa bulle à côté de sa tête, en pixels d'écran depuis ses pieds.
const BUBBLE: Vector2 = Vector2(60.0, 170.0)
## Le métal de la quête tombe à tant de tuiles au plus du centre.
const METAL_TILES: float = 12.0
## La mine d'or du village : à tant de tuiles au plus de son milieu.
const MINE_TILES: float = 6.0
## La vue reste sur l'ordre donné avant de partir vers la quête suivante.
const LINGER: float = 2.5
## Pendant le débarquement, un regard sur la plage toutes les tant de secondes.
const BEACH_CHECK: float = 0.5
## La place à dégager à l'image autour du métal, en pixels : on voit le gisement
## et ceux qui l'exploitent.
const OPEN_VIEW: Vector2 = Vector2(320.0, 200.0)
## Secondes pour voir tomber le dernier bâtiment avant l'écran de fin.
const VICTORY_REST: float = 3.0
## La vue rejoint l'armée d'un glissement si elle en est à plus de tant de
## pixels, puis la suit.
const FAR: float = 400.0
const FOLLOW_RATE: float = 1.5
## La vue rejoint Ewen peu après l'ordre donné.
const HERO_LINGER: float = 0.8
## Ewen est arrivé à la bannière quand il est à son pied, à tant de tuiles
## (demande du PO du 23/12) ; arrivé, il peut s'en écarter jusqu'à STAY_TILES.
## Ceux qui l'accueillent ou qui s'entraînent avec lui sont à FRIENDS_TILES au
## plus.
const FLAG_TILES: float = 0.6
const STAY_TILES: float = 2.6
## On a bâti sur la bannière : s'arrêter au pied du mur suffit.
const BLOCKED_TILES: float = 3.2
const FRIENDS_TILES: float = 14.0
## Son nom, au-dessus de sa barre de vie et de l'icône de ce qu'il fait.
const TAG_GAP: float = 34.0
## Une réplique attend au plus tant de secondes que son personnage soit à
## l'écran ; la suivante laisse le temps de lire.
const LINE_PATIENCE: float = 3.0
const LINE_TIME: float = 3.5
## Une phase où Ewen n'est pas sélectionné alors qu'il le faut.
const ASK_HERO: int = -1
## À partir de tant de combattants, c'est une armée.
const SQUAD: int = 5
## Dans une scène : la vue ne va pas chercher quelqu'un à plus de tant de
## tuiles d'Ewen.
const EARSHOT: float = 9.0
## Le cadre de la quête, bien plus petit que celui du tutoriel (demande du PO
## du 25/12) : il reste affiché toute la partie. Seul le blason garde sa taille.
const FRAME_WIDTH: float = 340.0
const FRAME_MARGIN: float = 8.0
const TITLE_SIZE: int = 15
const SMALL_SIZE: int = 13
## Assez haut pour le doigt, même quand les lettres sont petites.
const BUTTON_HEIGHT: float = 26.0
const BUTTON_MARGIN: float = 7.0
## Ce que raconte quand même le narrateur.
const TALES: Array[String] = ["victoire", "decouverte"]

var show_button: Button
var army_button: Button
var hero_button: Button
## « ⋯ » montre ou range la seconde rangée : passer la quête, quitter l'histoire.
var more_button: Button
var _more: HBoxContainer
var _crest: TextureRect
var _hero: Hero = null
## La consigne affichée correspond à cette phase.
var _shown_phase: int = 0
var _shown_count: int = 0
var _shown_seconds: int = 0
## Ce qui reste à dire : {"qui", "texte", "attente", "patience"}.
var _lines: Array[Dictionary] = []
var _flag: StoryFlag = null
var _tag: HeroTag = null
## Les secondes d'entraînement, et ceux qui s'entraînent avec Ewen.
var _trained: float = 0.0
var _mates: Array[Human] = []
## La quête est faite (l'or déposé, la pêche au port).
var _delivered: bool = false
## Les bâtiments ennemis encore debout quand la vue a montré le dernier but.
var _to_fell: int = 0
## Ewen a rejoint l'armée avant l'assaut.
var _joined: bool = false
## Ewen est arrivé à l'entraînement.
var _arrived: bool = false
## La liste des recherches a déjà montré la technique de la quête.
var _listed: bool = false
## Celui qu'Ewen aide a déjà parlé.
var _greeted: bool = false
## Une partie reprise : muet jusqu'à la quête enregistrée (resume).
var waiting: bool = false
## La quête retenue quand aucune n'est en cours (saved_index).
var _saved: int = -1
var _boat: FishingBoat = null
## La sélection pour qui les panneaux ont été réduits.
var _folded_for: Array = []
## La pluie de la quête : 0 à venir, 1 en route, 2 finie.
var _sky: int = 0
var _sky_time: float = 0.0
## Le temps qui reste avant que la vue parte vers la quête.
var _glide_wait: float = 0.0
## La marche de l'armée : en cours, suivie par la vue, l'attente avant de la
## suivre et la dernière place posée.
var _marching: bool = false
var _following: bool = false
var _march_wait: float = 0.0
var _march_last: Vector2 = Vector2.INF
var _march_joining: bool = false
## La barque d'Ewen rentre au port, sa pêche dans la cale.
var _coming_home: bool = false
## Depuis combien de secondes la ville ennemie est tombée.
var _fallen: float = 0.0
## Le zoom visé (0 : aucun) et le dernier posé.
var _zoom_to: float = 0.0
var _zoom_last: float = 0.0
## Le joueur a zoomé lui-même : son zoom reste jusqu'à la quête suivante.
var _own_zoom: bool = false
## Le temps qui reste de tout près d'Ewen, avant que la vue recule.
var _close: float = 0.0
## Le temps qui reste avant le coucou d'Ewen (0 : pas de coucou à venir).
var _hello: float = 0.0
## Bao, le chiot d'Ewen.
var _puppy: Puppy = null
## Le temps qui reste avant que la vue recule autour de lui.
var _hello_back: float = 0.0
## La vue d'ensemble choisie : son zoom, et où tombe son milieu à l'écran.
var _wide_zoom: float = WIDE_NEAR
var _wide_at: Vector2 = Vector2.ZERO
var _replan: float = 0.0
## La scène de dialogue, celles déjà vues dans cette quête, et Port-Héron.
var scene: StoryScene = null
var _seen: Array[String] = []
var _herons: HeronLanding = null
## Le guide au capuchon, aperçu dans les ruines.
var _spy: Extra = null
## Le tracé de la digue et ses marées, le camp de l'îlot, et le débarquement.
var _line: DikeLine = null
var _tides: TideGauge = null
var _camp: HeronCamp = null
var _assault: HeronAssault = null
## Ce qui se dit au chantier : la bulle suivante.
var _chat: int = 0
## Ceux qui bâtissent la digue : ils passent d'un bout à l'autre.
var _crew: Array[Human] = []
## Les pêcheurs de la plage, le temps du débarquement : [qui, son banc].
var _fishers: Array[Array] = []
var _sheltered_count: int = 0
var _beach_wait: float = 0.0
## Le temps qui reste avant que la flèche se montre.
var _hold: float = 0.0
## La quête en cours, quand elle a sa propre classe (depuis la quête 5 du
## chapitre 2) ; et ce qui reste d'une quête à l'autre : Corentin en ville,
## l'îlot vu de près, la cabane de la sorcière.
var quest: StoryQuest = null
var _corentin: Extra = null
var _islet: HeronIslet = null
var _cabin: WitchCabin = null
## Le second îlot et ceux qui s'y trouvent (quêtes 9 et 10).
var _sky_islet: SkyIslet = null

func texts() -> ConfigFile:
	return StoryVillage.cfg()

func tale_prefix() -> String:
	return "histoire_"

func lets_tell(event: String) -> bool:
	return not waiting and (super.lets_tell(event) or event in TALES)

func _ready() -> void:
	super._ready()
	quit_button.text = "Quitter l'histoire"
	skip_button.text = "Passer cette quête"
	skip_button.tooltip_text = "Aller à la quête suivante sans finir celle-ci"
	quit_button.tooltip_text = "Arrêter les quêtes : la ville reste, et la partie continue librement"
	_tides = TideGauge.new()
	_tides.visible = false
	_progress.get_parent().add_child(_tides)
	_shrink_frame()
	show_button = _add_button("Objectif", "Amener la vue sur ce que montre la flèche", show_goal)
	army_button = _add_button("Prendre l'armée", "Sélectionner Ewen et tous vos soldats, archers et chevaliers", _take_army)
	hero_button = _add_button("Où est %s ?" % Hero.value("nom", "Ewen"), "Sélectionner Ewen et ramener la vue sur lui", take_hero)

## Le blason d'Ewen à gauche, le titre et la consigne à côté, les boutons
## dessous ; les deux qu'on touche rarement derrière « ⋯ ».
func _shrink_frame() -> void:
	(_panel.get_theme_stylebox("panel") as StyleBoxFlat).set_content_margin_all(FRAME_MARGIN)
	var box: Container = _buttons.get_parent()
	box.add_theme_constant_override("separation", 4)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", int(FRAME_MARGIN))
	box.add_child(top)
	box.move_child(top, 0)
	_crest = TextureRect.new()
	_crest.texture = CREST
	_crest.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_crest.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(_crest)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 1)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(words)
	var head: Container = _progress.get_parent()
	head.add_theme_constant_override("separation", 6)
	head.reparent(words, false)
	_text.reparent(words, false)
	_text.custom_minimum_size.x = FRAME_WIDTH - FRAME_MARGIN * 3.0 - CREST.get_width()
	_progress.add_theme_font_size_override("font_size", SMALL_SIZE)
	_title.add_theme_font_size_override("font_size", TITLE_SIZE)
	_text.add_theme_font_size_override("font_size", SMALL_SIZE)
	_buttons.add_theme_constant_override("separation", 6)
	_more = HBoxContainer.new()
	_more.alignment = BoxContainer.ALIGNMENT_END
	_more.add_theme_constant_override("separation", 6)
	_more.visible = false
	box.add_child(_more)
	for b: Button in [skip_button, quit_button]:
		b.reparent(_more, false)
		_shrink_button(b)
	more_button = _add_button("⋯", "Passer cette quête ou quitter l'histoire", func() -> void: _show_more(not _more.visible))

func _shrink_button(b: Button) -> void:
	Charte.style_hud_button(b, SMALL_SIZE)
	for state: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		var skin: StyleBox = b.get_theme_stylebox(state)
		skin.content_margin_left = BUTTON_MARGIN
		skin.content_margin_right = BUTTON_MARGIN
	b.custom_minimum_size.y = BUTTON_HEIGHT

func _show_more(on: bool) -> void:
	_more.visible = on
	_place_panel()

func _add_button(text: String, tip: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	_shrink_button(b)
	b.pressed.connect(action)
	_buttons.add_child(b)
	_buttons.move_child(b, 0)
	return b

func _enter_tree() -> void:
	if scene == null and get_parent() != null:
		scene = StoryScene.new()
		scene.stage = _gesture
		scene.hurry = _hurry
		scene.place_of = _voice_place
		scene.name_of = func(who: String) -> String: return str(texts().get_value("voix", who, who))
		scene.ended.connect(_on_scene_ended)
		get_parent().add_child.call_deferred(scene)

## Une partie reprise : à la même quête ; -1 : l'histoire était quittée.
func resume(i: int) -> void:
	waiting = false
	_lines.clear()
	_saved = i
	if i >= 0:
		_grow_hero(i)
	# la quête se joue dans un autre lieu (#270) : elle y attend Ewen
	if i < 0 or i >= steps.size() or StoryWorld.place_of_quest(steps[i]) != StoryWorld.here:
		active = false
		visible = false
		quest = null
		house_corentin()
		game.clock.rate = 1.0
		pointer.clear()
		game.push_toasts_below(-1.0)
		_release_toasts()
		return
	index = i
	_enter_step()

## Ce que la sauvegarde retient : la quête en cours, celle qui attend ailleurs
## ou celle qui viendra après la dernière écrite ; -1 : l'histoire est quittée.
func saved_index() -> int:
	return index if active else _saved

## La quête qui attend Ewen dans un autre lieu, ou "".
func quest_elsewhere() -> String:
	return steps[_saved] if not active and _saved >= 0 and _saved < steps.size() else ""

func _enter_step() -> void:
	if waiting:
		return  # une partie reprise : la ville n'est pas encore là
	quest = StoryQuest.of(current(), self)
	_more.visible = false
	show_button.visible = true
	army_button.visible = current() in ["assaut", "retour", "debarquement"] or (quest != null and quest.needs_army())
	army_button.text = "Prendre les archers" if current() == "debarquement" else "Prendre l'armée"
	army_button.tooltip_text = "Sélectionner Ewen et tous vos archers" if current() == "debarquement" else "Sélectionner Ewen et tous vos soldats, archers et chevaliers"
	_tides.visible = current() == "digue"
	_seen.clear()
	# la flèche passe devant le panneau des recherches
	pointer.z_index = 1 if current() == "recherche" else 0
	_hold = 0.0
	_close = 0.0
	_hello = 0.0
	_hello_back = 0.0
	_own_zoom = false
	_glide_wait = LINGER
	_delivered = false
	_greeted = false
	_arrived = false
	_trained = 0.0
	_grow_hero(index)
	hero().health.heal(INF)
	hero().move_speed = hero().stats.get_stat("vitesse")
	_plant_flag()
	match current():
		"arrivee":
			_hold = WELCOME
			_glide_wait = 0.0
			game._focus_camera(hero().outside_position())
			game._camera.zoom = Vector2.ONE * HELLO_ZOOM
			take_hero()
			_zoom_to = 0.0
			_zoom_last = HELLO_ZOOM
			_close = WELCOME
			hero().wave(Unit.WAVE_TIME)
		"peche":
			_boat = _free_boat()
		"meteorite":
			_sky = 2 if _vein() != null else 0
			_sky_time = SKY_DELAY
		"metal":
			if _vein() == null and game._metal < _metal_wanted():
				game._drop_metal(_impact(), game.map_rng("histoire"))
			_open_way()
		"recherche":
			_provide(Techniques.cost(TECHNIQUE))
		"forge":
			_open_site()
		"epee":
			_provide(Forge.item_cost("arme"))
			_send_smith()
		"assaut":
			_joined = false
			_to_fell = game.enemy_camp.producers_left()
		"retour":
			_joined = false
			if _puppy != null:
				_puppy.hold_stick(true)
		"kevin":
			game._build_alarm_button()
			_joined = game.alarm_on
			_call_herons()
			_herons.sailing = true
			if game.music != null:
				game.music.play("tension")
		"digue":
			_chat = 0
			_crew.clear()
			_tides.gone = 0.0
			_draw_line()
			_provide(_line.cost())
			_gather(["tanguy", "nolwenn", "soizic"])
		"debarquement":
			_joined = false
			_draw_line()
			_line.finish()
			_dismiss_herons()
			_call_camp()
			_camp.show_people(false)
			_assault = HeronAssault.new()
			game.add_child(_assault)
			_assault.setup(game)
			_clear_beach()
			_gather(["nolwenn"])
			if game.music != null:
				game.music.play("tension")
	if quest != null:
		_joined = false
		_call_puppy()
		quest.enter()
	if current() != "arrivee":
		_greet_player()
	_say(hero(), "ewen")
	_shown_phase = phase()
	super._enter_step()
	var opening: String = {"retour": "scene_ruines", "digue": "scene_plan", "debarquement": "scene_aube"}.get(current(), quest.opening() if quest != null else "")
	if opening != "":
		_play_scene(opening, str(Recits.value("narrateur.histoire_" + current(), "premiere", "")))
	# les boutons de la quête changent la largeur du cadre ; sa hauteur suit,
	# une fois le texte replié à cette largeur
	for i in 2:
		await get_tree().process_frame
	_panel.reset_size()
	# le cadre a sa vraie taille : Ewen se place à côté, pas dessous
	if not _own_zoom and (_hold > 0.0 or _hello > 0.0):
		game.glide_camera(_hero_center(CLOSE_ZOOM))
		_march_last = Vector2.INF

## Ewen a le niveau de son histoire (décision 114) : celui de la quête i. S'il
## vient d'en gagner un, une notification le dit.
func _grow_hero(i: int) -> void:
	if hero().grow(Hero.level_after(steps.slice(0, i + 1))):
		game.notify(ToastStack.Category.PRODUCTION, "%s passe au niveau %d : %d points de vie, %d d'attaque." % [
			hero().get_display_name(), hero().level(), roundi(hero().health.max_hp), roundi(hero().stats.get_stat("attaque"))], hero().position)

## Une nouvelle quête : la vue se pose de près sur Ewen, qui fera coucou ;
## _travel la fera reculer.
func _greet_player() -> void:
	take_hero()
	_following = false
	_hello = HELLO_DELAY

func _run_hello(delta: float) -> void:
	if _hello > 0.0:
		_hello -= delta
		if _hello <= 0.0:
			_hello_back = Unit.WAVE_TIME
			if hero().is_visible_in_tree():
				hero().wave(Unit.WAVE_TIME * Engine.time_scale)
				game.play_sfx("babil", hero().position)
	elif _hello_back > 0.0:
		_hello_back -= delta
		if _hello_back <= 0.0 and not _own_zoom:
			_glide_wait = maxf(_glide_wait, HELLO_BACK)
			_zoom_to = WIDE_NEAR
			game.glide_camera(_hero_center(WIDE_NEAR))

## Fin d'une quête, faite ou passée : Ewen est libre, et la suivante trouve ce
## qu'il lui faut.
func next() -> void:
	# réussie, pas passée : sa musique ; la dernière a celle de la fin de partie
	if active and index < steps.size() - 1 and current() != "retour" and is_step_done(current()) and game.music != null:
		game.music.quest_done()
	match current():
		"entrainement":
			for h: Human in _mates:
				if is_instance_valid(h) and h.is_training():
					h.stop()
			_say(_friend("soldat"), "merci")
			_mates.clear()
		"peche":
			if hero().is_aboard():
				var boat: Boat = hero().get_boat()
				hero().leave_boat(boat.shore_point())
				boat.stop()
				_select_hero()
				game.glide_camera(hero().position)
			_say(hero(), "merci")
		"metal":
			_say(hero(), "merci")
		"recherche":
			if game.research_panel != null:
				game.research_panel.close_panel()
			if not Techniques.is_known(TECHNIQUE):
				Techniques.discover(TECHNIQUE)
			if hero().is_in_workshop():
				hero().leave_workshop()
			_say(hero(), "merci")
		"forge":
			var site: Building = _site("forge")
			if site != null and site.add_work(hero(), site.work_needed, 1.0):
				game._on_building_completed(site, hero())
			_say(_friend("artisan"), "merci")
		"epee":
			if not hero().sky_weapon:
				hero().wear(true, hero().sky_armor)
			_say(hero(), "merci")
		"retour":
			_puppy_free()
			if _spy != null and is_instance_valid(_spy):
				_spy.vanish()
		"kevin":
			_puppy_free()
			if not is_step_done("kevin"):
				_dismiss_herons()
			if game.alarm_on:
				game.end_alarm()
		"digue":
			_line.finish()
		"debarquement":
			_puppy_free()
			_back_to_the_beach()
			if not is_step_done("debarquement"):
				_dismiss_assault()
	if quest != null:
		quest.leave()
		quest = null
	if current() != "assaut" and not hero().is_aboard():
		hero().stop()
	if _flag != null:
		_flag.queue_free()
		_flag = null
	_saved = index + 1
	# la suivante se joue ailleurs : le guide s'efface, et la carte du monde
	# propose le voyage
	if active and _saved < steps.size() and StoryWorld.place_of_quest(steps[_saved]) != StoryWorld.here:
		step_done.emit(index)
		resume(_saved)
		game.open_world_map()
		return
	super.next()

## L'histoire quittée au milieu d'une scène : Port-Héron s'en va.
func stop() -> void:
	_dismiss_herons()
	_dismiss_assault()
	if quest != null:
		quest.clear()
		quest = null
	if _camp != null and is_instance_valid(_camp):
		_camp.clear()
	leave_sky_islet()
	if _line != null:
		_line.queue_free()
		_line = null
	_saved = -1
	if _puppy != null:
		_puppy_free()
	super.stop()

# --- Ce qui reste d'une quête à l'autre -----------------------------------------------------
## Ce qui est arrivé une fois pour toutes : la sauvegarde le garde avec ce que
## le narrateur a déjà dit.
func mark(what: String) -> void:
	game._narrator._seen[what] = true

func forget(what: String) -> void:
	game._narrator._seen.erase(what)

func has_mark(what: String) -> bool:
	return game._narrator._seen.has(what)

## Corentin, sans sa bannière.
func corentin() -> Extra:
	if _corentin == null or not is_instance_valid(_corentin):
		_corentin = Extra.new("corentin")
		_corentin.look = "corentin_libre"
		game._units_container.add_child(_corentin)
	return _corentin

## Guéri, il vit en ville : devant l'hôpital, à regarder la mer.
func house_corentin() -> void:
	if not StoryWorld.is_home() or maxi(_saved, index if active else -1) < steps.find("porte_banniere") + (0 if quest is QuestBearer else 1):
		return
	var him: Extra = corentin()
	him.arrive()
	him.stand_up()
	him.look = "corentin_libre"
	him.position = HeronCamp.place(texts().get_value("porte_banniere", "logis", [0, 0]))
	him.face_along(IsoUtils.tile_to_screen(0.0, 1.0))

## Le camp de Kevin vu de près, quand on est sur l'îlot.
func islet() -> HeronIslet:
	if _islet == null:
		_islet = HeronIslet.new()
		game.add_child(_islet)
		_islet.setup(game, has_mark(QuestIslet.TAKEN))
	return _islet

func sky_islet() -> SkyIslet:
	if _sky_islet == null:
		_sky_islet = SkyIslet.new()
		_sky_islet.setup(self)
	return _sky_islet

func leave_sky_islet() -> void:
	if _sky_islet != null:
		_sky_islet.clear()
		_sky_islet = null

func cabin() -> WitchCabin:
	if _cabin == null:
		var at: Array = texts().get_value("sorciere", "cabane", [0, 0])
		_cabin = WitchCabin.new()
		_cabin.setup(game, Vector2i(int(at[0]), int(at[1])))
	return _cabin

## Ce qu'un lieu montre même sans quête (Game._dress_place).
func dress_place() -> void:
	if StoryWorld.here == "ilot":
		islet()
	elif StoryWorld.is_home() and saved_index() >= steps.find("sorciere"):
		cabin()

# --- Les scènes du chapitre 2 --------------------------------------------------------------
func in_scene() -> bool:
	return scene != null and scene.playing

func _play_scene(key: String, tale: String = "") -> void:
	if _seen.has(key):
		return
	_seen.append(key)
	var lines: Array = (texts().get_value(current(), key, []) as Array).duplicate()
	if _assault != null and _assault.breaches > 0:
		var other: Dictionary = texts().get_value(current(), "si_perce", {})
		lines = lines.map(func(l: Array) -> Array: return [l[0], other.get(l[1], l[1])])
	if tale != "":
		lines.push_front(["narrateur", tale])
	game._deselect_all()
	game._select_building(null)
	game.let_go_of_view()
	_lines.clear()
	pointer.clear()
	if not scene.is_node_ready():
		await scene.ready  # une partie reprise au début d'une quête à scène
	scene.game = game
	scene.move_to_front()
	scene.play(lines)
	if not tale.is_empty():
		scene.look = _hero_place

## La vue est rendue au joueur ; la quête reprend là où elle en est.
func _on_scene_ended() -> void:
	_folded_for = []  # sa fiche se rouvre avec lui : à réduire de nouveau
	_zoom_last = 0.0
	_zoom_to = 0.0
	_own_zoom = false
	_march_last = Vector2.INF
	_following = false
	_glide_wait = LINGER
	_greet_player()

## Celui qui tient ce rôle : le même d'une scène à l'autre, et après une
## reprise (on le retrouve à son prénom).
func _cast(role: String) -> Human:
	var part: Array = (texts().get_value("voix", "roles", {}) as Dictionary).get(role, [])
	if part.is_empty() or (role == "tanguy" and has_mark(QuestLooted.LOOTED) and not has_mark(SkyIslet.FOUND)):
		return null  # Tanguy est chez Kevin, jusqu'à l'îlot du ciel : personne ne prend sa place
	var called: String = str(texts().get_value("voix", role, role))
	for h: Human in game._villagers:
		# (un autre habitant peut porter ce nom, tiré au sort : la classe tranche)
		if h.first_name == called and h.class_id == str(part[0]) and h.female == bool(part[1]) and h != hero() and not h.is_dead():
			return h
	var h: Human = _friend(str(part[0]))
	if h != null:
		h.first_name = called
		h.female = bool(part[1])
	return h

## Où est celui qui parle ; INF : on ne le voit pas, la vue reste où elle est.
func _voice_place(who: String) -> Vector2:
	if quest != null and quest.holds_view():
		return Vector2.INF
	if who == "ewen":
		return _hero_place()
	var e: Extra = _extra(who)
	if e != null:
		return e.position
	var h: Human = _cast(who)
	if h == null or not h.is_visible_in_tree() or Boar.tile_distance(h.position, _hero_place()) > EARSHOT:
		return Vector2.INF
	return h.position

func _extra(who: String) -> Extra:
	return Extra.find(get_tree(), who)

## Le geste d'une scène ; rend de quoi savoir s'il est fini.
func _gesture(what: String) -> Callable:
	var bao: Puppy = _puppy
	if quest != null:
		return quest.gesture(what)
	match what:
		"grogne_mur":
			var at: Vector2 = _show_spy()
			bao.hold_stick(false)
			bao.act(&"growl", at, 20.0)
			scene.look = func() -> Vector2: return (at + bao.position) * 0.5
			return _after(3.4)
		"reprend_baton":
			bao.act(&"", bao.position, 0.0)
			bao.hold_stick(true)
			return _after(0.2)
		"corne":
			bao.hold_stick(false)
			bao.act(&"growl", _hero_place() + IsoUtils.tile_to_screen(0.0, 10.0), 12.0)
			game.play_sfx("corne")
			return _after(2.4)
		"voiles":
			_call_herons()
			scene.look = _herons.fleet_place
			scene.zoom = 0.6
			if game.music != null:
				game.music.play("tension")
			return _after(2.0)
		"colonne":
			_call_herons()
			if not _herons.has_landed():
				_herons.land_now()
			_herons.advance(0.0)
			_herons.send_kevin()
			_face(hero(), _herons.kevin.position)
			scene.zoom = 0.9
			scene.look = func() -> Vector2:
				return _herons.corentin.position if scene._shown < 4.5 else _herons.kevin.position
			return func() -> bool: return _herons.is_halted() and _herons.kevin_in_front()
		"bao_aboie":
			bao.act(&"bark", _herons.kevin.position, 2.2)
			scene.zoom = 1.4
			scene.look = func() -> Vector2: return bao.position
			return _after(1.6)
		"forge":
			bao.stalking = true
			_herons.lead(_herons.kevin, _spots_of("forge"), 1.7)
			_herons.lead(_herons.guide, _spots_of("guet"), 1.6)
			var beside: Array = texts().get_value("kevin", "ewen_forge", [0, 0])
			hero().order_move(IsoUtils.tile_to_screen(float(beside[0]), float(beside[1])))
			scene.look = func() -> Vector2: return _herons.kevin.position
			return func() -> bool:
				if not _herons.kevin.is_there() or hero()._moving:
					return false
				_herons.kevin.face(hero().position)
				_face(hero(), _herons.kevin.position)
				return true
		"repart":
			bao.stalking = false
			bao.act(&"", bao.position, 0.0)
			_herons.guide.arrive()
			_herons.leave()
			_herons.lead(_herons.kevin, _spots_of("retour_kevin"), 1.4)
			_herons.lead(_herons.guide, _spots_of("frole"), 1.5)
			var him: Extra = _herons.guide
			scene.look = func() -> Vector2: return him.position if is_instance_valid(him) else _hero_place()
			return func() -> bool: return not is_instance_valid(him) or him.is_there() or scene._shown > 12.0
		"approchent":
			# les autres restent à l'abri jusqu'à la fin de la scène
			var learned: Human = _cast("soizic")
			if learned != null and learned.alarmed:
				learned.end_alarm()
			_gather(["nolwenn", "soizic"])
			scene.look = _hero_place
			return _after(2.2)
		"ilot":
			_dismiss_herons()
			_call_camp()
			_camp.show_people(true)
			# pendant ce temps, Ewen quitte le chantier : l'aube le trouvera là
			hero().order_move(IsoUtils.tile_to_screen(112.5, 153.0))
			scene.zoom = 1.0
			scene.look = func() -> Vector2: return _camp.talkers[0].position
			return _after(2.0)
		"deux_cornes":
			bao.act(&"growl", _assault.beach(), 5.0)
			_call_smith()  # dès l'aube : il travaille parfois loin de la plage
			game.play_sfx("corne")
			get_tree().create_timer(1.3, true, false, true).timeout.connect(func() -> void: game.play_sfx("corne"))
			scene.zoom = 0.8
			scene.look = _assault.beach
			return _after(3.4)
		"au_mur":
			_assault.walk_to_wall()
			hero().order_move(HeronAssault.spot("ewen_mur"))
			var smith: Human = _call_smith()
			# Bao le suit pas à pas, de l'autre côté du mur
			bao.pacing = func() -> Vector2:
				var foot: Vector2 = IsoUtils.screen_to_tile(_assault.kevin.position) if _assault.kevin_is_here() else Vector2(114.0, 0.0)
				var row: Vector2 = IsoUtils.screen_to_tile(HeronAssault.spot("ewen_mur"))
				return IsoUtils.tile_to_screen(foot.x - 0.9, row.y + 0.4)
			scene.zoom = 1.1
			scene.look = func() -> Vector2: return _assault.kevin.position
			return func() -> bool:
				if scene._shown < 14.0 and (not _assault.kevin.is_there() or hero()._moving or (smith != null and smith._moving)):
					return false
				_assault.kevin.face(hero().position)
				_face(hero(), _assault.kevin.position)
				_face(_cast("tanguy"), _assault.kevin.position)
				return true
		"repli":
			game.play_sfx("corne")
			_assault.retreat()
			scene.zoom = 0.9
			scene.look = func() -> Vector2: return _assault.kevin.position if _assault.kevin_is_here() else _assault.beach()
			return func() -> bool: return _assault.kevin_left() or scene._shown > 12.0
		"oublie":
			bao.pacing = Callable()
			_gather(["nolwenn"])
			scene.zoom = 1.3
			scene.look = func() -> Vector2: return _assault.corentin.position
			return _after(2.2)
		"secours":
			hero().order_move(HeronAssault.spot("secours"))
			bao.fetch(HeronAssault.spot("banniere_eau"), load("res://assets/shared/units/bao_banniere.png"))
			scene.zoom = 1.1
			scene.look = func() -> Vector2: return (hero().position + _assault.corentin.position) * 0.5
			return func() -> bool:
				if scene._shown < 16.0 and (hero()._moving or not bao.has_stick() or bao.is_walking()):
					return false
				_face(hero(), bao.position)
				return true
	return Callable()

## Le geste en cours, tout de suite à sa fin.
func _hurry(what: String) -> void:
	if quest != null:
		quest.hurry(what)
		return
	match what:
		"au_mur":
			_assault.settle()
		"repli":
			_assault.finish_retreat()
		"colonne":
			_herons.settle()
		"forge":
			_herons.kevin.arrive()
		"repart":
			if is_instance_valid(_herons.guide):
				_herons.guide.arrive()
		_:
			scene._shown = 60.0

## Tanguy vient à sa place, derrière la digue.
func _call_smith() -> Human:
	var smith: Human = _cast("tanguy")
	if smith != null and Boar.tile_distance(smith.position, HeronAssault.spot("tanguy_mur")) > 0.5:
		smith.order_move(HeronAssault.spot("tanguy_mur"))
	return smith

func _after(seconds: float) -> Callable:
	return func() -> bool: return scene._shown >= seconds

func _spots_of(key: String) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for t: Array in texts().get_value(current(), key, []):
		out.append(Vector2(float(t[0]), float(t[1])))
	return out

func _face(h: Human, at: Vector2) -> void:
	if h != null and not h._moving:
		h._face(at - h.position)

## Le guide, au coin d'un mur en ruine : il regarde, puis s'en va. Rend
## l'endroit que Bao fixe.
func _show_spy() -> Vector2:
	var ruin: Building = null
	for b: Building in game.enemy_camp.producers + game.enemy_camp.houses:
		if is_instance_valid(b) and (ruin == null or b.position.distance_squared_to(_hero_place()) < ruin.position.distance_squared_to(_hero_place())):
			ruin = b
	var at: Vector2 = _hero_place() + Vector2(260.0, -120.0)
	if ruin != null:
		at = ruin.position + Vector2(ruin.get_footprint_half().x + 14.0, -18.0)
	_spy = Extra.new("guide")
	_spy.position = at
	game._units_container.add_child(_spy)
	_spy.face(_hero_place())
	var away: Vector2 = Vector2(260.0, -130.0)
	var him: Extra = _spy
	get_tree().create_timer(1.8, false).timeout.connect(func() -> void:
		if is_instance_valid(him):
			him.walk(PackedVector2Array([at + away]), 95.0)
			him.vanish_after(2.4))
	return at

## Port-Héron, au large ; une seule fois.
func _call_herons() -> void:
	if _herons == null or not is_instance_valid(_herons):
		_herons = HeronLanding.new()
		game.add_child(_herons)
		_herons.setup(game)

func _dismiss_herons() -> void:
	if _herons != null and is_instance_valid(_herons):
		_herons.clear()
	_herons = null

## La craie de la digue, sur la plage.
func _draw_line() -> void:
	if _line == null or not is_instance_valid(_line):
		_line = DikeLine.new()
		_line.setup(game)
		game._units_container.add_child(_line)
		game._units_container.move_child(_line, 0)

func _call_camp() -> void:
	if _camp == null or not is_instance_valid(_camp):
		_camp = HeronCamp.new()
		game.add_child(_camp)
		_camp.setup(game)

func _dismiss_assault() -> void:
	if _assault != null and is_instance_valid(_assault):
		_assault.clear()
	_assault = null

## Ewen, les artisans et quelques volontaires posent la digue et s'y mettent.
func _lay_line() -> void:
	_provide(_line.cost())
	var crew: Array[Human] = [hero()]
	crew.append_array(_artisans())
	var help: Array[Human] = game._villagers.filter(func(h: Human) -> bool:
		return h.class_id == "villageois" and h.can_be_picked() and not h.is_aboard())
	var at: Vector2 = _line.position
	help.sort_custom(func(a: Human, b: Human) -> bool:
		if a.is_idle() != b.is_idle():
			return a.is_idle()
		return a.position.distance_squared_to(at) < b.position.distance_squared_to(at))
	var digger: Human = _cast("mineur")
	if digger != null and help.has(digger):
		help.erase(digger)
		help.push_front(digger)
	for h: Human in help.slice(0, int(texts().get_value("digue", "batisseurs", 5))):
		crew.append(h)
	_line.lay(crew)
	_crew = crew
	_glide_wait = LINGER

## Plus personne sur le sable avant l'assaut : tous derrière le mur.
func _clear_beach() -> void:
	_fishers.clear()
	_sheltered_count = 0
	for h: Human in game._villagers:
		if h is Hero or not h.can_be_picked() or h.is_aboard():
			continue
		if DikeLine.on_the_sand(IsoUtils.screen_to_tile(h.position)):
			_send_behind_wall(h)

## Pendant l'assaut, ceux qui passent par le sable (les pêcheurs des autres
## quais y coupent, leur poisson sur le dos) repartent derrière le mur.
## Les soldats vont où on les envoie.
func _keep_beach_clear(delta: float) -> void:
	_beach_wait -= delta
	if _beach_wait > 0.0:
		return
	_beach_wait = BEACH_CHECK
	for h: Human in game._villagers:
		if h is Hero or h.class_id in Forge.WEARERS or not h.can_be_picked() or h.is_aboard() or h.is_move_ordered():
			continue
		if DikeLine.on_the_sand(IsoUtils.screen_to_tile(h.position)):
			_send_behind_wall(h)

func _send_behind_wall(h: Human) -> void:
	if is_instance_valid(h._target_resource):
		_fishers.append([h, h._target_resource])
	var n: int = _sheltered_count
	_sheltered_count += 1
	h.order_move(IsoUtils.tile_to_screen(109.0 + (n % 5) * 0.9, 153.2 - floorf((n % 20) / 5.0)))

func _back_to_the_beach() -> void:
	for f: Array in _fishers:
		if is_instance_valid(f[0]) and is_instance_valid(f[1]) and (f[0] as Human).is_idle():
			(f[0] as Human).go_collect(f[1], game._town_center.get_deposit_position())
	_fishers.clear()

## Au chantier, une bulle quand la digue avance.
func _run_chat() -> void:
	var said: Array = texts().get_value("digue", "bulles", [])
	if _chat < said.size() and _lines.is_empty() and _line.built() >= 1 + _chat * 2:
		var who: String = str(said[_chat][0])
		_lines.append({"qui": hero() if who == "ewen" else _cast(who), "texte": Encyclopedia.french_spacing(str(said[_chat][1])),
			"attente": 0.4 if _chat == 0 else 1.5, "patience": LINE_PATIENCE})
		_chat += 1

func _puppy_free() -> void:
	_puppy.stalking = false
	_puppy.pacing = Callable()
	_puppy.hold_stick(false)
	_puppy.act(&"", _puppy.position, 0.0)

## L'armée rompt les rangs et regagne son camp, où elle était au départ : on
## voit Ewen et ceux qui lui parlent.
func _break_ranks() -> void:
	var talking: Array[Human] = [hero(), _cast("nolwenn"), _cast("tanguy"), _cast("soizic")]
	var taken: Dictionary = {}
	for h: Human in game._villagers:
		if talking.has(h) or not h.can_be_picked() or h.class_id not in Forge.WEARERS:
			continue
		for row: Array in StoryVillage.cfg().get_value("ville", "troupes", []):
			if str(row[0]) == h.class_id:
				var k: int = taken.get(h.class_id, 0)
				taken[h.class_id] = k + 1
				h.order_move(IsoUtils.tile_to_screen(int(row[2]) + k % int(row[1]), int(row[3])))

## Ceux-là s'approchent d'Ewen.
func _gather(roles: Array) -> void:
	var spots: Array[Vector2] = [Vector2(-1.3, -0.5), Vector2(-0.5, -1.4), Vector2(1.0, -1.2)]
	for i in roles.size():
		var h: Human = _cast(str(roles[i]))
		if h != null and h.can_be_picked():
			var goal: Vector2 = IsoUtils.tile_to_screen(spots[i].x, spots[i].y) + (_flag.position if _flag != null and not in_scene() else _hero_place())
			h.order_move(goal)

## L'alarme les laisse dehors : Ewen reçoit les visiteurs, Nolwenn est avec
## lui, et l'armée reste à son camp, sans traverser la scène.
func stays_out(h: Human) -> bool:
	return active and not waiting and ((current() == "kevin" and h.class_id in Forge.WEARERS) or (quest != null and quest.stays_out(h)))

# --- Ewen et ceux qu'il aide -------------------------------------------------------------
## Ewen ; une partie d'avant lui, ou s'il a disparu : il arrive en ville.
func hero() -> Hero:
	if _hero == null or not is_instance_valid(_hero) or _hero.is_dead():
		_hero = null
		for h: Human in game._villagers:
			if h is Hero and not h.is_dead():
				_hero = h as Hero
		if _hero == null:
			_hero = StoryVillage.add_hero(game)
		_hero.collected.connect(_on_hero_brought)
	return _hero

## Bao suit Ewen partout ; après une reprise, il reparaît à côté de lui.
func puppy() -> Puppy:
	return _puppy

## Le bouton de la carte du monde (#270), quand Ewen peut partir ; les toasts
## passent dessous.
func _show_world_button() -> void:
	var on: bool = game.can_travel() and not in_scene()
	if on != game.world_button.visible:
		game.world_button.visible = on
		if not active:
			game.push_toasts_below(game.world_button.get_global_rect().end.y + 4.0 if on else -1.0)

func _call_puppy() -> void:
	if _puppy == null:
		_puppy = Puppy.new()
		game._units_container.add_child(_puppy)
	if _puppy.master != hero():
		_puppy.join(hero(), game)

func _on_hero_brought(type: int, _amount: int) -> void:
	if current() == "or" and type == ResourceNode.Type.GOLD:
		_delivered = true

## Le bouton « Où est Ewen ? » : sélectionné, sa fiche réduite, et la vue sur
## lui, de près ; elle recule ensuite d'elle-même pour montrer aussi le but.
func take_hero() -> void:
	if _shown_phase == ASK_HERO and current() != "epee":
		_glide_wait = LINGER
	_select_hero()
	game.glide_camera(_hero_center(CLOSE_ZOOM))
	_own_zoom = false
	_zoom_last = 0.0
	_zoom_to = CLOSE_ZOOM
	_close = CLOSE_TIME
	_following = true
	_march_wait = 0.0
	_march_joining = false
	_march_last = Vector2.INF

func _select_hero() -> void:
	game._deselect_all()
	game._select_building(null)
	if hero().is_aboard():
		var boats: Array[Boat] = [hero().get_boat()]
		game.marine.select(boats)
	elif hero().can_be_picked():
		hero().set_selected(true)

func _hero_place() -> Vector2:
	return hero().get_boat().position if hero().is_aboard() else hero().outside_position()

## Où poser la caméra pour voir Ewen à ce zoom, le plus près possible du
## centre : lui et sa bulle hors des panneaux, sinon lui seul.
func _hero_center(zoom: float) -> Vector2:
	var middle: Vector2 = get_viewport_rect().size * 0.5
	var covers: Array[Rect2] = _covers()
	var spots: Array[Vector2] = _spots()
	var head := Vector2(0.0, -ActionIcons.HEAD * zoom)
	for parts: Array in [[Vector2.ZERO, head, -BUBBLE, Vector2(BUBBLE.x, -BUBBLE.y)], [Vector2.ZERO, head]]:
		for at: Vector2 in spots:
			if parts.all(func(p: Vector2) -> bool: return _free_on_screen(at + p, covers)):
				return game.clamp_camera(_hero_place() - (at - middle) / zoom)
	return game.clamp_camera(_hero_place())

func _has_hero() -> bool:
	return game._selected_units.has(hero())

## Le personnage de cette classe le plus près d'Ewen.
func _friend(class_id: String) -> Human:
	var best: Human = null
	var from: Vector2 = _hero_place()
	for h: Human in game._villagers:
		if h != hero() and h.class_id == class_id and h.can_be_picked() \
				and (best == null or h.position.distance_squared_to(from) < best.position.distance_squared_to(from)):
			best = h
	return best

## Fait dire à ce personnage une phrase de la quête ({ewen, aide, merci}).
func _say(who: Human, key: String) -> void:
	var text: String = Encyclopedia.french_spacing(str(texts().get_value(current(), key, "")))
	if who != null and text != "" and Settings.bubbles != Settings.BubbleMode.NONE:
		_lines.append({"qui": who, "texte": text, "attente": 0.4 if _lines.is_empty() else LINE_TIME, "patience": LINE_PATIENCE})

## Son nom au-dessus de lui ou de sa barque, sauf quand sa bulle le dit déjà ;
## la bannière se retire quand il la rejoint.
func _show_name() -> void:
	if _tag == null:
		_tag = HeroTag.new()
		_tag.text = hero().first_name
		game._units_container.add_child(_tag)
	var body: Unit = hero().get_boat() if hero().is_aboard() else hero()
	_tag.position = body.position + Vector2(0.0, body.hit_rect.position.y - TAG_GAP)
	_tag.visible = body.is_visible_in_tree() and game._bubbles.bubble_of(hero()) == null
	if _flag != null:
		_flag.visible = not _at_flag() and (quest == null or quest.shows_flag())

func _run_lines(delta: float) -> void:
	if _lines.is_empty():
		return
	var line: Dictionary = _lines[0]
	line["attente"] -= delta
	if line["attente"] > 0.0:
		return
	line["patience"] -= delta
	if not is_instance_valid(line["qui"]) or line["patience"] <= 0.0 \
			or game.speak(line["qui"], "histoire", {}, line["texte"]) != null:
		_lines.pop_front()

## Ewen se met à l'ouvrage : ceux qu'il aide l'accueillent, et s'y mettent avec
## lui.
func _run_help(delta: float) -> void:
	var h: Hero = hero()
	if quest != null:
		quest.run(delta)
		return
	match current():
		"arrivee":
			if not _greeted and _near_flag(4.0):
				_greet("villageois")
		"entrainement":
			# arrivé devant l'armée : sa fiche s'ouvre sur « S'entraîner »
			if not _arrived and _near_flag() and not h._moving:
				_arrived = true
				_select_hero()
			if h.is_training():
				_trained += delta
				if not _greeted:
					_greet("soldat")
					for v: Human in game._villagers:
						if v != h and v.class_id == "soldat" and v.can_be_picked() \
								and Boar.tile_distance(v.position, h.position) < FRIENDS_TILES and v.start_training():
							_mates.append(v)
		"peche":
			# la vue et la main passent à la barque dès qu'il est à bord
			if not _greeted and h.is_aboard():
				_greeted = true
				_boat = h.get_boat() as FishingBoat
				_select_hero()
			if _boat != null and is_instance_valid(_boat) and _boat.job == FishingBoat.Job.FISHING and _boat.hold >= _fish_wanted():
				_boat.job = FishingBoat.Job.TO_PORT
				_coming_home = true
			if _coming_home and _boat != null and _boat.hold == 0:
				_coming_home = false
				_delivered = true
		"or":
			if not _greeted and h._state == Unit.State.COLLECTING:
				_greet("villageois")
		"forge":
			if not _greeted and h.is_building() and h._state == Unit.State.BUILDING:
				_greet("artisan")
				for v: Human in _artisans():
					v.go_build(_site("forge"))
		"recherche":
			# la recherche lancée, le panneau rend la vue
			if not _greeted and Techniques.current == TECHNIQUE:
				_greeted = true
				game.research_panel.close_panel()
				game._select_building(null)
		"epee":
			# la pièce est prête : Ewen n'a plus qu'à venir la prendre
			var f: Forge = _the_forge()
			if not _greeted and f != null and f.has_stock():
				_greeted = true
				_select_hero()
		"assaut":
			if not _joined and _near_flag() and not h._moving:
				_joined = true
				_flag.queue_free()
				_flag = null
				_say(h, "appel")
			if _fallen > 0.0 and not _delivered:
				_delivered = true
				_say(h, "merci")
			if not _greeted and _is_marching():
				_greet("soldat")
				# en tête des chevaliers, pas à une lieue devant
				h.move_speed = float(Hero.value("pas", h.move_speed))
		"retour":
			if game._selected_units.size() >= SQUAD:
				_joined = true
			# l'armée se range autour de la bannière ; lui, il va à son pied
			if h.is_move_ordered() and h._target != _flag.position and Boar.tile_distance(h._target, _flag.position) < FRIENDS_TILES:
				h.order_move(_flag.position)
			# ils sortent l'accueillir pendant qu'il approche
			if not _greeted and _near_flag(16.0):
				_greeted = true
				_gather(["tanguy", "soizic"])
			if _near_flag() and not h._moving:
				if game.music != null:
					game.music.quest_done()
				_break_ranks()
				_gather(["tanguy", "soizic"])
				_play_scene("scene_place")
		"kevin":
			if not _joined and game.alarm_on:
				_joined = true
				_select_hero()
				game.fold_panels()
				_gather(["nolwenn"])
				_glide_wait = LINGER
			if _herons != null and _herons.has_landed():
				if not _greeted:
					_greeted = true
					_herons.advance(float(texts().get_value("kevin", "attente", 11.0)))
				if _joined and _near_flag() and not h._moving:
					_play_scene("scene_rencontre")
		"digue":
			if _line.is_laid():
				_tides.gone += 3.0 * delta / float(texts().get_value("digue", "marees", 150.0))
				_run_chat()
				for v: Human in _crew:
					if is_instance_valid(v) and v.is_idle() and v.can_be_picked():
						var left: Dike = _line.next_site(v.position)
						if left != null:
							v.go_build(left)
				if _line.is_closed():
					if game.music != null:
						game.music.quest_done()
					_play_scene("scene_ilot")
		"debarquement":
			_keep_beach_clear(get_process_delta_time())
			# lui à la bannière, les archers se rangent autour
			if not _joined and h.is_move_ordered() and h._target != _flag.position and Boar.tile_distance(h._target, _flag.position) < 4.0:
				h.order_move(_flag.position)
			if not _joined and _near_flag() and not h._moving:
				_joined = true
				_assault.start()
				_glide_wait = LINGER
			if _assault.kevin_is_here() and not _seen.has("scene_mur"):
				_play_scene("scene_mur")

func _greet(class_id: String) -> void:
	_greeted = true
	_say(_friend(class_id), "aide")

## La bannière de la quête, s'il y en a une.
func _plant_flag() -> void:
	if _flag != null:
		_flag.queue_free()
		_flag = null
	var at: Array = texts().get_value(current(), "banniere", [])
	if at.size() == 2:
		_flag = StoryFlag.new()
		_flag.position = IsoUtils.tile_to_screen(float(at[0]), float(at[1]))
		game._units_container.add_child(_flag)

## Il a rejoint la bannière et n'en est pas reparti.
func _at_flag() -> bool:
	return _near_flag(STAY_TILES if _arrived else FLAG_TILES)

func _near_flag(tiles: float = FLAG_TILES) -> bool:
	return _flag != null and Boar.tile_distance(hero().position, _flag.position) < reach_of(_flag.position, tiles)

## À combien de tuiles de ce point Ewen y est : plus loin, s'il s'est arrêté
## devant ce qui l'occupe.
func reach_of(place: Vector2, tiles: float) -> float:
	return maxf(tiles, BLOCKED_TILES) if not hero()._moving and PathGrid.current.is_blocked_at(place) else tiles

## La barque sans pêcheur ; à défaut, une neuve au port.
func _free_boat() -> FishingBoat:
	if hero().is_aboard() and hero().get_boat() is FishingBoat:
		return hero().get_boat() as FishingBoat
	for b: Boat in game.marine.boats:
		if b is FishingBoat and is_instance_valid(b) and not b.is_dead() and not b.has_crew():
			return b as FishingBoat
	return null

func _fish_wanted() -> int:
	return int(texts().get_value("general", "poisson", 12))

func _artisans() -> Array[Human]:
	return game._villagers.filter(func(h: Human) -> bool: return h.class_id == "artisan" and not h.is_dead() and not h.is_in_workshop())

## Les artisans tracent la forge et attendent Ewen à côté.
func _open_site() -> void:
	if _finished("forge") != null or _site("forge") != null:
		return
	var at: Array = texts().get_value("forge", "chantier", [0, 0])
	var tile := Vector2i(int(at[0]), int(at[1]))
	_provide(BuildingCatalog.cost("forge", "bois"))
	game.clear_area(tile, Vector2i.ONE * BuildingCatalog.footprint_tiles("forge"))
	if not game.can_place("forge", tile):
		push_error("Histoire : pas de place pour la forge en %s" % tile)
	var site: Building = game.place_building("forge", tile)
	for v: Human in _artisans():
		v.order_move(site.position + Vector2(randf_range(-60.0, 60.0), site.get_footprint_half().y + 50.0))

func _the_forge() -> Forge:
	var all: Array[Forge] = game.forges()
	return all[0] if not all.is_empty() else null

## Un artisan devient forgeron.
func _send_smith() -> void:
	var f: Forge = _the_forge()
	if f == null or not f.workers.is_empty():
		return
	for v: Human in _artisans():
		if v.go_workshop(f):
			return

func _process(delta: float) -> void:
	if game != null and not game.get_tree().paused:
		if _hold > 0.0:
			_hold = maxf(0.0, _hold - delta / maxf(0.01, Engine.time_scale))
		if not waiting:
			_show_name()
			_call_puppy()
			_show_world_button()
			if current() == "retour" and not _seen.has("scene_place") and not in_scene() and not _puppy.has_stick():
				_puppy.hold_stick(true)
		if in_scene():
			_tag.visible = false
			return  # la scène mène la vue et le jeu attend
		var real: float = delta / maxf(0.01, Engine.time_scale)
		_run_zoom(real)
		_run_march(delta)
		_fallen = _fallen + delta if game.enemy_camp != null and game.enemy_camp.finished else 0.0
		if active and not waiting:
			_run_hello(real)
			_run_lines(delta)
			_run_help(delta)
			var left: int = quest.seconds_left() if quest != null else 0
			if phase() != _shown_phase or _count() != _shown_count or left != _shown_seconds:
				_shown_phase = phase()
				_shown_seconds = left
				_shown_count = _count()
				_refresh_text()
			_next_assault()
		_clear_view()
		if active and _glide_wait > 0.0:
			_glide_wait -= real
			if not _lines.is_empty():
				_glide_wait = maxf(_glide_wait, LINGER)  # le temps de lire les bulles
			if _glide_wait <= 0.0:
				_travel()
		if active and current() == "meteorite" and _glide_wait <= 0.0:
			_run_sky(delta)
	super._process(delta)

## Ewen choisi, sa fiche et le menu « Construire » se réduisent d'eux-mêmes :
## on voit où l'envoyer. Son ▸ les rouvre. Pour s'entraîner, au contraire, le
## bouton est dans sa fiche.
func _clear_view() -> void:
	var picked: Array = game._selected_units.duplicate() if active and not waiting else []
	if current() == "entrainement" and phase() == 1:
		picked.append(null)  # à revoir : la fiche s'ouvre
	if picked == _folded_for:
		return
	_folded_for = picked
	if picked.has(null):
		game._collapsed_for = [] as Array[Human]
		game._selection_panel.collapsed = false
		game._layout_left_panels()
	elif not picked.is_empty():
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

## La vue part vers la quête ; Ewen attend l'ordre, déjà sélectionné.
func _travel() -> void:
	if current() == "meteorite":
		game._deselect_all()
		show_goal()
		_zoom_to = SKY_ZOOM
		return
	_select_hero()
	if current() == "epee":
		game._deselect_all()
	show_goal()
	# d'un coup d'œil : le but, et Ewen s'il n'est pas trop loin
	if not _plan_wide(false) or not _fits(_wide_zoom):
		# trop loin pour tenir ensemble hors des panneaux : le but, au large ;
		# en route, la vue suivra Ewen vers lui
		if not _own_zoom:
			_zoom_to = lerpf(WIDE_FAR, WIDE_NEAR, 0.5)
		return
	# le but est déjà bien placé : la flèche n'a pas à recentrer la vue pendant
	# qu'elle recule
	var goal: Variant = _goal(maxi(0, phase()))
	if goal is Node2D:
		_framed.append(goal as Node2D)
		_framed_cam = Vector2.INF
	if not _own_zoom:
		_zoom_to = _wide_zoom
	game.glide_camera(_wide_center(false))

# --- La vue d'ensemble -------------------------------------------------------------
## Choisit la vue d'ensemble : _wide_zoom (celui du joueur, s'il en a choisi
## un) et _wide_at, où tombe le milieu à l'écran : Ewen et son but hors des
## panneaux, le plus près possible du centre, quitte à reculer un peu. Faux
## s'il n'y a pas de place.
func _plan_wide(keep_hero: bool) -> bool:
	_replan = REPLAN
	var own: float = game._camera.zoom.x
	var gap: Vector2 = (_view_goal() - _hero_place()).abs()
	var part: Vector2 = get_viewport_rect().size * WIDE_PART
	_wide_zoom = own if _own_zoom \
		else clampf(minf(part.x / maxf(gap.x, 1.0), part.y / maxf(gap.y, 1.0)), WIDE_FAR, WIDE_NEAR)
	if keep_hero and _wide_at != Vector2.ZERO and _plan_holds(true):
		return true  # la même place convient encore : la vue ne saute pas
	var covers: Array[Rect2] = _covers()
	# à défaut de place pour tout, Ewen peut passer sous un panneau, pas le but
	for relaxed: bool in [false, true]:
		var zoom: float = _wide_zoom
		while true:
			if _place_wide(zoom, keep_hero, covers, relaxed):
				return true
			if _own_zoom or zoom <= WIDE_FAR:
				break
			zoom = maxf(WIDE_FAR, zoom * 0.85)
		_replan = REPLAN * 4.0
	_wide_at = get_viewport_rect().size * 0.5  # pas de place : au centre
	return false

## Cherche où poser le milieu de la vue à ce zoom.
func _place_wide(zoom: float, keep_hero: bool, covers: Array[Rect2], relaxed: bool) -> bool:
	var spots: Array[Vector2] = _spots()
	var goal: Array[Vector2] = _shown_goal(zoom, keep_hero)
	var ewen: Array[Vector2] = _shown_hero(zoom, keep_hero)
	var over: Array[Rect2] = []
	if not relaxed:
		over = covers
	for i in range(0, spots.size(), 3):
		var at: Vector2 = spots[i]
		if goal.all(func(p: Vector2) -> bool: return _free_on_screen(at + p, covers)) \
				and ewen.all(func(p: Vector2) -> bool: return _free_on_screen(at + p, over)):
			_wide_zoom = zoom
			_wide_at = at
			return true
	return false

## La vue choisie montre-t-elle encore tout ?
func _plan_holds(keep_hero: bool) -> bool:
	var covers: Array[Rect2] = _covers()
	return (_shown_goal(_wide_zoom, keep_hero) + _shown_hero(_wide_zoom, keep_hero)).all(func(p: Vector2) -> bool:
		return _free_on_screen(_wide_at + p, covers))

## Ce qui doit se voir, en pixels d'écran depuis le milieu de la vue : le but et
## la flèche au-dessus, Ewen des pieds à la tête ; rien pour celui des deux qui
## est trop loin.
func _shown_goal(zoom: float, keep_hero: bool) -> Array[Vector2]:
	var none: Array[Vector2] = []
	if keep_hero and not _fits(zoom):
		return none
	return _shown(_view_goal(), StoryFlag.POLE, zoom, keep_hero)

func _shown_hero(zoom: float, keep_hero: bool) -> Array[Vector2]:
	var none: Array[Vector2] = []
	if not keep_hero and not _fits(zoom):
		return none
	return _shown(_hero_place(), ActionIcons.HEAD, zoom, keep_hero)

func _shown(at: Vector2, height: float, zoom: float, keep_hero: bool) -> Array[Vector2]:
	var foot: Vector2 = (at - _wide_middle(zoom, keep_hero)) * zoom
	return [foot, foot - Vector2(0.0, height * zoom)]

func _fits(zoom: float) -> bool:
	var gap: Vector2 = (_view_goal() - _hero_place()).abs() * zoom
	var part: Vector2 = get_viewport_rect().size * WIDE_PART
	return gap.x <= part.x + 1.0 and gap.y <= part.y + 1.0

## Le milieu de ce que montre la vue. S'ils sont trop loin l'un de l'autre pour
## ce zoom : Ewen au bord, tourné vers son but (keep_hero), ou le but.
func _wide_middle(zoom: float, keep_hero: bool) -> Vector2:
	var from: Vector2 = _hero_place()
	var goal: Vector2 = _view_goal()
	if _fits(zoom):
		return (from + goal) * 0.5
	var half: Vector2 = get_viewport_rect().size * WIDE_PART * 0.5 / zoom
	return goal.clamp(from - half, from + half) if keep_hero else goal

## Où poser la caméra pour cette vue.
func _wide_center(keep_hero: bool) -> Vector2:
	return game.clamp_camera(_wide_middle(_wide_zoom, keep_hero) - (_wide_at - get_viewport_rect().size * 0.5) / _wide_zoom)

## Tant que la vue suit Ewen, c'est elle qui cadre le but.
func _bring_into_view(t: Node2D) -> void:
	if not _following and _close <= 0.0:
		super._bring_into_view(t)

## Ce que la vue montre avec Ewen : le but de la quête ; en mer, le banc où va
## sa barque, puis le port.
func _view_goal() -> Vector2:
	if current() == "peche" and _is_busy() and hero().is_aboard():
		if _boat.job == FishingBoat.Job.TO_PORT:
			return _hero_place()
		if is_instance_valid(_boat.shoal):
			return _boat.shoal.position
	return goal_place()

## Ewen ou l'armée en route, la vue les accompagne, tant que le joueur ne la
## reprend pas.
func _run_march(delta: float) -> void:
	var marching: bool = active and not waiting and _glide_wait <= 0.0 \
		and (_is_busy() or (current() == "assaut" and _is_marching()))
	if marching != _marching:
		_marching = marching
		_march_wait = LINGER if _is_marching() else HERO_LINGER
		_march_last = Vector2.INF
		_following = marching
		if marching:
			_close = 0.0
	if not _following or game.is_gliding():
		return
	_march_wait -= delta
	if _march_wait > 0.0:
		return
	var cam: Camera2D = game._camera
	if _march_joining:
		# le glissement a visé la place d'avant : on repart d'où il s'est posé
		_march_joining = false
		_march_last = cam.position
	if cam.call("is_held") or (_march_last != Vector2.INF and not cam.position.is_equal_approx(_march_last)):
		_following = false
		_close = 0.0
		return
	if _close > 0.0:
		_close -= delta / maxf(0.01, Engine.time_scale)
		if _close > 0.0:
			_march_last = cam.position
			return
		_march_last = Vector2.INF  # de loin, la vue repart d'un glissement
	_replan -= delta
	if _march_last == Vector2.INF or (_replan <= 0.0 and (_own_zoom or _wide_zoom < WIDE_NEAR or not _plan_holds(true))):
		_plan_wide(true)
	if not _own_zoom and absf(_wide_zoom / (_zoom_to if _zoom_to > 0.0 else cam.zoom.x) - 1.0) > WIDE_STEP:
		_zoom_to = _wide_zoom
	var goal: Vector2 = _wide_center(true)
	if _march_last == Vector2.INF and cam.position.distance_to(goal) > FAR:
		game.glide_camera(goal)
		_march_wait = 0.0
		_march_last = goal
		_march_joining = true
		return
	cam.position = cam.position.lerp(goal, 1.0 - exp(-FOLLOW_RATE * delta))
	_march_last = cam.position

func _attackers() -> Array[Human]:
	return game._villagers.filter(func(h: Human) -> bool:
		return h.get_siege_target() != null or h.get_attack_target() != null)

## La vue recule ou se rapproche en douceur, tant que le joueur n'y touche pas.
func _run_zoom(delta: float) -> void:
	var cam: Camera2D = game._camera
	if game.is_zooming_on():
		_zoom_to = 0.0
		_zoom_last = 0.0  # un clic sur quelqu'un : le jeu mène la vue
		return
	if _zoom_last > 0.0 and not is_equal_approx(cam.zoom.x, _zoom_last):
		_own_zoom = true
		_zoom_to = 0.0
		_close = 0.0
	if _zoom_to > 0.0:
		var z: float = lerpf(cam.zoom.x, _zoom_to, 1.0 - exp(-ZOOM_RATE * delta))
		if absf(z - _zoom_to) < 0.005:
			z = _zoom_to
			_zoom_to = 0.0
		cam.zoom = Vector2(z, z)
	_zoom_last = cam.zoom.x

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

# --- Les quêtes : faites ? ----------------------------------------------------------
func missing(_id: String) -> Dictionary:
	return {}

func site_progress(_id: String) -> int:
	return -1

## L'or de la mine du village, pas un rocher perdu plus loin.
func _in_mine(r: ResourceNode) -> bool:
	var at: Array = texts().get_value("carte", "mine", [0, 0])
	return r.resource_type == ResourceNode.Type.GOLD \
		and IsoUtils.screen_to_tile(r.position).distance_to(Vector2(float(at[0]), float(at[1]))) < MINE_TILES

# --- Où en est la quête ---------------------------------------------------------------
## Ewen fait ce que demande la quête : il y va ou il y travaille.
func _is_busy() -> bool:
	var h: Hero = hero()
	if quest != null:
		return quest.is_busy()
	match current():
		"arrivee":
			return h._moving
		"assaut":
			return h._moving and not _joined
		"retour", "kevin":
			return h._moving and (_joined or current() == "retour")
		"digue":
			return h.is_building() or h.get_build_target() != null
		"debarquement":
			return h._moving and not _joined
		"entrainement":
			return h._moving or h.is_training()
		"peche":
			return h.get_boat_target() != null or (h.is_aboard() and _boat != null and _boat.job != FishingBoat.Job.NONE)
		"or", "metal":
			var type: int = ResourceNode.Type.GOLD if current() == "or" else ResourceNode.Type.METAL
			return h._gather_type == type and h._state in [Unit.State.GOING_TO_RES, Unit.State.COLLECTING, Unit.State.GOING_TO_DEPOT]
		"recherche":
			return h.get_library_target() != null
		"forge":
			return h.is_building()
		"epee":
			return h.get_equip_target() != null
	return false

## 0, ou ASK_HERO si Ewen n'est pas sélectionné alors qu'il le faut.
func ask() -> int:
	return 0 if _has_hero() or _glide_wait > 0.0 else ASK_HERO

## Le moment de la quête : le rang de sa consigne ; ASK_HERO : Ewen n'est pas
## sélectionné alors qu'il le faut.
func phase() -> int:
	if quest != null:
		return quest.phase()
	var h: Hero = hero()
	var busy: bool = _is_busy()
	var ask: int = ask()
	match current():
		"arrivee", "or", "metal", "forge":
			return 1 if busy else ask
		"entrainement":
			if h.is_training():
				return 2
			if h._moving or not _at_flag():
				return 0 if busy else ask
			return 1 if ask == 0 else ask
		"peche":
			if not h.is_aboard():
				return 0 if busy else ask
			return 2 if busy else 1
		"recherche":
			if Techniques.current == TECHNIQUE:
				return 2
			if h.is_in_library():
				return 1
			return 0 if busy else ask
		"epee":
			var f: Forge = _the_forge()
			if f == null or (f.orders.is_empty() and not f.has_stock()):
				return 0
			if not f.has_stock():
				return 1
			return 2 if busy else (2 if ask == 0 else ask)
		"assaut":
			if _is_marching():
				return 3
			if not _joined:
				return 0 if busy else ask
			return 1 if game._selected_units.size() < SQUAD else 2
		"retour":
			if busy:
				return 1
			return 0 if not _joined else (1 if ask == 0 else ask)
		"kevin":
			if not _joined:
				return 0
			return 2 if _near_flag() else (1 if busy else (1 if ask == 0 else ask))
		"digue":
			if _line.is_laid():
				return 1 if busy or ask == 0 else ask
			return ask
		"debarquement":
			if _joined:
				return 2 if _idle_ship() != null else 3
			if busy:
				return 1
			return 1 if _has_hero() and game._selected_units.size() >= SQUAD else 0
	return 0

## Le navire de guerre, s'il a un équipage et qu'il ne se bat pas encore.
func _idle_ship() -> WarShip:
	if _assault == null or _assault.nearest() == null:
		return null
	for b: Boat in game.marine.boats:
		if b is WarShip and is_instance_valid(b) and not b.is_dead() and b.has_crew():
			return b as WarShip if (b as WarShip).get_attack_target() == null else null
	return null

func instruction_text(id: String) -> String:
	var key: String = "doigt" if touch else "souris"
	var p: int = _shown_phase
	if p == ASK_HERO:
		return str(texts().get_value("general", "reprendre_doigt" if touch else "reprendre", ""))
	var all: Variant = texts().get_value(id, key, "")
	return str((all as Array)[clampi(p, 0, (all as Array).size() - 1)] if all is Array else all) \
		.replace("{nombre}", str(_count())).replace("{total}", str(_total(id))) \
		.replace("{temps}", str(quest.seconds_left() if quest != null else 0))

func _total(id: String) -> int:
	if quest != null:
		return quest.total()
	match id:
		"metal":
			return _metal_wanted()
		"digue":
			return _line.total() if _line != null else 0
		"debarquement":
			return _assault.total() if _assault != null else 0
	return _fish_wanted()

## Le nombre de la consigne ; quand il change, le cadre se met à jour.
func _count() -> int:
	if quest != null:
		return quest.count()
	match current():
		"entrainement":
			return mini(100, floori(100.0 * _trained / _training_time()))
		"peche":
			return mini(_boat.hold, _fish_wanted()) if _boat != null and is_instance_valid(_boat) else 0
		"metal":
			return mini(game._metal, _metal_wanted())
		"recherche":
			return floori(Techniques.ratio() * 100.0) if Techniques.current == TECHNIQUE else 0
		"forge":
			var site: Building = _site("forge")
			return floori(site.progress() * 100.0) if site != null else 100
		"epee":
			var f: Forge = _the_forge()
			return floori(f.ratio() * 100.0) if f != null else 0
		"assaut":
			return game.enemy_camp.producers_left()
		"digue":
			return _line.built()
		"debarquement":
			return _assault.repulsed if _assault != null else 0
	return 0

func _training_time() -> float:
	return maxf(1.0, float(texts().get_value("general", "entrainement", 6.0)))

func is_step_done(id: String) -> bool:
	if waiting:
		return false
	if quest != null and quest.id == id:
		return quest.is_done()
	match id:
		"arrivee":
			return _near_flag() and not hero()._moving
		"entrainement":
			return _trained >= _training_time()
		"peche":
			return _delivered or (_boat == null and _free_boat() == null)
		"or":
			return _delivered
		"meteorite":
			return _sky == 2 and _sky_time <= 0.0
		"metal":
			return game._metal >= _metal_wanted()
		"recherche":
			return Techniques.is_known(TECHNIQUE)
		"forge":
			return _finished("forge") != null
		"epee":
			return hero().sky_weapon
		"assaut":
			return game.enemy_camp.finished and _fallen >= VICTORY_REST
		"retour":
			return _seen.has("scene_place") and not in_scene()
		"kevin":
			return _seen.has("scene_rencontre") and not in_scene()
		"digue":
			return _seen.has("scene_ilot") and not in_scene()
		"debarquement":
			return _seen.has("scene_mur") and not in_scene() and _assault != null and _assault.is_over()
	return false

# --- Ce qu'il faut toucher ------------------------------------------------------------
func target() -> Variant:
	if waiting or _hold > 0.0 or _glide_wait > 0.0:
		return null
	var p: int = phase()
	if p == ASK_HERO:
		return hero()
	if _is_busy() or (current() == "assaut" and p == 3):
		return null
	return _goal(p)

## Un tap ici, Ewen sélectionné, touche ce que montre la flèche : c'est un
## ordre.
func sends_to(world_pos: Vector2) -> bool:
	if not active or waiting or not _has_hero():
		return false
	var goal: Variant = target()
	if goal is Building:
		return game._building_at(world_pos) == goal
	if goal is ResourceNode:
		return game._find_resource_at(world_pos) == goal
	if goal is Boat:
		return game.marine.boat_at(world_pos, true) == goal
	if goal is DikeLine:
		return (goal as DikeLine).touch_test(world_pos)
	if goal is Extra:
		return (goal as Extra).touch_test(world_pos)
	return goal is StoryFlag and (goal as StoryFlag).touch_test(world_pos)

## Un ordre que la quête exécute elle-même : toucher le tracé pose la digue.
func takes_order(world_pos: Vector2) -> bool:
	if quest != null:
		return active and not waiting and not in_scene() and _has_hero() and quest.takes_order(world_pos)
	if not active or waiting or in_scene() or current() != "digue" or not _has_hero() \
			or _line.is_laid() or not _line.touch_test(world_pos):
		return false
	_lay_line()
	return true

## Où va l'ordre donné ici : toucher la bannière, même en haut du tissu,
## envoie Ewen à son pied.
func order_spot(world_pos: Vector2) -> Vector2:
	if active and not waiting and _flag != null and _flag.visible and _has_hero() and _flag.touch_test(world_pos):
		return _flag.position
	return world_pos

## L'ordre vise la bannière : on y va, quoi qu'il y ait à son pied. Un buisson
## qui le recouvrait prenait l'ordre à sa place, et la quête restait bloquée
## (partie du PO du 24/12). Les autres se rangent autour, Ewen va au pied.
func goes_to_flag(world_pos: Vector2) -> bool:
	if not active or waiting or _flag == null or not _flag.visible or world_pos != _flag.position \
			or not _has_hero() or hero().is_aboard() or game._hostile_unit_at(world_pos) != null:
		return false
	if game._handle_move(world_pos):
		hero().order_move(world_pos)
		game._order_reply("ordre_loin" if game.last_move_far else "ordre_deplacement", game._selected_units)
	return true

## Ce que montre la flèche à ce moment de la quête.
func _goal(p: int) -> Variant:
	if quest != null:
		return quest.goal(p)
	match current():
		"arrivee":
			return _flag
		"entrainement":
			if p != 1:
				return _flag
			return game._selection_panel._fold if game._selection_panel.collapsed else game._selection_panel._train
		"peche":
			if p == 0 or _boat == null:
				return _boat
			return _boat if not game.marine.selected.has(_boat) else game.marine.nearest_shoal(_boat.position, INF)
		"or":
			return _resource_target([hero()], _in_mine)
		"meteorite":
			return _vein() if _sky == 2 else null
		"metal":
			return _vein()
		"recherche":
			if p == 0:
				return game.libraries()[0] if not game.libraries().is_empty() else null
			return _research_target()
		"forge":
			return _site("forge")
		"epee":
			var f: Forge = _the_forge()
			if p == 1:
				return null
			if p == 0 and game._selected_building == f and f != null:
				return game._building_panel.get_forge_button("arme")
			return f
		"assaut":
			return [_flag, army_button, _next_producer(), null][clampi(p, 0, 3)]
		"retour":
			return [army_button, _flag][clampi(p, 0, 1)]
		"kevin":
			return [game.get_alarm_button(), _flag, null][clampi(p, 0, 2)]
		"digue":
			return _line if not _line.is_laid() else _line.next_site(hero().position)
		"debarquement":
			if p < 2:
				return [army_button, _flag][maxi(0, p)]
			var ship: WarShip = _idle_ship()
			if ship == null:
				return null
			return _assault.nearest() if game.marine.selected.has(ship) else ship
	return null

func _research_target() -> Variant:
	if Techniques.current == TECHNIQUE:
		return null
	var panel: ResearchPanel = game.research_panel
	if panel.visible:
		# la liste y va une fois, à l'ouverture, puis reste où on la met (#298)
		if panel.shows_button(TECHNIQUE):
			_listed = true
		elif not _listed:
			panel.scroll_to(TECHNIQUE)
		return panel.get_button(TECHNIQUE) if panel.shows_button(TECHNIQUE) or not _listed else null
	_listed = false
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

## Un bâtiment ennemi est tombé et l'armée attend : la vue va d'elle-même sur
## le suivant.
func _next_assault() -> void:
	if current() != "assaut" or phase() != 2:
		return
	var left: int = game.enemy_camp.producers_left()
	if left < _to_fell and left > 0:
		show_goal()
	_to_fell = left

func _take_army() -> void:
	if current() == "debarquement":
		game.select_army(["archer"])
	else:
		game.select_army()
	show_goal()

## « Objectif » : la vue va sur le but de la quête, à tout moment ; un cercle
## s'y referme, pour qu'on le voie même quand la vue y est déjà.
func show_goal() -> void:
	_hold = 0.0
	_close = 0.0
	_following = false
	_march_joining = false
	if not _own_zoom and game._camera.zoom.x > WIDE_NEAR:
		_zoom_to = WIDE_NEAR
	var at: Vector2 = goal_place()
	game.glide_camera(at)
	var ping := StoryPing.new()
	ping.position = at
	game._units_container.add_child(ping)

## Où se trouve le but de la quête. Un bouton à toucher ou un ouvrage en cours
## a son lieu aussi : la fiche d'Ewen, c'est Ewen ; la recherche, la
## bibliothèque ; l'épée, la forge.
func goal_place() -> Vector2:
	var place: Node2D = null
	if quest != null and quest.place() != Vector2.INF:
		return quest.place()
	match current():
		"meteorite":
			place = _vein() if _sky == 2 else null
			if place == null:
				return _impact()
		"peche":
			# à bord, tant qu'il pêche ou qu'il rentre : sa barque
			place = _goal(phase()) as Node2D if not _is_busy() and phase() != ASK_HERO else _boat
		"recherche":
			place = game.libraries()[0] if not game.libraries().is_empty() else null
		"forge":
			place = _site("forge")
		"epee":
			place = _the_forge()
		"assaut":
			place = _next_producer() if _joined else _flag
		"kevin":
			if not _joined and _herons != null:
				return _herons.fleet_place()
			place = _flag
		"digue":
			place = _line
		"debarquement":
			if _joined:
				var ship: WarShip = _idle_ship()
				return ship.position if ship != null and not game.marine.selected.has(ship) else _assault.beach()
			place = _flag
		_:
			var goal: Variant = _goal(maxi(0, phase()))
			place = goal as Node2D if goal is Node2D else null
	return place.position if place != null and is_instance_valid(place) else _hero_place()
