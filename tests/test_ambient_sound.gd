extends "res://tests/base_test.gd"

## Les sons de la nature (#59) : les fichiers, ce qu'on entend selon l'heure,
## le temps qu'il fait et la saison, le silence des bêtes au danger, le volume.

var nature: AmbientSound = null

func run() -> void:
	nature = game.nature_sound
	check(nature != null, "la partie a ses sons de la nature")
	if nature == null:
		return
	# on fait passer le temps à la main
	nature.set_process(false)
	_check_files()
	_check_day()
	_check_weather()
	_check_night()
	_check_winter()
	_check_danger()
	_check_pause()
	await _check_volume()

func _set_weather(kind: Weather.Kind) -> void:
	game.weather.previous = kind
	game.weather.current = kind
	game.weather.blend = 1.0

func _set_time(night: bool, month: int = 0) -> void:
	game.clock.elapsed = (float(month) + (0.9 if night else 0.3)) * GameClock.MONTH_SECONDS

## Le nombre de cris entendus en « seconds » secondes.
func _calls(seconds: float) -> Array[String]:
	nature._voice.stop()  # un chant déjà commencé ne compte pas
	var heard: Array[String] = []
	for i in int(seconds):
		var before: float = nature._wait
		nature.advance(1.0)
		if nature._wait > before and nature._voice.playing:
			heard.append(nature.last_call)
			nature._voice.stop()
	return heard

func _check_files() -> void:
	var ok: bool = true
	var all: Array = AmbientSound.LOOPS.duplicate()
	all.append_array(AmbientSound.cfg().get_value("cris", "jour", []))
	all.append_array(AmbientSound.cfg().get_value("cris", "nuit", []))
	for id: String in all:
		ok = ok and ResourceLoader.exists(AmbientSound.DIR % id) and AmbientSound.stream_of(id) != null
	check(ok and all.size() == 8, "les trois boucles et les cinq cris ont leur fichier son")
	ok = true
	for id: String in Weather.IDS:
		ok = ok and AmbientSound.cfg().has_section_key("temps", id)
	check(ok, "chaque temps qu'il fait a ses réglages")

func _check_day() -> void:
	_set_time(false)
	_set_weather(Weather.Kind.CLEAR)
	nature.advance(10.0)
	check(nature.levels["pluie"] == 0.0 and nature.levels["grillons"] == 0.0, "un beau jour : ni pluie, ni grillons")
	var heard: Array[String] = _calls(300.0)
	check(heard.size() >= 20 and heard.size() <= 80, "des oiseaux chantent toutes les 4 à 11 secondes (%d en 5 minutes)" % heard.size())
	check(not "hibou" in heard, "pas de hibou en plein jour")
	var twice: bool = false
	for i in range(1, heard.size()):
		twice = twice or heard[i] == heard[i - 1]
	check(not twice, "jamais deux fois de suite le même chant")

func _check_weather() -> void:
	_set_weather(Weather.Kind.RAIN)
	nature.advance(0.5)
	var early: float = nature.levels["pluie"]
	nature.advance(10.0)
	check(early > 0.0 and early < nature.levels["pluie"], "l'averse arrive peu à peu")
	check(nature._players["pluie"].playing, "la pluie s'entend")
	check(_calls(120.0).is_empty(), "sous la pluie, les oiseaux se taisent")
	var rain: float = nature.levels["pluie"]
	_set_weather(Weather.Kind.STORM)
	nature.advance(10.0)
	check(nature.levels["pluie"] > rain and nature.levels["vent"] > 0.5, "l'orage : une pluie plus forte, et du vent")
	_set_weather(Weather.Kind.WINDY)
	nature.advance(10.0)
	check(is_equal_approx(nature.levels["vent"], 1.0) and not nature._players["pluie"].playing, "le vent fort souffle, la pluie s'est tue")

func _check_night() -> void:
	_set_weather(Weather.Kind.CLEAR)
	_set_time(true)
	nature.advance(10.0)
	check(nature._players["grillons"].playing, "la nuit, les grillons chantent")
	var heard: Array[String] = _calls(600.0)
	check(not heard.is_empty() and heard.size() < 45 and heard.count("hibou") == heard.size(), "la nuit, on n'entend que le hibou, de loin en loin")
	_set_time(false)
	nature.advance(10.0)
	check(not nature._players["grillons"].playing, "au lever du jour, les grillons s'arrêtent")

func _check_winter() -> void:
	_set_time(true, 10)
	nature.advance(10.0)
	check(nature.levels["grillons"] == 0.0, "l'hiver, pas de grillons")
	_set_time(false, 10)
	check(not "coucou" in nature.callers(false) and "merle" in nature.callers(false), "l'hiver, pas de coucou")
	_set_time(false)
	check("coucou" in nature.callers(false), "le coucou revient au printemps")

func _check_danger() -> void:
	_set_time(true)
	nature.advance(10.0)
	game.music.wave_warned()
	nature.advance(10.0)
	check(nature.in_danger() and nature.levels["grillons"] == 0.0, "une vague est annoncée : les bêtes se taisent")
	check(_calls(200.0).is_empty(), "et pas un cri tant que le danger est là")
	game.music.play("calme")
	nature.advance(10.0)
	check(nature.levels["grillons"] > 0.0, "le calme revient, les grillons aussi")

func _check_pause() -> void:
	check(nature.process_mode == Node.PROCESS_MODE_PAUSABLE, "la nature se tait avec la pause")

func _check_volume() -> void:
	# créé pendant la partie, un bus reste muet dans la version web
	check("&\"%s\"" % Music.NATURE_BUS in FileAccess.get_file_as_string("res://default_bus_layout.tres"),
		"le bus Nature est déclaré dans default_bus_layout.tres")
	var level: int = Settings.nature_level
	var bus: int = AudioServer.get_bus_index(Music.NATURE_BUS)
	Settings.set_nature_level(0)
	Music.apply_volumes()
	check(AudioServer.is_bus_mute(bus) and not AudioServer.is_bus_mute(AudioServer.get_bus_index(Music.SFX_BUS)),
		"la nature se coupe sans couper les bruitages")
	Settings.set_nature_level(level)
	Music.apply_volumes()
	check(not AudioServer.is_bus_mute(bus), "et se remet")
	game._game_menu.open()
	check(game._game_menu.nature_choice.selected == level, "le menu de la partie montre le volume de la nature")
	await frames(2)
	await shot("menu", cam.position, 1.0)
	game._game_menu.close()
