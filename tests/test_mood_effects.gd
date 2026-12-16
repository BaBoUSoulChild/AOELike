extends "res://tests/base_test.gd"

## L'humeur change le jeu (#88) : ce qui la fait, puis les 8 scénarios
## validés par le PO (cœur à l'ouvrage, bras qui traînent, refus, grève,
## départ, fête, deuil, contagion).

func wants_gauges() -> bool:
	return true

func run() -> void:
	game._food = 10000
	game._wood = 1000
	_check_causes()
	_check_work_factor()
	await _check_refusal()
	await _check_strike()
	await _check_departure()
	_check_party()
	_check_grief()
	_check_contagion()
	_check_face_and_texts()

func _new_human() -> Human:
	var t: Vector2i = game._find_free_tile_near(game.TC_TILE + Vector2i(0, 4))
	return game._spawn_villager_at(t.x, t.y, "villageois")

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _calm(v: Human) -> void:
	v.mood = Mood.new()
	v.life.fatigue = 0.0
	v.life.hunger = 0
	v.life.fitness = 85.0
	v.work_streak = 0.0

## Rend un personnage mécontent : faim, épuisement, maladie.
func _make_unhappy(v: Human) -> void:
	v.mood.conditions["faim"] = true
	v.mood.conditions["epuisement"] = true
	v.mood.conditions["maladie"] = true

# --- Ce qui fait l'humeur -----------------------------------------------------------
func _check_causes() -> void:
	var v: Human = game._villagers[0]
	_calm(v)
	v.life.hunger = 1
	v.life.fatigue = 85.0
	v._update_mood_conditions(0.1)
	check(v.mood.conditions["faim"] and v.mood.conditions["epuisement"], "la faim et l'épuisement comptent")
	check(is_equal_approx(v.mood.own_value(), 70.0 - 20.0 - 20.0), "chacun −20 : l'humeur tombe à 30 (%d)" % roundi(v.mood.own_value()))
	check(v.how_i_feel().contains("faim") and v.how_i_feel().contains("épuisé"), "il le dit : « %s »" % v.how_i_feel())
	_calm(v)
	v.work_streak = 15.0 * 60.0
	v._update_mood_conditions(0.1)
	check(v.mood.conditions["surmenage"] and v.mood.own_value() < 70.0, "15 minutes de travail sans pause : le surmenage")
	_calm(v)
	v._update_mood_conditions(0.1)
	check(is_equal_approx(v.mood.own_value(), 70.0), "bien nourri et reposé : 70")

# --- 1 et 2 : le rendement --------------------------------------------------------------
func _check_work_factor() -> void:
	var v: Human = game._villagers[0]
	_calm(v)
	var base: float = v.work_efficiency()
	v.mood.feel("fete")
	check(is_equal_approx(v.work_efficiency(), base * 1.1), "1. le cœur à l'ouvrage : très content, +10 %")
	_calm(v)
	_make_unhappy(v)
	var m: float = v.mood.value()
	var expected: float = 1.0 - lerpf(0.1, 0.3, 1.0 - m / 35.0)
	check(v.is_unhappy() and is_equal_approx(v.work_efficiency(), base * expected),
		"2. les bras qui traînent : mécontent (%d), −%d %%" % [roundi(m), roundi((1.0 - expected) * 100.0)])
	check(is_equal_approx(Mood.new().work_factor(), 1.0), "entre les deux, rien ne change")
	_calm(v)

# --- 3 : le refus ---------------------------------------------------------------------
func _check_refusal() -> void:
	var v: Human = game._villagers[0]
	_calm(v)
	_make_unhappy(v)
	v.mood.feel("peur", 2.0)
	check(v.mood.value() < 20.0, "très mécontent (%d)" % roundi(v.mood.value()))
	var refused: int = 0
	for i in 40:
		if game.refuses(v):
			refused += 1
	check(refused > 5 and refused < 35, "3. le refus : il refuse un ordre pénible environ une fois sur deux (%d sur 40)" % refused)
	game._mood_rng.seed = 1
	var said: bool = false
	for i in 10:
		v.mood._left.erase("peur")
		v.mood.feel("peur", 2.0)
		game._deselect_all()
		v.set_selected(true)
		var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, v.position)
		game._handle_right_action(tree.position)
		if v._target_resource == null:
			said = true
			break
	check(said and _told("refus") != null, "et il le dit, le narrateur explique pourquoi")
	check(Recits.value("bulles.refus", "epuisement", "") == "Pas question, je suis épuisé{e} !", "« Pas question, je suis épuisé ! »")
	game._narrator_box.close()
	game._deselect_all()
	_calm(v)

# --- 4 : la grève ------------------------------------------------------------------------
func _check_strike() -> void:
	while game._villagers.size() < 5:
		_new_human()
	await frames(2)
	for v: Human in game._villagers:
		_calm(v)
	var unhappy: Array[Human] = []
	for i in 3:
		var v: Human = game._villagers[i]
		v.mood.conditions["faim"] = true
		v.mood.conditions["epuisement"] = true
		unhappy.append(v)
	# la faim et l'épuisement : les jauges les recalculent, on les fixe
	for v: Human in unhappy:
		v.life.hunger = 1
		v.life.fatigue = 90.0
	game.check_strike()
	check(game.is_on_strike() and game.strikers().size() == 3, "4. la grève : la moitié du village est mécontente, 3 arrêtent le travail")
	check(game._toasts.find_toast("Grève : 3 personnages arrêtent le travail (la faim)") != null
		or game._toasts.find_toast("Grève : 3 personnages arrêtent le travail (l'épuisement)") != null, "un toast d'alerte dit pourquoi")
	var told: Narrator.Entry = _told("greve")
	check(told != null and (told.text.contains("nourrissez") or told.text.contains("reposer")), "le narrateur dit comment la régler")
	game._narrator_box.close()
	check(game.refuses(unhappy[0]), "en grève, ils refusent tout travail")
	for v: Human in unhappy:
		_calm(v)
		v._update_mood_conditions(0.1)
	game.check_strike()
	check(not game.is_on_strike() and _told("greve_fin") != null, "la cause réglée, la grève cesse")
	game._narrator_box.close()

# --- 5 : le départ -----------------------------------------------------------------------
func _check_departure() -> void:
	var v: Human = _new_human()
	await frames(2)
	_make_unhappy(v)
	v.mood.unhappy_time = Life.month_seconds()
	var pop: int = game.population_used()
	var queue: int = game._town_center.get_queue_size()
	game.check_departures()
	check(v.retired and not game._villagers.has(v) and game.population_used() == pop - 1,
		"5. le départ : mécontent depuis un mois, il quitte le village et libère sa place")
	check(game._town_center.get_queue_size() == queue, "personne ne le remplace d'office")
	check(game._toasts.find_toast("%s quitte le village, mécontent%s" % [v.get_display_name(), "e" if v.is_female() else ""]) != null
		and _told("depart") != null, "un toast et le narrateur l'annoncent")
	game._narrator_box.close()
	var still: Human = game._villagers[0]
	_calm(still)
	still.mood.update(1.0)
	check(still.mood.unhappy_time == 0.0, "content, le compteur reste à zéro")

# --- 6 : la fête -----------------------------------------------------------------------
func _check_party() -> void:
	for v: Human in game._villagers:
		_calm(v)
	game.celebrate_village("la belle récolte")
	var all: bool = game._villagers.all(func(v: Human) -> bool: return v.mood.has_feeling("fete") and v.mood.value() >= 100.0)
	check(all, "6. la fête : l'humeur de tout le village est au plus haut")
	check(game._toasts.find_toast("Le village fait la fête : la belle récolte") != null and _told("fete") != null,
		"un toast et le narrateur l'annoncent")
	game._narrator_box.close()
	for v: Human in game._villagers:
		_calm(v)

# --- 7 : le deuil, pas pour une retraite --------------------------------------------------
func _check_grief() -> void:
	var old: Human = game._villagers[-1]
	old.life.age = old.life.lifespan - 1.0
	game.retire(old, false)
	var sad: bool = game._villagers.any(func(v: Human) -> bool: return v.mood.has_feeling("deuil"))
	check(not sad, "7. une retraite n'entraîne pas de deuil")
	var dead: Human = game._villagers[-1]
	dead.health.take_damage(10000.0)
	var mourning: bool = game._villagers.all(func(v: Human) -> bool: return v.mood.has_feeling("deuil"))
	check(mourning, "une mort, si : le village est en deuil")
	for v: Human in game._villagers:
		_calm(v)

# --- 8 : la contagion ------------------------------------------------------------------
func _check_contagion() -> void:
	var a: Human = game._villagers[0]
	var b: Human = game._villagers[1]
	b.position = a.position + Vector2(20, 10)
	for v: Human in game._villagers:
		if v != a and v != b:
			v.position = a.position + Vector2(900, 450)
	_make_unhappy(b)
	game.spread_moods()
	check(a.mood.contagion < 0.0 and b.mood.contagion > 0.0,
		"8. la contagion : le mécontent fait baisser l'humeur de son voisin (%d), le content remonte la sienne (+%d)"
		% [roundi(a.mood.contagion), roundi(b.mood.contagion)])
	check(absf(a.mood.contagion) <= 15.0, "sans dépasser 15 points")
	_calm(b)

# --- Le visage du village, l'article --------------------------------------------------
func _check_face_and_texts() -> void:
	game._update_mood_face()
	check(game._mood_face != null and game._mood_face.tooltip_text.begins_with("Humeur du village"),
		"le bandeau montre le visage du village : « %s »" % game._mood_face.tooltip_text)
	check(Encyclopedia.unknown_values("humeur").is_empty(), "l'article « L'humeur » lit ses chiffres dans les réglages")
