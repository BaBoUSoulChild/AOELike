extends "res://tests/base_test.gd"
## Le rangement des dessins (#91) : resources/dessins.cfg annonce bien le
## dossier de chaque dessin, et aucun dessin ne traîne ailleurs.

const KINDS: Array[String] = ["units", "boats", "buildings", "resources", "ui"]


func run() -> void:
	var strays: Array[String] = []
	var known: Dictionary = {}
	var count: int = 0
	for kind: String in KINDS:
		for folder: String in Art._family(kind).values():
			known["res://assets/" + folder] = true
	for dir: String in known:
		for file: String in DirAccess.get_files_at(dir):
			if not file.ends_with(".png"):
				continue
			count += 1
			var name: String = file.trim_suffix(".png")
			var home: bool = KINDS.any(func(k: String) -> bool: return Art.path(k, name) == dir + "/" + file)
			if not home:
				strays.append(dir + "/" + file)
	check(count > 500 and strays.is_empty(), "les %d dessins sont dans le dossier annoncé (égarés : %s)" % [count, str(strays)])
	check(Art.path("units", "villager_walk_e") == "res://assets/civilizations/bretons/units/villager/villager_walk_e.png",
		"les personnages bretons sont avec la civilisation bretonne")
	check(Art.path("boats", "barque_peche_ewen_e") == "res://assets/story/ewen/barque_peche_ewen_e.png"
		and Art.path("boats", "barque_peche_e").begins_with("res://assets/civilizations/bretons/boats/barque/"),
		"le début de nom le plus long l'emporte : la barque d'Ewen est avec Ewen")
	check(Art.path("ui", "portrait_knight").contains("/units/knight/") and Art.path("ui", "far_bao").contains("story/bao/"),
		"une tête est rangée avec les autres dessins du personnage")
	check(Art.path("units", "berserker") == "res://assets/shared/units/berserker.png",
		"un nom inconnu va dans le dossier commun de sa famille")
