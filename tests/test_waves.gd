extends "res://tests/base_test.gd"

## Les vagues d'attaque (#79), mode Survie : le calendrier de vagues.cfg
## (5 vagues en Facile, la première après 10 minutes, puis une toutes les
## 5 minutes), l'annonce, l'arrivée au bord de la carte, la marche sur le
## village, la vague repoussée, la victoire après la dernière, la défaite
## quand la Maison commune tombe, et l'écran de fin.

func wants_mode() -> String:
	return "survie"

var tc: TownCenter
var raids: Raids

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	_check_schedule()
	raids = game.raids
	check(raids != null and raids.waves.difficulty == game.difficulty, "le mode Survie lance le calendrier des vagues")
	if raids == null:
		return
	_check_goal()
	await _check_warning()
	await _check_first_wave()
	await _check_victory()
	await _check_defeat()
	_check_texts()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

## Le texte d'un libellé, espaces insécables remis en espaces ordinaires.
func _plain(text: String) -> String:
	return text.replace(Encyclopedia.NBSP, " ").replace("\u00a0", " ")

func _kill_all() -> void:
	for u: Human in game.foes():
		u.health.kill()
	await frames(2)

# --- Le calendrier ----------------------------------------------------------------
func _check_schedule() -> void:
	var easy: Waves = Waves.make("facile")
	check(easy.count() == 5, "Facile : 5 vagues (décision du PO)")
	check(is_equal_approx(easy.time_of(0), 600.0) and is_equal_approx(easy.time_of(4), 1800.0),
		"la première après 10 minutes, la dernière à 30 minutes")
	check(easy.composition(0) == {"pillard": 1} and easy.composition(3) == {"pillard": 3, "chevalier": 1}
		and easy.composition(4) == {"pillard": 4, "chevalier": 2}, "1, 2, 3 pillards, puis 3 + 1 et 4 + 2 chevaliers")
	check(Waves.describe(easy.composition(4)) == "4 pillards et 2 chevaliers" and Waves.describe(easy.composition(0)) == "1 pillard",
		"la composition s'écrit en mots")
	check(Waves.make("normale").count() == 10 and Waves.make("difficile").count() == 10,
		"Normale et Difficile : 10 vagues")
	check(Waves.make("difficile").first < easy.first, "en Difficile, la première vague arrive plus tôt")
	check(Waves.difficulties() == ["facile", "normale", "difficile"], "trois difficultés au choix")
	check(Waves.make("inconnue").difficulty == "facile", "une difficulté inconnue retombe sur Facile")

# --- L'objectif en haut de l'écran -------------------------------------------------
func _check_goal() -> void:
	game._update_goal()
	check(game._goal_label.visible and _plain(game._goal_label.text).begins_with("Survie : vague 1 sur %d dans " % raids.waves.count()),
		"l'objectif affiche la prochaine vague et le temps restant (%s)" % _plain(game._goal_label.text))
	for s: String in raids.sides:
		if not s in Waves.SIDES:
			check(false, "chaque vague vient d'un des quatre côtés")
			return
	check(raids.sides.size() == raids.waves.count(), "le côté de chaque vague est tiré avec la carte")

# --- L'annonce -----------------------------------------------------------------------
func _check_warning() -> void:
	raids.elapsed = raids.waves.time_of(0) - Waves.warning() - 0.5
	raids.tick()
	check(game.foes().is_empty(), "rien n'arrive avant l'heure")
	raids.elapsed = raids.waves.time_of(0) - Waves.warning() + 0.1
	raids.tick()
	await frames(2)
	var side: String = Waves.SIDE_NAMES[raids.sides[0]]
	check(game._toasts.find_toast("Une vague ennemie approche par %s : dans 1 min" % side) != null,
		"toast « Une vague ennemie approche par %s : dans 1 min »" % side)
	var told: Narrator.Entry = _told("vague_annoncee")
	check(told != null and told.text.contains("1 pillard") and told.text.contains(side), "le narrateur annonce la vague, son côté et sa composition")
	check(game.foes().is_empty(), "la vague n'est pas encore là")
	check(Trade.panic > 0.03 and not game.is_at_war(), "l'annonce inquiète le marché (%.2f)" % Trade.panic)

# --- La première vague ----------------------------------------------------------------
func _check_first_wave() -> void:
	raids.skip_to_next()
	await frames(2)
	var foes: Array[Human] = game.foes()
	check(foes.size() == 1 and foes[0] is Raider and foes[0].faction == Unit.Faction.ENEMY,
		"la vague 1 : un pillard")
	if foes.is_empty():
		return
	var corner: Vector2 = game._tile_to_screen(raids.spawn_tile(raids.sides[0]).x, raids.spawn_tile(raids.sides[0]).y)
	check(foes[0].position.distance_to(corner) < 400.0 and foes[0].position.distance_to(tc.position) > 600.0,
		"il apparaît au bord de la carte, loin du village")
	check(foes[0].is_raiding(), "il marche sur le village")
	check(game._toasts.find_toast("La vague 1 sur 5 arrive par %s" % Waves.SIDE_NAMES[raids.sides[0]]) != null,
		"toast « La vague 1 sur 5 arrive »")
	game._update_goal()
	check(_plain(game._goal_label.text).contains("vague 2 sur 5") and _plain(game._goal_label.text).contains("· 1 ennemi"),
		"l'objectif compte l'ennemi sur la carte (%s)" % _plain(game._goal_label.text))
	var walked: bool = await wait_until(func() -> bool: return foes[0].position.distance_to(tc.position) < 500.0, 30.0)
	check(walked, "il s'approche de la Maison commune")
	var fear: float = Trade.panic
	check(fear > 0.08 and game.is_at_war(), "la vague en marche fait peur au marché (%.2f)" % fear)
	await _kill_all()
	check(Trade.panic < fear * 0.6 and not game.is_at_war(), "repoussée, le marché respire (%.2f)" % Trade.panic)
	check(raids.repelled_count == 1 and game._toasts.find_toast("Vague 1 sur 5 repoussée") != null,
		"son dernier pillard tombé, la vague est repoussée")
	check(_told("vague_repoussee") != null, "le narrateur le dit")
	check(int(game.tally["ennemis"]) == 1, "le bilan compte l'ennemi abattu")
	check(not game.game_over, "la partie continue")

# --- La victoire ------------------------------------------------------------------------
func _check_victory() -> void:
	tc.health.hp = tc.health.max_hp
	for i in range(1, raids.waves.count()):
		raids.skip_to_next()
		if i == 1:
			check(game.foes().is_empty() and raids.next == 1, "F10 mène d'abord à l'annonce de la vague suivante")
		while raids.next <= i:
			raids.skip_to_next()
		await frames(2)
		var want: int = raids.waves.size_of(i)
		if game.foes().size() != want:
			check(false, "la vague %d compte %d pillards (%d)" % [i + 1, want, game.foes().size()])
		if i == raids.waves.count() - 1:
			check(game.foes().filter(func(u: Human) -> bool: return u is Knight).size() == 2,
				"la dernière vague amène 2 chevaliers")
			check(not game.game_over, "pas de victoire tant que la dernière vague est debout")
		await _kill_all()
	await frames(2)
	check(raids.finished and game.game_over and game.victory, "toutes les vagues repoussées : victoire")
	var end: EndScreen = game.get_end_screen()
	check(end.visible and _plain(end.title_label.text) == "Victoire !", "l'écran de fin annonce la victoire")
	check(_plain(end.summary_label.text).contains("Vagues repoussées : 5 sur 5") and _plain(end.summary_label.text).contains("Durée"),
		"le bilan donne la durée et les vagues repoussées")
	check(end.replay_button.text == "Rejouer cette carte" and end.title_button.text == "Écran titre",
		"boutons « Rejouer cette carte » et « Écran titre »")
	var seed_before: int = Settings.map_seed
	game.prepare_replay()
	check(not Settings.tutorial_requested and Settings.map_seed == game.map_seed, "rejouer une partie de Survie : pas de tutoriel")
	Settings.map_seed = seed_before
	check(get_tree().paused, "le jeu s'arrête derrière l'écran de fin")
	check(_told("victoire") != null, "le narrateur dit la victoire")
	get_tree().paused = false

# --- La défaite ---------------------------------------------------------------------------
func _check_defeat() -> void:
	# on rejoue la fin : la Maison commune tombe
	game.game_over = false
	game.victory = false
	game.get_end_screen().visible = false
	tc.health.kill()
	await frames(2)
	var end: EndScreen = game.get_end_screen()
	check(game.game_over and not game.victory and end.visible and _plain(end.title_label.text) == "Défaite",
		"la Maison commune tombée : défaite")
	check(_plain(end.reason_label.text).contains("Maison commune"), "l'écran dit pourquoi")
	check(_told("defaite") != null, "le narrateur dit la défaite")
	get_tree().paused = false

# --- Les textes ----------------------------------------------------------------------------
func _check_texts() -> void:
	check(Encyclopedia.has_article("vagues") and Encyclopedia.unknown_values("vagues").is_empty(),
		"l'article « Les vagues d'attaque » existe et tous ses chiffres sont connus")
	check(EndScreen.duration_text(32 * 60 + 10) == "32 min" and EndScreen.duration_text(65 * 60) == "1 h 05",
		"la durée s'écrit en minutes, puis en heures")
	check(game.clock_text(545.0) == "9:05", "le temps restant s'écrit « 9:05 »")
