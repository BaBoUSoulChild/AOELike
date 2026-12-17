extends RefCounted

class_name Costs

## Les prix (#53) : un dictionnaire ressource → quantité, comme
## {"bois": 225, "or": 50}. Mis en mots pour le joueur, dans l'ordre
## bois, pierre, nourriture, or (« 40 nourriture et 20 or », #46).

const ORDER: Array[String] = ["bois", "pierre", "nourriture", "or"]

## « 30 bois », « 225 bois et 50 or », « 95 bois, 185 pierre et 50 or ».
static func text(cost: Dictionary) -> String:
	var parts: Array[String] = []
	for res: String in ORDER:
		var n: int = int(cost.get(res, 0))
		if n > 0:
			parts.append("%d %s" % [n, res])
	if parts.is_empty():
		return "gratuit"
	if parts.size() == 1:
		return parts[0]
	return ", ".join(PackedStringArray(parts.slice(0, parts.size() - 1))) + " et " + parts[-1]

## « de bois », « d'or ».
static func of_word(res: String) -> String:
	return ("d'" if res.left(1) in ["a", "e", "i", "o", "u"] else "de ") + res

## La ressource avec son article partitif : « du bois », « de la pierre »,
## « de l'or » (#155).
static func partitive(res: String) -> String:
	if res.left(1) in ["a", "e", "i", "o", "u"]:
		return "de l'" + res
	return ("de la " if res in ["pierre", "nourriture"] else "du ") + res

## Le prix multiplié par f, arrondi à l'unité inférieure (ce qu'on rend à
## l'annulation d'un chantier).
static func scaled_down(cost: Dictionary, f: float) -> Dictionary:
	var out: Dictionary = {}
	for res: String in cost:
		var n: int = floori(float(cost[res]) * f + 0.0001)
		if n > 0:
			out[res] = n
	return out
