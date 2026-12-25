class_name Art
extends RefCounted
## Où sont rangés les dessins (#91). Les rayons sont écrits dans
## resources/dessins.cfg, que lisent aussi les scripts de dessin
## (tools/pixel-art/art_paths.py) : changer un dessin de dossier ne demande
## pas de toucher au code qui compose son nom (« qui », activité, direction).
##
## Un dessin fixe garde son « preload » avec son chemin entier : Godot le
## vérifie à la compilation.

const RULES_PATH: String = "res://resources/dessins.cfg"
const DEFAULT: String = "defaut"

static var _rules: Dictionary = {}


## Le chemin du dessin « name » (sans .png) de la famille « kind » :
## units, boats, buildings, resources ou ui.
static func path(kind: String, name: String) -> String:
	return "res://assets/%s/%s.png" % [folder(kind, name), name]


static func texture(kind: String, name: String) -> Texture2D:
	return load(path(kind, name)) as Texture2D


## Le dossier, sous assets/. Une tête (portrait_<qui>, far_<qui>) est rangée
## avec les autres dessins de <qui>.
static func folder(kind: String, name: String) -> String:
	var hit: String = _match(kind, name)
	if hit == "" and kind == "ui":
		for head: String in ["portrait_", "far_"]:
			if name.begins_with(head):
				var who: String = name.trim_prefix(head)
				hit = _match("units", who)
				if hit == "":
					hit = _match("boats", who)
	return hit if hit != "" else String(_family(kind)[DEFAULT])


## Le début de nom le plus long l'emporte ; vide si rien ne l'annonce.
static func _match(kind: String, name: String) -> String:
	var family: Dictionary = _family(kind)
	var stem: String = name
	while stem != "":
		if stem != DEFAULT and family.has(stem):
			return family[stem]
		stem = stem.left(maxi(stem.rfind("_"), 0))
	return ""


static func _family(kind: String) -> Dictionary:
	if _rules.is_empty():
		var file := ConfigFile.new()
		var err: Error = file.load(RULES_PATH)
		assert(err == OK, "resources/dessins.cfg illisible")
		for section: String in file.get_sections():
			var family: Dictionary = {}
			for key: String in file.get_section_keys(section):
				family[key] = file.get_value(section, key)
			_rules[section] = family
	return _rules[kind]
