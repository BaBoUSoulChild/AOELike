extends RefCounted

class_name Encyclopedia

## L'encyclopédie du jeu (#84) : des articles courts, rangés par thème, que
## le joueur lit quand il veut comprendre une règle. Lisible en entier dès
## le début.
##
## Les articles sont des fichiers texte dans resources/encyclopedie/ (un
## fichier <id>.md par article), dans l'ordre de sommaire.cfg. Le PO peut
## les relire et les corriger sans toucher au code. Leur mise en forme :
##   # Titre                     le titre de l'article (première ligne)
##   ## Intertitre
##   - élément de liste
##   **gras**, *italique*
##   ![légende](res://chemin/image.png)   une illustration de l'atelier,
##                                        sa légende en dessous
##   [texte](autre-article)      un lien vers un autre article
##   {villageois.pv}             un chiffre lu dans les fichiers de réglages
## Les chiffres entre accolades viennent de resources/classes.cfg
## ({classe.clé}) ou des réglages du jeu (voir values()) : ils restent
## toujours exacts.

const DIR: String = "res://resources/encyclopedie/"
const INDEX: String = DIR + "sommaire.cfg"
const TITLE_COLOR: Color = Charte.BOIS_SOMBRE  # les intertitres, sur le parchemin (charte § 12.7)
const IMAGE_HEIGHT: int = 96

static var _index: ConfigFile = null
static var _values: Dictionary = {}

static func _cfg() -> ConfigFile:
	if _index == null:
		_index = ConfigFile.new()
		var err: Error = _index.load(INDEX)
		if err != OK:
			push_error("Encyclopédie : %s illisible (%s)" % [INDEX, error_string(err)])
	return _index

## Les thèmes, dans l'ordre : [{id, titre, articles: [id…]}].
static func themes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: Variant in _cfg().get_value("sommaire", "themes", []):
		var articles: Array[String] = []
		for a: Variant in _cfg().get_value(str(id), "articles", []):
			articles.append(str(a))
		out.append({"id": str(id), "titre": str(_cfg().get_value(str(id), "titre", id)), "articles": articles})
	return out

## Tous les articles du sommaire, dans l'ordre.
static func article_ids() -> Array[String]:
	var out: Array[String] = []
	for t: Dictionary in themes():
		out.append_array(t["articles"])
	return out

static func has_article(id: String) -> bool:
	return FileAccess.file_exists(DIR + id + ".md")

## Le texte brut d'un article ("" s'il n'existe pas).
static func source(id: String) -> String:
	var f := FileAccess.open(DIR + id + ".md", FileAccess.READ)
	return f.get_as_text() if f != null else ""

## Le titre : la première ligne « # … ».
static func title(id: String) -> String:
	for line: String in source(id).split("\n"):
		if line.begins_with("# "):
			return line.substr(2).strip_edges()
	return id

# -------------------------------------------------------------------------------
# Les chiffres
# -------------------------------------------------------------------------------
## Les valeurs des {…} qui ne sont pas dans les fiches de classes.
static func values() -> Dictionary:
	if not _values.is_empty():
		return _values
	var game: Dictionary = (load("res://scenes/game/game.gd") as Script).get_script_constant_map()
	# valeurs de départ des variables : lues sur un objet neuf (la version
	# web ne sait pas les lire sur le script)
	var human := Human.new()
	var res := ResourceNode.new()
	var feelings: Dictionary = Mood.FEELINGS
	var villager: Dictionary = UnitStats.class_sheet("villageois")
	var boar: Dictionary = UnitStats.class_sheet("sanglier")
	var artisan: Dictionary = UnitStats.class_sheet("artisan")
	_values = {
		"jeu.cout_villageois": Costs.text(UnitStats.production_cost("villageois")),
		"jeu.places_depart": TownCenter.PLACES,
		"jeu.population_plafond": game["POP_LIMIT"],
		"maison.places": BuildingCatalog.places("maison"),
		"maison.cout": BuildingCatalog.cost("maison").get("bois", 0),
		"maison.pv": BuildingCatalog.max_hp("maison"),
		"jeu.bois_depart": Carte.starting_stock("bois"),
		"jeu.nourriture_depart": Carte.starting_stock("nourriture"),
		"tutoriel.or": Tutorial.bonus_gold(),
		"tutoriel.bois": Tutorial.bonus_wood(),
		"tutoriel.chantier": Tutorial.build_factor(),
		"jeu.villageois_depart": game["STARTING_VILLAGERS"],
		"jeu.arbres": game["WOOD_COUNT"],
		"jeu.rochers": game["GOLD_COUNT"],
		"jeu.carrieres": game["STONE_COUNT"],
		"pierre.surcout": (BuildingCatalog.STONE_COST_FACTOR - 1.0) * 100.0,
		"pierre.duree": BuildingCatalog.STONE_WORK_FACTOR,
		"pierre.pv": BuildingCatalog.STONE_HP_FACTOR,
		"maison.cout_pierre": Costs.text(BuildingCatalog.cost("maison", "pierre")),
		"maison.pv_pierre": BuildingCatalog.max_hp("maison", "pierre"),
		"maison.duree_pierre": BuildingCatalog.work("maison", "pierre"),
		"jeu.buissons": game["BERRY_COUNT"],
		"baies.nourriture": ResourceNode.BERRY_FOOD,
		"baies.distance": Distances.metres("depart", "baies_max"),
		"town_center.pv": TownCenter.MAX_HP,
		"town_center.production": UnitStats.production_time("villageois"),
		"degats.endommage": DamageStates.DAMAGED_AT * 100.0,
		"degats.feu": DamageStates.BURNING_BELOW * 100.0,
		"reparation.vitesse": float(villager.get("construction", 1)) * Human.REPAIR_PER_POINT,
		"reparation.duree": TownCenter.MAX_HP / (float(villager.get("construction", 1)) * Human.REPAIR_PER_POINT) / 60.0,
		"reparation.cout": TownCenter.REFERENCE_COST_WOOD * TownCenter.REPAIR_COST_SHARE,
		"reparation.pv_par_bois": TownCenter.MAX_HP / (TownCenter.REFERENCE_COST_WOOD * TownCenter.REPAIR_COST_SHARE),
		"construction.travail_maison": BuildingCatalog.work("maison"),
		"construction.duree_maison": BuildingCatalog.work("maison") / (float(villager.get("construction", 1)) * Human.BUILD_PER_POINT),
		"construction.maitrise": BuildingCatalog.MASTERY_PER_POINT * 100.0,
		"construction.maitrise_villageois": (float(villager.get("construction", 1)) + float(villager.get("intelligence", 4))) * BuildingCatalog.MASTERY_PER_POINT * 100.0,
		"intellectuel.chance": SelectionPanel._decimal(UnitStats.scholar_chance(1) * 100.0, 1).trim_suffix(",0"),
		"intellectuel.recherche": int(UnitStats.class_sheet("intellectuel").get("recherche_fois", 1)),
		"intellectuel.isolement": int(UnitStats.class_sheet("intellectuel").get("isolement", 60)),
		"intellectuel.moral": roundi(LifeRules.num("humeur", "isolement")),
		"intellectuel.palier": int(villager.get("habitants_par_chance", 10)),
		"intellectuel.chance_max": SelectionPanel._decimal(UnitStats.scholar_chance(int(game["POP_LIMIT"])) * 100.0, 1).trim_suffix(",0"),
		"artisan.cout": Costs.text(UnitStats.production_cost("artisan")),
		"artisan.production": UnitStats.production_time("artisan"),
		"artisan.pv": artisan.get("pv", 0),
		"artisan.construction": artisan.get("construction", 0),
		"artisan.reparation": float(artisan.get("construction", 1)) * Human.REPAIR_PER_POINT,
		"artisan.duree_tc": TownCenter.MAX_HP / (float(artisan.get("construction", 1)) * Human.REPAIR_PER_POINT) / 60.0,
		"artisan.duree_maison": BuildingCatalog.work("maison") / (float(artisan.get("construction", 1)) * Human.BUILD_PER_POINT),
		"artisan.maitrise": (float(artisan.get("construction", 1)) + float(artisan.get("intelligence", 4))) * BuildingCatalog.MASTERY_PER_POINT * 100.0,
		"artisan.recolte": artisan.get("recolte", 0),
		"artisan.attaque": artisan.get("attaque", 0),
		"usure.mois": Upkeep.MINUTES_PER_MONTH,
		"usure.bois_mois": float(Upkeep.WEAR_PER_MONTH["bois"]) * 100.0,
		"usure.pierre_mois": float(Upkeep.WEAR_PER_MONTH["pierre"]) * 100.0,
		"usure.bois_minute": float(Upkeep.WEAR_PER_MONTH["bois"]) * 100.0 / Upkeep.MINUTES_PER_MONTH,
		"usure.pierre_minute": float(Upkeep.WEAR_PER_MONTH["pierre"]) * 100.0 / Upkeep.MINUTES_PER_MONTH,
		"usure.fondations_max": Upkeep.FOUNDATION_FACTOR_MAX,
		"usure.destruction_max": Upkeep.DESTRUCTION_MAX,
		"usure.neglige": Upkeep.NEGLECTED_BELOW * 100.0,
		"usure.menace": Upkeep.THREAT_BELOW * 100.0,
		"usure.perte_pv": Upkeep.DECAY_PER_MINUTE * 100.0,
		"usure.alerte": Upkeep.COLLAPSE_WARNING,
		"usure.degats_min": Upkeep.COLLAPSE_DAMAGE_MIN,
		"usure.degats_max": Upkeep.COLLAPSE_DAMAGE_MAX,
		"usure.cout": Upkeep.COST_SHARE * 100.0,
		"soldat.cout": Costs.text(UnitStats.production_cost("soldat")),
		"soldat.production": UnitStats.production_time("soldat"),
		"archer.cout": Costs.text(UnitStats.production_cost("archer")),
		"archer.production": UnitStats.production_time("archer"),
		"archer.couteau": roundi(float(UnitStats.class_sheet("archer").get("couteau", 0.4)) * 100.0),
		"faune.adultes_min": roundi(LifeRules.num("faune", "adultes_min", 2.0)),
		"faune.meute_max": roundi(LifeRules.num("faune", "meute_max", 6.0)),
		"faune.lapins_max": roundi(LifeRules.num("faune", "lapins_max", 10.0)),
		"faune.cerfs_max": roundi(LifeRules.num("faune", "cerfs_max", 8.0)),
		"faune.croissance": GameClock.life_text(LifeRules.num("faune", "croissance", 2.0)),
		"faune.plafond": roundi(LifeRules.num("faune", "plafond", 40.0)),
		"faune.arrivee_chance": roundi(LifeRules.num("faune", "arrivee_chance", 0.15) * 100.0),
		"faune.arrivee_chance_rare": roundi(LifeRules.num("faune", "arrivee_chance_rare", 0.5) * 100.0),
		"age.rendement_vieux": roundi(LifeRules.num("age", "rendement_vieux", 0.25) * 100.0),
		"ferme.cout": Costs.text(BuildingCatalog.cost("ferme")),
		"ferme.pv": BuildingCatalog.max_hp("ferme"),
		"ferme.nourriture": Farm.field_food(),
		"ferme.ressemer": Costs.text(Farm.reseed_cost()),
		"ferme.duree_villageois": BuildingCatalog.work("ferme") / (float(villager.get("construction", 1)) * Human.BUILD_PER_POINT),
		"ferme.baies_ete": roundi((Climate.make("tempere").berry_factor(1) - 1.0) * 100.0),
		"caserne.cout": Costs.text(BuildingCatalog.cost("caserne")),
		# emprises en mètres (#125)
		"caserne.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("caserne")),
		"ecurie.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("ecurie")),
		"ferme.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("ferme")),
		"maison.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("maison")),
		"town_center.emprise": Echelle.metres(TownCenter.FOOTPRINT_TILES),
		"caserne.cout_pierre": Costs.text(BuildingCatalog.cost("caserne", "pierre")),
		"caserne.pv": BuildingCatalog.max_hp("caserne"),
		"caserne.pv_pierre": BuildingCatalog.max_hp("caserne", "pierre"),
		"caserne.duree_artisan": BuildingCatalog.work("caserne") / (float(artisan.get("construction", 1)) * Human.BUILD_PER_POINT),
		"caserne.duree_villageois": BuildingCatalog.work("caserne") / (float(villager.get("construction", 1)) * Human.BUILD_PER_POINT) / 60.0,
		"chevalier.cout": Costs.text(UnitStats.production_cost("chevalier")),
		"chevalier.production": UnitStats.production_time("chevalier"),
		"chevalier.places": UnitStats.production_places("chevalier"),
		"ecurie.cout": Costs.text(BuildingCatalog.cost("ecurie")),
		"ecurie.cout_pierre": Costs.text(BuildingCatalog.cost("ecurie", "pierre")),
		"ecurie.pv": BuildingCatalog.max_hp("ecurie"),
		"ecurie.pv_pierre": BuildingCatalog.max_hp("ecurie", "pierre"),
		"ecurie.duree_artisan": BuildingCatalog.work("ecurie") / (float(artisan.get("construction", 1)) * Human.BUILD_PER_POINT),
		"ecurie.duree_villageois": BuildingCatalog.work("ecurie") / (float(villager.get("construction", 1)) * Human.BUILD_PER_POINT) / 60.0,
		"combat.chevalier_sanglier": UnitStats.damage(float(UnitStats.class_sheet("chevalier").get("attaque", 0)), float(boar.get("defense", 0))),
		"combat.sanglier_chevalier": UnitStats.damage(float(boar.get("attaque", 0)), float(UnitStats.class_sheet("chevalier").get("defense", 0))),
		"combat.soldat_sanglier": UnitStats.damage(float(UnitStats.class_sheet("soldat").get("attaque", 0)), float(boar.get("defense", 0))),
		"combat.sanglier_soldat": UnitStats.damage(float(boar.get("attaque", 0)), float(UnitStats.class_sheet("soldat").get("defense", 0))),
		"usure.villageois": float(villager.get("construction", 1)) * Upkeep.PER_POINT * 6000.0,
		"usure.artisan": float(artisan.get("construction", 1)) * Upkeep.PER_POINT * 6000.0,
		"usure.reprise": Upkeep.REWORK_COST_SHARE * 100.0,
		# la vie des personnages (#64) : resources/vie.cfg
		# l'âge se compte en périodes de vie de 30 minutes, dites en mois et en
		# années du calendrier (6 mois par période)
		"age.esperance_min": GameClock.life_text(LifeRules.num("age", "esperance_min")),
		"age.esperance_max": GameClock.life_text(LifeRules.num("age", "esperance_max")),
		"age.periode": GameClock.life_text(LifeRules.num("age", "vieillissement_periode")),
		"age.perte": LifeRules.num("age", "vieillissement_perte") * 100.0,
		"age.plancher": LifeRules.num("age", "vieillissement_plancher") * 100.0,
		"age.avance": GameClock.life_text(LifeRules.num("age", "age_avance")),
		"age.heures_min": LifeRules.num("age", "esperance_min") * GameClock.LIFE_PERIOD_SECONDS / 3600.0,
		"age.heures_max": LifeRules.num("age", "esperance_max") * GameClock.LIFE_PERIOD_SECONDS / 3600.0,
		"temps.jour_minutes": GameClock.DAY_SECONDS / 60.0,
		"temps.mois_minutes": GameClock.MONTH_SECONDS / 60.0,
		"temps.mois_rapide": GameClock.MONTH_SECONDS / 60.0 / Settings.SPEED_SCALES[Settings.Speed.FAST],
		"temps.mois_lente": GameClock.MONTH_SECONDS / 60.0 / Settings.SPEED_SCALES[Settings.Speed.SLOW],
		"temps.saison_minutes": GameClock.MONTH_SECONDS * GameClock.MONTHS_PER_SEASON / 60.0,
		"temps.annee_minutes": GameClock.MONTH_SECONDS * GameClock.MONTHS_PER_YEAR / 60.0,
		"temps.vie_minutes": GameClock.LIFE_PERIOD_SECONDS / 60.0,
		"temps.vie_mois": GameClock.LIFE_PERIOD_MONTHS,
		"temps.jours_mois": GameClock.DAYS_PER_MONTH,
		"temps.mois_saison": GameClock.MONTHS_PER_SEASON,
		"temps.nuit_min": floori(GameClock.DAY_SECONDS * (1.0 - GameClock.NIGHT_START) / 60.0),
		"temps.nuit_s": roundi(fmod(GameClock.DAY_SECONDS * (1.0 - GameClock.NIGHT_START), 60.0)),
		"temps.froid": Conditions.COLD_FORCE_MALUS * 100.0,
		# les arbres à l'échelle (#126) : resources/arbres.cfg
		"arbres.jeune_hauteur": TreeSizes.height("jeune"),
		"arbres.jeune_bois": TreeSizes.wood("jeune"),
		"arbres.adulte_hauteur": TreeSizes.height("adulte"),
		"arbres.adulte_bois": TreeSizes.wood("adulte"),
		"arbres.grand_hauteur": TreeSizes.height("grand"),
		"arbres.grand_bois": TreeSizes.wood("grand"),
		# la grande carte (#132) : resources/carte.cfg
		"carte.zone_libre": Echelle.metres(Carte.num("depart", "zone_libre", 7.0)),
		# la pêche et la marine (sprint 23) : classes.cfg, batiments.cfg, carte.cfg
		"bateaux.marge": SelectionPanel._decimal(Echelle.metres_per_tile() / PathGrid.CELLS_PER_TILE, 1),
		"bateaux.nage": roundi(Boat.SWIM_METRES),
		"bateaux.pousse_barque": roundi(float(UnitStats.class_sheet("barque").get("remise_a_l_eau", 20.0))),
		"bateaux.pousse_transport": roundi(float(UnitStats.class_sheet("transport").get("remise_a_l_eau", 60.0))),
		"bateaux.pousse_guerre": roundi(float(UnitStats.class_sheet("guerre").get("remise_a_l_eau", 80.0))),
		"bateaux.orage": roundi(Weather.sea_storm_seconds()),
		"peche.ligne": roundi(Shoal.CAST_METRES),
		"peche.prise": roundi(float(villager.get("recolte", 10)) * Shoal.CATCH_SHARE),
		"peche.attente_min": roundi(Shoal.BITE_MIN),
		"peche.attente_max": roundi(Shoal.BITE_MAX),
		"peche.cote": Carte.whole("bancs", "cote_nourriture", 150),
		"peche.lac": Carte.whole("bancs", "lac_nourriture", 100),
		"peche.large": Carte.whole("bancs", "large_nourriture", 400),
		"peche.retour": roundi(Carte.num("bancs", "retour_secondes", 10.0)),
		"peche.reforme": roundi(Shoal.REOPEN_SHARE * 100.0),
		"port_peche.cout": Costs.text(BuildingCatalog.cost("port_peche")),
		"port_peche.pv": BuildingCatalog.max_hp("port_peche"),
		"port_peche.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("port_peche")),
		"chantier_naval.cout": Costs.text(BuildingCatalog.cost("chantier_naval")),
		"chantier_naval.pv": BuildingCatalog.max_hp("chantier_naval"),
		"chantier_naval.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("chantier_naval")),
		"chantier_naval.reparation": roundi(float(BuildingCatalog.sheet("chantier_naval").get("reparation_pv", 5.0))),
		"chantier_naval.reparation_part": roundi(float(BuildingCatalog.sheet("chantier_naval").get("reparation_part", 0.5)) * 100.0),
		"tsunami.rive": roundi((Apocalypses.num("tsunami", "rive", 1.5) - 1.0) * 100.0),
		"tsunami.bateau_cote": roundi(Apocalypses.num("tsunami", "bateau_cote", 0.4) * 100.0),
		"tsunami.bateau_cote_metres": roundi(Apocalypses.num("tsunami", "bateau_cote_metres", 15.0)),
		"tsunami.bateau_large": roundi(Apocalypses.num("tsunami", "bateau_large", 0.05) * 100.0),
		"tsunami.bateau_large_metres": roundi(Apocalypses.num("tsunami", "bateau_large_metres", 30.0)),
		"tsunami.banc_vide": roundi(Apocalypses.num("tsunami", "banc_vide", 120.0) / 60.0),
		"tsunami.banc_retour": roundi((Apocalypses.num("tsunami", "banc_retour", 1.5) - 1.0) * 100.0),
		"eau.mer": roundi(Echelle.metres(Carte.num("eau", "mer_profondeur", 0.08) * Echelle.map_size().x)),
		"ilots.nombre": Carte.whole("ilots", "nombre", 2),
		"ilots.largeur_min": roundi(Echelle.metres(Carte.whole("ilots", "rayon_min", 4) * 2)),
		"ilots.largeur_max": roundi(Echelle.metres(Carte.whole("ilots", "rayon_max", 5) * 2)),
		"ilots.cote": roundi(Echelle.metres(Carte.num("ilots", "cote_min", 14.0))),
		"ilots.or": Carte.whole("ilots", "or", 5) * Carte.whole("ilots", "or_quantite", 100),
		"ilots.pierre": Carte.whole("ilots", "pierre", 5),
		"ilots.metal": Carte.whole("ilots", "metal", 3),
		"ilots.metal_quantite": Carte.whole("ilots", "metal_quantite", 60),
		"ilots.camp": int(BuildingCatalog.cost("camp_mineur").get("bois", 100)),
		"eau.lacs": roundi(Carte.num("eau", "lacs", 0.7) * Echelle.map_size().x * Echelle.map_size().y / 10000.0),
		"eau.lac_min": roundi(Echelle.metres(Carte.whole("eau", "lac_rayon_min", 3) * 2)),
		"eau.lac_max": roundi(Echelle.metres(Carte.whole("eau", "lac_rayon_max", 6) * 2)),
		"eau.lac_distance": roundi(Echelle.metres(Carte.num("eau", "lac_distance_min", 26.0))),
		"carte.bois_min": Echelle.metres(Carte.num("depart", "bois_min", 9.0)),
		"carte.bois_max": Echelle.metres(Carte.num("depart", "bois_max", 15.0)),
		"carte.gisement_min": Echelle.metres(Carte.num("depart", "gisement_min", 14.0)),
		"carte.gisement_max": Echelle.metres(Carte.num("depart", "gisement_max", 20.0)),
		"carte.gisement_rochers": Carte.whole("depart", "gisement_rochers", 3),
		"carte.gisement_loin": Echelle.metres(Carte.num("gisements", "distance_min", 40.0)),
		"carte.forets": Carte.num("foret", "couverture", 0.27) * 100.0,
		# la recherche de chemin (#131)
		"chemin.case": Echelle.metres(1.0 / PathGrid.CELLS_PER_TILE),
		# la mini-carte (#134)
		"minicarte.largeur": roundi(MiniMap.WIDTH_MOUSE),
		"minicarte.doigt": roundi(MiniMap.WIDTH_TOUCH),
		# les camps de récolte (#135)
		"camp_bucheron.cout": Costs.text(BuildingCatalog.cost("camp_bucheron")),
		"camp_mineur.cout": Costs.text(BuildingCatalog.cost("camp_mineur")),
		"camp.pv": BuildingCatalog.max_hp("camp_bucheron"),
		"camp.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("camp_bucheron")),
		"camp.conseil": roundi(Camp.HINT_METRES),
		# la guérison et l'hôpital (#119) : vie.cfg [sante], batiments.cfg [hopital]
		"guerison.pv_minute": LifeRules.num("sante", "guerison", 6.0),
		"guerison.secondes_par_pv": roundi(60.0 / maxf(0.1, LifeRules.num("sante", "guerison", 6.0))),
		"guerison.sante_min": LifeRules.num("sante", "guerison_min", 50.0),
		"guerison.repos": LifeRules.num("sante", "guerison_repos", 2.0),
		"guerison.calme": LifeRules.num("sante", "guerison_calme", 10.0),
		"guerison.maison_commune": Distances.metres("village", "guerison", 18.0),
		"hopital.cout": Costs.text(BuildingCatalog.cost("hopital")),
		"hopital.pv": BuildingCatalog.max_hp("hopital"),
		"hopital.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("hopital")),
		"hopital.patients": int(BuildingCatalog.sheet("hopital").get("patients", 4)),
		"hopital.soin": LifeRules.num("sante", "guerison_hopital", 5.0),
		# la bibliothèque (#85) : batiments.cfg [bibliotheque] ; vie.cfg [fatigue]
		"bibliotheque.cout": Costs.text(BuildingCatalog.cost("bibliotheque")),
		"bibliotheque.pv": BuildingCatalog.max_hp("bibliotheque"),
		"bibliotheque.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("bibliotheque")),
		"bibliotheque.chercheurs": int(BuildingCatalog.sheet("bibliotheque").get("chercheurs", 4)),
		"recherche.fatigue": LifeRules.num("fatigue", "recherche", 2.0),
		# le marché : batiments.cfg [marche]
		"marche.cout": Costs.text(BuildingCatalog.cost("marche")),
		"marche.pv": BuildingCatalog.max_hp("marche"),
		"marche.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("marche")),
		"monnaie.cout": Costs.text(Caravan.mint_cost()),
		"monnaie.pieces": Caravan.mint_coins(),
		"monnaie.premiere": roundi(Caravan.num("premiere", 60.0) / 60.0),
		"monnaie.attente_min": roundi(Caravan.num("attente_min", 480.0) / 60.0),
		"monnaie.attente_max": roundi(Caravan.num("attente_max", 840.0) / 60.0),
		"monnaie.sejour": roundi(Caravan.num("sejour", 240.0) / 60.0),
		"monnaie.ventes": int(Caravan.num("ventes", 3.0)),
		"marche.lot": Trade.lot(),
		"marche.prix_bois": Trade.base_price("bois"),
		"marche.prix_nourriture": Trade.base_price("nourriture"),
		"marche.hausse": roundi(Trade.rise() * 100.0),
		"marche.baisse": roundi(Trade.half_life() / 60.0),
		"marche.vente": roundi(Trade.fall() * 100.0),
		"krach.accalmie": roundi(float(Caravan.cfg().get_value("krach", "accalmie", 90))),
		"impots.normal": Taxes.normal(),
		"impots.max": Taxes.most(),
		"humeur.impots_lourds": roundi(LifeRules.num("humeur", "impots_lourds")),
		"humeur.impots_legers": roundi(LifeRules.num("humeur", "impots_legers")),
		# la forge (#86) : batiments.cfg [forge]
		"forge.cout": Costs.text(BuildingCatalog.cost("forge")),
		"forge.pv": BuildingCatalog.max_hp("forge"),
		"forge.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("forge")),
		"forge.cout_arme": Costs.text(Forge.item_cost("arme")),
		"forge.cout_armure": Costs.text(Forge.item_cost("armure")),
		"forge.travail_arme": roundi(Forge.item_work("arme")),
		"forge.travail_armure": roundi(Forge.item_work("armure")),
		"forge.bonus_arme": roundi((Forge.bonus("arme") - 1.0) * 100.0),
		"forge.bonus_armure": roundi((Forge.bonus("armure") - 1.0) * 100.0),
		# l'observatoire (#78) : batiments.cfg [observatoire]
		"observatoire.cout": Costs.text(BuildingCatalog.cost("observatoire", "pierre")),
		"observatoire.pv": BuildingCatalog.max_hp("observatoire", "pierre"),
		"observatoire.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("observatoire")),
		"observatoire.intelligence": roundi(Observatory.min_intelligence()),
		"observatoire.avance": roundi(Observatory.num("avance", 1800.0) / 60.0),
		"observatoire.jours": roundi(Observatory.num("avance", 1800.0) / GameClock.DAY_SECONDS),
		"observatoire.fausses": roundi(Observatory.num("fausses", 0.1) * 10.0),
		# les apocalypses et l'abri (#60) : resources/apocalypses.cfg
		"apocalypses.premiere": Apocalypses.num("frequence", "premiere", 20.0),
		"apocalypses.rare": "%d à %d" % [int(Apocalypses.gap_minutes("rare")[0]), int(Apocalypses.gap_minutes("rare")[1])],
		"apocalypses.normale": "%d à %d" % [int(Apocalypses.gap_minutes("normale")[0]),
			int(Apocalypses.gap_minutes("normale")[1])],
		"apocalypses.frequente": "%d à %d" % [int(Apocalypses.gap_minutes("frequente")[0]),
			int(Apocalypses.gap_minutes("frequente")[1])],
		"apocalypses.zone": Apocalypses.num("zone", "village", 120.0),
		"apocalypses.loin": roundi(Apocalypses.num("zone", "loin_du_centre", 40.0)),
		"apocalypses.pres": roundi(Apocalypses.num("zone", "pres_du_centre", 0.1) * 100.0),
		"apocalypses.signes": Apocalypses.num("signes", "avance", 10.0),
		"apocalypses.animaux": Apocalypses.num("signes", "animaux", 60.0),
		"alarme.distance": Apocalypses.num("alarme", "distance", 150.0),
		"abri.cout": Costs.text(BuildingCatalog.cost("abri")),
		"abri.pv": BuildingCatalog.max_hp("abri"),
		"abri.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("abri")),
		"abri.places": Shelter.capacity(),
		# la pluie de météorites (#77) : resources/apocalypses.cfg [meteores]
		"meteores.rayon": Apocalypses.num("meteores", "rayon_par_magnitude", 7.0),
		"meteores.impacts_min": int(Apocalypses.num("meteores", "impacts", 3.0) + Apocalypses.num("meteores", "impacts_par_magnitude", 3.0)),
		"meteores.impacts_max": int(Apocalypses.num("meteores", "impacts", 3.0) + Apocalypses.num("meteores", "impacts_par_magnitude", 3.0) * 5.0),
		"meteores.ombre": SelectionPanel._decimal(Apocalypses.num("meteores", "ombre", 2.5), 1),
		"meteores.souffle_min": SelectionPanel._decimal(Apocalypses.num("meteores", "souffle", 3.0) + Apocalypses.num("meteores", "souffle_par_magnitude", 0.4), 1),
		"meteores.souffle_max": SelectionPanel._decimal(Apocalypses.num("meteores", "souffle", 3.0) + Apocalypses.num("meteores", "souffle_par_magnitude", 0.4) * 5.0, 1),
		"meteores.degats": roundi(Apocalypses.num("meteores", "degats", 0.1) * 100.0),
		"meteores.pierre": roundi(Apocalypses.num("meteores", "pierre", 0.7) * 100.0),
		"meteores.blessure": roundi(Apocalypses.num("meteores", "blessure", 6.0)),
		"meteores.feu": roundi(Apocalypses.num("meteores", "feu", 6.0)),
		"meteores.feu_duree": roundi(Apocalypses.num("meteores", "feu_duree", 12.0)),
		"meteores.cratere": roundi(Apocalypses.num("meteores", "cratere", 300.0) / 60.0),
		"meteores.metal": roundi(Apocalypses.num("meteores", "metal", 0.15) * 100.0),
		"meteores.metal_min": int((Apocalypses.cfg().get_value("meteores", "metal_quantite", [60, 120]) as Array)[0]),
		"meteores.metal_max": int((Apocalypses.cfg().get_value("meteores", "metal_quantite", [60, 120]) as Array)[1]),
		# la tornade (#75) : resources/apocalypses.cfg [tornade]
		"tornade.magnitude_min": int(Apocalypses.num("tornade", "magnitude_min", 1.0)),
		"tornade.magnitude_max": int(Apocalypses.num("tornade", "magnitude_max", 5.0)),
		"tornade.rayon": Apocalypses.num("tornade", "rayon_par_magnitude", 2.0),
		"tornade.vitesse": SelectionPanel._decimal(Apocalypses.num("tornade", "vitesse", 3.5), 1),
		"tornade.villageois": SelectionPanel._decimal(float(UnitStats.class_sheet("villageois").get("vitesse", 4.0)), 1),
		"tornade.duree_min": roundi(Apocalypses.num("tornade", "duree", 25.0) + Apocalypses.num("tornade", "duree_par_magnitude", 5.0)),
		"tornade.duree_max": roundi(Apocalypses.num("tornade", "duree", 25.0) + Apocalypses.num("tornade", "duree_par_magnitude", 5.0)
			* Apocalypses.num("tornade", "magnitude_max", 5.0)),
		"tornade.degats": roundi(Apocalypses.num("tornade", "degats", 0.06) * 100.0),
		"tornade.pierre": roundi(Apocalypses.num("tornade", "pierre", 0.35) * 100.0),
		"tornade.projection": roundi(Apocalypses.num("tornade", "projection", 2.0)),
		"tornade.projection_par": SelectionPanel._decimal(Apocalypses.num("tornade", "projection_par_magnitude", 1.5), 1),
		"tornade.blessure": roundi(Apocalypses.num("tornade", "blessure", 4.0)),
		"tornade.bois_seme": roundi(Apocalypses.num("tornade", "bois_seme", 0.6) * 100.0),
		"tornade.tas": int(Apocalypses.num("tornade", "tas", 40.0)),
		# le tsunami et la digue (#76) : resources/apocalypses.cfg [tsunami]
		"tsunami.magnitude_min": int(Apocalypses.num("tsunami", "magnitude_min", 1.0)),
		"tsunami.magnitude_max": int(Apocalypses.num("tsunami", "magnitude_max", 5.0)),
		"tsunami.recul_min": _tsunami_span("recul", 1.0) * 3,
		"tsunami.recul_max": _tsunami_span("recul", Apocalypses.num("tsunami", "magnitude_max", 5.0)) * 3,
		"tsunami.largeur_min": roundi(_tsunami_lin("largeur", "rayon_par_magnitude", 1.0) * 2.0),
		"tsunami.largeur_max": roundi(_tsunami_lin("largeur", "rayon_par_magnitude", Apocalypses.num("tsunami", "magnitude_max", 5.0)) * 2.0),
		"tsunami.portee_min": SelectionPanel._decimal(_tsunami_lin("portee", "portee_par_magnitude", 1.0), 1),
		"tsunami.portee_max": SelectionPanel._decimal(_tsunami_lin("portee", "portee_par_magnitude", Apocalypses.num("tsunami", "magnitude_max", 5.0)), 1),
		"tsunami.vitesse": SelectionPanel._decimal(Apocalypses.num("tsunami", "vitesse", 7.0), 1),
		"tsunami.villageois": SelectionPanel._decimal(float(UnitStats.class_sheet("villageois").get("vitesse", 4.0)), 1),
		"tsunami.reste": roundi(Apocalypses.num("tsunami", "reste", 6.0)),
		"tsunami.retrait": roundi(Apocalypses.num("tsunami", "retrait", 6.0)),
		"tsunami.degats": roundi(Apocalypses.num("tsunami", "degats", 0.15) * 100.0),
		"tsunami.pierre": roundi(Apocalypses.num("tsunami", "pierre", 0.5) * 100.0),
		"tsunami.emporte": SelectionPanel._decimal(Apocalypses.num("tsunami", "emporte", 2.0), 1),
		"tsunami.emporte_par": SelectionPanel._decimal(Apocalypses.num("tsunami", "emporte_par_magnitude", 1.0), 1),
		"tsunami.blessure": roundi(Apocalypses.num("tsunami", "blessure", 8.0)),
		"tsunami.digue_choc": roundi(Apocalypses.num("tsunami", "digue_choc", 60.0)),
		"tsunami.digue_tient": int(floor(float(BuildingCatalog.max_hp("digue")) / maxf(1.0, Apocalypses.num("tsunami", "digue_choc", 60.0)))),
		"tsunami.digue_frein": roundi(Apocalypses.num("tsunami", "digue_frein", 0.5) * 100.0),
		"tsunami.detrempe": roundi(Apocalypses.num("tsunami", "detrempe", 90.0)),
		"tsunami.detrempe_vitesse": roundi(Apocalypses.num("tsunami", "detrempe_vitesse", 0.6) * 100.0),
		"tsunami.bois_quantite": int(Apocalypses.num("tsunami", "bois_flotte_quantite", 30.0)),
		"tsunami.limon_bonus": roundi(Farm.silt_bonus() * 100.0),
		"tsunami.limon_minutes": roundi(Farm.silt_seconds() / 60.0),
		"tsunami.poissons_quantite": int(Apocalypses.num("tsunami", "poissons_quantite", 40.0)),
		"tsunami.coquillages_quantite": int(Apocalypses.num("tsunami", "coquillages_quantite", 20.0)),
		"digue.cout": Costs.text(BuildingCatalog.cost("digue")),
		"digue.porte_cout": Costs.text(BuildingCatalog.cost("porte_digue")),
		"palissade.cout": Costs.text(BuildingCatalog.cost("palissade")),
		"palissade.pv": BuildingCatalog.max_hp("palissade"),
		"palissade.porte_cout": Costs.text(BuildingCatalog.cost("porte_palissade")),
		"palissade.porte_pv": BuildingCatalog.max_hp("porte_palissade"),
		"digue.pv": BuildingCatalog.max_hp("digue"),
		"digue.emprise": Echelle.metres(BuildingCatalog.footprint_tiles("digue")),
		# le séisme (#74) : resources/apocalypses.cfg [seisme] et [renfort]
		"seisme.magnitude_min": int(Apocalypses.num("seisme", "magnitude_min", 2.0)),
		"seisme.magnitude_max": int(Apocalypses.num("seisme", "magnitude_max", 5.0)),
		"seisme.rayon": Apocalypses.num("seisme", "rayon_par_magnitude", 24.0),
		"seisme.degats": roundi(Apocalypses.num("seisme", "degats", 0.1) * 100.0),
		"seisme.bois": roundi(Apocalypses.num("seisme", "bois", 0.6) * 100.0),
		"seisme.pierre": roundi(Apocalypses.num("seisme", "pierre", 1.0) * 100.0),
		"seisme.renfort": roundi((1.0 - Apocalypses.num("seisme", "renfort", 0.5)) * 100.0),
		"seisme.etourdi": Apocalypses.num("seisme", "etourdi", 1.0),
		"seisme.arbres": roundi(Apocalypses.num("seisme", "arbres", 0.08) * 100.0),
		"seisme.filons": Apocalypses.num("seisme", "filons", 0.5),
		"seisme.fissures": roundi(Apocalypses.num("seisme", "fissures", 120.0) / 60.0),
		"seisme.faille": roundi(Apocalypses.num("seisme", "faille_longueur", 16.0)),
		"seisme.faille_max": roundi(Apocalypses.num("seisme", "faille_longueur", 16.0)
			* Apocalypses.num("seisme", "magnitude_max", 5.0) * 2.0),
		"seisme.largeur_min": SelectionPanel._decimal(Apocalypses.num("seisme", "largeur_min", 2.0), 1),
		"seisme.largeur_max": SelectionPanel._decimal(Apocalypses.num("seisme", "largeur_max", 3.5), 1),
		"seisme.debris_batiment": roundi(Apocalypses.num("seisme", "debris_batiment", 0.5) * 100.0),
		"seisme.debris_ressource": roundi(Apocalypses.num("seisme", "debris_ressource", 0.6) * 100.0),
		"seisme.tas": int(Apocalypses.num("seisme", "tas", 60.0)),
		"seisme.arbres_abattus": roundi(Apocalypses.num("seisme", "arbres_abattus", 8.0)),
		"seisme.remplissage": roundi(Apocalypses.num("seisme", "remplissage", 15.0)),
		"seisme.fragilise": roundi(Apocalypses.num("seisme", "fragilise", 0.05) * 100.0),
		"renfort.part": roundi(Apocalypses.num("renfort", "part", 0.2) * 100.0),
		"renfort.min": int(Apocalypses.num("renfort", "min", 10.0)),
		"renfort.travail": roundi(Apocalypses.num("renfort", "travail", 0.25) * 100.0),
		"renfort.maison": Costs.text(Building.reinforce_cost(BuildingCatalog.cost("maison"))),
		# la sorcière de la forêt (#183) : resources/sorciere.cfg, classes.cfg [sorciere], vie.cfg [humeur]
		"sorciere.intelligence": UnitStats.class_sheet("sorciere").get("intelligence", 0),
		"sorciere.villageois": UnitStats.class_sheet("villageois").get("intelligence", 0),
		"sorciere.artisan": UnitStats.class_sheet("artisan").get("intelligence", 0),
		"sorciere.resiste_villageois": roundi(float(UnitStats.class_sheet("villageois").get("intelligence", 0))
			/ float(UnitStats.class_sheet("sorciere").get("intelligence", 1)) * 100.0),
		"sorciere.resiste_artisan": roundi(float(UnitStats.class_sheet("artisan").get("intelligence", 0))
			/ float(UnitStats.class_sheet("sorciere").get("intelligence", 1)) * 100.0),
		"sorciere.apparition": roundi(ForestWitch.num("foret", "apparition", 300.0) / 60.0),
		"sorciere.distance": roundi(ForestWitch.num("foret", "distance", 60.0)),
		"sorciere.plus_loin": roundi(ForestWitch.num("foret", "plus_loin", 40.0)),
		"sorciere.absence": roundi(ForestWitch.num("foret", "absence", 240.0) / 60.0),
		"sorciere.visite_min": roundi(float((ForestWitch.cfg().get_value("visite", "intervalle", [240.0, 480.0]) as Array)[0]) / 60.0),
		"sorciere.visite_max": roundi(float((ForestWitch.cfg().get_value("visite", "intervalle", [240.0, 480.0]) as Array)[1]) / 60.0),
		"sorciere.duree": roundi(ForestWitch.num("visite", "duree", 60.0)),
		"sorciere.portee": roundi(ForestWitch.num("emprise", "portee", 6.0)),
		"sorciere.contact": roundi(ForestWitch.num("emprise", "seuil", 0.5) / ForestWitch.num("emprise", "gain", 0.05)
			/ (1.0 - float(UnitStats.class_sheet("villageois").get("intelligence", 0)) / float(UnitStats.class_sheet("sorciere").get("intelligence", 1)))),
		"sorciere.liberation": roundi(ForestWitch.num("emprise", "seuil", 0.5) / ForestWitch.num("emprise", "baisse", 0.004) / 60.0),
		"sorciere.humeur": roundi(absf(LifeRules.num("humeur", "amadoue", -25.0))),
		"sorciere.refus": roundi(ForestWitch.num("emprise", "desobeissance", 0.5) * 100.0),
		"sorciere.avance": roundi(ForestWitch.num("prophetie", "avance", 600.0) / 60.0),
		"sorciere.fausses": roundi(ForestWitch.num("prophetie", "fausses", 0.4) * 10.0),
		"sorciere.rancoeur": roundi(absf(Mood.effect("fausse_alerte"))),
		"sorciere.rancoeur_duree": roundi(Mood.duration("fausse_alerte") / 60.0),
		"hutte.pv": BuildingCatalog.max_hp("hutte_sorciere"),
				# les grottes (#133)
		"grotte.places": Cave.CAPACITY,
		"grotte.largeur": Echelle.metres(Cave.SIZE.x),
		"grotte.profondeur": Echelle.metres(Cave.SIZE.y),
		"grotte.distance": Echelle.metres(Carte.num("grottes", "distance_min", 30.0)),
		# le budget de fluidité (#130), comme FPS_TARGET_PC et FPS_TARGET_MOBILE (game.gd)
		"fluidite.pc": 60,
		"fluidite.mobile": 30,
		# l'échelle du monde (#124) : resources/echelle.cfg
		"echelle.humain": 1.65,
		"echelle.tuile": Echelle.metres_per_tile(),
		"echelle.carte_largeur": Echelle.metres(Echelle.map_size().x),
		"echelle.carte_hauteur": Echelle.metres(Echelle.map_size().y),
		# les distances se disent en mètres (#124) : le code compte en tuiles de 3 m
		"temps.abri": Echelle.metres(Conditions.SHELTER_TILES),
		"sentiers.foulee": Trails.THRESHOLDS[0],
		"sentiers.sentier": Trails.THRESHOLDS[1],
		"sentiers.terre": Trails.THRESHOLDS[2],
		"sentiers.vitesse": (Trails.PATH_SPEED - 1.0) * 100.0,
		"meteo.pluie_deplacement": (1.0 - Weather._fx(Weather.Kind.RAIN, "deplacement", 1.0)) * 100.0,
		"meteo.pluie_recolte": (1.0 - Weather._fx(Weather.Kind.RAIN, "recolte", 1.0)) * 100.0,
		"meteo.orage_usure": Weather._fx(Weather.Kind.STORM, "usure", 1.0),
		"meteo.neige_deplacement": (1.0 - Weather._fx(Weather.Kind.SNOW, "deplacement", 1.0)) * 100.0,
		"meteo.neige_usure": Weather._fx(Weather.Kind.SNOW, "usure", 1.0),
		"meteo.canicule_recolte": (1.0 - Weather._fx(Weather.Kind.HEAT, "recolte", 1.0)) * 100.0,
		"meteo.brouillard_vue": (1.0 - Weather._fx(Weather.Kind.FOG, "vue", 1.0)) * 100.0,
		"meteo.foudre_degats": Weather.cfg().get_value("foudre", "degats", 40),
		"meteo.transition": Weather.cfg().get_value("transition", "secondes", 30),
		"lapin.nourriture": UnitStats.class_sheet("lapin").get("nourriture", 0),
		"lapin.vitesse": UnitStats.class_sheet("lapin").get("vitesse", 0),
		"cerf.nourriture": UnitStats.class_sheet("cerf").get("nourriture", 0),
		"cerf.vitesse": UnitStats.class_sheet("cerf").get("vitesse", 0),
		"chasse.fuite": Echelle.metres(SmallGame.FLEE_TILES),
		"chasse.alerte": Echelle.metres(SmallGame.ALERT_TILES),
		"chasse.calme": SmallGame.CALM_AFTER_FLEE,
		"jeu.lapins": game["RABBIT_COUNT"],
		"jeu.cerfs": game["DEER_COUNT"],
		"ressource.quantite": Carte.whole("gisements", "quantite", 100),
		"ressource.places": ResourceNode.SLOT_COUNT,
		"villageois.charge": human.carry_capacity,
		"villageois.rythme": human.collect_interval,
		"villageois.voisinage": Echelle.metres(Human.NEXT_RESOURCE_TILES),
		"fiche.variation": UnitStats.VARIATION * 100.0,
		"combat.calme": Unit.CALM_TIME,
		"entraide.distance": Distances.metres("village", "entraide", 10.0),
		"defense.distance": Distances.metres("village", "defense", 100.0),
		"combat.cadavre": Unit.CORPSE_TIME,
		"combat.villageois_sanglier": UnitStats.damage(float(villager.get("attaque", 0)), float(boar.get("defense", 0))),
		"combat.sanglier_villageois": UnitStats.damage(float(boar.get("attaque", 0)), float(villager.get("defense", 0))),
		"meute.nombre": game["PACK_COUNT"],
		"meute.min": BoarPack.MIN_SIZE,
		"meute.max": BoarPack.MAX_SIZE,
		"meute.errance": Echelle.metres(Boar.WANDER_TILES),
		"meute.distance": Distances.metres("depart", "repaire_min"),
		"meute.alerte": Echelle.metres(BoarPack.ALERT_TILES),
		"meute.laisse": Echelle.metres(BoarPack.LEASH_TILES),
		"humeur.base": Mood.BASE,
		"humeur.content": Mood.CONTENT_MIN,
		"humeur.mecontent": Mood.UNHAPPY_BELOW,
		"humeur.douleur": Mood.PAIN_WEIGHT,
		"humeur.peur": -float(feelings["peur"]["effet"]),
		"humeur.peur_duree": feelings["peur"]["duree"],
		"humeur.deuil": -float(feelings["deuil"]["effet"]),
		"humeur.deuil_duree": feelings["deuil"]["duree"],
		"humeur.joie": feelings["joie"]["effet"],
		"humeur.joie_duree": feelings["joie"]["duree"],
		"humeur.faim": roundi(LifeRules.num("humeur", "faim")),
		"humeur.epuisement": roundi(LifeRules.num("humeur", "epuisement")),
		"humeur.froid": roundi(LifeRules.num("humeur", "froid")),
		"humeur.maladie": roundi(LifeRules.num("humeur", "maladie")),
		"humeur.surmenage": roundi(LifeRules.num("humeur", "surmenage")),
		"humeur.surmenage_minutes": roundi(LifeRules.num("humeur", "surmenage_minutes")),
		"humeur.chaleur": "+%d" % roundi(LifeRules.num("humeur", "chaleur")),
		"humeur.fierte": roundi(Mood.effect("fierte")),
		"humeur.amadoue": roundi(LifeRules.num("humeur", "amadoue")),
		"humeur.fausse_alerte": roundi(Mood.effect("fausse_alerte")),
		"humeur.fete": roundi(Mood.effect("fete")),
		"humeur.fete_duree": roundi(Mood.duration("fete")),
		"humeur.contagion_max": roundi(LifeRules.num("humeur", "contagion_max")),
		"humeur.tres_content": roundi(LifeRules.num("humeur", "tres_content")),
		"humeur.bonus": roundi(LifeRules.num("humeur", "bonus_content") * 100.0),
		"humeur.malus_min": roundi(LifeRules.num("humeur", "malus_min") * 100.0),
		"humeur.malus_max": roundi(LifeRules.num("humeur", "malus_max") * 100.0),
		"humeur.refus": roundi(LifeRules.num("humeur", "refus_sous")),
		"humeur.depart": GameClock.life_text(LifeRules.num("humeur", "depart_mois")),
		# les autres camps (#56)
		"ennemis.degats_batiments": roundi(Factions.building_damage() * 100.0),
		"ennemis.pillard_batiment": UnitStats.damage(float(UnitStats.class_sheet("pillard").get("attaque", 0)), 0.0) * Factions.building_damage(),
		"ennemis.soldat_batiment": UnitStats.damage(float(UnitStats.class_sheet("soldat").get("attaque", 0)), 0.0) * Factions.building_damage(),
		"ennemis.chevalier_batiment": UnitStats.damage(float(UnitStats.class_sheet("chevalier").get("attaque", 0)), 0.0) * Factions.building_damage(),
		"ennemis.town_center_pv": TownCenter.MAX_HP,
		# les vagues d'attaque (#79)
		"vagues.facile_nombre": Waves.make("facile").count(),
		"vagues.facile_premiere": Waves.make("facile").first / 60.0,
		"vagues.facile_intervalle": Waves.make("facile").interval / 60.0,
		"vagues.facile_premiere_compo": Waves.describe(Waves.make("facile").composition(0)),
		"vagues.facile_derniere_compo": Waves.describe(Waves.make("facile").composition(Waves.make("facile").count() - 1)),
		"vagues.normale_nombre": Waves.make("normale").count(),
		"vagues.difficile_nombre": Waves.make("difficile").count(),
		"vagues.annonce": Waves.warning(),
		# le raid par la mer (#230)
		"raid.facile": _ranks_text(Waves.make("facile").by_sea),
		"raid.normale": _ranks_text(Waves.make("normale").by_sea),
		"raid.difficile": _ranks_text(Waves.make("difficile").by_sea),
		"raid.port_min": SeaRaid.num("port_min", 18.0),
		"raid.a_bord": int(UnitStats.class_sheet("barque_pillards").get("a_bord", 6)),
		"raid.vitesse": float(UnitStats.class_sheet("barque_pillards").get("vitesse", 2.8)),
		"raid.pv": int(UnitStats.class_sheet("barque_pillards").get("pv", 300)),
		# le camp ennemi (#80)
		"camp.distance": roundi(EnemyCamp.num("distance", 210.0)),
		"camp.gardes_facile": int(EnemyCamp.value("facile", "gardes", 3)),
		"camp.gardes_difficile": int(EnemyCamp.value("difficile", "gardes", 6)),
		"camp.premiere": float(EnemyCamp.value("facile", "premiere", 600.0)) / 60.0,
		"camp.intervalle": float(EnemyCamp.value("facile", "intervalle", 300.0)) / 60.0,
		"camp.premiere_compo": Waves.describe(EnemyCamp.attacks_of("facile")[0]),
		"camp.derniere_compo": Waves.describe(EnemyCamp.attacks_of("facile")[-1]),
		"camp.annonce": EnemyCamp.warning(),
		"camp.releve": EnemyCamp.num("releve", 90.0),
		"camp.laisse": EnemyCamp.num("laisse", 24.0),
		"camp.caserne_pv": BuildingCatalog.max_hp("caserne"),
		"camp.ecurie_pv": BuildingCatalog.max_hp("ecurie"),
		"camp.palissade_pv": BuildingCatalog.max_hp("palissade"),
		# les modes de jeu (#145)
		"modes.objectif": GameModes.goal_text(),
		"modes.habitants": GameModes.target("habitants"),
	}
	human.free()
	res.free()
	# les bateaux (#223) : leur prix et leur durée, écrits
	for id: String in ["barque", "transport", "guerre"]:
		_values[id + ".cout"] = Costs.text(UnitStats.production_cost(id))
		_values[id + ".duree"] = roundi(UnitStats.production_time(id))
	# les techniques (#85) : resources/techniques.cfg, {tech_<id>.cout} et {tech_<id>.savoir}
	for id: String in Techniques.ids():
		_values["tech_%s.cout" % id] = Costs.text(Techniques.cost(id))
		_values["tech_%s.savoir" % id] = roundi(Techniques.points(id))
	return _values

## La valeur d'un {…}, telle que le joueur la lit (« 1,5 », ou un prix
## écrit) ; "" si inconnue.
## Une valeur du tsunami (#76) : base + tant par point de force.
static func _tsunami_lin(base: String, per: String, magnitude: float) -> float:
	return Apocalypses.num("tsunami", base, 0.0) + Apocalypses.num("tsunami", per, 0.0) * magnitude

## Le recul de la mer aux signes, en tuiles, comme Tsunami le compte.
static func _tsunami_span(base: String, magnitude: float) -> int:
	return int(_tsunami_lin(base, base + "_par_magnitude", magnitude))

static func value_text(key: String) -> String:
	var v: Variant = values().get(key, null)
	if v == null:
		var parts: PackedStringArray = key.split(".")
		if parts.size() == 2:
			v = UnitStats.class_sheet(parts[0]).get(parts[1], null)
	if v is String:
		return v  # un prix déjà écrit (« 15 bois et 25 pierre »)
	if v == null or not (v is int or v is float):
		return ""
	return SelectionPanel._decimal(float(v), 1)

## Les {…} d'un article qui ne correspondent à aucune valeur (pour les tests).
static func unknown_values(id: String) -> Array[String]:
	var out: Array[String] = []
	var re := RegEx.create_from_string("\\{([a-z_]+\\.[a-z_]+)\\}")
	for m: RegExMatch in re.search_all(source(id)):
		if value_text(m.get_string(1)) == "":
			out.append(m.get_string(1))
	return out

# -------------------------------------------------------------------------------
# Mise en forme
# -------------------------------------------------------------------------------
## L'article mis en forme pour un RichTextLabel (sans son titre).
static func to_bbcode(id: String) -> String:
	var out: PackedStringArray = []
	for raw: String in source(id).split("\n"):
		var line: String = raw.strip_edges(false, true)
		# les lignes vides ne comptent pas : un intertitre est précédé d'un blanc
		if line.begins_with("# ") or line.strip_edges() == "":
			continue
		if line.begins_with("## "):
			if not out.is_empty():
				out.append("")
			out.append("[font_size=17][color=#%s]%s[/color][/font_size]" % [TITLE_COLOR.to_html(false), _inline(line.substr(3))])
		elif line.begins_with("- "):
			out.append("  •  " + _inline(line.substr(2)))
		elif line.begins_with("!["):
			out.append(_image(line))
		else:
			out.append(_inline(line))
	return "\n".join(out).strip_edges()

static func _image(line: String) -> String:
	var re := RegEx.create_from_string("^!\\[(.*)\\]\\((res://[^)]+)\\)")
	var m: RegExMatch = re.search(line)
	if m == null or not ResourceLoader.exists(m.get_string(2)):
		return ""
	var caption: String = m.get_string(1)
	var img: String = "[img height=%d]%s[/img]" % [IMAGE_HEIGHT, m.get_string(2)]
	# la légende sous l'image, sur sa propre ligne : à côté d'une image large
	# (une bande de 4 images), elle était coupée (#105)
	return img if caption == "" else "%s\n[i]%s[/i]" % [img, caption]

## Gras, italique, liens et chiffres dans une ligne.
static func _inline(text: String) -> String:
	text = text.replace("[", "[lb]")
	# les liens, écrits [texte](article), ont été échappés juste avant
	var link := RegEx.create_from_string("\\[lb\\]([^\\]]+)\\]\\(([a-z0-9-]+)\\)")
	text = link.sub(text, "[url=$2][color=#5a7fb3]$1[/color][/url]", true)
	text = RegEx.create_from_string("\\*\\*(.+?)\\*\\*").sub(text, "[b]$1[/b]", true)
	text = RegEx.create_from_string("\\*(.+?)\\*").sub(text, "[i]$1[/i]", true)
	var re := RegEx.create_from_string("\\{([a-z_]+\\.[a-z_]+)\\}")
	for m: RegExMatch in re.search_all(text):
		var v: String = value_text(m.get_string(1))
		if v != "":
			text = text.replace(m.get_string(0), v)
	return french_spacing(text)

## Typographie française : une espace insécable dans les guillemets et
## devant « : ; ? ! », pour qu'un « » » ne se retrouve jamais seul en début
## de ligne (recette du sprint 12). Sur le web, Godot n'a pas les règles
## de coupure d'ICU et coupe à toute espace, même insécable (U+00A0, U+202F) :
## on écrit donc U+E000, un caractère de la zone privée que la police des
## symboles affiche comme une espace fine vide (tools/fonts/espace_insecable.py,
## recette du sprint 13).
const NBSP: String = "\ue000"

static func french_spacing(text: String) -> String:
	# les insécables ordinaires déjà écrits dans les articles, aussi
	text = text.replace("\u00a0", NBSP)
	text = text.replace("« ", "«" + NBSP).replace(" »", NBSP + "»")
	for mark: String in [":", ";", "?", "!"]:
		text = text.replace(" " + mark, NBSP + mark)
	# un nombre et son unité restent ensemble : « 12 m », « 4 m/s », « 30 % »
	# (recette du sprint 14 : « 12 » en fin de ligne, « m » au début de la suivante)
	if _unit_rx == null:
		_unit_rx = RegEx.create_from_string("(\\d) (m/s|m|%)(?![\\wÀ-ÿ])")
	return _unit_rx.sub(text, "$1" + NBSP + "$2", true)

static var _unit_rx: RegEx = null

## Des rangs de vagues en mots : « 3, 5 et 7 ».
static func _ranks_text(ranks: Array[int]) -> String:
	var parts: Array[String] = []
	for r: int in ranks:
		parts.append(str(r + 1))
	if parts.size() <= 1:
		return "".join(parts)
	return ", ".join(parts.slice(0, parts.size() - 1)) + " et " + parts[-1]
