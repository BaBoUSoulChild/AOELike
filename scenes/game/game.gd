extends Node2D

## Taille de la carte, en tuiles de 3 m (#124) : réglée dans
## resources/echelle.cfg, lue à la création de la partie.
var MAP_W: int = Echelle.map_size().x
var MAP_H: int = Echelle.map_size().y

const TILE_W: int = 128
const TILE_H: int = 64

# Herbe : un seul pré continu découpé en losanges (tools/terrain/generate_grass.py),
# dessiné d'un seul bloc par GrassGround (#130).

const ICON_WOOD: Texture2D = preload("res://assets/shared/ui/icon_wood.png")
const ICON_GOLD: Texture2D = preload("res://assets/shared/ui/icon_gold.png")
## Le métal céleste des météorites (#77).
const ICON_METAL: Texture2D = preload("res://assets/shared/ui/icon_metal.png")
const ICON_COIN: Texture2D = preload("res://assets/shared/ui/icon_coin.png")
const ICON_STONE: Texture2D = preload("res://assets/shared/ui/icon_stone.png")
const ICON_FOOD: Texture2D = preload("res://assets/shared/ui/icon_food.png")
const ICON_POP: Texture2D = preload("res://assets/shared/ui/icon_population.png")
const ICON_MOON: Texture2D = preload("res://assets/shared/ui/sky_moon.png")
const ICON_SUN: Texture2D = preload("res://assets/shared/ui/sky_sun.png")
const PORTRAIT_VILLAGER: Texture2D = preload("res://assets/civilizations/bretons/units/villager/portrait_villager.png")
const ICON_BINOCULARS: Texture2D = preload("res://assets/shared/ui/icon_binoculars.png")
const HUD_ICON_SIZE: float = 32.0

const WOOD_COUNT: int = 15
const GOLD_COUNT: int = 8
## Carrières de pierre (#70), placées comme les rochers d'or.
const STONE_COUNT: int = 8
## Le cœur de la Maison commune : fixe sur la carte des tests ; sur une grande
## carte (#132), tiré par la génération dans le milieu de la carte.
const TC_TILE_SMALL: Vector2i = Vector2i(5, 10)
var TC_TILE: Vector2i = TC_TILE_SMALL
## Zone libre autour de la Maison commune : aucune ressource à cette distance ou
## moins (en tuiles, diagonales comprises).
const TC_FREE_RADIUS: int = 5
## Bosquets (#136) : un arbre à moins de GROVE_TILES tuiles d'un autre prend
## son espèce, avec cette probabilité.
const GROVE_TILES: float = 4.0
const GROVE_SAME_SPECIES: float = 0.7
## Marge autour de l'interface sans ressource dans la vue de départ (pixels).
const START_UI_MARGIN: float = 8.0
## Hors de la carte : une brume lilas unie (rampe « Brume », nouveau style :
## pas de noir dans le décor).
const COLOR_OUTSIDE_MAP: Color = Color("b2a2c4")
## Villageois de départ : autour de la Maison commune, côté écran (devant lui).
const START_OFFSETS: Array[Vector2i] = [Vector2i(4, 2), Vector2i(4, 1), Vector2i(2, 4)]

const VILLAGER_SCENE: PackedScene = preload("res://scenes/entities/villager.tscn")
## Plafond de la population (#90) : la Maison commune donne 10 places, chaque
## maison 5 de plus, jamais plus de 50 en tout.
const POP_LIMIT: int = 50
## Réserves du départ (#148) : réglées dans resources/carte.cfg, section
## [reserves] (200 bois et 200 nourriture, décision du PO du 16/12).
var STARTING_WOOD: int = Carte.starting_stock("bois")
var STARTING_FOOD: int = Carte.starting_stock("nourriture")
const STARTING_VILLAGERS: int = 3
const MSG_DEPLETED: String = "Ressource épuisée"
const MSG_ATTACKED: String = "Un villageois est attaqué"
## Boutons de production : largeur minimale, et la place du portrait
## (icône de 44 px) et des marges à côté du texte.
const PRODUCE_BUTTON_WIDTH: float = 300.0
const PRODUCE_ICON_ROOM: float = 72.0
const MSG_NO_REPAIR_WOOD: String = "Plus de bois : la réparation s'arrête"
## Ordre de soin refusé faute de matériaux (#155) : « Il faut du bois pour
## entretenir la maison ».
const MSG_CARE_MISSING: String = "Il faut %s pour %s %s"
const MSG_NOBODY_FOR_UPKEEP: String = "Personne n'est disponible pour l'entretien"
const MSG_RUIN_NO_REPAIR: String = "Une ruine ne se répare pas"
## Construction (#53) : le fantôme est rouge, la pose est refusée.
const MSG_NO_ROOM: String = "Emplacement occupé"
## Recherche de chemin (#131) : destination enfermée, ou grand détour (un
## chemin une fois et demie plus long que la ligne droite, au-delà de 12 m).
const MSG_ISLAND: String = "La mer vous en sépare : il faut un bateau"
const MSG_NO_DEPOT: String = "Pas de dépôt de ce côté de la mer"
const MSG_NO_PATH: String = "Impossible d'y aller : le passage est bouché"
## Grottes (#133) : les refus d'abri.
const MSG_CAVE_DEN: String = "Une meute vit dans cette grotte"
const MSG_CAVE_FULL: String = "La grotte est pleine (%d places)"
const DETOUR_RATIO: float = 1.5
const DETOUR_MIN_METRES: float = 12.0
var last_move_detour: bool = false
## Un ordre de déplacement lointain (#132) : 60 m ou plus.
const FAR_ORDER_METRES: float = 60.0
var last_move_far: bool = false
## Débogage (#45) : F4 inflige ces dégâts à la Maison commune, tant que la faction
## ennemie (#56) n'existe pas.
const DEBUG_TC_DAMAGE: float = 100.0
## Alerte d'attaque : au plus une toutes les 10 secondes de jeu.
const ATTACK_ALERT_COOLDOWN: float = 10.0
## Meutes de sangliers (#42) : chacune vit autour d'un arbre, loin du
## village. Ces arbres comptent parmi les WOOD_COUNT.
const PACK_COUNT: int = 3
## Buissons de baies (#103) : un bosquet, comme dans Age of Empires II,
## à quelques tuiles de la Maison commune et loin des meutes (provisoire).
const BERRY_COUNT: int = 6
## (en tuiles, comptées en carré ; en mètres dans resources/distances.cfg, #129)
var BERRY_MIN_TC_DISTANCE: int = Distances.whole_tiles("depart", "baies_min", 15.0)
var BERRY_MAX_TC_DISTANCE: int = Distances.whole_tiles("depart", "baies_max", 21.0)
## Distance minimale (tuiles) entre un buisson et l'arbre d'une meute.
var BERRY_DEN_DISTANCE: float = BoarPack.LEASH_TILES + Distances.tiles("meute", "baies_marge", 3.0)
## Marge (pixels) entre un buisson et le bord de l'écran de départ.
const BERRY_VIEW_MARGIN: float = 60.0
## Places du bosquet autour de sa première tuile, dans l'ordre.
const BERRY_OFFSETS: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 0), Vector2i(0, -1),
	Vector2i(2, 0), Vector2i(0, 2), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(2, 1), Vector2i(1, 2),
]
## Un arbre de meute est à 27 m au moins de la Maison commune (9 tuiles, en carré)…
var DEN_MIN_TC_DISTANCE: int = Distances.whole_tiles("depart", "repaire_min", 27.0)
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

var _villagers: Array[Human] = []
var _selected_units: Array[Human] = []
var _town_center: TownCenter = null
## Tous les bâtiments, Maison commune compris, chantiers aussi (#53).
var _buildings: Array[Building] = []
var _selected_building: Building = null
## Construction (#53) : le menu, la fiche du bâtiment sélectionné, et la
## pose d'un chantier (bâtiment choisi, bâtisseurs, fantôme).
var _build_menu: BuildMenu = null
var _building_panel: BuildingPanel = null
var _placing: String = ""
## Le matériau choisi dans le menu (#70).
var _placing_material: String = "bois"
var _placing_builders: Array[Human] = []
var _ghost: PlacementGhost = null
var _ghost_tile: Vector2i = Vector2i.ZERO
var _ghost_has_spot: bool = false
## Au doigt : un tap place le fantôme, puis on valide ou on annule.
var _place_confirm: Button = null
var _place_cancel: Button = null
## Coin de la colonne de gauche (fiches, menu, production), sous le bandeau.
var _left_column: Vector2 = Vector2.ZERO

var _wood: int = STARTING_WOOD
var _gold: int = Carte.starting_stock("or")
var _stone: int = Carte.starting_stock("pierre")
## Le métal céleste (#77) : rare, laissé par les météorites ; il servira à
## forger armes et armures (#86). Montré dans la barre dès qu'on en a eu.
var _metal: int = 0
var _metal_seen: bool = false
## Le trésor du village (#87) : ses pièces ; montré dès qu'il en a eu.
var _coins: int = 0
var _coins_seen: bool = false
## Nourriture (#52) : baies, carcasses, gibier, fermes. Elle paie le
## villageois (#148), le soldat et le chevalier, et le village la mange (#68).
var _food: int = STARTING_FOOD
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
## Tolérance du tap au doigt (#120), en pixels de l'écran : un tap qui ne
## touche personne prend le personnage du joueur le plus proche dans ce rayon.
const TAP_RADIUS: float = 24.0
## Au doigt, un animal se touche dans un carré d'au moins TOUCH_MIN_PX pixels
## d'écran, même tout petit (#127 : le lapin fait 30 cm).
const TOUCH_MIN_PX: float = 44.0
## À la souris, un personnage se clique dans un carré d'au moins
## MOUSE_MIN_PX pixels d'écran : vu de loin, il n'en fait qu'une douzaine
## (audit de la V1, #166).
const MOUSE_MIN_PX: float = 24.0
## Transparence (#128) : un arbre ou un bâtiment dessiné devant un des
## personnages du joueur s'efface en partie, pour qu'on le voie derrière.
## Le clic, lui, reste au premier plan.
const SEE_THROUGH_ALPHA: float = 0.45
const SEE_THROUGH_EVERY: float = 0.1
## Vitesse du fondu, en opacité par seconde.
const SEE_THROUGH_FADE: float = 4.0
## Points du corps testés : le ventre et la tête, au-dessus des pieds.
const SEE_THROUGH_PROBES: Array[Vector2] = [Vector2(0.0, -22.0), Vector2(0.0, -44.0)]
## Le mode « Multi-sélection » au doigt (#121) : ouvert par un appui long sur
## un personnage, chaque tap ajoute ou retire un personnage.
var _multi_select: bool = false
var _multi_bar: MultiSelectBar = null
## Vibration courte à l'ouverture du mode (millisecondes).
const MULTI_VIBRATE_MS: int = 40
var _last_select_pos: Vector2 = Vector2.INF
var _skip_next_release: bool = false
var _touch_start_ms: int = 0
var _drag_select_active: bool = false
var _drag_select_start: Vector2 = Vector2.ZERO
var _select_rect: Panel = null
var _wood_value: Label = null
var _gold_value: Label = null
var _metal_value: Label = null
var _metal_icon: TextureRect = null
var _coin_value: Label = null
var _coin_icon: TextureRect = null
var _stone_value: Label = null
var _food_value: Label = null
var _pop_value: Label = null
## Instructions (en bas) et notifications (toasts, en haut à droite) : #61.
var _help: HelpBar = null
var _toasts: ToastStack = null
## Vrai si le joueur utilise le doigt : les instructions parlent de taps.
var _touch_mode: bool = false
var _lod: LodLayer = null
var _action_icons: ActionIcons = null
var _see_through_timer: float = 0.0
## Les dessins qui couvrent un des siens en ce moment (Sprite2D → vrai).
var _covers: Dictionary = {}
## Les dessins en cours de fondu (Sprite2D → vrai).
var _fading: Dictionary = {}
var _production_bar: ProgressBar = null
## Fiche du personnage sélectionné (#62).
var _selection_panel: SelectionPanel = null
## Essai du combat (#39) : fait apparaître un sanglier (rectangle brun).
## Temps de jeu écoulé (secondes) et dernière alerte d'attaque.
var _clock: float = 0.0
var _last_attack_alert: float = -INF
var _queue_badge: Label = null
## Le bouton « Produire artisan » (#54), sous celui du villageois, avec sa
## barre et sa pastille.
var _artisan_button: Button = null
var _artisan_bar: ProgressBar = null
var _artisan_badge: Label = null
## Les boutons de production de toutes les classes (#46) : classe →
## [bouton, barre, pastille]. Ceux d'un bâtiment s'affichent quand il est
## sélectionné.
var _product_buttons: Dictionary = {}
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
## Faux pour une partie où tous les arbres sont de jeunes chênes (tests, #126, #136).
var tree_sizes: bool = true
## Zoom de départ (recette du sprint 14) : au zoom 1, la Maison commune de 18 m
## remplissait l'écran ; à 0,5 on voit le village et ses abords. Les tests
## partent au zoom 1.
## Hors de l'écran, les dessins dorment (#130) : les personnages ne sont plus
## animés au-delà de AWAKE_MARGIN pixels d'écran du bord. Les tests
## l'éteignent par défaut (wants_sleep()).
var sleep_offscreen: bool = true
const AWAKE_MARGIN: float = 160.0
## Les arbres et rochers hors de l'écran, que le moteur ignore (22/12).
var _culler: OffscreenCuller = null
## Zoom de départ : 0,7 depuis le sprint 18 (#151, bilan avant la V1 : à 0,5
## un villageois ne faisait qu'une vingtaine de pixels).
const START_ZOOM: float = 0.45
var start_zoom: float = START_ZOOM
## Usure des bâtiments (#55). Les tests l'éteignent par défaut, pour garder
## des dégâts exacts.
var wear: bool = true
## Faux : personne ne mange (#68). Les tests le coupent par défaut, avec
## les jauges de la vie.
var eating: bool = true
## Souffrance (#68) : dernier toast pour chaque personnage (temps de jeu).
var _suffer_told: Dictionary = {}
const SUFFER_TOAST_PAUSE: float = 120.0
## Nourriture mangée par mois (#68), affichée à côté du compteur.
var _food_use: Label = null
## Le décor vivant (#51) et le petit gibier (lapins, cerfs). Les tests les
## coupent par défaut.
var living_world: bool = true
var small_game: bool = true
## Naissances et arrivées des animaux (#69). Les tests les coupent.
var renewal: bool = true
var wildlife_renewal: Wildlife = null
var _ambience: Ambience = null
var _fps_label: Label = null
## Petit gibier au départ (#51) : lapins loin du village, cerfs à l'orée
## des arbres.
const RABBIT_COUNT: int = 4
const DEER_COUNT: int = 3
var GAME_MIN_TC_DISTANCE: int = Distances.whole_tiles("depart", "gibier_min", 21.0)
var _small_game: Array[SmallGame] = []
var _packs: Array[BoarPack] = []
## Les grottes de la carte (#133), celle qui est sélectionnée, sa fiche.
var _caves: Array[Cave] = []
## La mini-carte (#134).
var _mini_map: MiniMap = null
var _mini_touch: bool = false
var _selected_cave: Cave = null
var _cave_panel: CavePanel = null
var _caves_seen: Dictionary = {}
var _caves_freed: Dictionary = {}
var _packs_seen: Dictionary = {}
var _pack_sight_timer: float = 0.0
## Deuil (#83) : un camarade à cette distance ou moins pleure le mort.
## Le temps qui passe (#57) : l'horloge, la lumière du soleil (qui teinte
## tout le monde, pas l'interface), l'horloge du bandeau, le menu de la
## partie (vitesse de jeu, ambiance) et les lucioles.
var clock: GameClock = null
var _daylight: CanvasModulate = null
var _clock_display: ClockDisplay = null
var _clock_refresh: float = 0.0
var _game_menu: GameMenu = null
var _fireflies: Fireflies = null
var _shelter_refresh: float = 0.0
## La météo (#58) : le temps qu'il fait, ce qu'il montre à l'écran (sous
## l'interface) et sur le sol. Les tests la gardent au grand soleil.
var weather: Weather = null
## La musique et les bruitages (8 bits) : le chef d'orchestre. Absent de la
## carte de l'écran titre (showcase), qui reste muette.
var music: Music = null
## Les sons de la nature (#59) : vent, pluie, oiseaux, grillons.
var nature_sound: AmbientSound = null
## Le climat de la carte (#72), choisi à l'écran titre : il décide des
## saisons, de leur météo, de leur froid et du décor.
var climate: Climate = null
## Les sentiers (#97) : l'herbe s'use là où l'on passe souvent.
var trails: Trails = null
var _season_refresh: float = 0.0
## La neige posée sur le monde (0 à 1) : celle de la saison (climats.cfg,
## clé « neige ») ou celle qui vient de tomber, la plus forte des deux.
## Les toits la reprennent (Building.roof_snow), le décor aussi.
var snow_level: float = 0.0
const SEASON_REFRESH: float = 1.0
var _season_key: Vector2 = Vector2(-1.0, -1.0)
var weather_changes: bool = true
var _weather_fx: WeatherFX = null
var _ground: GroundOverlay = null
var _grass: GrassGround = null
var _weather_rng := RandomNumberGenerator.new()
const CLOCK_REFRESH: float = 0.5
const CLOCK_HEIGHT: float = 32.0
const SHELTER_REFRESH: float = 1.0
const MSG_NIGHT: String = "La nuit tombe"

## Deuil (#83) : les villageois à cette distance, en mètres au sol (#124,
## resources/distances.cfg).
var MOURN_DISTANCE: float = Distances.metres("village", "deuil", 15.0)
## Victoire (#83) : les villageois à cette distance (en mètres au sol)
## se réjouissent.
var JOY_DISTANCE: float = Distances.metres("village", "joie", 15.0)

func _ready() -> void:
	RenderingServer.set_default_clear_color(COLOR_OUTSIDE_MAP)
	Settings.ensure_loaded()
	# la recherche (#85) : une partie neuve ne sait rien (la sauvegarde la
	# remplit ensuite)
	Techniques.reset()
	Trade.reset()
	Trade.stock_of = stock
	Trade.heads = population_used
	Taxes.reset()
	_apply_charte_theme()
	# « Continuer » (#152) : la carte, le mode et la difficulté de la partie
	# enregistrée, avant de poser la carte
	# la vitrine de l'écran titre ne touche ni à la partie enregistrée, ni au
	# tutoriel demandé
	var resume: Dictionary = {} if showcase else SaveGame.pending
	if not showcase:
		SaveGame.pending = {}
	_resuming = not resume.is_empty()
	# le lieu du mode Histoire (#270), avant sa carte
	StoryWorld.here = str(resume.get("lieu", StoryWorld.HOME))
	var untouched: bool = resume.is_empty() or bool(resume.get("neuf", false))
	if resume.is_empty() and autosave and not showcase:
		SaveGame.forget_places()
	if _resuming:
		SaveGame.prepare(self, resume)
		Settings.tutorial_requested = false
	# le tutoriel (#149), demandé à l'écran titre : sans meutes ni gibier,
	# rien ne vient gêner la joueuse qui apprend
	if mode == "" and Settings.tutorial_requested and not showcase:
		mode = MODE_TUTORIAL
	if not showcase:
		Settings.tutorial_requested = false
	if mode == MODE_TUTORIAL:
		wildlife = false
		small_game = false
	# le mode, avant de dessiner la carte : la Conquête (#80) y réserve le camp
	if mode == "":
		mode = Settings.mode
	# l'Histoire : une ville paisible le temps de la démonstration, ni meutes,
	# ni usure, ni tempête, ni repas (tant de monde viderait les réserves)
	if mode == MODE_STORY:
		_grass_tint = Color(str(StoryWorld.map_value("herbe", "#ffffff00")))
		var size: Vector2i = StoryWorld.map_size(Vector2i(MAP_W, MAP_H))
		MAP_W = size.x
		MAP_H = size.y
		eating = false
		wildlife = false
		wear = false
		weather_changes = false
		pop_limit = StoryVillage.pop_limit()
	Conditions.reset()
	# l'index spatial des ressources (#130), avant qu'elles soient posées
	ResourceNode.index = SpatialGrid.new()
	_culler = OffscreenCuller.new(ResourceNode.index)
	Trails.soggy.clear()
	Unit.crowd = SpatialGrid.new()
	# la grille de la recherche de chemin (#131), avant les obstacles
	_build_path_grid()
	_build_clock()
	_build_weather()
	_build_climate()
	_plan_map()
	_generate_tilemap()
	_build_caravan()
	_build_ground()
	_build_marine()
	_register_water()
	_build_trails()
	_spawn_town_center()
	# le camp ennemi (#80), avant les arbres et les rochers
	if has_enemy_camp():
		_spawn_enemy_camp()
	# l'interface avant les ressources : sa place est réservée
	_setup_produce_button()
	_build_resource_bar()
	_build_clock_display()
	_build_help_and_toasts()
	_build_narration()
	_spawn_resources()
	marine.place_shoals()
	if mode == MODE_STORY and untouched:
		StoryVillage.new(self).build()
	else:
		_spawn_starting_villagers()
	if small_game:
		_spawn_small_game()
	_build_fireflies()
	_build_ambience()
	_build_wildlife()
	_build_lod()
	apply_season()
	_setup_camera_limits()
	_update_help()
	_update_resource_label()
	_build_game_menu()
	_back_button.pressed.connect(_game_menu.toggle)
	_fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	_produce_button.pressed.connect(_on_produce_pressed)
	_artisan_button.pressed.connect(_on_produce_artisan_pressed)
	_build_select_rect()
	_build_mini_map()
	_build_goal()
	_set_narrator_blockers()
	if showcase:
		_setup_showcase()
	elif resume.is_empty():
		narrate("debut", {"baies": _announce_berries() if mode != MODE_TUTORIAL else ""})
	else:
		SaveGame.apply(self, resume)
		if resume.has("voyageurs"):
			_arrive()
		else:
			notify(ToastStack.Category.PRODUCTION, "Partie reprise : %s" % clock.date_text())
	if mode == MODE_STORY and not showcase:
		_dress_place()
	if not showcase:
		_build_music()
	_setup_autosave()
	if OS.has_feature("web") and not showcase:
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

## La vitrine de l'écran titre : la carte vit derrière le menu, sans
## interface, sans commandes ni sauvegarde ; la caméra est menée par
## `TitleBackdrop`.
var showcase: bool = false

func _setup_showcase() -> void:
	$UILayer.visible = false
	# l'interface cachée ne travaille plus : du calcul en moins
	$UILayer.process_mode = Node.PROCESS_MODE_DISABLED
	set_process_input(false)
	set_process_unhandled_input(false)
	_camera.set_process_input(false)
	_camera.set_process_unhandled_input(false)

func _on_back_pressed() -> void:
	save_now()
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://scenes/main/main.tscn")

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	Unit.awake_rect = Rect2()
	Unit.care_point = Vector2.INF
	if PathGrid.current == path_grid:
		PathGrid.current = null
		PathGrid.sea = null

# -------------------------------------------------------------------------------
# Le temps qui passe (#57)
# -------------------------------------------------------------------------------
## Couleurs vives (retour du test de la V1) : une passe sur l'image du monde,
## entre le monde et l'interface ; « D'origine » dans les réglages la coupe.
## Nouveau style : elle avive surtout les couleurs passées (vibrance).
## Dosage franc : à 0,2 / 1 / 1,03 l'écart avec les dessins d'origine était
## de 1,5 %, et le PO ne voyait pas la différence.
const COLOR_VIBRANCE: float = 0.6
const COLOR_SATURATION: float = 1.1
const COLOR_CONTRAST: float = 1.06
var color_grade: ColorRect = null

func _build_color_grade() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Couleurs"
	layer.layer = 5  # sous l'interface (UILayer : 10)
	add_child(layer)
	color_grade = ColorRect.new()
	color_grade.set_anchors_preset(Control.PRESET_FULL_RECT)
	color_grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://scenes/world/color_grade.gdshader")
	mat.set_shader_parameter("vibrance", COLOR_VIBRANCE)
	mat.set_shader_parameter("saturation", COLOR_SATURATION)
	mat.set_shader_parameter("contrast", COLOR_CONTRAST)
	color_grade.material = mat
	layer.add_child(color_grade)
	apply_colors()

func apply_colors() -> void:
	if color_grade != null:
		color_grade.visible = Settings.vivid_colors

func _build_clock() -> void:
	clock = GameClock.new()
	clock.name = "Horloge"
	add_child(clock)
	_daylight = CanvasModulate.new()
	_daylight.name = "Lumiere"
	add_child(_daylight)
	_build_color_grade()
	apply_game_speed()
	clock.night.connect(_on_night)
	clock.dawn.connect(_on_dawn)
	clock.new_month.connect(_on_new_month)
	clock.new_life_period.connect(_on_new_life_period)

# -------------------------------------------------------------------------------
# La météo (#58)
# -------------------------------------------------------------------------------
func _build_weather() -> void:
	weather = Weather.new()
	weather.name = "Meteo"
	weather.running = weather_changes
	add_child(weather)
	weather.changed.connect(_on_weather_changed)
	weather.lightning.connect(_on_lightning)
	_weather_fx = WeatherFX.new()
	_weather_fx.name = "EffetsMeteo"
	add_child(_weather_fx)
	_weather_rng.randomize()

# -------------------------------------------------------------------------------
# Le climat et les saisons (#72)
# -------------------------------------------------------------------------------
func _build_climate() -> void:
	climate = Climate.make(Settings.climate)
	clock.new_season.connect(_on_new_season)
	weather.season_weights = climate.weather_weights(clock.season_index())

## Le nom de la saison en cours (« Printemps »).
func season_name() -> String:
	return climate.season_name(clock.season_index())

## Où en est le passage à la saison en cours (0 à 1, Climate.change_progress).
func season_progress() -> float:
	return Climate.change_progress(clock.months_into_season(), clock.seasons_elapsed() == 0)

## Le décor de la saison : la teinte de l'herbe, l'aspect des arbres (un par
## un pendant le premier mois), les feuilles qui tombent, les insectes.
## Sans `force`, les arbres ne sont revus que si la saison ou son
## avancement ont changé : sur une grande carte, des milliers d'arbres (#130).
func apply_season(force: bool = true) -> void:
	var season: int = clock.season_index()
	var progress: float = season_progress()
	ResourceNode.crops_grow = climate.crops_grow(season)
	ResourceNode.berry_factor = climate.berry_factor(season)
	Shoal.factor = climate.fish_factor(season)
	if _ground != null:
		_ground.set_season(climate.grass_tint_at(season, progress) if _grass_tint.a <= 0.0 else _grass_tint)
	var key := Vector2(season, progress)
	if force or key != _season_key:
		_season_key = key
		for n: ResourceNode in _resource_nodes:
			if is_instance_valid(n) and (n.is_tree() or n.berries):
				n.set_look(climate.tree_look_at(season, progress, n.season_turn))
	var insects: bool = climate.insects(season)
	if _ambience != null:
		_ambience.autumn = climate.falling_leaves(season)
		_ambience.insects = insects
	if _fireflies != null:
		_fireflies.season_ok = insects

## Nouvelle saison : sa météo, un toast, et le narrateur explique ce qu'elle
## change, la première fois.
func _on_new_season(season: int) -> void:
	weather.season_weights = climate.weather_weights(season)
	notify(ToastStack.Category.WORLD, climate.announce(season), Vector2.INF)
	narrate("saison_" + climate.season_id(season))
	apply_season()
	if not climate.crops_grow(season) and not farms().is_empty():
		narrate("hiver_fermes")
	_clock_display.refresh(season_name(), weather.display_name(), weather.icon())

## Les sentiers (#97) : le compte des passages, et le sol qui s'use.
func _build_trails() -> void:
	trails = Trails.new()
	trails.name = "Sentiers"
	add_child(trails)
	trails.setup(MAP_W, MAP_H)
	_ground.set_wear(trails.texture, false)
	trails.changed.connect(_on_trail_changed)
	clock.new_life_period.connect(func(_p: int) -> void: trails.regrow())

func _on_trail_changed(_tile: Vector2i, state: int) -> void:
	_ground.set_wear(trails.texture, trails.any_wear())
	if state == Trails.State.PATH:
		narrate("sentier")

## Le sol par-dessus l'herbe : neige, flaques, herbe jaunie.
func _build_ground() -> void:
	_ground = GroundOverlay.new()
	_ground.name = "Sol"
	_map_container.add_child(_ground)
	_ground.setup(MAP_W, MAP_H)
	if plan != null:
		_ground.set_terrain(ImageTexture.create_from_image(plan.ground_image()))

## Ce que la météo change en ce moment, ajouté à la nuit (#57).
func _apply_weather() -> void:
	var w: Weather = weather
	var heat: float = w.amount(Weather.Kind.HEAT)
	Conditions.light = clock.light_color() * w.tint()
	Conditions.move = w.effect("deplacement")
	# la canicule ralentit la récolte en plein soleil seulement
	Conditions.harvest = lerpf(w.effect("recolte"), 1.0, Conditions.darkness * heat)
	var fog: float = w.amount(Weather.Kind.FOG) * Weather.fog_density(clock.time_of_day())
	Conditions.sight = lerpf(1.0, Weather._fx(Weather.Kind.FOG, "vue", 1.0), fog)
	Conditions.wear = w.effect("usure")
	Conditions.cold = maxf(Conditions.cold, w.effect("froid"))
	Conditions.fatigue = lerpf(1.0, Conditions.COLD_FATIGUE, Conditions.cold) * w.effect("fatigue")
	var rain: float = w.amount(Weather.Kind.RAIN) + 2.0 * w.amount(Weather.Kind.STORM)
	var snow: float = w.amount(Weather.Kind.SNOW)
	if _ambience != null:
		_ambience.cloudiness = w.cloudiness()
		_ambience.wind = w.wind()
		_ambience.wet = rain + snow > 0.3
		_ambience.snow_cover = w.snow_cover
	_ground.set_weather(w.snow_cover, w.wetness, w.dryness)
	snow_level = maxf(climate.snow_at(clock.season_index(), season_progress()), w.snow_cover)
	Building.roof_snow = snow_level
	# et sur les rochers, les buissons et la grotte (ResourceNode.SNOW_MATERIAL)
	ResourceNode.set_snow(snow_level)
	_weather_fx.show_weather(rain, snow, fog, heat * (1.0 - Conditions.darkness), w.wind(), Conditions.light)

## Nouveau temps : un toast avec son icône, et le narrateur explique ce
## qu'il change, la première fois.
func _on_weather_changed(kind: Weather.Kind) -> void:
	notify(ToastStack.Category.WORLD, Weather.ANNOUNCES[kind], Vector2.INF, Weather.ICONS[kind])
	narrate("meteo_" + Weather.id_of(kind))
	_clock_refresh = 0.0
	if _ambience != null:
		_ambience.refresh_sky()

## Un éclair (#58) : l'écran blanchit. Parfois, la foudre frappe un bâtiment
## mal entretenu (dégâts) ou un arbre (il perd la moitié de son bois).
func _on_lightning(strike: bool) -> void:
	play_sfx("foudre")
	_weather_fx.lightning()
	if strike:
		lightning_strike()

func lightning_strike() -> Node2D:
	var weak: Array[Building] = []
	for b: Building in _buildings:
		if is_instance_valid(b) and b.built and not b.is_ruined() and b.is_neglected():
			weak.append(b)
	var trees: Array[ResourceNode] = []
	for n: ResourceNode in _resource_nodes:
		if is_instance_valid(n) and n.is_tree() and not n.is_depleted() and n.quantity >= 2:
			trees.append(n)
	if not weak.is_empty() and (trees.is_empty() or _weather_rng.randf() < 0.5):
		var b: Building = weak[_weather_rng.randi() % weak.size()]
		b.take_damage(float(Weather.cfg().get_value("foudre", "degats", 40)))
		notify(ToastStack.Category.ALERT, "La foudre frappe %s" % b.the_name(), b.position)
		narrate("foudre", {"cible": b.the_name()})
		return b
	if trees.is_empty():
		return null
	var t: ResourceNode = trees[_weather_rng.randi() % trees.size()]
	t.collect(t.quantity / 2)
	notify(ToastStack.Category.WORLD, "La foudre frappe un arbre", t.position, Weather.ICONS[Weather.Kind.STORM])
	narrate("foudre", {"cible": "un arbre"})
	return t

## Vitesse de jeu (#57) : elle accélère tout le jeu à la fois (le temps du
## moteur), horloge comprise.
func apply_game_speed() -> void:
	Engine.time_scale = Settings.speed_scale()

func _build_clock_display() -> void:
	_clock_display = ClockDisplay.new()
	_clock_display.setup(clock)
	# en haut à droite, sous les boutons ; les toasts passent dessous
	_clock_display.anchor_left = 1.0
	_clock_display.anchor_right = 1.0
	_clock_display.offset_right = -8.0
	_clock_display.offset_left = -8.0
	_clock_display.offset_top = _fullscreen_button.offset_bottom + 4.0
	_clock_display.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	$UILayer.add_child(_clock_display)

func _build_game_menu() -> void:
	_game_menu = GameMenu.new()
	$UILayer.add_child(_game_menu)
	_game_menu.speed_changed.connect(apply_game_speed)
	_game_menu.ambience_changed.connect(apply_ambience)
	_game_menu.quit_requested.connect(_on_back_pressed)
	_game_menu.map_seed = map_seed
	_game_menu.replay_requested.connect(replay_map)
	# la pause (#146) : le menu ouvert arrête le jeu, « Reprendre » le relance
	_game_menu.opened.connect(func() -> void: set_paused(true))
	_game_menu.closed.connect(func() -> void: set_paused(false))
	_pause_banner = PauseBanner.new()
	_pause_banner.name = "Pause"
	$UILayer.add_child(_pause_banner)
	_pause_banner.escape_free = func() -> bool:
		return not (_encyclopedia.visible or _chronicle.visible or (world_map != null and world_map.visible) or (research_panel != null and research_panel.visible))
	_pause_banner.toggle_requested.connect(toggle_pause)
	# au-dessus des fiches, du menu Construire et du tutoriel, pour qu'on le
	# voie (recette du sprint 17 : il passait dessous) ; il s'efface derrière
	# l'encyclopédie et la chronique, et n'est pas montré avec le menu ni
	# sur l'écran de fin
	_pause_banner.covered = func() -> bool:
		return _encyclopedia.visible or _chronicle.visible or (world_map != null and world_map.visible)
	$UILayer.move_child.call_deferred(_pause_banner, -1)
	# l'encyclopédie et la chronique arrêtent le jeu pendant la lecture (#84) :
	# refermées, la pause de la joueuse reste en place
	_encyclopedia.closed.connect(_apply_pause)
	_chronicle.closed.connect(_apply_pause)
	# ces boutons restent utilisables pendant la pause
	for b: Control in [_back_button, _pause_button, _fullscreen_button, _encyclopedia_button, _chronicle_button]:
		b.process_mode = Node.PROCESS_MODE_ALWAYS
		_darken_button(b as Button)

## La charte de l'interface (§ 12.7) : chaque élément de premier niveau de
## la couche d'interface reçoit le thème de la partie (`Charte.game_theme`),
## ceux de la scène comme ceux ajoutés ensuite.
func _apply_charte_theme() -> void:
	var layer: CanvasLayer = $UILayer
	for c: Node in layer.get_children():
		_give_charte_theme(c)
	layer.child_entered_tree.connect(_give_charte_theme)

func _give_charte_theme(n: Node) -> void:
	if n is Control and (n as Control).theme == null:
		(n as Control).theme = Charte.game_theme()

## Un voile prune sous le bandeau des ressources et les boutons du jeu
## (#179, charte § 12.7) : ils se lisent aussi sur la forêt.
static func hud_box(_color: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	return Charte.hud_button_box("normal")

func _darken_button(b: Button) -> void:
	if b == null:
		return
	Charte.style_hud_button(b)

# -------------------------------------------------------------------------------
# La pause (#146)
# -------------------------------------------------------------------------------
## Pendant la pause, rien ne bouge : personnages, production, calendrier,
## météo, vagues. On lit l'encyclopédie et la chronique, on ne donne pas
## d'ordre (le jeu ne reçoit plus les clics). Le menu de la partie met aussi
## le jeu en pause. La vitesse de jeu (#57) n'y est pour rien : elle reste
## réglée à son niveau.
var _pause_banner: PauseBanner = null
var _pause_button: Button = null
## La pause demandée par la joueuse (touche, bouton ou menu ouvert).
var _player_paused: bool = false
const PAUSE_TEXT: String = "Pause"  # sans ⏸ : la police du web ne l'a pas (recette du sprint 17)
const RESUME_TEXT: String = "▶ Reprendre"

## Vrai pendant la pause demandée par la joueuse (pas l'écran de fin, ni la
## seule lecture de l'encyclopédie).
func is_paused() -> bool:
	return _player_paused and not game_over

## Arrête ou relance le jeu. Sans effet une fois la partie finie : l'écran
## de fin garde le jeu arrêté.
func set_paused(on: bool) -> void:
	if game_over or _player_paused == on:
		return
	if on:
		# un rectangle de sélection en cours s'arrête là
		_drag_select_active = false
		_select_rect.visible = false
	_player_paused = on
	_apply_pause()
	if not on and _game_menu.visible:
		_game_menu.close()

## Le jeu est arrêté pendant la pause, et pendant la lecture de
## l'encyclopédie ou de la chronique.
func _apply_pause() -> void:
	if game_over:
		return
	get_tree().paused = _player_paused or _encyclopedia.visible or _chronicle.visible \
		or (world_map != null and world_map.visible)
	_refresh_pause()

## P, Échap ou le bouton : la pause, ou la reprise. Menu ouvert, on le ferme
## (ce qui relance le jeu).
func toggle_pause() -> void:
	if _game_menu.visible:
		_game_menu.close()
		return
	set_paused(not _player_paused)

func _refresh_pause() -> void:
	var on: bool = is_paused()
	_pause_button.text = RESUME_TEXT if on else PAUSE_TEXT
	_pause_banner.set_touch(_touch_mode)
	# le menu ouvert dit déjà que le jeu est arrêté
	_pause_banner.show_banner(on and not _game_menu.visible)

func get_pause_banner() -> PauseBanner:
	return _pause_banner

func get_pause_button() -> Button:
	return _pause_button

## « Rejouer cette carte » (#132) : une nouvelle partie sur la même graine.
func replay_map() -> void:
	prepare_replay()
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

## La même carte, et le tutoriel rejoué s'il était en cours : sans cela,
## « Rejouer cette carte » lançait une partie de Survie (recette du sprint 17).
func prepare_replay() -> void:
	# la carte de l'Histoire est la sienne : elle ne sert pas aux autres modes
	if mode != MODE_STORY:
		Settings.map_seed = map_seed
	Settings.tutorial_requested = mode == MODE_TUTORIAL
	# le mode de cette partie, même reprise d'une sauvegarde (#80)
	if mode in Settings.MODES:
		Settings.mode = mode

## Le décor vivant (#51) : sous les personnages pour ce qui est au sol
## (touffes, poussière, ombres des oiseaux), au-dessus pour le reste.
## La vue de loin (#128) : pastilles et icônes sous LodLayer.LOD_ZOOM.
func _build_lod() -> void:
	_lod = LodLayer.new()
	_lod.name = "VueDeLoin"
	_lod.game = self
	add_child(_lod)
	# ce que fait chacun, en icône au-dessus de sa tête (#151)
	_action_icons = ActionIcons.new()
	_action_icons.name = "IconesAction"
	_action_icons.game = self
	add_child(_action_icons)

func _build_ambience() -> void:
	_ambience = Ambience.new()
	_ambience.name = "Ambiance"
	add_child(_ambience)
	_ambience.setup(self, _map_container)
	apply_ambience()

## Interrupteur « Ambiance » et intensité, choisis dans le menu (#51).
func apply_ambience() -> void:
	_ambience.set_level(Settings.ambience_scale() if living_world else 0.0)

func _build_fireflies() -> void:
	_fireflies = Fireflies.new()
	_fireflies.name = "Lucioles"
	_fireflies.z_index = 5
	var trees: Array[Vector2] = []
	for n: ResourceNode in _resource_nodes:
		if n.is_tree():
			trees.append(n.position)
	_fireflies.setup(trees)
	add_child(_fireflies)

## Ce que le ciel fait au jeu en ce moment (Conditions) : la nuit, sa
## lumière, son froid, les animaux plus actifs. Les bâtiments debout
## abritent du froid.
func _update_world(delta: float) -> void:
	Conditions.darkness = clock.darkness()
	Conditions.light = clock.light_color()
	Conditions.cold = climate.cold(clock.season_index(), Conditions.darkness)
	Conditions.fatigue = lerpf(1.0, Conditions.COLD_FATIGUE, Conditions.cold)
	Conditions.animal_activity = lerpf(1.0, Conditions.NIGHT_ACTIVITY, Conditions.darkness)
	_apply_weather()
	_daylight.color = Conditions.light
	_shelter_refresh -= delta
	if _shelter_refresh <= 0.0:
		_shelter_refresh = SHELTER_REFRESH
		var spots: Array[Vector2] = []
		for b: Building in _buildings:
			if is_instance_valid(b) and b.built and not b.is_ruined() and b.is_own():
				spots.append(b.position)
		Conditions.shelters = spots
	if DisplayServer.get_name() != "headless":
		watch_fluidity(Engine.get_frames_per_second(), delta / maxf(0.01, Engine.time_scale))
	if _fps_label != null and _fps_label.visible:
		_fps_label.text = fps_text(Engine.get_frames_per_second()) + ("\n" + SLOW_HINT if is_struggling() else "")
		_fps_label.modulate = fps_color(Engine.get_frames_per_second())
	_clock_refresh -= delta
	if _clock_refresh <= 0.0:
		_clock_refresh = CLOCK_REFRESH
		_clock_display.refresh(season_name(), weather.display_name(), weather.icon())
	_season_refresh -= delta
	if _season_refresh <= 0.0:
		_season_refresh = SEASON_REFRESH
		apply_season(false)

## Date d'un récit de la chronique : « Mois 1, an 1, 14 h 05 ».
func chronicle_date() -> String:
	return "Mois %d, an %d, %s" % [clock.month(), clock.year(), ClockDisplay.hour_text(clock.time_of_day())]

## Débogage (#51) : le nombre d'images par seconde, en bas à droite, pour
## mesurer la fluidité avant et après le décor vivant.
## Le budget de fluidité (#130) : 60 images par seconde sur un ordinateur,
## 30 sur un téléphone ou une tablette.
const FPS_TARGET_PC: int = 60
const FPS_TARGET_MOBILE: int = 30

static func is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")

static func fps_target() -> int:
	return FPS_TARGET_MOBILE if is_mobile() else FPS_TARGET_PC

## « 58 images/s (objectif 60) ».
static func fps_text(fps: float) -> String:
	return "%d images/s (objectif %d)" % [roundi(fps), fps_target()]

## Vert si le budget est tenu (à 10 % près), orange au-dessus de 30, rouge
## en dessous.
static func fps_color(fps: float) -> Color:
	if fps >= fps_target() * 0.9:
		return Color(0.55, 1.0, 0.55)
	if fps >= FPS_TARGET_MOBILE * 0.9:
		return Color(1.0, 0.8, 0.35)
	return Color(1.0, 0.45, 0.4)

## Le jeu peine (#130) : sous 60 % du budget pendant SLOW_WARN_SECONDS, le
## compteur F9 explique comment l'alléger. Le narrateur n'en parle plus au
## joueur (#150, bilan avant la V1 : un message pour développeur).
const SLOW_WARN_RATIO: float = 0.6
const SLOW_WARN_SECONDS: float = 15.0
var _slow_time: float = 0.0

func watch_fluidity(fps: float, delta: float) -> void:
	if fps >= fps_target() * SLOW_WARN_RATIO:
		_slow_time = 0.0
		return
	_slow_time += delta

## Vrai quand le jeu peine depuis SLOW_WARN_SECONDS (#130, #150).
func is_struggling() -> bool:
	return _slow_time >= SLOW_WARN_SECONDS

## Le conseil du compteur F9 quand le jeu peine.
const SLOW_HINT: String = "Le jeu peine : baissez l'ambiance (Menu)\nou éloignez la caméra des forêts"

func toggle_fps() -> void:
	if _fps_label == null:
		_fps_label = Label.new()
		_fps_label.add_theme_font_size_override("font_size", 14)
		_fps_label.add_theme_color_override("font_outline_color", Charte.VOILE)
		_fps_label.add_theme_constant_override("outline_size", 4)
		# au centre, sous l'objectif : loin de la mini-carte et des panneaux
		_fps_label.anchor_left = 0.5
		_fps_label.anchor_right = 0.5
		_fps_label.offset_left = -220.0
		_fps_label.offset_right = 220.0
		_fps_label.offset_top = 74.0
		_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fps_label.visible = false
		$UILayer.add_child(_fps_label)
	_fps_label.visible = not _fps_label.visible

# -------------------------------------------------------------------------------
# La musique et les bruitages (8 bits, demande du PO du 19/12/2026)
# -------------------------------------------------------------------------------
func _build_music() -> void:
	music = Music.new()
	music.name = "Musique"
	add_child(music)
	music.start(clock.is_night())
	nature_sound = AmbientSound.new()
	nature_sound.name = "Nature"
	nature_sound.clock = clock
	nature_sound.weather = weather
	nature_sound.music = music
	add_child(nature_sound)

## Un bruitage à cet endroit du monde (Vector2.INF : partout).
func play_sfx(sound: String, at: Vector2 = Vector2.INF, volume_db: float = 0.0) -> void:
	if music != null:
		music.sfx(sound, at, volume_db)

## Un coup échangé avec un autre camp : la musique passe au combat.
func _music_fight() -> void:
	if music != null:
		music.fight()

func _on_night() -> void:
	if music != null:
		music.set_night(true)
	notify(ToastStack.Category.WORLD, MSG_NIGHT, Vector2.INF, ICON_MOON)
	narrate("nuit")
	# un humain loin des bâtiments le dit : il a froid
	for h: Human in _villagers:
		if not h.is_dead() and h.feels_cold() and speak(h, "froid") != null:
			break

func _on_dawn() -> void:
	if music != null:
		music.set_night(false)
	narrate("aube", {"jour": clock.day_of_month()})

func _on_new_month(month: int, year: int) -> void:
	narrate("nouveau_mois", {"mois": month, "an": year})

## Une période de vie (30 minutes, 6 mois du calendrier) : le village mange,
## les animaux font leurs petits.
func _on_new_life_period(_period: int) -> void:
	if eating:
		feed_village()
	if renewal and wildlife_renewal != null:
		wildlife_renewal.monthly_births()

# -------------------------------------------------------------------------------
# La faune se renouvelle (#69)
# -------------------------------------------------------------------------------
func _build_wildlife() -> void:
	wildlife_renewal = Wildlife.new(self)
	wildlife_renewal.name = "Faune"
	add_child(wildlife_renewal)
	wildlife_renewal.start_count = wildlife_renewal.count()
	wildlife_renewal.born.connect(_on_animal_born)
	wildlife_renewal.arrived.connect(_on_animals_arrived)
	# pas d'arrivées pendant le tutoriel : rien ne vient gêner (recette 17)
	clock.night.connect(func() -> void:
		if renewal and mode != MODE_TUTORIAL and mode != MODE_STORY:
			wildlife_renewal.on_night())

func _on_animal_born(young: Animal) -> void:
	young.grew_up.connect(func(a: Animal) -> void:
		narrate("petit_adulte", {"petit": young.get_class_label().to_lower(), "animal": a.get_class_label().to_lower()}))
	narrate("naissance", {"petit": young.get_class_label().to_lower(),
		"croissance": GameClock.life_text(LifeRules.num("faune", "croissance", 2.0))})

const ARRIVAL_NAMES: Dictionary = {"lapin": "lapins", "cerf": "cerfs", "sanglier": "sangliers"}

func _on_animals_arrived(kind: String, animals: Array[Animal]) -> void:
	var what: String = "%d %s" % [animals.size(), ARRIVAL_NAMES.get(kind, kind)]
	notify(ToastStack.Category.WORLD, "Des %s arrivent par le bord de la carte" % ARRIVAL_NAMES.get(kind, kind),
		animals[0].position if not animals.is_empty() else Vector2.INF)
	narrate("arrivee_sangliers" if kind == "sanglier" else "arrivee_animaux", {"animaux": what})
	# le villageois le plus proche les a vus (#83)
	if not animals.is_empty():
		var best: Human = null
		for v: Human in _villagers:
			if is_instance_valid(v) and not v.is_dead() and (best == null
					or v.position.distance_squared_to(animals[0].position) < best.position.distance_squared_to(animals[0].position)):
				best = v
		if best != null:
			speak(best, "animaux_arrivent", {"animaux": ARRIVAL_NAMES.get(kind, kind)})

## Le repas du mois (#68) : chaque humain prend sa part de nourriture dans
## le stock. Ceux qui n'en ont pas ont faim. Un toast prévient quand la
## réserve baisse, avec le nombre de mois qui restent.
func feed_village() -> void:
	var share: int = food_per_month()
	var hungry: int = 0
	for v: Human in _villagers:
		if v.is_dead():
			continue
		var enough: bool = _food >= share
		if enough:
			_food -= share
		else:
			hungry += 1
		v.life.eat(enough)
	_update_resource_label()
	if hungry > 0:
		notify(ToastStack.Category.ALERT, "Le village a faim : %d sans nourriture" % hungry)
		narrate("faim", {"affames": hungry})
		return
	var months: float = food_months_left()
	if months < LifeRules.num("alimentation", "alerte_mois", 2.0):
		notify(ToastStack.Category.REFUSAL, "Nourriture : %s de réserve" % months_text(months))

## Ce qu'un humain mange par mois (#68).
static func food_per_month() -> int:
	return int(LifeRules.value("alimentation", "par_mois", 10))

## Ce que le village mange par mois.
func food_use() -> int:
	var n: int = 0
	for v: Human in _villagers:
		if not v.is_dead():
			n += 1
	return n * food_per_month()

## La consommation du bandeau (#148) : discrète tant que les réserves
## couvrent plus d'un mois, en rouge sinon.
const FOOD_USE_CALM: Color = Charte.BRUME
const FOOD_USE_SHORT: Color = Color("f29a7a")  # brique éclaircie, lisible sur le voile

## Vrai si la nourriture en réserve ne couvre plus un mois.
func food_short() -> bool:
	return food_use() > 0 and _food < food_use()

## Mois de réserve au rythme actuel.
func food_months_left() -> float:
	var use: int = food_use()
	return INF if use <= 0 else float(_food) / float(use)

## « moins d'un mois », « 1 mois », « 3 mois ».
static func months_text(months: float) -> String:
	if months < 1.0:
		return "moins d'un mois"
	return "%d mois" % floori(months)

## « S'entraîner » (#66) : les humains sélectionnés font de la gym sur
## place. Celui qui souffre obéit, mais un toast prévient que cela lui fait
## du mal.
func train_selection() -> void:
	var trainees: Array[Human] = []
	for v: Human in willing(_selected_units):
		if v.start_training():
			trainees.append(v)
	if trainees.is_empty():
		return
	_order_reply("ordre_entrainement", trainees)
	narrate("entrainement", {}, trainees[0])
	for v: Human in trainees:
		if v.life.is_suffering():
			_warn_training(v)

## « Ce villageois est blessé : l'entraînement lui fait du mal » (#66).
func _warn_training(v: Human) -> void:
	var causes: Array[String] = v.life.suffering_causes(v.is_female())
	var who: String = ("Cette " if v.is_female() else "Ce ") + v.get_class_label().to_lower()
	notify(ToastStack.Category.REFUSAL, "%s est %s : l'entraînement lui fait du mal" % [who, causes[0] if not causes.is_empty() else "en souffrance"],
		v.position)

## Une période d'entraînement : en souffrance, le toast le rappelle.
func _on_trained(v: Human, hurt: bool) -> void:
	if hurt and not v.is_dead():
		_warn_training(v)

## Il entre en souffrance (#68) : un toast (pas plus d'un toutes les deux
## minutes pour le même), le narrateur la première fois, une bulle.
func _on_suffering(u: Unit) -> void:
	var v := u as Human
	if v == null or v.is_dead():
		return
	var last: float = float(_suffer_told.get(v.get_instance_id(), -INF))
	if _clock - last < SUFFER_TOAST_PAUSE:
		return
	_suffer_told[v.get_instance_id()] = _clock
	var causes: String = " et ".join(PackedStringArray(v.life.suffering_causes(v.is_female())))
	var who: String = a_class(v).left(1).to_upper() + a_class(v).substr(1)
	notify(ToastStack.Category.ALERT, "%s est en souffrance : %s" % [who, causes], v.position)
	narrate("souffrance", {"causes": causes}, v)
	speak(v, "souffrance")

func _is_fullscreen() -> bool:
	return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]

func _on_fullscreen_pressed() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if _is_fullscreen() else DisplayServer.WINDOW_MODE_FULLSCREEN)
	_update_fullscreen_button()

## Sur téléphone, l'écran titre passe déjà en plein écran, et le bouton
## retour en sort : le bouton dit toujours ce qu'il va faire.
func _update_fullscreen_button() -> void:
	_fullscreen_button.text = "✕ Fenêtré" if _is_fullscreen() else "⊡ Plein écran"

# -------------------------------------------------------------------------------
# Maison commune
# -------------------------------------------------------------------------------
func _spawn_town_center() -> void:
	_town_center = TownCenter.new()
	var origin: Vector2i = tc_origin()
	_town_center.position = footprint_center(origin, TownCenter.FOOTPRINT_TILES)
	_units_container.add_child(_town_center)
	if mode == MODE_STORY and not bool(StoryWorld.map_value("maison", true)):
		# un lieu sans village (l'îlot) : elle n'est là que pour le reste du jeu,
		# qui compte sur elle ; ni vue, ni touchée, ni enregistrée
		_town_center.visible = false
		return
	_register_building(_town_center, footprint_tiles(origin, TownCenter.FOOTPRINT_TILES))
	# on guérit plus vite près d'elle (#119)
	Unit.care_point = _town_center.position

## Coin du haut de l'emprise de la Maison commune (#125) : TC_TILE est au cœur de
## ses 6 × 6 tuiles.
func tc_origin() -> Vector2i:
	@warning_ignore("integer_division")
	return TC_TILE - Vector2i.ONE * ((TownCenter.FOOTPRINT_TILES - 1) / 2)

# -------------------------------------------------------------------------------
# Recherche de chemin (#131)
# -------------------------------------------------------------------------------
var path_grid: PathGrid = null
## Les cases que bouche chaque obstacle (ressource ou bâtiment).
var _blocking: Dictionary = {}

func _build_path_grid() -> void:
	path_grid = PathGrid.new()
	path_grid.setup(MAP_W, MAP_H)
	PathGrid.current = path_grid
	ResourceNode.on_enter = _on_resource_entered
	ResourceNode.on_exit = _unblock

## Les arbres, les rochers d'or et de pierre bouchent leur tuile ; un
## buisson, une carcasse ou un champ se traversent.
static func blocks_path(n: ResourceNode) -> bool:
	if n.is_depleted() or n.debris or n.fish:
		return false  # un tas de débris se traverse (#74)
	return n.resource_type == ResourceNode.Type.WOOD or n.resource_type == ResourceNode.Type.GOLD \
		or n.resource_type == ResourceNode.Type.STONE or n.resource_type == ResourceNode.Type.METAL

func _on_resource_entered(n: ResourceNode) -> void:
	if blocks_path(n):
		_block(n, [IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position))])
	if _mini_map != null:
		_mini_map.mark(IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)), MiniMap.resource_color(n))

func _block(obj: Object, tiles: Array[Vector2i]) -> void:
	if path_grid == null or _blocking.has(obj):
		return
	var cells: Array[Vector2i] = []
	for t: Vector2i in tiles:
		cells.append_array(PathGrid.tile_cells(t))
	_blocking[obj] = cells
	path_grid.block_cells(cells, 1)

func _unblock(obj: Object) -> void:
	if path_grid == null or not _blocking.has(obj):
		return
	path_grid.block_cells(_blocking[obj], -1)
	_blocking.erase(obj)

## Les souches et les gisements vides sous un nouveau bâtiment s'en vont
## (session de test de la V1 : on bâtit là où la forêt a été coupée).
func _clear_stumps(tiles: Array[Vector2i]) -> void:
	var inside: Dictionary = {}
	for t: Vector2i in tiles:
		inside[t] = true
	for child: Node in _units_container.get_children():
		var n := child as ResourceNode
		if n != null and n.farm == null and n.is_depleted() and not n.is_queued_for_deletion() \
				and inside.has(IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position))):
			_resource_nodes.erase(n)
			n.queue_free()

## Un bâtiment entre dans le village : ses tuiles sont prises, le jeu suit
## sa production, ses dégâts et sa destruction.
func _register_building(b: Building, tiles: Array[Vector2i]) -> void:
	b.tiles = tiles
	if mode == MODE_STORY and StoryWorld.map_value("toits", "") == "ardoise":
		b.dress(StoryWorld.slate())
	_clear_stumps(tiles)
	for t: Vector2i in tiles:
		_occupied_tiles[t] = true
	# on contourne le bâtiment, sauf un champ que l'on traverse (#131)
	if not b.is_walkable() and not _is_line_wall(b):
		_block(b, tiles)
	if b is Port:
		marine.register_port(b as Port)
	_buildings.append(b)
	b.unit_produced.connect(_on_unit_produced)
	b.room_check = _has_room
	b.destroyed.connect(_on_building_destroyed.bind(b))
	b.damage_state_changed.connect(_on_building_damage_state.bind(b))
	# l'usure : les bâtiments du joueur seulement (le camp ennemi n'a pas
	# d'économie, #80)
	b.wears = wear and b.is_own() and bool(BuildingCatalog.sheet(b.type_id).get("usure", true))
	b.upkeep_threat.connect(_on_upkeep_threat)
	b.collapse_warning.connect(_on_collapse_warning)
	b.collapsed.connect(_on_collapsed)
	b.rework_finished.connect(_on_rework_finished)
	b.attacked.connect(_on_building_attacked)
	if _is_line_wall(b):
		_walls[tiles[0]] = b
		_sync_wall(b)
		b.completed.connect(_sync_wall)
		_relink_walls(tiles[0])

## Il quitte le village (chantier annulé ou détruit) : ses tuiles se libèrent.
func _unregister_building(b: Building) -> void:
	if b is Wall and not b.tiles.is_empty() and _walls.get(b.tiles[0]) == b:
		_walls.erase(b.tiles[0])
		_open_wall(b)
		_relink_walls(b.tiles[0])
	for t: Vector2i in b.tiles:
		# sous un port (#223), l'eau reste de l'eau
		if not is_water_tile(t):
			_occupied_tiles.erase(t)
	_unblock(b)
	if b is Port:
		marine.unregister_port(b as Port)
	_buildings.erase(b)
	if _selected_building == b:
		_select_building(null)

# --- Les murs : digues (#76) et palissades (#193) -----------------------------------------
## Les murs de la carte : tuile -> tronçon (debout, en chantier ou en ruine).
var _walls: Dictionary = {}

## Un mur suivi tronçon par tronçon : une digue, ou une palissade du village.
## Celle du camp ennemi (#80), posée d'un bloc, n'est qu'un obstacle.
static func _is_line_wall(b: Building) -> bool:
	return b is Dike or (b is Palisade and b.is_own())

## Cette tuile et ses quatre voisines : chaque mur se dessine vers les siens.
func _relink_walls(tile: Vector2i) -> void:
	for t: Vector2i in [tile, tile + Vector2i(1, 0), tile + Vector2i(-1, 0), tile + Vector2i(0, 1), tile + Vector2i(0, -1)]:
		var w: Wall = wall_at(t)
		if w == null:
			continue
		var family: Dictionary = {}
		for d: Vector2i in Wall.LINK_BITS:
			if w.joins(wall_at(t + d)):
				family[t + d] = true
		w.set_links(Wall.links_of(t, family))

## Le passage suit l'état du mur : fermé ; une porte terminée laisse passer le
## village ; en ruine, tout le monde passe.
func _sync_wall(b: Building) -> void:
	_open_wall(b)
	if path_grid == null or b.is_ruined():
		return
	if (b as Wall).gate and b.built:
		path_grid.add_gate(b.tiles[0], b)
	else:
		_block(b, b.tiles)
		path_grid.add_wall(b.tiles[0], b)

## Le mur ne bouche plus le passage (en ruine, ou retiré).
func _open_wall(w: Wall) -> void:
	_unblock(w)
	if path_grid != null:
		path_grid.remove_wall(w.tiles[0])
		path_grid.remove_gate(w.tiles[0])

## Le tronçon que ce bâtiment remplacerait ici, ou null : une porte prend la
## place d'un tronçon (clé « remplace » de sa fiche), un mur neuf celle d'une
## ruine (on referme la brèche).
func _wall_to_replace(type_id: String, tile: Vector2i) -> Wall:
	var w: Wall = wall_at(tile)
	if w == null:
		return null
	var replaced: String = str(BuildingCatalog.sheet(type_id).get("remplace", ""))
	if w.is_ruined():
		return w if replaced != "" or BuildingCatalog.is_in_line(type_id) else null
	return w if w.type_id == replaced else null

## Le tronçon laisse sa place à une porte ; un chantier rend ce qui n'est
## pas encore bâti.
func _remove_wall(w: Wall) -> void:
	_stop_builds(w)
	_stop_repairs(w)
	if not w.built:
		refund(w.cancel_refund())
	_unregister_building(w)
	w.queue_free()

## Le prochain chantier du mur, ou null : les bâtisseurs suivent la ligne d'un
## tronçon à l'autre, aussi loin qu'elle va ; sinon le plus proche à portée de
## voisinage (12 m).
func _next_wall_site(from: Building) -> Wall:
	var seen: Dictionary = {from.tiles[0]: true}
	var queue: Array[Vector2i] = [from.tiles[0]]
	while not queue.is_empty():
		var tile: Vector2i = queue.pop_front()
		for d: Vector2i in Wall.LINK_BITS:
			var side: Wall = wall_at(tile + d)
			if side == null or seen.has(tile + d):
				continue
			if not side.built and not side.is_ruined():
				return side
			seen[tile + d] = true
			queue.append(tile + d)
	var best: Wall = null
	var best_d: float = Human.NEXT_RESOURCE_TILES
	for t: Vector2i in _walls:
		var w: Wall = wall_at(t)
		if w == null or w == from or w.built or w.is_ruined():
			continue
		var dist: float = Vector2(t - from.tiles[0]).length()
		if dist <= best_d:
			best_d = dist
			best = w
	return best

## Vrai s'il bâtit déjà un tronçon voisin de cette tuile : il le finit, puis
## viendra de lui-même à celui-ci.
func _busy_on_wall_near(h: Human, tile: Vector2i) -> bool:
	var w := h.get_build_target() as Wall if is_instance_valid(h.get_build_target()) else null
	return w != null and not w.built and Vector2(w.tiles[0] - tile).length() <= Human.NEXT_RESOURCE_TILES

## Le mur de cette tuile, ou null.
func wall_at(tile: Vector2i) -> Wall:
	var w: Variant = _walls.get(tile, null)
	return w as Wall if w != null and is_instance_valid(w) else null

## La digue de cette tuile, ou null (une palissade n'arrête pas l'eau).
func dike_at(tile: Vector2i) -> Dike:
	return wall_at(tile) as Dike

func _set_tc_selected(value: bool) -> void:
	_select_building(_town_center if value else null)

## Sélectionne un bâtiment (ou aucun) : sa fiche s'affiche, et pour le Town
## Center, le bouton de production.
func _select_building(b: Building) -> void:
	_unselect_cave()
	if _selected_building != null and is_instance_valid(_selected_building):
		_selected_building.set_selected(false)
	_selected_building = b
	if b != null:
		b.set_selected(true)
	_update_product_buttons()

## Les boutons de production du bâtiment sélectionné (#46) : ceux des
## classes qu'il produit, s'il est terminé et debout.
func _update_product_buttons() -> void:
	var b: Building = _selected_building if _selected_building != null and is_instance_valid(_selected_building) else null
	for class_id: String in _product_buttons:
		var button: Button = _product_buttons[class_id][0]
		var on: bool = b != null and b.is_own() and b.can_produce() and b.get_products().has(class_id)
		if button.visible != on:
			button.visible = on

func _on_produce_pressed() -> void:
	produce("villageois", _town_center)

func _on_produce_artisan_pressed() -> void:
	produce("artisan", _town_center)

## Bouton d'une classe produite ailleurs qu'à la Maison commune (#46) : dans le
## bâtiment sélectionné.
func _on_produce_class_pressed(class_id: String) -> void:
	var b: Building = _selected_building if _selected_building != null and is_instance_valid(_selected_building) else null
	if b != null and b.is_own() and b.get_products().has(class_id):
		produce(class_id, b)

## Production (#53) : une unité de cette classe entre dans la file du
## bâtiment, si la population et les réserves le permettent.
func produce(class_id: String, b: Building) -> bool:
	if b.is_ruined():
		notify(ToastStack.Category.REFUSAL, "%s est en ruine" % b.the_name(true))
		return false
	# un bateau (#223) ne prend pas de place : son équipage en a déjà une
	if UnitStats.production_places(class_id) > 0 and _population_total() + UnitStats.production_places(class_id) > pop_capacity():
		if pop_capacity() >= pop_limit:
			notify(ToastStack.Category.REFUSAL, "Population maximum atteinte (%d)" % pop_limit)
		else:
			notify(ToastStack.Category.REFUSAL, "Population maximum : construisez une maison")
		narrate("population_max", {"max": pop_capacity(), "plafond": pop_limit})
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
	if b.is_own():
		play_sfx("piece")
	if UnitStats.class_sheet(class_id).get("famille", "") == "humain":
		_on_villager_produced(b, class_id)
	elif Boat.is_boat_class(class_id) and b is Port:
		marine.launch(class_id, b as Port)

## Le portrait d'une classe : boutons de production et toasts.
func _portrait(class_id: String) -> Texture2D:
	match class_id:
		"artisan":
			return Artisan.PORTRAIT
		"intellectuel":
			return Scholar.PORTRAIT
		"soldat":
			return Soldier.PORTRAIT
		"archer":
			return Archer.PORTRAIT
		"chevalier":
			return Knight.PORTRAIT
		"sorciere":
			return Witch.PORTRAIT
		"barque", "transport", "guerre":
			return Boat.PORTRAITS[class_id]
	return PORTRAIT_VILLAGER

## « un villageois », « une soldate », « un artisan » (#46) : pour les toasts.
static func a_class(v: Human) -> String:
	return ("une " if v.is_female() else "un ") + v.get_class_label().to_lower()

## « Nouveau soldat », « Nouvel artisan », « Nouvelle chevalière ».
static func new_class(v: Human) -> String:
	var label: String = v.get_class_label().to_lower()
	if v.is_female():
		return "Nouvelle " + label
	return ("Nouvel " if label.left(1) in ["a", "e", "é", "i", "o", "u"] else "Nouveau ") + label

## Toast d'arrivée (#117, décision 22) : la classe, puis le prénom,
## « Nouvelle artisane : Nolwenn ».
static func arrival_text(v: Human) -> String:
	return "%s : %s" % [new_class(v), v.get_display_name()]

## Toast de mort (#117, décision 22) : le prénom, accordé,
## « Nolwenn est morte », « Erwan est mort de vieillesse ».
static func death_text(v: Human) -> String:
	var text: String = "%s est mort%s" % [v.get_display_name(), "e" if v.is_female() else ""]
	return text + " de vieillesse" if v.died_of_age else text

## Un personnage produit, quel que soit son métier, se révèle parfois être un
## intellectuel (demande du PO, 25/12) :
## une chance sur cent, davantage quand le village grandit
## (UnitStats.scholar_chance). Jamais dans le tutoriel ni dans l'Histoire, qui
## le fera venir au bon moment.
var scholars_enabled: bool = true

func scholar_chance() -> float:
	if not scholars_enabled or mode in [MODE_TUTORIAL, MODE_STORY]:
		return 0.0
	return UnitStats.scholar_chance(scout_total())

## Un intellectuel dont personne ne s'occupe part s'isoler, à une vingtaine de
## mètres de là où il est. Pas dans le tutoriel ni dans l'Histoire.
const SOLITUDE_TILES: float = 7.0

func _on_scholar_withdrawing(s: Scholar) -> void:
	if mode in [MODE_TUTORIAL, MODE_STORY]:
		return
	s.withdraw(_lonely_spot(s))
	speak(s, "isolement")
	narrate("intellectuel_isole", {}, s)
	notify(ToastStack.Category.PRODUCTION, "%s s'isole : %s a besoin de livres" % [s.get_display_name(), "elle" if s.is_female() else "il"], s.position)

## L'endroit libre le plus loin de tout le monde, parmi douze autour de lui.
func _lonely_spot(s: Scholar) -> Vector2:
	var here: Vector2 = IsoUtils.screen_to_tile(s.position)
	var best: Vector2 = s.position
	var best_room: float = -1.0
	for i: int in 12:
		var t: Vector2i = IsoUtils.round_tile(here + Vector2.from_angle(TAU * i / 12.0) * SOLITUDE_TILES)
		if not IsoUtils.in_bounds(t, Vector2i(MAP_W, MAP_H)) or _occupied_tiles.has(t):
			continue
		var at: Vector2 = _tile_to_screen(t.x, t.y)
		if s.is_cut_off(at):
			continue
		var room: float = INF
		for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
			if node != s and node is Unit and not (node as Unit).is_dead():
				room = minf(room, Echelle.ground_distance((node as Unit).position, at))
		if room > best_room:
			best = at
			best_room = room
	return best

func _on_villager_produced(from: Building = null, class_id: String = "villageois") -> void:
	if class_id != "intellectuel" and (from == null or from.is_own()) and randf() < scholar_chance():
		class_id = "intellectuel"
	tally["recrues"] += 1
	var b: Building = from if from != null and not from.tiles.is_empty() else _town_center
	var tile: Vector2i = spawn_tile(b) if b != null else _find_free_tile_near(TC_TILE)
	var v: Human = _spawn_villager_at(tile.x, tile.y, class_id)
	_update_resource_label()
	if class_id == "villageois":
		notify(ToastStack.Category.PRODUCTION, arrival_text(v), v.position, PORTRAIT_VILLAGER)
		narrate("villageois_produit", {}, v)
	else:
		notify(ToastStack.Category.PRODUCTION, arrival_text(v), v.position, _portrait(class_id))
		var label: String = v.get_class_label().to_lower()
		narrate(class_id + "_produit", {"cout": Costs.text(UnitStats.production_cost(class_id)),
			"artisan": label, "classe": label,
			"batiment": from.the_name() if from != null else "la Maison commune"}, v)
	# les militaires ont leurs propres mots d'arrivée (#46)
	speak(v, "arrivee_" + class_id if Recits.has_section("bulles.arrivee_" + class_id) else "arrivee")

## Son état de dégâts change (#45) : le narrateur l'explique ; en feu, un
## toast d'alerte. La Maison commune a ses propres récits.
func _on_building_damage_state(state: DamageStates.State, b: Building) -> void:
	if not b.is_own():
		return  # le camp ennemi (#80) : sa fiche le montre, sans alerte
	var prefix: String = "town_center" if b == _town_center else "batiment"
	var vars: Dictionary = {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e()}
	match state:
		DamageStates.State.DAMAGED:
			if b.health.ratio() < 1.0 and not _is_repairing(b):
				narrate(prefix + "_endommage", vars)
		DamageStates.State.BURNING:
			if b is Wall:
				return  # une digue ne brûle pas (#76) ; un pieu en feu n'est pas une alerte
			notify(ToastStack.Category.ALERT, "%s est en feu" % b.the_name(true), b.position)
			narrate(prefix + "_en_feu", vars)

func _is_repairing(b: Building) -> bool:
	for v: Human in _villagers:
		if is_instance_valid(v) and v.get_repair_target() == b:
			return true
	return false

## Débogage : des dégâts au bâtiment sélectionné, sinon à la Maison commune (F4).
func debug_damage_town_center() -> void:
	var b: Building = _selected_building if _selected_building != null else _town_center
	b.take_damage(DEBUG_TC_DAMAGE)

# -------------------------------------------------------------------------------
# Réparation (#45)
# -------------------------------------------------------------------------------
## Un coup de marteau : le bois est payé au fur et à mesure (une unité à la
## fois, d'avance), puis les PV remontent. Sans bois, il s'arrête.
func _on_repair_tick(h: Human, building: Node2D, hp: float) -> void:
	play_sfx("marteau", building.global_position)
	var b := building as Building
	if b == null or not b.can_be_repaired():
		h.stop_repair()
		return
	# les PV d'abord ; une fois le bâtiment remis à neuf, l'entretien (#55)
	if not b.health.is_wounded():
		_maintain_tick(h, b)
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
		"cout": Costs.text(full), "batiment": b.the_name()}, h)
	if not b.health.is_wounded():
		if b.needs_upkeep():
			notify(ToastStack.Category.PRODUCTION, "%s est réparé%s, place à l'entretien" % [b.the_name(true), b.e()], b.position)
			return
		_stop_repairs(b)
		notify(ToastStack.Category.PRODUCTION, "%s est réparé%s" % [b.the_name(true), b.e()], b.position)
		speak(h, "reparation_finie")

# -------------------------------------------------------------------------------
# Usure et entretien (#55)
# -------------------------------------------------------------------------------
## Un coup de marteau d'entretien : les matériaux du bâtiment sont payés au
## fur et à mesure, une unité à la fois.
func _maintain_tick(h: Human, b: Building) -> void:
	var amount: float = minf(h.maintain_rate() * Human.REPAIR_TICK, 1.0 - b.upkeep)
	var per_unit: Dictionary = b.upkeep_cost_per_unit()
	for res: String in per_unit:
		var cost: float = amount * float(per_unit[res])
		while float(b.upkeep_credit.get(res, 0.0)) < cost:
			if stock(res) < 1:
				_stop_repairs(b)
				notify(ToastStack.Category.REFUSAL, "Plus %s : l'entretien s'arrête" % Costs.of_word(res), b.position, _resource_icon(res))
				narrate("entretien_sans_materiaux", {"ressource": res, "batiment": b.the_name(), "du_batiment": b.of_the_name()})
				return
			_add_stock(res, -1)
			b.upkeep_credit[res] = float(b.upkeep_credit.get(res, 0.0)) + 1.0
			_update_resource_label()
	for res: String in per_unit:
		b.upkeep_credit[res] = float(b.upkeep_credit[res]) - amount * float(per_unit[res])
	b.maintain(amount)
	var full: Dictionary = {}
	for res: String in per_unit:
		full[res] = snappedf(float(per_unit[res]), 0.1)
	narrate("entretien", {"vitesse": SelectionPanel._decimal(h.maintain_rate() * 6000.0, 0),
		"cout": _cost_text_decimal(full), "batiment": b.the_name()}, h)
	if not b.needs_upkeep():
		_stop_repairs(b)
		notify(ToastStack.Category.PRODUCTION, "%s est entretenu%s" % [b.the_name(true), b.e()], b.position)
		speak(h, "entretien_fini")

## Un prix qui peut avoir des décimales : « 4,5 bois et 6 pierre ».
func _cost_text_decimal(cost: Dictionary) -> String:
	var parts: Array[String] = []
	for res: String in Costs.ORDER:
		if cost.has(res) and float(cost[res]) > 0.0:
			parts.append("%s %s" % [SelectionPanel._decimal(float(cost[res]), 1), res])
	if parts.size() <= 1:
		return "".join(PackedStringArray(parts))
	return ", ".join(PackedStringArray(parts.slice(0, parts.size() - 1))) + " et " + parts[-1]

## Sous 25 % d'entretien : il perd des PV, le joueur est prévenu.
func _on_upkeep_threat(b: Building) -> void:
	notify(ToastStack.Category.ALERT, "%s menace de s'effondrer" % b.the_name(true), b.position)
	narrate("menace_effondrement", {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e(),
		"il_batiment": "elle" if b.is_feminine() else "il"})

## À 0 % : quelques secondes pour s'écarter.
func _on_collapse_warning(b: Building) -> void:
	notify(ToastStack.Category.ALERT, "%s va s'effondrer : écartez-vous !" % b.the_name(true), b.position)

## L'effondrement : les unités à moins d'une tuile de l'emprise sont
## blessées, la file de production est remboursée.
func _on_collapsed(b: Building) -> void:
	play_sfx("ecroulement", b.global_position)
	var dmg: float = Upkeep.collapse_damage(b.get_footprint_tiles())
	var hurt: int = 0
	for node: Node in _units_container.get_children():
		var u := node as Unit
		if u == null or u.is_dead():
			continue
		if Unit._diamond_norm(u.position - b.position, b.get_footprint_half() * (1.0 + Upkeep.COLLAPSE_REACH_TILES / float(b.get_footprint_tiles()))) < 1.0:
			u.take_damage(dmg, null)
			hurt += 1
	var refund: Dictionary = {}
	for id: String in b.get_queue():
		var cost: Dictionary = UnitStats.production_cost(id)
		for res: String in cost:
			refund[res] = int(refund.get(res, 0)) + int(cost[res])
	for res: String in refund:
		_add_stock(res, int(refund[res]))
	_update_resource_label()
	narrate("effondrement", {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e(),
		"degats": roundi(dmg), "blesses": hurt})

## Reprise des fondations (#55) : un artisan au moins, un quart du prix.
## Les artisans sélectionnés s'y mettent, sinon le plus proche.
func rework_foundations(b: Building) -> bool:
	if b == null or not b.built or b.is_ruined() or b.is_reworking():
		return false
	var artisans: Array[Human] = []
	for v: Human in _villagers:
		if is_instance_valid(v) and not v.is_dead() and v.can_rework():
			artisans.append(v)
	if artisans.is_empty():
		notify(ToastStack.Category.REFUSAL, "Il faut un artisan pour reprendre les fondations")
		return false
	if b.foundation_quality >= 0.999:
		notify(ToastStack.Category.REFUSAL, "Ces fondations sont déjà parfaites")
		return false
	# rien à gagner : aucun artisan ne ferait mieux, rien n'est payé (#114)
	if not rework_would_help(b):
		notify(ToastStack.Category.REFUSAL, "Vos artisans ne feraient pas mieux (fondations à %d %%)"
			% roundi(b.foundation_quality * 100.0))
		return false
	var cost: Dictionary = Upkeep.rework_cost(b.get_cost())
	if not can_afford(cost):
		notify(ToastStack.Category.REFUSAL, _missing_text(cost))
		return false
	pay(cost)
	b.start_rework()
	artisans.sort_custom(func(x: Human, y: Human) -> bool:
		return x.position.distance_to(b.position) < y.position.distance_to(b.position))
	artisans[0].go_build(b)
	notify(ToastStack.Category.PRODUCTION, "Reprise des fondations : %s" % Costs.text(cost), b.position)
	narrate("reprise_fondations", {"batiment": b.the_name(), "du_batiment": b.of_the_name(), "cout": Costs.text(cost)}, artisans[0])
	return true

## Renforcer les fondations contre les séismes (#74) : un artisan au moins,
## un peu de bois et de pierre. Les artisans sélectionnés s'y mettent, sinon
## le plus proche.
func reinforce_foundations(b: Building) -> bool:
	if b == null or not b.built or b.is_ruined() or b.is_reworking() or b.reinforced:
		return false
	var artisans: Array[Human] = []
	for v: Human in _villagers:
		if is_instance_valid(v) and not v.is_dead() and v.can_rework():
			artisans.append(v)
	if artisans.is_empty():
		notify(ToastStack.Category.REFUSAL, "Il faut un artisan pour renforcer les fondations")
		return false
	var cost: Dictionary = Building.reinforce_cost(b.get_cost())
	if not can_afford(cost):
		notify(ToastStack.Category.REFUSAL, _missing_text(cost))
		return false
	pay(cost)
	b.start_reinforce()
	artisans.sort_custom(func(x: Human, y: Human) -> bool:
		return x.position.distance_to(b.position) < y.position.distance_to(b.position))
	artisans[0].go_build(b)
	notify(ToastStack.Category.PRODUCTION, "Renfort des fondations : %s" % Costs.text(cost), b.position)
	return true

## La ressource qui manque pour soigner ce bâtiment (réparer ses PV s'il est
## blessé, sinon l'entretenir), ou "" : sans elle, l'ordre est refusé tout
## de suite plutôt que d'envoyer des humains pour rien (décision du PO,
## 16/12, #155).
func missing_care_material(b: Building) -> String:
	var wounded: bool = b.health.is_wounded()
	var per: Dictionary = b.repair_cost_per_hp() if wounded else b.upkeep_cost_per_unit()
	var credit: Dictionary = b.repair_credit if wounded else b.upkeep_credit
	for res: String in per:
		if float(per[res]) > 0.0 and stock(res) < 1 and float(credit.get(res, 0.0)) <= 0.0:
			return res
	return ""

## Refuse l'ordre s'il manque un matériau : toast « Il faut du bois pour
## réparer la maison ». Vrai si l'ordre est refusé.
func refuse_care_without_materials(b: Building) -> bool:
	var res: String = missing_care_material(b)
	if res == "":
		return false
	var verb: String = "réparer" if b.health.is_wounded() else "entretenir"
	notify(ToastStack.Category.REFUSAL, MSG_CARE_MISSING % [Costs.partitive(res), verb, b.the_name()],
		b.position, _resource_icon(res))
	return true

## Bouton « Entretenir » de la fiche (décision du PO, 16/12, #155) : le
## plus proche des humains libres y va, un artisan d'abord (il entretient
## dix fois plus vite) ; s'il n'y a personne de libre, le plus proche qui
## n'est ni au combat ni à l'abri. Faux si l'ordre est refusé.
func maintain_building(b: Building) -> bool:
	if b == null or not b.built or b.is_ruined() or not b.needs_upkeep():
		return false
	if refuse_care_without_materials(b):
		return false
	var best: Human = null
	var best_rank: float = INF
	for v: Human in _villagers:
		if not is_instance_valid(v) or not v.can_be_picked() or refuses(v):
			continue
		if v._state == Unit.State.ATTACKING or v._state == Unit.State.FLEEING:
			continue
		if v.get_repair_target() == b:
			continue
		# libres d'abord, puis les artisans, puis les plus proches
		var rank: float = v.position.distance_to(b.position)
		if v._state != Unit.State.FREE:
			rank += 1.0e7
		if not v.can_rework():
			rank += 1.0e6
		if rank < best_rank and v._can_repair(b):
			best = v
			best_rank = rank
	if best == null or not best.go_repair(b):
		notify(ToastStack.Category.REFUSAL, MSG_NOBODY_FOR_UPKEEP, b.position)
		return false
	var crew: Array[Human] = [best]
	_order_reply("ordre_entretien", crew)
	return true

## Nombre d'humains qui réparent ou entretiennent ce bâtiment.
func carers_of(b: Building) -> int:
	var n: int = 0
	for v: Human in _villagers:
		if is_instance_valid(v) and v.get_repair_target() == b:
			n += 1
	return n

## La meilleure maîtrise des artisans du village (#114) : la qualité que
## prendraient des fondations reprises. -1 s'il n'y a pas d'artisan.
func best_rework_quality() -> float:
	var best: float = -1.0
	for v: Human in _villagers:
		if is_instance_valid(v) and not v.is_dead() and v.can_rework():
			best = maxf(best, BuildingCatalog.mastery(v.stats))
	return best

## Vrai si un artisan donnerait de meilleures fondations à ce bâtiment
## (#114 : sinon la reprise coûterait sans rien apporter).
func rework_would_help(b: Building) -> bool:
	return best_rework_quality() > b.foundation_quality + Upkeep.REWORK_MIN_GAIN

func _on_rework_finished(b: Building) -> void:
	_stop_builds(b)
	if b.finished_kind == "renfort":
		notify(ToastStack.Category.PRODUCTION, "Fondations renforcées : %s résistera mieux aux séismes" % b.the_name(),
			b.position)
		return
	notify(ToastStack.Category.PRODUCTION, "Fondations reprises : %d %%" % roundi(b.foundation_quality * 100.0), b.position)

func _stop_repairs(building: Node2D) -> void:
	for v: Human in _villagers:
		if is_instance_valid(v) and v.get_repair_target() == building:
			v.stop_repair()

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
	if Marine.is_shore_building(type_id):
		return marine.site_side(type_id, tile) != Vector2i.ZERO
	for t: Vector2i in footprint_tiles(tile, BuildingCatalog.footprint_tiles(type_id)):
		if not IsoUtils.in_bounds(t, Vector2i(MAP_W, MAP_H)) or _fault_tiles.has(t):
			return false
		if _occupied_tiles.has(t) and _wall_to_replace(type_id, t) == null:
			return false
	return true

## Bouton du menu : le fantôme du bâtiment suit la souris (ou attend un tap).
func start_placement(type_id: String, material: String = "bois") -> void:
	if _multi_select:
		end_multi_select(true)
	# un bâtiment qu'une technique débloque (#85) : pas avant de l'avoir découverte
	if not BuildingCatalog.is_unlocked(type_id):
		notify(ToastStack.Category.REFUSAL, MSG_LOCKED % Techniques.display_name(BuildingCatalog.required_technique(type_id)))
		return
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
	# un port se cale sur la rive toute proche (#223)
	if Marine.is_shore_building(_placing):
		tile = marine.snap_site(_placing, tile)
	_ghost_tile = tile
	_ghost_has_spot = true
	_ghost.position = footprint_center(tile, n)
	_ghost.set_valid(can_place(_placing, tile))
	_ghost.visible = true
	_update_line()
	_update_place_buttons()

# --- La pose en ligne (#193) ---------------------------------------------------------------
## Le premier tronçon de la ligne que l'on tire, ou NO_LINE : là où le bouton
## de la souris s'est enfoncé ; au doigt, le dernier tronçon posé.
var _line_from: Vector2i = NO_LINE

## Les tuiles d'une ligne de a à b, bouts compris : tout droit, avec un seul
## coude (le plus long côté d'abord), pour que les tronçons se touchent.
static func line_tiles(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var d: Vector2i = b - a
	var along := Vector2i(signi(d.x), 0)
	var across := Vector2i(0, signi(d.y))
	var first: int = absi(d.x)
	var second: int = absi(d.y)
	if second > first:
		var step: Vector2i = along
		along = across
		across = step
		first = absi(d.y)
		second = absi(d.x)
	var out: Array[Vector2i] = [a]
	for i in first:
		out.append(out[-1] + along)
	for i in second:
		out.append(out[-1] + across)
	return out

## Les tronçons à bâtir sur cette ligne : ni les cases prises, ni celles où
## la ligne passe par un mur déjà là.
func line_sites(type_id: String, tiles: Array[Vector2i]) -> Array[Vector2i]:
	return tiles.filter(func(t: Vector2i) -> bool: return can_place(type_id, t))

## La ligne tirée en ce moment, ou vide s'il n'y a qu'un tronçon à poser.
func _dragged_line() -> Array[Vector2i]:
	if _placing == "" or _line_from == NO_LINE or not _ghost_has_spot or _line_from == _ghost_tile \
			or not BuildingCatalog.is_in_line(_placing):
		return []
	return line_tiles(_line_from, _ghost_tile)

## L'aperçu : chaque tronçon en vert, les cases refusées en rouge.
func _update_line() -> void:
	var tiles: Array[Vector2i] = _dragged_line()
	var marks: Dictionary = {}
	for t: Vector2i in tiles:
		if can_place(_placing, t):
			marks[IsoUtils.tile_to_screen(t.x, t.y)] = true
		elif wall_at(t) == null:
			marks[IsoUtils.tile_to_screen(t.x, t.y)] = false
	_ghost.set_line(marks)

## Pose toute la ligne : autant de tronçons que les réserves le permettent,
## les bâtisseurs répartis le long. Le nombre de chantiers posés.
func place_line(type_id: String, tiles: Array[Vector2i], builders: Array[Human], material: String) -> int:
	var sites: Array[Vector2i] = line_sites(type_id, tiles)
	var cost: Dictionary = BuildingCatalog.cost(type_id, material)
	var count: int = 0
	while count < sites.size() and can_afford(Costs.times(cost, count + 1)):
		count += 1
	var crews: Dictionary = {}
	var free: Array[Human] = builders.filter(func(h: Human) -> bool:
		return is_instance_valid(h) and count > 0 and not _busy_on_wall_near(h, sites[0]))
	for i in free.size():
		@warning_ignore("integer_division")
		var k: int = i * count / free.size()
		var crew: Array[Human] = crews.get(k, [] as Array[Human])
		crew.append(free[i])
		crews[k] = crew
	for i in count:
		place_building(type_id, sites[i], crews.get(i, [] as Array[Human]), material, Costs.times(cost, count))
	return count

## Clic (ou bouton de validation) : le chantier est posé là où est le fantôme.
func confirm_placement() -> void:
	if _placing == "" or not _ghost_has_spot:
		return
	var line: Array[Vector2i] = _dragged_line()
	if line_sites(_placing, line).is_empty() if not line.is_empty() else not can_place(_placing, _ghost_tile):
		notify(ToastStack.Category.REFUSAL, Marine.MSG_NOT_SHORE if Marine.is_shore_building(_placing) else MSG_NO_ROOM)
		return
	var cost: Dictionary = BuildingCatalog.cost(_placing, _placing_material)
	if not can_afford(cost):
		notify(ToastStack.Category.REFUSAL, _missing_text(cost))
		cancel_placement()
		return
	var id: String = _placing
	var mat: String = _placing_material
	var tile: Vector2i = _ghost_tile
	var builders: Array[Human] = _placing_builders
	var in_line: bool = BuildingCatalog.is_in_line(id)
	var last: Vector2i = _line_last
	cancel_placement()
	var complete: bool = true
	if in_line:
		# un seul tronçon est une ligne d'une tuile
		var tiles: Array[Vector2i] = line
		if tiles.is_empty():
			tiles = [tile]
		else:
			last = tiles[-2]
		var wanted: int = line_sites(id, tiles).size()
		complete = place_line(id, tiles, builders, mat) == wanted
	else:
		place_building(id, tile, builders, mat)
	# un mur (#76, #193) se pose en ligne : le fantôme reste pour la suite,
	# à la souris comme au doigt (22/12)
	if in_line and complete and can_afford(cost):
		start_placement(id, mat)
		_line_last = tile
		if _touch_mode:
			_line_from = tile
			_ghost_to_next(tile, last)
		return
	if in_line:
		notify(ToastStack.Category.REFUSAL, "Fin de la ligne. " + _missing_text(cost), footprint_center(tile, 1))
	# au doigt, le chantier posé est l'ordre : la sélection se vide (20/12)
	if _touch_mode and not builders.is_empty():
		release_after_order()

## Le dernier tronçon posé pendant une pose en ligne, ou NO_LINE.
const NO_LINE: Vector2i = Vector2i(-1, -1)
var _line_last: Vector2i = NO_LINE

## Au doigt, le fantôme se place tout seul au tronçon suivant : dans la même
## direction, sinon sur le premier côté libre.
func _ghost_to_next(tile: Vector2i, before: Vector2i) -> void:
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
	if before != NO_LINE and dirs.has(tile - before):
		dirs.push_front(tile - before)
	for d: Vector2i in dirs:
		if can_place(_placing, tile + d):
			move_ghost(footprint_center(tile + d, 1))
			return

## Clic droit, Échap ou bouton d'annulation : plus de fantôme.
func cancel_placement() -> void:
	_line_last = NO_LINE
	_line_from = NO_LINE
	_ghost.set_line({})
	_placing = ""
	_placing_builders = []
	_ghost.visible = false
	_ghost_has_spot = false
	_update_place_buttons()

## Le bouton « Annuler » au doigt. Après une ligne de digues, c'est la fin de
## l'ordre : la sélection se vide.
func _on_place_cancel() -> void:
	var line: bool = _line_last != NO_LINE
	cancel_placement()
	if line and _touch_mode:
		release_after_order()

func is_placing() -> bool:
	return _placing != ""

## Pose un chantier : son prix est retiré, les bâtisseurs s'y mettent.
## told_cost : le prix que dit le narrateur, pour toute une ligne posée d'un coup.
func place_building(type_id: String, tile: Vector2i, builders: Array[Human] = [],
		material: String = "bois", told_cost: Dictionary = {}) -> Building:
	var cost: Dictionary = BuildingCatalog.cost(type_id, material)
	pay(cost)
	var old: Wall = _wall_to_replace(type_id, tile)
	if old != null:
		_remove_wall(old)
	var n: int = BuildingCatalog.footprint_tiles(type_id)
	var b: Building = BuildingCatalog.instantiate(type_id, material)
	b.setup(type_id, true, material)
	b.position = footprint_center(tile, n)
	_units_container.add_child(b)
	_register_building(b, footprint_tiles(tile, n))
	_clear_footprint(b, builders)
	var workers: Array[Human] = []
	for v: Human in builders:
		if is_instance_valid(v) and v.go_build(b):
			workers.append(v)
	if not workers.is_empty():
		_order_reply("ordre_construction", workers)
	narrate("chantier_pose", {"batiment": b.the_name(), "du_batiment": b.of_the_name(), "be": b.e(),
		"cout": Costs.text(cost if told_cost.is_empty() else told_cost), "travail": roundi(b.work_needed)})
	return b

## Les humains arrêtés sur l'emplacement s'en écartent (les bâtisseurs en
## sortent d'eux-mêmes avant de se mettre au travail).
func _clear_footprint(b: Building, builders: Array[Human]) -> void:
	for v: Human in _villagers:
		if not builders.has(v) and not v.is_dead() and v.is_inside(b) and v.is_settled():
			v.move_to(v.exit_point(b))

## Un coup de marteau sur un chantier : son travail s'ajoute, avec la
## maîtrise du bâtisseur (pour la qualité des fondations).
func _on_build_tick(h: Human, site: Node2D, work: float) -> void:
	play_sfx("marteau", site.global_position)
	var b := site as Building
	if b == null or not b.needs_work():
		h.stop_build()
		return
	var rework: bool = b.built
	if mode == MODE_TUTORIAL and tutorial != null and tutorial.active:
		work *= Tutorial.build_factor()
	if b.add_work(h, work, BuildingCatalog.mastery(h.stats)) and not rework:
		_on_building_completed(b, h)

## Chantier terminé : les bâtisseurs s'arrêtent, le village est prévenu.
func _on_building_completed(b: Building, last: Human) -> void:
	# ceux qui ont bâti une ferme s'y mettent aussitôt (question de la session
	# de test V1 : « à quoi sert la ferme ? »)
	var farmers: Array[Human] = builders_of(b) if b is Farm else ([] as Array[Human])
	var crew: Array[Human] = builders_of(b) if b is Wall else ([] as Array[Human])
	_stop_builds(b)
	# un mur : ils passent au tronçon suivant
	var next: Wall = _next_wall_site(b) if not crew.is_empty() else null
	if next != null:
		for v: Human in crew:
			v.go_build(next)
	tally["batiments"] += 1
	# un mur (#193) s'annonce une fois, quand toute la ligne est bâtie
	if b is Wall and _next_wall_site(b) != null:
		_update_resource_label()
		return
	var places: int = b.get_places()
	var vars: Dictionary = {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e(),
		"qualite": roundi(b.foundation_quality * 100.0), "places": places, "max": pop_capacity(),
		"plafond": pop_limit}
	if places > 0:
		notify(ToastStack.Category.PRODUCTION, "%s est terminé%s : +%d places" % [b.the_name(true), b.e(), places],
			b.position)
		narrate("maison_finie", vars, last)
		speak(last, "maison_finie")
	else:
		notify(ToastStack.Category.PRODUCTION, "%s est terminé%s" % [b.the_name(true), b.e()], b.position)
		# un bâtiment qui a son propre récit (la caserne, #46)
		var own: String = b.type_id + "_finie"
		narrate(own if Recits.has_section("narrateur." + own) else "construction_finie", vars, last)
		speak(last, "construction_finie")
	# une bibliothèque rouverte (#85) : la recherche en attente repart
	if b is Library and Techniques.current != "" and _research_stalled:
		_research_stalled = false
		narrate("recherche_reprise", {"technique": Techniques.display_name(Techniques.current),
			"part": floori(Techniques.ratio() * 100.0)})
	if b is Farm:
		var field: ResourceNode = _sow_field(b as Farm)
		for v: Human in farmers:
			if is_instance_valid(v) and not v.is_dead():
				v.go_collect(field, _town_center.get_deposit_position())
	# la fierté du village (#88)
	for v: Human in _villagers:
		v.mood.feel("fierte")
	_update_resource_label()

# -------------------------------------------------------------------------------
# Fermes (#71)
# -------------------------------------------------------------------------------
## Une ferme terminée porte son champ : une ressource de nourriture que les
## villageois récoltent et rapportent à la Maison commune.
func _sow_field(farm: Farm) -> ResourceNode:
	var node := ResourceNode.new()
	node.resource_type = ResourceNode.Type.FOOD
	node.quantity = Farm.field_food()
	node.farm = farm
	node.position = farm.position
	node.depleted.connect(_on_resource_depleted)
	_units_container.add_child(node)
	_resource_nodes.append(node)
	farm.field = node
	return node

## Ressemer un champ en chaume : il coûte du bois, puis il redonne sa
## nourriture. Faux (et un toast) si le village n'a pas de quoi.
func reseed_farm(farm: Farm) -> bool:
	if farm == null or not farm.is_fallow():
		return false
	var cost: Dictionary = Farm.reseed_cost()
	if not can_afford(cost):
		notify(ToastStack.Category.REFUSAL, "Pas assez de ressources pour ressemer : %s" % Costs.text(cost), farm.position)
		return false
	pay(cost)
	if farm.field == null or not is_instance_valid(farm.field):
		_sow_field(farm)
	else:
		farm.field.refill(Farm.field_food())
		if not _resource_nodes.has(farm.field):
			_resource_nodes.append(farm.field)
	notify(ToastStack.Category.PRODUCTION, "Champ ressemé : %s" % Costs.text(cost), farm.position)
	narrate("ferme_ressemee", {"cout": Costs.text(cost), "nourriture": Farm.field_food()})
	_update_resource_label()
	return true

## Les fermes du village (terminées, debout).
func farms() -> Array[Farm]:
	var out: Array[Farm] = []
	for b: Building in _buildings:
		if is_instance_valid(b) and b is Farm and b.built and not b.is_ruined():
			out.append(b as Farm)
	return out

func _stop_builds(b: Building) -> void:
	for v: Human in _villagers:
		if is_instance_valid(v) and v.get_build_target() == b:
			v.stop_build()

## Les humains qui bâtissent ce chantier (ou y vont).
func builders_of(b: Building) -> Array[Human]:
	var out: Array[Human] = []
	for v: Human in _villagers:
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

## Au doigt : les boutons « Poser » et « Annuler » pendant la pose (#207).
## « Poser » est grisé quand l'emplacement est refusé (fantôme rouge).
func _update_place_buttons() -> void:
	var on: bool = _placing != "" and _touch_mode
	_place_confirm.visible = on
	_place_cancel.visible = on
	if not on:
		return
	# l'emplacement a pu se libérer ou se prendre depuis le dernier tap
	if _ghost_has_spot:
		var free: bool = can_place(_placing, _ghost_tile)
		if free != _ghost.valid:
			_ghost.set_valid(free)
	_place_confirm.disabled = not _ghost_has_spot or not (_ghost.valid or _ghost.line_count() > 0)
	_layout_place_buttons()

## En bas au centre, près du pouce : au-dessus de la barre d'aide (même sur
## deux lignes), à gauche de la mini-carte quand elle est ouverte.
func _layout_place_buttons() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var total: float = _place_confirm.size.x + PLACE_BUTTON_GAP + _place_cancel.size.x
	var left: float = (view.x - total) / 2.0
	if _mini_map != null and _mini_map.is_shown():
		left = minf(left, _mini_map.position.x - PLACE_BUTTON_MARGIN - total)
	var bottom: float = minf(view.y + _help.offset_top, _help.get_global_rect().position.y) - PLACE_BUTTON_MARGIN
	_place_confirm.position = Vector2(left, bottom - _place_confirm.size.y)
	_place_cancel.position = Vector2(left + _place_confirm.size.x + PLACE_BUTTON_GAP, bottom - _place_cancel.size.y)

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
	_building_panel.rework_requested.connect(func() -> void: rework_foundations(_selected_building))
	_building_panel.reinforce_requested.connect(func() -> void: reinforce_foundations(_selected_building))
	_building_panel.maintain_requested.connect(func() -> void: maintain_building(_selected_building))
	_building_panel.renew_requested.connect(func() -> void: renew_elders())
	_building_panel.discharge_requested.connect(func() -> void: discharge_patients(_selected_building as Hospital))
	_building_panel.affordable = can_afford
	_building_panel.research_requested.connect(open_research_panel)
	_building_panel.release_researchers_requested.connect(func() -> void: release_researchers(_selected_building as Library))
	_building_panel.forge_requested.connect(func(kind: String) -> void: forge_item(_selected_building as Forge, kind))
	_building_panel.release_smith_requested.connect(func() -> void: release_smith(_selected_building as Forge))
	_building_panel.release_astronomer_requested.connect(func() -> void: release_astronomer(_selected_building as Observatory))
	_building_panel.sky_text = sky_text
	_building_panel.trade_requested.connect(func(res: String) -> void: trade_gold(_selected_building as Market, res))
	_building_panel.mint_requested.connect(func() -> void: mint_coins(_selected_building as Market))
	_building_panel.offer_requested.connect(func(id: String) -> void: deal(_selected_building as Market, id))
	_building_panel.tax_requested.connect(set_tax)
	_building_panel.caravan = caravan
	_building_panel.auto_renew_toggled.connect(func(on: bool) -> void:
		auto_renew = on
		if on:
			renew_elders())
	_cave_panel = CavePanel.new()
	_cave_panel.position = _left_column
	$UILayer.add_child(_cave_panel)
	_cave_panel.release_requested.connect(func() -> void: release_cave(_selected_cave))
	marine.build_panel($UILayer)
	# leur vraie taille tout de suite : les ressources s'écartent de leur place
	_build_menu.reset_size()
	_building_panel.reset_size()
	_ghost = PlacementGhost.new()
	_ghost.visible = false
	add_child(_ghost)
	_place_confirm = _make_place_button("✓ Poser", Charte.VERT_BOUTON)
	_place_confirm.pressed.connect(confirm_placement)
	_place_cancel = _make_place_button("✕ Annuler", Charte.ROUGE_SOMBRE)
	_place_cancel.pressed.connect(_on_place_cancel)

## Taille des deux boutons de pose, assez grands pour le doigt, écart entre
## eux et marge avec la barre d'aide et la mini-carte (en pixels).
const PLACE_BUTTON_SIZE: Vector2 = Vector2(144.0, 60.0)
const PLACE_BUTTON_GAP: float = 16.0
const PLACE_BUTTON_MARGIN: float = 10.0

func _make_place_button(text: String, color: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	Charte.style_action_button(b, color)
	b.custom_minimum_size = PLACE_BUTTON_SIZE
	b.size = PLACE_BUTTON_SIZE
	b.visible = false
	# passagers : ils n'existent que pendant la pose
	b.add_to_group(NarratorBox.TRANSIENT_GROUP)
	$UILayer.add_child(b)
	return b

## Fiche du personnage ou du bâtiment sélectionné, menu de construction et
## bouton de production, en colonne à gauche sous le bandeau des ressources.
## Place gardée en bas de l'écran pour la barre d'aide, sous le menu
## « Construire ».
const BUILD_MENU_BOTTOM_MARGIN: float = 56.0
var _menu_fit_key := Vector2(-1.0, -1.0)
var _menu_beside: bool = false

## Tâches selon la classe (#162) : « Autres tâches » ouvert. Il se referme
## quand quelqu'un de nouveau est sélectionné (un mort, un départ, non).
var others_open: bool = false
var _others_selection: Array[Human] = []

func set_others_open(on: bool) -> void:
	others_open = on
	_others_selection = _selected_units.duplicate() if on else ([] as Array[Human])
	# la place a changé : on cherche à nouveau la disposition du menu
	_menu_fit_key = Vector2(-1.0, -1.0)

## Les tâches principales de la sélection (#162) : celles d'au moins une
## de ses classes.
func selection_tasks() -> Array[String]:
	var ids: Array = []
	for v: Human in _selected_units:
		if is_instance_valid(v) and not ids.has(v.class_id):
			ids.append(v.class_id)
	return UnitStats.primary_tasks_of(ids)

func _check_others() -> void:
	if not others_open:
		return
	if _selected_units.is_empty():
		set_others_open(false)
		return
	for v: Human in _selected_units:
		if not _others_selection.has(v):
			set_others_open(false)
			return

func _layout_left_panels() -> void:
	var left: float = _left_column.x
	var y: float = _left_column.y
	_check_others()
	var tasks: Array[String] = selection_tasks()
	# « Autres tâches » : construire ou s'entraîner, si l'un des deux manque
	# (la récolte se donne au clic droit, pas dans la fiche)
	# mais pas pour l'intellectuel, qui ne sait faire ni l'un ni l'autre
	var builders: bool = _selected_units.any(func(v: Human) -> bool: return is_instance_valid(v) and v.can_do("construire"))
	var others: bool = not (tasks.has("construire") and tasks.has("entrainement")) and builders
	_selection_panel.set_tasks(tasks.has("entrainement"), others, others_open)
	# une autre sélection : sa fiche s'affiche en entier (#159)
	if _selection_panel.collapsed and _selected_units != _collapsed_for:
		_selection_panel.collapsed = false
	_selection_panel.show_selection(_selected_units)
	if _selection_panel.visible:
		y = _selection_panel.position.y + _selection_panel.size.y + 6.0
	# « Construire » : une tâche principale, ou ouvert sous « Autres tâches » (#162)
	_build_menu.visible = not _selected_units.is_empty() and _placing == "" and not _selection_panel.collapsed \
		and (tasks.has("construire") or others_open) and builders
	if _build_menu.visible:
		_build_menu.set_secondary(not tasks.has("construire"))
		_build_menu.refresh(can_afford)
		_build_menu.position = Vector2(left, y)
		# trop haut sous la fiche (elle a grandi au sprint 13) : en deux
		# colonnes, bois et pierre côte à côte, pour que la dernière ligne
		# (la ferme) reste visible
		var bottom: float = get_viewport().get_visible_rect().size.y - BUILD_MENU_BOTTOM_MARGIN
		# la place a changé (fiche, écran) : on cherche à nouveau la disposition
		var key := Vector2(y, bottom)
		if key != _menu_fit_key:
			_menu_fit_key = key
			_build_menu.set_max_height(INF)
			_build_menu.set_columns(1)
			_build_menu.set_compact(false)
			_menu_beside = false
			# un peu trop haut : des lignes plus basses suffisent
			if y + _build_menu.size.y > bottom:
				_build_menu.set_compact(true)
			if y + _build_menu.size.y > bottom:
				_build_menu.set_compact(false)
				_build_menu.set_columns(2)
			# toujours trop haut (la fiche d'un seul personnage, deux camps de
			# plus au sprint 15) : le menu se met à droite de la fiche, sur une colonne
			if y + _build_menu.size.y > bottom and _selection_panel.visible:
				_build_menu.set_columns(1)
				_build_menu.set_compact(_left_column.y + _build_menu.size.y > bottom)
				_menu_beside = true
			# même là, trop de lignes (la palissade et l'observatoire, sprint 24) :
			# la liste défile
			_build_menu.set_max_height(bottom - (_left_column.y if _menu_beside else y))
		if _menu_beside:
			_build_menu.position = Vector2(_selection_panel.position.x + _selection_panel.size.x + 6.0, _left_column.y)
	# des villageois sélectionnés passent avant : leur fiche et leur menu
	var b: Building = _selected_building if _selected_building != null and is_instance_valid(_selected_building) \
		and _selected_units.is_empty() else null
	_building_panel.foe_forms = ""
	_building_panel.foe_next = ""
	if b != null and not b.is_own() and enemy_camp != null and enemy_camp.producers.has(b):
		_building_panel.foe_forms = enemy_camp.forms_text(b)
		if not enemy_camp.finished and mode != MODE_STORY:
			_building_panel.foe_next = clock_text(enemy_camp.time_to_next())
	_building_panel.show_building(b, builders_of(b).size() if b != null else 0,
		best_rework_quality() if b != null else -1.0, carers_of(b) if b != null else 0)
	_building_panel.show_renewal(b != null and b == _town_center and not b.is_ruined(), elders().size(), auto_renew)
	var cave: Cave = _selected_cave if _selected_cave != null and is_instance_valid(_selected_cave) \
		and _selected_units.is_empty() else null
	_cave_panel.show_cave(cave)
	if cave != null:
		_cave_panel.position = _left_column
	if _building_panel.visible:
		_building_panel.position = _left_column
		# les boutons de production visibles, en colonne sous la fiche
		var pos := Vector2(left, _building_panel.position.y + _building_panel.size.y + 6.0)
		for class_id: String in _product_buttons:
			var button: Button = _product_buttons[class_id][0]
			button.position = pos
			if button.visible:
				pos.y += button.size.y + 6.0
	_update_cataclysm_panel()

## Le panneau Cataclysme se replie tant qu'une fiche ou un menu occupe la
## colonne de gauche (recette en ligne du 20/12 : le menu « Construire » s'y
## superposait) ; il revient quand la sélection se vide, si son bouton est
## enfoncé.
func _update_cataclysm_panel() -> void:
	if cataclysm_panel == null or _cataclysm_button == null:
		return
	var busy: bool = false
	for c: Control in [_selection_panel, _build_menu, _building_panel, _cave_panel, _multi_bar, marine.panel]:
		if c != null and c.visible:
			busy = true
	cataclysm_panel.visible = _cataclysm_button.button_pressed and not busy

## Un bâtiment détruit (#38) : il reste en ruine ; un chantier, lui,
## disparaît.
func _on_building_destroyed(b: Building) -> void:
	play_sfx("ecroulement", b.global_position)
	_stop_repairs(b)
	_stop_builds(b)
	if _is_line_wall(b) and not b.tiles.is_empty():
		_open_wall(b)  # la brèche : on passe par là
	if not b.is_own():
		_on_foe_building_destroyed(b)
		return
	if b == _town_center:
		Unit.care_point = Vector2.INF
		_on_town_center_destroyed()
		_check_village_gone.call_deferred()
		return
	if not b.built:
		notify(ToastStack.Category.ALERT, "Le chantier de %s est détruit" % b.the_name(), b.position)
		_unregister_building(b)
		b.queue_free()
		return
	var lost: int = BuildingCatalog.places(b.type_id)
	var vars: Dictionary = {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e(),
		"places": lost, "population": population_used(), "max": pop_capacity()}
	if lost > 0:
		notify(ToastStack.Category.ALERT, "%s est détruit%s : −%d places" % [b.the_name(true), b.e(), lost], b.position)
	else:
		notify(ToastStack.Category.ALERT, "%s est détruit%s" % [b.the_name(true), b.e()], b.position)
	if not b.has_collapsed:
		narrate("batiment_detruit", vars)
		if not _is_line_wall(b):
			market_shock("batiment")
	if b is Library:
		_on_library_lost()
	if lost > 0 and population_used() > pop_capacity():
		narrate("places_perdues", vars)
	_update_resource_label()

## Détruit (#38) : il reste en ruine, sans production ni dépôt. Dans un
## mode avec un but (#79, #145), la partie est perdue.
func _on_town_center_destroyed() -> void:
	_update_product_buttons()
	_update_resource_label()
	notify(ToastStack.Category.ALERT, "La Maison commune est détruite", _town_center.position)
	if not _town_center.has_collapsed:
		narrate("town_center_detruit")
	if has_goal():
		end_game(false, "La Maison commune est tombée : sans elle, le village ne peut plus vivre.")

## Places de population (#90) : celles de la Maison commune et des maisons
## terminées et debout, jamais plus de pop_limit.
func pop_capacity() -> int:
	if mode == MODE_STORY and not bool(StoryWorld.map_value("maison", true)):
		return pop_limit  # l'îlot : on y passe, on n'y loge pas
	var n: int = 0
	for b: Building in _buildings:
		if b.is_own():
			n += b.get_places()
	return mini(n, pop_limit)

## Le plafond de cette partie : POP_LIMIT, sauf dans le mode Histoire.
var pop_limit: int = POP_LIMIT

## Une unité prête peut-elle sortir (#90) ? Il faut une place libre pour
## elle, sans compter le reste de la file.
func _has_room(class_id: String) -> bool:
	return UnitStats.production_places(class_id) == 0 or population_used() + UnitStats.production_places(class_id) <= pop_capacity()

## Places occupées par les vivants (#47) : un chevalier en prend deux.
func population_used() -> int:
	var n: int = 0
	for v: Human in _villagers:
		n += UnitStats.production_places(v.class_id)
	return n

func _population_total() -> int:
	var n: int = population_used()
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
		"metal":
			return _metal
		"pieces":
			return _coins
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
		"metal":
			_metal += n
		"pieces":
			_coins += n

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
	return {"bois": ICON_WOOD, "pierre": ICON_STONE, "or": ICON_GOLD, "nourriture": ICON_FOOD, "metal": ICON_METAL, "pieces": ICON_COIN}.get(res, null)

## Le prix d'un villageois (#148 : 50 nourriture), lu dans classes.cfg.
func villager_cost() -> Dictionary:
	return UnitStats.production_cost("villageois")

## Où sort un personnage produit (#156) : devant le bâtiment (plus bas à
## l'écran, jamais derrière son toit), sur une tuile libre et praticable, à
## l'écart des autres personnages pour qu'ils ne s'empilent pas ; la plus
## proche du coin de devant.
const SPAWN_SPACING: float = 48.0
func spawn_tile(b: Building) -> Vector2i:
	var lo: Vector2i = b.tiles[0]
	var hi: Vector2i = b.tiles[0]
	for t: Vector2i in b.tiles:
		lo = Vector2i(mini(lo.x, t.x), mini(lo.y, t.y))
		hi = Vector2i(maxi(hi.x, t.x), maxi(hi.y, t.y))
	var front: Vector2 = b.position + Vector2(0.0, b.get_footprint_half().y)
	var best: Vector2i = Vector2i(-1, -1)
	var best_d: float = INF
	for x: int in range(lo.x - 4, hi.x + 5):
		for y: int in range(lo.y - 4, hi.y + 5):
			var t := Vector2i(x, y)
			# devant : la tuile touche ou dépasse le bord avant du bâtiment
			if x <= hi.x and y <= hi.y:
				continue
			if not IsoUtils.in_bounds(t, Vector2i(MAP_W, MAP_H)) or _occupied_tiles.has(t):
				continue
			var p: Vector2 = _tile_to_screen(x, y)
			if path_grid != null and path_grid.is_blocked_at(p):
				continue
			var d: float = p.distance_to(front)
			if d >= best_d:
				continue
			var crowded: bool = false
			for v: Human in _villagers:
				if is_instance_valid(v) and not v.is_dead() and v.position.distance_to(p) < SPAWN_SPACING:
					crowded = true
					break
			if not crowded:
				best = t
				best_d = d
	if best.x < 0:
		return _find_free_tile_near(hi)
	return best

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
	if landscape:
		_spawn_caves()
	if wildlife:
		dens = _spawn_dens(maxi(0, pack_count() - _caves.size()))
	if berries:
		_spawn_berries(dens)
	if landscape:
		_spawn_landscape()
	else:
		_spawn_resource_batch(ResourceNode.Type.WOOD, WOOD_COUNT - dens.size())
		_spawn_resource_batch(ResourceNode.Type.GOLD, GOLD_COUNT)
		_spawn_resource_batch(ResourceNode.Type.STONE, STONE_COUNT)
	_spawn_packs(dens)
	if wildlife:
		_spawn_cave_packs()

# -------------------------------------------------------------------------------
# La mini-carte (#134)
# -------------------------------------------------------------------------------
## En bas à droite, au-dessus de la barre d'aide : le sol du plan, les
## ressources et les grottes ; les bâtiments, les personnages et la vue
## redessinés quelques fois par seconde.
func _build_mini_map() -> void:
	_mini_map = MiniMap.new()
	_mini_map.name = "MiniCarte"
	$UILayer.add_child(_mini_map)
	var ground := PackedByteArray()
	if plan != null:
		ground = plan.ground
	_mini_map.setup(Vector2i(MAP_W, MAP_H), ground)
	for n: ResourceNode in _resource_nodes:
		if not n.is_depleted():
			_mini_map.mark(IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)), MiniMap.resource_color(n))
	for cave: Cave in _caves:
		for t: Vector2i in cave.tiles():
			_mini_map.mark(t, MiniMap.COLOR_CAVE)
	_mini_map.buildings_source = _mini_map_buildings
	_mini_map.units_source = _mini_map_units
	_mini_map.view_source = func() -> Rect2: return view_rect(0.0)
	_mini_map.zones_source = _forecast_rings
	_mini_map.jump_requested.connect(_focus_camera)
	_mini_map.order_requested.connect(_mini_map_order)
	_mini_map.toggled.connect(func(on: bool) -> void:
		_layout_mini_map()
		if not on:
			narrate("minicarte_cachee"))
	# sous l'encadré du narrateur, qui passe devant
	$UILayer.move_child(_mini_map, _narrator_box.get_index())
	_camera.ui_layer = $UILayer
	get_viewport().size_changed.connect(_layout_mini_map)
	get_viewport().size_changed.connect(_update_fullscreen_button)
	_update_fullscreen_button()
	_help.resized.connect(_layout_mini_map)
	_layout_mini_map()

## Taille et place : plus grande au doigt, jamais plus de 42 % de l'écran ;
## collée au bord droit, au-dessus de la barre d'aide.
func _layout_mini_map() -> void:
	if _mini_map == null:
		return
	var view: Vector2 = get_viewport().get_visible_rect().size
	var w: float = MiniMap.WIDTH_TOUCH if _touch_mode else MiniMap.WIDTH_MOUSE
	w = minf(w, view.x * MiniMap.MAX_SCREEN_SHARE)
	_mini_map.set_width(w)
	# au-dessus de la barre d'aide, même quand elle passe sur deux lignes
	var bottom: float = minf(view.y + _help.offset_top, _help.get_global_rect().position.y) - 6.0
	_mini_map.position = Vector2(view.x - w - 10.0, bottom - _mini_map.size.y)
	# l'encadré du narrateur se pose entre la mini-carte et les fiches (#150)
	_narrator_box.bottom_margin = -_help.offset_top + 8.0
	_narrator_box.fit()

func _mini_map_buildings() -> Array:
	var out: Array = []
	for b: Building in _buildings:
		if b.tiles.is_empty():
			continue
		var top: Vector2i = b.tiles[0]
		for t: Vector2i in b.tiles:
			top = Vector2i(mini(top.x, t.x), mini(top.y, t.y))
		var color: Color = MiniMap.COLOR_BUILDING if b.is_own() else Factions.color_of(b.faction)  # #80
		if b is WitchHut and not b.is_own():
			color = WITCH_COLOR  # la hutte de la sorcière (#183)
		out.append([top, b.get_footprint_tiles(), MiniMap.COLOR_RUIN if b.is_ruined() else color])
	return out

func _mini_map_units() -> Array:
	var out: Array = []
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		var u := node as Unit
		if u == null or u.is_dead() or not u.visible:
			continue
		var color: Color = MiniMap.COLOR_VILLAGER
		if u.faction == Unit.Faction.WILD:
			color = MiniMap.COLOR_WILD if u is Boar else MiniMap.COLOR_GAME
		elif u.faction != Unit.Faction.PLAYER:
			color = Factions.color_of(u.faction)  # couleur de camp (#56)
		out.append([u.position, color])
	return out

## Clic droit sur la mini-carte : les villageois sélectionnés y vont.
func _mini_map_order(world_pos: Vector2) -> void:
	if _selected_units.is_empty():
		return
	if _handle_move(world_pos):
		_order_reply("ordre_detour" if last_move_detour else ("ordre_loin" if last_move_far else "ordre_deplacement"),
			_selected_units)

## Touche M : montrer ou cacher la mini-carte.
func toggle_mini_map() -> void:
	if _mini_map != null:
		_mini_map.set_shown(not _mini_map.is_shown(), true)

# -------------------------------------------------------------------------------
# Les grottes (#133)
# -------------------------------------------------------------------------------
## Pose les grottes du plan : leur emprise est prise (ni bâtiment ni
## ressource) et bouchée pour la recherche de chemin.
func _spawn_caves() -> void:
	if plan == null:
		return
	for top: Vector2i in plan.caves:
		add_cave(top)

## Une meute dans chaque grotte, tant qu'il en reste à placer (les autres
## vivent autour d'un arbre).
func _spawn_cave_packs() -> void:
	var rng: RandomNumberGenerator = map_rng("grottes")
	for i in mini(_caves.size(), pack_count()):
		add_cave_pack(_caves[i], rng.randi_range(BoarPack.MIN_SIZE, BoarPack.MAX_SIZE), rng)

## Une meute qui vit dans cette grotte, avec count sangliers.
func add_cave_pack(cave: Cave, count: int, rng: RandomNumberGenerator = null) -> BoarPack:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var pack := BoarPack.new()
	pack.name = "Meute%d" % (_packs.size() + 1)
	_map_container.add_child(pack)
	pack.setup_in_cave(cave, count, _units_container, rng)
	for boar: Boar in pack.members:
		_watch_boar(boar)
	pack.charged.connect(_on_pack_charged)
	_packs.append(pack)
	return pack

## Les grottes de la carte.
func get_caves() -> Array[Cave]:
	return _caves

## Ajoute une grotte (tests, ou une carte sans paysage).
func add_cave(top: Vector2i) -> Cave:
	var cave := Cave.new()
	cave.name = "Grotte%d" % (_caves.size() + 1)
	_units_container.add_child(cave)
	cave.place(top)
	var tiles: Array[Vector2i] = cave.tiles()
	for t: Vector2i in tiles:
		_occupied_tiles[t] = true
	_block(cave, tiles)
	_caves.append(cave)
	return cave

## La grotte sous ce point, ou null.
func _cave_at(world_pos: Vector2) -> Cave:
	var picked: Cave = null
	for cave: Cave in _caves:
		if cave.contains_point(world_pos) and (picked == null or cave.position.y > picked.position.y):
			picked = cave
	return picked

func select_cave(cave: Cave) -> void:
	_deselect_all()
	_select_building(null)
	_selected_cave = cave
	if cave != null:
		cave.set_selected(true)
	_layout_left_panels()

func get_selected_cave() -> Cave:
	return _selected_cave

func _unselect_cave() -> void:
	if _selected_cave != null and is_instance_valid(_selected_cave):
		_selected_cave.set_selected(false)
	_selected_cave = null

## Ordre : les villageois sélectionnés vont s'abriter dans la grotte. Refus
## si une meute y vit, ou s'il n'y a plus de place. Renvoie ceux qui y vont.
func order_shelter(cave: Cave) -> Array[Human]:
	var going: Array[Human] = []
	if cave.is_den():
		notify(ToastStack.Category.REFUSAL, MSG_CAVE_DEN, cave.entrance())
		narrate("grotte_repaire")
		return going
	var room: int = Cave.CAPACITY - cave.sheltered_count() - _walking_to(cave)
	if room <= 0:
		notify(ToastStack.Category.REFUSAL, MSG_CAVE_FULL % Cave.CAPACITY, cave.entrance())
		return going
	for v: Human in _selected_units:
		if going.size() >= room:
			break
		if v.go_shelter(cave):
			going.append(v)
	if going.size() < _selected_units.size():
		notify(ToastStack.Category.REFUSAL, MSG_CAVE_FULL % Cave.CAPACITY, cave.entrance())
	if not going.is_empty():
		_order_reply("ordre_grotte", going)
	return going

# -------------------------------------------------------------------------------
# L'hôpital (#119)
# -------------------------------------------------------------------------------
const MSG_HOSPITAL_FULL: String = "L'hôpital est plein (%d patients)"
const MSG_NOT_WOUNDED: String = "Personne n'est blessé dans la sélection"

func _any_wounded(units: Array[Human]) -> bool:
	for v: Human in units:
		if v.health.is_wounded() and not v.is_dead():
			return true
	return false

## Clic droit sur l'hôpital : les blessés de la sélection y vont, dans la
## limite des places ; les autres restent où ils sont. Renvoie ceux qui y vont.
func order_hospital(hospital: Hospital, chosen: Array[Human] = []) -> Array[Human]:
	var units: Array[Human] = chosen if not chosen.is_empty() else _selected_units
	var going: Array[Human] = []
	if hospital == null or not hospital.is_open():
		return going
	if not _any_wounded(units):
		notify(ToastStack.Category.REFUSAL, MSG_NOT_WOUNDED, hospital.position)
		return going
	var room: int = hospital.capacity() - hospital.patients.size() - _walking_to_hospital(hospital)
	var refused: bool = false
	for v: Human in units:
		if not v.health.is_wounded() or v.is_dead():
			continue
		if going.size() >= room:
			refused = true
			break
		if v.go_hospital(hospital):
			going.append(v)
	if refused or room <= 0:
		notify(ToastStack.Category.REFUSAL, MSG_HOSPITAL_FULL % hospital.capacity(), hospital.position)
	if not going.is_empty():
		_order_reply("ordre_hopital", going)
	return going

## Combien de blessés marchent déjà vers cet hôpital.
func _walking_to_hospital(hospital: Hospital) -> int:
	var n: int = 0
	for v: Human in _villagers:
		if v.get_hospital_target() == hospital:
			n += 1
	return n

## « Faire sortir les patients » : tout le monde sort devant la porte.
func discharge_patients(hospital: Hospital) -> int:
	if hospital == null or not is_instance_valid(hospital):
		return 0
	var n: int = hospital.release_all()
	_layout_left_panels()
	return n

# -------------------------------------------------------------------------------
# La bibliothèque et la recherche (#85)
# -------------------------------------------------------------------------------
const MSG_LIBRARY_FULL: String = "La bibliothèque est pleine (%d chercheurs)"
const MSG_RESEARCH_BUSY: String = "Une recherche est déjà en cours"

var research_panel: ResearchPanel = null
## Vrai quand la recherche s'est arrêtée faute de bibliothèque debout : la
## prochaine bibliothèque terminée le dit (« La recherche reprend »).
var _research_stalled: bool = false

## Les bibliothèques ouvertes du village.
func libraries() -> Array[Library]:
	var out: Array[Library] = []
	for b: Building in _buildings:
		if b is Library and b.is_own() and (b as Library).is_open():
			out.append(b as Library)
	return out

## Les chercheurs au travail, dans toutes les bibliothèques.
func researchers() -> Array[Human]:
	var out: Array[Human] = []
	for lib: Library in libraries():
		for h: Human in lib.researchers:
			if is_instance_valid(h) and not h.is_dead():
				out.append(h)
	return out

## Le savoir réuni par seconde par tout le village.
func knowledge_rate() -> float:
	var rate: float = 0.0
	for lib: Library in libraries():
		rate += lib.knowledge_rate()
	# la démonstration n'attend pas des minutes une découverte
	return rate * StoryVillage.research_factor() if mode == MODE_STORY else rate

## Clic droit sur la bibliothèque : la sélection y entre, dans la limite des
## places. Renvoie ceux qui y vont.
func order_library(library: Library, chosen: Array[Human] = []) -> Array[Human]:
	var units: Array[Human] = chosen if not chosen.is_empty() else _selected_units
	var going: Array[Human] = []
	if library == null or not library.is_open():
		return going
	var room: int = library.capacity() - library.researchers.size() - _walking_to_library(library)
	var refused: bool = false
	for v: Human in units:
		if v.is_dead() or v.is_in_workshop() or v.get_library_target() == library:
			continue
		if going.size() >= room:
			refused = true
			break
		if v.go_library(library):
			going.append(v)
	if refused or room <= 0:
		notify(ToastStack.Category.REFUSAL, MSG_LIBRARY_FULL % library.capacity(), library.position)
	if not going.is_empty():
		_order_reply("ordre_bibliotheque", going)
	return going

func _walking_to_library(library: Library) -> int:
	var n: int = 0
	for v: Human in _villagers:
		if v.get_library_target() == library:
			n += 1
	return n

## « Faire sortir les chercheurs » : tout le monde sort devant la porte.
func release_researchers(library: Library) -> int:
	if library == null or not is_instance_valid(library):
		return 0
	var n: int = library.release_all()
	_layout_left_panels()
	return n

## « Faire sortir le forgeron » : il sort devant la porte.
func release_smith(forge: Forge) -> int:
	if forge == null or not is_instance_valid(forge):
		return 0
	var n: int = forge.release_all()
	_layout_left_panels()
	return n

func open_research_panel() -> void:
	if research_panel == null:
		return
	research_panel.rate = knowledge_rate()
	research_panel.researchers = researchers().size()
	research_panel.right_limit = tutorial.frame_left() if tutorial != null else INF
	research_panel.open_panel()

## Lance une recherche : son prix est payé tout de suite. Faux si elle n'est
## pas disponible, si une autre est en cours, ou si le village ne peut pas payer.
func start_research(id: String) -> bool:
	if Techniques.current != "":
		notify(ToastStack.Category.REFUSAL, MSG_RESEARCH_BUSY)
		return false
	if not Techniques.can_start(id):
		return false
	var price: Dictionary = Techniques.cost(id)
	if not can_afford(price):
		notify(ToastStack.Category.REFUSAL, "Pas assez de ressources : %s" % Costs.text(price))
		return false
	pay(price)
	Techniques.start(id, price)
	_research_stalled = libraries().is_empty()
	notify(ToastStack.Category.PRODUCTION, "Recherche lancée : %s" % Techniques.display_name(id))
	narrate("recherche_lancee", {"technique": Techniques.display_name(id), "cout": Costs.text(price),
		"savoir": roundi(Techniques.points(id)), "chercheurs": researchers().size()})
	_update_resource_label()
	return true

## Abandonne la recherche en cours : son prix est rendu.
func abandon_research() -> Dictionary:
	if Techniques.current == "":
		return {}
	var name: String = Techniques.display_name(Techniques.current)
	var back: Dictionary = Techniques.abandon()
	refund(back)
	_research_stalled = false
	notify(ToastStack.Category.PRODUCTION, "Recherche abandonnée : %s rendus" % Costs.text(back) if not back.is_empty()
		else "Recherche abandonnée")
	narrate("recherche_abandonnee", {"technique": name, "rendu": Costs.text(back) if not back.is_empty() else "rien"})
	_update_resource_label()
	return back

## Chaque image : le savoir des chercheurs s'ajoute à la recherche en cours.
func _research_tick(delta: float) -> void:
	if research_panel != null and research_panel.visible:
		research_panel.rate = knowledge_rate()
		research_panel.researchers = researchers().size()
		research_panel.refresh()
	if Techniques.current == "" or delta <= 0.0:
		return
	var found: String = Techniques.advance(knowledge_rate() * delta)
	if found != "":
		_on_discovery(found)

## Une découverte : le village l'apprend, et ce qu'elle change.
func _on_discovery(id: String) -> void:
	tally["techniques"] = int(tally.get("techniques", 0)) + 1
	var vars: Dictionary = {"technique": Techniques.display_name(id), "effet": Techniques.summary(id)}
	var at: Vector2 = libraries()[0].position if not libraries().is_empty() else Vector2.INF
	notify(ToastStack.Category.PRODUCTION, "Découverte : %s" % Techniques.display_name(id), at)
	narrate("decouverte", vars)
	play_sfx("decouverte", at)
	# la fierté du village (#88)
	for v: Human in _villagers:
		v.mood.feel("fierte")
	_update_resource_label()

## Une bibliothèque tombe : s'il n'en reste aucune, la recherche s'arrête,
## sans rien perdre (décision du PO).
func _on_library_lost() -> void:
	if Techniques.current == "" or not libraries().is_empty():
		return
	_research_stalled = true
	narrate("recherche_arretee", {"technique": Techniques.display_name(Techniques.current),
		"part": floori(Techniques.ratio() * 100.0)})

# -------------------------------------------------------------------------------
# La forge : armes et armures en métal céleste (#86)
# -------------------------------------------------------------------------------
const MSG_FORGE_FULL: String = "La forge a déjà son forgeron (%d place)"
const MSG_LOCKED: String = "Il faut d'abord découvrir « %s » à la bibliothèque"
const MSG_NO_GEAR: String = "Rien à prendre à la forge : forgez d'abord des armes ou des armures"
const MSG_NO_SMITH_ROOM: String = "Personne ne peut forger : la forge a déjà son forgeron"

## Les forges ouvertes du village.
func forges() -> Array[Forge]:
	var out: Array[Forge] = []
	for b: Building in _buildings:
		if b is Forge and b.is_own() and (b as Forge).is_open():
			out.append(b as Forge)
	return out

## Clic droit sur la forge : les soldats, les archers et les chevaliers à qui il manque
## quelque chose viennent le prendre ; les autres y entrent forger, dans la
## limite des places. Renvoie ceux qui y vont.
func order_forge(forge: Forge, chosen: Array[Human] = []) -> Array[Human]:
	var units: Array[Human] = chosen if not chosen.is_empty() else _selected_units
	var going: Array[Human] = []
	if forge == null or not forge.is_open():
		return going
	var wearers: Array[Human] = []
	var smiths: Array[Human] = []
	for v: Human in units:
		if v.is_dead() or v.is_in_workshop():
			continue
		if v.can_wear_gear():
			if v.lacks_gear():
				wearers.append(v)
		elif v.can_do("forger"):
			smiths.append(v)
	if not wearers.is_empty():
		if not forge.has_stock():
			notify(ToastStack.Category.REFUSAL, MSG_NO_GEAR, forge.position)
		else:
			var equipping: Array[Human] = []
			for v: Human in wearers:
				if v.go_equip(forge):
					equipping.append(v)
			going.append_array(equipping)
			if not equipping.is_empty():
				_order_reply("ordre_equipement", equipping)
	if not smiths.is_empty():
		var room: int = forge.capacity() - forge.workers.size() - _walking_to_workshop(forge)
		var sent: Array[Human] = []
		for v: Human in smiths:
			if sent.size() >= room:
				break
			if v.go_workshop(forge):
				sent.append(v)
		if sent.is_empty():
			notify(ToastStack.Category.REFUSAL, MSG_NO_SMITH_ROOM, forge.position)
		else:
			going.append_array(sent)
			_order_reply("ordre_forge", sent)
	return going

func _walking_to_workshop(w: Workshop) -> int:
	var n: int = 0
	for v: Human in _villagers:
		if v.get_workshop_target() == w:
			n += 1
	return n

# -------------------------------------------------------------------------------
# L'observatoire : un astronome voit venir les apocalypses (#78)
# -------------------------------------------------------------------------------
const MSG_OBSERVATORY_FULL: String = "L'observatoire a déjà son astronome (%d place)"
const MSG_CANNOT_READ_SKY: String = "Pour lire le ciel, il faut %d d'intelligence : envoyez un artisan, ou faites étudier quelqu'un à la bibliothèque"

func observatories() -> Array[Observatory]:
	var out: Array[Observatory] = []
	for b: Building in _buildings:
		if b is Observatory and b.is_own() and (b as Observatory).is_open():
			out.append(b as Observatory)
	return out

## Clic droit sur l'observatoire : le plus intelligent de la sélection y
## entre, s'il sait lire le ciel et s'il reste de la place.
func order_observatory(observatory: Observatory, chosen: Array[Human] = []) -> Array[Human]:
	var units: Array[Human] = chosen if not chosen.is_empty() else _selected_units
	var going: Array[Human] = []
	if observatory == null or not observatory.is_open():
		return going
	var able: Array[Human] = []
	for v: Human in units:
		if not v.is_dead() and not v.is_in_workshop() and v.get_workshop_target() != observatory:
			able.append(v)
	if able.is_empty():
		return going
	var room: int = observatory.capacity() - observatory.workers.size() - _walking_to_workshop(observatory)
	if room <= 0:
		notify(ToastStack.Category.REFUSAL, MSG_OBSERVATORY_FULL % observatory.capacity(), observatory.position)
		speak(able[0], "refus_observatoire")
		return going
	able.sort_custom(func(a: Human, b: Human) -> bool:
		return a.stats.get_stat("intelligence") > b.stats.get_stat("intelligence"))
	if not Observatory.can_read_sky(able[0]):
		notify(ToastStack.Category.REFUSAL, MSG_CANNOT_READ_SKY % ceili(Observatory.min_intelligence()), observatory.position)
		speak(able[0], "refus_astronome")
		return going
	for v: Human in able:
		if going.size() >= room or not Observatory.can_read_sky(v):
			break
		if v.go_workshop(observatory):
			going.append(v)
	if not going.is_empty():
		_order_reply("ordre_observatoire", going)
	return going

## « Faire sortir l'astronome » : il sort devant la porte.
func release_astronomer(observatory: Observatory) -> int:
	if observatory == null or not is_instance_valid(observatory):
		return 0
	var n: int = observatory.release_all()
	_layout_left_panels()
	return n

## Ce que dit le ciel, pour la fiche de l'observatoire : la prochaine
## apocalypse annoncée, vraie ou fausse.
func sky_text() -> String:
	if apocalypses == null or not apocalypses.is_on():
		return "rien à prévoir dans cette partie"
	for e: Apocalypses.Event in apocalypses.announced():
		if e.aftershock:
			continue
		return "%s %s, d'ici %s" % [Apocalypses.kind_with_article(e.kind), where_text(e.center),
			EndScreen.duration_text(maxf(0.0, e.at - apocalypses.elapsed))]
	for o: Observatory in observatories():
		if o.is_watching():
			return "rien pour l'instant"
	return "personne n'observe"

var _forecast_zone: ForecastZone = null

## Les contours des zones annoncées, pour la mini-carte.
func _forecast_rings() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	if _forecast_zone != null:
		for e: Apocalypses.Event in _forecast_zone.events():
			out.append(ForecastZone.ring(e))
	return out

## Commande une pièce à la forge : payée tout de suite (métal céleste et or).
func forge_item(forge: Forge, kind: String) -> bool:
	if forge == null or not forge.is_open() or not kind in Forge.KINDS:
		return false
	var price: Dictionary = Forge.item_cost(kind)
	if not can_afford(price):
		notify(ToastStack.Category.REFUSAL, _missing_text(price), forge.position)
		return false
	pay(price)
	forge.order(kind)
	if forge.workers.is_empty():
		narrate("forge_sans_forgeron", {"piece": Forge.NAMES[kind]})
	_update_resource_label()
	return true

## Chaque image : les forgerons travaillent à la pièce en cours.
func _forge_tick(delta: float) -> void:
	for forge: Forge in forges():
		var kind: String = forge.advance(delta)
		if kind == "":
			continue
		var name: String = Forge.NAMES[kind]
		notify(ToastStack.Category.PRODUCTION, "Forgée : une %s en métal céleste" % name, forge.position)
		narrate("piece_forgee", {"piece": name, "bonus": roundi((Forge.bonus(kind) - 1.0) * 100.0),
			"carac": "d'attaque" if kind == "arme" else "de défense"})
		play_sfx("enclume", forge.global_position)

## Le marché : un lot d'or contre du bois ou de la nourriture, tout de suite.
## L'or monte, la ressource donnée baisse (Trade).
func trade_gold(market: Market, res: String) -> bool:
	if market == null or not is_instance_valid(market) or not market.is_own() or not market.is_open() \
			or not res in Trade.GIVEN:
		return false
	var price: Dictionary = Trade.price(res)
	if not can_afford(price):
		notify(ToastStack.Category.REFUSAL, _missing_text(price), market.position)
		return false
	pay(price)
	_gold += Trade.lot()
	Trade.sold(res)
	Trade.bought("or")
	notify(ToastStack.Category.HARVEST, "+%d or contre %s%s" % [Trade.lot(), Costs.text(price),
		_levy(Taxes.gold_value(Trade.lot()))], market.position)
	narrate("echange", {"or": Trade.lot(), "prix": Costs.text(price), "suivant": Costs.text(Trade.price(res)),
		"baisse": roundi(Trade.half_life() / 60.0)})
	_update_resource_label()
	return true

# -------------------------------------------------------------------------------
# La monnaie et le marchand de passage (#87)
# -------------------------------------------------------------------------------
var caravan: Caravan = null

func _build_caravan() -> void:
	caravan = Caravan.new()
	caravan.name = "Marchand"
	caravan.setup(self)
	add_child(caravan)
	caravan.came.connect(func() -> void:
		notify(ToastStack.Category.WORLD, "Un marchand arrive au loin, avec son âne", caravan.merchant.position, ICON_COIN)
		narrate("marchand_en_route"))
	caravan.settled.connect(func() -> void:
		notify(ToastStack.Category.PRODUCTION, "Le marchand est au marché, pour %d minutes" % roundi(caravan.left / 60.0),
			caravan.merchant.position, ICON_COIN)
		narrate("marchand_arrive", {"duree": roundi(caravan.left / 60.0)})
		play_sfx("piece", caravan.merchant.position))
	caravan.went.connect(func() -> void: narrate("marchand_part"))

func _can_deal(market: Market) -> bool:
	return market != null and is_instance_valid(market) and market.is_own() and market.is_open()

## Frapper des pièces au marché, une fois la monnaie découverte.
func mint_coins(market: Market) -> bool:
	if not _can_deal(market) or not Techniques.is_known(Caravan.TECHNIQUE):
		return false
	var cost: Dictionary = Caravan.mint_cost()
	if not can_afford(cost):
		notify(ToastStack.Category.REFUSAL, _missing_text(cost), market.position)
		return false
	pay(cost)
	refund({"pieces": Caravan.mint_coins()})
	notify(ToastStack.Category.HARVEST, "+%d pièces frappées" % Caravan.mint_coins(), market.position, ICON_COIN)
	narrate("frappe", {"pieces": Caravan.mint_coins(), "cout": Costs.text(cost)})
	play_sfx("piece", market.position)
	return true

## Une affaire avec le marchand : on lui achète (vente.…) ou on lui vend
## (achat.…). Chaque marchandise une seule fois par passage.
func deal(market: Market, id: String) -> bool:
	if not _can_deal(market) or not caravan.has_offer(id):
		return false
	var cost: Dictionary = Caravan.price(id)
	if not can_afford(cost):
		notify(ToastStack.Category.REFUSAL, _missing_text(cost), market.position)
		return false
	# le prix de l'affaire, avant qu'elle ne fasse bouger le cours
	var bargain: String = Caravan.text(id)
	var coins: int = int(cost["pieces"]) if Caravan.is_sale(id) else Caravan.payment(id)
	pay(cost)
	caravan.conclude(id)
	if Caravan.is_sale(id):
		var goods: Dictionary = Caravan.value(id, "stock", {})
		refund(goods)
		for res: String in goods:
			Trade.bought(res)
		_use_ware(id)
	else:
		refund({"pieces": coins})
		for res: String in cost:
			Trade.sold(res)
	notify(ToastStack.Category.HARVEST, "Affaire conclue : %s%s" % [bargain, _levy(float(coins))], market.position, ICON_COIN)
	narrate("affaire", {"affaire": bargain})
	play_sfx("piece", market.position)
	return true

## Une mauvaise nouvelle pour le marché (#87) : la peur monte (Trade.shock).
func market_shock(key: String, times: float = 1.0) -> void:
	if _loading:
		return
	var crashed: bool = Trade.crash
	Trade.shock(key, times)
	_tell_crash(crashed)

func market_relief() -> void:
	var crashed: bool = Trade.crash
	Trade.relief()
	_tell_crash(crashed)

## Des ennemis marchent-ils sur le village ?
func is_at_war() -> bool:
	return (raids != null and raids.foes_left() > 0) or (enemy_camp != null and enemy_camp.attackers_left() > 0)

## Le krach commence ou finit : on ne le dit qu'à un village qui a un marché.
func _tell_crash(before: bool) -> void:
	if Trade.crash == before or game_over or caravan == null:
		return
	var market: Market = caravan.open_market()
	if market == null:
		return
	if Trade.crash:
		notify(ToastStack.Category.ALERT, "Krach au marché : les prix du bois et de la pierre s'effondrent", market.position)
		narrate("krach", {"bois": Trade.percent("bois"), "or": Trade.percent("or")})
	else:
		notify(ToastStack.Category.PRODUCTION, "Le marché reprend confiance", market.position)
		narrate("krach_fin")

## Les impôts (#87) : levés une fois la monnaie connue, tant qu'un marché est
## ouvert.
func taxes_levied() -> bool:
	return Techniques.is_known(Caravan.TECHNIQUE) and caravan != null and caravan.open_market() != null

## La part du trésor sur un échange de cette valeur, en pièces ; rend la fin
## du toast (« · impôts : +1 pièce »), ou rien.
func _levy(value: float) -> String:
	if not Techniques.is_known(Caravan.TECHNIQUE):
		return ""
	var coins: int = Taxes.collect(value)
	if coins <= 0:
		return ""
	refund({"pieces": coins})
	return " · impôts : +%s" % Costs.text({"pieces": coins})

## Le joueur règle le taux, depuis la fiche du marché.
func set_tax(percent: int) -> void:
	var before: int = Taxes.rate
	Taxes.set_rate(percent)
	if Taxes.rate == before:
		return
	narrate("impots_montent" if Taxes.rate > before else "impots_baissent", {"taux": Taxes.rate, "normal": Taxes.normal()})

## Ce que change une marchandise rare.
func _use_ware(id: String) -> void:
	var force: float = float(Caravan.value(id, "force", 0.0))
	match str(Caravan.value(id, "effet", "")):
		"fete":
			for v: Human in _villagers:
				v.mood.feel("fete")
		"soin":
			for v: Human in _villagers:
				if is_instance_valid(v) and not v.is_dead():
					v.health.heal(v.health.max_hp * force / 100.0)
					v.life.fitness = minf(100.0, v.life.fitness + float(Caravan.value(id, "sante", 0.0)))
		"savoir":
			var found: String = Techniques.advance(force)
			if found != "":
				_on_discovery(found)
		"arme":
			var smithy: Forge = forges()[0]
			smithy.stock["arme"] = int(smithy.stock.get("arme", 0)) + 1

## Un soldat, un archer ou un chevalier s'est équipé : le narrateur et sa bulle.
func _on_equipped(h: Human, weapon: bool, armor: bool) -> void:
	if _loading:
		return
	var what: String = "une arme et une armure" if weapon and armor else ("une arme" if weapon else "une armure")
	narrate("equipe", {"piece": what}, h)
	speak(h, "equipe")
	_layout_left_panels()

## Remis sur pied (#119) : le narrateur et une bulle.
func _on_healed(u: Unit) -> void:
	var h := u as Human
	if h == null or h.is_dead() or h.faction != Unit.Faction.PLAYER:
		return
	var vars: Dictionary = {"pv": roundi(h.health.max_hp)}
	if h.is_in_hospital():
		narrate("gueri_hopital", vars, h)
	else:
		narrate("gueri", vars, h)
		speak(h, "gueri")

## Combien de villageois marchent déjà vers cette grotte.
func _walking_to(cave: Cave) -> int:
	var n: int = 0
	for v: Human in _villagers:
		if v.get_cave_target() == cave:
			n += 1
	return n

## « Faire sortir » : tout le monde ressort devant l'entrée.
func release_cave(cave: Cave) -> int:
	if cave == null or not is_instance_valid(cave):
		return 0
	var out: Array[Human] = cave.occupants.duplicate()
	var n: int = cave.release_all()
	if n > 0 and not out.is_empty():
		speak(out[0], "sortie_grotte")
	_layout_left_panels()
	return n

## Un humain se met à l'abri : dans la grotte, il quitte la sélection.
func _on_sheltered(u: Unit) -> void:
	var h := u as Human
	if h != null and h.is_in_hospital():
		_selected_units.erase(h)
		narrate("hopital_entree", {"places": h.get_hospital().capacity(),
			"soin": LifeRules.num("sante", "guerison_hopital", 5.0)}, h)
		_layout_left_panels()
	elif h != null and h.is_in_forge():
		_selected_units.erase(h)
		narrate("forge_entree", {"construction": roundi(h.stats.get_stat("construction"))}, h)
		_layout_left_panels()
	elif h != null and h.get_workshop() is Observatory:
		_selected_units.erase(h)
		narrate("observatoire_entree", {"avance": roundi(Observatory.num("avance", 1800.0) / 60.0)}, h)
		_layout_left_panels()
	elif h != null and h.is_in_library():
		_selected_units.erase(h)
		narrate("bibliotheque_entree", {"places": h.get_library().capacity(),
			"intelligence": roundi(h.stats.get_stat("intelligence"))}, h)
		_layout_left_panels()
	elif h != null and h.is_in_cave():
		_selected_units.erase(h)
		narrate("grotte_abri", {"places": Cave.CAPACITY}, h)
		_layout_left_panels()
	elif h != null and h.is_aboard():
		# à bord (#223) : Marine le raconte
		_selected_units.erase(h)
		_layout_left_panels()
	elif h != null and h.is_in_refuge():
		# l'alarme des apocalypses (#60) : ce n'est pas la peur qui l'y mène
		_selected_units.erase(h)
	else:
		narrate("abri", {}, u)

## Le narrateur présente une grotte la première fois qu'elle paraît à
## l'écran, et annonce celle qu'une meute a laissée libre.
var _cave_timer: float = 0.0

func _check_caves(delta: float) -> void:
	if _caves.is_empty():
		return
	_cave_timer -= delta
	if _cave_timer > 0.0:
		return
	_cave_timer = PACK_SIGHT_INTERVAL
	var view: Rect2 = view_rect(0.0)
	for cave: Cave in _caves:
		if not _caves_seen.has(cave) and view.has_point(cave.position):
			_caves_seen[cave] = true
			narrate("grotte_vue" if cave.is_den() else "grotte_vue_libre", {"places": Cave.CAPACITY})
		if cave.pack != null and not cave.is_den() and not _caves_freed.has(cave):
			_caves_freed[cave] = true
			narrate("grotte_libre", {"places": Cave.CAPACITY})
		if cave == _selected_cave:
			_layout_left_panels()

# -------------------------------------------------------------------------------
# La grande carte (#132)
# -------------------------------------------------------------------------------
# --- L'eau (#73, décision 90) ------------------------------------------------------------------
## Les tuiles d'eau du plan (la mer, les lacs) : personne n'y passe (cases
## bouchées), on n'y bâtit pas, rien n'y pousse (tuiles prises).
var _water_tiles: Dictionary = {}

## La marine (#223) : l'eau navigable, les ports, les bateaux.
var marine: Marine = null

func _build_marine() -> void:
	PathGrid.sea = null
	marine = Marine.new()
	marine.name = "Marine"
	marine.game = self
	add_child(marine)

func _register_water() -> void:
	if plan == null:
		return
	var tiles: Array[Vector2i] = plan.water_tiles()
	for t: Vector2i in tiles:
		_water_tiles[t] = true
		_occupied_tiles[t] = true
	if path_grid != null and not tiles.is_empty():
		path_grid.mark_water(tiles)
		if not plan.islands.is_empty():
			path_grid.find_lands()
		PathGrid.sea = path_grid.water_grid()
		marine.map_basins()

## Vrai si cette tuile est de l'eau.
func is_water_tile(t: Vector2i) -> bool:
	return _water_tiles.has(t)

## Vrai si ce point est dans l'eau.
func is_water_at(world_pos: Vector2) -> bool:
	return _water_tiles.has(IsoUtils.round_tile(IsoUtils.screen_to_tile(world_pos)))

## Le nombre de tuiles d'eau.
func water_count() -> int:
	return _water_tiles.size()

## Un point sur la terre ferme : celui-ci, ou, s'il est dans l'eau, le
## premier qui ne l'est pas en allant vers `toward` (le village, en général).
func land_point(pos: Vector2, toward: Vector2) -> Vector2:
	if not is_water_at(pos):
		return pos
	var a: Vector2 = IsoUtils.screen_to_tile(pos)
	var b: Vector2 = IsoUtils.screen_to_tile(toward)
	var steps: int = maxi(1, ceili(a.distance_to(b)) * 2)
	# depuis `toward`, la dernière eau rencontrée ; on s'arrête une tuile
	# avant (une langue de terre dans la mer ne compte pas)
	for k in range(steps, -1, -1):
		var t: Vector2 = a.lerp(b, float(k) / steps)
		if is_water_at(IsoUtils.tile_to_screen(t.x, t.y)):
			var t2: Vector2 = a.lerp(b, minf(1.0, float(k + 2) / steps))
			return IsoUtils.tile_to_screen(t2.x, t2.y)
	return toward

## Un paysage généré (forêts, collines, gisements, départ équitable) ; faux :
## les ressources semées au hasard d'avant (les tests, par défaut).
var landscape: bool = true
## La graine de la carte : la même graine donne la même carte. 0 au départ :
## celle des réglages (Settings.map_seed), ou une au hasard.
var map_seed: int = 0
## Combien d'îlots au large (#228) ; -1 : le réglage (carte.cfg).
var map_islands: int = -1
## Le plan de la carte générée (null sans paysage).
var plan: MapGen = null

## Une graine au hasard, de 6 chiffres au plus : facile à recopier.
static func random_seed() -> int:
	return randi_range(1, 999999)

func _choose_seed() -> void:
	if map_seed == 0 and mode == MODE_STORY:
		map_seed = StoryVillage.seed_value()
	if map_seed == 0:
		map_seed = Settings.map_seed if Settings.map_seed > 0 else random_seed()

## Un tirage au hasard propre à une étape de la génération, tiré de la graine
## de la carte : chaque étape garde ses tirages, quoi que fassent les autres.
func map_rng(step: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(map_seed) + ":" + step)
	return rng

func _plan_map() -> void:
	_choose_seed()
	if not landscape:
		return
	plan = MapGen.new()
	plan.islands_wanted = map_islands
	if mode == MODE_STORY:
		plan.sea_share = float(StoryWorld.map_value("mer", -1.0))
	plan.generate(MAP_W, MAP_H, map_seed, TownCenter.FOOTPRINT_TILES,
		EnemyCamp.SIZE if has_enemy_camp() else Vector2i.ZERO)
	if mode == MODE_STORY:
		StoryVillage.clear_plan(plan)
	TC_TILE = plan.tc_tile

## La première fois que la caméra s'éloigne de EXPLORE_TILES tuiles du Town
## Center, le narrateur présente la carte et sa graine.
const EXPLORE_TILES: float = 40.0
var _explored: bool = false

func _check_exploration() -> void:
	_check_water_seen()
	_check_island_seen()
	if _explored or plan == null or _town_center == null:
		return
	if Boar.tile_distance(_camera.position, _town_center.position) < EXPLORE_TILES:
		return
	_explored = true
	narrate("exploration", {"cote": roundi(Echelle.metres(MAP_W)), "graine": map_seed})

## La première fois que la caméra s'approche de l'eau (#73), le narrateur
## la présente (on regarde quelques tuiles autour du centre de l'écran,
## quatre fois par seconde).
var _water_seen: bool = false
var _water_look: float = 0.0
const WATER_LOOK_TILES: int = 8

func _check_water_seen() -> void:
	if _water_seen or _water_tiles.is_empty() or _camera == null:
		return
	_water_look -= get_process_delta_time()
	if _water_look > 0.0:
		return
	_water_look = 0.25
	var c: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(_camera.position))
	for dy in range(-WATER_LOOK_TILES, WATER_LOOK_TILES + 1, 2):
		for dx in range(-WATER_LOOK_TILES, WATER_LOOK_TILES + 1, 2):
			var t: Vector2i = c + Vector2i(dx, dy)
			if _water_tiles.has(t):
				_water_seen = true
				narrate("eau", {"eau": "la mer" if plan != null and plan.is_sea(t) else "un lac"})
				return

## La première fois que la caméra s'approche d'un îlot (#228), le narrateur
## les présente.
var _island_seen: bool = false

func _check_island_seen() -> void:
	if _island_seen or plan == null or plan.islands.is_empty() or _camera == null:
		return
	var at: Vector2 = IsoUtils.screen_to_tile(_camera.position)
	for i in plan.islands.size():
		if at.distance_to(Vector2(plan.islands[i])) < plan.island_radius[i] + WATER_LOOK_TILES:
			_island_seen = true
			narrate("ilots", {"nombre": plan.islands.size()})
			return

## Combien de meutes au départ.
func pack_count() -> int:
	return Carte.whole("faune", "meutes", PACK_COUNT) if landscape else PACK_COUNT

## Pose le paysage du plan : arbres, rochers d'or et de pierre. Près du Town
## Center, rien sous l'interface ni derrière le bâtiment.
func _spawn_landscape() -> void:
	var near_ui: float = 24.0  # tuiles : au-delà, l'interface du départ ne couvre rien
	for y in plan.height:
		for x in plan.width:
			var t := Vector2i(x, y)
			var kind: int = plan.things[y * plan.width + x]
			if kind == MapGen.Thing.NONE or kind == MapGen.Thing.RESERVED or kind == MapGen.Thing.CAVE \
					or _occupied_tiles.has(t):
				continue
			var type: ResourceNode.Type = ResourceNode.Type.WOOD
			if kind == MapGen.Thing.GOLD:
				type = ResourceNode.Type.GOLD
			elif kind == MapGen.Thing.STONE:
				type = ResourceNode.Type.STONE
			elif kind == MapGen.Thing.METAL:
				type = ResourceNode.Type.METAL
			var size: String = plan.tree_size.get(t, TreeSizes.DEFAULT)
			var species: String = plan.tree_species.get(t, TreeSizes.DEFAULT_SPECIES)
			if not tree_sizes:
				size = TreeSizes.DEFAULT
				species = TreeSizes.DEFAULT_SPECIES
			# les rares rochers du départ restent toujours : ils sont comptés (22/12)
			if plan.tc_distance(t) < near_ui and type == ResourceNode.Type.WOOD:
				var pos: Vector2 = _tile_to_screen(x, y)
				if _is_under_start_ui(type, pos, false, size, species) or is_behind_town_center(pos):
					continue
			_add_resource(type, t, false, size, species, 0,
				_island_amount(t, kind))

## Ce que tient un rocher d'or ou de métal d'un îlot (#228) ; 0 : la quantité
## habituelle.
func _island_amount(t: Vector2i, kind: int) -> int:
	if not on_island(t):
		return 0
	match kind:
		MapGen.Thing.GOLD: return Carte.whole("ilots", "or_quantite", 100)
		MapGen.Thing.METAL: return Carte.whole("ilots", "metal_quantite", 60)
	return 0

func _spawn_resource_batch(type: ResourceNode.Type, count: int) -> void:
	var rng: RandomNumberGenerator = map_rng("lot%d" % int(type))
	var spawned: int = 0
	var attempts: int = 0
	while spawned < count and attempts < 500:
		attempts += 1
		var tx: int = rng.randi_range(0, MAP_W - 1)
		var ty: int = rng.randi_range(0, MAP_H - 1)
		var tile := Vector2i(tx, ty)
		if _occupied_tiles.has(tile) or not _is_resource_tile_allowed(tile):
			continue
		# arbres de tailles et d'espèces variées (#126, #136) ; un seul arbre
		# (jeune chêne) dans les tests
		var size: String = TreeSizes.pick(rng) if tree_sizes else TreeSizes.DEFAULT
		var species: String = _pick_species(tile, rng) if tree_sizes else TreeSizes.DEFAULT_SPECIES
		var pos: Vector2 = _tile_to_screen(tx, ty)
		if _is_under_start_ui(type, pos, false, size, species) or is_behind_town_center(pos):
			continue
		_add_resource(type, tile, false, size, species)
		spawned += 1

## Les espèces se regroupent en bosquets (#136) : un arbre prend souvent
## l'espèce de son plus proche voisin, s'il en a un tout près.
func _pick_species(tile: Vector2i, rng: RandomNumberGenerator) -> String:
	var nearest: ResourceNode = null
	var best: float = GROVE_TILES
	for n: ResourceNode in _resource_nodes:
		if not n.is_tree():
			continue
		var d: float = (IsoUtils.screen_to_tile(n.position) - Vector2(tile)).length()
		if d <= best:
			best = d
			nearest = n
	if nearest != null and rng.randf() < GROVE_SAME_SPECIES:
		return nearest.tree_species
	return TreeSizes.pick_species(rng)

## Vrai si le dessin de la Maison commune cache ce point (#125) : une ressource
## posée là ne se verrait pas et ne se toucherait pas.
func is_behind_town_center(pos: Vector2) -> bool:
	return _town_center != null and (_town_center.contains_point(pos) \
		or _town_center.contains_point(pos + Vector2(0.0, -20.0)))

## debris : un tas de débris du séisme (#74) de cette quantité, s'il est
## plus grand que 0.
func _add_resource(type: ResourceNode.Type, tile: Vector2i, bush: bool = false,
		size: String = TreeSizes.DEFAULT, species: String = TreeSizes.DEFAULT_SPECIES, debris: int = 0,
		amount: int = 0, shells: bool = false) -> ResourceNode:
	_occupied_tiles[tile] = true
	var node := ResourceNode.new()
	node.resource_type = type
	if type == ResourceNode.Type.WOOD:
		node.tree_size = size
		node.tree_species = species
		node.quantity = TreeSizes.wood(size)
	elif type == ResourceNode.Type.GOLD or type == ResourceNode.Type.STONE:
		node.quantity = Carte.whole("gisements", "quantite", 100)
	if bush:
		node.berries = true
		node.quantity = ResourceNode.BERRY_FOOD
	if debris > 0:
		node.debris = true
		node.shells = shells
		node.quantity = debris
	# une quantité choisie : le métal céleste d'une météorite (#77)
	if amount > 0:
		node.quantity = amount
	node.position = _tile_to_screen(tile.x, tile.y)
	node.depleted.connect(_on_resource_depleted)
	_units_container.add_child(node)
	_resource_nodes.append(node)
	return node

## Le bosquet de baies (#103) : BERRY_COUNT buissons serrés, entre
## BERRY_MIN_TC_DISTANCE et BERRY_MAX_TC_DISTANCE tuiles de la Maison commune,
## jamais près d'une meute ni sous l'interface. Ils sont à l'écran dès le
## début : la première nourriture du village, sans danger.
func _spawn_berries(dens: Array[ResourceNode]) -> Array[ResourceNode]:
	var rng: RandomNumberGenerator = map_rng("baies")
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

## Au départ, les baies sont hors de l'écran (#172) : un toast dit dans quelle
## direction (le cliquer y mène), un signal clignote 5 s sur la mini-carte.
## Renvoie la phrase que le narrateur ajoute à son accueil, ou "".
const BERRY_PING_SECONDS: float = 5.0

func _announce_berries() -> String:
	var at: Vector2 = berries_center()
	if at == Vector2.INF:
		return ""
	var where: String = direction_text(at - _town_center.position)
	notify(ToastStack.Category.HARVEST, "Des baies %s" % where, at)
	if _mini_map != null:
		_mini_map.ping(at, BERRY_PING_SECONDS)
	return " Des baies poussent %s du village : suivez le signal sur la mini-carte." % where

## Le milieu du bosquet de baies le plus proche de la Maison commune, ou INF.
func berries_center() -> Vector2:
	var bushes: Array[ResourceNode] = []
	for n: ResourceNode in _resource_nodes:
		if is_instance_valid(n) and n.berries and n.farm == null and not n.is_depleted():
			bushes.append(n)
	if bushes.is_empty():
		return Vector2.INF
	bushes.sort_custom(func(a: ResourceNode, b: ResourceNode) -> bool:
		return a.position.distance_squared_to(_town_center.position) < b.position.distance_squared_to(_town_center.position))
	var sum: Vector2 = Vector2.ZERO
	var n: int = 0
	for b: ResourceNode in bushes:
		if b.position.distance_to(bushes[0].position) < 600.0:
			sum += b.position
			n += 1
	return sum / float(n)

## « au nord », « à l'est », « au sud-ouest »… : la direction à l'écran (le
## nord en haut).
static func direction_text(v: Vector2) -> String:
	const NAMES: Array[String] = ["à l'est", "au sud-est", "au sud", "au sud-ouest", "à l'ouest", "au nord-ouest", "au nord", "au nord-est"]
	var i: int = posmod(roundi(v.angle() / (PI / 4.0)), 8)
	return NAMES[i]

func _shuffled(tiles: Array[Vector2i], rng: RandomNumberGenerator) -> Array[Vector2i]:
	var out: Array[Vector2i] = tiles.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var t: Vector2i = out[i]
		out[i] = out[j]
		out[j] = t
	return out

## Un buisson peut-il pousser là ? Dans la carte, sur une tuile libre, hors
## de la zone libre de la Maison commune et de l'interface, loin des meutes.
func _is_berry_tile_allowed(tile: Vector2i, dens: Array[ResourceNode]) -> bool:
	if not IsoUtils.in_bounds(tile, Vector2i(MAP_W, MAP_H)) or _occupied_tiles.has(tile):
		return false
	var d: Vector2i = (tile - TC_TILE).abs()
	if maxi(d.x, d.y) < BERRY_MIN_TC_DISTANCE or maxi(d.x, d.y) > BERRY_MAX_TC_DISTANCE + 1:
		return false
	var pos: Vector2 = _tile_to_screen(tile.x, tile.y)
	if _is_under_start_ui(ResourceNode.Type.FOOD, pos, true):
		return false
	# pas derrière la Maison commune : son dessin le cacherait (#125)
	if is_behind_town_center(pos):
		return false
	# à l'écran dès le début : la caméra cadre la Maison commune à l'échelle 1
	var view: Vector2 = get_viewport().get_visible_rect().size
	if not Rect2(_town_center.position - view / 2.0, view).grow(-BERRY_VIEW_MARGIN).has_point(pos):
		return false
	for den: ResourceNode in dens:
		if Boar.tile_distance(pos, den.position) < BERRY_DEN_DISTANCE:
			return false
	return true

## Les arbres des meutes (#42) : loin de la Maison commune, éloignés les uns des
## autres, à une tuile au moins du bord (les sangliers tournent autour), et
## hors de l'écran au début : le joueur les découvre en explorant.
func _spawn_dens(wanted: int = -1) -> Array[ResourceNode]:
	if wanted < 0:
		wanted = pack_count()
	var rng: RandomNumberGenerator = map_rng("meutes")
	var dens: Array[ResourceNode] = []
	var tiles: Array[Vector2i] = []
	var attempts: int = 0
	while dens.size() < wanted and attempts < 1000:
		attempts += 1
		var tile := Vector2i(rng.randi_range(1, MAP_W - 2), rng.randi_range(1, MAP_H - 2))
		if not is_den_tile_allowed(tile, tiles) or _occupied_tiles.has(tile):
			continue
		if _is_in_start_view(_tile_to_screen(tile.x, tile.y)):
			continue
		tiles.append(tile)
		dens.append(_add_resource(ResourceNode.Type.WOOD, tile))
	return dens

## Au début, la caméra cadre la Maison commune à l'échelle 1. Un sanglier
## errant autour de pos serait-il à l'écran ?
func _is_in_start_view(pos: Vector2) -> bool:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var r: float = IsoUtils.TILE_WIDTH / 2.0 * Boar.WANDER_TILES * sqrt(2.0) + 32.0
	var area := Rect2(pos - Vector2(r, r / 2.0 + 32.0), Vector2(r, r / 2.0 + 32.0) * 2.0)
	return Rect2(_town_center.position - view / 2.0, view).intersects(area)

## Une meute peut-elle vivre là ? Loin de la Maison commune et des autres meutes.
func is_den_tile_allowed(tile: Vector2i, others: Array[Vector2i]) -> bool:
	var d: Vector2i = (tile - TC_TILE).abs()
	if maxi(d.x, d.y) < DEN_MIN_TC_DISTANCE or on_island(tile):
		return false
	for o: Vector2i in others:
		if Vector2(tile - o).length() < DEN_SPACING:
			return false
	return true

## De 2 à 4 sangliers autour de chaque arbre de meute.
func _spawn_packs(dens: Array[ResourceNode]) -> void:
	var rng: RandomNumberGenerator = map_rng("sangliers")
	for den: ResourceNode in dens:
		add_pack(den, rng.randi_range(BoarPack.MIN_SIZE, BoarPack.MAX_SIZE), rng)

## Une meute autour de cet arbre, avec count sangliers (0 : ils arriveront
## par le bord de la carte, #69).
func add_pack(den: ResourceNode, count: int, rng: RandomNumberGenerator = null) -> BoarPack:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var pack := BoarPack.new()
	pack.name = "Meute%d" % (_packs.size() + 1)
	_map_container.add_child(pack)
	pack.setup(den, count, _units_container, rng)
	for boar: Boar in pack.members:
		_watch_boar(boar)
	pack.charged.connect(_on_pack_charged)
	_packs.append(pack)
	return pack

## Les meutes de la carte (#42).
func get_packs() -> Array[BoarPack]:
	return _packs

## Une meute charge un humain (#43) : le narrateur l'explique.
func _on_pack_charged(_pack: BoarPack, target: Unit) -> void:
	narrate("meute_charge", {"alerte": roundi(Echelle.metres(BoarPack.ALERT_TILES)), "laisse": roundi(Echelle.metres(BoarPack.LEASH_TILES))}, target)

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
				# une meute de grotte (#133) : c'est la grotte que le narrateur présente
				if pack.cave == null:
					narrate("sangliers_vus", {"nombre": alive.size()})
				break

## Une ressource peut-elle apparaître sur cette tuile ? Pas dans la zone libre
## autour de la Maison commune : TC_FREE_RADIUS - 3 tuiles de chaque côté de son
## emprise de 6 × 6 (#125), pour qu'on en fasse le tour sans buter sur un arbre.
func _is_resource_tile_allowed(tile: Vector2i) -> bool:
	return tc_free_distance(tile) > TC_FREE_RADIUS

## Distance d'une tuile au centre de l'emprise de la Maison commune, en tuiles,
## arrondie vers le haut (la même de tous les côtés).
func tc_free_distance(tile: Vector2i) -> int:
	var d: Vector2i = (tile * 2 - TC_TILE * 2 - Vector2i.ONE).abs()
	return (maxi(d.x, d.y) + 1) / 2

## Au démarrage, la caméra cadre la Maison commune au zoom start_zoom : aucune
## ressource n'apparaît sous un élément d'interface, même caché (bouton de
## production), avec une petite marge.
func _is_under_start_ui(type: ResourceNode.Type, pos: Vector2, bush: bool = false,
		size: String = TreeSizes.DEFAULT, species: String = TreeSizes.DEFAULT_SPECIES) -> bool:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var rect: Rect2 = ResourceNode.sprite_rect(type, bush, size, species)
	rect = Rect2((rect.position + pos - _town_center.position) * start_zoom + view / 2.0, rect.size * start_zoom)
	for child: Node in $UILayer.get_children():
		if child.is_in_group(NarratorBox.TRANSIENT_GROUP):
			continue  # narrateur, chronique, bulles : passagers, ils se referment
		var ctrl := child as Control
		if ctrl != null and ctrl.get_global_rect().grow(START_UI_MARGIN).intersects(rect):
			return true
	# la mini-carte se pose après les ressources (elle les marque) : sa place
	# est réservée ici, comme _layout_mini_map la calculera
	var w: float = minf(MiniMap.WIDTH_TOUCH if _touch_mode else MiniMap.WIDTH_MOUSE, view.x * MiniMap.MAX_SCREEN_SHARE)
	var h: float = w / 2.0 + MiniMap.BUTTON_HEIGHT + 4.0
	var bottom: float = minf(view.y + _help.offset_top, _help.get_global_rect().position.y) - 6.0
	if Rect2(view.x - w - 10.0, bottom - h, w, h).grow(START_UI_MARGIN).intersects(rect):
		return true
	return false

func _on_resource_depleted(node: ResourceNode) -> void:
	# une souche ou une mine vide se traverse (#131), et l'on y bâtit
	# (session de test de la V1) ; un champ moissonné reste à sa ferme
	_unblock(node)
	if node.holds_tile():
		_occupied_tiles.erase(IsoUtils.round_tile(IsoUtils.screen_to_tile(node.position)))
	if _mini_map != null:
		_mini_map.clear(IsoUtils.round_tile(IsoUtils.screen_to_tile(node.position)))
	var idx: int = _resource_nodes.find(node)
	if idx >= 0:
		_resource_nodes.remove_at(idx)
	if _loading or node.debris or node.toppled:
		return  # une partie reprise (#152), un tas ramassé (#74) : rien à raconter
	var near: Dictionary = {"voisinage": SelectionPanel._decimal(Echelle.metres(Human.NEXT_RESOURCE_TILES), 1)}
	match node.resource_type:
		ResourceNode.Type.WOOD:
			narrate("arbre_abattu", near)
			# celui qui a donné le dernier coup de hache prévient (#44)
			var feller: Human = _feller(node)
			if feller != null:
				speak(feller, "arbre_tombe")
		ResourceNode.Type.GOLD:
			narrate("or_epuise", near)
		ResourceNode.Type.STONE:
			narrate("pierre_epuisee", near)
		ResourceNode.Type.METAL:
			narrate("metal_epuise", near)
		ResourceNode.Type.FOOD when node.farm != null:
			narrate("ferme_epuisee", {"cout": Costs.text(Farm.reseed_cost())})
			celebrate_village("la belle récolte")
		ResourceNode.Type.FOOD when node.berries:
			narrate("buisson_vide", near)
		ResourceNode.Type.FOOD:
			narrate("carcasse_vide", near)

## Le villageois qui récolte cet arbre, le plus proche, ou null.
func _feller(tree: ResourceNode) -> Human:
	var best: Human = null
	var best_d: float = INF
	for v: Human in _villagers:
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
func spawn_carcass(pos: Vector2, food: int, dir_index: int = 0, flip: bool = false,
		textures: Array[Texture2D] = [], offset: Vector2 = Boar.SPRITE_OFFSET, scale: float = Boar.SPRITE_SCALE) -> ResourceNode:
	var node := ResourceNode.new()
	node.resource_type = ResourceNode.Type.FOOD
	node.quantity = food
	if textures.is_empty():
		node.food_textures = [Boar.textures("carcass")[dir_index], Boar.textures("carcass_eaten")[dir_index]]
	else:
		node.food_textures = textures
	node.food_flip = flip
	node.food_offset = offset
	node.food_scale = scale
	node.position = pos
	node.depleted.connect(_on_resource_depleted)
	_units_container.add_child(node)
	_resource_nodes.append(node)
	return node

# -------------------------------------------------------------------------------
# Petit gibier (#51)
# -------------------------------------------------------------------------------
## Des lapins dans les prés, loin du village ; des cerfs à l'orée des arbres.
func _spawn_small_game() -> void:
	var rng: RandomNumberGenerator = map_rng("gibier")
	var trees: Array[Vector2i] = []
	for n: ResourceNode in _resource_nodes:
		if n.is_tree():
			trees.append(IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)))
	for i in (Carte.whole("faune", "lapins", RABBIT_COUNT) if landscape else RABBIT_COUNT):
		var tile: Vector2i = _free_game_tile(rng, [])
		if tile.x >= 0:
			spawn_small_game("lapin", _tile_to_screen(tile.x, tile.y))
	for i in (Carte.whole("faune", "cerfs", DEER_COUNT) if landscape else DEER_COUNT):
		var tile: Vector2i = _free_game_tile(rng, trees)
		if tile.x >= 0:
			spawn_small_game("cerf", _tile_to_screen(tile.x, tile.y))
	_spawn_island_game()

## Quelques lapins sur le premier îlot (#228).
func _spawn_island_game() -> void:
	if plan == null or plan.islands.is_empty():
		return
	var left: int = Carte.whole("ilots", "lapins", 2)
	for t: Vector2i in plan.island_tiles:
		if left > 0 and plan.island_tiles[t] == 0 and not _occupied_tiles.has(t) \
				and Vector2(t - plan.islands[0]).length() <= 1.5:
			spawn_small_game("lapin", _tile_to_screen(t.x, t.y))
			left -= 1

## Vrai si cette tuile est sur un îlot.
func on_island(t: Vector2i) -> bool:
	return plan != null and plan.on_island(t)

## Une tuile libre, loin de la Maison commune ; à côté d'un arbre si near n'est
## pas vide. (-1, -1) si aucune ne convient.
func _free_game_tile(rng: RandomNumberGenerator, near: Array[Vector2i]) -> Vector2i:
	for attempt in 80:
		var tile: Vector2i
		if not near.is_empty():
			tile = near[rng.randi() % near.size()] + Vector2i(rng.randi_range(-1, 1), rng.randi_range(-1, 1))
		else:
			tile = Vector2i(rng.randi_range(0, MAP_W - 1), rng.randi_range(0, MAP_H - 1))
		var d: Vector2i = (tile - TC_TILE).abs()
		if IsoUtils.in_bounds(tile, Vector2i(MAP_W, MAP_H)) and not _occupied_tiles.has(tile) \
				and maxi(d.x, d.y) >= GAME_MIN_TC_DISTANCE and not on_island(tile):
			return tile
	return Vector2i(-1, -1)

## Pose un lapin (« lapin ») ou un cerf (« cerf ») à cet endroit ; young :
## un lapereau ou un faon (#69).
func spawn_small_game(kind: String, pos: Vector2, young: bool = false) -> SmallGame:
	var a: SmallGame = Rabbit.new() if kind == "lapin" else Deer.new()
	if young:
		a.growth = 0.0
	a.position = pos
	_units_container.add_child(a)
	_small_game.append(a)
	watch_animal(a)
	a.fallen.connect(_on_small_game_fallen)
	a.died.connect(func(_u: Unit) -> void:
		narrate("gibier_abattu", {"animal": a.get_class_label().to_lower(), "nourriture": a.carcass_food()}))
	return a

func get_small_game() -> Array[SmallGame]:
	var out: Array[SmallGame] = []
	for a: SmallGame in _small_game:
		if is_instance_valid(a):
			out.append(a)
	return out

## Sa chute finie, le gibier laisse sa carcasse, tournée comme lui.
func _on_small_game_fallen(a: SmallGame) -> void:
	spawn_carcass(a.position, a.carcass_food(), 0, a._facing_left, a.carcass_textures(), a.sprite_offset, a.sprite_scale)
	_small_game.erase(a)
	a.queue_free()

## Sa chute finie, le sanglier laisse place à sa carcasse, couchée comme lui.
func _on_boar_fallen(boar: Boar) -> void:
	var look: Array = boar.carcass_look()
	spawn_carcass(boar.position, boar.carcass_food(), look[0], look[1], [], Boar.SPRITE_OFFSET, boar.sprite_scale)
	boar.queue_free()

# -------------------------------------------------------------------------------
# Villageois
# -------------------------------------------------------------------------------
func _spawn_starting_villagers() -> void:
	for i in range(mini(STARTING_VILLAGERS, START_OFFSETS.size())):
		var tile: Vector2i = TC_TILE + START_OFFSETS[i]
		_spawn_villager_at(tile.x, tile.y)

func _spawn_villager_at(tx: int, ty: int, class_id: String = "villageois") -> Human:
	return _adopt_human(_make_human(class_id), _tile_to_screen(tx, ty))

## Un humain entre au village, ici : le jeu suit ses récoltes, ses
## chantiers, ses blessures, sa vie.
func _adopt_human(v: Human, pos: Vector2) -> Human:
	v.struck.connect(_on_struck)
	v.position = pos
	_units_container.add_child(v)
	v.selected.connect(_on_villager_selected)
	v.collected.connect(_on_villager_collected)
	v.collected.connect(func(type: int, _amount: int) -> void: _check_long_haul(v, type))
	v.repair_tick.connect(_on_repair_tick)
	v.build_tick.connect(_on_build_tick)
	v.died.connect(_on_villager_died)
	v.attacked.connect(_on_villager_attacked)
	v.sheltered.connect(_on_sheltered)
	# l'âge et l'expérience (#64)
	v.life.became_old.connect(_on_became_old.bind(v))
	v.life.month_passed.connect(_on_month_passed.bind(v))
	# la fatigue (#65) : épuisé, il s'arrête et le dit
	v.suffering_started.connect(_on_suffering)
	v.healed.connect(_on_healed)
	v.trained.connect(_on_trained)
	if v is Scholar:
		(v as Scholar).withdrawing.connect(_on_scholar_withdrawing)
	v.workshop_full.connect(func(u: Human, w: Workshop) -> void:
		var msg: String = MSG_LIBRARY_FULL if w is Library else (MSG_OBSERVATORY_FULL if w is Observatory else MSG_FORGE_FULL)
		notify(ToastStack.Category.REFUSAL, msg % w.capacity(), w.position)
		speak(u, "refus_bibliotheque" if w is Library else ("refus_observatoire" if w is Observatory else "refus_forge")))
	# la forge (#86) : il a pris une arme ou une armure en métal céleste
	v.equipped.connect(_on_equipped)
	v.boat_full.connect(func(_u: Human, b: Boat) -> void:
		notify(ToastStack.Category.REFUSAL, Marine.MSG_BOAT_FULL % b.capacity(), b.position))
	v.no_depot.connect(func(u: Human) -> void:
		notify(ToastStack.Category.REFUSAL, MSG_NO_DEPOT, u.position)
		narrate("ilot_depot", {}, u))
	v.exhausted.connect(func(u: Unit) -> void:
		narrate("epuise", {}, u)
		speak(u, "epuise"))
	# douleur (#83) : un coup qui ne le tue pas
	v.health.hurt.connect(func(_amount: float, source: Node) -> void:
		if v.health.hp > 0.0:
			speak(v, "bao" if source is Puppy else "douleur"))
	_villagers.append(v)
	return v

# -------------------------------------------------------------------------------
# Les autres camps (#56)
# -------------------------------------------------------------------------------
## Les personnages vivants des autres camps (les pillards d'une vague, #79) :
## ils ne comptent pas dans la population et ne se sélectionnent pas.
var _foes: Array[Human] = []
## Alerte « attaqué » d'un bâtiment : une fois par bâtiment toutes les
## BUILDING_ALERT_COOLDOWN secondes, pour ne pas noyer le joueur.
const BUILDING_ALERT_COOLDOWN: float = 20.0
var _building_alerts: Dictionary = {}

## Un humain d'un autre camp, à cette position : pillard, archer ou chevalier aux
## couleurs de son camp, sans vie au village (ni âge, ni faim, ni fatigue).
func spawn_foe(class_id: String, pos: Vector2, camp: int = Unit.Faction.ENEMY) -> Human:
	var u: Human = _make_human(class_id)
	u.faction = camp as Unit.Faction
	u.has_life = false
	u.position = pos
	_units_container.add_child(u)
	u.died.connect(_on_foe_died)
	# un des vôtres le frappe : l'acier, et la musique du combat
	u.attacked.connect(func(foe: Unit, by: Unit) -> void:
		_music_fight()
		if not _shot_by_archer(foe, by):
			play_sfx("epee", foe.global_position))
	_foes.append(u)
	return u

## Une flèche a son propre bruit, à l'arrivée (#248) : pas d'acier.
func _shot_by_archer(u: Unit, by: Unit) -> bool:
	return by is Archer and not (by as Archer).is_close_to(u)

## Les personnages vivants des autres camps.
func foes() -> Array[Human]:
	var out: Array[Human] = []
	for u: Human in _foes:
		if is_instance_valid(u) and not u.is_dead():
			out.append(u)
	return out

func _on_foe_died(u: Unit) -> void:
	_foes.erase(u)
	tally["ennemis"] += 1

## Un bâtiment frappé par un autre camp : alerte et récit, avec le moyen
## de le défendre.
func _on_building_attacked(b: Building, attacker: Node) -> void:
	if not b.is_own():
		return
	_music_fight()
	play_sfx("coup", b.global_position)
	call_defenders(b, attacker as Unit)
	# un mur (#193) : une seule alerte pour toute la ligne
	var key: Variant = "mur" if b is Wall else b
	if _clock - float(_building_alerts.get(key, -INF)) < BUILDING_ALERT_COOLDOWN:
		return
	_building_alerts[key] = _clock
	notify(ToastStack.Category.ALERT, "%s est attaqué%s" % [b.the_name(true), b.e()], b.position)
	narrate("batiment_attaque", {"batiment": b.the_name(), "Batiment": b.the_name(true), "be": b.e()})

## Un humain de cette classe (#54, #46, #47, #248) : villageois, artisan,
## soldat, archer ou chevalier.
func _make_human(class_id: String) -> Human:
	match class_id:
		"artisan":
			return Artisan.new()
		"intellectuel":
			return Scholar.new()
		"heros":
			return Hero.new()
		"soldat":
			return Soldier.new()
		"archer":
			var bow := Archer.new()
			bow.loosed.connect(func(a: Archer) -> void: play_sfx("arc", a.global_position, -4.0))
			bow.arrow_landed.connect(func(at: Vector2, hit: bool) -> void:
				play_sfx("fleche", _units_container.to_global(at), 0.0 if hit else -8.0))
			return bow
		"pillard":
			return Raider.new()
		"chevalier":
			return Knight.new()
		"sorciere":
			return Witch.new()
	return VILLAGER_SCENE.instantiate() as Human

## Un coup de hache ou de pioche : copeaux, éclats (#51).
func _on_struck(h: Human, resource: ResourceNode) -> void:
	if resource.fish:
		speak(h, "ca_mord")
	match resource.resource_type:
		ResourceNode.Type.WOOD:
			play_sfx("hache", resource.global_position)
		ResourceNode.Type.STONE, ResourceNode.Type.GOLD, ResourceNode.Type.METAL:
			play_sfx("pioche", resource.global_position)
	if _ambience != null:
		_ambience.on_strike(resource)

## Attaqué (#39) : un toast d'alerte, qui mène à lui ; pas plus d'un toutes
## les 10 secondes, pour ne pas noyer le joueur pendant un combat.
func _on_villager_attacked(unit: Unit, attacker: Unit) -> void:
	# contre un humain d'un autre camp, l'acier et la musique du combat ;
	# contre une bête, un coup sourd
	if attacker is Human:
		_music_fight()
		if not _shot_by_archer(unit, attacker):
			play_sfx("epee", unit.global_position)
	else:
		play_sfx("coup", unit.global_position)
	narrate("attaque", {}, unit)
	call_for_help(unit, attacker)
	# peur (#83) : un courageux a moins peur
	(unit as Human).mood.feel("peur", 0.5 if unit.is_brave() else 1.0)
	speak(unit, "attaque")
	if _clock - _last_attack_alert < ATTACK_ALERT_COOLDOWN:
		return
	_last_attack_alert = _clock
	market_shock("coup")
	notify(ToastStack.Category.ALERT, attacked_text(unit as Human), unit.position)

## Entraide (décision du PO du 17/12) : un pillard frappe un des vôtres ;
## les courageux à HELP_DISTANCE mètres ou moins lâchent leur travail pour
## l'attaquer, puis le reprennent. Ni les peureux (ils s'abritent), ni ceux
## qui se battent déjà, ni ceux que vous envoyez ailleurs (l'ordre de
## déplacement passe avant, décision 20), ni ceux qui sont à l'abri. Contre
## la faune, chacun se défend seul, comme avant. Renvoie ceux qui viennent.
var HELP_DISTANCE: float = Distances.metres("village", "entraide", 10.0)

## Les soldats, les archers et les chevaliers (les vigilants, classes.cfg) viennent de
## plus loin : DEFENSE_DISTANCE (demande du PO du 19/12, voir call_defenders).
func call_for_help(victim: Unit, attacker: Unit) -> Array[Human]:
	var helpers: Array[Human] = []
	if victim == null or not _is_raider(attacker) or victim.faction != Unit.Faction.PLAYER:
		return helpers
	var helped_by_villager: bool = false
	for h: Human in _villagers:
		if h == victim or not _can_answer(h):
			continue
		var reach: float = DEFENSE_DISTANCE if h.vigilant else HELP_DISTANCE
		if Echelle.ground_distance(h.position, victim.position) > reach:
			continue
		if h.attack(attacker, false):
			helpers.append(h)
			helped_by_villager = helped_by_villager or not h.vigilant
	if helped_by_villager:
		var first: Human = helpers.filter(func(h: Human) -> bool: return not h.vigilant)[0]
		speak(first, "entraide")
		narrate("entraide", {"victime": (victim as Human).first_name if victim is Human else "",
			"distance": roundi(HELP_DISTANCE)}, first)
	elif not helpers.is_empty():
		_tell_defense(helpers)
	return helpers

## Défense des bâtiments (demande du PO du 19/12) : un ennemi frappe un de
## vos bâtiments ; les soldats, les archers et les chevaliers (les vigilants) à
## DEFENSE_DISTANCE mètres ou moins de lui lâchent ce qu'ils font et
## viennent le frapper, puis reprennent leur tâche. Un ennemi tout proche
## passe avant : celui qui se bat déjà continue. L'ordre de déplacement passe
## avant aussi (décision 20), comme un ordre d'attaque d'un bâtiment ennemi.
## Renvoie ceux qui viennent.
var DEFENSE_DISTANCE: float = Distances.metres("village", "defense", 100.0)

func call_defenders(b: Building, attacker: Unit) -> Array[Human]:
	var defenders: Array[Human] = []
	if b == null or not b.is_own() or not _is_raider(attacker):
		return defenders
	for h: Human in _villagers:
		if not h.vigilant or not _can_answer(h):
			continue
		if Echelle.ground_distance(h.position, attacker.position) > DEFENSE_DISTANCE:
			continue
		if h.attack(attacker, false):
			defenders.append(h)
	if not defenders.is_empty():
		_tell_defense(defenders, b)
	return defenders

## Un ennemi venu d'un autre camp que la faune, encore debout.
func _is_raider(attacker: Unit) -> bool:
	return attacker != null and is_instance_valid(attacker) and not attacker.is_dead() \
		and attacker.faction == Unit.Faction.ENEMY

## Libre de venir en aide : vivant, courageux, au village, pas à l'abri, ni
## déjà au combat, ni en fuite, ni envoyé ailleurs par le joueur (marche ou
## assaut d'un bâtiment ennemi).
func _can_answer(h: Human) -> bool:
	if not is_instance_valid(h) or h.is_dead() or h.retired or not h.is_brave() or not h.can_attack() \
			or not h.can_be_picked() or h.is_move_ordered():
		return false
	if h._state == Unit.State.ATTACKING or h._state == Unit.State.FLEEING:
		return false
	return not (h._state == Unit.State.SIEGING and h._attack_ordered)

## La bulle du premier qui accourt, et le récit, la première fois.
func _tell_defense(defenders: Array[Human], b: Building = null) -> void:
	speak(defenders[0], "defense")
	var what: String = b.the_name() if b != null else "le village"
	narrate("defense", {"distance": roundi(DEFENSE_DISTANCE), "batiment": what}, defenders[0])

## « Un villageois est attaqué », « Une soldate est attaquée » : la classe de
## l'humain attaqué, accordée (recette du sprint 11).
func attacked_text(v: Human) -> String:
	if v is Hero:
		return "%s est attaqué%s" % [v.first_name, "e" if v.is_female() else ""]
	if v == null or (v.class_id == "villageois" and not v.is_female()):
		return MSG_ATTACKED
	var who: String = a_class(v)
	return "%s est attaqué%s" % [who.left(1).to_upper() + who.substr(1), "e" if v.is_female() else ""]

## Mort (#38) : il quitte la sélection et la population ; son corps reste
## quelques secondes au sol.
func _on_villager_died(unit: Unit) -> void:
	var v := unit as Human
	if _villagers.has(v) and not v.died_of_age:
		tally["morts"] += 1
	_villagers.erase(v)
	_selected_units.erase(v)
	_update_resource_label()
	_check_village_gone.call_deferred()
	# le prénom du mort (#117) ; de vieillesse (#64) : un toast plus doux
	if v.died_of_age:
		notify(ToastStack.Category.PRODUCTION, death_text(v), v.position)
		narrate("mort_vieillesse", {}, v)
	else:
		notify(ToastStack.Category.ALERT, death_text(v), v.position)
		narrate("villageois_mort", {}, v)
		market_shock("mort", 1.0 / maxf(1.0, _villagers.size() + 1.0))
	_mourn(v)

## Un personnage entre dans ses derniers mois (#64) : le panneau dit
## « âgé », un toast prévient, le narrateur explique, il le dit lui-même.
func _on_became_old(v: Human) -> void:
	if v.is_dead():
		return
	var who: String = a_class(v).left(1).to_upper() + a_class(v).substr(1)
	var e: String = "e" if v.is_female() else ""
	if auto_renew:
		retire(v)
		return
	notify(ToastStack.Category.PRODUCTION, "%s est trop %s : pensez à %s remplacer" % [who, "vieille" if e != "" else "vieux",
		"la" if e != "" else "le"], v.position)
	narrate("age_avance", {"rendement": roundi(LifeRules.num("age", "rendement_vieux", 0.25) * 100.0)}, v)
	speak(v, "vieux")

# -------------------------------------------------------------------------------
# Retraite et renouvellement (#89)
# -------------------------------------------------------------------------------
## Le renouvellement automatique : chaque trop vieux part à la retraite et
## se fait remplacer, au fil de l'eau.
var auto_renew: bool = false

## Les personnages trop vieux du village.
func elders() -> Array[Human]:
	var out: Array[Human] = []
	for v: Human in _villagers:
		if is_instance_valid(v) and not v.is_dead() and v.is_too_old():
			out.append(v)
	return out

## Le point du bord de la carte le plus proche de lui.
func nearest_exit(pos: Vector2) -> Vector2:
	var t: Vector2 = IsoUtils.screen_to_tile(pos)
	var w: float = float(MAP_W - 1)
	var h: float = float(MAP_H - 1)
	var options: Array[Vector2] = [Vector2(0.0, t.y), Vector2(w, t.y), Vector2(t.x, 0.0), Vector2(t.x, h)]
	var best: Vector2 = Vector2.INF
	for o: Vector2 in options:
		# pas par la mer (#73)
		if is_water_tile(IsoUtils.round_tile(o)):
			continue
		if best == Vector2.INF or o.distance_to(t) < best.distance_to(t):
			best = o
	if best == Vector2.INF:
		best = options[0]
	return IsoUtils.tile_to_screen(clampf(best.x, 0.0, w), clampf(best.y, 0.0, h))

## Mise à la retraite : il quitte la carte par le bord le plus proche, sa
## place de population se libère, et (replace) une jeune recrue de sa classe
## entre en production, au prix normal. Faux s'il ne peut pas partir.
func retire(v: Human, replace: bool = true, unhappy: bool = false) -> bool:
	if v == null or not is_instance_valid(v) or v.is_dead() or v.retired or v is Hero:
		return false
	var e: String = "e" if v.is_female() else ""
	var cause: String = v.mood.main_grievance()
	v.retire(nearest_exit(v.position))
	_villagers.erase(v)
	_selected_units.erase(v)
	_strikers.erase(v)
	v.left_map.connect(func(u: Human) -> void: u.queue_free())
	if unhappy:
		# le départ d'un mécontent (#88) : son expérience est perdue
		notify(ToastStack.Category.ALERT, "%s quitte le village, mécontent%s" % [v.get_display_name(), e], v.position)
		narrate("depart", {"cause": GRIEVANCE_TEXT.get(cause, "le découragement")}, v)
		speak(v, "depart")
	else:
		notify(ToastStack.Category.PRODUCTION, "%s prend sa retraite" % v.get_display_name(), v.position)
		narrate("retraite", {"age": SelectionPanel.age_text(v.life, v.is_female()).split(" · ")[0] if v.life != null else "0 mois"}, v)
		speak(v, "retraite")
		# pas de deuil : un petit moment de joie pour ceux qui sont là (#89)
		for w: Human in _villagers:
			if Echelle.ground_distance(w.position, v.position) <= JOY_DISTANCE:
				w.mood.feel("joie", 0.5)
	_update_resource_label()
	if replace:
		replace_retiree(v.class_id)
	return true

## Le remplaçant : la classe produite par son bâtiment (Maison commune,
## caserne, écurie…), s'il en reste un debout et que le village peut payer.
func replace_retiree(class_id: String) -> bool:
	var type: String = BuildingCatalog.producer_of(class_id)
	for b: Building in _buildings:
		if is_instance_valid(b) and b.is_own() and b.can_produce() and (b.type_id == type or (type == "" and b == _town_center)) \
				and b.get_products().has(class_id):
			return produce(class_id, b)
	notify(ToastStack.Category.REFUSAL, "Pas de bâtiment pour remplacer ce personnage")
	return false

## « Mettre à la retraite », sur la sélection.
func retire_selection() -> void:
	for v: Human in _selected_units.duplicate():
		retire(v)

## « Renouveler les anciens » : tous les trop vieux partent, leurs
## remplaçants entrent en production dans la limite des ressources.
## Renvoie [partis, remplaçants en production].
func renew_elders() -> Array[int]:
	var gone: int = 0
	var replaced: int = 0
	for v: Human in elders():
		var queued: int = _queued_total()
		if retire(v):
			gone += 1
			if _queued_total() > queued:
				replaced += 1
	if gone > 0:
		notify(ToastStack.Category.PRODUCTION, "Renouvellement : %d retraite%s, %d remplaçant%s en production"
			% [gone, "s" if gone > 1 else "", replaced, "s" if replaced > 1 else ""])
		narrate("renouvellement", {"partis": gone, "remplacants": replaced})
	return [gone, replaced]

func _queued_total() -> int:
	var n: int = 0
	for b: Building in _buildings:
		if is_instance_valid(b):
			n += b.get_queue_size()
	return n

## Fin d'un mois de sa vie (#64) : la première fois que quelqu'un progresse,
## le narrateur explique l'expérience.
func _on_month_passed(gains: Dictionary, v: Human) -> void:
	if not gains.is_empty() and not v.is_dead():
		narrate("progres", {}, v)

## F8 (débogage) : un mois plus tard, pour l'horloge et pour la vie de
## chaque personnage (#57, #64).
func skip_month() -> void:
	clock.advance(GameClock.LIFE_PERIOD_SECONDS)
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		var u := node as Unit
		if u != null and u.life != null and not u.is_dead():
			u.life.advance(GameClock.LIFE_PERIOD_SECONDS)

## Deuil (#83) : tout le village est triste ; le plus proche, s'il est assez
## près, pleure son camarade (s'il ne peut pas parler, le suivant).
func _mourn(dead: Human) -> void:
	var near: Array[Human] = []
	for w: Human in _villagers:
		w.mood.feel("deuil", 1.0, dead.first_name)
		if Echelle.ground_distance(w.position, dead.position) <= MOURN_DISTANCE:
			near.append(w)
	near.sort_custom(func(a: Human, b: Human) -> bool:
		return a.position.distance_squared_to(dead.position) < b.position.distance_squared_to(dead.position))
	for w: Human in near:
		if speak(w, "deuil", {"camarade": dead.first_name}) != null:
			return

## Victoire sur un animal (#83) : ceux qui sont près se réjouissent ; celui
## qui a porté le coup (ou le plus proche) le dit.
func _celebrate(animal: Unit, source: Node) -> void:
	var voice: Human = source as Human
	for w: Human in _villagers:
		if Echelle.ground_distance(w.position, animal.position) <= JOY_DISTANCE:
			w.mood.feel("joie")
			if voice == null or voice.is_dead():
				voice = w
	if voice != null and not voice.is_dead():
		speak(voice, "victoire")

func _on_villager_selected(v: Human) -> void:
	if not _selected_units.has(v):
		_selected_units.append(v)
	_select_building(null)

## Camps (#135) : un récolteur qui vient de porter sa charge sur plus de
## Camp.HINT_METRES, sans camp pour cette ressource : le narrateur conseille
## d'en bâtir un près de la ressource.
func _check_long_haul(v: Human, type: int) -> void:
	# déposé dans un camp : il s'en félicite (de temps en temps)
	for b: Building in _buildings:
		if b is Camp and b.position == v.get_depot_position():
			speak(v, "depot_camp")
			return
	if type == ResourceNode.Type.FOOD or v.last_haul_metres() < Camp.HINT_METRES:
		return
	var camp: String = "camp_bucheron" if type == ResourceNode.Type.WOOD else "camp_mineur"
	for b: Building in _buildings:
		if b.type_id == camp and not b.is_ruined():
			return
	narrate("depot_loin", {"distance": roundi(v.last_haul_metres()), "camp": BuildingCatalog.display_name(camp).to_lower()}, v)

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
		ResourceNode.Type.METAL:
			_metal += amount
			notify(ToastStack.Category.HARVEST, "+%d métal céleste déposé" % amount, Vector2.INF, ICON_METAL)
	_update_resource_label()

func _deselect_all() -> void:
	_unselect_cave()
	marine.deselect()
	for v: Human in _selected_units:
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
	# les quêtes d'Ewen : toute une ville récolte, un toast à chaque dépôt cacherait la vue
	if category == ToastStack.Category.HARVEST and tutorial is StoryGuide and tutorial.active:
		return
	_toasts.notify(category, text, world_pos, icon)

## Le narrateur raconte un événement (#82), avec les valeurs du moment.
## unit : le personnage dont il parle ({nom}, {e}, {il}, {Il}, #83).
func narrate(event: String, vars: Dictionary = {}, unit: Unit = null) -> Narrator.Entry:
	var all_vars: Dictionary = {
		"population": _population_total(), "max": pop_capacity(), "cout": Costs.text(villager_cost()),
	}
	if unit != null:
		all_vars.merge(unit.name_vars(), true)
	all_vars.merge(vars, true)
	# pendant le tutoriel (#149), le narrateur ne parle que de l'étape en cours
	if tutorial != null and tutorial.active and not tutorial.lets_tell(event):
		return null
	# l'Histoire : rien avant la première mission (la ville se pose)
	if mode == MODE_STORY and tutorial == null:
		return null
	return _narrator.tell(event, all_vars)

## Un personnage dit une réplique (#83). Renvoie la bulle, ou null s'il se tait.
func speak(unit: Unit, kind: String, vars: Dictionary = {}, text: String = "") -> SpeechBubble:
	return _bubbles.say(unit, kind, vars, text)

## Réponse à un ordre de groupe : un seul répond, le premier qui peut parler.
func _order_reply(kind: String, units: Array[Human]) -> void:
	for v: Human in units:
		if speak(v, kind) != null:
			return

## L'encadré du narrateur ne couvre jamais une fiche, un menu ou la
## mini-carte (#150) : il se pose entre eux, ou attend.
func _set_narrator_blockers() -> void:
	for c: Control in [_selection_panel, _build_menu, _building_panel, _cave_panel, marine.panel, _multi_bar, _mini_map,
			_produce_button, _artisan_button, cataclysm_panel, _place_confirm, _place_cancel]:
		if c != null:
			_narrator_box.blockers.append(c)
	# en haut, sous l'objectif de la partie
	if _goal_label != null and _goal_label.visible:
		_narrator_box.top_margin = _goal_label.offset_top + 34.0

## Récits (#82) : l'encadré du narrateur en bas au centre, au-dessus des
## instructions ; le bouton « Chronique » en haut à droite.
func _build_narration() -> void:
	_narrator = Narrator.new()
	_narrator.date_source = chronicle_date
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
	# le panneau des recherches (#85), au milieu de l'écran
	research_panel = ResearchPanel.new()
	$UILayer.add_child(research_panel)
	research_panel.affordable = can_afford
	research_panel.start_requested.connect(start_research)
	research_panel.abandon_requested.connect(abandon_research)
	# bulles des personnages (#83) : tout au fond de l'interface
	_bubbles = Bubbles.new()
	$UILayer.add_child(_bubbles)
	$UILayer.move_child(_bubbles, 0)

func _build_help_and_toasts() -> void:
	# le bouton de la pause (#146), à droite du bouton Menu : à la souris
	# comme au doigt
	_pause_button = Button.new()
	_pause_button.name = "BoutonPause"
	_pause_button.text = PAUSE_TEXT
	_pause_button.tooltip_text = "Mettre le jeu en pause (P ou Échap)"
	_pause_button.focus_mode = Control.FOCUS_NONE
	_pause_button.anchor_top = 1.0
	_pause_button.anchor_bottom = 1.0
	_pause_button.offset_left = _back_button.offset_right + 8.0
	_pause_button.offset_right = _pause_button.offset_left + 120.0
	_pause_button.offset_top = _back_button.offset_top
	_pause_button.offset_bottom = _back_button.offset_bottom
	_pause_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_pause_button.pressed.connect(toggle_pause)
	$UILayer.add_child(_pause_button)
	_help = HelpBar.new()
	# toute la bande du bas, à droite des boutons Menu et Pause (la ligne s'y étend)
	_help.anchor_top = 1.0
	_help.anchor_bottom = 1.0
	_help.anchor_right = 1.0
	_help.offset_left = _pause_button.offset_right + 8.0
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
	_toasts.offset_top = _fullscreen_button.offset_bottom + 4.0 + CLOCK_HEIGHT + 4.0
	_toasts.offset_bottom = _toasts.offset_top
	$UILayer.add_child(_toasts)
	_toasts.focus_requested.connect(glide_camera)
	_touch_mode = DisplayServer.is_touchscreen_available()
	# fiche du personnage sélectionné : à la place du bouton de production
	_selection_panel = SelectionPanel.new()
	_selection_panel.position = Vector2(_produce_button.offset_left, _produce_button.offset_top)
	$UILayer.add_child(_selection_panel)
	_selection_panel.reset_size()
	_selection_panel.deselect_requested.connect(func() -> void: end_multi_select(false))
	_selection_panel.train_requested.connect(train_selection)
	_selection_panel.retire_requested.connect(retire_selection)
	_selection_panel.others_toggled.connect(func() -> void: set_others_open(not others_open))
	_build_multi_bar()
	_build_construction_ui()

## Qui est sélectionné (#54) : « Artisane », « 3 villageois », « 2 artisans »,
## « 4 personnages » quand les classes se mêlent.
func _selection_name() -> String:
	var n: int = _selected_units.size()
	if n == 1:
		return _selected_units[0].get_class_label()
	var ids: Dictionary = {}
	for u: Human in _selected_units:
		ids[u.class_id] = true
	if ids.size() > 1:
		return "%d personnages" % n
	var label: String = _selected_units[0].stats.display_name if _selected_units[0].stats != null \
		else _selected_units[0].get_class_label()
	return "%d %s" % [n, plural(label.to_lower())]

## « villageois », « artisans », « soldats », « chevaliers ».
static func plural(word: String) -> String:
	return word if word.ends_with("s") or word.ends_with("x") else word + "s"

## Instructions selon la sélection (rien, des villageois, la Maison commune) et
## selon la souris ou le doigt. Rien d'autre n'écrit dans cette zone.
func _update_help() -> void:
	_help.set_text(help_text())

func help_text() -> String:
	var tap: String = "Tap" if _touch_mode else "Clic"
	if _placing != "":
		var what: String = "%s (%s)" % [BuildingCatalog.display_name_with(_placing, _placing_material),
			Costs.text(BuildingCatalog.cost(_placing, _placing_material))]
		if _ghost.line_count() > 0:
			var n_line: int = _ghost.line_count()
			var total: Dictionary = Costs.times(BuildingCatalog.cost(_placing, _placing_material), n_line)
			var line_text: String = "%s : %d tronçon%s, %s%s" % [BuildingCatalog.display_name(_placing), n_line,
				"s" if n_line > 1 else "", Costs.text(total), "" if can_afford(total) else " (réserves insuffisantes : la ligne s'arrêtera avant)"]
			return line_text + (" · ✓ Poser · ✕ Annuler" if _touch_mode else " · Relâchez : poser · Clic droit : abandonner la ligne")
		if _touch_mode and _ghost_has_spot and not _ghost.valid:
			return "%s · %s : tapez ailleurs · ✕ Annuler" % [what,
				Marine.MSG_NOT_SHORE if Marine.is_shore_building(_placing) else MSG_NO_ROOM]
		if _touch_mode and _line_from != NO_LINE:
			return "%s · Tap plus loin : tirer la ligne jusque-là · ✓ Poser · ✕ Terminer" % what
		if _touch_mode:
			return "%s · Tap : choisir l'emplacement · ✓ Poser · ✕ Annuler" % what
		if BuildingCatalog.is_in_line(_placing):
			return "%s · Clic : poser un tronçon · Cliquer-glisser : tirer une ligne · Clic droit ou Échap : terminer" % what
		return "%s · Clic : poser le chantier · Clic droit ou Échap : annuler" % what
	var n: int = _selected_units.size()
	if _multi_select:
		return "%s · Tap sur un personnage : l'ajouter ou le retirer · OK : donner un ordre au groupe · ✕ : tout désélectionner" \
			% MultiSelectBar.label_text(n)
	if n > 0:
		var who: String = _selection_name()
		if _touch_mode and sheet_open():
			return "%s · Choisissez une action, ou tapez la carte pour fermer la fiche · ✕ : désélectionner" % who
		if _touch_mode:
			return "%s · Tap : récolter, bâtir, attaquer, déposer ou déplacer · Tap sur un autre : le sélectionner · ✕ : désélectionner" % who
		return "%s · Clic droit : récolter, bâtir, attaquer, déposer ou déplacer · Ctrl+clic : ajouter ou retirer · Clic dans le vide : désélectionner" % who
	if marine.has_selection():
		return marine.help_text(tap)
	var b: Building = _selected_building
	if b != null and is_instance_valid(b):
		if b.is_ruined():
			return "%s en ruine · %s ailleurs : désélectionner" % [b.display_name(), tap]
		if b is WitchHut and not b.is_own():
			# la hutte de la sorcière (#183) : la casser la chasse
			return "%s · Sélectionnez des habitants, puis %s : la casser (la sorcière s'en ira plus loin) · %s ailleurs : désélectionner" \
				% [b.display_name(), "tap dessus" if _touch_mode else "clic droit dessus", tap]
		if not b.is_own():
			# un bâtiment ennemi (#80) : comment l'attaquer
			return "%s · Sélectionnez vos soldats, puis %s : l'attaquer · %s ailleurs : désélectionner" \
				% [b.display_name(), "tap dessus" if _touch_mode else "clic droit dessus", tap]
		if not b.built:
			return "Chantier : %s · Villageois sélectionnés, %s : bâtir · Annuler : rend %d %% du prix" \
				% [b.the_name(), "tap dessus" if _touch_mode else "clic droit dessus", floori((1.0 - b.progress()) * 100.0)]
		if b == _town_center:
			return "Maison commune · Produire : un villageois pour %s, un artisan pour %s · %s ailleurs : désélectionner" \
				% [Costs.text(villager_cost()), Costs.text(UnitStats.production_cost("artisan")), tap]
		var products: Array[String] = b.get_products()
		if not products.is_empty():
			var parts: Array[String] = []
			for id: String in products:
				# « une sorcière » : la classe qui n'a qu'un nom féminin (#78),
				# ou une barque (#225)
				var sheet: Dictionary = UnitStats.class_sheet(id)
				var article: String = "une" if bool(sheet.get("feminin", false)) or sheet.get("nom", "") == sheet.get("nom_feminin", "") else "un"
				parts.append("%s %s pour %s" % [article, str(sheet.get("nom", id)).to_lower(),
					Costs.text(UnitStats.production_cost(id))])
			return "%s · Produire : %s · %s ailleurs : désélectionner" % [b.display_name(), ", ".join(parts), tap]
		return "%s · %s ailleurs : désélectionner" % [b.display_name(), tap]
	if _touch_mode:
		return "Tap : sélectionner · Appui long : multi-sélection · Glisser : caméra · Pincer : zoom"
	return "Clic : sélectionner · Glisser : rectangle (Maj : ajouter) · Double-clic : même classe · ZQSD : caméra · Molette : zoom"

## Centre la caméra sur un point du monde (clic sur un toast).
func _focus_camera(world_pos: Vector2) -> void:
	_glide_to = Vector2.INF
	_camera.position = clamp_camera(world_pos)

## Les recentrages automatiques (tutoriel, touche virgule, toast) glissent en
## GLIDE_TIME secondes au lieu de sauter (#171) : on voit d'où l'on part et
## où l'on arrive. Si la joueuse bouge la vue pendant ce temps, elle reprend
## la main.
const GLIDE_TIME: float = 0.6
var _glide_from: Vector2 = Vector2.ZERO
var _glide_to: Vector2 = Vector2.INF
var _glide_t: float = 0.0
## Là où le glissement a posé la caméra : si elle n'y est plus, quelqu'un
## d'autre l'a bougée.
var _glide_last: Vector2 = Vector2.INF

func glide_camera(world_pos: Vector2) -> void:
	var to: Vector2 = clamp_camera(world_pos)
	if to.is_equal_approx(_camera.position):
		_glide_to = Vector2.INF
		return
	_glide_from = _camera.position
	_glide_to = to
	_glide_t = 0.0
	_glide_last = _camera.position

## Une scène de l'histoire prend la vue : plus de glissement, de doigt posé ni
## de rectangle de sélection en cours.
func let_go_of_view() -> void:
	_glide_to = Vector2.INF
	_camera.call("let_go")
	_zoom_unit = null
	_zoom_pick = null
	_drag_select_active = false
	_select_rect.visible = false

## Vrai pendant un glissement de la caméra.
func is_gliding() -> bool:
	return _glide_to != Vector2.INF

## Où la caméra va se poser : la fin du glissement en cours, ou sa place.
func camera_goal() -> Vector2:
	return _glide_to if is_gliding() else _camera.position

func _update_glide(delta: float) -> void:
	if not is_gliding():
		return
	if not _camera.position.is_equal_approx(_glide_last) or _camera.call("is_held"):
		_glide_to = Vector2.INF  # la joueuse a repris la vue
		return
	_glide_t = minf(1.0, _glide_t + delta / GLIDE_TIME)
	_camera.position = _glide_from.lerp(_glide_to, smoothstep(0.0, 1.0, _glide_t))
	_glide_last = _camera.position
	if _glide_t >= 1.0:
		_glide_to = Vector2.INF

## Où la caméra peut se poser au plus près de ce point (les bords du pays).
func clamp_camera(world_pos: Vector2) -> Vector2:
	return Vector2(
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
		# le métal céleste (#77) et les pièces (#87) : seulement une fois qu'on en a eu
		_metal_seen = _metal_seen or _metal > 0
		_coins_seen = _coins_seen or _coins > 0
		if _metal_value != null and _coin_value != null:
			_metal_value.text = str(_metal)
			_coin_value.text = str(_coins)
			if _metal_icon.visible != _metal_seen or _coin_icon.visible != _coins_seen:
				_metal_value.visible = _metal_seen
				_metal_icon.visible = _metal_seen
				_coin_value.visible = _coins_seen
				_coin_icon.visible = _coins_seen
				# des colonnes de plus : les autres se serrent un peu, pour ne pas
				# passer sous le bouton « Encyclopédie »
				var more: int = int(_metal_seen) + int(_coins_seen)
				var bar := _metal_value.get_parent() as HBoxContainer
				bar.add_theme_constant_override("separation", [5, 4, 1][more])
				for l: Label in [_wood_value, _stone_value, _gold_value, _metal_value, _coin_value, _food_value]:
					l.custom_minimum_size.x = [52.0, 40.0, 32.0][more]
		if _food_use != null:
			_food_use.visible = eating and food_use() > 0
			# les six compteurs affichés (métal et pièces) : le bandeau se serre
			# pour ne pas passer sous « Encyclopédie » ; l'infobulle dit le reste
			_food_use.text = ("−%d" if _metal_seen and _coins_seen else "−%d/mois") % food_use()
			# en rouge seulement si les réserves ne couvrent plus un mois (#148)
			_food_use.add_theme_color_override("font_color",
				FOOD_USE_SHORT if food_short() else FOOD_USE_CALM)
		_pop_value.text = "%d/%d" % [_population_total(), pop_capacity()]

## Barre de ressources en haut à gauche : icône pixel art + valeur.
## Elle remplace l'affichage texte de ResourceLabel, gardé caché dans la scène.
var _resource_back: PanelContainer = null

func _build_resource_bar() -> void:
	# un fond sombre sous le bandeau (#179)
	_resource_back = PanelContainer.new()
	_resource_back.name = "FondRessources"
	_resource_back.position = Vector2(4.0, 4.0)
	_resource_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back: StyleBoxFlat = hud_box()
	back.content_margin_left = 4.0
	back.content_margin_right = 4.0
	back.content_margin_top = 4.0
	back.content_margin_bottom = 4.0
	_resource_back.add_theme_stylebox_override("panel", back)
	$UILayer.add_child(_resource_back)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 5)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_resource_back.add_child(bar)
	_wood_value = _add_resource_entry(bar, ICON_WOOD, "Bois")
	_stone_value = _add_resource_entry(bar, ICON_STONE, "Pierre")
	_gold_value = _add_resource_entry(bar, ICON_GOLD, "Or")
	_metal_value = _add_resource_entry(bar, ICON_METAL, "Métal céleste (météorites)")
	_metal_icon = bar.get_child(_metal_value.get_index() - 1) as TextureRect
	_metal_value.visible = false
	_metal_icon.visible = false
	_coin_value = _add_resource_entry(bar, ICON_COIN, "Trésor : pièces en métal céleste")
	_coin_icon = bar.get_child(_coin_value.get_index() - 1) as TextureRect
	_coin_value.visible = false
	_coin_icon.visible = false
	_food_value = _add_resource_entry(bar, ICON_FOOD, "Nourriture")
	# ce que le village mange par mois (#68), en petit à côté
	_food_use = Label.new()
	_food_use.add_theme_font_size_override("font_size", 11)
	_food_use.add_theme_color_override("font_color", FOOD_USE_CALM)
	_food_use.add_theme_color_override("font_outline_color", Charte.VOILE)
	_food_use.add_theme_constant_override("outline_size", 3)
	_food_use.tooltip_text = "Nourriture mangée à chaque repas, tous les 6 mois"
	_food_use.visible = false
	bar.add_child(_food_use)
	_pop_value = _add_resource_entry(bar, ICON_POP, "Population")
	# l'humeur du village (#88) : un visage moyen
	_mood_face = MoodFace.new()
	_mood_face.mouse_filter = Control.MOUSE_FILTER_PASS
	bar.add_child(_mood_face)
	_update_mood_face()
	_build_idle_button(bar)
	bar.reset_size()
	_resource_back.reset_size()
	_resource_label.visible = false

# -------------------------------------------------------------------------------
# Les villageois inactifs (#147)
# -------------------------------------------------------------------------------
## Un villageois (ou un artisan) est inactif s'il n'a aucun ordre (ni
## récolte, ni chantier, ni déplacement), ne se repose pas et n'est pas à
## l'abri, depuis IDLE_DELAY secondes : un villageois qui passe d'un arbre au
## suivant ne clignote pas dans le compte. La ligne « Inactifs » de la liste
## des jumelles, au bout du bandeau des ressources, donne leur nombre ; elle
## (ou la touche ,) sélectionne le suivant et centre la vue sur lui.
const IDLE_CLASSES: Array[String] = ["villageois", "artisan", "intellectuel"]
const IDLE_DELAY: float = 2.0
const IDLE_REFRESH: float = 0.25
## Le narrateur l'explique la première fois qu'un villageois se retrouve sans
## rien à faire, pas pendant les premières secondes (ils attendent tous).
const IDLE_TELL_AFTER: float = 30.0
## La ligne « Inactifs » de la liste des jumelles.
var _idle_button: Button = null
var _idle_since: Dictionary = {}
var _idle_refresh: float = 0.0
var _idle_last: Human = null
var _idle_told: bool = false

func _build_idle_button(bar: HBoxContainer) -> void:
	_scout_button = Button.new()
	_scout_button.name = "BoutonJumelles"
	_scout_button.icon = ICON_BINOCULARS
	_scout_button.expand_icon = true
	_scout_button.custom_minimum_size = Vector2(64.0, HUD_ICON_SIZE + 6.0)
	_scout_button.add_theme_constant_override("icon_max_width", int(HUD_ICON_SIZE))
	_scout_button.add_theme_font_size_override("font_size", 16)
	_scout_button.focus_mode = Control.FOCUS_NONE
	_scout_button.toggle_mode = true
	_scout_button.toggled.connect(func(on: bool) -> void: set_scout_open(on))
	bar.add_child(_scout_button)
	_build_scout_list()
	_refresh_idle_button()

# -------------------------------------------------------------------------------
# Les jumelles : retrouver ses personnages par métier (demande du PO, 19/12)
# -------------------------------------------------------------------------------
## Le bouton jumelles, au bout du bandeau des ressources, donne le nombre
## total de personnages (21/12 ; il donnait celui des inactifs). Un clic déroule en dessous une ligne par métier (les inactifs
## d'abord, puis villageois, artisans, soldats, archers, chevaliers), chacune avec
## son portrait et son nombre, grisée à 0 (la liste ne saute pas). Un
## clic sur une ligne sélectionne le personnage suivant de ce métier et
## centre la vue sur lui ; les clics suivants passent au suivant, puis
## reviennent au premier. La liste reste ouverte pour défiler ; un nouveau
## clic sur les jumelles (ou Échap) la referme.
const SCOUT_CLASSES: Array[String] = ["villageois", "artisan", "intellectuel", "soldat", "archer", "chevalier"]
## La ligne des inactifs dans la liste des jumelles.
const SCOUT_IDLE: String = "inactifs"
var _scout_button: Button = null
var _scout_list: PanelContainer = null
var _scout_rows: Dictionary = {}
var _scout_last: Dictionary = {}

func _build_scout_list() -> void:
	_scout_list = PanelContainer.new()
	_scout_list.name = "ListeJumelles"
	var back: StyleBoxFlat = hud_box()
	back.set_content_margin_all(4.0)
	_scout_list.add_theme_stylebox_override("panel", back)
	_scout_list.visible = false
	$UILayer.add_child(_scout_list)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	_scout_list.add_child(col)
	_idle_button = _make_scout_row(col, SCOUT_IDLE, PORTRAIT_VILLAGER, select_next_idle)
	for id: String in SCOUT_CLASSES:
		_make_scout_row(col, id, _portrait(id), func() -> Human: return select_next_of_class(id))

func _make_scout_row(col: VBoxContainer, id: String, icon: Texture2D, pick: Callable) -> Button:
	var b := Button.new()
	b.name = "Jumelles_" + id
	b.icon = icon
	b.expand_icon = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(170.0, HUD_ICON_SIZE + 8.0)
	b.add_theme_constant_override("icon_max_width", int(HUD_ICON_SIZE))
	b.add_theme_font_size_override("font_size", 15)
	b.focus_mode = Control.FOCUS_NONE
	_darken_button(b)
	b.pressed.connect(func() -> void: pick.call())
	col.add_child(b)
	_scout_rows[id] = b
	return b

## Ouvre ou ferme la liste des jumelles, juste sous le bouton.
func set_scout_open(on: bool) -> void:
	if _scout_list == null:
		return
	if _scout_button.button_pressed != on:
		_scout_button.set_pressed_no_signal(on)
	_scout_list.visible = on
	if on:
		_refresh_scout_list()
		var r: Rect2 = _scout_button.get_global_rect()
		_scout_list.reset_size()
		_scout_list.position = Vector2(r.position.x + r.size.x - _scout_list.size.x, r.end.y + 6.0)
		_scout_list.position.x = maxf(4.0, _scout_list.position.x)
		# devant le narrateur, les toasts et les fiches
		_scout_list.move_to_front()

func is_scout_open() -> bool:
	return _scout_list != null and _scout_list.visible

## Les personnages du joueur de ce métier, vivants, dans l'ordre du village.
func units_of_class(class_id: String) -> Array[Human]:
	var out: Array[Human] = []
	for v: Human in _villagers:
		if is_instance_valid(v) and not v.is_dead() and v.class_id == class_id \
				and v.faction == Unit.Faction.PLAYER:
			out.append(v)
	return out

## Le nombre total de personnages du joueur, tous métiers confondus, à
## l'abri compris : le chiffre des jumelles.
func scout_total() -> int:
	var n: int = 0
	for id: String in SCOUT_CLASSES:
		n += units_of_class(id).size()
	return n

## Le nom d'un métier au pluriel, pour la liste des jumelles.
static func class_plural(class_id: String) -> String:
	if class_id == SCOUT_IDLE:
		return "Inactifs"
	var name: String = str(UnitStats.class_sheet(class_id).get("nom", class_id))
	return name if name.ends_with("s") else name + "s"

## Sélectionne le personnage suivant de ce métier et centre la vue sur lui.
## Un personnage à l'abri (dans une maison, une grotte) ne se sélectionne
## pas (#142) : on passe au suivant.
func select_next_of_class(class_id: String) -> Human:
	var all: Array[Human] = units_of_class(class_id).filter(func(h: Human) -> bool: return h.can_be_picked())
	if all.is_empty():
		return null
	var i: int = all.find(_scout_last.get(class_id))
	var v: Human = all[(i + 1) % all.size()]
	_scout_last[class_id] = v
	_focus_unit(v)
	return v

## Ce personnage seul devient la sélection, la vue glisse vers lui.
func _focus_unit(v: Human) -> void:
	if _multi_select:
		end_multi_select(false)
	_select_unit(v)
	_on_villager_selected(v)
	glide_camera(v.position)

func _refresh_scout_list() -> void:
	if _scout_list == null or not _scout_list.visible:
		return
	var idle: int = idle_count()
	_set_scout_row(_scout_rows[SCOUT_IDLE], class_plural(SCOUT_IDLE), idle)
	for id: String in SCOUT_CLASSES:
		_set_scout_row(_scout_rows[id], class_plural(id), units_of_class(id).size())

func _set_scout_row(b: Button, label: String, n: int) -> void:
	b.text = "%s : %d" % [label, n]
	b.disabled = n == 0
	b.modulate = Color(1, 1, 1, 0.55) if n == 0 else Color.WHITE
	b.tooltip_text = "Sélectionner le suivant" if n > 0 else ""

## Vrai si ce personnage du village n'a rien à faire en ce moment.
func is_idle_now(v: Human) -> bool:
	return is_instance_valid(v) and not v.is_dead() and IDLE_CLASSES.has(v.class_id) \
		and v.faction == Unit.Faction.PLAYER and v.is_idle() and not v.is_sheltered()

## Les villageois inactifs depuis IDLE_DELAY secondes, dans l'ordre du village.
func idle_villagers() -> Array[Human]:
	var out: Array[Human] = []
	for v: Human in _villagers:
		if _idle_since.has(v) and _clock - float(_idle_since[v]) >= IDLE_DELAY - 0.001 and is_idle_now(v):
			out.append(v)
	return out

func idle_count() -> int:
	return idle_villagers().size()

func _update_idle(delta: float) -> void:
	_idle_refresh -= delta
	if _idle_refresh > 0.0:
		return
	_idle_refresh = IDLE_REFRESH
	var fresh: bool = false
	for v: Human in _villagers:
		if is_idle_now(v):
			if not _idle_since.has(v):
				_idle_since[v] = _clock
		else:
			_idle_since.erase(v)
	for v: Variant in _idle_since.keys():
		if not is_instance_valid(v) or not _villagers.has(v):
			_idle_since.erase(v)
		elif _clock - float(_idle_since[v]) >= IDLE_DELAY - 0.001 and _clock >= IDLE_TELL_AFTER:
			fresh = true
	if fresh and not _idle_told:
		_idle_told = true
		narrate("villageois_inactif", {"n": idle_count()})
	_refresh_idle_button()

func _refresh_idle_button() -> void:
	if _scout_button == null:
		return
	var n: int = idle_count()
	var total: int = scout_total()
	# les jumelles donnent le nombre total de personnages (demande du PO, 21/12) ;
	# les inactifs restent en tête de leur liste
	_scout_button.text = str(total)
	_scout_button.add_theme_color_override("font_color", Color.WHITE if total > 0 else Color(1, 1, 1, 0.5))
	_scout_button.tooltip_text = "Jumelles : retrouver ses personnages par métier (%d personnage%s, dont %d inactif%s ; touche , pour l'inactif suivant)" \
		% [total, "s" if total > 1 else "", n, "s" if n > 1 else ""]
	_refresh_scout_list()

## Sélectionne le villageois inactif suivant et centre la vue sur lui. Les
## clics suivants passent au suivant, puis reviennent au premier.
func select_next_idle() -> Human:
	var idle: Array[Human] = idle_villagers()
	if idle.is_empty():
		return null
	var i: int = idle.find(_idle_last)
	var v: Human = idle[(i + 1) % idle.size()]
	_idle_last = v
	_focus_unit(v)
	return v

func get_idle_button() -> Button:
	return _idle_button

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
	value.add_theme_font_override("font", Charte.bold_font())
	value.add_theme_color_override("font_color", Charte.OR_CLAIR)
	value.add_theme_color_override("font_outline_color", Charte.VOILE)
	value.add_theme_constant_override("outline_size", 4)
	bar.add_child(value)
	return value

## Les boutons de production affichent le portrait de la classe. Pendant la
## production, une barre se remplit en bas du bouton de la classe en cours,
## et une pastille donne le nombre de personnages de cette classe en file (#61).
func _setup_produce_button() -> void:
	_style_produce_button(_produce_button, PORTRAIT_VILLAGER,
		"Produire villageois (%s)" % Costs.text(UnitStats.production_cost("villageois")))
	_production_bar = _add_production_bar(_produce_button)
	_queue_badge = _add_queue_badge(_produce_button)
	_artisan_button = Button.new()
	_artisan_button.visible = false
	_artisan_button.focus_mode = _produce_button.focus_mode
	_artisan_button.add_theme_font_size_override("font_size", 14)
	_produce_button.get_parent().add_child(_artisan_button)
	_artisan_button.position = Vector2(_produce_button.offset_left, _produce_button.offset_bottom + 6.0)
	_style_produce_button(_artisan_button, Artisan.PORTRAIT,
		"Produire artisan (%s)" % Costs.text(UnitStats.production_cost("artisan")))
	_artisan_bar = _add_production_bar(_artisan_button)
	_artisan_badge = _add_queue_badge(_artisan_button)
	_product_buttons["villageois"] = [_produce_button, _production_bar, _queue_badge]
	_product_buttons["artisan"] = [_artisan_button, _artisan_bar, _artisan_badge]
	# les classes des autres bâtiments (#46, #47), dans l'ordre du catalogue
	for id: String in BuildingCatalog.buildable():
		for class_id: String in BuildingCatalog.products(id):
			_add_product_button(class_id)

## Un bouton « Produire soldat (40 nourriture et 20 or) », caché tant que
## son bâtiment n'est pas sélectionné.
func _add_product_button(class_id: String) -> Button:
	var button := Button.new()
	button.visible = false
	button.focus_mode = _produce_button.focus_mode
	button.add_theme_font_size_override("font_size", 14)
	_produce_button.get_parent().add_child(button)
	button.position = Vector2(_produce_button.offset_left, _produce_button.offset_top)
	_style_produce_button(button, _portrait(class_id), "Produire %s (%s)" % [
		str(UnitStats.class_sheet(class_id).get("nom", class_id)).to_lower(), Costs.text(UnitStats.production_cost(class_id))])
	button.pressed.connect(_on_produce_class_pressed.bind(class_id))
	_product_buttons[class_id] = [button, _add_production_bar(button), _add_queue_badge(button)]
	return button

func get_product_button(class_id: String) -> Button:
	return _product_buttons[class_id][0] if _product_buttons.has(class_id) else null

func _style_produce_button(button: Button, portrait: Texture2D, text: String) -> void:
	button.icon = portrait
	button.expand_icon = true
	button.text = text
	# assez large pour le texte et le portrait : un texte long écrasait
	# l'icône (« Produire chevalier », recette du sprint 11)
	var font: Font = button.get_theme_font("font")
	var text_w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		button.get_theme_font_size("font_size")).x
	var w: float = maxf(PRODUCE_BUTTON_WIDTH, ceilf(text_w) + PRODUCE_ICON_ROOM)
	button.custom_minimum_size = Vector2(w, 52.0)
	button.size = button.custom_minimum_size
	button.offset_bottom = button.offset_top + 52.0
	button.offset_right = button.offset_left + w

func _add_production_bar(button: Button) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.anchor_top = 1.0
	bar.anchor_bottom = 1.0
	bar.anchor_right = 1.0
	bar.offset_left = 6.0
	bar.offset_right = -6.0
	bar.offset_top = -9.0
	bar.offset_bottom = -4.0
	var back := StyleBoxFlat.new()
	back.bg_color = Color(Charte.VOILE, 0.55)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Charte.OR
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", fill)
	bar.visible = false
	button.add_child(bar)
	return bar

func _add_queue_badge(button: Button) -> Label:
	var badge := Label.new()
	badge.anchor_left = 1.0
	badge.anchor_right = 1.0
	badge.offset_left = -34.0
	badge.offset_right = -6.0
	badge.offset_top = 4.0
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	badge.add_theme_font_size_override("font_size", 13)
	badge.add_theme_font_override("font", Charte.bold_font())
	badge.add_theme_color_override("font_color", Charte.OR_CLAIR)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.visible = false
	button.add_child(badge)
	return badge

# -------------------------------------------------------------------------------
# Génération de la carte
# -------------------------------------------------------------------------------
## L'herbe de toute la carte, d'un seul bloc (#130) : un shader, plus une
## image par tuile.
func _generate_tilemap() -> void:
	_grass = GrassGround.new()
	_grass.name = "Herbe"
	_grass.setup(MAP_W, MAP_H)
	_map_container.add_child(_grass)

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
	# Au démarrage, la caméra cadre la Maison commune (loin du HUD en haut à gauche).
	_camera.position = _town_center.position
	_camera.zoom = Vector2(start_zoom, start_zoom)
	_camera.set("cam_limit_left",   min_x - margin)
	_camera.set("cam_limit_right",  max_x + margin)
	_camera.set("cam_limit_top",    min_y - margin)
	_camera.set("cam_limit_bottom", max_y + margin)

func _process(delta: float) -> void:
	_clock += delta
	_update_glide(delta)
	_tick_autosave(delta)
	# hors de l'écran, les dessins des personnages dorment (#130)
	Unit.awake_rect = view_rect(AWAKE_MARGIN) if sleep_offscreen else Rect2()
	_culler.update(view_rect() if sleep_offscreen else Rect2())
	_update_world(delta)
	_update_see_through(delta)
	# la caméra garde sa vitesse, quelle que soit la vitesse de jeu (#57)
	_move_camera_keyboard(delta / maxf(0.01, Engine.time_scale))
	_update_product_buttons()
	_update_production_status()
	_update_help()
	_check_pack_sight(delta)
	_check_caves(delta)
	# souris ou doigt : la mini-carte change de taille
	if _mini_map != null and _mini_touch != _touch_mode:
		_mini_touch = _touch_mode
		_layout_mini_map()
	_check_exploration()
	_update_idle(delta)
	_update_village_mood(delta)
	_research_tick(delta)
	_forge_tick(delta)
	var crashed: bool = Trade.crash
	Trade.advance(delta, is_at_war())
	_tell_crash(crashed)
	Taxes.advance(delta, taxes_levied())
	_layout_left_panels()
	if _placing != "":
		_update_place_buttons()
	_reveal_selection(delta / maxf(0.01, Engine.time_scale))
	_refresh_multi_bar()

# -------------------------------------------------------------------------------
# La sélection reste visible (#144)
# -------------------------------------------------------------------------------
## Une nouvelle sélection cachée par sa fiche ou le menu « Construire » (à
## gauche) : la caméra glisse pour la montrer dans le tiers droit de l'écran,
## à REVEAL_X de sa largeur (décision du PO, 16/12). Rien ne bouge si elle
## est déjà visible, en mode multi-sélection, ou dès que le joueur reprend
## la caméra.
const REVEAL_X: float = 5.0 / 6.0
## Marge autour des panneaux, en pixels d'écran.
const REVEAL_MARGIN: float = 16.0
## Vitesse du glissement : la moitié du chemin en 0,07 s environ.
const REVEAL_RATE: float = 10.0
var reveal_selection: bool = true
var _revealed_for: Array[Human] = []
var _reveal_target: Variant = null  # position visée par la caméra, ou null

func _reveal_selection(delta: float) -> void:
	# un clic sur le personnage déjà choisi zoome à nouveau sur lui
	var changed: bool = _selected_units != _revealed_for
	if changed or _zoom_pick != null:
		_revealed_for = _selected_units.duplicate()
		_reveal_target = null
		# un clic pendant un zoom : la vue reviendra au zoom d'avant le premier
		var rest: float = _zoom_from if _zoom_unit != null else _camera.zoom.x
		_zoom_unit = null
		if reveal_selection and not _multi_select and is_instance_valid(_zoom_pick) and _selected_units == [_zoom_pick]:
			_start_zoom_on(_zoom_pick, rest)
		elif changed and reveal_selection and not _multi_select and not _selected_units.is_empty():
			_reveal_target = reveal_target()
		_zoom_pick = null
	_update_zoom_on(delta)
	if _reveal_target == null:
		return
	if _camera.call("is_held"):
		_reveal_target = null
		return
	var goal: Vector2 = _reveal_target
	_camera.position = _camera.position.lerp(goal, 1.0 - exp(-REVEAL_RATE * delta))
	if _camera.position.distance_to(goal) * _camera.zoom.x < 1.0:
		_camera.position = goal
		_reveal_target = null

# -------------------------------------------------------------------------------
# Zoom sur le personnage choisi (demande du PO, 21/12)
# -------------------------------------------------------------------------------
## Un personnage choisi seul, d'un clic ou d'un tap, sa fiche s'ouvre : la
## caméra zoome à fond sur lui et le centre dans la place qui reste à droite
## de la fiche et du menu « Construire » ; il fait coucou, puis la vue revient
## à son zoom d'avant, lui toujours au milieu de la place libre. Le
## rectangle, le double-clic, Ctrl+clic, la multi-sélection et les jumelles ne zooment pas. La joueuse qui reprend
## la caméra (glisser, molette, clavier) arrête le zoom.
## Accéléré le 22/12 (demande du PO : repérer le personnage sans gêner le
## jeu) : le zoom arrive en 0,4 s, le coucou (et le babil) finit 1,3 s après
## le clic, et la vue revient aussitôt à son zoom d'avant, en 0,5 s : moins
## de 2 s en tout.
const ZOOM_ON_TIME: float = 0.4
## Le coucou fini (Unit.WAVE_TIME après le clic), la vue revient à son zoom
## d'avant en ce temps, en le gardant au milieu de la place libre (22/12).
const ZOOM_OUT_TIME: float = 0.5
## Le dézoom part à la fin du coucou.
const ZOOM_OUT_AT: float = Unit.WAVE_TIME
const ZOOM_TOTAL: float = ZOOM_OUT_AT + ZOOM_OUT_TIME
## Le personnage choisi au dernier clic ou tap, en attendant que la sélection
## soit prise en compte.
var _zoom_pick: Human = null
## Le personnage sur qui la caméra zoome, ou null.
var _zoom_unit: Human = null
var _zoom_t: float = 0.0
## Le zoom d'avant, où la vue revient après le coucou.
var _zoom_from: float = 1.0
## Le zoom au départ de ce zoom (le même, sauf un clic pendant un zoom).
var _zoom_start: float = 1.0
## Où il était à l'écran au départ du zoom.
var _zoom_from_screen: Vector2 = Vector2.ZERO
## Ce que le zoom a posé : si la caméra a changé, la joueuse l'a reprise.
var _zoom_last_pos: Vector2 = Vector2.INF
var _zoom_last_zoom: float = 0.0

## Vrai pendant le zoom sur le personnage choisi.
func is_zooming_on() -> bool:
	return _zoom_unit != null or _zoom_pick != null

func _start_zoom_on(v: Human, rest: float) -> void:
	_zoom_unit = v
	_zoom_t = 0.0
	_zoom_from = rest
	_zoom_start = _camera.zoom.x
	_zoom_from_screen = get_viewport().get_canvas_transform() * _unit_center(v)
	_zoom_last_pos = _camera.position
	_zoom_last_zoom = _camera.zoom.x
	_glide_to = Vector2.INF
	# il fait coucou de la main, et sa réplique (comment il va, dite au clic)
	# reste le temps de la lire une fois le zoom fini (demande du PO, 21/12)
	v.wave(Unit.WAVE_TIME)
	# et il babille d'une petite voix aiguë, une syllabe par geste de la main
	# (demande du PO, 22/12 ; le son part avec la première image du geste)
	play_sfx("babil", _unit_center(v))
	var bubble: SpeechBubble = _bubbles.bubble_of(v)
	if bubble != null:
		bubble.left += ZOOM_ON_TIME

## Le milieu du personnage, là où l'on vise.
func _unit_center(v: Human) -> Vector2:
	return v.position + v.hit_rect.get_center()

## Le milieu de la place libre de l'écran : à droite de la fiche et du menu
## « Construire », sur toute la hauteur.
func free_view_center() -> Vector2:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var left: float = 0.0
	for panel: Control in [_selection_panel, _build_menu]:
		if panel != null and panel.visible:
			left = maxf(left, panel.get_global_rect().end.x + REVEAL_MARGIN)
	left = minf(left, view.x * 0.75)
	return Vector2((left + view.x) / 2.0, view.y / 2.0)

func _update_zoom_on(delta: float) -> void:
	if _zoom_unit == null:
		return
	if not is_instance_valid(_zoom_unit) or _selected_units != [_zoom_unit] or _multi_select \
			or _camera.call("is_held") or not _camera.position.is_equal_approx(_zoom_last_pos) \
			or not is_equal_approx(_camera.zoom.x, _zoom_last_zoom):
		_zoom_unit = null  # autre sélection, ou la joueuse a repris la caméra
		return
	_zoom_t = minf(ZOOM_TOTAL, _zoom_t + delta)
	var near: float = float(_camera.get("zoom_max"))
	var z: float = near
	# il glisse à l'écran de sa place au milieu de la place libre, pendant que
	# la vue se rapproche ; la fiche peut encore changer de taille : on vise
	# à chaque image
	var screen: Vector2 = free_view_center()
	if _zoom_t < ZOOM_ON_TIME:
		var k: float = smoothstep(0.0, 1.0, _zoom_t / ZOOM_ON_TIME)
		z = exp(lerpf(log(_zoom_start), log(near), k))
		screen = _zoom_from_screen.lerp(screen, k)
	elif _zoom_t > ZOOM_OUT_AT:
		# le coucou fini, la vue revient à son zoom d'avant, lui toujours au
		# milieu de la place libre (demande du PO, 22/12)
		var k: float = smoothstep(0.0, 1.0, (_zoom_t - ZOOM_OUT_AT) / ZOOM_OUT_TIME)
		z = exp(lerpf(log(near), log(_zoom_from), k))
	var view: Vector2 = get_viewport().get_visible_rect().size
	_camera.zoom = Vector2(z, z)
	_camera.position = clamp_camera(_unit_center(_zoom_unit) - (screen - view / 2.0) / z)
	_zoom_last_pos = _camera.position
	_zoom_last_zoom = z
	if _zoom_t >= ZOOM_TOTAL:
		_zoom_unit = null

## Où mettre la caméra pour que la sélection sorte de sous les panneaux de
## gauche, ou null si on la voit déjà.
func reveal_target() -> Variant:
	var covers: Array[Rect2] = []
	for panel: Control in [_selection_panel, _build_menu]:
		if panel != null and panel.visible:
			covers.append(panel.get_global_rect().grow(REVEAL_MARGIN))
	if covers.is_empty():
		return null
	var canvas: Transform2D = get_viewport().get_canvas_transform()
	var middle: Vector2 = Vector2.ZERO
	for v: Human in _selected_units:
		middle += v.position + v.hit_rect.get_center()
	middle /= _selected_units.size()
	var screen: Vector2 = canvas * middle
	var hidden: bool = false
	for r: Rect2 in covers:
		hidden = hidden or r.has_point(screen)
	if not hidden:
		return null
	var view: Vector2 = get_viewport().get_visible_rect().size
	var shift: float = (view.x * REVEAL_X - screen.x) / _camera.zoom.x
	return Vector2(
		clampf(_camera.position.x - shift, _camera.get("cam_limit_left"), _camera.get("cam_limit_right")),
		_camera.position.y)

## Barre de production sur le bouton de la classe en cours, et nombre de
## personnages de chaque classe en file.
func _update_production_status() -> void:
	var sel: Building = _selected_building if _selected_building != null and is_instance_valid(_selected_building) else null
	for class_id: String in _product_buttons:
		# la file du bâtiment sélectionné s'il produit cette classe, sinon
		# celle de la Maison commune
		var b: Building = sel if sel != null and sel.get_products().has(class_id) else _town_center
		var queue: Array[String] = b.get_queue()
		var current: String = queue[0] if not queue.is_empty() else ""
		var n: int = queue.count(class_id)
		var bar: ProgressBar = _product_buttons[class_id][1]
		var badge: Label = _product_buttons[class_id][2]
		bar.visible = current == class_id
		bar.value = 1.0 - b.get_time_left() / maxf(0.01, b.current_duration()) if current != "" else 0.0
		badge.visible = n > 0
		badge.text = "×%d" % n

## Défilement par les bords (ordinateur) : la souris à moins de
## EDGE_SCROLL_MARGIN pixels d'un bord de l'écran fait glisser la caméra de ce
## côté, à la vitesse du clavier. Rien au doigt, ni quand la souris a quitté
## la fenêtre ou que la fenêtre n'a plus la main.
const EDGE_SCROLL_MARGIN: float = 8.0
var _mouse_inside: bool = true

func edge_scroll_dir(mouse: Vector2, screen: Vector2) -> Vector2:
	var dir := Vector2.ZERO
	if not Settings.edge_scroll or _touch_mode or not _mouse_inside:
		return dir
	if mouse.x < 0.0 or mouse.y < 0.0 or mouse.x > screen.x or mouse.y > screen.y:
		return dir
	if mouse.x <= EDGE_SCROLL_MARGIN:
		dir.x -= 1.0
	elif mouse.x >= screen.x - EDGE_SCROLL_MARGIN:
		dir.x += 1.0
	if mouse.y <= EDGE_SCROLL_MARGIN:
		dir.y -= 1.0
	elif mouse.y >= screen.y - EDGE_SCROLL_MARGIN:
		dir.y += 1.0
	return dir

func _move_camera_keyboard(delta: float) -> void:
	if showcase:
		return
	var dir := edge_scroll_dir(get_viewport().get_mouse_position(), get_viewport().get_visible_rect().size)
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
	_reveal_target = null  # le joueur reprend la caméra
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
## F4 : 100 dégâts à la Maison commune (débogage, #45) ; F6 : moment suivant de
## la journée, F7 : temps suivant (débogage, #58), F8 : un mois plus tard
## (débogage, #57) ; F9 : images par
## seconde (mesure de la fluidité, #51) ; F5 : la sorcière s'installe ou vient au village (#183) ; F10 : la vague suivante arrive
## tout de suite (débogage, #79).
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse_inside = true
	if event is InputEventScreenTouch:
		_touch_mode = true
	elif event is InputEventMouseButton and (event as InputEventMouseButton).device != -1:
		_touch_mode = false
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F3:
		toggle_pack_zones()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F2:
		# mise au point (#60) : un séisme dans quelques secondes, avec ses signes
		build_apocalypses("jamais").trigger("seisme", true)
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F5 and forest_witch != null:
		# mise au point (#183) : la sorcière s'installe tout de suite, ou vient au village
		forest_witch.skip_to_next()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F4:
		debug_damage_town_center()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F6:
		clock.skip_to_next_phase()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F7:
		weather.cycle()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F8:
		skip_month()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F9:
		toggle_fps()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_F10 and (raids != null or enemy_camp != null):
		if raids != null:
			raids.skip_to_next()
		if enemy_camp != null:
			enemy_camp.skip_to_next()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_M:
		toggle_mini_map()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event as InputEventKey).keycode == KEY_COMMA:
		select_next_idle()
	elif event is InputEventKey and (event as InputEventKey).pressed and _placing != "" \
			and (event as InputEventKey).keycode == KEY_ESCAPE:
		cancel_placement()
		# Échap annule la pose, sans mettre en pause (#146)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and (event as InputEventKey).pressed and research_panel != null \
			and research_panel.visible and (event as InputEventKey).keycode == KEY_ESCAPE:
		# Échap ferme le panneau des recherches, sans mettre en pause
		research_panel.close_panel()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and (event as InputEventKey).pressed and is_scout_open() \
			and (event as InputEventKey).keycode == KEY_ESCAPE:
		# Échap replie la liste des jumelles, sans mettre en pause
		set_scout_open(false)
		get_viewport().set_input_as_handled()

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
		narrate("sanglier_abattu", {"nourriture": boar.carcass_food()})
		# toute une meute abattue : une victoire, le village fait la fête (#88)
		if boar.pack != null and boar.pack.alive().is_empty() and boar.pack.members.size() >= 2:
			celebrate_village("la victoire sur la meute"))
	boar.fallen.connect(_on_boar_fallen)
	watch_animal(boar)

## Un animal sur la carte (#83) : un symbole quand il charge ou fuit, et la
## joie des villageois quand il est abattu.
func watch_animal(animal: Animal) -> void:
	animal.alerted.connect(func(a: Animal, charging: bool) -> void:
		speak(a, "animal_charge" if charging else "animal_fuite"))
	animal.health.died.connect(func(source: Node) -> void: _celebrate(animal, source))
	# épuisé, il s'endort (#65) : le moment de l'attaquer
	animal.exhausted.connect(func(_a: Unit) -> void: narrate("animal_endormi", {"animal": animal.get_class_label().to_lower()}))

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
					_select_in_rect(_drag_select_start, mbe.position, mbe.shift_pressed)
				elif mbe.is_command_or_control_pressed():
					toggle_unit_at(_screen_to_world(mbe.position))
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
			if not (long_press and not _multi_select and start_multi_select(world)):
				_handle_tap(world)

	elif event is InputEventScreenDrag:
		var sde := event as InputEventScreenDrag
		if sde.position.distance_to(_touch_start_pos) > TOUCH_DRAG_THRESHOLD:
			_touch_moved = true

## Pendant la pose d'un chantier (#53) : le fantôme suit la souris, un clic
## pose, un clic droit annule ; un mur se tire du premier au dernier tronçon,
## bouton enfoncé (#193) ; au doigt, un tap déplace le fantôme.
func _placement_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).device != -1:
		move_ghost(_screen_to_world((event as InputEventMouseMotion).position))
	elif event is InputEventMouseButton and (event as InputEventMouseButton).device != -1:
		var mbe := event as InputEventMouseButton
		if mbe.button_index == MOUSE_BUTTON_LEFT:
			move_ghost(_screen_to_world(mbe.position))
			if not BuildingCatalog.is_in_line(_placing):
				if mbe.pressed:
					confirm_placement()
			elif mbe.pressed:
				_line_from = _ghost_tile  # la ligne part d'ici (#193)
			elif _line_from != NO_LINE:
				confirm_placement()
				_line_from = NO_LINE
				_update_line()
		elif mbe.button_index == MOUSE_BUTTON_RIGHT and mbe.pressed:
			# pendant que l'on tire une ligne, le clic droit l'abandonne
			if _line_from != NO_LINE:
				_line_from = NO_LINE
				_update_line()
			else:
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
	style.bg_color = Color(Charte.OR_CLAIR, 0.15)
	style.border_color = Color(Charte.OR_CLAIR, 0.9)
	style.set_border_width_all(2)
	_select_rect.add_theme_stylebox_override("panel", style)
	_select_rect.visible = false
	_select_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$UILayer.add_child(_select_rect)

func _update_select_rect(a: Vector2, b: Vector2) -> void:
	_select_rect.visible = true
	_select_rect.position = Vector2(minf(a.x, b.x), minf(a.y, b.y))
	_select_rect.size = (b - a).abs()

## Maj+rectangle (#121) : les personnages du rectangle s'ajoutent à la
## sélection au lieu de la remplacer.
func _select_in_rect(a: Vector2, b: Vector2, add: bool = false) -> void:
	var rect := Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), (b - a).abs())
	var canvas: Transform2D = get_viewport().get_canvas_transform()
	if not add:
		_deselect_all()
	_select_building(null)
	for v: Human in _villagers:
		if v.can_be_picked() and rect.has_point(canvas * v.position):
			v.set_selected(true)
	# aucun personnage dans le rectangle : les bateaux (#223)
	if _selected_units.is_empty() and not add:
		marine.select_in_rect(rect, canvas)

# -------------------------------------------------------------------------------
# Logique d'action
# -------------------------------------------------------------------------------
## Ordre donné aux villageois sélectionnés (clic droit, ou tap au doigt) :
## récolter la ressource visée ; sur une souche ou une mine vide, aucun ordre ;
## sur un chantier, le bâtir (#53) ; sur un bâtiment abîmé, le réparer (#45) ;
## sur la Maison commune intacte, ceux qui portent quelque chose vont le
## déposer ; sur une ruine, aucun ordre ; ailleurs, déplacement.
func _handle_right_action(world_pos: Vector2) -> void:
	if marine.has_selection() and _selected_units.is_empty():
		marine.order(world_pos)
		return
	if _selected_units.is_empty():
		return
	if tutorial is StoryGuide:
		world_pos = (tutorial as StoryGuide).order_spot(world_pos)
		if (tutorial as StoryGuide).takes_order(world_pos):
			return
		if (tutorial as StoryGuide).goes_to_flag(world_pos):
			return
	# une tâche hors du métier (un chevalier sur un arbre) : ceux dont c'est
	# le métier obéissent, les autres attendent une confirmation (session de
	# test de la V1)
	var task: String = order_task_at(world_pos)
	if _none_able(world_pos, task):
		return
	var off: Array[Human] = off_class(_selected_units, task)
	if off.is_empty():
		_do_right_action(world_pos)
		return
	var keep: Array[Human] = _selected_units.duplicate()
	var on: Array[Human] = keep.filter(func(v: Human) -> bool: return not off.has(v))
	if not on.is_empty():
		_selected_units = on
		_do_right_action(world_pos)
		_selected_units = keep
	_ask_off_class(off, world_pos, task)

## L'intellectuel qu'on envoie bâtir, se battre ou forger le dit et ne bouge
## pas ; les autres de la sélection obéissent. Vrai si personne ne sait le
## faire : l'ordre s'arrête là, sauf s'il y a autre chose à faire sur place
## (se soigner à l'hôpital, déposer sa charge).
func _none_able(world_pos: Vector2, task: String) -> bool:
	var wanted: String = task
	var b: Building = _building_at(world_pos)
	if _hostile_unit_at(world_pos) != null or (b != null and not b.is_own() and not b.is_ruined()):
		wanted = "combattre"
	elif task == "" and b is Forge:
		wanted = "forger"
	var unable: Array[Human] = _selected_units.filter(func(v: Human) -> bool:
		return is_instance_valid(v) and wanted != "" and not v.can_do(wanted))
	if unable.is_empty():
		return false
	speak(unable[0], "refus_intellectuel")
	return unable.size() == _selected_units.size() and not (b is Hospital or b is Camp or b == _town_center)

## La tâche que donnerait un clic droit ici : « recolter », « construire »
## (bâtir ou réparer), ou "" (se déplacer, attaquer, déposer…).
func order_task_at(world_pos: Vector2) -> String:
	if _hostile_unit_at(world_pos) != null or marine.boat_at(world_pos) != null:
		return ""
	if _find_resource_at(world_pos) != null:
		return "recolter"
	var b: Building = _building_at(world_pos)
	if b is Farm and (b as Farm).is_fallow():
		return "recolter"
	if b == null or b.is_ruined() or _depleted_resource_at(world_pos) != null:
		return ""
	if b.needs_work() or (b.can_be_repaired() and b.health.is_wounded()):
		return "construire"
	return ""

## Ceux pour qui cette tâche n'est pas le métier (classes.cfg, clé taches).
func off_class(units: Array[Human], task: String) -> Array[Human]:
	var out: Array[Human] = []
	if task == "":
		return out
	for v: Human in units:
		# Ewen aide tout le monde (mode Histoire) : on ne lui demande pas
		if is_instance_valid(v) and v.class_id != "" and not v is Hero and v.can_do(task) \
				and not UnitStats.primary_tasks(v.class_id).has(task):
			out.append(v)
	return out

## Ce que fait la tâche, en mots : « couper du bois », « bâtir »…
func task_words(world_pos: Vector2, task: String) -> String:
	if task == "construire":
		var b: Building = _building_at(world_pos)
		return "bâtir" if b != null and b.needs_work() else "réparer"
	var res: ResourceNode = _find_resource_at(world_pos)
	if res == null or res.farm != null:
		return "moissonner"
	if res.berries:
		return "cueillir des baies"
	if res.fish:
		return "pêcher"
	if res.is_beached():
		return "ramasser les coquillages" if res.shells else "ramasser les poissons"
	return ["couper du bois", "miner de l'or", "dépecer le gibier", "tailler la pierre",
		"extraire le métal céleste"][res.resource_type]

var off_class_dialog: ConfirmationDialog = null
var _off_class_units: Array[Human] = []
var _off_class_pos: Vector2 = Vector2.ZERO

## La question : « Tugdual est chevalier : couper du bois n'est pas son
## métier… ». Oui : ils y vont ; non : rien ne change pour eux.
func _ask_off_class(units: Array[Human], world_pos: Vector2, task: String) -> void:
	_off_class_units = units
	_off_class_pos = world_pos
	if off_class_dialog == null:
		off_class_dialog = ConfirmationDialog.new()
		off_class_dialog.title = "Pas son métier"
		off_class_dialog.ok_button_text = "Oui, quand même"
		off_class_dialog.cancel_button_text = "Non"
		off_class_dialog.dialog_autowrap = true
		off_class_dialog.confirmed.connect(_confirm_off_class)
		$UILayer.add_child(off_class_dialog)
	off_class_dialog.dialog_text = Encyclopedia.french_spacing(off_class_text(units, task_words(world_pos, task)))
	off_class_dialog.popup_centered(Vector2i(460, 0))

func off_class_text(units: Array[Human], what: String) -> String:
	if units.size() == 1:
		var v: Human = units[0]
		return "%s est %s : %s n'est pas son métier, %s le fera moins bien. Lui en donner l'ordre quand même ?" % [
			v.get_display_name(), v.get_class_label().to_lower(), what, "elle" if v.is_female() else "il"]
	var counts: Dictionary = {}
	for v: Human in units:
		var label: String = str(v.stats.display_name if v.stats != null else v.class_id).to_lower()
		counts[label] = int(counts.get(label, 0)) + 1
	var parts: Array[String] = []
	for label: String in counts:
		var n: int = counts[label]
		parts.append("%d %s%s" % [n, label, "s" if n > 1 else ""])
	var who: String = parts[0] if parts.size() == 1 else ", ".join(parts.slice(0, parts.size() - 1)) + " et " + parts[-1]
	return "%s n'est pas le métier de %s : ils le feront moins bien. Leur en donner l'ordre quand même ?" % [
		what.substr(0, 1).to_upper() + what.substr(1), who]

func _confirm_off_class() -> void:
	var units: Array[Human] = _off_class_units.filter(func(v: Human) -> bool:
		return is_instance_valid(v) and not v.is_dead())
	_off_class_units = []
	if units.is_empty():
		return
	var keep: Array[Human] = _selected_units.duplicate()
	_selected_units = units
	_do_right_action(_off_class_pos)
	_selected_units = keep.filter(func(v: Human) -> bool: return is_instance_valid(v))
	# au doigt, l'ordre est parti : la sélection se vide (20/12)
	if _touch_mode:
		release_after_order(true)

func _do_right_action(world_pos: Vector2) -> void:
	# un ennemi visé : attaque (#39)
	var foe: Unit = _hostile_unit_at(world_pos)
	if foe != null:
		var attackers: Array[Human] = []
		for v: Human in _selected_units:
			if v.attack(foe):
				attackers.append(v)
		if not attackers.is_empty():
			foe.mark_as_target()
			_order_reply("ordre_attaque", attackers)
		return
	# un des bateaux du village (#223) : ils montent à bord
	var boat: Boat = marine.boat_at(world_pos, true)
	if boat != null:
		marine.order_board(boat, _selected_units.duplicate())
		return
	# de l'autre côté de la mer (#228) : personne n'y va à pied
	if not _selected_units.is_empty() and _selected_units.all(func(v: Human) -> bool: return v.is_cut_off(world_pos)):
		_refuse_island(world_pos)
		return
	var res: ResourceNode = _find_resource_at(world_pos)
	if res != null:
		var workers: Array[Human] = willing(_selected_units)
		if workers.is_empty():
			return
		# un banc au large (#224) : il faut une barque
		if res is Shoal and not (res as Shoal).in_reach_of_shore():
			notify(ToastStack.Category.REFUSAL, Marine.MSG_OFFSHORE)
			return
		for v: Human in workers:
			v.go_collect(res, _town_center.get_deposit_position())
		var reply: String = ["ordre_bois", "ordre_or", "ordre_nourriture", "ordre_pierre", "ordre_metal"][res.resource_type]
		if res.fish:
			reply = "ordre_peche"
			narrate("premiere_peche")
		elif res.is_beached():
			reply = "ordre_plage"
		_order_reply("ordre_moisson" if res.farm != null else ("ordre_baies" if res.berries else reply), workers)
		return
	# un champ en chaume : on le ressème, puis on le moissonne (#71)
	var fallow := _building_at(world_pos) as Farm
	if fallow != null and fallow.is_fallow():
		if reseed_farm(fallow):
			for v: Human in _selected_units:
				v.go_collect(fallow.field, _town_center.get_deposit_position())
			_order_reply("ordre_moisson", _selected_units)
		return
	if _depleted_resource_at(world_pos) != null:
		notify(ToastStack.Category.REFUSAL, MSG_DEPLETED)
		return
	var b: Building = _building_at(world_pos)
	# un bâtiment d'un autre camp (#80) : on l'attaque
	if b != null and not b.is_own() and not b.is_ruined():
		order_siege(b)
		return
	if b != null and b.is_ruined():
		notify(ToastStack.Category.REFUSAL, MSG_RUIN_NO_REPAIR)
		return
	# un chantier : on le bâtit (#53) ; des fondations à reprendre (#55)
	if b != null and b.needs_work():
		var builders: Array[Human] = []
		for v: Human in willing(_selected_units):
			if v.go_build(b):
				builders.append(v)
		if not builders.is_empty():
			_order_reply("ordre_construction", builders)
			return
	# l'hôpital (#119) : les blessés y vont se faire soigner ; les autres
	# le réparent s'il est abîmé, ou restent où ils sont
	if b is Hospital and (b as Hospital).is_open() and _any_wounded(_selected_units):
		order_hospital(b as Hospital)
		return
	# la bibliothèque (#85) : la sélection y entre pour chercher, si elle
	# n'est pas abîmée (sinon, on la répare d'abord)
	if b is Library and (b as Library).is_open() and b.is_own() and b.health.hp >= b.health.max_hp - 0.01:
		order_library(b as Library)
		return
	# la forge (#86) : les gens d'armes viennent s'équiper ; les
	# autres y entrent forger
	if b is Forge and (b as Forge).is_open() and b.is_own() and b.health.hp >= b.health.max_hp - 0.01:
		order_forge(b as Forge)
		return
	# l'observatoire (#78) : un astronome y entre
	if b is Observatory and (b as Observatory).is_open() and b.is_own() and b.health.hp >= b.health.max_hp - 0.01:
		order_observatory(b as Observatory)
		return
	# un bâtiment abîmé : on le répare (#45) ; ceux qui portent quelque
	# chose le déposent en arrivant à la Maison commune. Un bâtiment intact mais
	# usé ne s'entretient plus au clic droit : bouton « Entretenir » de sa
	# fiche (décision du PO, 16/12, #155).
	if b != null and b.can_be_repaired() and b.health.is_wounded():
		if refuse_care_without_materials(b):
			return
		var repairers: Array[Human] = []
		for v: Human in willing(_selected_units):
			if v.go_repair(b):
				repairers.append(v)
		if not repairers.is_empty():
			_order_reply("ordre_reparation" if b.health.is_wounded() else "ordre_entretien", repairers)
			return
	# un dépôt (Maison commune, camp #135) : ceux qui portent ce qu'il accepte y déposent
	if b != null and (b == _town_center or b is Camp):
		var others: Array[Human] = []
		var carriers: Array[Human] = []
		for v: Human in _selected_units:
			if b.accepts(v.get_carry_type()) and v.deposit_at(b.position, b):
				carriers.append(v)
			else:
				others.append(v)
		if not carriers.is_empty():
			if not others.is_empty():
				_handle_move(world_pos, others)
			_order_reply("ordre_depot", carriers)
			return
	var cave: Cave = _cave_at(world_pos)
	if cave != null:
		order_shelter(cave)
		return
	if _handle_move(world_pos):
		# un grand détour (#131) : ils le disent
		_order_reply("ordre_detour" if last_move_detour else ("ordre_loin" if last_move_far else "ordre_deplacement"),
			_selected_units)

## Tap au doigt (#120), la règle des RTS mobiles : taper un des siens le
## sélectionne, taper le reste donne l'ordre. Sur le personnage déjà
## sélectionné : désélection. Sur un bâtiment : l'ordre s'il a un sens
## (bâtir un chantier, réparer un bâtiment abîmé, déposer une charge au
## Maison commune), sinon il est sélectionné (décision du PO, 15/12). Un tap
## qui ne touche rien prend le personnage du joueur le plus proche, à
## TAP_RADIUS pixels de l'écran près.
##
## Fiche ouverte (proposition du PO, 20/12) : tant que la fiche est en entier,
## un tap sur la carte, même sur un personnage, la ferme (elle se réduit à sa
## ligne de titre, le menu « Construire » se cache) sans rien faire d'autre :
## la sélection reste. Le tap suivant donne l'ordre.
func _handle_tap(world_pos: Vector2) -> void:
	if _multi_select:
		_multi_tap(world_pos)
		return
	if _selected_units.is_empty():
		if not marine.handle_tap(world_pos):
			_handle_select(world_pos, true)
		return
	if sheet_open():
		fold_panels()
		return
	# le mode Histoire (#254) : ce que montre la flèche passe avant ceux qui
	# sont devant, et un bâtiment reçoit l'ordre au lieu d'être sélectionné
	if tutorial is StoryGuide and (tutorial as StoryGuide).sends_to(world_pos):
		_handle_right_action(world_pos)
		release_after_order()
		return
	# Tap sur un villageois sélectionné, s'il est l'objet de devant : désélection.
	var touched: Human = null
	for v: Human in _selected_units:
		if v.hit_test(world_pos) and (touched == null or v.position.y > touched.position.y):
			touched = v
	if touched != null and not _is_hidden_at(touched, world_pos):
		# d'autres des siens sous le doigt (une pile) : on passe au suivant,
		# sinon ceux de derrière ne seraient jamais touchables (#156)
		var stack: Array[Human] = _villagers_at(world_pos).filter(
			func(u: Human) -> bool: return not _is_hidden_at(u, world_pos))
		if _selected_units.size() == 1 and stack.size() > 1 and stack.has(touched):
			_select_unit(stack[(stack.find(touched) + 1) % stack.size()])
			_zoom_pick = _selected_units[0]
			return
		_deselect_all()
		return
	# un autre des siens, devant ce qu'on touche : il remplace la sélection
	var own: Human = _own_unit_at(world_pos)
	var foe: Unit = _hostile_unit_at(world_pos)
	if own != null and (foe == null or own.position.y >= foe.position.y):
		_select_unit(own)
		_zoom_pick = own
		return
	if foe == null and marine.boat_at(world_pos) == null and _find_resource_at(world_pos) == null \
			and _depleted_resource_at(world_pos) == null:
		var b: Building = _building_at(world_pos)
		if b != null:
			if not tap_order_makes_sense(b):
				_deselect_all()
				_select_building(b)
				return
		elif _cave_at(world_pos) == null:
			var near: Human = _nearest_own_unit(world_pos)
			if near != null:
				_select_unit(near)
				_zoom_pick = near
				return
	_handle_right_action(world_pos)
	release_after_order()

## Au doigt, l'ordre est donné : la sélection se vide, pour avoir les mains
## libres (parcourir la carte, toucher un bâtiment) ; l'anneau de chacun
## s'efface doucement pour confirmer l'ordre (proposition du PO, 20/12).
## Si une question attend sa réponse (« pas son métier »), la sélection
## reste (answered : la réponse vient d'être donnée).
func release_after_order(answered: bool = false) -> void:
	if not answered and off_class_dialog != null and off_class_dialog.visible:
		fold_panels()
		return
	var ordered: Array[Human] = _selected_units.duplicate()
	_deselect_all()
	for v: Human in ordered:
		if is_instance_valid(v):
			v.fade_order_ring()

## Fiche réduite (#159) : la fiche se réduit à sa ligne de titre et le menu
## « Construire » se cache, pour dégager l'écran. Au doigt, c'est le premier
## tap sur la carte quand la fiche est ouverte (20/12). Le bouton ▸ de la fiche les déroule ; une autre
## sélection les montre en entier.
var _collapsed_for: Array[Human] = []

## La fiche de la sélection s'affiche en entier : un tap sur la carte la
## fermera d'abord (20/12).
func sheet_open() -> bool:
	# (une nouvelle sélection s'affiche en entier, même avant que la fiche se redessine)
	return not _selected_units.is_empty() and not (_selection_panel.collapsed and _selected_units == _collapsed_for)

func fold_panels() -> void:
	if _selected_units.is_empty() or _multi_select:
		return
	_collapsed_for = _selected_units.duplicate()
	_selection_panel.collapsed = true
	_layout_left_panels()

# -------------------------------------------------------------------------------
# Multi-sélection (#121)
# -------------------------------------------------------------------------------
## Appui long sur un personnage : ouvre le mode « Multi-sélection », avec ce
## personnage (ou toute la pile sous le doigt) déjà choisi. Faux s'il n'y a
## personne : l'appui long compte alors comme un tap.
func start_multi_select(world_pos: Vector2) -> bool:
	var stack: Array[Human] = _villagers_at(world_pos)
	if stack.is_empty() and _building_at(world_pos) == null:
		var near: Human = _nearest_own_unit(world_pos)
		if near != null:
			stack.append(near)
	if stack.is_empty():
		return false
	_deselect_all()
	_select_building(null)
	for v: Human in stack:
		v.set_selected(true)
	_multi_select = true
	_multi_bar.visible = true
	_refresh_multi_bar()
	Input.vibrate_handheld(MULTI_VIBRATE_MS)
	return true

func is_multi_selecting() -> bool:
	return _multi_select

## Dans le mode : un tap sur un personnage l'ajoute ou le retire ; ailleurs,
## rien (glisser déplace toujours la caméra, pincer zoome).
func _multi_tap(world_pos: Vector2) -> void:
	var v: Human = _own_unit_at(world_pos)
	if v == null and _building_at(world_pos) == null:
		v = _nearest_own_unit(world_pos)
	if v != null:
		_toggle_unit(v)

## Ctrl+clic sur un personnage (#121) : il entre dans la sélection, ou en
## sort s'il y était. Faux si le clic ne touche personne.
func toggle_unit_at(world_pos: Vector2) -> bool:
	var stack: Array[Human] = _villagers_at(world_pos)
	if stack.is_empty():
		return false
	_toggle_unit(stack[0])
	return true

func _toggle_unit(v: Human) -> void:
	if _selected_units.has(v):
		v.set_selected(false)
		_selected_units.erase(v)
	else:
		_select_building(null)
		v.set_selected(true)
	_refresh_multi_bar()

## Tous à l'écran : les personnages visibles s'ajoutent au groupe.
func multi_select_all_visible() -> void:
	var view: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	for v: Human in _villagers:
		if v.can_be_picked() and view.has_point(v.position) and not _selected_units.has(v):
			v.set_selected(true)
	_refresh_multi_bar()

## OK : le mode se ferme, la sélection reste, sa fiche et le menu
## « Construire » ouverts ; comme pour un seul (20/12), un tap sur la carte
## ferme la fiche, le suivant donne l'ordre à tout le groupe. ✕ (cancel) : le mode se ferme et tout est désélectionné.
func end_multi_select(keep: bool = true) -> void:
	_multi_select = false
	_multi_bar.visible = false
	if not keep:
		_deselect_all()

func _refresh_multi_bar() -> void:
	if _multi_bar != null and _multi_select:
		_multi_bar.set_count(_selected_units.size())
		var view: Vector2 = get_viewport().get_visible_rect().size
		_multi_bar.position = Vector2((view.x - _multi_bar.size.x) / 2.0, 52.0)

func _build_multi_bar() -> void:
	_multi_bar = MultiSelectBar.new()
	$UILayer.add_child(_multi_bar)
	_multi_bar.all_requested.connect(multi_select_all_visible)
	_multi_bar.ok_requested.connect(end_multi_select.bind(true))
	_multi_bar.cancel_requested.connect(end_multi_select.bind(false))

## Vrai si un tap sur ce bâtiment donne un ordre à la sélection (#120) :
## un chantier ou des fondations à reprendre, un bâtiment blessé, un dépôt
## quand l'un d'eux porte ce qu'il accepte. L'entretien se lance depuis la
## fiche du bâtiment (#155).
func tap_order_makes_sense(b: Building) -> bool:
	if b.is_ruined():
		return false
	# un bâtiment ennemi (#80) : le tap l'attaque
	if not b.is_own():
		return not _selected_units.is_empty()
	if b.needs_work() or (b.built and b.health.is_wounded()):
		return true
	if b is Farm and (b as Farm).is_fallow():
		return true
	if b == _town_center or b is Camp:
		for v: Human in _selected_units:
			if v.get_carry_amount() > 0 and b.accepts(v.get_carry_type()):
				return true
	return false

## Le personnage du joueur touché, le plus en avant, s'il n'est pas caché par
## une ressource ou un bâtiment à cet endroit.
func _own_unit_at(world_pos: Vector2) -> Human:
	for v: Human in _villagers_at(world_pos):
		if not _is_hidden_at(v, world_pos):
			return v
	return null

## Le personnage du joueur le plus proche du point, à TAP_RADIUS pixels de
## l'écran au plus de son dessin (#120), ou null.
func _nearest_own_unit(world_pos: Vector2) -> Human:
	var radius: float = TAP_RADIUS / maxf(0.01, get_viewport().get_canvas_transform().get_scale().x)
	var picked: Human = null
	var best: float = radius
	for v: Human in _villagers:
		if not v.can_be_picked():
			continue
		var rect: Rect2 = Rect2(v.position + v.hit_rect.position, v.hit_rect.size)
		var closest := Vector2(clampf(world_pos.x, rect.position.x, rect.end.x),
			clampf(world_pos.y, rect.position.y, rect.end.y))
		var d: float = closest.distance_to(world_pos)
		if d <= best and not _is_hidden_at(v, closest):
			best = d
			picked = v
	return picked

## Ce personnage seul devient la sélection ; il dit comment il va (#83).
func _select_unit(v: Human) -> void:
	_deselect_all()
	_select_building(null)
	v.set_selected(true)
	speak(v, "etat", {}, v.how_i_feel())

## Vrai si une ressource ou un bâtiment est dessiné devant le villageois à
## cet endroit : le tap vise alors cet objet, pas le villageois. Un arbre ou
## un bâtiment devenu transparent pour montrer un des siens (#128) ne cache
## plus rien : le tap prend le personnage qu'on voit au travers (#141).
func _is_hidden_at(v: Human, world_pos: Vector2) -> bool:
	for node: ResourceNode in resources_in(Rect2(world_pos + PICK_ZONE.position, PICK_ZONE.size)):
		if is_instance_valid(node) and node.farm == null and node.position.y > v.position.y \
				and node.contains_point(world_pos) and not is_see_through(node._sprite):
			return true
	return _cover_y(world_pos) > v.position.y

## Sélection au clic : l'objet le plus en avant à l'écran sous le point
## (villageois ou Maison commune) ; un clic dans le vide désélectionne tout.
## Un nouveau clic au même endroit passe au villageois suivant de la pile.
## Au doigt (tolerant), un tap qui ne touche personne prend le personnage le
## plus proche, à TAP_RADIUS pixels près (#120).
func _handle_select(world_pos: Vector2, tolerant: bool = false) -> void:
	var stack: Array[Human] = _villagers_at(world_pos)
	var boat: Boat = marine.boat_at(world_pos) if stack.is_empty() else null
	if boat != null:
		marine.select([boat])
		return
	if stack.is_empty() and tolerant and _building_at(world_pos) == null and _cave_at(world_pos) == null:
		var near: Human = _nearest_own_unit(world_pos)
		if near != null:
			stack.append(near)
	var picked: Human = null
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
		_zoom_pick = picked
		# un clic sur lui : il dit comment il va (#83)
		speak(picked, "etat", {}, picked.how_i_feel())
		return
	var b: Building = _building_at(world_pos)
	if b == null and _cave_at(world_pos) != null:
		select_cave(_cave_at(world_pos))
		return
	_select_building(b)

## Personnage hostile au joueur sous le point, le plus en avant ; ceux que
## la Maison commune cache à cet endroit sont exclus.
func _hostile_unit_at(world_pos: Vector2) -> Unit:
	var hidden_below: float = _cover_y(world_pos)
	var picked: Unit = null
	var touch: float = TOUCH_MIN_PX / maxf(0.01, get_viewport().get_canvas_transform().get_scale().x)
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		var u := node as Unit
		if u == null or u.faction == Unit.Faction.PLAYER or not u.is_targetable():
			continue
		var hit: bool = u.touch_test(world_pos, touch) if _touch_mode else u.touch_test(world_pos, _mouse_min())
		if hit and u.position.y > hidden_below \
				and (picked == null or u.position.y > picked.position.y):
			picked = u
	return picked

## Le carré de clic minimal à la souris (#166), en pixels du monde.
func _mouse_min() -> float:
	return MOUSE_MIN_PX / maxf(0.01, get_viewport().get_canvas_transform().get_scale().x)

## Villageois visibles sous le point, du plus en avant au plus en arrière.
## Ceux que la Maison commune cache à cet endroit sont exclus.
func _villagers_at(world_pos: Vector2) -> Array[Human]:
	var hidden_below: float = _cover_y(world_pos)
	var stack: Array[Human] = []
	var mouse: float = 0.0 if _touch_mode else _mouse_min()
	for v: Human in _villagers:
		var hit: bool = v.touch_test(world_pos, mouse) if mouse > 0.0 else v.hit_test(world_pos)
		if hit and v.position.y > hidden_below:
			stack.append(v)
	stack.sort_custom(func(a: Human, b: Human) -> bool: return a.position.y > b.position.y)
	return stack

## Double-clic sur un personnage : sélectionne les personnages de la même
## classe (villageois, soldats, artisans…) visibles à l'écran, au zoom du
## moment ; rien hors de la vue, ni à l'abri. Faux si le double-clic ne touche
## aucun des siens (retour de la session de test V1).
func _select_all_visible_from(world_pos: Vector2) -> bool:
	var hit: Array[Human] = _villagers_at(world_pos)
	if hit.is_empty():
		return false
	var kind: String = hit[0].class_id
	var view: Rect2 = view_rect()
	_deselect_all()
	for v: Human in _villagers:
		if v.class_id == kind and v.visible and v.can_be_picked() and view.has_point(v.position):
			v.set_selected(true)
	return true

func _refuse_island(at: Vector2) -> void:
	notify(ToastStack.Category.REFUSAL, MSG_ISLAND, at)
	narrate("ilot_a_pied")

## Déplacement de groupe vers la tuile visée (par défaut : la sélection).
## Renvoie faux si l'ordre est ignoré (hors de la carte).
func _handle_move(world_pos: Vector2, units: Array[Human] = _selected_units) -> bool:
	if units.is_empty():
		return false
	var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(world_pos))
	if not IsoUtils.in_bounds(tile, Vector2i(MAP_W, MAP_H)):
		return false
	var base: Vector2 = _tile_to_screen(tile.x, tile.y)
	# un seul chemin pour le groupe (#131), du milieu du groupe à la tuile
	# visée ; chacun rejoint ensuite sa place dans la formation
	var middle: Vector2 = Vector2.ZERO
	for u: Human in units:
		middle += u.position
	middle /= units.size()
	var shared: PackedVector2Array = path_grid.find_path(middle, base) if path_grid != null else PackedVector2Array()
	last_move_detour = false
	last_move_far = false
	if path_grid != null and path_grid.last_failed:
		# passage bouché (une clairière fermée par la forêt) : on n'y va pas
		if path_grid.sundered(middle, base):
			_refuse_island(base)
			return false
		notify(ToastStack.Category.REFUSAL, MSG_NO_PATH, base)
		narrate("chemin_bloque")
		return false
	var straight: float = Echelle.ground_distance(middle, base)
	last_move_far = straight >= FAR_ORDER_METRES
	if not shared.is_empty():
		last_move_detour = straight > DETOUR_MIN_METRES \
			and PathGrid.length_metres(middle, shared) > straight * DETOUR_RATIO
	var places: Array[Vector2] = _arrival_places(base, units, middle)
	for i in range(units.size()):
		units[i].order_move(places[i])
		if not shared.is_empty():
			units[i].follow_path(shared, places[i])
	return true

## Places d'arrivée d'un ordre de groupe : celles de GROUP_OFFSETS, puis un
## quadrillage d'un corps de pas, en évitant les personnages déjà arrêtés à
## cet endroit (hors du groupe) et l'emprise de la Maison commune. Toutes du
## même côté d'une digue : celui du point visé (visée elle-même : `from`).
func _arrival_places(base: Vector2, units: Array[Human], from: Vector2) -> Array[Vector2]:
	var side: Vector2 = PathGrid.cell_space(base)
	if path_grid != null and path_grid.is_wall_at(base):
		var c: Vector2i = path_grid.nearest_free(PathGrid.cell_of(base), PathGrid.SNAP_RADIUS, PathGrid.cell_space(from))
		if c.x >= 0:
			side = Vector2(c) + Vector2(0.5, 0.5)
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
		# jamais sur un arbre ou un rocher (#131)
		var ok: bool = path_grid == null or (not path_grid.is_blocked_at(p)
			and path_grid.wall_between(side, PathGrid.cell_space(p)) == null)
		for b: Building in _buildings:
			if Villager._diamond_norm(p - b.position, b.get_footprint_half() + Villager.BODY_HALF) < 1.0:
				ok = false
		for v: Human in _villagers:
			if ok and not units.has(v) and v.is_settled() \
					and Villager._diamond_norm(p - v.position, Villager.PERSONAL_SPACE) < 1.0:
				ok = false
		(free if ok else taken).append(p)
	free.append_array(taken)  # en dernier recours, des places occupées
	return free.slice(0, units.size())

## Ressource exploitable sous le point, la plus en avant à l'écran. Une
## ressource cachée derrière la Maison commune à cet endroit n'est pas visée.
func _find_resource_at(world_pos: Vector2) -> ResourceNode:
	var picked: ResourceNode = null
	# d'abord les petites ressources sous le point (buisson, rocher, carcasse,
	# champ) : depuis #126, la cime d'un grand arbre les couvre
	var near: Array[ResourceNode] = resources_in(Rect2(world_pos + PICK_ZONE.position, PICK_ZONE.size))
	for node: ResourceNode in near:
		if is_instance_valid(node) and not node.is_tree() and node.contains_point(world_pos) \
				and (picked == null or node.position.y > picked.position.y):
			picked = node
	if picked == null:
		for node: ResourceNode in near:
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

## Transparence (#128) : toutes les SEE_THROUGH_EVERY secondes, cherche les
## arbres et les bâtiments dessinés devant un des siens ; chaque image, leur
## opacité glisse vers SEE_THROUGH_ALPHA, ou revient à 1.
func _update_see_through(delta: float) -> void:
	# la vitrine n'a pas de personnage à suivre : les dessins restent pleins
	if showcase:
		return
	_see_through_timer -= delta
	if _see_through_timer <= 0.0:
		_see_through_timer = SEE_THROUGH_EVERY
		_covers = find_covers()
		for sprite: Variant in _covers:
			_fading[sprite] = true
		_update_silhouettes()
	for sprite: Variant in _fading.keys():
		if not is_instance_valid(sprite):
			_fading.erase(sprite)
			continue
		var s2d := sprite as Sprite2D
		var target: float = SEE_THROUGH_ALPHA if _covers.has(sprite) else 1.0
		s2d.modulate.a = move_toward(s2d.modulate.a, target, SEE_THROUGH_FADE * delta)
		if is_equal_approx(s2d.modulate.a, 1.0) and not _covers.has(sprite):
			_fading.erase(sprite)

## Les personnages cachés en ce moment par un arbre ou un bâtiment
## (#168) : ils ont leur silhouette, bleue pour les siens, rouge pour
## l'ennemi.
var _hidden_humans: Dictionary = {}

func _update_silhouettes() -> void:
	for h: Variant in _hidden_humans.keys():
		if is_instance_valid(h) and not _covered_now.has(h):
			(h as Human).set_silhouette(false)
	for h: Human in _covered_now:
		if is_instance_valid(h):
			h.set_silhouette(true, LodLayer.COLOR_OWN if h.faction == Unit.Faction.PLAYER else LodLayer.COLOR_HOSTILE)
	_hidden_humans = _covered_now.duplicate()

## Rempli par find_covers() : les personnages qu'un dessin cache.
var _covered_now: Dictionary = {}

## Les dessins (arbres, bâtiments) qui cachent en ce moment un des
## personnages du joueur.
## Où peut se tenir le pied d'un arbre qui cache un personnage : devant lui
## (plus bas à l'écran), à moins d'une cime de distance (#130).
const COVER_ZONE: Rect2 = Rect2(-320.0, 0.0, 640.0, 760.0)
## Où peut se tenir le pied d'une ressource dessinée sur un point de
## l'écran : un peu au-dessus, ou plus bas (sa cime monte jusqu'au point).
const PICK_ZONE: Rect2 = Rect2(-320.0, -80.0, 640.0, 840.0)

## Les ressources dont le pied est dans ce rectangle de l'écran (index
## spatial, #130).
func resources_in(rect: Rect2) -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	if ResourceNode.index == null:
		out.assign(_resource_nodes)
		return out
	for obj: Variant in ResourceNode.index.in_rect(rect):
		if is_instance_valid(obj) and rect.has_point((obj as Node2D).position):
			out.append(obj as ResourceNode)
	return out

## Le rectangle du monde que montre la caméra, agrandi de `margin` pixels
## d'écran de chaque côté.
func view_rect(margin: float = 0.0) -> Rect2:
	var size: Vector2 = get_viewport_rect().size / _camera.zoom
	var m: Vector2 = Vector2(margin, margin) / _camera.zoom
	return Rect2(_camera.position - size * 0.5 - m, size + m * 2.0)

## Les bâtiments qui peuvent cacher quelqu'un, avec le rectangle qu'ils
## couvrent, rangés par colonnes de COVER_COLUMN pixels : chaque personnage ne
## regarde que ceux de sa colonne (22/12 : une grande ville ralentissait tout).
const COVER_COLUMN: float = 256.0

func _covering_buildings() -> Dictionary:
	var out: Dictionary = {}
	for node: Node in get_tree().get_nodes_in_group(Building.GROUP):
		var b := node as Building
		if b == null or not b.visible or not b.built or b.is_walkable() or b._sprite == null:
			continue
		var r: Rect2 = b.hit_bounds()
		r.position += b.global_position
		for column in range(floori(r.position.x / COVER_COLUMN), floori(r.end.x / COVER_COLUMN) + 1):
			(out.get_or_add(column, []) as Array).append([b, r])
	return out

## Les arbres qui peuvent cacher quelqu'un dans ce carré de COVER_COLUMN pixels
## de côté : l'arbre, le rectangle qu'il couvre, la hauteur de son pied. Les
## arbres ne bougent pas : la liste sert tant qu'aucun n'est apparu ni parti.
var _woods: Dictionary = {}
var _woods_version: int = -1

func _covering_trees(block: Vector2i) -> Array:
	if _woods_version != ResourceNode.index.version:
		_woods_version = ResourceNode.index.version
		_woods.clear()
	if _woods.has(block):
		return _woods[block]
	var ground := Rect2(Vector2(block) * COVER_COLUMN, Vector2(COVER_COLUMN, COVER_COLUMN))
	var out: Array = []
	for n: ResourceNode in resources_in(Rect2(ground.position + COVER_ZONE.position, ground.size + COVER_ZONE.size)):
		if not n.is_tree():
			continue
		var r: Rect2 = n.tree_bounds()
		r.position += n.position
		# les points regardés sont au-dessus des pieds, jamais à plus d'une taille
		if r.intersects(ground.grow_side(SIDE_TOP, 64.0)):
			out.append([n, r, n.position.y])
	_woods[block] = out
	return out

func find_covers() -> Dictionary:
	var out: Dictionary = {}
	_covered_now.clear()
	# les siens, et les ennemis : un pillard derrière un bâtiment reste visible (recette du sprint 16)
	var watched: Array[Human] = _villagers + _foes
	# la sorcière, au milieu de sa forêt (#183)
	if forest_witch != null and forest_witch.is_present():
		watched.append(forest_witch.witch)
	var standing: Dictionary = _covering_buildings()
	for h: Human in watched:
		if not is_instance_valid(h) or h.is_dead() or not h.visible:
			continue
		var covered: bool = false
		# seuls les arbres plantés juste devant lui peuvent le cacher (#130)
		var block := Vector2i((h.position / COVER_COLUMN).floor())
		for item: Array in _covering_trees(block):
			var n: ResourceNode = item[0]
			var bounds: Rect2 = item[1]
			if item[2] <= h.position.y or n.is_depleted() or n._sprite == null or (covered and out.has(n._sprite)):
				continue
			for probe: Vector2 in SEE_THROUGH_PROBES:
				if bounds.has_point(h.position + probe) \
						and Geometry2D.is_point_in_polygon(h.position + probe - n.position, n.get_hit_shape()):
					out[n._sprite] = true
					covered = true
					break
		for item: Array in standing.get(floori(h.position.x / COVER_COLUMN), []):
			var b: Building = item[0]
			var bounds: Rect2 = item[1]
			if b.position.y <= h.position.y or (covered and out.has(b._sprite)):
				continue
			# à l'abri dans une ruine, il est dessiné devant elle : elle ne le cache pas (21/12)
			if h.is_in_ruin() and h.shelter_building() == b:
				continue
			for probe: Vector2 in SEE_THROUGH_PROBES:
				if bounds.has_point(h.position + probe) and b.contains_point(h.position + probe):
					out[b._sprite] = true
					covered = true
					break
		if covered:
			_covered_now[h] = true
	# la hutte de la sorcière, au milieu de sa forêt (#183) : les arbres
	# devant elle s'effacent, pour qu'on la voie et qu'on puisse la casser
	var hut: WitchHut = forest_witch.hut if forest_witch != null else null
	if hut != null and is_instance_valid(hut) and not hut.is_ruined():
		for n: ResourceNode in resources_in(Rect2(hut.position + COVER_ZONE.position, COVER_ZONE.size)):
			if not n.is_tree() or n.is_depleted() or n._sprite == null \
					or n.position.y <= hut.position.y:
				continue
			for probe: Vector2 in HUT_PROBES:
				if Geometry2D.is_point_in_polygon(hut.position + probe - n.position, n.get_hit_shape()):
					out[n._sprite] = true
					break
	return out

## Points du dessin de la hutte de la sorcière, depuis le centre de son
## emprise : un arbre devant l'un d'eux s'efface.
const HUT_PROBES: Array[Vector2] = [Vector2(0.0, -110.0), Vector2(-70.0, -40.0), Vector2(70.0, -40.0),
	Vector2(0.0, -20.0), Vector2(-40.0, -80.0), Vector2(40.0, -80.0)]

## Vrai si ce dessin s'efface en ce moment pour montrer un des siens.
func is_see_through(sprite: Sprite2D) -> bool:
	return _covers.has(sprite)

## Profondeur du bâtiment opaque le plus en avant sous le point (-INF s'il
## n'y en a pas) : ce qui est dessiné derrière lui, à cet endroit, est caché.
## Un bâtiment transparent (#128) laisse voir, et donc toucher, ce qui est
## derrière lui (#141) ; taper à côté des personnages le sélectionne toujours.
func _cover_y(world_pos: Vector2) -> float:
	var depth: float = -INF
	for b: Building in _buildings:
		# un champ est plat : il ne cache personne (25/12)
		if is_instance_valid(b) and not b.is_walkable() and b.position.y > depth and b.contains_point(world_pos) \
				and not is_see_through(b._sprite):
			depth = b.position.y
	return depth

# -------------------------------------------------------------------------------
# Coordonnées
# -------------------------------------------------------------------------------
func _tile_to_screen(tx: int, ty: int) -> Vector2:
	return IsoUtils.tile_to_screen(float(tx), float(ty))

func _screen_to_world(viewport_pos: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * viewport_pos

# -------------------------------------------------------------------------------
# L'humeur change le jeu (#88)
# -------------------------------------------------------------------------------
const MOOD_INTERVAL: float = 5.0
## Ce qui mécontente, en mots (le refus, la grève, le départ).
const GRIEVANCE_TEXT: Dictionary = {
	"faim": "la faim", "epuisement": "l'épuisement", "froid": "le froid", "maladie": "la maladie",
	"surmenage": "le surmenage", "douleur": "les blessures", "peur": "la peur", "deuil": "le deuil",
	"amadoue": "les paroles de la sorcière", "fausse_alerte": "les fausses alertes",
	"impots_lourds": "les impôts",
}
## Le remède, pour le narrateur de la grève.
const GRIEVANCE_CURE: Dictionary = {
	"faim": "nourrissez le village", "epuisement": "laissez-les se reposer", "froid": "bâtissez des maisons près du travail",
	"maladie": "laissez-les se soigner au repos", "surmenage": "accordez des pauses", "douleur": "laissez-les guérir",
	"peur": "éloignez le danger", "deuil": "laissez passer le chagrin",
	"amadoue": "chassez la sorcière ou cassez sa hutte", "fausse_alerte": "laissez passer la colère",
	"impots_lourds": "baissez les impôts, dans la fiche du marché",
}
var _mood_timer: float = 0.0
var _strikers: Array[Human] = []
var _last_party: Dictionary = {}
var _mood_rng := RandomNumberGenerator.new()

## Vrai pendant une grève.
func is_on_strike() -> bool:
	return not _strikers.is_empty()

func strikers() -> Array[Human]:
	return _strikers

## L'humeur moyenne du village (0 à 100), 70 s'il n'y a personne.
func village_mood() -> float:
	var total: float = 0.0
	var n: int = 0
	for v: Human in _villagers:
		if is_instance_valid(v) and not v.is_dead():
			total += v.mood.value()
			n += 1
	return total / float(n) if n > 0 else Mood.BASE

## Le refus (#88, scénario 3) et la grève (scénario 4) : ceux qui
## acceptent un ordre pénible. Les autres le disent.
func willing(units: Array[Human]) -> Array[Human]:
	var out: Array[Human] = []
	for v: Human in units:
		if refuses(v):
			_say_refusal(v)
		else:
			out.append(v)
	return out

## Refuse-t-il un ordre pénible ? En grève : toujours ; très mécontent : une
## fois sur deux.
func refuses(v: Human) -> bool:
	if _strikers.has(v):
		return true
	if v.mood.value() < LifeRules.num("humeur", "refus_sous", 20.0):
		return _mood_rng.randf() < LifeRules.num("humeur", "refus_chance", 0.5)
	# amadoué par la sorcière (#183) : d'autant plus qu'elle le tient
	if v.is_charmed():
		return _mood_rng.randf() < v.charm * ForestWitch.num("emprise", "desobeissance", 0.5)
	return false

func _say_refusal(v: Human) -> void:
	var cause: String = "greve" if _strikers.has(v) else v.mood.main_grievance()
	if cause != "greve" and v.is_charmed() and v.mood.value() >= LifeRules.num("humeur", "refus_sous", 20.0):
		cause = "amadoue"
	var vars: Dictionary = v.name_vars()
	vars["camarade"] = v.mood.about("deuil")
	var text: String = str(Recits.value("bulles.refus", cause, ""))
	if text == "":
		text = str(Recits.value("bulles.refus", "autre", "Pas question !"))
	speak(v, "refus", vars, text.format(vars))
	narrate("refus", {"cause": GRIEVANCE_TEXT.get(cause, "la grève" if cause == "greve" else "le découragement")}, v)

## Toutes les 5 secondes : la contagion, la grève, les départs.
func _update_village_mood(delta: float) -> void:
	_mood_timer -= delta
	if _mood_timer > 0.0:
		return
	_mood_timer = MOOD_INTERVAL
	spread_moods()
	check_strike()
	check_departures()
	_update_mood_face()

## La contagion (#88, scénario 8) : l'humeur de chacun se rapproche de celle
## de ses voisins.
func spread_moods() -> void:
	var reach: float = LifeRules.num("humeur", "contagion_tuiles", 3.0)
	var part: float = LifeRules.num("humeur", "contagion_part", 0.2)
	var cap: float = LifeRules.num("humeur", "contagion_max", 15.0)
	var own: Dictionary = {}
	for v: Human in _villagers:
		own[v] = v.mood.own_value()
	for v: Human in _villagers:
		var total: float = 0.0
		var n: int = 0
		for w: Human in _villagers:
			if w != v and Boar.tile_distance(v.position, w.position) <= reach:
				total += float(own[w])
				n += 1
		v.mood.contagion = clampf((total / float(n) - float(own[v])) * part, -cap, cap) if n > 0 else 0.0

## La grève (#88, scénario 4).
func check_strike() -> void:
	var alive: Array[Human] = []
	var unhappy: Array[Human] = []
	for v: Human in _villagers:
		if is_instance_valid(v) and not v.is_dead():
			alive.append(v)
			if v.is_unhappy():
				unhappy.append(v)
	if alive.is_empty():
		return
	var share: float = float(unhappy.size()) / float(alive.size())
	if _strikers.is_empty():
		if share >= LifeRules.num("humeur", "greve_part", 0.5) and unhappy.size() >= int(LifeRules.num("humeur", "greve_min", 3.0)):
			_start_strike(unhappy)
	elif share < LifeRules.num("humeur", "greve_fin", 0.3):
		_end_strike()

func _start_strike(unhappy: Array[Human]) -> void:
	_strikers = unhappy.duplicate()
	var causes: Dictionary = {}
	for v: Human in _strikers:
		var c: String = v.mood.main_grievance()
		causes[c] = int(causes.get(c, 0)) + 1
		if v.current_activity() != Life.REST:
			v.stop()
	var cause: String = ""
	for c: String in causes:
		if cause == "" or int(causes[c]) > int(causes[cause]):
			cause = c
	notify(ToastStack.Category.ALERT, "Grève : %d personnages arrêtent le travail (%s)" % [_strikers.size(),
		GRIEVANCE_TEXT.get(cause, "mécontentement")])
	narrate("greve", {"nombre": _strikers.size(), "cause": GRIEVANCE_TEXT.get(cause, "le mécontentement"),
		"remede": GRIEVANCE_CURE.get(cause, "réglez ce qui les mécontente")})
	for v: Human in _strikers:
		if speak(v, "greve") != null:
			break

func _end_strike() -> void:
	_strikers.clear()
	notify(ToastStack.Category.PRODUCTION, "Fin de la grève : le village reprend le travail")
	narrate("greve_fin")

## Le départ (#88, scénario 5) : mécontent depuis un mois, il s'en va.
func check_departures() -> void:
	var limit: float = LifeRules.num("humeur", "depart_mois", 1.0) * Life.month_seconds()
	for v: Human in _villagers.duplicate():
		if is_instance_valid(v) and not v.is_dead() and v.mood.unhappy_time >= limit:
			retire(v, false, true)

## La fête (#88, scénario 6) : après une grande réussite, l'humeur est au
## plus haut pendant un temps.
func celebrate_village(reason: String) -> void:
	if _villagers.is_empty():
		return
	# la ville brûle, dans l'histoire : pas de fête cette nuit-là (#269)
	var tale: StoryGuide = tutorial as StoryGuide
	if tale != null and tale.active and tale.quest != null and not tale.quest.is_festive():
		return
	# pas plus d'une fête par mois pour la même raison (une ferme moissonnée
	# toutes les quelques minutes ne fait pas une fête permanente)
	if _clock - float(_last_party.get(reason, -INF)) < Life.month_seconds():
		return
	_last_party[reason] = _clock
	for v: Human in _villagers:
		v.mood.feel("fete")
	notify(ToastStack.Category.PRODUCTION, "Le village fait la fête : %s" % reason)
	narrate("fete", {"raison": reason, "duree": roundi(Mood.duration("fete"))})
	var voices: Array[Human] = _villagers.duplicate()
	voices.shuffle()
	for v: Human in voices:
		if speak(v, "fete") != null:
			break

## Le visage du village dans le bandeau du haut (#88).
var _mood_face: MoodFace = null

func _update_mood_face() -> void:
	if _mood_face == null:
		return
	var m: float = village_mood()
	_mood_face.level = Mood.Level.CONTENT if m >= Mood.CONTENT_MIN else (Mood.Level.NEUTRAL if m >= Mood.UNHAPPY_BELOW else Mood.Level.UNHAPPY)
	_mood_face.tooltip_text = "Humeur du village : %d / 100%s" % [roundi(m), " · grève !" if is_on_strike() else ""]

# -------------------------------------------------------------------------------
# Le but de la partie (#79, #145)
# -------------------------------------------------------------------------------
const MODE_SURVIVAL: String = "survie"
const MODE_PEACEFUL: String = "paisible"
## Sans but ni fin (les tests) : ni vagues, ni objectif.
const MODE_FREE: String = "libre"
## Le tutoriel « Apprendre à jouer » (#149), lancé depuis l'écran titre.
const MODE_TUTORIAL: String = "tutoriel"
## Le camp ennemi à détruire (#80).
const MODE_CONQUEST: String = "conquete"
## Le bac à sable des cataclysmes (demande du PO du 20/12) : ni ennemis ni
## objectif ; on déclenche soi-même un cataclysme à la fois.
const MODE_CATACLYSM: String = "cataclysme"
## La démonstration : une ville déjà bâtie, puis des missions (22/12).
const MODE_STORY: String = "histoire"
const MODE_NAMES: Dictionary = {"histoire": "Histoire", "survie": "Survie", "paisible": "Village paisible", "libre": "Libre",
	"tutoriel": "Apprendre à jouer", "conquete": "Conquête", "cataclysme": "Cataclysme"}
## Le mode de la partie ; vide : celui choisi à l'écran titre (Settings).
var mode: String = ""
## La difficulté du mode Survie ; vide : celle de l'écran titre.
var difficulty: String = ""
## Les vagues d'attaque du mode Survie (#79).
var raids: Raids = null
var game_over: bool = false
var victory: bool = false
var _end_screen: EndScreen = null
## L'objectif, en haut au centre de l'écran, avec sa progression.
var _goal_label: Label = null
const GOAL_REFRESH: float = 0.25
## Largeur de l'objectif, en pixels : il passe à la ligne avant l'horloge.
const GOAL_WIDTH: float = 260.0
## Village paisible : le narrateur dit l'objectif après ce temps, une fois
## lu son mot d'accueil.
const GOAL_TELL_DELAY: float = 20.0
## Le bilan de la partie, pour l'écran de fin : recrues produites, morts
## (hors vieillesse), bâtiments terminés, ennemis abattus.
var tally: Dictionary = {"recrues": 0, "morts": 0, "batiments": 0, "ennemis": 0}

func has_goal() -> bool:
	return mode == MODE_SURVIVAL or mode == MODE_PEACEFUL or mode == MODE_CONQUEST

func _build_goal() -> void:
	if mode == "":
		mode = Settings.mode
	if difficulty == "":
		difficulty = Settings.difficulty
	_goal_label = Label.new()
	_goal_label.name = "Objectif"
	_goal_label.add_theme_font_size_override("font_size", 15)
	_goal_label.add_theme_color_override("font_color", Charte.OR_CLAIR)
	_goal_label.add_theme_color_override("font_outline_color", Charte.VOILE)
	_goal_label.add_theme_constant_override("outline_size", 4)
	_goal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_goal_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goal_label.anchor_left = 0.5
	_goal_label.anchor_right = 0.5
	_goal_label.offset_top = 48.0
	# à la ligne avant l'horloge, en haut à droite (recette du sprint 20)
	_goal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_goal_label.offset_left = -GOAL_WIDTH / 2.0
	_goal_label.offset_right = GOAL_WIDTH / 2.0
	_goal_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	$UILayer.add_child(_goal_label)
	# sous les panneaux (encyclopédie, chronique, menus) : recette du sprint 16
	$UILayer.move_child(_goal_label, 0)
	_end_screen = EndScreen.new()
	$UILayer.add_child(_end_screen)
	_end_screen.replay_requested.connect(replay_map)
	_end_screen.title_requested.connect(_on_back_pressed)
	_end_screen.continue_requested.connect(play_on)
	if mode == MODE_SURVIVAL:
		_build_raids()
	# les apocalypses (#60) : dans les modes avec un but, selon le réglage
	if has_goal():
		build_apocalypses(apocalypse_frequency if apocalypse_frequency != "" else Settings.apocalypses)
	if mode == MODE_CATACLYSM:
		_build_cataclysm()
	_goal_label.visible = has_goal()
	if mode == MODE_TUTORIAL:
		_build_tutorial()
	if mode == MODE_STORY:
		_build_story()
	if mode == MODE_CONQUEST and enemy_camp != null:
		# après le mot d'accueil du narrateur : où est le camp, et comment gagner
		get_tree().create_timer(GOAL_TELL_DELAY, false).timeout.connect(_announce_camp)
	if mode == MODE_PEACEFUL:
		_parts_told.clear()
		# après le mot d'accueil du narrateur, pas à sa place (recette du sprint 16)
		get_tree().create_timer(GOAL_TELL_DELAY, false).timeout.connect(func() -> void:
			narrate("objectif_paisible", {"objectif": GameModes.goal_text()}))
	var timer := Timer.new()
	timer.wait_time = GOAL_REFRESH
	timer.autostart = true
	timer.timeout.connect(_update_goal)
	add_child(timer)
	_update_goal()

# -------------------------------------------------------------------------------
# Le tutoriel (#149)
# -------------------------------------------------------------------------------
var tutorial: Tutorial = null

## Le guide pas à pas : un peu d'or en plus (la caserne et le soldat sans
## aller miner), le cadre des consignes, la flèche.
func _build_tutorial() -> void:
	_gold += Tutorial.bonus_gold()
	_wood += Tutorial.bonus_wood()
	_update_resource_label()
	# au plus 3 toasts pendant le tutoriel : la flèche garde de la place (#170)
	_toasts.max_visible = ToastStack.MAX_VISIBLE_TUTORIAL
	tutorial = Tutorial.new()
	tutorial.name = "Tutoriel"
	# au-dessus de la fiche et du menu « Construire » (la flèche montre leurs
	# boutons) ; il s'efface quand l'encyclopédie, la chronique ou le menu s'ouvre
	$UILayer.add_child(tutorial)
	_narrator_box.blockers.append(tutorial._panel)
	tutorial.step_done.connect(func(i: int) -> void:
		notify(ToastStack.Category.PRODUCTION, "Étape réussie : %s" % Tutorial.title_of(tutorial.steps[i]).to_lower()))
	tutorial.finished.connect(func() -> void:
		end_game(true, "Vous savez récolter, faire grandir le village, bâtir et former des soldats. À vous de jouer !"))
	tutorial.quit.connect(func() -> void:
		notify(ToastStack.Category.PRODUCTION, "Tutoriel quitté : la partie continue"))
	tutorial.start(self)

## La partie est une partie enregistrée qu'on reprend.
var _resuming: bool = false

## Le mode Histoire : le guide des missions, dans le cadre du tutoriel. Les
## météorites passent par les apocalypses, sans tirage au sort.
func _build_story() -> void:
	build_apocalypses("jamais")
	_toasts.max_visible = ToastStack.MAX_VISIBLE_TUTORIAL
	tutorial = StoryGuide.new()
	tutorial.name = "Histoire"
	$UILayer.add_child(tutorial)
	_narrator_box.blockers.append(tutorial._panel)
	tutorial.step_done.connect(func(i: int) -> void:
		notify(ToastStack.Category.PRODUCTION, "Quête accomplie : %s" % tutorial.step_title(tutorial.steps[i]).to_lower()))
	tutorial.finished.connect(func() -> void:
		# la partie reste enregistrée : la suite reprendra ici
		save_now()
		end_game(true, str(StoryVillage.cfg().get_value("general", "a_suivre", "")), "À suivre…", true))
	tutorial.quit.connect(func() -> void:
		clock.rate = 1.0
		notify(ToastStack.Category.PRODUCTION, "Histoire quittée : la ville est à vous, la partie continue"))
	_build_world_map()
	(tutorial as StoryGuide).waiting = _resuming
	clock.rate = StoryVillage.day_rate()
	tutorial.start(self)

# -------------------------------------------------------------------------------
# Le monde du mode Histoire (#270)
# -------------------------------------------------------------------------------
## La carte du monde, et le bouton qui l'ouvre.
var world_map: WorldMap = null
var world_button: Button = null
## L'herbe grise d'un lieu froid (alpha 0 : celle de la saison).
var _grass_tint: Color = Color(1.0, 1.0, 1.0, 0.0)
## La vase du lieu, sous la boue d'un tsunami (StoryWorld.mud_texture).
var _mud: Texture2D = null

## Une ville ennemie sur cette carte : la Conquête, et le lieu du départ de
## l'Histoire.
func has_enemy_camp() -> bool:
	return mode == MODE_CONQUEST or (mode == MODE_STORY and StoryWorld.is_home())

func _build_world_map() -> void:
	world_button = Button.new()
	world_button.name = "BoutonMonde"
	world_button.text = "Carte du monde"
	world_button.tooltip_text = "Les lieux de l'histoire, et le voyage de l'un à l'autre"
	world_button.focus_mode = Control.FOCUS_NONE
	world_button.anchor_left = 1.0
	world_button.anchor_right = 1.0
	world_button.offset_right = -8.0
	world_button.offset_left = -8.0
	world_button.offset_top = _fullscreen_button.offset_bottom + 4.0 + CLOCK_HEIGHT
	world_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	world_button.visible = false
	Charte.style_hud_button(world_button)
	$UILayer.add_child(world_button)
	world_map = WorldMap.new()
	world_map.game = self
	$UILayer.add_child(world_map)
	world_map.closed.connect(_apply_pause)
	world_map.travel_requested.connect(travel)
	world_button.pressed.connect(open_world_map)

func open_world_map() -> void:
	if world_map == null or game_over or world_map.visible:
		return
	world_map.open()
	_apply_pause()

## Ewen peut partir : aucune quête en cours ici, et pas d'alerte.
func can_travel() -> bool:
	return mode == MODE_STORY and not game_over and not _loading and not alarm_on \
		and tutorial is StoryGuide and not tutorial.active

## Le voyage : ce lieu est enregistré, l'autre s'ouvre à sa place.
func travel(to: String, companions: Array[Human]) -> void:
	if not can_travel() or to == StoryWorld.here or not to in StoryWorld.ids():
		return
	var party: Array[Human] = [(tutorial as StoryGuide).hero()]
	var many: bool = StoryWorld.all_aboard(to, (tutorial as StoryGuide).quest_elsewhere())
	for h: Human in companions.slice(0, companions.size() if many else StoryWorld.party_max()):
		if is_instance_valid(h) and not h.is_dead() and not party.has(h):
			party.append(h)
	var next: Dictionary = SaveGame.depart(self, to, party)
	if next.is_empty():
		notify(ToastStack.Category.ALERT, "Le voyage n'a pas pu être enregistré : Ewen reste ici")
		return
	SaveGame.pending = next
	# l'ancien lieu ne s'enregistre plus : Ewen n'y est plus
	autosave = false
	get_tree().paused = false
	Engine.time_scale = 1.0
	leave_scene.call()

## Ouvre la partie posée dans SaveGame.pending (les tests la remplacent).
var leave_scene: Callable = func() -> void: get_tree().reload_current_scene()

const LANDING_STEP: float = 330.0

## Où débarquent `n` voyageurs : à terre, près du port s'il y en a un.
func landing_spots(n: int) -> Array[Vector2]:
	var home: Vector2 = _town_center.position
	var from: Vector2 = home + IsoUtils.tile_to_screen(1.0, 5.0)
	for b: Building in _buildings:
		if b is Port and b.built and (b as Port).quay != Vector2.INF:
			# à quelques pas du port, pour qu'il ne les cache pas
			from = b.position + (home - b.position).normalized() * LANDING_STEP
			break
	var middle: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(from))
	var beach: Array = StoryWorld.map_value("debarque", []) if mode == MODE_STORY else []
	if beach.size() == 2:
		middle = Vector2i(int(beach[0]), int(beach[1]))
	var tiles: Array[Vector2i] = []
	for dx in range(-7, 8):
		for dy in range(-7, 8):
			var t: Vector2i = middle + Vector2i(dx, dy)
			if IsoUtils.in_bounds(t, Vector2i(MAP_W, MAP_H)) and not _occupied_tiles.has(t) and not is_water_tile(t) \
					and not path_grid.is_blocked_at(_tile_to_screen(t.x, t.y)):
				tiles.append(t)
	tiles.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return (a - middle).length_squared() < (b - middle).length_squared())
	var out: Array[Vector2] = []
	for i in n:
		out.append(_tile_to_screen(tiles[i].x, tiles[i].y) if i < tiles.size() else from)
	return out

## Ewen vient d'arriver : la vue sur lui, le mot du narrateur, et la partie
## enregistrée ici.
func _arrive() -> void:
	_focus_camera((tutorial as StoryGuide).hero().position)
	notify(ToastStack.Category.PRODUCTION, "Arrivée : %s" % StoryWorld.name_of(StoryWorld.here))
	narrate("lieu_" + StoryWorld.here)
	save_now()

## Ce qui n'est pas dans la sauvegarde du lieu : la vase et les guetteurs.
func _dress_place() -> void:
	_mud = StoryWorld.mud_texture(plan)
	if _mud != null and _flood_owner == null:
		_ground.set_flood(_mud)
	StoryVillage.post_sentries(self)
	if tutorial is StoryGuide:
		(tutorial as StoryGuide).dress_place()

## Sélectionne tous les combattants à terre (le bouton « Prendre l'armée »).
func select_army(classes: Array = Forge.WEARERS) -> int:
	_deselect_all()
	_select_building(null)
	for v: Human in _villagers:
		if (v.class_id in classes or v is Hero) and v.can_be_picked() and not v.is_aboard():
			v.set_selected(true)
	# la fiche réduite : au doigt, le prochain tap donne l'ordre
	fold_panels()
	return _selected_units.size()

## Les toasts commencent sous ce point (le cadre du tutoriel, #149) ; -1 : à
## leur place habituelle, sous l'horloge.
func push_toasts_below(y: float) -> void:
	_toasts_below = y
	layout_toasts()

var _toasts_below: float = -1.0

## Sous l'horloge (ou le cadre du tutoriel) : le compte à rebours des
## apocalypses annoncées, puis les toasts.
func layout_toasts() -> void:
	var top: float = maxf(_fullscreen_button.offset_bottom + 4.0 + CLOCK_HEIGHT + 4.0, _toasts_below)
	if doom_countdown != null:
		doom_countdown.offset_top = top
		doom_countdown.offset_bottom = top
		top += doom_countdown.taken_height()
	_toasts.offset_top = top
	_toasts.offset_bottom = top

# -------------------------------------------------------------------------------
# Les apocalypses (#60)
# -------------------------------------------------------------------------------
## Le réglage des apocalypses de cette partie ; vide : celui de l'écran titre.
var apocalypse_frequency: String = ""
var apocalypses: Apocalypses = null
## Les barres du temps qu'il reste avant chaque apocalypse annoncée.
var doom_countdown: DoomCountdown = null
## « Sonner l'alarme » : tous à l'abri ; un second clic les renvoie au travail.
var alarm_on: bool = false
var _alarm_button: Button = null
const ALARM_TEXT: String = "Alarme"
const ALARM_END_TEXT: String = "Fin d'alerte"

## Le planificateur des apocalypses, et le bouton de l'alarme (seulement
## si elles peuvent arriver).
func build_apocalypses(frequency: String) -> Apocalypses:
	if apocalypses != null:
		return apocalypses
	apocalypses = Apocalypses.new()
	apocalypses.name = "Apocalypses"
	apocalypses.setup(self, frequency, map_rng("apocalypses"))
	add_child(apocalypses)
	apocalypses.seer = seer_info
	_forecast_zone = ForecastZone.new()
	_forecast_zone.setup(self)
	_map_container.add_child(_forecast_zone)
	doom_countdown = DoomCountdown.new()
	doom_countdown.setup(self)
	doom_countdown.focus_requested.connect(glide_camera)
	$UILayer.add_child(doom_countdown)
	# comme les toasts : sous les panneaux et les menus
	$UILayer.move_child(doom_countdown, _toasts.get_index() + 1)
	layout_toasts()
	apocalypses.forecast.connect(_on_apocalypse_forecast)
	apocalypses.signs.connect(_on_apocalypse_signs)
	apocalypses.struck.connect(_on_apocalypse_struck)
	apocalypses.false_alarm.connect(_on_false_alarm)
	if apocalypses.is_on():
		_build_alarm_button()
		build_forest_witch()
	return apocalypses

func _build_alarm_button() -> void:
	if _alarm_button != null:
		return
	_alarm_button = Button.new()
	_alarm_button.name = "BoutonAlarme"
	_alarm_button.text = ALARM_TEXT
	_alarm_button.tooltip_text = "Sonner l'alarme : tout le village court à l'abri (un abri, sinon la Maison commune). Un second clic renvoie chacun à son travail."
	_alarm_button.focus_mode = Control.FOCUS_NONE
	_alarm_button.anchor_top = 1.0
	_alarm_button.anchor_bottom = 1.0
	_alarm_button.offset_left = _pause_button.offset_right + 8.0
	_alarm_button.offset_right = _alarm_button.offset_left + 120.0
	_alarm_button.offset_top = _pause_button.offset_top
	_alarm_button.offset_bottom = _pause_button.offset_bottom
	_alarm_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_alarm_button.pressed.connect(toggle_alarm)
	$UILayer.add_child(_alarm_button)
	# juste après « Pause » : sous les panneaux (encyclopédie, chronique,
	# menus), comme lui (recette du sprint 19)
	$UILayer.move_child(_alarm_button, _pause_button.get_index() + 1)
	_darken_button(_alarm_button)
	# la ligne d'aide commence après lui
	_help.offset_left = _alarm_button.offset_right + 8.0
	# le renfort contre les séismes (#74) n'est proposé qu'avec eux
	_building_panel.quakes = true

func get_alarm_button() -> Button:
	return _alarm_button

# -------------------------------------------------------------------------------
# Le mode Cataclysme (demande du PO du 20/12)
# -------------------------------------------------------------------------------
## Le panneau du choix (cataclysme, force, signes) et son bouton, après
## « Alarme ».
var cataclysm_panel: CataclysmPanel = null
var _cataclysm_button: Button = null
const CATACLYSM_TEXT: String = "Cataclysme"

## Aucun cataclysme tiré au sort : le joueur les déclenche, un à la fois,
## au centre de l'écran. L'alarme et le renfort des fondations restent là.
func _build_cataclysm() -> void:
	build_apocalypses("jamais")
	_build_alarm_button()
	_cataclysm_button = Button.new()
	_cataclysm_button.name = "BoutonCataclysme"
	_cataclysm_button.text = CATACLYSM_TEXT
	_cataclysm_button.tooltip_text = "Choisir un cataclysme et sa force, puis le déclencher au centre de l'écran."
	_cataclysm_button.focus_mode = Control.FOCUS_NONE
	_cataclysm_button.toggle_mode = true
	_cataclysm_button.anchor_top = 1.0
	_cataclysm_button.anchor_bottom = 1.0
	_cataclysm_button.offset_left = _alarm_button.offset_right + 8.0
	_cataclysm_button.offset_right = _cataclysm_button.offset_left + 130.0
	_cataclysm_button.offset_top = _alarm_button.offset_top
	_cataclysm_button.offset_bottom = _alarm_button.offset_bottom
	_cataclysm_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	$UILayer.add_child(_cataclysm_button)
	$UILayer.move_child(_cataclysm_button, _alarm_button.get_index() + 1)
	_darken_button(_cataclysm_button)
	_help.offset_left = _cataclysm_button.offset_right + 8.0
	cataclysm_panel = CataclysmPanel.new()
	cataclysm_panel.name = "PanneauCataclysme"
	cataclysm_panel.apocalypses = apocalypses
	cataclysm_panel.anchor_top = 1.0
	cataclysm_panel.anchor_bottom = 1.0
	# en bas à gauche, au-dessus des boutons : le narrateur se pose à côté
	cataclysm_panel.offset_left = _back_button.offset_left
	cataclysm_panel.offset_bottom = _cataclysm_button.offset_top - 6.0
	cataclysm_panel.offset_top = cataclysm_panel.offset_bottom
	cataclysm_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	$UILayer.add_child(cataclysm_panel)
	$UILayer.move_child(cataclysm_panel, _cataclysm_button.get_index() + 1)
	cataclysm_panel.trigger_requested.connect(trigger_cataclysm)
	cataclysm_panel.lasting = _cataclysm_lasting
	# rouvert, il passe avant la fiche en cours : la sélection se vide
	_cataclysm_button.toggled.connect(func(on: bool) -> void:
		if on and (not _selected_units.is_empty() or _selected_building != null or _selected_cave != null):
			_deselect_all()
			_select_building(null)
			_layout_left_panels()
		_update_cataclysm_panel())
	_cataclysm_button.button_pressed = true

## Ce qui dure encore après le choc : une tornade qui traverse la carte,
## une pluie de météorites qui tombe.
func _cataclysm_lasting() -> Dictionary:
	for t: Tornado in get_tornadoes():
		return {"texte": "Une tornade de force %d traverse la carte (encore %d s). « Alarme » met le village à l'abri." % [
			t.magnitude, ceili(t.time_left())]}
	for m: MeteorShower in get_showers():
		if m.started:
			return {"texte": "Les météorites tombent (encore %d s). Écartez-vous des ombres au sol, ou sonnez l'alarme." % [
				ceili(m.time_left())]}
	for ts: Tsunami in get_tsunamis():
		if ts.is_active():
			return {"texte": "Un tsunami de force %d frappe la côte (encore %d s). Éloignez-vous du rivage." % [
				ts.magnitude, ceili(ts.time_left())]}
	return {}

## Le cataclysme choisi, au centre de l'écran (sur la carte) ; rien si un
## autre est déjà en route.
func trigger_cataclysm(kind: String, magnitude: int, with_signs: bool) -> Apocalypses.Event:
	if apocalypses == null or (cataclysm_panel != null and cataclysm_panel.is_busy()):
		return null
	var tile: Vector2 = IsoUtils.screen_to_tile(_camera.position)
	tile.x = clampf(tile.x, 2.0, float(MAP_W - 3))
	tile.y = clampf(tile.y, 2.0, float(MAP_H - 3))
	var e: Apocalypses.Event = apocalypses.trigger(kind, with_signs, magnitude, IsoUtils.tile_to_screen(tile.x, tile.y))
	if cataclysm_panel != null:
		cataclysm_panel.pending = e
		cataclysm_panel.refresh()
	return e

## Qui voit venir les apocalypses : l'observatoire, dès qu'un astronome y
## est (#78) ; sinon la sorcière de la forêt, quand elle est au village
## pour les crier (#183) ; personne sinon.
func seer_info() -> Dictionary:
	for b: Building in _buildings:
		if b is Observatory and b.is_own() and (b as Observatory).is_watching():
			return Observatory.seer_info()
	return forest_witch.seer_info() if forest_witch != null else {}

func toggle_alarm() -> void:
	if alarm_on:
		end_alarm()
	else:
		sound_alarm()

## Tous les habitants courent au refuge le plus proche : un abri qui a de
## la place (à « alarme distance » mètres au plus), sinon la Maison commune.
## Renvoie le nombre d'habitants envoyés.
func sound_alarm() -> int:
	alarm_on = true
	var reach: float = Apocalypses.num("alarme", "distance", 150.0)
	var room: Dictionary = {}
	for b: Building in _buildings:
		if b is Shelter and (b as Shelter).is_open():
			room[b] = Shelter.capacity() - (b as Shelter).occupants.size()
	var sent: int = 0
	for v: Human in _villagers:
		if not is_instance_valid(v) or v.is_dead() or v.faction != Unit.Faction.PLAYER:
			continue
		if v.is_in_hospital() or v.is_in_cave() or v.is_in_workshop() or v.is_aboard():
			continue
		# le mode Histoire : Ewen reste dehors, il attend quelqu'un
		if tutorial is StoryGuide and (tutorial as StoryGuide).stays_out(v):
			continue
		var best: Building = null
		var best_d: float = INF
		for s: Variant in room:
			if int(room[s]) <= 0:
				continue
			var d: float = Echelle.ground_distance(v.position, (s as Shelter).door())
			if d <= reach and d < best_d:
				best = s
				best_d = d
		if best != null:
			room[best] = int(room[best]) - 1
		elif _town_center != null and not _town_center.is_ruined():
			best = _town_center
		if best != null and v.go_refuge(best):
			sent += 1
	_selected_units.clear()
	_layout_left_panels()
	if _alarm_button != null:
		_alarm_button.text = ALARM_END_TEXT
	notify(ToastStack.Category.ALERT, "Alarme : tous à l'abri ! (%d)" % sent)
	narrate("alarme", {"nombre": sent, "places": Shelter.capacity()})
	return sent

## Fin de l'alerte : chacun ressort et reprend son travail.
func end_alarm() -> void:
	alarm_on = false
	for v: Human in _villagers:
		if is_instance_valid(v) and v.alarmed:
			v.end_alarm()
	if _alarm_button != null:
		_alarm_button.text = ALARM_TEXT
	notify(ToastStack.Category.PRODUCTION, "Fin de l'alerte : au travail !")
	_layout_left_panels()

## « au nord », « tout près » : où est ce point, vu du village.
func where_text(at: Vector2) -> String:
	if _town_center == null:
		return ""
	var v: Vector2 = at - _town_center.position
	if Echelle.ground_distance(at, _town_center.position) < 30.0:
		return "tout près du village"
	return direction_text(v)

func _apocalypse_vars(e: Apocalypses.Event) -> Dictionary:
	return {"apocalypse": Apocalypses.kind_name(e.kind), "une_apocalypse": Apocalypses.kind_with_article(e.kind),
		"apocalypse_annoncee": Apocalypses.kind_announced(e.kind), "ou": where_text(e.center), "magnitude": e.magnitude,
		"voyant": e.seer, "delai": EndScreen.duration_text(maxf(0.0, e.at - apocalypses.elapsed)),
		"rayon": roundi(e.radius)}

## La prévision (#78) : un toast, le narrateur, la zone sur la mini-carte.
func _on_apocalypse_forecast(e: Apocalypses.Event) -> void:
	if e.precise:
		# un tsunami frappe la côte, pas les terres : la zone y va tout de suite
		if e.kind == "tsunami" and has_sea():
			var coast: Vector2i = coast_tile_for(e.center)
			e.center = _tile_to_screen(coast.x, coast.y)
		if _forecast_zone != null:
			_forecast_zone.refresh()
	var vars: Dictionary = _apocalypse_vars(e)
	if e.precise:
		notify(ToastStack.Category.ALERT, "%s annonce %s de force %d %s, d'ici %s" % [e.seer, vars["une_apocalypse"], e.magnitude,
			vars["ou"], vars["delai"]], e.center)
		if _mini_map != null:
			_mini_map.ping(e.center, 10.0)
		narrate("prevision_observatoire", vars)
		return
	notify(ToastStack.Category.ALERT, "%s crie à l'apocalypse : %s %s, d'ici %s" % [e.seer, vars["une_apocalypse"], vars["ou"],
		vars["delai"]], e.center)
	if _mini_map != null:
		_mini_map.ping(e.center, 10.0)
	narrate("prevision", vars)

## Les signes naturels, juste avant le choc : les bêtes fuient, les oiseaux
## s'envolent ; le sol gronde (séisme), ou l'orage éclate (tornade).
func _on_apocalypse_signs(e: Apocalypses.Event) -> void:
	# le tsunami (#76) frappe la côte : la mer se retire face au point visé
	if e.kind == "tsunami":
		_tsunami_for(e)
	var vars: Dictionary = _apocalypse_vars(e)
	notify(ToastStack.Category.ALERT, Apocalypses.alert_text(e.kind, vars["ou"]), e.center)
	narrate("signes_" + e.kind if Recits.has_section("narrateur.signes_" + e.kind) else "signes", vars)
	var reach: float = Apocalypses.num("signes", "animaux", 60.0)
	var source := Node2D.new()
	source.position = e.center
	for node: Node in _units_container.get_children():
		var a := node as SmallGame
		if a != null and not a.is_dead() and Echelle.ground_distance(a.position, e.center) <= reach:
			a.react_to_threat(source)
	source.free()
	if _ambience != null and _ambience.is_on():
		_ambience.spawn_flock()
	# le sol gronde, sourdement ; la sirène, puis la tension (demande du PO, 20/12)
	if e.kind == "seisme":
		_camera_shake(e.center, 0.15 * e.magnitude, 2.0)
		play_sfx("grondement", Vector2.INF, quake_volume_db(e) - 12.0)
	# la tornade naît d'un orage (#75) : le ciel s'assombrit, le vent se lève
	if e.kind == "tornade" and weather != null:
		weather.set_kind(Weather.Kind.STORM)
	# les météorites (#77) : des traînées de feu dans le ciel, jusqu'au choc
	if e.kind == "meteores":
		_meteor_shower(e, maxf(0.0, e.at - apocalypses.elapsed))
	if music != null:
		music.quake_warned()

## Le choc.
func _on_apocalypse_struck(e: Apocalypses.Event) -> void:
	tally["apocalypses"] = int(tally.get("apocalypses", 0)) + (0 if e.aftershock else 1)
	if not e.aftershock:
		market_shock("apocalypse", e.magnitude)
	match e.kind:
		"seisme":
			_earthquake(e)
		"tornade":
			_tornado(e)
		"meteores":
			var m: MeteorShower = _meteor_shower(e, 0.0)
			_on_shower_struck(m, e)
			m.start()
		"tsunami":
			_tsunami_struck(e)

## Une fausse alerte : rien ne se passe.
func _on_false_alarm(e: Apocalypses.Event) -> void:
	var vars: Dictionary = _apocalypse_vars(e)
	notify(ToastStack.Category.PRODUCTION, "Fausse alerte : pas de %s %s" % [vars["apocalypse"], vars["ou"]], e.center)
	# l'observatoire s'est trompé (#78) : personne n'en veut à la sorcière
	if e.precise:
		narrate("fausse_alerte_observatoire", vars)
		return
	narrate("fausse_alerte", vars)
	# on a eu peur pour rien : le village en veut à la sorcière (#183)
	for v: Human in _villagers:
		if is_instance_valid(v) and not v.is_dead():
			v.mood.feel("fausse_alerte")

## La secousse de l'écran, plus forte près de l'épicentre (de 0 à 1).
func _camera_shake(at: Vector2, strength: float, seconds: float) -> void:
	var cam := _camera as IsoCamera
	if cam == null:
		return
	var d: float = Echelle.ground_distance(cam.position, at)
	var k: float = clampf(1.0 - d / 300.0, 0.25, 1.0)
	cam.shake(strength * k, seconds)

## Les fissures des séismes en cours d'effacement (#74).
var _cracks: Array[Cracks] = []

## La part de la force qui arrive à ce point : 1 à l'épicentre, 0 au bord
## de la zone et au-delà.
static func quake_falloff(e: Apocalypses.Event, at: Vector2) -> float:
	if e.radius <= 0.0:
		return 0.0
	return clampf(1.0 - Echelle.ground_distance(at, e.center) / e.radius, 0.0, 1.0)

## Le volume du grondement : plein à magnitude 5, 3 dB de moins par point
## en dessous, et plus sourd quand la caméra regarde loin de l'épicentre.
func quake_volume_db(e: Apocalypses.Event) -> float:
	var db: float = -3.0 * (5 - clampi(e.magnitude, 1, 5))
	if _camera != null:
		var d: float = Echelle.ground_distance(_camera.position, e.center)
		db += linear_to_db(clampf(1.0 - d / 600.0, 0.3, 1.0))
	return db

## Les dégâts du séisme sur ce bâtiment, en PV : une part de ses PV maximum
## par point de magnitude, moins loin de l'épicentre, multipliée par son
## matériau, son renfort et son entretien.
static func quake_damage(e: Apocalypses.Event, b: Building) -> float:
	var k: float = quake_falloff(e, b.position)
	if k <= 0.0:
		return 0.0
	return b.health.max_hp * Apocalypses.num("seisme", "degats", 0.1) * e.magnitude * k * b.quake_factor()

## Le séisme (#74) : la secousse, la faille qui engloutit ce qui est sur son
## chemin, les bâtiments abîmés, fragilisés ou effondrés, les personnages
## qui perdent l'équilibre, les arbres qui penchent, les filons qui
## s'ouvrent au bord de la faille, puis les répliques.
func _earthquake(e: Apocalypses.Event) -> Dictionary:
	var seconds: float = Apocalypses.num("seisme", "duree", 6.0) * (0.5 + 0.1 * e.magnitude)
	_camera_shake(e.center, 0.2 * e.magnitude, seconds)
	# le grondement et la musique du séisme (demande du PO, 20/12)
	play_sfx("grondement", Vector2.INF, quake_volume_db(e) - (6.0 if e.aftershock else 0.0))
	if music != null:
		music.quake_struck()
	var rng: RandomNumberGenerator = apocalypses.rng
	# la faille du choc principal (elle reste, et engloutit ce qui s'y trouve),
	# les fissures fines d'une réplique (elles s'effacent)
	var cracks := Cracks.new()
	var swallowed: Dictionary = {}
	if e.aftershock:
		cracks.name = "Fissures"
		cracks.setup(e.center, Echelle.tiles(e.radius) * 0.8, e.magnitude,
			Apocalypses.num("seisme", "fissures", 120.0) * 0.5, rng, Vector2i(MAP_W, MAP_H))
		_map_container.add_child(cracks)
	else:
		cracks.name = "Faille"
		cracks.setup_fault(fault_origin(e.center), Echelle.tiles(Apocalypses.num("seisme", "faille_longueur", 16.0)) * e.magnitude,
			e.magnitude, fault_width(e.magnitude), rng, Vector2i(MAP_W, MAP_H), _fault_forbidden, is_water_tile)
		swallowed = _open_fault(cracks, rng)
		# elle touche l'eau : l'eau entre, une gorge (demande du PO du 21/12)
		if cracks.wet:
			swallowed["eau"] = true
			play_sfx("vague", _fault_mouth(cracks), quake_volume_db(e) - 9.0)
			narrate("faille_eau")
		# le fracas de ce que la faille avale
		if int(swallowed.get("batiments", 0)) + int(swallowed.get("arbres", 0)) > 0:
			play_sfx("fracas", Vector2.INF, quake_volume_db(e))
	# les fissures fines effacées sont libérées : on les oublie (sans typer
	# le paramètre, qu'un objet libéré ferait échouer)
	_cracks.assign(_cracks.filter(func(c: Variant) -> bool: return is_instance_valid(c)))
	_cracks.append(cracks)
	# les bâtiments que les vibrations abîment
	var damaged: int = 0
	var fallen: Array[Building] = []
	for b: Building in _buildings.duplicate():
		if not is_instance_valid(b) or b.is_ruined() or not b.built:
			continue
		var dmg: float = quake_damage(e, b)
		if dmg <= 0.0:
			continue
		# les vibrations fragilisent : l'entretien baisse (demande du PO, 20/12)
		b.upkeep = maxf(0.0, b.upkeep - quake_wear(e, b))
		if dmg >= b.health.hp:
			fallen.append(b)
			b.collapse()
		else:
			b.take_damage(dmg, null)
			damaged += 1
	# les personnages perdent l'équilibre (pas ceux qui sont à l'abri)
	var stunned: int = 0
	var per_mag: float = Apocalypses.num("seisme", "etourdi", 1.0)
	for node: Node in _units_container.get_children():
		var u := node as Unit
		if u == null or u.is_dead():
			continue
		var k: float = quake_falloff(e, u.position)
		if k > 0.0 and u.stun(per_mag * e.magnitude * (0.5 + 0.5 * k)):
			stunned += 1
	# les arbres penchent
	var leaning: int = 0
	var tree_odds: float = Apocalypses.num("seisme", "arbres", 0.08) * e.magnitude
	for n: ResourceNode in _resource_nodes:
		if is_instance_valid(n) and n.is_tree() and quake_falloff(e, n.position) > 0.0 \
				and rng.randf() < tree_odds and n.knock():
			leaning += 1
	var veins: Array[ResourceNode] = []
	if not e.aftershock:
		veins = open_veins(cracks, e.magnitude, rng)
	# les répliques, plus faibles, dans les minutes qui suivent
	if not e.aftershock:
		var nr: Array = Apocalypses.cfg().get_value("seisme", "repliques", [1, 2])
		var delays: Array = Apocalypses.cfg().get_value("seisme", "replique_delai", [60.0, 180.0])
		var lower: int = int(Apocalypses.num("seisme", "replique_baisse", 2.0))
		for i in rng.randi_range(int(nr[0]), int(nr[1])):
			apocalypses.add_aftershock(e, rng.randf_range(float(delays[0]), float(delays[1])), e.magnitude - lower)
	var vars: Dictionary = _apocalypse_vars(e)
	var gulped: int = int(swallowed.get("batiments", 0))
	vars.merge({"abimes": damaged, "effondres": fallen.size(), "etourdis": stunned, "arbres": leaning,
		"filons": veins.size(), "engloutis": gulped, "victimes": int(swallowed.get("victimes", 0)),
		"arbres_engloutis": int(swallowed.get("arbres", 0)), "debris": int(swallowed.get("tas", 0)),
		"gorge": bool(swallowed.get("eau", false))})
	var parts: Array[String] = []
	if gulped > 0:
		parts.append("%d englouti%s par la faille" % [gulped, "s" if gulped > 1 else ""])
	if damaged > 0:
		parts.append("%d bâtiment%s abîmé%s" % [damaged, "s" if damaged > 1 else "", "s" if damaged > 1 else ""])
	if not fallen.is_empty():
		parts.append("%d effondré%s" % [fallen.size(), "s" if fallen.size() > 1 else ""])
	var text: String = "Réplique %s" % vars["ou"] if e.aftershock \
		else "Séisme de magnitude %d %s" % [e.magnitude, vars["ou"]]
	if not parts.is_empty():
		text += " : " + ", ".join(PackedStringArray(parts))
	notify(ToastStack.Category.ALERT, text, e.center)
	var dead: int = int(swallowed.get("victimes", 0))
	if dead > 0:
		notify(ToastStack.Category.ALERT, "%d habitant%s tombé%s dans la faille" % [dead, "s" if dead > 1 else "",
			"s" if dead > 1 else ""], e.center)
	if not veins.is_empty():
		notify(ToastStack.Category.PRODUCTION, "Le séisme a ouvert %d filon%s le long de la faille" % [veins.size(),
			"s" if veins.size() > 1 else ""], veins[0].position)
	var piles: Array = swallowed.get("piles", [])
	if not piles.is_empty():
		notify(ToastStack.Category.PRODUCTION, "Des débris à ramasser le long de la faille : %s" % Costs.text(swallowed.get("butin", {})),
			(piles[0] as ResourceNode).position)
	narrate("replique" if e.aftershock else "seisme", vars)
	return vars

# --- La tornade (#75) ---------------------------------------------------------------------------
## Les tornades en cours (une à la fois en mode Cataclysme).
var _tornadoes: Array[Tornado] = []

## Les tornades qui traversent la carte en ce moment.
func get_tornadoes() -> Array[Tornado]:
	_tornadoes.assign(_tornadoes.filter(func(t: Variant) -> bool: return is_instance_valid(t) and not (t as Tornado).done))
	return _tornadoes

## La tornade touche le sol : l'orage éclate (s'il n'était pas déjà là), le
## tourbillon part dans une direction tirée au sort et serpente à travers
## la carte.
func _tornado(e: Apocalypses.Event, heading: float = NAN) -> Tornado:
	if weather != null:
		weather.set_now(Weather.Kind.STORM)
	var rng: RandomNumberGenerator = apocalypses.rng if apocalypses != null else RandomNumberGenerator.new()
	var t := Tornado.new()
	t.setup(self, e.center, e.magnitude, rng.randf() * TAU if is_nan(heading) else heading, rng)
	return _add_tornado(t, e)

func _add_tornado(t: Tornado, e: Apocalypses.Event = null) -> Tornado:
	_units_container.add_child(t)
	_tornadoes.append(t)
	t.finished.connect(_on_tornado_finished)
	if music != null:
		music.quake_struck()
	if e != null:
		var vars: Dictionary = _apocalypse_vars(e)
		notify(ToastStack.Category.ALERT, "Une tornade de force %d touche le sol %s !" % [e.magnitude, vars["ou"]], e.center)
		if _mini_map != null:
			_mini_map.ping(e.center, 10.0)
		narrate("tornade", vars)
	return t

## Ce que le tourbillon touche pendant « step » secondes : les arbres
## arrachés (leur bois retombe plus loin), les bâtiments abîmés, les
## personnages projetés et blessés.
func tornado_sweep(t: Tornado, step: float) -> void:
	var k: float = t.intensity()
	if k <= 0.0:
		return
	var reach: float = t.reach_m()
	var reach_t: float = Echelle.tiles(reach)
	# les arbres arrachés : leur bois part avec le tourbillon
	if ResourceNode.index != null:
		var share: float = Tornado.num("bois_seme", 0.6)
		for o: Object in ResourceNode.index.near(t.position, reach_t + 1.0):
			var n := o as ResourceNode
			if n == null or not is_instance_valid(n) or not n.is_tree() or n.is_depleted():
				continue
			if t.distance_m(n.position) > reach:
				continue
			var q: int = n.quantity
			if n.topple():
				t.carried += float(q) * share
				t.tally["arbres"] = int(t.tally["arbres"]) + 1
	# les bâtiments : de lourds dégâts, le bois bien plus que la pierre
	for b: Building in _buildings.duplicate():
		if not is_instance_valid(b) or b.is_ruined() or not b.built:
			continue
		if _tiles_distance(b, t.tile_pos) > reach_t:
			continue
		var dmg: float = tornado_damage(b, t.magnitude, step) * k
		if dmg <= 0.0:
			continue
		var id: int = b.get_instance_id()
		if not t.touched.has(id):
			t.touched[id] = true
			t.tally["batiments"] = int(t.tally["batiments"]) + 1
		if dmg * b.destruction_coefficient() >= b.health.hp:
			b.collapse()
			t.tally["detruits"] = int(t.tally["detruits"]) + 1
		else:
			b.take_damage(dmg, null)
	# les personnages : projetés et blessés (pas ceux qui sont à l'abri)
	if Unit.crowd != null:
		for o: Object in Unit.crowd.near(t.position, reach_t + 1.0):
			var u := o as Unit
			if u == null or not is_instance_valid(u) or u.is_dead() or u.is_sheltered() or u is Witch \
					or u.is_flying() or not t.can_hit(u) or t.distance_m(u.position) > reach:
				continue
			_fling_unit(t, u)
	# le bois qu'elle porte retombe, en tas, le long de son chemin
	tornado_drop(t, false)

## La distance, en tuiles, du point le plus proche de ce bâtiment.
static func _tiles_distance(b: Building, tile: Vector2) -> float:
	var best: float = INF
	for bt: Vector2i in b.tiles:
		best = minf(best, (Vector2(bt) - tile).length())
	if b.tiles.is_empty():
		best = (IsoUtils.screen_to_tile(b.position) - tile).length()
	return best

## Les dégâts de la tornade sur ce bâtiment en « step » secondes, avant
## l'entretien (que take_damage applique) : une part de ses PV maximum par
## seconde et par point de force, selon son matériau.
static func tornado_damage(b: Building, magnitude: int, step: float) -> float:
	var mat: float = Tornado.num("pierre" if b.build_material == "pierre" else "bois", 1.0)
	return b.health.max_hp * Tornado.num("degats", 0.06) * magnitude * step * mat

## Ce qui protège un personnage de la tornade : 1 pour la plupart, moins
## pour les plus lourds (le chevalier).
static func tornado_weight(u: Unit) -> float:
	var heavy: Variant = Apocalypses.cfg().get_value("tornade", "lourds", {})
	if heavy is Dictionary and (heavy as Dictionary).has(u.class_id):
		return float(heavy[u.class_id])
	return 1.0

## Il est projeté hors du tourbillon, en tournant avec lui, et blessé.
func _fling_unit(t: Tornado, u: Unit) -> void:
	t.mark_hit(u)
	var w: float = tornado_weight(u)
	var metres: float = (Tornado.num("projection", 2.0) + Tornado.num("projection_par_magnitude", 1.5) * t.magnitude) * w
	var from: Vector2 = IsoUtils.screen_to_tile(u.position)
	var away: Vector2 = from - t.tile_pos
	if away.length() < 0.05:
		away = Vector2.RIGHT.rotated(t.heading + PI * 0.5)
	away = away.normalized()
	# il est jeté de côté, hors de la route du tourbillon (sinon elle le
	# rattrape aussitôt), un peu dans le sens où elle tourne
	var ahead: Vector2 = Vector2.RIGHT.rotated(t.heading)
	var side: Vector2 = ahead.rotated(PI * 0.5)
	if side.dot(away) < 0.0:
		side = -side
	var dir: Vector2 = (side * 1.2 + away * 0.6 + away.rotated(-PI * 0.5) * 0.3).normalized()
	var goal: Vector2 = from + dir * (Echelle.tiles(metres) + maxf(0.0, Echelle.tiles(t.reach_m()) - (from - t.tile_pos).length()))
	var land: Vector2 = _landing(u.position, IsoUtils.tile_to_screen(goal.x, goal.y))
	var mine: bool = u.faction == Unit.Faction.PLAYER and u is Human
	u.take_damage(maxf(1.0, Tornado.num("blessure", 4.0) * t.magnitude * w), null)
	u.fling(land, 0.45 + 0.08 * metres)
	if mine:
		t.tally["projetes"] = int(t.tally["projetes"]) + 1
		if u.is_dead():
			t.tally["victimes"] = int(t.tally["victimes"]) + 1

## Le point de chute : le plus loin possible vers « to », sur la carte,
## hors d'un obstacle et hors d'une faille ; si un obstacle barre la route
## (un bâtiment, un bois), un peu plus de côté.
func _landing(from: Vector2, to: Vector2) -> Vector2:
	var best: Vector2 = from
	var best_d: float = 0.0
	for turn: float in [0.0, 0.5, -0.5, 1.0, -1.0]:
		var aim: Vector2 = from + (to - from).rotated(turn)
		for i in range(8, 0, -1):
			var p: Vector2 = from.lerp(aim, float(i) / 8.0)
			if not _landing_ok(p):
				continue
			var d: float = p.distance_to(from)
			if d > best_d:
				best = p
				best_d = d
			break
		if best_d >= from.distance_to(to) * 0.75:
			break
	return best

func _landing_ok(p: Vector2) -> bool:
	var tile: Vector2 = IsoUtils.screen_to_tile(p)
	if tile.x < 1.0 or tile.y < 1.0 or tile.x > MAP_W - 2 or tile.y > MAP_H - 2:
		return false
	if path_grid != null and path_grid.is_blocked_at(p):
		return false
	return not in_fault(p)

## Le bois qu'elle porte retombe, déjà coupé, en tas de « tas » unités, à
## quelques mètres de sa trace ; « all » : tout ce qui reste (à la fin).
func tornado_drop(t: Tornado, all: bool) -> void:
	var per_pile: int = maxi(1, int(Tornado.num("tas", 40.0)))
	var rng: RandomNumberGenerator = apocalypses.rng if apocalypses != null else RandomNumberGenerator.new()
	var tries: int = 0
	while (t.carried >= per_pile or (all and t.carried >= 1.0)) and tries < (40 if all else 6):
		tries += 1
		var side: Vector2 = Vector2.RIGHT.rotated(t.heading + PI * 0.5) * (1.0 if rng.randf() < 0.5 else -1.0)
		var back: Vector2 = Vector2.RIGHT.rotated(t.heading) * -rng.randf_range(0.0, 2.0)
		var off: float = Echelle.tiles(t.radius_m) + rng.randf_range(0.5, 2.5) + (float(tries) * 0.3 if all else 0.0)
		var at: Vector2 = t.tile_pos + side * off + back
		var tile: Vector2i = IsoUtils.round_tile(at)
		if not _debris_tile_ok(tile):
			continue
		var q: int = mini(per_pile, ceili(t.carried - 0.0001))
		var pile: ResourceNode = _add_resource(ResourceNode.Type.WOOD, tile, false, TreeSizes.DEFAULT,
			TreeSizes.DEFAULT_SPECIES, q)
		t.piles.append(pile)
		t.carried = maxf(0.0, t.carried - q)
		t.tally["tas"] = int(t.tally["tas"]) + 1
		t.tally["bois"] = int(t.tally["bois"]) + q
		tries = 0 if not all else tries

## La tornade s'est dissipée : le bilan.
func _on_tornado_finished(t: Tornado) -> void:
	_tornadoes.erase(t)
	var b: Dictionary = t.tally
	var vars: Dictionary = {"ou": where_text(t.position), "abimes": int(b["batiments"]), "detruits": int(b["detruits"]),
		"projetes": int(b["projetes"]), "victimes": int(b["victimes"]), "arbres": int(b["arbres"]),
		"bois": int(b["bois"]), "tas": int(b["tas"]), "magnitude": t.magnitude}
	var parts: Array[String] = []
	if int(b["batiments"]) > 0:
		parts.append("%d bâtiment%s touché%s" % [b["batiments"], "s" if int(b["batiments"]) > 1 else "",
			"s" if int(b["batiments"]) > 1 else ""])
	if int(b["detruits"]) > 0:
		parts.append("%d détruit%s" % [b["detruits"], "s" if int(b["detruits"]) > 1 else ""])
	if int(b["projetes"]) > 0:
		parts.append("%d habitant%s projeté%s" % [b["projetes"], "s" if int(b["projetes"]) > 1 else "",
			"s" if int(b["projetes"]) > 1 else ""])
	if int(b["arbres"]) > 0:
		parts.append("%d arbre%s arraché%s" % [b["arbres"], "s" if int(b["arbres"]) > 1 else "",
			"s" if int(b["arbres"]) > 1 else ""])
	var text: String = "La tornade s'est dissipée %s" % vars["ou"]
	if not parts.is_empty():
		text += " : " + ", ".join(PackedStringArray(parts))
	notify(ToastStack.Category.ALERT, text, t.position)
	if int(b["victimes"]) > 0:
		notify(ToastStack.Category.ALERT, "%d habitant%s tué%s par la tornade" % [b["victimes"],
			"s" if int(b["victimes"]) > 1 else "", "s" if int(b["victimes"]) > 1 else ""], t.position)
	if int(b["bois"]) > 0 and not t.piles.is_empty():
		var first: ResourceNode = null
		for p: ResourceNode in t.piles:
			if is_instance_valid(p):
				first = p
				break
		notify(ToastStack.Category.PRODUCTION, "Du bois déjà coupé à ramasser le long de son passage : %d" % int(b["bois"]),
			first.position if first != null else t.position)
	narrate("tornade_passee", vars)
	t.queue_free()

## Reprend une tornade sauvegardée, là où elle en était.
func restore_tornado(d: Dictionary) -> Tornado:
	var t := Tornado.new()
	t.setup(self, IsoUtils.tile_to_screen(float(d.get("x", 0.0)), float(d.get("y", 0.0))), int(d.get("magnitude", 3)),
		float(d.get("cap", 0.0)), apocalypses.rng if apocalypses != null else RandomNumberGenerator.new())
	t.load_dict(d)
	return _add_tornado(t)

# --- La pluie de météorites (#77) ---------------------------------------------------------------
## Les pluies en cours, et celle de chaque apocalypse annoncée (dès ses signes).
var _showers: Array[MeteorShower] = []
var _shower_of: Dictionary = {}
## Les cratères (ils s'effacent d'eux-mêmes).
var _craters: Array[Crater] = []

func get_showers() -> Array[MeteorShower]:
	_showers.assign(_showers.filter(func(m: Variant) -> bool: return is_instance_valid(m) and not (m as MeteorShower).done))
	return _showers

func get_craters() -> Array[Crater]:
	_craters.assign(_craters.filter(func(c: Variant) -> bool: return is_instance_valid(c) and not (c as Node).is_queued_for_deletion()))
	return _craters

## La pluie de cette apocalypse : créée aux signes (les traînées de feu
## pendant « omen » secondes), ou au choc s'il n'y en a pas eu.
func _meteor_shower(e: Apocalypses.Event, omen: float) -> MeteorShower:
	var id: int = e.get_instance_id()
	if _shower_of.has(id) and is_instance_valid(_shower_of[id]):
		return _shower_of[id]
	var m := MeteorShower.new()
	m.setup(self, e.center, e.magnitude, apocalypses.rng if apocalypses != null else RandomNumberGenerator.new(), omen)
	_shower_of[id] = m
	_add_shower(m)
	return m

func _add_shower(m: MeteorShower) -> void:
	_map_container.add_child(m)
	_showers.append(m)
	m.finished.connect(_on_shower_finished)

## La pluie commence : toast, minicarte, récit, musique.
func _on_shower_struck(m: MeteorShower, e: Apocalypses.Event) -> void:
	var vars: Dictionary = _apocalypse_vars(e)
	notify(ToastStack.Category.ALERT, "Les météorites tombent %s ! Écartez-vous des ombres au sol" % vars["ou"], e.center)
	if _mini_map != null:
		_mini_map.ping(e.center, 10.0)
	narrate("meteores", vars)
	if music != null:
		music.quake_struck()

## Une météorite tombe : le souffle abîme les bâtiments et blesse les
## personnages autour (moins au bord), les arbres tout près sont arrachés,
## ceux d'un peu plus loin prennent feu ; un cratère reste, parfois avec du
## métal céleste au fond. « metal » : il en faut un (le dernier impact d'une
## pluie qui n'en a pas encore laissé).
func meteor_impact(m: MeteorShower, at: Vector2, metal: bool = false) -> void:
	var rng: RandomNumberGenerator = apocalypses.rng if apocalypses != null else RandomNumberGenerator.new()
	var blast: float = m.blast_m()
	var tile: Vector2 = IsoUtils.screen_to_tile(at)
	_camera_shake(at, 0.12 * m.magnitude, 0.6)
	# dans l'eau (#73), pas de cratère : une gerbe d'écume
	if is_water_at(at):
		var splash := Crater.new()
		splash.name = "Gerbe"
		splash.setup_splash(at, blast * 0.55)
		_map_container.add_child(splash)
	else:
		var crater := Crater.new()
		crater.name = "Cratere"
		crater.setup(at, blast * 0.55, MeteorShower.num("cratere", 300.0), rng.randi())
		_map_container.add_child(crater)
		_craters.append(crater)
	# les bâtiments
	for b: Building in _buildings.duplicate():
		if not is_instance_valid(b) or b.is_ruined() or not b.built:
			continue
		var d: float = Echelle.metres(_tiles_distance(b, tile))
		if d > blast:
			continue
		var dmg: float = meteor_damage(b, m.magnitude, d / blast)
		var id: int = b.get_instance_id()
		if not m.touched.has(id):
			m.touched[id] = true
			m.tally["batiments"] = int(m.tally["batiments"]) + 1
		if dmg * b.destruction_coefficient() >= b.health.hp:
			b.collapse()
			m.tally["detruits"] = int(m.tally["detruits"]) + 1
		else:
			b.take_damage(dmg, null)
	# les personnages (pas à l'abri)
	if Unit.crowd != null:
		for o: Object in Unit.crowd.near(at, Echelle.tiles(blast) + 1.0):
			var u := o as Unit
			if u == null or not is_instance_valid(u) or u.is_dead() or u.is_sheltered() or u is Witch:
				continue
			var d: float = Echelle.ground_distance(u.position, at)
			if d > blast:
				continue
			var mine: bool = u.faction == Unit.Faction.PLAYER and u is Human
			u.take_damage(meteor_wound(m.magnitude, d / blast), null)
			u.stun(1.0)
			if mine:
				m.tally["blesses"] = int(m.tally["blesses"]) + 1
				if u.is_dead():
					m.tally["victimes"] = int(m.tally["victimes"]) + 1
	# les arbres : arrachés sous l'impact, en feu autour
	var fire: float = MeteorShower.num("feu", 6.0)
	var odds: float = MeteorShower.num("feu_chance", 0.6)
	if ResourceNode.index != null:
		for o: Object in ResourceNode.index.near(at, Echelle.tiles(blast + fire) + 1.0):
			var n := o as ResourceNode
			if n == null or not is_instance_valid(n) or not n.is_tree() or n.is_depleted() or is_burning(n):
				continue
			var d: float = Echelle.ground_distance(n.position, at)
			if d <= blast * 0.6:
				if n.topple():
					m.tally["arbres"] = int(m.tally["arbres"]) + 1
			elif d <= blast + fire and rng.randf() < odds:
				set_tree_on_fire(n, MeteorShower.num("feu_duree", 12.0))
				m.tally["arbres"] = int(m.tally["arbres"]) + 1
	# le métal céleste, au fond du cratère
	if metal or rng.randf() < MeteorShower.num("metal", 0.15):
		var vein: ResourceNode = _drop_metal(at, rng)
		if vein != null:
			m.veins.append(vein)
			m.tally["gisements"] = int(m.tally["gisements"]) + 1
			m.tally["metal"] = int(m.tally["metal"]) + vein.quantity

## Les dégâts d'un impact sur ce bâtiment, avant l'entretien (que
## take_damage applique) : une part de ses PV maximum par point de force,
## moins au bord du souffle (f : 0 au centre, 1 au bord), selon son matériau.
static func meteor_damage(b: Building, magnitude: int, f: float) -> float:
	var mat: float = MeteorShower.num("pierre" if b.build_material == "pierre" else "bois", 1.0)
	return b.health.max_hp * MeteorShower.num("degats", 0.1) * magnitude * (1.0 - 0.7 * clampf(f, 0.0, 1.0)) * mat

## La blessure d'un personnage pris dans le souffle.
static func meteor_wound(magnitude: int, f: float) -> float:
	return MeteorShower.num("blessure", 6.0) * magnitude * (1.0 - 0.7 * clampf(f, 0.0, 1.0))

## Un gisement de métal céleste au fond du cratère, ou tout près s'il y a
## déjà quelque chose ; null si rien n'est libre.
func _drop_metal(at: Vector2, rng: RandomNumberGenerator) -> ResourceNode:
	var home: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(at))
	var q: Array = Apocalypses.cfg().get_value("meteores", "metal_quantite", [60, 120])
	for r in 3:
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t: Vector2i = home + Vector2i(dx, dy)
				if not _metal_tile_ok(t):
					continue
				return _add_resource(ResourceNode.Type.METAL, t, false, TreeSizes.DEFAULT, TreeSizes.DEFAULT_SPECIES, 0,
					rng.randi_range(int(q[0]), int(q[1])))
	return null

func _metal_tile_ok(tile: Vector2i) -> bool:
	if tile.x < 1 or tile.y < 1 or tile.x >= MAP_W - 1 or tile.y >= MAP_H - 1:
		return false
	if _occupied_tiles.has(tile) or _fault_tiles.has(tile):
		return false
	var at: Vector2 = _tile_to_screen(tile.x, tile.y)
	if path_grid != null and path_grid.is_blocked_at(at):
		return false
	return not is_behind_town_center(at)

# --- Le tsunami (#76) ---------------------------------------------------------------------------
## Les tsunamis en cours (l'eau, puis la boue qui sèche).
var _tsunamis: Array[Tsunami] = []
## Le tsunami de chaque apocalypse annoncée (créé aux signes).
var _tsunami_of: Dictionary = {}

func get_tsunamis() -> Array[Tsunami]:
	_tsunamis.assign(_tsunamis.filter(func(t: Variant) -> bool:
		return is_instance_valid(t) and not (t as Node).is_queued_for_deletion()))
	return _tsunamis

## Vrai si la carte a une mer (#73) : le tsunami peut frapper.
func has_sea() -> bool:
	return plan != null and plan.sea_side >= 0

## La tuile de terre au bord de la mer, face à ce point : le long de la
## côte, à la même hauteur que lui.
func coast_tile_for(world_pos: Vector2) -> Vector2i:
	if not has_sea():
		return Vector2i(-1, -1)
	var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(world_pos))
	t = t.clamp(Vector2i.ZERO, Vector2i(MAP_W - 1, MAP_H - 1))
	var inland: Vector2i = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)][plan.sea_side]
	var tile: Vector2i
	match plan.sea_side:
		0: tile = Vector2i(0, t.y)
		1: tile = Vector2i(t.x, 0)
		2: tile = Vector2i(MAP_W - 1, t.y)
		_: tile = Vector2i(t.x, MAP_H - 1)
	# un îlot n'est pas la côte (#228)
	while (_water_tiles.has(tile) or on_island(tile)) and IsoUtils.in_bounds(tile + inland, Vector2i(MAP_W, MAP_H)):
		tile += inland
	return tile

## Le tsunami de cette apocalypse : la mer se retire (aux signes). Son
## centre devient la côte face au point visé.
func _tsunami_for(e: Apocalypses.Event) -> Tsunami:
	var id: int = e.get_instance_id()
	if _tsunami_of.has(id) and is_instance_valid(_tsunami_of[id]):
		return _tsunami_of[id]
	if not has_sea():
		return null
	var coast: Vector2i = coast_tile_for(e.center)
	e.center = _tile_to_screen(coast.x, coast.y)
	var ts := Tsunami.new()
	ts.setup(self, coast, plan.sea_side, e.magnitude)
	_add_tsunami(ts)
	_tsunami_of[id] = ts
	return ts

func _add_tsunami(ts: Tsunami) -> void:
	# au sol, par-dessus l'herbe et l'eau du dessin du sol
	_map_container.add_child(ts)
	_tsunamis.append(ts)
	ts.finished.connect(_on_tsunami_finished)

## Le dessin du tsunami sur le sol (GroundOverlay) : son image, ou null
## pour l'effacer (seulement si c'est encore la sienne).
var _flood_owner: Tsunami = null

func tsunami_ground(tex: Texture2D, who: Tsunami = null) -> void:
	if _ground == null:
		return
	if tex == null:
		if who == null or _flood_owner == who:
			_ground.set_flood(_mud)
			_flood_owner = null
		return
	_flood_owner = who
	_ground.set_flood(tex)

## La vague arrive.
func _tsunami_struck(e: Apocalypses.Event) -> void:
	var ts: Tsunami = _tsunami_for(e)
	_tsunami_of.erase(e.get_instance_id())
	if ts == null:
		notify(ToastStack.Category.REFUSAL, "Pas de côte sur cette carte : pas de tsunami", e.center)
		return
	ts.start()
	var vars: Dictionary = _apocalypse_vars(e)
	notify(ToastStack.Category.ALERT, "Un tsunami de force %d frappe la côte %s !" % [e.magnitude, vars["ou"]], e.center)
	if _mini_map != null:
		_mini_map.ping(e.center, 10.0)
	_camera_shake(e.center, 0.08 * e.magnitude, 1.5)
	play_sfx("vague", e.center, quake_volume_db(e) - 3.0)
	narrate("tsunami", vars)
	if music != null:
		music.quake_struck()

## La vague couvre cet anneau de tuiles : les bâtiments sont abîmés, les
## personnages emportés vers l'intérieur et blessés (sauf à l'abri), les
## arbres en feu s'éteignent.
func tsunami_ring(ts: Tsunami, ring: Dictionary, index: int) -> void:
	# les ports et les bateaux d'abord (#229) : la vague vient de la mer
	if index == 0:
		marine.tsunami_struck(ts)
	var f: float = ts.strength_at(index)
	for b: Building in _buildings.duplicate():
		if not is_instance_valid(b) or b.is_ruined() or not b.built or b is Dike:
			continue
		var hit: bool = false
		for bt: Vector2i in b.tiles:
			if ring.has(bt):
				hit = true
				break
		var id: int = b.get_instance_id()
		if not hit or ts.touched.has(id):
			continue
		ts.touched[id] = true
		ts.tally["batiments"] = int(ts.tally["batiments"]) + 1
		var dmg: float = ts.blow(tsunami_damage(b, ts.magnitude, f), b.health.hp)
		if dmg * b.destruction_coefficient() >= b.health.hp:
			b.collapse()
			ts.tally["detruits"] = int(ts.tally["detruits"]) + 1
		else:
			b.take_damage(dmg, null)
	for node: Node in _units_container.get_children():
		var u := node as Unit
		if ts.gentle or u == null or u.is_dead() or u.is_sheltered() or u is Witch or u.is_flying():
			continue
		if not ring.has(IsoUtils.round_tile(IsoUtils.screen_to_tile(u.position))):
			continue
		var id: int = u.get_instance_id()
		if ts.touched.has(id):
			continue
		ts.touched[id] = true
		_carry_unit(ts, u, f)
	for n: ResourceNode in _burning.keys():
		if is_instance_valid(n) and ring.has(IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position))):
			_put_out(n)

## Les dégâts de la vague sur ce bâtiment, avant l'entretien : une part de
## ses PV maximum par point de force, moins loin du rivage (f), selon son
## matériau.
static func tsunami_damage(b: Building, magnitude: int, f: float) -> float:
	var mat: float = Tsunami.num("pierre" if b.build_material == "pierre" else "bois", 1.0)
	return b.health.max_hp * Tsunami.num("degats", 0.15) * magnitude * clampf(f, 0.0, 1.0) * mat

## Emporté vers l'intérieur des terres, blessé, sonné à l'arrivée.
func _carry_unit(ts: Tsunami, u: Unit, f: float) -> void:
	var metres: float = Tsunami.num("emporte", 2.0) + Tsunami.num("emporte_par_magnitude", 1.0) * ts.magnitude
	var from: Vector2 = IsoUtils.screen_to_tile(u.position)
	var goal: Vector2 = from + Vector2(ts.inland) * Echelle.tiles(metres)
	var land: Vector2 = _landing(u.position, IsoUtils.tile_to_screen(goal.x, goal.y))
	var mine: bool = u.faction == Unit.Faction.PLAYER and u is Human
	u.take_damage(maxf(1.0, Tsunami.num("blessure", 8.0) * ts.magnitude * f), null)
	u.fling(land, 0.6 + 0.08 * metres)
	if mine:
		ts.tally["emportes"] = int(ts.tally["emportes"]) + 1
		if u.is_dead():
			ts.tally["victimes"] = int(ts.tally["victimes"]) + 1

## La vague frappe une digue : vrai si elle cède (l'eau passe la brèche).
func tsunami_dike(ts: Tsunami, d: Dike) -> bool:
	# la technique « Digues » (#85) : des digues plus solides
	var dmg: float = Tsunami.num("digue_choc", 60.0) * ts.magnitude * Techniques.factor("digue")
	dmg = ts.blow(dmg, d.health.hp)
	if dmg * d.destruction_coefficient() >= d.health.hp:
		d.collapse()
		return true
	d.take_damage(dmg, null)
	return false

## L'eau se retire : du bois flotté, des poissons échoués et des coquillages
## (#286) sur la plage, près du rivage, sur des tuiles libres ; du limon sur les fermes.
func tsunami_ebb(ts: Tsunami) -> void:
	_leave_silt(ts)
	var rng: RandomNumberGenerator = apocalypses.rng if apocalypses != null else RandomNumberGenerator.new()
	var spots: Array[Vector2i] = []
	for i in mini(3, ts.rings.size()):
		for k: Vector2i in ts.rings[i]:
			if not _occupied_tiles.has(k) and _is_resource_tile_allowed(k):
				spots.append(k)
	var wood: int = int(Tsunami.num("bois_flotte", 1.0) + Tsunami.num("bois_flotte_par_magnitude", 1.0) * ts.magnitude)
	var fish: int = int(Tsunami.num("poissons", 1.0) + Tsunami.num("poissons_par_magnitude", 0.5) * ts.magnitude)
	var shells: int = int(Tsunami.num("coquillages", 1.0) + Tsunami.num("coquillages_par_magnitude", 0.5) * ts.magnitude)
	for item: Array in [[ResourceNode.Type.WOOD, wood, int(Tsunami.num("bois_flotte_quantite", 30.0)), "bois"],
			[ResourceNode.Type.FOOD, fish, int(Tsunami.num("poissons_quantite", 40.0)), "poissons"],
			[ResourceNode.Type.FOOD, shells, int(Tsunami.num("coquillages_quantite", 20.0)), "coquillages"]]:
		for i in int(item[1]):
			if spots.is_empty():
				return
			var k: Vector2i = spots.pop_at(rng.randi() % spots.size())
			_add_resource(item[0], k, false, TreeSizes.DEFAULT, TreeSizes.DEFAULT_SPECIES, int(item[2]),
				0, item[3] == "coquillages")
			ts.tally[item[3]] = int(ts.tally[item[3]]) + int(item[2])

## Le limon fertile (#285) : les fermes du village que l'eau a atteintes, si
## elles tiennent encore debout.
func _leave_silt(ts: Tsunami) -> void:
	if Farm.silt_bonus() <= 0.0 or Farm.silt_seconds() <= 0.0:
		return
	for farm: Farm in farms():
		if farm.is_own() and farm.tiles.any(func(k: Vector2i) -> bool: return ts.flooded.has(k)):
			farm.enrich()
			ts.tally["limon"] = int(ts.tally["limon"]) + 1

## L'eau s'est retirée : le bilan.
func _on_tsunami_finished(ts: Tsunami) -> void:
	var b: Dictionary = ts.tally
	var at: Vector2 = _tile_to_screen(ts.coast.x, ts.coast.y)
	var vars: Dictionary = {"ou": where_text(at), "magnitude": ts.magnitude, "abimes": int(b["batiments"]),
		"detruits": int(b["detruits"]), "emportes": int(b["emportes"]), "victimes": int(b["victimes"]),
		"bois": int(b["bois"]), "poissons": int(b["poissons"]), "metres": roundi(Echelle.metres(float(ts.rings.size())))}
	var parts: Array[String] = []
	for item: Array in [["batiments", "bâtiment touché", "bâtiments touchés"], ["detruits", "détruit", "détruits"],
			["emportes", "habitant emporté", "habitants emportés"], ["digues_tenues", "digue a tenu", "digues ont tenu"],
			["digues_cedees", "digue a cédé", "digues ont cédé"], ["ports", "port frappé", "ports frappés"],
			["bateaux", "bateau touché", "bateaux touchés"], ["bateaux_perdus", "bateau brisé", "bateaux brisés"],
			["bateaux_echoues", "bateau jeté à terre", "bateaux jetés à terre"]]:
		var n: int = int(b[item[0]])
		if n > 0:
			parts.append("%d %s" % [n, item[1] if n == 1 else item[2]])
	var text: String = "La mer s'est retirée %s : l'eau est entrée de %d m dans les terres" % [vars["ou"], vars["metres"]]
	if not parts.is_empty():
		text += " ; " + ", ".join(PackedStringArray(parts))
	notify(ToastStack.Category.ALERT, text, at)
	if int(b["victimes"]) > 0:
		notify(ToastStack.Category.ALERT, "%d habitant%s noyé%s par le tsunami" % [b["victimes"],
			"s" if int(b["victimes"]) > 1 else "", "s" if int(b["victimes"]) > 1 else ""], at)
	if int(b["bois"]) + int(b["poissons"]) + int(b["coquillages"]) > 0:
		notify(ToastStack.Category.PRODUCTION,
			"À ramasser sur la plage : %d bois flotté, %d nourriture de poissons et %d de coquillages" % [
			int(b["bois"]), int(b["poissons"]), int(b["coquillages"])], at)
	narrate("tsunami_fini", vars)
	var silted: int = int(b["limon"])
	if silted > 0:
		var silt: Dictionary = {"fermes": "%d ferme%s" % [silted, "s" if silted > 1 else ""],
			"bonus": roundi(Farm.silt_bonus() * 100.0), "minutes": roundi(Farm.silt_seconds() / 60.0)}
		notify(ToastStack.Category.PRODUCTION,
			"Limon fertile sur {fermes} : {bonus} % de récolte en plus pendant {minutes} min".format(silt), at)
		narrate("tsunami_limon", silt)
	if int(b["bateaux"]) + int(b["ports"]) > 0:
		narrate("tsunami_marine", {"bateaux": int(b["bateaux"]), "brises": int(b["bateaux_perdus"]), "ports": int(b["ports"])})
	if int(b["bateaux_echoues"]) > 0:
		narrate("bateau_echoue", {"echoues": int(b["bateaux_echoues"])})

## Reprend un tsunami sauvegardé, là où il en était.
func restore_tsunami(d: Dictionary) -> Tsunami:
	var c: Array = d.get("cote", [0, 0])
	var ts := Tsunami.new()
	ts.gentle = bool(d.get("douce", false))
	ts.setup(self, Vector2i(int(c[0]), int(c[1])), int(d.get("bord", 0)), int(d.get("force", 3)))
	ts.load_dict(d)
	_add_tsunami(ts)
	return ts

# --- Les arbres en feu (#77) -------------------------------------------------------------------
## Les arbres qui brûlent : arbre -> ses flammes.
var _burning: Dictionary = {}

func is_burning(n: ResourceNode) -> bool:
	return _burning.has(n)

## L'arbre prend feu : des flammes dans sa cime ; au bout de « seconds », il
## ne reste qu'une souche (son bois est perdu).
func set_tree_on_fire(n: ResourceNode, seconds: float) -> void:
	if not is_instance_valid(n) or _burning.has(n):
		return
	var flames := Flames.new()
	flames.name = "Feu"
	var shape: Rect2 = Rect2()
	var pts: PackedVector2Array = n.get_hit_shape()
	if not pts.is_empty():
		shape = Rect2(pts[0], Vector2.ZERO)
		for p: Vector2 in pts:
			shape = shape.expand(p)
	var spots: Array[Vector2] = [Vector2(shape.get_center().x - shape.size.x * 0.15, shape.position.y + shape.size.y * 0.55),
		Vector2(shape.get_center().x + shape.size.x * 0.18, shape.position.y + shape.size.y * 0.35),
		Vector2(shape.get_center().x, shape.position.y + shape.size.y * 0.8)]
	flames.setup(spots, 0.8)
	n.add_child(flames)
	_burning[n] = flames
	get_tree().create_timer(seconds, false).timeout.connect(_burn_out.bind(n))

func _burn_out(n: ResourceNode) -> void:
	if not _burning.has(n):
		return  # éteint entre-temps (#76)
	var flames: Variant = _burning.get(n, null)
	_burning.erase(n)
	if flames != null and is_instance_valid(flames):
		(flames as Node).queue_free()
	if is_instance_valid(n) and not n.is_depleted():
		n.topple()

## Le tsunami éteint un arbre en feu (#76) : il reste debout.
func _put_out(n: ResourceNode) -> void:
	var flames: Variant = _burning.get(n, null)
	_burning.erase(n)
	if flames != null and is_instance_valid(flames):
		(flames as Node).queue_free()

## La pluie est finie : le bilan.
func _on_shower_finished(m: MeteorShower) -> void:
	_showers.erase(m)
	for id: Variant in _shower_of.keys():
		if _shower_of[id] == m:
			_shower_of.erase(id)
	var b: Dictionary = m.tally
	var vars: Dictionary = {"ou": where_text(m.position), "impacts": int(b["impacts"]), "abimes": int(b["batiments"]),
		"detruits": int(b["detruits"]), "blesses": int(b["blesses"]), "victimes": int(b["victimes"]),
		"arbres": int(b["arbres"]), "metal": int(b["metal"]), "gisements": int(b["gisements"]), "magnitude": m.magnitude}
	var parts: Array[String] = []
	for item: Array in [["batiments", "bâtiment touché", "bâtiments touchés"], ["detruits", "détruit", "détruits"],
			["blesses", "habitant blessé", "habitants blessés"], ["arbres", "arbre arraché ou en feu", "arbres arrachés ou en feu"]]:
		var n: int = int(b[item[0]])
		if n > 0:
			parts.append("%d %s" % [n, item[1] if n == 1 else item[2]])
	var text: String = "La pluie de météorites est finie %s : %d impacts" % [vars["ou"], int(b["impacts"])]
	if not parts.is_empty():
		text += ", " + ", ".join(PackedStringArray(parts))
	notify(ToastStack.Category.ALERT, text, m.position)
	if int(b["victimes"]) > 0:
		notify(ToastStack.Category.ALERT, "%d habitant%s tué%s par les météorites" % [b["victimes"],
			"s" if int(b["victimes"]) > 1 else "", "s" if int(b["victimes"]) > 1 else ""], m.position)
	var first: ResourceNode = null
	for v: ResourceNode in m.veins:
		if is_instance_valid(v):
			first = v
			break
	if first != null:
		notify(ToastStack.Category.PRODUCTION, "Du métal céleste au fond des cratères : %d à extraire" % int(b["metal"]),
			first.position, ICON_METAL)
	narrate("meteores_finie", vars)
	m.queue_free()

## Reprend une pluie sauvegardée, là où elle en était.
func restore_shower(d: Dictionary) -> MeteorShower:
	var m := MeteorShower.new()
	m.setup(self, Vector2(float(d.get("x", 0.0)), float(d.get("y", 0.0))), int(d.get("magnitude", 3)),
		apocalypses.rng if apocalypses != null else RandomNumberGenerator.new())
	m.load_dict(d)
	_add_shower(m)
	return m

## Reprend un cratère sauvegardé.
func restore_crater(d: Dictionary) -> Crater:
	var c := Crater.new()
	c.name = "Cratere"
	c.setup(Vector2(float(d.get("x", 0.0)), float(d.get("y", 0.0))), float(d.get("rayon", 2.0)),
		float(d.get("vie", 300.0)), int(d.get("graine", 0)))
	c.age = float(d.get("age", 0.0))
	_map_container.add_child(c)
	_craters.append(c)
	return c

# --- La faille (demande du PO du 20/12 : un cataclysme) --------------------------------------
## Les failles ouvertes par les séismes : elles restent toute la partie.
var _faults: Array[Cracks] = []
## Les tuiles qu'elles touchent : on n'y bâtit plus, rien n'y pousse.
var _fault_tiles: Dictionary = {}

## Largeur de la faille, en mètres : de « largeur_min » à magnitude 1 à
## « largeur_max » à magnitude 5.
static func fault_width(magnitude: int) -> float:
	var lo: float = Apocalypses.num("seisme", "largeur_min", 2.0)
	var hi: float = Apocalypses.num("seisme", "largeur_max", 3.5)
	return lerpf(lo, hi, clampf((magnitude - 1) / 4.0, 0.0, 1.0))

## Ce que les vibrations retirent à l'entretien d'un bâtiment (0 à 1) : une
## part par point de magnitude, moins loin de l'épicentre. Un bâtiment
## fragilisé subit plus de dégâts ensuite (coefficient de destruction).
static func quake_wear(e: Apocalypses.Event, b: Building) -> float:
	return Apocalypses.num("seisme", "fragilise", 0.05) * e.magnitude * quake_falloff(e, b.position)

## La faille s'arrête devant la Maison commune (une tuile de marge) : sans
## elle, la partie serait perdue d'un coup, sans rien pouvoir y faire.
## Les tuiles où la faille ne va pas : autour de la Maison commune. L'eau,
## elle, l'arrête (Cracks._walk) : la faille entame la rive et se remplit.
func _fault_forbidden(tile: Vector2i) -> bool:
	return _town_center != null and is_instance_valid(_town_center) and not _town_center.is_ruined() \
		and tc_free_distance(tile) <= 4

## Le point de départ de la faille : l'épicentre, ou, s'il tombe sur la
## Maison commune, juste à côté, du même côté.
func fault_origin(center: Vector2) -> Vector2:
	# un épicentre dans l'eau : la faille part de la rive, vers le village
	if is_water_at(center):
		var toward: Vector2 = _town_center.position if _town_center != null and is_instance_valid(_town_center) \
			else _tile_to_screen(MAP_W / 2, MAP_H / 2)
		center = land_point(center, toward)
	var t: Vector2 = IsoUtils.screen_to_tile(center)
	if not _fault_forbidden(IsoUtils.round_tile(t)):
		return center
	var tc: Vector2 = IsoUtils.screen_to_tile(_town_center.position)
	var away: Vector2 = t - tc
	if away.length() < 0.1:
		away = Vector2(1.0, 1.0)
	var out: Vector2 = tc + away.normalized() * 7.5
	return IsoUtils.tile_to_screen(out.x, out.y)

## La faille s'ouvre : ses cases deviennent infranchissables, ses tuiles
## interdites ; ce qui est sur son chemin est englouti (bâtiments, arbres,
## rochers, personnages), et ses débris sont rejetés sur les bords, à
## ramasser. Renvoie le bilan.
func _open_fault(f: Cracks, rng: RandomNumberGenerator) -> Dictionary:
	_map_container.add_child(f)
	_register_fault(f)
	var in_fault: Dictionary = {}
	for t: Vector2i in f.tiles():
		in_fault[t] = true
	var out: Dictionary = {"batiments": 0, "victimes": 0, "arbres": 0, "tas": 0, "piles": [], "butin": {}}
	# ce que la faille rejette : [type, quantité, d'où]
	var loot: Array = []
	var share_b: float = Apocalypses.num("seisme", "debris_batiment", 0.5)
	var share_r: float = Apocalypses.num("seisme", "debris_ressource", 0.6)
	for b: Building in _buildings.duplicate():
		if not is_instance_valid(b) or b.is_ruined() or b == _town_center:
			continue
		var hit: bool = false
		for t: Vector2i in b.tiles:
			if in_fault.has(t):
				hit = true
				break
		if not hit:
			continue
		out["batiments"] = int(out["batiments"]) + 1
		# un bâtiment rend ses matériaux, un chantier ce qui en était bâti
		var cost: Dictionary = b.get_cost() if b.built else Costs.scaled_down(b.get_cost(), b.progress())
		for res: String in cost:
			var type: int = {"bois": ResourceNode.Type.WOOD, "pierre": ResourceNode.Type.STONE,
				"or": ResourceNode.Type.GOLD}.get(res, -1)
			if type >= 0 and int(cost[res]) > 0:
				loot.append([type, ceili(float(cost[res]) * share_b), b.position])
		_swallow_building(b)
	for n: ResourceNode in _resource_nodes.duplicate():
		if not is_instance_valid(n) or n.farm != null:
			continue
		if not in_fault.has(IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position))):
			continue
		if not n.is_depleted() and n.resource_type != ResourceNode.Type.FOOD:
			loot.append([int(n.resource_type), ceili(float(n.quantity) * share_r), n.position])
		if n.is_tree():
			out["arbres"] = int(out["arbres"]) + 1
		SaveGame._remove_resource(self, n)
	# les arbres autour tombent aussi (recette en ligne du 20/12 : en forêt,
	# la faille restait cachée sous les cimes) ; ils laissent leur souche
	var reach: float = f.half_width_tiles() + Echelle.tiles(Apocalypses.num("seisme", "arbres_abattus", 8.0))
	for n: ResourceNode in _resource_nodes.duplicate():
		if not is_instance_valid(n) or not n.is_tree() or n.is_depleted():
			continue
		if f.tile_distance(IsoUtils.screen_to_tile(n.position)) > reach:
			continue
		loot.append([int(ResourceNode.Type.WOOD), ceili(float(n.quantity) * share_r), n.position])
		if n.topple():
			out["arbres"] = int(out["arbres"]) + 1
	# ceux qui sont dans la faille y tombent (pas ceux qui sont à l'abri) ;
	# leur corps reste au bord
	for node: Node in _units_container.get_children():
		var u := node as Unit
		if u == null or u.is_dead() or u.is_sheltered() or u is Witch or not f.contains(u.position, 0.3):
			continue
		u.position = f.nearest_edge(u.position, 0.6)
		u.health.kill(null)
		if u.faction == Unit.Faction.PLAYER and u is Human:
			out["victimes"] = int(out["victimes"]) + 1
	var piles: Array[ResourceNode] = _drop_debris(f, loot)
	var butin: Dictionary = {}
	for p: ResourceNode in piles:
		var res: String = ["bois", "or", "nourriture", "pierre", "metal"][p.resource_type]
		butin[res] = int(butin.get(res, 0)) + p.quantity
	out["piles"] = piles
	out["tas"] = piles.size()
	out["butin"] = butin
	return out

## La faille avale ce bâtiment. Un bâtiment terminé s'effondre et reste en
## ruine sur la faille (décision du PO du 20/12 : « le cerveau interprète »),
## un chantier disparaît. Une ferme, elle, n'a pas de ruine à montrer : sa
## ruine ressemblait à un champ en chaume intact par-dessus le trou (recette
## en ligne du 20/12) ; elle disparaît avec son champ, il ne reste que ses
## débris au bord.
func _swallow_building(b: Building) -> void:
	var farm := b as Farm
	if farm == null:
		if b.built:
			b.collapse()
		else:
			b.health.take_damage(b.health.hp + 1.0)
		return
	# le séisme raconte : pas de récit « détruite » pour la ferme
	b.has_collapsed = b.built
	b.health.take_damage(b.health.hp + 1.0)
	if not is_instance_valid(b) or b.is_queued_for_deletion():
		return  # un chantier détruit est déjà retiré
	if farm.field != null and is_instance_valid(farm.field):
		SaveGame._remove_resource(self, farm.field)
		farm.field = null
	_unregister_building(b)
	b.queue_free()

## Vrai si ce bâtiment a été avalé par une faille (ou n'existe plus).
static func is_gone(b: Variant) -> bool:
	return b == null or not is_instance_valid(b) or (b as Object as Node).is_queued_for_deletion()

## La faille entre dans la partie (ouverte, ou reprise d'une sauvegarde).
func _register_fault(f: Cracks) -> void:
	if path_grid != null and not _blocking.has(f):
		var cells: Array[Vector2i] = f.blocked_cells()
		_blocking[f] = cells
		path_grid.block_cells(cells, 1)
	for t: Vector2i in f.tiles():
		_fault_tiles[t] = true
	_faults.append(f)

## Les failles de la partie.
func get_faults() -> Array[Cracks]:
	return _faults

## Où l'eau entre dans la faille (pour le bruit de l'eau) : le premier point
## qui touche l'eau.
func _fault_mouth(f: Cracks) -> Vector2:
	for li in f.tile_lines.size():
		var pts: PackedVector2Array = f.tile_lines[li]
		for i in pts.size():
			if f._flow[li][i] == 0.0:
				return IsoUtils.tile_to_screen(pts[i].x, pts[i].y)
	return f.position

## Vrai si ce point est dans une faille.
func in_fault(world_pos: Vector2) -> bool:
	if not _fault_tiles.has(IsoUtils.round_tile(IsoUtils.screen_to_tile(world_pos))):
		return false
	for f: Cracks in _faults:
		if f.contains(world_pos):
			return true
	return false

## Reprend une faille sauvegardée : déjà ouverte, rien à engloutir.
func restore_fault(d: Dictionary) -> Cracks:
	var f := Cracks.new()
	f.name = "Faille"
	f.restore_fault(Vector2(float(d.get("x", 0.0)), float(d.get("y", 0.0))), d.get("lignes", []),
		int(d.get("magnitude", 3)), float(d.get("largeur", fault_width(3))), is_water_tile)
	_map_container.add_child(f)
	_register_fault(f)
	return f

## Les débris rejetés sur les bords de la faille, au plus près de ce qu'ils
## étaient : des tas de « tas » unités au plus, sur des tuiles libres.
func _drop_debris(f: Cracks, loot: Array) -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	var per_pile: int = maxi(1, int(Apocalypses.num("seisme", "tas", 60.0)))
	var spots: Array[Vector2] = f.points_beside(1.0)
	for item: Array in loot:
		var left: int = int(item[1])
		var near: Vector2 = item[2]
		var by_dist: Array[Vector2] = spots.duplicate()
		by_dist.sort_custom(func(a: Vector2, b: Vector2) -> bool:
			return a.distance_squared_to(near) < b.distance_squared_to(near))
		for spot: Vector2 in by_dist:
			if left <= 0:
				break
			var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(spot))
			if not _debris_tile_ok(tile):
				continue
			var q: int = mini(per_pile, left)
			out.append(_add_resource(int(item[0]) as ResourceNode.Type, tile, false, TreeSizes.DEFAULT,
				TreeSizes.DEFAULT_SPECIES, q))
			left -= q
	return out

func _debris_tile_ok(tile: Vector2i) -> bool:
	if tile.x < 1 or tile.y < 1 or tile.x >= MAP_W - 1 or tile.y >= MAP_H - 1:
		return false
	if _occupied_tiles.has(tile) or _fault_tiles.has(tile):
		return false
	var at: Vector2 = _tile_to_screen(tile.x, tile.y)
	if path_grid != null and path_grid.is_blocked_at(at):
		return false
	return not is_behind_town_center(at)

## Les filons ouverts le long des fissures (décision du PO) : or et pierre,
## sur des tuiles libres, ni sous un bâtiment ni sous un personnage.
func open_veins(cracks: Cracks, magnitude: int, rng: RandomNumberGenerator) -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	var wanted: int = roundi(Apocalypses.num("seisme", "filons", 0.5) * magnitude)
	var spots: Array[Vector2] = cracks.points_beside(2.0) if cracks.persistent else cracks.points_along()
	spots.reverse()  # du bout des fissures vers l'épicentre
	for at: Vector2 in spots:
		if out.size() >= wanted:
			break
		var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(at))
		if not _vein_tile_ok(tile):
			continue
		var type: ResourceNode.Type = ResourceNode.Type.GOLD if out.size() % 2 == 0 else ResourceNode.Type.STONE
		if rng.randf() < 0.3:
			type = ResourceNode.Type.STONE if type == ResourceNode.Type.GOLD else ResourceNode.Type.GOLD
		out.append(_add_resource(type, tile))
	return out

func _vein_tile_ok(tile: Vector2i) -> bool:
	if tile.x < 1 or tile.y < 1 or tile.x >= MAP_W - 1 or tile.y >= MAP_H - 1:
		return false
	if _occupied_tiles.has(tile) or _fault_tiles.has(tile) or not _is_resource_tile_allowed(tile):
		return false
	var at: Vector2 = _tile_to_screen(tile.x, tile.y)
	if path_grid != null and path_grid.is_blocked_at(at):
		return false
	if is_behind_town_center(at):
		return false
	for node: Node in _units_container.get_children():
		var u := node as Unit
		if u != null and not u.is_dead() and u.position.distance_to(at) < 48.0:
			return false
	for c: Cave in _caves:
		if is_instance_valid(c) and c.position.distance_to(at) < 160.0:
			return false
	return true

func _build_raids() -> void:
	raids = Raids.new()
	raids.name = "Vagues"
	raids.setup(self, Waves.make(difficulty), map_rng("vagues"))
	add_child(raids)
	raids.warned.connect(_on_wave_warned)
	raids.started.connect(_on_wave_started)
	raids.repelled.connect(_on_wave_repelled)
	raids.all_repelled.connect(_on_all_repelled)

# -------------------------------------------------------------------------------
# Le camp ennemi (#80) : le mode Conquête
# -------------------------------------------------------------------------------
## Le camp ennemi de la Conquête, ou null.
# -------------------------------------------------------------------------------
# La sorcière de la forêt (#183)
# -------------------------------------------------------------------------------
## Elle vit dans sa forêt et vient au village (seulement avec les
## apocalypses) ; null sinon.
var forest_witch: ForestWitch = null
## Sa couleur sur la mini-carte : le violet de sa robe.
const WITCH_COLOR: Color = Color8(150, 80, 190)

func build_forest_witch() -> ForestWitch:
	if forest_witch != null:
		return forest_witch
	forest_witch = ForestWitch.new()
	forest_witch.name = "SorciereDeLaForet"
	forest_witch.setup(self, map_rng("sorciere"))
	add_child(forest_witch)
	forest_witch.settled.connect(_on_witch_settled)
	forest_witch.visit_started.connect(_on_witch_visit)
	forest_witch.charmed.connect(_on_witch_charmed)
	forest_witch.chased.connect(_on_witch_chased)
	return forest_witch

func _witch_vars() -> Dictionary:
	var at: Vector2 = forest_witch.hut.position if forest_witch.hut != null and is_instance_valid(forest_witch.hut) \
		else (forest_witch.witch.position if forest_witch.witch != null else Vector2.ZERO)
	return {"direction": direction_text(at - _town_center.position) if _town_center != null else "",
		"distance": roundi(forest_witch.distance)}

## Elle s'installe (la première fois, ou plus loin après avoir été chassée).
func _on_witch_settled(hut: WitchHut) -> void:
	if _loading or game_over:
		return
	var vars: Dictionary = _witch_vars()
	var first: bool = forest_witch.settled_count <= 1
	notify(ToastStack.Category.ALERT, ("Une sorcière s'est installée dans la forêt, %s" if first
		else "La sorcière s'est réinstallée plus loin, %s") % vars["direction"], hut.position)
	if _mini_map != null:
		_mini_map.ping(hut.position, BERRY_PING_SECONDS)
	narrate("sorciere_installee" if first else "sorciere_revient", vars)

func _on_witch_visit() -> void:
	if game_over or forest_witch.witch == null:
		return
	notify(ToastStack.Category.ALERT, "La sorcière sort de la forêt et vient au village", forest_witch.witch.position)
	narrate("sorciere_visite", _witch_vars())

func _on_witch_charmed(h: Human) -> void:
	if game_over:
		return
	narrate("sorciere_amadoue", h.name_vars(), h)

func _on_witch_chased(by_hut: bool) -> void:
	if game_over:
		return
	notify(ToastStack.Category.PRODUCTION, "La sorcière s'enfuit : elle ira s'installer plus loin",
		forest_witch.witch.position if forest_witch.witch != null and is_instance_valid(forest_witch.witch) else Vector2.INF)
	narrate("sorciere_hutte_cassee" if by_hut else "sorciere_chassee", {"absence": EndScreen.duration_text(
		ForestWitch.num("foret", "absence", 240.0))})

var enemy_camp: EnemyCamp = null
const MSG_SIEGE_NOBODY: String = "Personne dans la sélection ne peut attaquer"

## Pose le camp ennemi à l'autre bout de la carte (la place réservée par le
## plan, sinon le coin le plus éloigné), avec sa palissade et ses gardes.
func _spawn_enemy_camp(at: Vector2i = Vector2i(-1, -1)) -> EnemyCamp:
	if difficulty == "":
		difficulty = Settings.difficulty
	var top: Vector2i = at
	if top.x < 0:
		top = plan.camp_top if plan != null and plan.camp_top.x >= 0 else EnemyCamp.site_for(TC_TILE, Vector2i(MAP_W, MAP_H))
	enemy_camp = EnemyCamp.new()
	enemy_camp.name = "CampEnnemi"
	# la ville ennemie de l'Histoire a sa propre section dans camp_ennemi.cfg
	enemy_camp.setup(self, MODE_STORY if mode == MODE_STORY else difficulty, top, TC_TILE)
	add_child(enemy_camp)
	enemy_camp.build()
	enemy_camp.warned.connect(_on_camp_warned)
	enemy_camp.launched.connect(_on_camp_launched)
	enemy_camp.sailed.connect(_on_camp_sailed)
	enemy_camp.port_lost.connect(_on_camp_port_lost)
	enemy_camp.repelled.connect(_on_camp_repelled)
	enemy_camp.producer_lost.connect(_on_camp_producer_lost)
	enemy_camp.fallen.connect(_on_camp_fallen)
	return enemy_camp

## Retire ce qui pousse sur ce rectangle de tuiles (arbres, rochers, baies).
func clear_area(top: Vector2i, size: Vector2i) -> void:
	for n: ResourceNode in _resource_nodes.duplicate():
		if not is_instance_valid(n):
			continue
		var t: Vector2i = SaveGame.tile_of(n)
		if t.x >= top.x and t.y >= top.y and t.x < top.x + size.x and t.y < top.y + size.y:
			SaveGame._remove_resource(self, n)

## Un bâtiment du camp ennemi, terminé, à ce coin d'emprise. `links` : les
## voisins d'un pieu de palissade.
func add_camp_building(type_id: String, top: Vector2i, camp: int, links: int = 3, material: String = "bois") -> Building:
	var n: int = BuildingCatalog.footprint_tiles(type_id)
	var b: Building = BuildingCatalog.instantiate(type_id, material)
	b.setup(type_id, false, material)
	b.faction = camp
	if b is Palisade:
		(b as Palisade).links = links
	b.position = footprint_center(top, n)
	_units_container.add_child(b)
	_register_building(b, footprint_tiles(top, n))
	return b

## Clic droit (ou tap) sur un bâtiment d'un autre camp : la sélection
## l'attaque (#56, #80).
func order_siege(b: Building) -> Array[Human]:
	var attackers: Array[Human] = []
	for v: Human in _selected_units:
		if v.attack_building(b):
			attackers.append(v)
	if attackers.is_empty():
		notify(ToastStack.Category.REFUSAL, MSG_SIEGE_NOBODY)
	else:
		_order_reply("ordre_assaut", attackers)
	return attackers

func _camp_vars(i: int = -1) -> Dictionary:
	var vars: Dictionary = {"direction": direction_text(enemy_camp.centre() - _town_center.position) if _town_center != null else "",
		"distance": roundi(Echelle.ground_distance(enemy_camp.centre(), _town_center.position)) if _town_center != null else 0,
		"delai": EndScreen.duration_text(EnemyCamp.warning())}
	if i >= 0:
		vars["numero"] = i + 1
		vars["composition"] = Waves.describe(enemy_camp.ready_composition(i))
	return vars

## Le camp ennemi présenté : sa direction (le toast y mène), le signal sur
## la mini-carte et l'objectif.
func _announce_camp() -> void:
	if enemy_camp == null or game_over:
		return
	var vars: Dictionary = _camp_vars()
	notify(ToastStack.Category.ALERT, "Le camp ennemi est %s" % vars["direction"], enemy_camp.centre())
	if _mini_map != null:
		_mini_map.ping(enemy_camp.centre(), BERRY_PING_SECONDS)
	narrate("objectif_conquete", vars)

func _on_camp_warned(i: int, comp: Dictionary) -> void:
	if comp.is_empty() or game_over:
		return
	var vars: Dictionary = _camp_vars(i)
	notify(ToastStack.Category.ALERT, "Le camp ennemi prépare une attaque : %s dans %s" % [vars["composition"], vars["delai"]],
		enemy_camp.centre())
	market_shock("annonce")
	narrate("camp_prepare", vars)

func _on_camp_launched(i: int, group: Array) -> void:
	if game_over:
		return
	var vars: Dictionary = _camp_vars(i)
	var at: Vector2 = (group[0] as Node2D).position if not group.is_empty() else enemy_camp.centre()
	notify(ToastStack.Category.ALERT, "Une attaque sort du camp ennemi : %s" % vars["composition"], at)
	market_shock("arrivee")
	narrate("camp_attaque", vars)

func _on_camp_repelled(i: int) -> void:
	if game_over:
		return
	market_relief()
	notify(ToastStack.Category.PRODUCTION, "Attaque %d repoussée" % (i + 1))
	narrate("camp_attaque_repoussee", _camp_vars(i))
	celebrate_village("l'attaque est repoussée")

## Un bâtiment ennemi tombe : la palissade s'ouvre, une caserne ne forme
## plus personne.
func _on_foe_building_destroyed(b: Building) -> void:
	_building_alerts.erase(b)
	if b is Palisade:
		_unblock(b)  # la brèche : on passe par là
		return
	if _loading:
		return  # une partie reprise (#152) : rien à raconter
	if b is WitchHut:
		_unblock(b)
		if forest_witch != null and forest_witch.hut == b:
			forest_witch.on_hut_lost(b)
		return
	notify(ToastStack.Category.PRODUCTION, "%s est détruit%s" % [b.the_name(true), b.e()], b.position)

func _on_camp_producer_lost(b: Building) -> void:
	if _loading:
		return  # une partie reprise (#152) : rien à raconter
	if game_over or enemy_camp.producers_left() == 0:
		return
	narrate("camp_batiment_detruit", {"Batiment": b.the_name(true), "be": b.e(),
		"classe": enemy_camp.forms_text(b, " ni d'"), "reste": enemy_camp.producers_left()})

func _on_camp_fallen() -> void:
	if mode == MODE_STORY:
		return  # la fin de la mission, pas de la partie (StoryGuide)
	end_game(true, "La caserne et l'écurie ennemies sont détruites : le camp ne lancera plus d'attaque.")

func _wave_vars(i: int, side: String) -> Dictionary:
	var by: String = Waves.SIDE_NAMES.get(side, side)
	if raids.landing_of(i) != Vector2.INF:
		by = "la mer, %s" % direction_text(raids.landing_of(i) - _town_center.position)
	return {"numero": i + 1, "total": raids.waves.count(), "cote": by,
		"composition": Waves.describe(raids.waves.composition(i)),
		"delai": EndScreen.duration_text(Waves.warning()), "reste": raids.waves.count() - i - 1}

func _on_wave_warned(i: int, side: String) -> void:
	if music != null:
		music.wave_warned()
	var vars: Dictionary = _wave_vars(i, side)
	var beach: Vector2 = raids.landing_of(i)
	notify(ToastStack.Category.ALERT, "Une vague ennemie approche par %s : dans %s" % [vars["cote"], vars["delai"]], beach)
	if beach != Vector2.INF and _mini_map != null:
		_mini_map.ping(beach, BERRY_PING_SECONDS)
	market_shock("annonce")
	narrate("raid_mer_annonce" if beach != Vector2.INF else "vague_annoncee", vars)

func _on_wave_started(i: int, side: String) -> void:
	if music != null:
		music.wave_started()
	var vars: Dictionary = _wave_vars(i, side)
	var t: Vector2i = raids.spawn_tile(side)
	var at: Vector2 = _tile_to_screen(t.x, t.y)
	var by_sea: bool = raids.landing_of(i) != Vector2.INF
	if by_sea and not raids._alive[i].is_empty():
		at = (raids._alive[i][0] as Human).position
	notify(ToastStack.Category.ALERT, "La vague %d sur %d arrive par %s" % [i + 1, raids.waves.count(), vars["cote"]], at)
	if by_sea:
		_raid_in_sight(raids.landing_of(i))
	market_shock("arrivee")
	narrate("raid_mer_arrivee" if by_sea else "vague_arrivee", vars)

# --- Le raid par la mer (#230) ------------------------------------------------------
## Des voiles à l'horizon : la plage visée clignote sur la mini-carte, et
## l'habitant le plus proche de la côte donne l'alarme.
func _raid_in_sight(beach: Vector2) -> void:
	if _mini_map != null:
		_mini_map.ping(beach, BERRY_PING_SECONDS)
	var watcher: Human = null
	for h: Human in _villagers:
		if is_instance_valid(h) and h.visible and not h.is_dead() \
				and (watcher == null or h.position.distance_to(beach) < watcher.position.distance_to(beach)):
			watcher = h
	if watcher != null:
		speak(watcher, "voiles_ennemies")

## Une barque a débarqué son monde.
func raid_landed(at: Vector2, count: int) -> void:
	if game_over:
		return
	notify(ToastStack.Category.ALERT, "Débarquement : %d ennemi%s sur la plage" % [count, "s" if count > 1 else ""], at)
	narrate("raid_mer_debarque", {"nombre": count, "s": "s" if count > 1 else ""})

## Une barque pleine a coulé : les noyés ne se battront pas.
func raid_boat_sunk(at: Vector2, saved: int, drowned: int) -> void:
	tally["barques"] = int(tally.get("barques", 0)) + 1
	if game_over:
		return
	var text: String = "Une barque ennemie a coulé"
	if drowned > 0:
		text += " : %d noyé%s" % [drowned, "s" if drowned > 1 else ""]
	elif saved > 0:
		text += ", mais ses hommes ont regagné la rive"
	notify(ToastStack.Category.PRODUCTION, text, at)
	narrate("raid_mer_coule", {"noyes": drowned, "sauves": saved, "nage": roundi(Boat.SWIM_METRES)})

func _on_camp_sailed(i: int, _group: Array, landing: Vector2) -> void:
	if game_over:
		return
	var vars: Dictionary = _camp_vars(i)
	vars["cote"] = "la mer, %s" % direction_text(landing - _town_center.position)
	notify(ToastStack.Category.ALERT, "Un raid quitte le port ennemi : %s" % vars["composition"], enemy_camp.port.position)
	_raid_in_sight(landing)
	market_shock("arrivee")
	narrate("camp_attaque_mer", vars)

func _on_camp_port_lost() -> void:
	if not _loading and not game_over:
		narrate("camp_port_detruit", _camp_vars())

func _on_wave_repelled(i: int) -> void:
	if game_over:
		return
	var vars: Dictionary = _wave_vars(i, raids.sides[i])
	market_relief()
	notify(ToastStack.Category.PRODUCTION, "Vague %d sur %d repoussée" % [i + 1, raids.waves.count()])
	if music != null:
		music.wave_repelled()
	if raids.repelled_count < raids.waves.count():
		narrate("vague_repoussee", vars)
		celebrate_village("la vague est repoussée")

func _on_all_repelled() -> void:
	end_game(true, "Les %d vagues sont repoussées : le village a tenu bon." % raids.waves.count())

## « 9:05 » : minutes et secondes.
static func clock_text(seconds: float) -> String:
	var s: int = maxi(0, ceili(seconds))
	@warning_ignore("integer_division")
	return "%d:%02d" % [s / 60, s % 60]

## Le texte de l'objectif, en haut de l'écran.
func goal_text() -> String:
	if mode == MODE_SURVIVAL and raids != null:
		var total: int = raids.waves.count()
		var parts: Array[String] = []
		var t: float = raids.time_to_next()
		if raids.finished:
			parts.append("Toutes les vagues sont repoussées")
		elif t >= 0.0:
			parts.append("Survie : vague %d sur %d dans %s" % [raids.next + 1, total, clock_text(t)])
		else:
			parts.append("Survie : dernière vague")
		var left: int = raids.foes_left()
		if left > 0:
			parts.append("%d ennemi%s" % [left, "s" if left > 1 else ""])
		return " · ".join(parts)
	if mode == MODE_CONQUEST and enemy_camp != null:
		# deux lignes : le but, puis la menace (recette du sprint 20 : passé à
		# la ligne n'importe où, le texte en prenait trois)
		var left: int = enemy_camp.producers_left()
		if enemy_camp.finished:
			return "Le camp ennemi est détruit"
		var parts: Array[String] = ["attaque dans %s" % clock_text(enemy_camp.time_to_next())]
		# les gardes restent au camp : seuls comptent ceux qui marchent
		var marching: int = enemy_camp.attackers_left()
		if marching > 0:
			parts.append("%d assaillant%s" % [marching, "s" if marching > 1 else ""])
		return "Conquête : %d bâtiment%s à abattre\n%s" % [left, "s" if left > 1 else "", " · ".join(parts)]
	if mode == MODE_PEACEFUL:
		var parts: Array[String] = []
		for p: Array in GameModes.PARTS:
			var target: int = GameModes.target(p[0])
			parts.append("%d/%d %s" % [mini(peaceful_count(p[0]), target), target, p[2] if target <= 1 else p[3]])
		return "Objectif : " + " · ".join(parts)
	return ""

## Village paisible (#145) : où en est une partie de l'objectif. La
## population, ou les bâtiments de ce type terminés et debout.
func peaceful_count(key: String) -> int:
	for p: Array in GameModes.PARTS:
		if p[0] != key:
			continue
		if str(p[1]) == "":
			return population_used()
		var n: int = 0
		for b: Building in _buildings:
			if b.type_id == str(p[1]) and b.built and not b.is_ruined():
				n += 1
		return n
	return 0

## Les parties de l'objectif déjà saluées par le narrateur.
var _parts_told: Dictionary = {}

## Village paisible : chaque partie atteinte est saluée une fois ; tout
## l'objectif atteint, la partie est gagnée.
func _check_peaceful() -> void:
	var all_done: bool = true
	for p: Array in GameModes.PARTS:
		var target: int = GameModes.target(p[0])
		var done: bool = peaceful_count(p[0]) >= target
		all_done = all_done and done
		if done and not _parts_told.has(p[0]):
			_parts_told[p[0]] = true
			var part: String = GameModes.part_text(p, target)
			notify(ToastStack.Category.PRODUCTION, "Objectif : %s, c'est fait" % part)
			narrate("objectif_partie", {"partie": part})
	if all_done:
		end_game(true, "Le village compte %s : l'objectif est atteint." % GameModes.goal_text())

func _update_goal() -> void:
	if mode == MODE_PEACEFUL and not game_over:
		_check_peaceful()
	if _goal_label != null and _goal_label.visible:
		_goal_label.text = Encyclopedia.french_spacing(goal_text())

## Fin de la partie : le jeu s'arrête derrière l'écran de fin.
## Le village a disparu (demande du PO du 20/12) : plus un habitant, et
## plus moyen d'en faire venir (pas de bâtiment debout qui produise et dont
## on puisse payer le prix, personne en route dans une file).
func village_gone() -> bool:
	if not _villagers.is_empty():
		return false
	for b: Building in _buildings:
		if not is_instance_valid(b) or not b.is_own() or not b.built or b.is_ruined():
			continue
		if b.get_queue_size() > 0:
			return false
		for class_id: String in b.get_products():
			if can_afford(UnitStats.production_cost(class_id)):
				return false
	return true

## Le village a disparu : la partie s'arrête. En mode Cataclysme (sans
## objectif), un écran de fin « Le village a disparu » ; ailleurs, la défaite.
func _check_village_gone() -> void:
	if game_over or _loading or mode == MODE_TUTORIAL or not village_gone():
		return
	if mode == MODE_CATACLYSM:
		end_game(false, "Plus un habitant, et plus personne pour en faire venir : le cataclysme a eu raison du village.",
			"Le village a disparu")
	else:
		end_game(false, "Plus un habitant, et plus de quoi en faire venir : le village s'est éteint.")

## `keep` : la partie enregistrée reste (le mode Histoire attend sa suite).
func end_game(won: bool, reason: String, title: String = "", keep: bool = false) -> void:
	if game_over:
		return
	game_over = true
	victory = won
	if music != null:
		music.game_over(won)
	# la partie est finie : plus rien à reprendre (#152)
	if autosave and not keep:
		SaveGame.delete()
	var lines: Array[String] = summary_lines()
	narrate("victoire" if won else "defaite", {"duree": EndScreen.duration_text(_clock)})
	_update_goal()
	_end_screen.show_end(won, reason, lines, title, keep)
	get_tree().paused = true

## « Continuer librement » : la partie gardée reprend derrière l'écran de fin.
func play_on() -> void:
	game_over = false
	_end_screen.visible = false
	clock.rate = 1.0
	if music != null:
		music.play("calme")
	_apply_pause()

## Le bilan : durée, mode, puis ce que la partie a laissé dans la chronique.
func summary_lines() -> Array[String]:
	var lines: Array[String] = []
	lines.append("Durée : %s" % EndScreen.duration_text(_clock))
	var mode_line: String = "Mode : %s" % MODE_NAMES.get(mode, mode)
	if mode == MODE_SURVIVAL or mode == MODE_CONQUEST:
		mode_line += " (%s)" % Waves.name_of(difficulty).to_lower()
	lines.append(mode_line)
	if raids != null:
		lines.append("Vagues repoussées : %d sur %d" % [raids.repelled_count, raids.waves.count()])
		lines.append("Ennemis abattus : %d" % int(tally["ennemis"]))
	if enemy_camp != null and mode != MODE_STORY:
		var total: int = enemy_camp.producers.size()
		lines.append("Camp ennemi : %d bâtiment%s sur %d détruit%s" % [total - enemy_camp.producers_left(),
			"s" if total - enemy_camp.producers_left() > 1 else "", total, "s" if total - enemy_camp.producers_left() > 1 else ""])
		lines.append("Attaques du camp : %d · repoussées : %d" % [enemy_camp.launched_count, enemy_camp.repelled_count])
		lines.append("Ennemis abattus : %d" % int(tally["ennemis"]))
	if int(tally.get("barques", 0)) > 0:
		lines.append("Barques ennemies coulées : %d" % int(tally["barques"]))
	lines.append("Habitants : %d" % population_used())
	lines.append("Recrues : %d · morts : %d" % [int(tally["recrues"]), int(tally["morts"])])
	lines.append("Bâtiments construits : %d" % int(tally["batiments"]))
	# le dernier grand moment de la chronique
	for k in range(_narrator.chronicle.size() - 1, -1, -1):
		var e: Narrator.Entry = _narrator.chronicle[k]
		if e.event in ["town_center_detruit", "victoire", "defaite", "histoire_kevin"]:
			continue  # l'écran de fin le dit déjà
		if e.first or Recits.value("narrateur." + e.event, "important", false):
			lines.append("")
			lines.append("Dans la chronique : « %s »" % e.text)
			break
	return lines

func get_end_screen() -> EndScreen:
	return _end_screen

# -------------------------------------------------------------------------------
# La sauvegarde (#152)
# -------------------------------------------------------------------------------
## Faux : la partie ne s'enregistre pas (les tests, par défaut).
var autosave: bool = true
## Vrai pendant la reprise d'une partie : rien n'est raconté.
var _loading: bool = false
## Une sauvegarde toutes les minutes de jeu affiché (temps réel, hors pause).
const AUTOSAVE_SECONDS: float = 60.0
var _autosave_left: float = AUTOSAVE_SECONDS
## Le rappel du navigateur : onglet caché ou fermé (gardé pour qu'il vive).
var _web_hide_callback: Variant = null

func _setup_autosave() -> void:
	if not autosave or not OS.has_feature("web"):
		return
	_web_hide_callback = JavaScriptBridge.create_callback(func(_args: Array) -> void: save_now())
	var window: JavaScriptObject = JavaScriptBridge.get_interface("window")
	if window != null:
		window.godotSaveGame = _web_hide_callback
		JavaScriptBridge.eval("""
			(function(){
				function save(){ if (window.godotSaveGame) { window.godotSaveGame(); } }
				document.addEventListener('visibilitychange', function(){ if (document.hidden) { save(); } });
				window.addEventListener('pagehide', save);
			})();
		""")

func _tick_autosave(delta: float) -> void:
	if not autosave or game_over:
		return
	_autosave_left -= delta / maxf(0.01, Engine.time_scale)
	if _autosave_left <= 0.0:
		save_now()

## Enregistre la partie maintenant (pas pendant le tutoriel, ni après la fin).
func save_now() -> bool:
	_autosave_left = AUTOSAVE_SECONDS
	if not autosave:
		return false
	return SaveGame.save(self)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_now()
	# le défilement par les bords s'arrête quand la souris sort de la fenêtre
	elif what == NOTIFICATION_WM_MOUSE_EXIT or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_mouse_inside = false
	elif what == NOTIFICATION_WM_MOUSE_ENTER:
		_mouse_inside = true

## Un bâtiment de la partie reprise (#152) : chantier ou terminé, sans le
## payer ni le raconter.
func restore_building(type_id: String, top: Vector2i, material: String, done: bool) -> Building:
	if BuildingCatalog.sheet(type_id).is_empty():
		return null
	var n: int = BuildingCatalog.footprint_tiles(type_id)
	var b: Building = BuildingCatalog.instantiate(type_id, material)
	b.setup(type_id, not done, material)
	b.position = footprint_center(top, n)
	_units_container.add_child(b)
	_register_building(b, footprint_tiles(top, n))
	if done and b is Farm:
		_sow_field(b as Farm)
	return b

## Un humain de la partie reprise (#152) : sa fiche, son prénom, sa vie.
func restore_human(e: Dictionary) -> Human:
	var class_id: String = str(e.get("classe", "villageois"))
	# une sorcière du village (sprint 19) : on ne la produit plus (#183)
	if class_id == "sorciere":
		class_id = "villageois"
	var v: Human = _make_human("heros" if bool(e.get("heros", false)) else class_id)
	var stats: UnitStats = UnitStats.roll(class_id)
	var sheet: Dictionary = e.get("fiche", {})
	for k: Variant in (sheet.get("valeurs", {}) as Dictionary):
		stats.values[str(k)] = float(sheet["valeurs"][k])
	stats.brave = bool(sheet.get("courageux", stats.brave))
	stats.potential = float(sheet.get("potentiel", stats.potential))
	v.stats = stats
	v.first_name = str(e.get("prenom", ""))
	v.female = bool(e.get("fille", false))
	v.build_work = float(e.get("construit", 0.0))
	var l: Dictionary = e.get("vie", {})
	if not l.is_empty():
		var life := Life.new(stats)
		life.fatigue = float(l.get("fatigue", 0.0))
		life.fitness = float(l.get("sante", life.fitness))
		life.fed = bool(l.get("nourri", true))
		life.hunger = int(l.get("faim", 0))
		life.age = float(l.get("age", 0.0))
		life.lifespan = float(l.get("esperance", life.lifespan))
		life.base = (l.get("base", life.base) as Dictionary).duplicate()
		life.practice = (l.get("pratique", {}) as Dictionary).duplicate()
		life.aging_steps = int(l.get("vieillissement", 0))
		life._month_time = float(l.get("mois", 0.0))
		life._old_told = bool(l.get("vieux_dit", false))
		life._end_told = bool(l.get("fin_dite", false))
		v.life = life
	_adopt_human(v, SaveGame.to_v2(e.get("p")))
	v.health.hp = clampf(float(e.get("pv", v.health.max_hp)), 1.0, v.health.max_hp)
	var carry: Array = e.get("porte", [])
	if carry.size() == 2 and int(carry[1]) > 0:
		v._carry_type = int(carry[0])
		v._carry_amount = int(carry[1])
		v._carry_look = v._carry_type
	return v
