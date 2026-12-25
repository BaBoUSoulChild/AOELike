extends Node

## Base commune des tests automatisés. Chaque fichier `tests/test_*.gd` étend
## ce script et écrit ses vérifications dans `run()`. Le lanceur
## (`tests/run_tests.tscn`) crée une partie neuve pour chaque fichier.

## Dossier des captures d'écran ; vide = pas de captures (mode sans écran).
var shots_dir: String = ""
var game: Node2D = null
var cam: Camera2D = null
var passes: int = 0
var fails: int = 0

## À redéfinir : les vérifications du fichier.
func run() -> void:
	pass

## Nom court affiché devant chaque ligne du journal.
func suite_name() -> String:
	return get_script().resource_path.get_file().get_basename()

## À redéfinir : vrai pour une partie avec les meutes de sangliers (#42).
## Sans elles par défaut : rien ne vient gêner ce que le fichier vérifie.
func wants_wildlife() -> bool:
	return false

## À redéfinir : vrai pour une partie avec les buissons de baies (#103).
func wants_berries() -> bool:
	return false

## À redéfinir : vrai pour une partie où le temps change de lui-même (#58).
## Sans météo par défaut : grand soleil, rien ne ralentit.
func wants_weather() -> bool:
	return false

## À redéfinir : vrai pour une partie avec le décor vivant (#51) : nuages,
## oiseaux, papillons, détails. Sans lui par défaut.
func wants_ambience() -> bool:
	return false

## À redéfinir : vrai pour une partie avec les lapins et les cerfs (#51).
func wants_small_game() -> bool:
	return false

## À redéfinir : vrai pour une partie qui s'enregistre (#152). Sans
## sauvegarde par défaut : les tests n'écrasent pas la partie du joueur.
func wants_autosave() -> bool:
	return false

## À redéfinir : vrai pour une partie où les bâtiments s'usent (#55).
## Sans usure par défaut : les dégâts restent exacts (coefficient ×1).
func wants_wear() -> bool:
	return false

## À redéfinir : vrai pour une partie où les jauges de la vie bougent :
## fatigue (#65), santé et faim (#68). Sans elles par défaut : les
## rendements restent exacts.
func wants_gauges() -> bool:
	return false

## À redéfinir : vrai pour une partie où les animaux naissent et arrivent
## (#69). Sans eux par défaut : le nombre d'animaux reste fixe.
func wants_renewal() -> bool:
	return false

## À redéfinir : vrai pour une partie aux arbres de tailles et d'espèces
## variées (#126, #136).
## Sans elles par défaut : chaque arbre est un jeune chêne de 50 bois.
func wants_tree_sizes() -> bool:
	return false

## À redéfinir : vrai pour une partie où les personnages hors de l'écran ne
## sont plus animés (#130). Animés partout par défaut : un test regarde
## souvent un dessin loin de la caméra.
func wants_sleep() -> bool:
	return false

## À redéfinir : vrai pour une partie sur un paysage généré (#132) :
## forêts, collines, gisements. Sans lui par défaut : les ressources semées
## au hasard sur la petite carte des tests.
func wants_landscape() -> bool:
	return false

## À redéfinir : vrai pour une partie où la caméra glisse pour montrer une
## sélection cachée par les panneaux de gauche (#144). Immobile par défaut :
## un test place souvent la caméra lui-même.
func wants_reveal() -> bool:
	return false

## À redéfinir : vrai pour une partie où un villageois produit peut être un
## intellectuel (25/12). Sans eux par défaut : un villageois est un villageois.
func wants_scholars() -> bool:
	return false

## À redéfinir : le mode de jeu (#79, #145). « libre » par défaut : ni
## vagues, ni objectif, ni fin de partie ; rien ne vient gêner le fichier.
func wants_mode() -> String:
	return "libre"

## À redéfinir : la fréquence des apocalypses (#60). « jamais » par défaut :
## aucun séisme ne vient secouer un test qui ne les attend pas.
func wants_apocalypses() -> String:
	return "jamais"

## À redéfinir : la graine de la carte (#132). Fixe par défaut : une partie
## de test tire toujours la même carte.
func test_seed() -> int:
	return 20261216

## À redéfinir : la taille de la carte de la partie de test, en tuiles.
func test_map_size() -> Vector2i:
	return Vector2i(32, 32)

func start_game() -> void:
	# vitesse normale (#57), quel que soit le réglage gardé du joueur
	Settings.ensure_loaded()
	Settings.game_speed = Settings.Speed.NORMAL
	# narration complète : un test voit tout ce que le narrateur raconte
	Settings.narration = Settings.Narration.FULL
	# pas de défilement par les bords : la souris d'un test est n'importe où
	Settings.edge_scroll = false
	# climat tempéré (#72), quel que soit le réglage gardé du joueur
	Settings.climate = Settings.DEFAULT_CLIMATE
	# carte de test fixe (#124) : les tests ne dépendent pas de la taille
	# réglée pour le joueur
	Echelle.map_override = test_map_size()
	# pas de carte vivante derrière l'écran titre : la partie du test suffit
	TitleBackdrop.enabled = false
	game = (load("res://scenes/game/game.tscn") as PackedScene).instantiate()
	game.wildlife = wants_wildlife()
	game.berries = wants_berries()
	game.tree_sizes = wants_tree_sizes()
	game.start_zoom = 1.0
	game.wear = wants_wear()
	game.weather_changes = wants_weather()
	game.living_world = wants_ambience()
	game.small_game = wants_small_game()
	game.renewal = wants_renewal()
	game.sleep_offscreen = wants_sleep()
	game.landscape = wants_landscape()
	game.map_seed = test_seed()
	game.reveal_selection = wants_reveal()
	game.mode = wants_mode()
	game.scholars_enabled = wants_scholars()
	game.autosave = wants_autosave()
	game.apocalypse_frequency = wants_apocalypses()
	Life.gauges = wants_gauges()
	game.eating = wants_gauges()
	add_child(game)
	cam = game.get_node("IsoCamera")
	await frames(10)

func log_line(text: String) -> void:
	print("[%s] %s" % [suite_name(), text])

func check(cond: bool, what: String) -> void:
	log_line(("PASS " if cond else "FAIL ") + what)
	if cond:
		passes += 1
	else:
		fails += 1

func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

## Fait avancer le jeu jusqu'à ce que `cond` renvoie vrai, au plus
## `max_seconds` de temps de jeu. Renvoie vrai si la condition est remplie.
func wait_until(cond: Callable, max_seconds: float) -> bool:
	var t: float = 0.0
	while t < max_seconds:
		if cond.call():
			return true
		await get_tree().process_frame
		t += get_process_delta_time()
	return cond.call()

## Capture d'écran centrée sur `focus`, seulement si un dossier est donné.
func shot(shot_name: String, focus: Vector2, zoom: float) -> void:
	if shots_dir == "":
		return
	var keep_pos: Vector2 = cam.position
	var keep_zoom: Vector2 = cam.zoom
	cam.zoom = Vector2(zoom, zoom)
	cam.position = focus
	await frames(2)
	await RenderingServer.frame_post_draw
	var path: String = "%s/%s_%s.png" % [shots_dir, suite_name(), shot_name]
	get_viewport().get_texture().get_image().save_png(path)
	cam.position = keep_pos
	cam.zoom = keep_zoom

## Coin du haut d'un emplacement libre pour ce bâtiment, le plus près
## possible de `near` (anneaux de plus en plus larges) ; (-1, -1) sinon.
func free_site(type_id: String, near: Vector2i, skip: Array[Vector2i] = []) -> Vector2i:
	for r in range(0, maxi(game.MAP_W, game.MAP_H)):
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t: Vector2i = near + Vector2i(dx, dy)
				if not skip.has(t) and game.can_place(type_id, t):
					return t
	return Vector2i(-1, -1)

## Les villageois du départ, sauf ceux de `keep`, vont attendre au loin :
## sur une grande carte (#125) ils circulent et passeraient devant un tap.
func park_others(keep: Array) -> void:
	var spot: Vector2 = game._tile_to_screen(game.MAP_W - 2, 1)
	for v: Human in game._villagers:
		if not keep.has(v):
			v.position = spot
			v.move_to(spot)

## Retire les ressources dessinées sur ce point : un grand arbre devant un
## bâtiment le cache, un tap à cet endroit viserait l'arbre (#126).
func clear_resources_at(world_pos: Vector2) -> void:
	for n: ResourceNode in game._resource_nodes.duplicate():
		if n.contains_point(world_pos):
			game._resource_nodes.erase(n)
			n.queue_free()

## Enlève les ressources dessinées sur ces personnages : depuis #126, la cime
## d'un grand arbre voisin peut les couvrir, et un tap viserait l'arbre.
func clear_resources_over(units: Array) -> void:
	for u: Human in units:
		var r: Rect2 = Rect2(u.position + u.hit_rect.position, u.hit_rect.size)
		for p: Vector2 in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y), r.get_center()]:
			clear_resources_at(p)

## Déplace une ressource et la range tout de suite dans l'index spatial
## (#130) : sinon elle ne changerait de case qu'à la fin de l'image.
func move_resource(n: ResourceNode, world_pos: Vector2) -> void:
	n.position = world_pos
	if ResourceNode.index != null:
		ResourceNode.index.update(n)

## Ressource exploitable du type donné la plus proche de `from`.
func nearest_resource(type: int, from: Vector2) -> ResourceNode:
	var best: ResourceNode = null
	for n: ResourceNode in game._resource_nodes:
		if int(n.resource_type) == type and not n.is_depleted():
			if best == null or n.position.distance_to(from) < best.position.distance_to(from):
				best = n
	return best

func state_name(v: Villager) -> String:
	return Villager.State.keys()[v._state]
