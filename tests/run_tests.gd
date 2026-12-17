extends Node

## Lanceur des tests automatisés. Exécute chaque `tests/test_*.gd` sur une
## partie neuve, affiche PASS/FAIL ligne par ligne puis le bilan, et quitte
## avec le code 1 si une vérification échoue (utile pour la CI).
##
## Arguments après `--` :
##   --shots=DOSSIER   enregistre des captures d'écran (pas en mode headless)
##   --only=NOM        ne lance que les fichiers dont le nom contient NOM

const TESTS_DIR: String = "res://tests"

func _ready() -> void:
	var shots_dir: String = ""
	var only: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots_dir = arg.trim_prefix("--shots=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	if DisplayServer.get_name() == "headless":
		shots_dir = ""
	if shots_dir != "":
		DirAccess.make_dir_recursive_absolute(shots_dir)

	# une sauvegarde propre à ce processus (voir SaveGame.path)
	SaveGame.path = "user://partie-test-%d.json" % OS.get_process_id()
	var passes: int = 0
	var fails: int = 0
	var files: PackedStringArray = _test_files(only)
	for path: String in files:
		var script: GDScript = load(path) as GDScript
		if script == null or not script.can_instantiate():
			print("[%s] FAIL le script ne se charge pas (erreur de syntaxe ?)" % path.get_file())
			fails += 1
			continue
		var test: Node = script.new()
		test.shots_dir = shots_dir
		add_child(test)
		await test.start_game()
		await test.run()
		Engine.time_scale = 1.0
		passes += test.passes
		fails += test.fails
		test.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	print("")
	SaveGame.delete()
	print("BILAN : %d fichier(s), %d vérification(s) réussie(s), %d échec(s)" % [files.size(), passes, fails])
	print("TESTS OK" if fails == 0 and passes > 0 else "TESTS EN ÉCHEC")
	get_tree().quit(0 if fails == 0 and passes > 0 else 1)

func _test_files(only: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for f: String in DirAccess.get_files_at(TESTS_DIR):
		if f.begins_with("test_") and f.ends_with(".gd") and (only == "" or only in f):
			out.append(TESTS_DIR + "/" + f)
	out.sort()
	return out
