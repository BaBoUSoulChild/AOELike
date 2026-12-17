extends "res://tests/base_test.gd"

## Le pillard (sprint 17, choix du PO du 17/12) : l'homme d'armes des vagues,
## plus faible que le soldat du village (40 PV, attaque 4, défense 1, un coup
## toutes les 1,5 s). Trois villageois le battent ; un soldat seul aussi.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	_check_sheet()
	await _check_three_villagers()
	await _check_soldier()
	_check_texts()

# --- Sa fiche ---------------------------------------------------------------------------
func _check_sheet() -> void:
	var sheet: Dictionary = UnitStats.class_sheet("pillard")
	check(int(sheet["pv"]) == 40 and int(sheet["attaque"]) == 4 and int(sheet["defense"]) == 1
		and float(sheet["cadence"]) == 1.5, "le pillard : 40 PV, attaque 4, défense 1, un coup toutes les 1,5 s")
	var soldier: Dictionary = UnitStats.class_sheet("soldat")
	check(int(soldier["pv"]) == 45 and int(soldier["attaque"]) == 6 and int(soldier["defense"]) == 2,
		"le soldat du village ne change pas")
	check(UnitStats.production_cost("pillard").is_empty(), "le pillard ne se produit pas")
	for d: String in Waves.difficulties():
		var w: Waves = Waves.make(d)
		var uses_soldier: bool = false
		for i in w.count():
			uses_soldier = uses_soldier or w.composition(i).has("soldat")
		check(not uses_soldier and w.composition(0).has("pillard"), "%s : les vagues envoient des pillards" % Waves.name_of(d))
	var foe: Human = game.spawn_foe("pillard", tc.position + Vector2(900.0, 500.0))
	check(foe is Raider and foe.class_id == "pillard" and foe.vigilant and foe.is_brave(),
		"un pillard apparaît : vigilant, il riposte toujours")
	check(foe._sprite != null and foe._sprite.material != null, "il porte la couleur de son camp")
	foe.health.kill()

## Trois villageois face à un pillard, sur ordre d'attaque.
func _fight(attackers: Array[Human], foe: Human) -> bool:
	for v: Human in attackers:
		v.attack(foe)
	await wait_until(func() -> bool:
		return foe.is_dead() or attackers.all(func(v: Human) -> bool: return v.is_dead()), 90.0)
	return foe.is_dead()

func _check_three_villagers() -> void:
	park_others([])
	var spot: Vector2 = tc.position + Vector2(500.0, 300.0)
	var three: Array[Human] = []
	for i in 3:
		var v: Human = game._villagers[i]
		v.position = spot + Vector2(40.0 * i, 0.0)
		v.stop()
		three.append(v)
	var foe: Human = game.spawn_foe("pillard", spot + Vector2(40.0, 60.0))
	foe.stop()
	var won: bool = await _fight(three, foe)
	var alive: int = three.filter(func(v: Human) -> bool: return not v.is_dead()).size()
	check(won, "trois villageois battent un pillard (%d survivant(s))" % alive)
	check(alive >= 1, "au moins un villageois survit")

func _check_soldier() -> void:
	var spot: Vector2 = tc.position + Vector2(-500.0, 300.0)
	var guard: Human = game._spawn_villager_at(game.TC_TILE.x - 6, game.TC_TILE.y + 6, "soldat")
	guard.position = spot
	guard.stop()
	var foe: Human = game.spawn_foe("pillard", spot + Vector2(40.0, 30.0))
	foe.stop()
	var one: Array[Human] = [guard]
	check(await _fight(one, foe), "un soldat du village bat seul un pillard")

func _check_texts() -> void:
	check(Encyclopedia.source("ennemis").contains("{pillard.pv}") and Encyclopedia.value_text("pillard.pv") == "40"
		and Encyclopedia.unknown_values("ennemis").is_empty(), "l'article « L'ennemi » présente le pillard et ses chiffres")
