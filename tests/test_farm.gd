extends "res://tests/base_test.gd"

## Fermes (#71) : un champ qu'on moissonne comme un buisson de baies, qui
## reste en chaume une fois moissonné et se ressème contre du bois. Rien ne
## pousse en hiver ; l'été, les baies sont plus abondantes. On marche à
## travers champs.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	_check_catalog()
	var farm: Farm = await _check_build()
	if farm == null:
		return
	await _check_harvest(farm)
	_check_fallow_and_reseed(farm)
	_check_seasons(farm)
	_check_walkable(farm)
	_check_encyclopedia()
	await _check_builders_harvest()
	ResourceNode.crops_grow = true
	ResourceNode.berry_factor = 1.0

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _free_tile(type_id: String) -> Vector2i:
	for r: int in range(3, 12):
		for dx: int in range(-r, r + 1):
			for dy: int in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t: Vector2i = game.TC_TILE + Vector2i(dx, dy)
				if game.can_place(type_id, t):
					return t
	return Vector2i(-1, -1)

# --- Le catalogue ---------------------------------------------------------------
func _check_catalog() -> void:
	check(BuildingCatalog.buildable().has("ferme") and BuildingCatalog.display_name("ferme") == "Ferme",
		"la ferme est dans le catalogue des bâtiments")
	check(BuildingCatalog.cost("ferme") == {"bois": 60} and BuildingCatalog.max_hp("ferme") == 100.0
		and BuildingCatalog.footprint_tiles("ferme") == 8, "60 bois, 100 PV, huit tuiles de côté, 24 m (#125)")
	check(Farm.field_food() == 300 and Farm.reseed_cost() == {"bois": 30},
		"son champ donne 300 de nourriture ; le ressemer coûte 30 bois")
	check(game._build_menu.get_button("ferme", "bois") != null and game._build_menu.get_button("ferme", "pierre") == null,
		"le menu « Construire » propose la ferme, en bois seulement")

# --- La construction -------------------------------------------------------------
func _check_build() -> Farm:
	game._wood = 1000
	var tile: Vector2i = _free_tile("ferme")
	var site: Building = game.place_building("ferme", tile)
	check(site is Farm and not site.built and game._wood == 940, "le chantier de la ferme est posé ; 60 bois retirés")
	if not site is Farm:
		return null
	var farm := site as Farm
	check(farm.field == null and farm.get_texture() != Farm.TEX_RIPE, "un chantier n'a pas encore de champ")
	farm.add_work(null, farm.work_needed, 0.8)
	game._on_building_completed(farm, game._villagers[0])
	await frames(2)
	check(farm.built and farm.field != null and game._resource_nodes.has(farm.field)
		and farm.field.quantity == 300 and farm.field.farm == farm,
		"terminée, elle porte son champ : 300 de nourriture à récolter")
	check(farm.get_texture() == Farm.TEX_RIPE and not farm.field._sprite.visible,
		"le champ est mûr ; c'est la ferme qui le dessine")
	var told: Narrator.Entry = _told("ferme_finie")
	check(told != null and told.text.contains("moissonner"), "le narrateur explique comment s'en servir")
	game._narrator_box.close()
	return farm

# --- La moisson ------------------------------------------------------------------
func _check_harvest(farm: Farm) -> void:
	var v: Villager = game._villagers[0]
	game._deselect_all()
	v.set_selected(true)
	var spot: Vector2 = farm.position + Vector2(20, 6)
	check(game._find_resource_at(spot) == farm.field, "un clic sur le champ vise sa nourriture")
	game._handle_right_action(spot)
	await frames(1)
	check(v._target_resource == farm.field, "clic droit sur le champ : le villageois va moissonner")
	var food0: int = game._food
	var back: bool = await wait_until(func() -> bool: return game._food > food0, 120.0)
	check(back and farm.field.quantity < 300, "il moissonne et rapporte la récolte à la Maison commune (+%d)" % (game._food - food0))
	check(v._sprite.texture != null, "il porte sa récolte")
	game._deselect_all()
	v.stop()
	farm.field.quantity = 150
	await frames(1)
	check(farm.get_texture() == Farm.TEX_GROWING, "à moitié moissonné, le champ s'éclaircit")
	farm.field.quantity = 50
	await frames(1)
	check(farm.get_texture() == Farm.TEX_SOWN, "presque fini, il est ras")

# --- Le chaume, puis le champ ressemé -----------------------------------------
func _check_fallow_and_reseed(farm: Farm) -> void:
	var field: ResourceNode = farm.field
	field.collect(field.quantity * 4 + 4)
	check(field.is_depleted() and is_instance_valid(field) and not game._resource_nodes.has(field),
		"moissonné, le champ reste en place mais ne se récolte plus")
	check(farm.is_fallow() and farm.field_texture() == Farm.TEX_FALLOW, "il est en chaume")
	var told: Narrator.Entry = _told("ferme_epuisee")
	check(told != null and told.text.contains("30 bois"), "le narrateur dit qu'il faut le ressemer (30 bois)")
	game._narrator_box.close()
	check(game.tap_order_makes_sense(farm), "au doigt, taper le champ en chaume donne l'ordre de ressemer")
	var v: Villager = game._villagers[0]
	game._deselect_all()
	v.set_selected(true)
	game._wood = 10
	game._handle_right_action(farm.position + Vector2(30, 0))
	check(farm.is_fallow() and game._wood == 10 and game._toasts.find_toast("Pas assez de ressources pour ressemer : 30 bois") != null,
		"sans 30 bois, on ne ressème pas (toast)")
	game._wood = 100
	game._handle_right_action(farm.position + Vector2(30, 0))
	check(not farm.is_fallow() and game._wood == 70 and field.quantity == 300 and game._resource_nodes.has(field),
		"avec du bois : 30 bois payés, le champ redonne 300")
	check(v._target_resource == field, "et le villageois s'y remet aussitôt")
	check(_told("ferme_ressemee") != null, "le narrateur le raconte")
	game._narrator_box.close()
	game._deselect_all()
	v.move_to(tc.position + Vector2(-200, 120))

# --- Les saisons ------------------------------------------------------------------
func _check_seasons(farm: Farm) -> void:
	var temperate: Climate = Climate.make("tempere")
	var winter: int = temperate.seasons.find("hiver")
	var summer: int = temperate.seasons.find("ete")
	check(not temperate.crops_grow(winter) and temperate.crops_grow(summer), "en climat tempéré, rien ne pousse en hiver")
	check(is_equal_approx(temperate.berry_factor(summer), 1.25) and is_equal_approx(temperate.berry_factor(winter), 1.0),
		"l'été, les baies sont plus abondantes (×1,25)")
	ResourceNode.crops_grow = false
	var before: int = farm.field.quantity
	check(farm.field.collect(10) == 0 and farm.field.quantity == before, "en hiver, le champ ne donne rien")
	ResourceNode.crops_grow = true
	check(farm.field.collect(12) == 3, "au printemps, il redonne : on moissonne 4 fois moins vite qu'on ne cueille (12 → 3)")
	var bush := ResourceNode.new()
	bush.resource_type = ResourceNode.Type.FOOD
	bush.berries = true
	bush.quantity = 100
	ResourceNode.berry_factor = 1.25
	check(bush.collect(8) == 10, "l'été, une cueillette de 8 donne 10 baies")
	ResourceNode.berry_factor = 1.0
	check(bush.collect(8) == 8, "le reste de l'année, 8")
	bush.free()
	game._on_new_season(winter)
	check(_told("hiver_fermes") != null,
		"au premier hiver avec une ferme, le narrateur dit que les champs se taisent")
	game._narrator_box.close()
	game.apply_season()

# --- On marche à travers champs ---------------------------------------------------
func _check_walkable(farm: Farm) -> void:
	check(farm.is_walkable() and not tc.is_walkable(), "la ferme ne bloque pas le passage, la Maison commune si")
	var v: Villager = game._villagers[1]
	var from: Vector2 = farm.position + Vector2(-farm.get_footprint_half().x - 30, 0)
	v.position = from
	v.move_to(farm.position + Vector2(farm.get_footprint_half().x + 30, 0))
	check(not v._is_in_building(farm.position), "un personnage au milieu du champ n'est pas « dans un bâtiment »")

# --- L'encyclopédie ---------------------------------------------------------------
func _check_encyclopedia() -> void:
	var values: Dictionary = Encyclopedia.values()
	check(values.get("ferme.ressemer") == "30 bois" and int(values.get("ferme.nourriture")) == 300
		and int(values.get("ferme.baies_ete")) == 25, "l'article « La ferme » lit ses chiffres dans les réglages")
	check(Encyclopedia.has_article("ferme") and Encyclopedia.unknown_values("ferme").is_empty(),
		"l'article « La ferme » est au sommaire, sans valeur inconnue")

# --- Les bâtisseurs s'y mettent (question de la session de test V1) -------------
func _check_builders_harvest() -> void:
	game._wood = 1000
	var tile: Vector2i = _free_tile("ferme")
	var farm := game.place_building("ferme", tile) as Farm
	if farm == null:
		check(false, "une deuxième ferme se pose")
		return
	var builder: Human = game._villagers[1]
	var idle: Human = game._villagers[2]
	builder.go_build(farm)
	await frames(2)
	farm.add_work(null, farm.work_needed, 0.8)
	game._on_building_completed(farm, builder)
	await frames(2)
	check(builder._target_resource == farm.field and builder._target_resource != null,
		"ferme terminée : son bâtisseur se met à moissonner, sans ordre")
	check(idle._target_resource != farm.field, "les autres ne sont pas dérangés")

