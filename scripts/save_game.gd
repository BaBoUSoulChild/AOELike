extends RefCounted

class_name SaveGame

## La sauvegarde de la partie (#152, bilan avant la V1) : une seule, dans le
## navigateur (user://partie.json, gardé par le navigateur pour la version
## web). Le jeu l'écrit toutes les minutes, quand on quitte la partie et
## quand l'onglet est caché ou fermé. À l'écran titre, « Continuer » la
## reprend ; « Jouer » demande avant de l'écraser.
##
## Ce qui est gardé : la carte (sa graine, le mode, la difficulté, le
## climat), le calendrier, la météo, les réserves, les ressources (ce qu'il
## en reste), les bâtiments (chantiers, points de vie, entretien, file de
## production), vos humains (fiche, prénom, âge, expérience, fatigue, santé,
## points de vie, ce qu'ils portent et leur travail), les pillards en marche
## et le calendrier des vagues, les meutes et le gibier, le bilan, et ce que
## le narrateur a déjà expliqué.
## Ce qui repart de zéro : les humeurs, les bulles et les toasts, la
## chronique, les carcasses de gibier, les ruines, la viande des bêtes
## abattues.
##
## Une sauvegarde d'une autre version (clé « version ») est ignorée : l'écran
## titre le dit, et la prochaine partie la remplace.

const PATH: String = "user://partie.json"
## À augmenter quand le format change : les anciennes sont ignorées.
const VERSION: int = 1

## Le fichier réellement utilisé : PATH en jeu ; les tests en prennent un
## par processus, pour que deux tests lancés en parallèle ne se marchent pas
## dessus (ni sur la partie du joueur).
static var path: String = PATH

## La partie à reprendre, posée par « Continuer » avant de lancer la scène
## du jeu ; vide pour une nouvelle partie.
static var pending: Dictionary = {}

## Ce qu'il y a dans le navigateur : « aucune », « ok » ou « ancienne ».
static func status() -> String:
	var data: Dictionary = read()
	if data.is_empty():
		return "aucune"
	return "ok" if int(data.get("version", 0)) == VERSION else "ancienne"

# --- Les lieux du mode Histoire (#270) ---------------------------------------------
## La partie en cours est dans `path`, avec le lieu où est Ewen ; chaque autre
## lieu déjà visité attend dans son fichier.
static func place_path(id: String) -> String:
	return "%s.%s.json" % [path.get_basename(), id]

static func read_place(id: String) -> Dictionary:
	var d: Dictionary = _read_file(place_path(id))
	return d if int(d.get("version", 0)) == VERSION else {}

## Une nouvelle partie commence : le monde d'avant n'existe plus.
static func forget_places() -> void:
	for id: String in StoryWorld.ids():
		_remove(place_path(id))

static func exists() -> bool:
	return status() == "ok"

static func read() -> Dictionary:
	return _read_file(path)

static func _read_file(file: String) -> Dictionary:
	if not FileAccess.file_exists(file):
		return {}
	var text: String = FileAccess.get_file_as_string(file)
	var parsed: Variant = JSON.parse_string(text)
	return parsed if parsed is Dictionary else {}

static func delete() -> void:
	_remove(path)
	forget_places()

static func _remove(file: String) -> void:
	if FileAccess.file_exists(file):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))

static func write_data(data: Dictionary, file: String = "") -> bool:
	var f := FileAccess.open(file if file != "" else path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "", true, true))
	f.close()
	return true

## Une phrase pour l'écran titre : « Survie, Mois 2 · An 1, 12 habitants ».
static func summary(data: Dictionary) -> String:
	var m: String = str(data.get("mode", ""))
	var name: String = str(GameModes.name_of(m)) if m in GameModes.ids() else m
	if str(data.get("lieu", StoryWorld.HOME)) != StoryWorld.HOME:
		name += " · " + StoryWorld.name_of(str(data["lieu"]))
	return "%s · %s · %d habitant%s" % [name, str(data.get("date", "")), int(data.get("habitants", 0)),
		"s" if int(data.get("habitants", 0)) > 1 else ""]

# -------------------------------------------------------------------------------
# Écrire
# -------------------------------------------------------------------------------
static func v2(v: Vector2) -> Array:
	return [snappedf(v.x, 0.01), snappedf(v.y, 0.01)]

static func to_v2(a: Variant) -> Vector2:
	return Vector2(float(a[0]), float(a[1])) if a is Array and (a as Array).size() >= 2 else Vector2.ZERO

static func vi(t: Vector2i) -> Array:
	return [t.x, t.y]

static func to_vi(a: Variant) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1])) if a is Array and (a as Array).size() >= 2 else Vector2i(-1, -1)

static func tile_of(n: Node2D) -> Vector2i:
	return IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position))

## Tout ce qu'il faut pour reprendre la partie. `gone` : ceux qui partent en
## voyage, et ne sont plus de ce lieu.
static func capture(game: Node, gone: Array[Human] = []) -> Dictionary:
	var d: Dictionary = {}
	d["version"] = VERSION
	d["graine"] = game.map_seed
	# les îlots (#228) : une partie d'avant eux garde sa carte sans îlots
	d["ilots"] = game.plan.island_count() if game.plan != null else 0
	d["mode"] = game.mode
	if game.mode == game.MODE_STORY:
		d["lieu"] = StoryWorld.here
	d["difficulte"] = game.difficulty
	d["climat"] = game.climate.id if game.climate != null else Settings.climate
	d["date"] = game.clock.date_text() if game.clock != null else ""
	d["habitants"] = game.population_used()
	d["temps"] = game._clock
	d["horloge"] = game.clock.elapsed if game.clock != null else 0.0
	d["narrateur_temps"] = game._narrator.game_time()
	d["deja_dit"] = game._narrator._seen.keys()
	d["meteo"] = [int(game.weather.current), game.weather.time_left] if game.weather != null else []
	d["reserves"] = {"bois": game._wood, "pierre": game._stone, "or": game._gold, "nourriture": game._food,
		"metal": game._metal, "metal_vu": game._metal_seen,
		"pieces": game._coins, "pieces_vues": game._coins_seen}
	d["bilan"] = game.tally.duplicate()
	# la recherche (#85) : les techniques connues, celle en cours
	d["recherche"] = Techniques.to_dict()
	# le marché (#87) : le cours des ressources, et les impôts
	d["marche"] = Trade.to_dict()
	d["impots"] = Taxes.to_dict()
	# le marchand de passage (#87)
	d["marchand"] = game.caravan.to_dict()
	d["renouvellement"] = game.auto_renew
	d["camera"] = [v2(game._camera.position), game._camera.zoom.x]
	# ressources : arbres, rochers, baies, tas de débris (pas les champs,
	# gardés avec leur ferme, ni les carcasses)
	var res: Array = []
	for child: Node in game._units_container.get_children():
		var n := child as ResourceNode
		if n == null or n.is_queued_for_deletion() or not n.holds_tile():
			continue
		res.append({"t": vi(tile_of(n)), "type": int(n.resource_type), "q": n.quantity, "vide": n.is_depleted(),
			"taille": n.tree_size, "espece": n.tree_species, "baies": n.berries, "penche": n.knocked,
			"debris": n.debris, "coquillages": n.shells})
	d["ressources"] = res
	# les failles des séismes (#74) : elles restent toute la partie
	var faults: Array = []
	for f: Cracks in game.get_faults():
		if is_instance_valid(f):
			faults.append(f.to_dict())
	d["failles"] = faults
	# les tornades en route (#75) : elles reprennent là où elles en étaient
	var twisters: Array = []
	for t: Tornado in game.get_tornadoes():
		twisters.append(t.to_dict())
	d["tornades"] = twisters
	# les pluies de météorites en cours et les cratères (#77)
	var showers: Array = []
	for m: MeteorShower in game.get_showers():
		showers.append(m.to_dict())
	d["meteores"] = showers
	var craters: Array = []
	for c: Crater in game.get_craters():
		craters.append(c.to_dict())
	d["crateres"] = craters
	# les tsunamis (#76) : la vague, l'eau, puis la boue qui sèche
	var waves: Array = []
	for ts: Tsunami in game.get_tsunamis():
		if ts.phase != Tsunami.Phase.SIGNS and ts.phase != Tsunami.Phase.DONE:
			waves.append(ts.to_dict())
	d["tsunamis"] = waves
	# bâtiments
	var bs: Array = []
	for b: Building in game._buildings:
		# le camp ennemi (#80) se garde à part : il est reposé avec la carte
		if not is_instance_valid(b) or b.is_ruined() or b.tiles.is_empty() or not b.is_own():
			continue
		var top: Vector2i = b.tiles[0]
		for t: Vector2i in b.tiles:
			top = Vector2i(mini(top.x, t.x), mini(top.y, t.y))
		var e: Dictionary = {"id": b.type_id, "mat": b.build_material, "t": vi(top), "fini": b.built,
			"travail": b.work_done, "pv": b.health.hp, "entretien": b.upkeep, "fondations": b.foundation_quality,
			"qualite": b.compute_quality(), "file": Array(b.get_queue()), "reste": b._time_left,
			"reprise": [b.rework_needed, b.rework_done], "tc": b == game._town_center,
			"renfort": b.reinforced, "reprise_type": b.rework_kind}
		# la forge (#86) : ses commandes, la pièce en cours, ses pièces finies
		if b is Forge:
			e["forge"] = (b as Forge).to_dict()
		if b is Port:
			e["port"] = (b as Port).to_dict()
		if b is Farm and (b as Farm).field != null and is_instance_valid((b as Farm).field):
			e["champ"] = (b as Farm).field.quantity if not (b as Farm).field.is_depleted() else 0
		if b is Farm and (b as Farm).is_silted():
			e["limon"] = (b as Farm).silt_left
		bs.append(e)
	d["batiments"] = bs
	# humains du joueur
	var hs: Array = []
	for h: Human in game._villagers:
		if is_instance_valid(h) and not h.is_dead() and not h.retired and not gone.has(h):
			hs.append(_human(game, h))
	d["humains"] = hs
	# les bateaux (#223) ; leurs occupants sont parmi les humains
	d["marine"] = game.marine.to_dict()
	# pillards en marche, par vague
	var foes: Array = []
	if game.raids != null:
		for i: int in game.raids._alive:
			for u: Variant in game.raids._alive[i]:
				if is_instance_valid(u) and not (u as Human).is_dead():
					foes.append({"vague": i, "classe": (u as Human).class_id, "p": v2((u as Human).position),
						"pv": (u as Human).health.hp, "barque": _raid_berth(game, u)})
		var beaches: Dictionary = {}
		for i: int in game.raids.landings:
			beaches[str(i)] = v2(game.raids.landings[i])
		d["vagues"] = {"temps": game.raids.elapsed, "suivante": game.raids.next, "annoncee": game.raids._warned,
			"repoussees": game.raids.repelled_count, "fini": game.raids.finished, "pillards": foes,
			"plages": beaches}
	# le camp ennemi (#80)
	if game.enemy_camp != null:
		d["camp"] = _camp(game.enemy_camp)
	# les apocalypses (#60) : leur réglage et celles qui sont à venir
	if game.apocalypses != null:
		var ap: Dictionary = game.apocalypses.to_dict()
		ap["frequence"] = game.apocalypses.frequency
		d["apocalypses"] = ap
	# le mode Histoire : la mission en cours (-1 : quittée)
	if game.tutorial is StoryGuide:
		d["histoire"] = (game.tutorial as StoryGuide).saved_index()
	# la sorcière de la forêt (#183) : sa hutte, elle, ses visites
	if game.forest_witch != null:
		d["sorciere"] = game.forest_witch.to_dict()
	# la faune
	var packs: Array = []
	for p: BoarPack in game._packs:
		var members: Array = []
		if is_instance_valid(p):
			for boar: Boar in p.alive():
				members.append([v2(boar.position), boar.health.hp])
		packs.append(members)
	d["meutes"] = packs
	var game_list: Array = []
	for a: Variant in game._small_game:
		if is_instance_valid(a) and not (a as Unit).is_dead():
			var s := a as SmallGame
			game_list.append({"genre": "lapin" if s is Rabbit else "cerf", "p": v2(s.position), "pv": s.health.hp,
				"croissance": s.growth})
	d["gibier"] = game_list
	return d

## Le camp ennemi (#80) : son calendrier, les PV de chacun de ses bâtiments
## (0 : tombé), ses gardes et les hommes de ses attaques en marche.
static func _camp(c: EnemyCamp) -> Dictionary:
	var hp: Array = []
	for b: Building in c.producers + c.palisade + c.houses:
		hp.append(0.0 if not is_instance_valid(b) or b.is_ruined() else b.health.hp)
	var guards: Array = []
	for g: Variant in c.guards:
		if is_instance_valid(g) and not (g as Human).is_dead():
			guards.append({"p": v2((g as Human).position), "pv": (g as Human).health.hp, "poste": v2(c.guards[g])})
	var attackers: Array = []
	for i: int in c._alive:
		for u: Variant in c._alive[i]:
			if is_instance_valid(u) and not (u as Human).is_dead():
				attackers.append({"attaque": i, "classe": (u as Human).class_id, "p": v2((u as Human).position),
					"pv": (u as Human).health.hp, "barque": _raid_berth(c.game, u)})
	return {"temps": c.elapsed, "suivante": c.next, "annoncee": c._warned, "repoussees": c.repelled_count,
		"sorties": c.launched_count,
		"port": c.port.health.hp if c.port != null and not c.port.is_ruined() else 0.0,
		"releve": c.relief_left, "pv": hp, "gardes": guards, "attaquants": attackers}

## Le rang de la barque de pillards où il est (#230), ou -1.
static func _raid_berth(game: Node, u: Human) -> int:
	return game.marine.sailing_raid_boats().find(u.get_boat()) if u.is_aboard() else -1

## Un pillard repris : dans sa barque s'il y était, sinon en marche sur le village.
static func _resume_raider(game: Node, u: Human, e: Dictionary) -> void:
	var k: int = int(e.get("barque", -1))
	if k >= 0 and k < game.marine.raid_boats.size() and u.enter_boat(game.marine.raid_boats[k]):
		return
	if game._town_center != null:
		u.raid(game._town_center.position)

static func _human(game: Node, h: Human) -> Dictionary:
	var e: Dictionary = {"classe": h.class_id, "prenom": h.first_name, "fille": h.female, "p": v2(h.outside_position()),
		"pv": h.health.hp, "fiche": {"valeurs": h.stats.values.duplicate(), "courageux": h.stats.brave,
			"potentiel": h.stats.potential}, "construit": h.build_work,
		"porte": [h._carry_type, h._carry_amount]}
	if h is Hero:
		e["heros"] = true  # Ewen (mode Histoire)
	if h.charm > 0.0:
		e["emprise"] = h.charm  # la sorcière de la forêt (#183)
	if h.life != null:
		var l: Life = h.life
		e["vie"] = {"fatigue": l.fatigue, "sante": l.fitness, "nourri": l.fed, "faim": l.hunger, "age": l.age,
			"esperance": l.lifespan, "base": l.base.duplicate(), "pratique": l.practice.duplicate(),
			"vieillissement": l.aging_steps, "mois": l._month_time, "vieux_dit": l._old_told, "fin_dite": l._end_told}
	# soigné à l'hôpital (#119)
	if h.is_in_hospital() and not h.get_hospital().tiles.is_empty():
		e["hopital"] = vi(h.get_hospital().tiles[0])
	# chercheur à la bibliothèque (#85)
	if h.is_in_library() and not h.get_library().tiles.is_empty():
		e["bibliotheque"] = vi(h.get_library().tiles[0])
	# forgeron (#86), et l'équipement en métal céleste
	if h.is_in_forge() and not h.get_forge().tiles.is_empty():
		e["forge"] = vi(h.get_forge().tiles[0])
	# astronome à l'observatoire (#78)
	if h.get_workshop() is Observatory and not h.get_workshop().tiles.is_empty():
		e["observatoire"] = vi(h.get_workshop().tiles[0])
	# à bord d'un bateau (#223)
	if h.is_aboard():
		e["bateau"] = game.marine.index_of(h.get_boat())
	if h.sky_weapon or h.sky_armor:
		e["equipement"] = [h.sky_weapon, h.sky_armor]
	# son travail : récolter, bâtir, réparer
	match h._state:
		Unit.State.GOING_TO_RES, Unit.State.COLLECTING, Unit.State.GOING_TO_DEPOT:
			var r: ResourceNode = h._target_resource
			if r != null and is_instance_valid(r) and not r.is_depleted():
				e["travail"] = {"genre": "recolte", "t": vi(tile_of(r)), "champ": r.farm != null}
		Unit.State.GOING_TO_BUILD, Unit.State.BUILDING:
			var b := h._build_target as Building
			if b != null and is_instance_valid(b) and not b.tiles.is_empty():
				e["travail"] = {"genre": "batir", "t": vi(b.tiles[0])}
		Unit.State.GOING_TO_REPAIR, Unit.State.REPAIRING:
			var b := h._repair_target as Building
			if b != null and is_instance_valid(b) and not b.tiles.is_empty():
				e["travail"] = {"genre": "reparer", "t": vi(b.tiles[0])}
	return e

## Écrit la partie en cours. Rien pendant le tutoriel ni après la fin.
static func save(game: Node) -> bool:
	if game == null or game.game_over or game.mode == "tutoriel" or game._town_center == null:
		return false
	return write_data(capture(game))

# -------------------------------------------------------------------------------
# Voyager (#270)
# -------------------------------------------------------------------------------
## Ce qui suit Ewen d'un lieu à l'autre : le temps, ce que le narrateur a dit,
## ce qu'il a appris, le bilan, et l'histoire.
const SHARED: Array[String] = ["temps", "horloge", "narrateur_temps", "deja_dit", "bilan", "recherche", "histoire", "meteo"]

## Ewen et les siens s'en vont : le lieu est écrit sans eux. Rend de quoi
## ouvrir l'autre (`pending`) : tel qu'on l'a laissé, ou tout neuf. La partie
## en cours ne change qu'à l'arrivée : si le voyage est coupé, on la retrouve
## au moment du départ.
static func depart(game: Node, to: String, party: Array[Human]) -> Dictionary:
	var left: Dictionary = capture(game, party)
	var people: Array = []
	for h: Human in party:
		var e: Dictionary = _human(game, h)
		for tied: String in ["travail", "bateau", "hopital", "bibliotheque", "forge", "emprise"]:
			e.erase(tied)
		people.append(e)
	left["habitants"] = int(left["habitants"]) - party.size()
	if not write_data(left, place_path(StoryWorld.here)):
		return {}
	var next: Dictionary = read_place(to)
	if next.is_empty():
		next = {"version": VERSION, "neuf": true, "mode": game.mode, "difficulte": game.difficulty,
			"climat": left["climat"], "graine": 0, "ilots": 0}
	next["lieu"] = to
	for key: String in SHARED:
		if left.has(key):
			next[key] = left[key]
	next["voyageurs"] = people
	return next

## Les voyageurs débarquent, Ewen le premier.
static func _land(game: Node, people: Array) -> void:
	var spots: Array[Vector2] = game.landing_spots(people.size())
	for i in people.size():
		var e: Dictionary = (people[i] as Dictionary).duplicate()
		e["p"] = v2(spots[i])
		var h: Human = game.restore_human(e)
		var gear: Array = e.get("equipement", [])
		if gear.size() == 2:
			h.wear(bool(gear[0]), bool(gear[1]))

# -------------------------------------------------------------------------------
# Reprendre
# -------------------------------------------------------------------------------
## Avant la carte : sa graine, son mode, sa difficulté et son climat.
static func prepare(game: Node, d: Dictionary) -> void:
	game.map_seed = int(d.get("graine", 0))
	game.map_islands = int(d.get("ilots", 0))
	game.mode = str(d.get("mode", Settings.mode))
	game.difficulty = str(d.get("difficulte", Settings.difficulty))
	Settings.climate = str(d.get("climat", Settings.climate))

## Une fois la carte posée : tout le reste. Un lieu neuf (#270) vient d'être
## posé par StoryVillage : il n'y a que les voyageurs à y mettre.
static func apply(game: Node, d: Dictionary) -> void:
	game._loading = true
	_apply_shared(game, d)
	if not bool(d.get("neuf", false)):
		_apply_place(game, d)
	_land(game, d.get("voyageurs", []))
	game.apply_season(false)
	game._update_resource_label()
	game._research_stalled = Techniques.current != "" and game.libraries().is_empty()
	if game.tutorial is StoryGuide:
		(game.tutorial as StoryGuide).resume(_story_index(game, d))
	game._loading = false

## La quête en cours. Avant #270, la partie reprise après « À suivre… »
## s'enregistrait comme une histoire quittée (-1) : elle retrouve sa place.
static func _story_index(game: Node, d: Dictionary) -> int:
	var i: int = int(d.get("histoire", 0))
	if i == -1 and not d.has("lieu") and game._narrator._seen.has("histoire_kevin"):
		return StoryVillage.cfg().get_value("general", "etapes", []).find("kevin") + 1
	return i

static func _apply_shared(game: Node, d: Dictionary) -> void:
	game._clock = float(d.get("temps", 0.0))
	if game.clock != null:
		game.clock.elapsed = float(d.get("horloge", game.clock.elapsed))
	game._narrator._time = float(d.get("narrateur_temps", 0.0))
	for ev: Variant in d.get("deja_dit", []):
		game._narrator._seen[str(ev)] = true
	var w: Array = d.get("meteo", [])
	if game.weather != null and w.size() == 2:
		game.weather.set_now(int(w[0]) as Weather.Kind)
		game.weather.time_left = float(w[1])
	Techniques.load_dict(d.get("recherche", {}))
	for k: Variant in (d.get("bilan", {}) as Dictionary):
		game.tally[str(k)] = int(d["bilan"][k])

static func _apply_place(game: Node, d: Dictionary) -> void:
	var st: Dictionary = d.get("reserves", {})
	game._wood = int(st.get("bois", game._wood))
	game._stone = int(st.get("pierre", game._stone))
	game._gold = int(st.get("or", game._gold))
	game._metal = int(st.get("metal", 0))
	game._metal_seen = bool(st.get("metal_vu", game._metal > 0))
	game._coins = int(st.get("pieces", 0))
	game._coins_seen = bool(st.get("pieces_vues", game._coins > 0))
	game._food = int(st.get("nourriture", game._food))
	Trade.load_dict(d.get("marche", {}))
	Taxes.load_dict(d.get("impots", {}))
	game.auto_renew = bool(d.get("renouvellement", false))
	_apply_resources(game, d.get("ressources", []))
	_apply_buildings(game, d.get("batiments", []))
	game.caravan.load_dict(d.get("marchand", {}))
	for f: Variant in d.get("failles", []):
		if f is Dictionary:
			game.restore_fault(f)
	for t: Variant in d.get("tornades", []):
		if t is Dictionary:
			game.restore_tornado(t)
	for m: Variant in d.get("meteores", []):
		if m is Dictionary:
			game.restore_shower(m)
	for c: Variant in d.get("crateres", []):
		if c is Dictionary:
			game.restore_crater(c)
	for ts: Variant in d.get("tsunamis", []):
		if ts is Dictionary:
			game.restore_tsunami(ts)
	game.marine.load_dict(d.get("marine", {}))
	_apply_humans(game, d.get("humains", []))
	_apply_wildlife(game, d.get("meutes", []), d.get("gibier", []))
	_apply_raids(game, d.get("vagues", {}))
	_apply_camp(game, d.get("camp", {}))
	var ap: Dictionary = d.get("apocalypses", {})
	if game.apocalypses != null and not ap.is_empty():
		game.apocalypses.frequency = str(ap.get("frequence", game.apocalypses.frequency))
		game.apocalypses.load_dict(ap)
		# le réglage de la partie sauvée, même si l'écran titre a changé depuis
		if game.apocalypses.is_on():
			game._build_alarm_button()
			game.build_forest_witch()
	if game.forest_witch != null and (game.apocalypses == null or not game.apocalypses.is_on()):
		game.forest_witch.queue_free()  # une partie sauvée sans apocalypses : pas de sorcière
		game.forest_witch = null
	if game.forest_witch != null:
		game.forest_witch.load_dict(d.get("sorciere", {}))
	var cam: Array = d.get("camera", [])
	if cam.size() == 2:
		game._camera.zoom = Vector2.ONE * float(cam[1])
		game._focus_camera(to_v2(cam[0]))

static func _apply_resources(game: Node, saved: Array) -> void:
	var by_tile: Dictionary = {}
	for child: Node in game._units_container.get_children():
		var n := child as ResourceNode
		if n != null and n.holds_tile():
			by_tile[tile_of(n)] = n
	var kept: Dictionary = {}
	for e: Dictionary in saved:
		var t: Vector2i = to_vi(e.get("t"))
		var n: ResourceNode = by_tile.get(t, null)
		var debris: bool = bool(e.get("debris", false))
		# les coquillages (#286) : absents des anciennes sauvegardes
		var shells: bool = bool(e.get("coquillages", false))
		if n == null or int(n.resource_type) != int(e.get("type", -1)) or n.berries != bool(e.get("baies", false)) \
				or n.debris != debris or n.shells != shells:
			if n != null:
				_remove_resource(game, n)
			n = game._add_resource(int(e.get("type", 0)) as ResourceNode.Type, t, bool(e.get("baies", false)),
				str(e.get("taille", TreeSizes.DEFAULT)), str(e.get("espece", TreeSizes.DEFAULT_SPECIES)),
				maxi(1, int(e.get("q", 1))) if debris else 0, 0, shells)
		kept[n] = true
		var q: int = int(e.get("q", n.quantity))
		if bool(e.get("vide", false)) or q <= 0:
			_deplete(n)
		else:
			n.quantity = q
			if bool(e.get("penche", false)):
				n.knock()
			if n.resource_type == ResourceNode.Type.WOOD and n.is_inside_tree():
				n._show_cut_stage()
	# ce qui n'est plus là (un arbre disparu, une ressource posée ailleurs
	# avec un autre écran) s'en va
	for n: ResourceNode in by_tile.values():
		if not kept.has(n) and is_instance_valid(n):
			_remove_resource(game, n)

static func _deplete(n: ResourceNode) -> void:
	if n.is_depleted():
		return
	n.farm = null
	n.quantity = 1
	var guard: int = 0
	while not n.is_depleted() and guard < 5:
		n.collect(n.quantity)
		guard += 1

static func _remove_resource(game: Node, n: ResourceNode) -> void:
	game._resource_nodes.erase(n)
	game._occupied_tiles.erase(tile_of(n))
	game._unblock(n)
	if game._mini_map != null:
		game._mini_map.clear(tile_of(n))
	n.queue_free()

static func _apply_buildings(game: Node, saved: Array) -> void:
	for e: Dictionary in saved:
		var b: Building = null
		if bool(e.get("tc", false)):
			b = game._town_center
		else:
			b = game.restore_building(str(e.get("id", "")), to_vi(e.get("t")), str(e.get("mat", "bois")),
				bool(e.get("fini", true)))
		if b == null:
			continue
		if not b.built:
			b.work_done = float(e.get("travail", 0.0))
			if b.work_done > 0.0:
				b.contributions[0] = [b.work_done, float(e.get("qualite", 0.0))]
		b.health.hp = clampf(float(e.get("pv", b.health.max_hp)), 1.0, b.health.max_hp)
		b._update_damage_state()
		b.upkeep = float(e.get("entretien", 1.0))
		b.foundation_quality = float(e.get("fondations", b.foundation_quality))
		var rw: Array = e.get("reprise", [])
		if rw.size() == 2:
			b.rework_needed = float(rw[0])
			b.rework_done = float(rw[1])
		b.reinforced = bool(e.get("renfort", false))
		b.rework_kind = str(e.get("reprise_type", ""))
		for c: Variant in e.get("file", []):
			b._queue.append(str(c))
		if not b._queue.is_empty():
			b._time_left = float(e.get("reste", UnitStats.production_time(b._queue[0])))
		b._refresh_look()
		if b is Forge and e.has("forge"):
			(b as Forge).load_dict(e["forge"])
		if b is Port and e.has("port"):
			(b as Port).load_dict(e["port"])
		if b is Farm and e.has("champ") and (b as Farm).field != null:
			var q: int = int(e["champ"])
			var field: ResourceNode = (b as Farm).field
			if q <= 0:
				field.quantity = 1
				field.collect(1)
			else:
				field.quantity = q
		# le limon d'un tsunami (#285) : absent des anciennes sauvegardes
		if b is Farm:
			(b as Farm).silt_left = maxf(0.0, float(e.get("limon", 0.0)))

static func _building_at(game: Node, t: Vector2i) -> Building:
	for b: Building in game._buildings:
		if is_instance_valid(b) and b.tiles.has(t):
			return b
	return null

static func _apply_humans(game: Node, saved: Array) -> void:
	# les villageois du départ s'en vont : ceux de la sauvegarde les remplacent
	for h: Human in game._villagers.duplicate():
		game._villagers.erase(h)
		h.queue_free()
	for e: Dictionary in saved:
		var h: Human = game.restore_human(e)
		h.charm = float(e.get("emprise", 0.0))
		if e.has("hopital"):
			var hospital := _building_at(game, to_vi(e.get("hopital"))) as Hospital
			if hospital != null and hospital.is_open():
				h.enter_hospital(hospital)
		if e.has("bibliotheque"):
			var library := _building_at(game, to_vi(e.get("bibliotheque"))) as Library
			if library != null and library.is_open():
				h.enter_library(library)
		if e.has("forge"):
			var forge := _building_at(game, to_vi(e.get("forge"))) as Forge
			if forge != null and forge.is_open():
				h.enter_workshop(forge)
		if e.has("observatoire"):
			var observatory := _building_at(game, to_vi(e.get("observatoire"))) as Observatory
			if observatory != null and observatory.is_open():
				h.enter_workshop(observatory)
		var berth: int = int(e.get("bateau", -1))
		if berth >= 0 and berth < game.marine.boats.size():
			h.enter_boat(game.marine.boats[berth])
		var gear: Array = e.get("equipement", [])
		if gear.size() == 2:
			h.wear(bool(gear[0]), bool(gear[1]))
		var job: Dictionary = e.get("travail", {})
		var t: Vector2i = to_vi(job.get("t"))
		match str(job.get("genre", "")):
			"recolte":
				var r: ResourceNode = null
				if bool(job.get("champ", false)):
					var farm := _building_at(game, t) as Farm
					r = farm.field if farm != null else null
				else:
					for n: ResourceNode in game._resource_nodes:
						if tile_of(n) == t:
							r = n
							break
					if r == null:
						r = game.marine.shoal_on(t)
				if r != null and not r.is_depleted():
					h.go_collect(r, game._town_center.get_deposit_position())
			"batir":
				var b: Building = _building_at(game, t)
				if b != null:
					h.go_build(b)
			"reparer":
				var b: Building = _building_at(game, t)
				if b != null:
					h.go_repair(b)

static func _apply_wildlife(game: Node, packs: Array, small: Array) -> void:
	for i in game._packs.size():
		var p: BoarPack = game._packs[i]
		if not is_instance_valid(p):
			continue
		var saved: Array = packs[i] if i < packs.size() else []
		var alive: Array[Boar] = p.alive()
		for k in alive.size():
			var boar: Boar = alive[k]
			if k < saved.size():
				boar.position = to_v2(saved[k][0])
				boar.health.hp = clampf(float(saved[k][1]), 1.0, boar.health.max_hp)
			else:
				p.members.erase(boar)
				boar.queue_free()
	for a: Variant in game._small_game.duplicate():
		if is_instance_valid(a):
			(a as Node).queue_free()
	game._small_game.clear()
	for e: Dictionary in small:
		var s: SmallGame = game.spawn_small_game(str(e.get("genre", "lapin")), to_v2(e.get("p")))
		s.growth = float(e.get("croissance", 1.0))
		s.health.hp = clampf(float(e.get("pv", s.health.max_hp)), 1.0, s.health.max_hp)

static func _apply_camp(game: Node, v: Dictionary) -> void:
	var c: EnemyCamp = game.enemy_camp
	if c == null or v.is_empty():
		return
	c.elapsed = float(v.get("temps", 0.0))
	c.next = int(v.get("suivante", 0))
	c._warned = int(v.get("annoncee", c.next - 1))
	c.repelled_count = int(v.get("repoussees", 0))
	c.launched_count = int(v.get("sorties", c.repelled_count))
	var all: Array[Building] = c.producers + c.palisade + c.houses
	var hp: Array = v.get("pv", [])
	for i in mini(hp.size(), all.size()):
		var b: Building = all[i]
		if float(hp[i]) <= 0.0:
			b.health.kill()
		else:
			b.health.hp = clampf(float(hp[i]), 1.0, b.health.max_hp)
			b._update_damage_state()
			b._refresh_look()
	# le port (#230) : une partie d'avant n'en a pas
	if not v.has("port"):
		c.remove_port()
	elif c.port != null:
		if float(v["port"]) <= 0.0:
			c.port.health.kill()
		else:
			c.port.health.hp = clampf(float(v["port"]), 1.0, c.port.health.max_hp)
			c.port._update_damage_state()
			c.port._refresh_look()
	# les gardes de la sauvegarde remplacent ceux du départ
	for g: Variant in c.guards.keys():
		c.guards.erase(g)
		game._foes.erase(g)
		(g as Node).queue_free()
	for e: Dictionary in v.get("gardes", []):
		var g: Human = c._add_guard(to_v2(e.get("p")), to_v2(e.get("poste")))
		g.health.hp = clampf(float(e.get("pv", g.health.max_hp)), 1.0, g.health.max_hp)
	c.relief_left = float(v.get("releve", -1.0))
	c._alive.clear()
	for e: Dictionary in v.get("attaquants", []):
		var i: int = int(e.get("attaque", 0))
		var u: Human = game.spawn_foe(str(e.get("classe", "pillard")), to_v2(e.get("p")), c.faction)
		u.health.hp = clampf(float(e.get("pv", u.health.max_hp)), 1.0, u.health.max_hp)
		u.died.connect(c._on_attacker_died.bind(i, u))
		_resume_raider(game, u, e)
		if not c._alive.has(i):
			c._alive[i] = []
		(c._alive[i] as Array).append(u)

static func _apply_raids(game: Node, v: Dictionary) -> void:
	if game.raids == null or v.is_empty():
		return
	var r: Raids = game.raids
	r.elapsed = float(v.get("temps", 0.0))
	r.next = int(v.get("suivante", 0))
	r._warned = int(v.get("annoncee", r.next - 1))
	r.repelled_count = int(v.get("repoussees", 0))
	r.finished = bool(v.get("fini", false))
	var beaches: Dictionary = v.get("plages", {})
	for i: Variant in beaches:
		r.landings[int(i)] = to_v2(beaches[i])
	r._alive.clear()
	for e: Dictionary in v.get("pillards", []):
		var i: int = int(e.get("vague", 0))
		var u: Human = game.spawn_foe(str(e.get("classe", "pillard")), to_v2(e.get("p")))
		u.health.hp = clampf(float(e.get("pv", u.health.max_hp)), 1.0, u.health.max_hp)
		u.died.connect(r._on_foe_died.bind(i, u))
		_resume_raider(game, u, e)
		if not r._alive.has(i):
			r._alive[i] = []
		(r._alive[i] as Array).append(u)
