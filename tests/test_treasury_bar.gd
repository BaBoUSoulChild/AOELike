extends "res://tests/base_test.gd"

## Le bandeau des réserves avec le métal, les pièces et la consommation de
## nourriture (#87, sprint 26) : il ne passe pas sous « Encyclopédie ».

func wants_gauges() -> bool:
	return true

func run() -> void:
	game._narrator_box.close()
	game._wood = 4400
	game._stone = 1900
	game._gold = 1600
	game._food = 5000
	game._update_resource_label()
	await frames(3)
	check(game._food_use.visible and game._food_use.text.ends_with("/mois"), "sans pièces, la consommation se lit en toutes lettres")
	_check_room("au départ")
	game._metal = 120
	game._coins = 130
	game._update_resource_label()
	await frames(4)
	check(game._coin_icon.visible and game._metal_icon.visible and game._food_use.visible, "les six compteurs sont là")
	_check_room("avec le métal et les pièces")
	await shot("bandeau", game._town_center.position, 0.8)

func _check_room(when: String) -> void:
	var end: float = game._resource_back.get_global_rect().end.x
	var book: float = game._encyclopedia_button.get_global_rect().position.x
	check(end <= book, "%s, le bandeau s'arrête avant « Encyclopédie » (%d, %d)" % [when, end, book])
