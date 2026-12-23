extends "res://tests/base_test.gd"

## La musique et les bruitages (8 bits, demande du PO du 19/12/2026) : les
## sections fabriquées par tools/music, le chef d'orchestre qui change de
## section sur les événements (brutalement ou à la mesure), les bruitages et
## leurs volumes.

var m: Music = null

func run() -> void:
	m = game.music
	check(m != null, "la partie a son chef d'orchestre")
	if m == null:
		return
	m.fake_time = 1000.0
	_check_files()
	_check_bar_math()
	await _check_calm()
	await _check_wave()
	await _check_quake()
	await _check_fight()
	await _check_sfx()
	_check_volumes()
	await _check_game_over()

## Avance le temps imposé, puis laisse passer une image.
func _advance(seconds: float) -> void:
	m.fake_time += seconds
	await frames(1)

func _check_files() -> void:
	var all_ok: bool = true
	for s: String in ["titre", "paix", "nuit", "alerte", "tension", "seisme", "combat", "victoire", "quete", "mystere", "defaite"]:
		var path: String = str(Music.cfg().get_value(s, "fichier", ""))
		all_ok = all_ok and Music.has_section(s) and ResourceLoader.exists(path) and load(path) is AudioStream
	check(all_ok, "les onze sections existent, chacune avec son fichier son")
	check(is_equal_approx(float(Music.cfg().get_value("titre", "longueur", 0.0)), float(Music.cfg().get_value("paix", "longueur", 1.0))),
		"l'écran titre joue le même thème que la partie, de la même longueur")
	var sfx_ok: bool = true
	for s: String in ["hache", "pioche", "marteau", "piece", "epee", "coup", "foudre", "ecroulement", "grondement", "fracas"]:
		var path: String = str(Music.cfg().get_value("bruitages", s, ""))
		sfx_ok = sfx_ok and ResourceLoader.exists(path) and load(path) is AudioStream
	check(sfx_ok, "les dix bruitages existent (dont le grondement et le fracas du séisme)")
	check(bool(Music.cfg().get_value("paix", "boucle", false)) and not bool(Music.cfg().get_value("alerte", "boucle", true)),
		"la paix tourne en boucle, l'alerte se joue une fois")
	check(str(Music.cfg().get_value("alerte", "suite", "")) == "tension" and str(Music.cfg().get_value("victoire", "suite", "")) == Music.CALM,
		"après l'alerte vient la tension ; après la victoire, le calme")
	var quest: float = float(Music.cfg().get_value("quete", "longueur", 0.0))
	check(quest >= 3.0 and quest <= 4.0 and str(Music.cfg().get_value("quete", "suite", "")) == Music.CALM, "une quête réussie : 3 à 4 secondes, puis le calme")
	check(is_equal_approx(Music.bar_of("paix"), 2.5) and is_equal_approx(Music.bar_of("combat"), 1.6),
		"une mesure dure 2,5 s en paix (96 à la noire), 1,6 s au combat (150)")
	check(AudioServer.get_bus_index(Music.MUSIC_BUS) != -1 and AudioServer.get_bus_index(Music.SFX_BUS) != -1,
		"deux bus de son : Musique et Bruitages")

func _check_bar_math() -> void:
	check(is_equal_approx(Music.wait_to_bar(0.0, 2.5), 0.0), "pile sur la barre de mesure : on change tout de suite")
	check(is_equal_approx(Music.wait_to_bar(1.0, 2.5), 1.5), "au milieu d'une mesure : on attend sa fin")
	check(is_equal_approx(Music.wait_to_bar(23.0, 2.5), 2.0), "le compte suit les mesures, même après plusieurs boucles")

func _check_calm() -> void:
	m.start(false)
	check(m.current == "paix" and m._player.playing, "le jour, le village joue la paix")
	m.set_night(true)
	check(m.current == "paix" and m.pending == "nuit", "la nuit tombe : la berceuse attend la fin de la mesure")
	await _advance(Music.bar_of("paix") + 0.01)
	check(m.current == "nuit", "à la mesure suivante, la nuit joue")
	m.set_night(false)
	await _advance(Music.bar_of("nuit") + 0.01)
	check(m.current == "paix", "au lever du jour, la paix revient")

func _check_wave() -> void:
	await _advance(0.7)
	m.wave_warned()
	check(m.current == "alerte", "une vague annoncée coupe la musique net : la sirène")
	await _advance(float(Music.cfg().get_value("alerte", "longueur", 0.0)) + 0.01)
	check(m.current == "tension", "après la sirène, la tension en attendant la vague")
	m.wave_started()
	check(m.current == "combat" and m.wave_active, "la vague arrive : le combat, tout de suite")
	await _advance(Music.FIGHT_CALM + 5.0)
	check(m.current == "combat", "tant que la vague est là, le combat continue, même sans coup")
	await _advance(0.3)
	m.wave_repelled()
	check(m.current == "combat" and m.pending == "victoire", "la vague repoussée : la fanfare attend la fin de la mesure")
	await _advance(Music.bar_of("combat"))
	check(m.current == "victoire", "puis la fanfare joue")
	await _advance(float(Music.cfg().get_value("victoire", "longueur", 0.0)) + 0.01)
	check(m.current == "paix", "après la fanfare, le calme revient")

## Le séisme (demande du PO du 20/12) : la sirène aux signes, la tension
## jusqu'au choc, la musique du séisme au choc, puis le calme.
func _check_quake() -> void:
	m.quake_warned()
	check(m.current == "alerte", "les signes d'un séisme : la sirène coupe la musique")
	await _advance(float(Music.cfg().get_value("alerte", "longueur", 0.0)) + 0.01)
	check(m.current == "tension", "puis la tension jusqu'au choc")
	m.quake_struck()
	check(m.current == "seisme", "le choc : la musique du séisme, tout de suite")
	await _advance(Music.QUAKE_MUSIC * 0.6)
	m.quake_struck()  # une réplique la relance
	await _advance(Music.QUAKE_MUSIC * 0.6)
	check(m.current == "seisme", "une réplique rallonge la musique du séisme")
	await _advance(Music.QUAKE_MUSIC * 0.5)
	check(m.current == "paix" or m.pending == "paix", "puis le calme revient, à la mesure")
	await _advance(Music.bar_of("seisme") + 0.01)
	check(m.current == "paix", "et la paix rejoue")
	m.wave_started()
	m.quake_warned()
	m.quake_struck()
	check(m.current == "combat", "pendant une vague, la musique du combat reste")
	m.wave_repelled()
	await _advance(Music.bar_of("combat") + 0.01)
	await _advance(float(Music.cfg().get_value("victoire", "longueur", 0.0)) + 0.01)
	m._last_sfx.clear()
	check(m.sfx("grondement", Vector2.INF, -9.0) and is_equal_approx(m._sfx_ui.volume_db, -9.0),
		"le grondement s'entend partout, plus doux pour un petit séisme")
	check(m.sfx("piece") and is_equal_approx(m._sfx_ui.volume_db, 0.0), "les autres bruitages gardent leur volume")

func _check_fight() -> void:
	var v: Human = game._villagers[0]
	var foe: Human = game.spawn_foe("pillard", v.position + Vector2(400, 0))
	v.attacked.emit(v, foe)
	check(m.current == "combat", "un pillard frappe un villageois : le combat, tout de suite")
	check(m._last_sfx.has("epee"), "et l'acier sonne")
	await _advance(Music.FIGHT_CALM * 0.5)
	foe.attacked.emit(foe, v)
	await _advance(Music.FIGHT_CALM * 0.7)
	check(m.current == "combat", "chaque coup rallonge le combat")
	await _advance(Music.FIGHT_CALM * 0.5)
	check(m.pending == "paix" or m.current == "paix", "plus un coup depuis 15 s : le calme revient, à la mesure")
	await _advance(Music.bar_of("combat") + 0.01)
	check(m.current == "paix", "et la paix rejoue")
	foe.queue_free()
	await frames(1)

func _check_sfx() -> void:
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._villagers[0].position)
	m._last_sfx.clear()
	cam.position = tree.global_position
	await frames(2)
	game._on_struck(game._villagers[0], tree)
	check(m._last_sfx.has("hache"), "un coup de hache sur un arbre : le bruit de la hache")
	check(not m.sfx("hache", tree.global_position), "le même bruitage ne repart pas tout de suite (pas de mur de bruit)")
	await _advance(0.2)
	check(not m.sfx("pioche", tree.global_position + Vector2(Music.SFX_RANGE * 3.0, 0.0)), "trop loin de l'écran : on n'entend pas")
	check(m.sfx("piece"), "un bruitage sans position s'entend partout")
	check(not m.sfx("inconnu"), "un bruitage inconnu ne joue rien")

func _check_volumes() -> void:
	var level: int = Settings.music_level
	Settings.set_music_level(0)
	Music.apply_volumes()
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index(Music.MUSIC_BUS)), "musique coupée : le bus est muet")
	Settings.set_music_level(3)
	Music.apply_volumes()
	var i: int = AudioServer.get_bus_index(Music.MUSIC_BUS)
	check(not AudioServer.is_bus_mute(i) and is_equal_approx(AudioServer.get_bus_volume_db(i), 0.0), "musique forte : plein volume")
	Settings.set_music_level(level)
	Music.apply_volumes()
	check(Settings.SOUND_LABELS.size() == Settings.SOUND_SCALES.size() and Settings.SFX_LABELS.size() == Settings.SOUND_SCALES.size(),
		"quatre volumes : coupé, doux, normal, fort")

func _check_game_over() -> void:
	m.quest_done()
	check(m.current == "quete", "une quête réussie : sa musique, tout de suite")
	await _advance(float(Music.cfg().get_value("quete", "longueur", 0.0)) + 0.01)
	check(m.current == m.calm_section(), "puis le calme revient")
	m.game_over(false)
	check(m.current == "defaite", "la partie perdue : la défaite, tout de suite")
	m.fight()
	check(m.current == "defaite", "plus de combat après la fin")
	await _advance(float(Music.cfg().get_value("defaite", "longueur", 0.0)) + 0.01)
	check(m.current == "" and not m._player.playing, "puis le silence")
