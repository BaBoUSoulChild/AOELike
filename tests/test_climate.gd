extends "res://tests/base_test.gd"

## Le climat et les saisons (#72) : le climat tempéré, ses quatre saisons,
## leur météo, leur froid et leur décor ; le choix du climat à l'écran titre.

func wants_berries() -> bool:
	return true

func run() -> void:
	var clock: GameClock = game.clock
	clock.running = false
	clock.skip_to(0.3)
	_check_config()
	await _check_spring(clock)
	await _check_summer(clock)
	await _check_autumn(clock)
	await _check_winter(clock)
	await _check_bare_tree_cut()
	await _check_spring_again(clock)
	await _check_title_screen()

func _check_config() -> void:
	var ids: Array = Climate.ids()
	check(ids.size() == 5 and ids[0] == "tempere", "cinq climats prévus, le tempéré en premier (%s)" % str(ids))
	check(Climate.is_available("tempere"), "le climat tempéré est jouable")
	var others_soon: bool = true
	for cid: Variant in ids.slice(1):
		others_soon = others_soon and not Climate.is_available(str(cid))
	check(others_soon, "les autres climats sont annoncés « bientôt »")
	check(Climate.make("nordique").id == "tempere" and Climate.make("inconnu").id == "tempere",
		"un climat pas encore jouable donne le tempéré")
	var c: Climate = game.climate
	check(c.id == "tempere" and c.season_count() == 4, "la partie de test est en climat tempéré, quatre saisons")
	var names: Array[String] = []
	for s in 4:
		names.append(c.season_name(s))
	check(names == ["Printemps", "Été", "Automne", "Hiver"], "printemps, été, automne, hiver (%s)" % str(names))
	check(c.weather_weights(3).get("neige", 0) > 0 and c.weather_weights(1).get("neige", 0) == 0,
		"il ne neige qu'en hiver")
	check(c.weather_weights(1).get("canicule", 0) > 0 and c.weather_weights(3).get("canicule", 0) == 0,
		"la canicule vient en été, jamais en hiver")
	check(Climate.change_progress(0.5, false) == 0.5 and Climate.change_progress(2.0, false) == 1.0
		and Climate.change_progress(0.0, true) == 1.0,
		"le décor change pendant le premier mois de la saison ; la première est déjà là")

func _trees() -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	for n: ResourceNode in game._resource_nodes:
		if is_instance_valid(n) and n.resource_type == ResourceNode.Type.WOOD and not n.is_depleted():
			out.append(n)
	return out

func _count_look(look: int) -> int:
	var k: int = 0
	for t: ResourceNode in _trees():
		if t.look == look and t._sprite.texture == t.wood_texture(t.cut_stage()):
			k += 1
	return k

func _toast_said(text: String) -> bool:
	for t: ToastStack.Toast in game._toasts._toasts:
		if t.text == text:
			return true
	return false

func _narrated(event: String) -> bool:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return true
	return false

## Passe au début de la saison suivante, puis à `months` mois dedans.
func _next_season(clock: GameClock, months: float) -> void:
	var into: float = clock.months_into_season()
	clock.advance((GameClock.MONTHS_PER_SEASON - into) * GameClock.MONTH_SECONDS + 1.0)
	if months > 0.0:
		clock.advance(months * GameClock.MONTH_SECONDS)
		clock.skip_to(0.3)
	game._season_refresh = 0.0
	game._clock_refresh = 0.0
	await frames(3)

## Un villageois loin de tout bâtiment, et le froid qu'il sent en plein jour.
func _far_villager() -> Human:
	var v: Human = game._villagers[0]
	v.position = game._tile_to_screen(game.MAP_W - 1, game.MAP_H - 1)
	return v

func _check_spring(clock: GameClock) -> void:
	check(clock.season_index() == 0 and game.season_name() == "Printemps", "la partie commence au printemps")
	game._clock_refresh = 0.0
	await frames(2)
	check(game._clock_display.date_label.text == "Printemps · Mois 1 · An 1",
		"la saison s'affiche avec la date : « %s »" % game._clock_display.date_label.text)
	check(_count_look(ResourceNode.Look.SPRING) == _trees().size() and not _trees().is_empty(),
		"au printemps, les arbres sont en fleurs ou d'un vert tendre")
	var spring: Color = game._ground.get_season()
	check(spring.a > 0.05 and spring.g > spring.r and spring.g > spring.b, "l'herbe prend un vert tendre au printemps")
	await frames(2)
	check(Conditions.cold == 0.0 and not _far_villager().feels_cold(), "printemps : pas de froid le jour")
	clock.skip_to(0.8)
	await frames(2)
	check(Conditions.cold > 0.99 and _far_villager().feels_cold(), "printemps : froid la nuit, loin des bâtiments")
	clock.skip_to(0.3)
	await frames(2)
	await shot("printemps", game._town_center.position, 0.8)

func _check_summer(clock: GameClock) -> void:
	await _next_season(clock, 0.0)
	check(clock.season_index() == 1 and game.season_name() == "Été", "trois mois plus tard : l'été")
	check(_toast_said("L'été arrive"), "un toast annonce « L'été arrive »")
	check(_narrated("saison_ete"), "le narrateur explique ce que change l'été")
	check(game.weather.season_weights.get("canicule", 0) > 0, "la météo suit les fréquences de l'été")
	clock.skip_to(0.8)
	await frames(2)
	check(Conditions.cold == 0.0 and not _far_villager().feels_cold(), "été : les nuits sont douces, personne n'a froid")
	clock.skip_to(0.3)
	game._season_refresh = 0.0
	await frames(2)
	var summer: Color = game._ground.get_season()
	check(summer.a > 0.05 and summer.r > summer.b and game._ground.visible, "l'herbe jaunit un peu en été")

func _check_autumn(clock: GameClock) -> void:
	await _next_season(clock, 0.0)
	check(game.season_name() == "Automne" and _toast_said("L'automne arrive"), "puis l'automne, annoncé")
	var total: int = _trees().size()
	check(_count_look(ResourceNode.Look.GREEN) == total, "au premier jour de l'automne, les arbres sont encore verts")
	clock.advance(GameClock.MONTH_SECONDS * 0.5)
	game._season_refresh = 0.0
	await frames(2)
	var mid: int = _count_look(ResourceNode.Look.AUTUMN)
	check(mid > 0 and mid < total, "à mi-mois, les arbres roussissent un par un (%d sur %d)" % [mid, total])
	clock.advance(GameClock.MONTH_SECONDS * 0.6)
	clock.skip_to(0.3)
	game._season_refresh = 0.0
	await frames(2)
	check(_count_look(ResourceNode.Look.AUTUMN) == total, "après un mois, tous les arbres sont roux")
	check(game._ambience == null or game._ambience.autumn, "les feuilles tombent")
	check(not game._fireflies.season_ok, "plus de lucioles en automne")
	await shot("automne", game._town_center.position, 0.8)

func _check_winter(clock: GameClock) -> void:
	await _next_season(clock, 1.1)
	check(game.season_name() == "Hiver" and _narrated("saison_hiver"), "puis l'hiver, que le narrateur explique")
	check(_count_look(ResourceNode.Look.BARE) == _trees().size(), "en hiver, les arbres sont nus")
	var bushes: Array = game._resource_nodes.filter(func(n: ResourceNode) -> bool: return is_instance_valid(n) and n.berries)
	check(not bushes.is_empty() and bushes.all(func(n: ResourceNode) -> bool:
		return n._sprite.texture in [ResourceNode.TEX_BERRY_WINTER, ResourceNode.TEX_BERRY_WINTER_EMPTY]),
		"les buissons de baies sont nus en hiver (%d)" % bushes.size())
	var rock: ResourceNode = nearest_resource(ResourceNode.Type.GOLD, game._town_center.position)
	ResourceNode.set_snow(1.0)
	check(rock != null and rock._snow != null and rock._snow.texture == ResourceNode.SNOW_LAYERS["gold_rock"]
		and rock._snow.material == ResourceNode.snow_material() and is_equal_approx(ResourceNode.snow_amount(), 1.0)
		and bushes[0]._snow.texture != null,
		"la neige se pose sur les rochers et les buissons, d'un seul réglage")
	ResourceNode.set_snow(game.snow_level)
	check(game.weather.season_weights.get("neige", 0) > 0, "la neige devient possible")
	var tint: Color = game._ground.get_season()
	check(tint.a > 0.3 and absf(tint.r - tint.g) < 0.1, "l'herbe est terne")
	check(Conditions.cold > 0.99 and _far_villager().feels_cold(), "hiver : il fait froid même en plein jour, loin des bâtiments")
	var v: Human = game._villagers[0]
	v.position = game._town_center.position + Vector2(0, 100)
	check(not v.feels_cold(), "près de la Maison commune, on n'a pas froid, même en hiver")
	_check_roof_snow()
	await shot("hiver", game._town_center.position, 0.8)

## La neige sur les toits : posée par la saison, en fondu, sur chaque dessin
## qui a sa couche de neige ; jamais sur un bâtiment en feu ni une ruine.
func _check_roof_snow() -> void:
	var c: Climate = game.climate
	check(c.snow(0) == 0.0 and c.snow(1) == 0.0 and c.snow(2) == 0.0 and c.snow(3) == 1.0,
		"la neige ne vient qu'en hiver (climats.cfg, clé « neige »)")
	check(is_equal_approx(c.snow_at(3, 0.5), 0.5) and c.snow_at(3, 0.0) == 0.0,
		"elle s'installe peu à peu pendant le premier mois de l'hiver")
	check(game.snow_level > 0.99 and Building.roof_snow > 0.99, "un mois dans l'hiver, le monde est enneigé")
	check(ResourceNode.snow_amount() > 0.99, "la neige couvre aussi les rochers, les buissons et la grotte")
	var tc: TownCenter = game._town_center
	check(tc.shown_snow() > 0.99 and tc._snow.texture != null, "la Maison commune a de la neige sur son toit")
	var missing: Array[String] = []
	for n: String in ["town_center", "town_center_damaged", "town_center_neglected", "house", "house_stone",
			"house_damaged", "barracks", "barracks_stone", "enemy_barracks", "stable", "stable_stone",
			"enemy_stable", "hospital", "lumber_camp", "mining_camp", "shelter", "witch_hut"]:
		if Building.snow_layer(Art.texture("buildings", n)) == null:
			missing.append(n)
	check(missing.is_empty(), "chaque bâtiment a sa couche de neige (manquent : %s)" % str(missing))
	var none: bool = true
	for n: String in ["town_center_burning", "town_center_ruin", "house_burning", "barracks_ruin"]:
		none = none and Building.snow_layer(Art.texture("buildings", n)) == null
	check(none, "pas de neige sur un bâtiment en feu ni sur une ruine")
	var plain: Image = load("res://assets/civilizations/bretons/buildings/town_center/town_center.png").get_image()
	var snow: Image = load("res://assets/civilizations/bretons/buildings/town_center/town_center_snow.png").get_image()
	check(snow.get_size() == plain.get_size(), "la couche de neige a la taille du dessin, posée pile dessus")

## Un arbre nu se coupe comme un autre : ses étapes de coupe restent nues.
func _check_bare_tree_cut() -> void:
	var tree: ResourceNode = _trees()[0]
	var start: int = tree.quantity
	tree.collect(int(ceil(start * 0.2)))
	var bare: Texture2D = TreeSizes.texture(tree.tree_species, ResourceNode.Look.BARE, tree.tree_size)
	check(tree.cut_stage() == 1 and tree._sprite.texture == bare, "un arbre nu entaillé reste nu")
	tree.collect(tree.quantity)
	await frames(1)
	check(tree.is_depleted() and tree._sprite.texture == TreeSizes.stump_texture(tree.tree_species, tree.tree_size),
		"puis il laisse la même souche")
	check(tree._falling != null and tree._falling.texture == bare, "l'arbre qui tombe est nu lui aussi")

func _check_spring_again(clock: GameClock) -> void:
	await _next_season(clock, 1.1)
	check(game.season_name() == "Printemps" and clock.year() == 2, "un an plus tard, le printemps revient (an 2)")
	check(_count_look(ResourceNode.Look.SPRING) == _trees().size(), "les arbres refleurissent")
	check(game._resource_nodes.filter(func(n: ResourceNode) -> bool: return is_instance_valid(n) and n.berries)
		.all(func(n: ResourceNode) -> bool: return n._sprite.texture in [ResourceNode.TEX_BERRY, ResourceNode.TEX_BERRY_EMPTY]),
		"les buissons reprennent leurs feuilles")
	check(game._fireflies.season_ok, "les lucioles reviennent")
	check(game.climate.snow_at(clock.season_index(), game.season_progress()) == 0.0
		and is_equal_approx(game.snow_level, game.weather.snow_cover),
		"au printemps, il ne reste que la neige tombée, qui fond (%.2f)" % game.snow_level)
	Building.roof_snow = 0.0
	game._town_center._update_snow()
	check(game._town_center.shown_snow() == 0.0, "sans neige, les toits retrouvent leurs tuiles")

func _check_title_screen() -> void:
	var menu: Control = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(menu)
	await frames(2)
	var choice: OptionButton = menu._climate_choice
	check(choice != null and choice.item_count == 5 and choice.get_item_text(0) == "Tempéré",
		"l'écran titre propose le climat, tempéré d'abord")
	check(choice.is_item_disabled(1) and choice.get_item_text(1) == "Méditerranéen (bientôt)",
		"les autres climats sont grisés, « bientôt »")
	check(choice.selected == 0, "le tempéré est choisi")
	menu.queue_free()
	await frames(1)
