extends "res://tests/base_test.gd"

## Zones de clic (#33) : feuillage et rocher ciblables, toit de la Maison commune
## sélectionnable avec anneau, souche et mine vide ignorées, objet de devant
## choisi quand deux objets se superposent.

## Un point sur le feuillage, hors du losange au sol (coordonnées locales).
const FOLIAGE: Vector2 = Vector2(0, -45)
## Un point sur le rocher d'or.
const ROCK: Vector2 = Vector2(-25, 15)
## Un point sur le toit de la Maison commune, hors de son emprise au sol.
const ROOF: Vector2 = Vector2(0, -80)

func run() -> void:
	_check_shapes_cover_sprites()
	await _check_foliage_and_rock()
	await _check_town_center_roof()
	_check_depleted()
	_check_frontmost()

# --- Les polygones couvrent tout le dessin --------------------------------
func _check_shapes_cover_sprites() -> void:
	var shapes: Array = [
		["rocher d'or", ResourceNode.HIT_GOLD, "res://assets/shared/resources/gold_rock.png", ResourceNode.SPRITE_SCALE, ResourceNode.OFFSET_GOLD],
		["buisson de baies", ResourceNode.HIT_BERRY, "res://assets/shared/resources/berry_bush.png", ResourceNode.SPRITE_SCALE, ResourceNode.OFFSET_BERRY],
		["buisson cueilli", ResourceNode.HIT_BERRY, "res://assets/shared/resources/berry_bush_empty.png", ResourceNode.SPRITE_SCALE, ResourceNode.OFFSET_BERRY],
		["Maison commune", TownCenter.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/town_center/town_center.png", TownCenter.SPRITE_SCALE, TownCenter.SPRITE_OFFSET],
		["Maison commune endommagée", TownCenter.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/town_center/town_center_damaged.png", TownCenter.SPRITE_SCALE, TownCenter.SPRITE_OFFSET],
		["Maison commune en feu", TownCenter.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/town_center/town_center_burning.png", TownCenter.SPRITE_SCALE, TownCenter.SPRITE_OFFSET],
		["ruine de la Maison commune", TownCenter.HIT_RUIN, "res://assets/civilizations/bretons/buildings/town_center/town_center_ruin.png", TownCenter.SPRITE_SCALE, TownCenter.SPRITE_OFFSET],
		["caserne", Barracks.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/barracks/barracks.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["caserne endommagée", Barracks.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/barracks/barracks_damaged.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["caserne en feu", Barracks.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/barracks/barracks_burning.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["ruine de la caserne", Barracks.HIT_RUIN, "res://assets/civilizations/bretons/buildings/barracks/barracks_ruin.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["caserne en pierre", Barracks.HIT_STONE, "res://assets/civilizations/bretons/buildings/barracks/barracks_stone.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["caserne en pierre endommagée", Barracks.HIT_STONE, "res://assets/civilizations/bretons/buildings/barracks/barracks_stone_damaged.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["caserne en pierre en feu", Barracks.HIT_STONE, "res://assets/civilizations/bretons/buildings/barracks/barracks_stone_burning.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["ruine de la caserne en pierre", Barracks.HIT_STONE_RUIN, "res://assets/civilizations/bretons/buildings/barracks/barracks_stone_ruin.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["caserne ennemie", Barracks.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/barracks/enemy_barracks.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["caserne ennemie endommagée", Barracks.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/barracks/enemy_barracks_damaged.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["caserne ennemie en feu", Barracks.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/barracks/enemy_barracks_burning.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["ruine de la caserne ennemie", Barracks.HIT_RUIN, "res://assets/civilizations/bretons/buildings/barracks/enemy_barracks_ruin.png", Barracks.SPRITE_SCALE, Barracks.SPRITE_OFFSET],
		["écurie", Stable.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/stable/stable.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["écurie endommagée", Stable.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/stable/stable_damaged.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["écurie en feu", Stable.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/stable/stable_burning.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["ruine de l'écurie", Stable.HIT_RUIN, "res://assets/civilizations/bretons/buildings/stable/stable_ruin.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["écurie en pierre", Stable.HIT_STONE, "res://assets/civilizations/bretons/buildings/stable/stable_stone.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["écurie en pierre endommagée", Stable.HIT_STONE, "res://assets/civilizations/bretons/buildings/stable/stable_stone_damaged.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["écurie en pierre en feu", Stable.HIT_STONE, "res://assets/civilizations/bretons/buildings/stable/stable_stone_burning.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["ruine de l'écurie en pierre", Stable.HIT_STONE_RUIN, "res://assets/civilizations/bretons/buildings/stable/stable_stone_ruin.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["écurie ennemie", Stable.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/stable/enemy_stable.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["écurie ennemie endommagée", Stable.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/stable/enemy_stable_damaged.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["écurie ennemie en feu", Stable.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/stable/enemy_stable_burning.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["ruine de l'écurie ennemie", Stable.HIT_RUIN, "res://assets/civilizations/bretons/buildings/stable/enemy_stable_ruin.png", Stable.SPRITE_SCALE, Stable.SPRITE_OFFSET],
		["maison", House.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/house/house.png", House.SPRITE_SCALE, House.SPRITE_OFFSET],
		["maison endommagée", House.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/house/house_damaged.png", House.SPRITE_SCALE, House.SPRITE_OFFSET],
		["maison en feu", House.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/house/house_burning.png", House.SPRITE_SCALE, House.SPRITE_OFFSET],
		["ruine de la maison", House.HIT_RUIN, "res://assets/civilizations/bretons/buildings/house/house_ruin.png", House.SPRITE_SCALE, House.SPRITE_OFFSET],
		["maison négligée", House.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/house/house_neglected.png", House.SPRITE_SCALE, House.SPRITE_OFFSET],
		["maison en pierre", House.HIT_STONE, "res://assets/civilizations/bretons/buildings/house/house_stone.png", House.SPRITE_SCALE, House.SPRITE_OFFSET],
		["maison en pierre en feu", House.HIT_STONE, "res://assets/civilizations/bretons/buildings/house/house_stone_burning.png", House.SPRITE_SCALE, House.SPRITE_OFFSET],
		["ruine de la maison en pierre", House.HIT_STONE_RUIN, "res://assets/civilizations/bretons/buildings/house/house_stone_ruin.png", House.SPRITE_SCALE, House.SPRITE_OFFSET],
		["abri", Shelter.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/shelter/shelter.png", 1.0, Shelter.CANVAS / 2.0 - Shelter.ANCHOR],
		["abri en feu", Shelter.HIT_SPRITE, "res://assets/civilizations/bretons/buildings/shelter/shelter_burning.png", 1.0, Shelter.CANVAS / 2.0 - Shelter.ANCHOR],
		["ruine de l'abri", Shelter.HIT_RUIN, "res://assets/civilizations/bretons/buildings/shelter/shelter_ruin.png", 1.0, Shelter.CANVAS / 2.0 - Shelter.ANCHOR],
	]
	# le chantier : un dessin par taille d'emprise (nouveau style)
	for n: int in Building.SITE_FOUNDATIONS:
		for scaffold: bool in [false, true]:
			shapes.append(["chantier de %d tuile(s) : %s" % [n, "échafaudage" if scaffold else "fondations"],
				Building.site_hit_polygon(n, scaffold), Building.site_texture(n, scaffold).resource_path, 1.0,
				Building.site_offset(n)])
	for s: Array in shapes:
		var poly: PackedVector2Array = PackedVector2Array(s[1])
		var img: Image = Image.load_from_file(ProjectSettings.globalize_path(s[2]))
		var scale: float = s[3]
		var offset: Vector2 = s[4]
		var half: Vector2 = Vector2(img.get_width(), img.get_height()) / 2.0
		# tolérance : un pixel du sprite (simplification du contour) + arrondi
		var tolerance: float = scale + 0.1
		var worst: float = 0.0
		var opaque: int = 0
		for y in img.get_height():
			for x in img.get_width():
				if img.get_pixel(x, y).a < 0.5:
					continue
				opaque += 1
				var local: Vector2 = (Vector2(x + 0.5, y + 0.5) - half + offset) * scale
				worst = maxf(worst, _distance_outside(local, poly))
		check(opaque > 0 and worst <= tolerance,
			"zone de clic %s : couvre ses %d pixels opaques (écart max %.2f px)" % [s[0], opaque, worst]
			+ ("" if worst <= tolerance else " — relancer tools/hit_shapes.py"))

func _distance_outside(p: Vector2, poly: PackedVector2Array) -> float:
	var shape: Array[Vector2] = []
	shape.assign(Array(poly))
	if Building.point_in_shape(p, shape):
		return 0.0
	var best: float = INF
	for i in poly.size():
		var on_edge: Vector2 = Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
		best = minf(best, p.distance_to(on_edge))
	return best

# --- Clic droit sur le feuillage et sur le rocher -------------------------
func _check_foliage_and_rock() -> void:
	var v0: Villager = game._villagers[0]
	var tree: ResourceNode = _free_resource(ResourceNode.Type.WOOD, FOLIAGE)
	check(absf(FOLIAGE.x) / 64.0 + absf(FOLIAGE.y) / 32.0 > 1.0, "le point du feuillage est bien hors du losange au sol")
	_select_only(v0)
	game._handle_right_action(tree.position + FOLIAGE)
	check(v0._target_resource == tree and v0._state == Villager.State.GOING_TO_RES,
		"clic droit sur le feuillage : le villageois part récolter l'arbre")
	await shot("feuillage", tree.position, 2.0)
	_select_only(v0)
	game._handle_tap(tree.position + FOLIAGE)
	check(v0._target_resource == tree, "tap sur le feuillage : même résultat au doigt")

	var rock: ResourceNode = _free_resource(ResourceNode.Type.GOLD, ROCK)
	_select_only(v0)
	game._handle_right_action(rock.position + ROCK)
	check(v0._target_resource == rock and v0._state == Villager.State.GOING_TO_RES,
		"clic droit sur le rocher : le villageois part miner")
	v0.move_to(v0.position)
	game._deselect_all()

# --- Toit de la Maison commune et anneau de sélection ---------------------------
func _check_town_center_roof() -> void:
	var tc: TownCenter = game._town_center
	check(absf(ROOF.x) / 64.0 + absf(ROOF.y) / 32.0 > 1.0, "le point du toit est bien hors de l'emprise au sol")
	game._deselect_all()
	game._handle_select(tc.position + ROOF)
	check(tc.is_selected, "clic sur le toit : la Maison commune est sélectionnée")
	check(tc.is_ring_visible(), "la Maison commune sélectionnée affiche son anneau au sol")
	check(tc._sprite.modulate == Color.WHITE, "plus de teinte jaune sur la Maison commune")
	# la zone suit la silhouette (tools/building_hit_shapes.py) : à côté du
	# toit pointu, le terrain vide ne compte plus comme le bâtiment
	check(not tc.contains_point(tc.position + Vector2(-200, -290)) and tc.contains_point(tc.position + Vector2(-200, -220)),
		"à côté du toit, un clic dans le vide ne sélectionne pas la Maison commune ; sur le toit, si")
	await shot("anneau_tc", tc.position + Vector2(0, -20), 2.0)
	game._handle_select(_empty_point())
	check(not tc.is_selected and not tc.is_ring_visible(), "clic dans le vide : Maison commune désélectionnée, anneau caché")
	game._handle_tap(tc.position + ROOF)
	check(tc.is_selected, "tap sur le toit : la Maison commune est sélectionnée")
	game._handle_select(_empty_point())

# --- Souche et mine vide ne sont plus ciblables ---------------------------
func _check_depleted() -> void:
	var v0: Villager = game._villagers[0]
	for spec: Array in [[ResourceNode.Type.WOOD, FOLIAGE, "souche"], [ResourceNode.Type.GOLD, ROCK, "mine vide"]]:
		var node: ResourceNode = _free_resource(spec[0], spec[1])
		# la cime d'un grand arbre voisin (#126) ne doit pas recevoir le clic droit
		for n: ResourceNode in game._resource_nodes.duplicate():
			if n != node and n.contains_point(node.position):
				game._resource_nodes.erase(n)
				n.queue_free()
		node.collect(node.quantity)
		var hit_sprite: bool = node.contains_point(node.position + spec[1])
		var hit_ground: bool = node.contains_point(node.position)
		check(node.is_depleted() and not hit_sprite and not hit_ground, "%s : ni le sprite ni la tuile ne sont ciblables" % spec[2])
		_select_only(v0)
		game._handle_right_action(node.position)
		check(v0._target_resource != node and v0._state == Villager.State.FREE,
			"clic droit sur la %s : simple déplacement" % spec[2])
	v0.move_to(v0.position)
	game._deselect_all()

# --- Objets superposés : celui de devant est choisi -----------------------
func _check_frontmost() -> void:
	var tc: TownCenter = game._town_center
	var a: ResourceNode = _free_resource(ResourceNode.Type.WOOD, FOLIAGE)
	var b: ResourceNode = null
	for n: ResourceNode in game._resource_nodes:
		if n != a and n.resource_type == ResourceNode.Type.WOOD and not n.is_depleted():
			b = n
			break
	# depuis #126, la cime d'un grand arbre voisin peut aussi couvrir le point
	# visé : on ne garde que les deux arbres du test
	for n: ResourceNode in game._resource_nodes.duplicate():
		if n != a and n != b and n.position.distance_to(a.position) < 400.0:
			game._resource_nodes.erase(n)
			n.queue_free()
	var b_saved: Vector2 = b.position
	move_resource(b, a.position + Vector2(0, 20))
	check(game._find_resource_at(a.position + Vector2(0, -30)) == b, "deux arbres superposés : clic sur celui de devant")
	move_resource(b, a.position + Vector2(0, -20))
	check(game._find_resource_at(a.position + Vector2(0, -30)) == a, "deux arbres superposés, ordre inversé : toujours celui de devant")

	move_resource(b, tc.position + Vector2(0, -30))
	check(game._find_resource_at(tc.position + Vector2(0, -60)) == null, "arbre caché derrière la Maison commune : pas ciblé à travers le toit")
	move_resource(b, tc.position + Vector2(0, 40))
	check(game._find_resource_at(b.position + FOLIAGE) == b, "arbre devant la Maison commune : ciblé")
	move_resource(b, b_saved)

	var v: Villager = game._villagers[1]
	var v_saved: Vector2 = v.position
	v.position = tc.position + Vector2(0, 40)
	game._handle_select(v.position + Vector2(0, -30))
	check(v.is_selected and not tc.is_selected, "villageois devant la Maison commune : le villageois est choisi")
	v.position = tc.position + Vector2(0, -20)
	game._handle_select(v.position + Vector2(0, -30))
	check(tc.is_selected and not v.is_selected, "villageois caché derrière la Maison commune : la Maison commune est choisi")
	v.position = v_saved
	game._handle_select(_empty_point())

# --- Outils ---------------------------------------------------------------
func _select_only(v: Villager) -> void:
	game._deselect_all()
	v.set_selected(true)

## Ressource du type donné dont le point local n'est couvert par aucun autre
## objet (autre ressource, Maison commune, villageois).
func _free_resource(type: int, local: Vector2) -> ResourceNode:
	for n: ResourceNode in game._resource_nodes:
		if int(n.resource_type) == type and not n.is_depleted() and _is_empty(n.position + local, n):
			return n
	push_error("aucune ressource dégagée trouvée")
	return null

func _is_empty(p: Vector2, except: Object = null) -> bool:
	if game._town_center.contains_point(p):
		return false
	for n: ResourceNode in game._resource_nodes:
		if n != except and n.contains_point(p):
			return false
	for v: Villager in game._villagers:
		if v.hit_test(p):
			return false
	return true

## Un point d'herbe où rien n'est cliquable, près de la Maison commune.
func _empty_point() -> Vector2:
	var tc: Vector2 = game._town_center.position
	for r in range(2, 8):
		for k in 8:
			var p: Vector2 = tc + Vector2(r * 64, 0).rotated(k * PI / 4.0)
			if _is_empty(p):
				return p
	push_error("aucun point vide trouvé")
	return tc + Vector2(2000, 2000)
