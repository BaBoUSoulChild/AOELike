extends PanelContainer

class_name BuildingPanel

## Fiche du bâtiment sélectionné (#53), en haut à gauche sous le bandeau des
## ressources : son nom, ses points de vie, son état, et pour un chantier
## son avancement et le bouton d'annulation. Les boutons de production du
## Maison commune s'affichent juste dessous.

signal cancel_requested
## Reprise des fondations par un artisan (#55).
signal rework_requested
## Renforcer les fondations contre les séismes (#74).
signal reinforce_requested
## Bouton « Entretenir » (#155) : l'entretien se lance depuis la fiche.
signal maintain_requested
## Maison commune (#89) : « Renouveler les anciens », et la case du
## renouvellement automatique.
signal renew_requested
signal auto_renew_toggled(on: bool)
## Hôpital (#119) : « Faire sortir les patients ».
signal discharge_requested
## Bibliothèque (#85) : le panneau des recherches, « Faire sortir les chercheurs ».
signal research_requested
signal release_researchers_requested
## Forge (#86) : forger une pièce (« arme », « armure ») ; faire sortir le forgeron.
signal forge_requested(kind: String)
signal release_smith_requested
## Observatoire (#78) : faire sortir l'astronome.
signal release_astronomer_requested
## Marché : échanger du « bois » ou de la « nourriture » contre un lot d'or.
signal trade_requested(res: String)
## Frapper des pièces, et une affaire avec le marchand de passage (#87).
signal mint_requested
signal offer_requested(id: String)
## Le nouveau taux des impôts, en % (#87).
signal tax_requested(percent: int)

const FONT_SIZE: int = 12
const TITLE_SIZE: int = 15
const LABEL_COLOR: Color = Color("d2c4dc")  # brume moyenne (charte)
const VALUE_COLOR: Color = Charte.OR_CLAIR
## Lignes de la fiche, dans l'ordre.
const ROWS: Array[String] = ["camp", "pv", "materiau", "etat", "avancement", "batisseurs", "fondations", "entretien", "coefficient", "patients", "chercheurs", "recherche", "forgeron", "en_forge", "reserve", "astronome", "ciel", "bateaux", "apporte", "limon", "marchand", "file", "forme", "sortie"]
const LABELS: Dictionary = {
	"pv": "PV", "etat": "État", "avancement": "Avancement", "batisseurs": "Bâtisseurs",
	"fondations": "Fondations", "file": "En production", "materiau": "Matériau",
	"entretien": "Entretien", "coefficient": "Dégâts subis", "patients": "Patients",
	"chercheurs": "Chercheurs", "recherche": "Recherche",
	"forgeron": "Forgeron", "en_forge": "En forge", "reserve": "Prêt à porter",
	"astronome": "Astronome", "ciel": "Le ciel annonce",
	"bateaux": "Bateaux", "apporte": "Poisson apporté",
	"limon": "Limon fertile",
	"marchand": "Marchand",
	"camp": "Camp", "forme": "Forme", "sortie": "Prochaine attaque",
}

var building: Building = null
## affordable(prix) : le village peut-il payer ? (la partie le donne)
var affordable: Callable = func(_c: Dictionary) -> bool: return true
## sky_text() : ce que l'observatoire annonce (#78 ; la partie le donne)
var sky_text: Callable = Callable()
## Un bâtiment d'un autre camp (#80) : ce qu'il forme (« les pillards ») et
## quand sort la prochaine attaque (« 2:10 ») ; le jeu les règle avant
## show_building. Vides : lignes cachées.
var foe_forms: String = ""
var foe_next: String = ""
var _title: Label
var _labels: Dictionary = {}
var _values: Dictionary = {}
var _cancel: Button
var _rework: Button
var _reinforce: Button
## Vrai si les séismes peuvent arriver dans cette partie (#74) : le bouton
## du renfort n'est proposé qu'alors.
var quakes: bool = false
var _maintain: Button
var _renew: Button
var _discharge: Button
var _research: Button
var _forge_buttons: Dictionary = {}
var _release_smith: Button
var _release_astronomer: Button
var _trade_buttons: Dictionary = {}
var _mint: Button = null
## Le cours des ressources, et le réglage des impôts (#87).
var _board: PriceBoard = null
var _tax_row: HBoxContainer = null
var _tax_label: Label = null
var _tax_less: Button = null
var _tax_more: Button = null
## Les affaires du marchand : autant de boutons qu'il a de marchandises.
var _offer_buttons: Array[Button] = []
## Le marchand de passage (donné par la partie).
var caravan: Caravan = null
var _release: Button
var _auto: CheckBox

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(Charte.VOILE, 0.86)  # charte § 12.7
	style.border_color = Color(Charte.CREME, 0.35)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 8.0
	add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", TITLE_SIZE)
	box.add_child(_title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 1)
	box.add_child(grid)
	for key: String in ROWS:
		_labels[key] = _make_label(LABELS[key], LABEL_COLOR)
		grid.add_child(_labels[key])
		_values[key] = _make_label("—", VALUE_COLOR)
		_values[key].mouse_filter = Control.MOUSE_FILTER_PASS  # son infobulle (#174)
		_values[key].custom_minimum_size = Vector2(110.0, 0.0)
		grid.add_child(_values[key])
	_cancel = Button.new()
	_cancel.text = "Annuler le chantier"
	_cancel.focus_mode = Control.FOCUS_NONE
	_cancel.add_theme_font_size_override("font_size", 13)
	_cancel.pressed.connect(func() -> void: cancel_requested.emit())
	box.add_child(_cancel)
	_maintain = Button.new()
	_maintain.focus_mode = Control.FOCUS_NONE
	_maintain.add_theme_font_size_override("font_size", 13)
	_maintain.pressed.connect(func() -> void: maintain_requested.emit())
	_maintain.visible = false
	box.add_child(_maintain)
	_rework = Button.new()
	_rework.focus_mode = Control.FOCUS_NONE
	_rework.add_theme_font_size_override("font_size", 13)
	_rework.pressed.connect(func() -> void: rework_requested.emit())
	_rework.visible = false
	box.add_child(_rework)
	_reinforce = Button.new()
	_reinforce.focus_mode = Control.FOCUS_NONE
	_reinforce.add_theme_font_size_override("font_size", 13)
	_reinforce.tooltip_text = "Un artisan renforce les fondations : le bâtiment subit deux fois moins de dégâts d'un séisme"
	_reinforce.pressed.connect(func() -> void: reinforce_requested.emit())
	_reinforce.visible = false
	box.add_child(_reinforce)
	# l'hôpital (#119) : ses patients sortent tout de suite
	_discharge = Button.new()
	_discharge.text = "Faire sortir les patients"
	_discharge.focus_mode = Control.FOCUS_NONE
	_discharge.add_theme_font_size_override("font_size", 13)
	_discharge.tooltip_text = "Les blessés sortent tout de suite, même s'ils ne sont pas guéris"
	_discharge.pressed.connect(func() -> void: discharge_requested.emit())
	_discharge.visible = false
	box.add_child(_discharge)
	# la bibliothèque (#85) : l'arbre des techniques, et ses chercheurs
	_research = Button.new()
	_research.text = "Recherches…"
	_research.focus_mode = Control.FOCUS_NONE
	_research.add_theme_font_size_override("font_size", 13)
	_research.tooltip_text = "L'arbre des techniques : choisir ce que le village va chercher"
	_research.pressed.connect(func() -> void: research_requested.emit())
	_research.visible = false
	box.add_child(_research)
	_release = Button.new()
	_release.text = "Faire sortir les chercheurs"
	_release.focus_mode = Control.FOCUS_NONE
	_release.add_theme_font_size_override("font_size", 13)
	_release.tooltip_text = "Les chercheurs sortent tout de suite ; la recherche s'arrête sans rien perdre"
	_release.pressed.connect(func() -> void: release_researchers_requested.emit())
	_release.visible = false
	box.add_child(_release)
	# la forge (#86) : commander une arme ou une armure, faire sortir le forgeron
	for kind: String in Forge.KINDS:
		var fb := Button.new()
		fb.focus_mode = Control.FOCUS_NONE
		fb.add_theme_font_size_override("font_size", 13)
		fb.pressed.connect(func() -> void: forge_requested.emit(kind))
		fb.visible = false
		box.add_child(fb)
		_forge_buttons[kind] = fb
	_release_smith = Button.new()
	_release_smith.text = "Faire sortir le forgeron"
	_release_smith.focus_mode = Control.FOCUS_NONE
	_release_smith.add_theme_font_size_override("font_size", 13)
	_release_smith.tooltip_text = "Le forgeron sort tout de suite ; la pièce en cours attend son retour"
	_release_smith.pressed.connect(func() -> void: release_smith_requested.emit())
	_release_smith.visible = false
	box.add_child(_release_smith)
	# l'observatoire (#78) : faire sortir l'astronome
	_release_astronomer = Button.new()
	_release_astronomer.text = "Faire sortir l'astronome"
	_release_astronomer.focus_mode = Control.FOCUS_NONE
	_release_astronomer.add_theme_font_size_override("font_size", 13)
	_release_astronomer.tooltip_text = "L'astronome sort tout de suite ; plus personne n'observe le ciel"
	_release_astronomer.pressed.connect(func() -> void: release_astronomer_requested.emit())
	_release_astronomer.visible = false
	box.add_child(_release_astronomer)
	# le marché : le cours des ressources, puis un bouton par ressource à donner
	_board = PriceBoard.new()
	_board.visible = false
	box.add_child(_board)
	for res: String in Trade.GIVEN:
		var tb := Button.new()
		tb.focus_mode = Control.FOCUS_NONE
		tb.add_theme_font_size_override("font_size", 13)
		tb.pressed.connect(func() -> void: trade_requested.emit(res))
		tb.visible = false
		box.add_child(tb)
		_trade_buttons[res] = tb
	_mint = _make_deal_button(box, func() -> void: mint_requested.emit())
	for i in int(Caravan.num("ventes", 3.0) + Caravan.num("achats", 1.0)):
		var ob: Button = _make_deal_button(box, Callable())
		ob.pressed.connect(func() -> void: offer_requested.emit(str(ob.get_meta("offre", ""))))
		_offer_buttons.append(ob)
	_build_tax_row(box)
	_renew = Button.new()
	_renew.focus_mode = Control.FOCUS_NONE
	_renew.add_theme_font_size_override("font_size", 13)
	_renew.tooltip_text = "Met à la retraite tous les personnages trop vieux, et produit leurs remplaçants dans la limite des ressources"
	_renew.pressed.connect(func() -> void: renew_requested.emit())
	_renew.visible = false
	box.add_child(_renew)
	_auto = CheckBox.new()
	_auto.text = "Renouvellement automatique"
	_auto.focus_mode = Control.FOCUS_NONE
	_auto.add_theme_font_size_override("font_size", 13)
	_auto.tooltip_text = "Chaque personnage trop vieux part à la retraite et se fait remplacer, au fil de l'eau"
	_auto.toggled.connect(func(on: bool) -> void: auto_renew_toggled.emit(on))
	_auto.visible = false
	box.add_child(_auto)
	visible = false

## La Maison commune (#89) : combien de personnages trop vieux, et la case du
## renouvellement automatique.
func show_renewal(on: bool, elders: int = 0, auto: bool = false) -> void:
	var text: String = "Renouveler les anciens (%d)" % elders
	if _renew.text != text:
		_renew.text = text
	_renew.disabled = elders == 0
	if _renew.visible != on:
		_renew.visible = on
		_auto.visible = on
		reset_size()
	if _auto.button_pressed != auto:
		_auto.set_pressed_no_signal(auto)

func _make_label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	return label

## Affiche la fiche de ce bâtiment (ou cache le panneau). builders : le
## nombre d'humains qui bâtissent ce chantier. rework_best : la qualité de
## fondations que donneraient les meilleurs artisans du village (-1 : aucun
## artisan) ; le bouton de reprise est grisé s'ils ne feraient pas mieux (#114).
## carers : nombre d'humains qui l'entretiennent ou le réparent en ce moment.
func show_building(b: Building, builders: int = 0, rework_best: float = 2.0, carers: int = 0) -> void:
	building = b
	visible = b != null and is_instance_valid(b)
	if not visible:
		return
	var site: bool = not b.built and not b.is_ruined()
	_set_title(("Chantier : " + b.the_name()) if site else b.display_name() + (" : krach !" if b is Market and b.is_own() and (b as Market).is_open() and Trade.crash else ""))
	# un bâtiment d'un autre camp (#80) : son camp, ce qu'il forme ; ni
	# entretien, ni fondations, ni boutons
	var own: bool = b.is_own()
	_show_row("camp", not own)
	_set_value("camp", Factions.name_of(b.faction))
	_show_row("forme", not own and foe_forms != "" and not b.is_ruined())
	_set_value("forme", foe_forms)
	_show_row("sortie", not own and foe_next != "" and not b.is_ruined())
	_set_value("sortie", foe_next)
	_set_value("pv", "%d / %d" % [ceili(b.health.hp), roundi(b.health.max_hp)])
	# le matériau (#70) : pas pour la Maison commune, qui n'est pas construit
	# le marchand est là (#87) : ses affaires prennent la place de l'état du
	# bâtiment, pour que la fiche tienne dans l'écran
	var busy_market: bool = b is Market and own and caravan != null and caravan.is_trading()
	_show_row("materiau", b.type_id != "town_center" and own and not busy_market)
	_set_value("materiau", b.build_material)
	var state: String = DamageStates.label(b.damage_state)
	if site:
		state = Building.STAGE_LABELS[b.stage()]
	_show_row("etat", not busy_market)
	_set_value("etat", state)
	_show_row("avancement", site)
	_show_row("batisseurs", site)
	if site:
		_set_value("avancement", "%d %%" % floori(b.progress() * 100.0))
		_set_value("batisseurs", str(builders) if builders > 0 else "aucun")
	var standing: bool = b.built and not b.is_ruined() and own
	_show_row("fondations", standing and not busy_market)
	var found: String = foundation_word(b.foundation_quality)
	if b.reinforced:
		found += ", renforcées"
	if b.is_reworking():
		found += " (%s : %d %%)" % ["renfort" if b.is_reinforcing() else "reprise",
			floori(b.rework_done / b.rework_needed * 100.0)]
	_set_value("fondations", found)
	(_values["fondations"] as Label).tooltip_text = foundation_tip(b.foundation_quality)
	# usure (#55) : l'entretien, et ce qu'il fait aux dégâts reçus
	_show_row("entretien", standing)
	_set_value("entretien", "%d %%" % ceili(b.upkeep * 100.0 - 0.0001))
	_show_row("coefficient", standing and not busy_market)
	_set_value("coefficient", "×%s" % SelectionPanel._decimal(b.destruction_coefficient(), 1))
	# l'entretien (#155) : proposé dès qu'il manque 1 %, avec son prix
	var maintain_on: bool = standing and b.needs_upkeep()
	if maintain_on:
		var busy: bool = carers > 0
		var text: String = "Entretien en cours" if busy \
			else "Entretenir (%s)" % Costs.text(_rounded_up(b.upkeep_cost_per_unit(), 1.0 - b.upkeep))
		if _maintain.text != text:
			_maintain.text = text
			reset_size()
		_maintain.tooltip_text = "Le plus proche des humains libres y va, un artisan d'abord ; les matériaux sont payés au fur et à mesure"
		if _maintain.disabled != busy:
			_maintain.disabled = busy
	if _maintain.visible != maintain_on:
		_maintain.visible = maintain_on
		reset_size()
	var rework_on: bool = standing and b.foundation_quality < 0.999 and not b.is_reworking()
	if rework_on:
		var text: String = "Reprendre les fondations (%s)" % Costs.text(Upkeep.rework_cost(b.get_cost()))
		var tip: String = "Un artisan remonte les fondations à sa propre qualité"
		var useless: bool = false
		if rework_best < 0.0:
			# sans artisan, rien à proposer (#174) : un débutant croirait le bâtiment abîmé
			rework_on = false
		elif rework_best <= b.foundation_quality + Upkeep.REWORK_MIN_GAIN:
			text = "Fondations au niveau de vos artisans"
			tip = "Vos artisans ne feraient pas mieux que %d %% : rien à reprendre" % roundi(b.foundation_quality * 100.0)
			useless = true
		if _rework.text != text:
			_rework.text = text
			reset_size()
		_rework.tooltip_text = tip
		if _rework.disabled != useless:
			_rework.disabled = useless
	if _rework.visible != rework_on:
		_rework.visible = rework_on
		reset_size()
	# le renfort contre les séismes (#74) : avec un artisan, une seule fois
	var reinforce_on: bool = quakes and standing and not b.reinforced and not b.is_reworking() and rework_best >= 0.0
	if reinforce_on:
		var text: String = "Renforcer contre les séismes (%s)" % Costs.text(Building.reinforce_cost(b.get_cost()))
		if _reinforce.text != text:
			_reinforce.text = text
			reset_size()
	if _reinforce.visible != reinforce_on:
		_reinforce.visible = reinforce_on
		reset_size()
	# la ferme : le limon d'un tsunami (#285), son bonus et le temps qu'il reste
	var farm := b as Farm
	var silted: bool = farm != null and farm.is_silted() and own
	_show_row("limon", silted)
	if silted:
		var left: int = ceili(farm.silt_left)
		_set_value("limon", "+%d %%, encore %d:%02d" % [roundi(Farm.silt_bonus() * 100.0), left / 60, left % 60])
		(_values["limon"] as Label).tooltip_text = "Le tsunami a enrichi la terre : la moisson donne plus, sans vider le champ plus vite"
	# l'hôpital (#119) : ses patients et ses places
	var hospital := b as Hospital
	var open: bool = hospital != null and hospital.is_open()
	_show_row("patients", open)
	if open:
		_set_value("patients", "%d / %d" % [hospital.patients.size(), hospital.capacity()])
	var discharge_on: bool = open and not hospital.patients.is_empty()
	if _discharge.visible != discharge_on:
		_discharge.visible = discharge_on
		reset_size()
	# la bibliothèque (#85) : ses chercheurs, la recherche en cours
	var library := b as Library
	var lib_open: bool = library != null and library.is_open() and own
	_show_row("chercheurs", lib_open)
	_show_row("recherche", lib_open)
	if lib_open:
		_set_value("chercheurs", "%d / %d" % [library.researchers.size(), library.capacity()])
		_set_value("recherche", "aucune" if Techniques.current == "" \
			else "%s (%d %%)" % [Techniques.display_name(Techniques.current), floori(Techniques.ratio() * 100.0)])
	if _research.visible != lib_open:
		_research.visible = lib_open
		reset_size()
	var release_on: bool = lib_open and not library.researchers.is_empty()
	if _release.visible != release_on:
		_release.visible = release_on
		reset_size()
	# la forge (#86) : le forgeron, la pièce en cours, ce qui attend son porteur
	var forge := b as Forge
	var forge_open: bool = forge != null and forge.is_open() and own
	_show_row("forgeron", forge_open)
	_show_row("en_forge", forge_open)
	_show_row("reserve", forge_open)
	if forge_open:
		_set_value("forgeron", "%d / %d" % [forge.workers.size(), forge.capacity()] if not forge.workers.is_empty() else "aucun")
		var queue: String = "rien"
		if not forge.orders.is_empty():
			queue = "%s (%d %%)" % [Forge.NAMES[forge.orders[0]], floori(forge.ratio() * 100.0)]
			if forge.orders.size() > 1:
				queue += ", +%d" % (forge.orders.size() - 1)
		_set_value("en_forge", queue)
		_set_value("reserve", forge.stock_text())
	for kind: String in Forge.KINDS:
		var fb: Button = _forge_buttons[kind]
		if forge_open:
			var cost: Dictionary = Forge.item_cost(kind)
			var text: String = "Forger une %s (%s)" % [Forge.NAMES[kind], Costs.text(cost)]
			if fb.text != text:
				fb.text = text
				reset_size()
			var ok: bool = affordable.call(cost)
			fb.disabled = not ok
			fb.tooltip_text = ("Une %s en métal céleste : %s %d %% pour un soldat, un archer ou un chevalier" % [Forge.NAMES[kind],
				"attaque" if kind == "arme" else "défense", roundi((Forge.bonus(kind) - 1.0) * 100.0)]) if ok \
				else "Pas assez de ressources : %s" % Costs.text(cost)
		if fb.visible != forge_open:
			fb.visible = forge_open
			reset_size()
	var smith_on: bool = forge_open and not forge.workers.is_empty()
	if _release_smith.visible != smith_on:
		_release_smith.visible = smith_on
		reset_size()
	# l'observatoire (#78) : l'astronome, la prochaine apocalypse annoncée
	var observatory := b as Observatory
	var sky_open: bool = observatory != null and observatory.is_open() and own
	_show_row("astronome", sky_open)
	_show_row("ciel", sky_open)
	if sky_open:
		var who: Human = observatory.astronomer()
		_set_value("astronome", who.get_display_name() if who != null else "aucun")
		_set_value("ciel", sky_text.call() if sky_text.is_valid() else "")
	var watcher_on: bool = sky_open and observatory.is_watching()
	if _release_astronomer.visible != watcher_on:
		_release_astronomer.visible = watcher_on
		reset_size()
	# un bâtiment de la rive (#223) : ses bateaux, la nourriture apportée
	var port := b as Port
	var port_open: bool = port != null and port.is_open() and own
	_show_row("bateaux", port_open)
	_show_row("apporte", port_open and port.accepts(ResourceNode.Type.FOOD))
	if port_open:
		_set_value("bateaux", str(port.boats().size()))
		_set_value("apporte", str(port.brought))
	# le marché : le cours des ressources, et ce qu'on donne pour un lot
	var market := b as Market
	var market_open: bool = market != null and market.is_open() and own
	if _board.visible != market_open:
		_board.visible = market_open
		reset_size()
	if market_open:
		_board.refresh()
	for res: String in Trade.GIVEN:
		var tb: Button = _trade_buttons[res]
		if market_open:
			var cost: Dictionary = Trade.price(res)
			var text: String = "%s contre %d or" % [Costs.text(cost), Trade.lot()]
			if tb.text != text:
				tb.text = text
				reset_size()
			var ok: bool = affordable.call(cost)
			tb.disabled = not ok
			tb.tooltip_text = ("Chaque achat fait monter l'or de %d %% ; ce que vous donnez baisse, sauf s'il vous en reste peu. Tout revient avec le temps" % roundi(Trade.rise() * 100.0)) if ok \
				else "Pas assez de ressources : %s" % Costs.text(cost)
		if tb.visible != market_open:
			tb.visible = market_open
			reset_size()
	_show_commerce(market_open)
	_show_row("file", b.get_queue_size() > 0)
	_set_value("file", str(b.get_queue_size()))
	if _cancel.visible != site:
		_cancel.visible = site
		reset_size()

func _make_deal_button(box: Container, on_press: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 13)
	if on_press.is_valid():
		b.pressed.connect(on_press)
	b.visible = false
	box.add_child(b)
	return b

## La monnaie et le marchand de passage (#87), dans la fiche du marché.
func _show_commerce(market_open: bool) -> void:
	var known: bool = market_open and caravan != null and Techniques.is_known(Caravan.TECHNIQUE)
	_show_row("marchand", known)
	if known:
		_set_value("marchand", caravan.status())
	_set_deal(_mint, known, "Frapper %d pièces (%s)" % [Caravan.mint_coins(), Costs.text(Caravan.mint_cost())],
		Caravan.mint_cost(), "Les pièces vont au trésor du village : elles paient le marchand de passage")
	_show_taxes(known)
	var open: Array[String] = []
	if known:
		open.assign(caravan.offers.filter(caravan.has_offer))
	for i in _offer_buttons.size():
		var id: String = open[i] if i < open.size() else ""
		_offer_buttons[i].set_meta("offre", id)
		if id == "":
			_set_deal(_offer_buttons[i], false)
		else:
			_set_deal(_offer_buttons[i], true, Caravan.text(id), Caravan.price(id),
				str(Caravan.value(id, "aide", "Une seule fois par passage")))

func _set_deal(b: Button, on: bool, text: String = "", cost: Dictionary = {}, hint: String = "") -> void:
	if on:
		if b.text != text:
			b.text = text
			reset_size()
		var ok: bool = affordable.call(cost)
		b.disabled = not ok
		b.tooltip_text = hint if ok else "Pas assez de ressources : %s" % Costs.text(cost)
	if b.visible != on:
		b.visible = on
		reset_size()

## « −  Impôts : 10 %  + » : deux boutons assez larges pour le doigt.
func _build_tax_row(box: Container) -> void:
	_tax_row = HBoxContainer.new()
	_tax_row.add_theme_constant_override("separation", 8)
	_tax_row.visible = false
	box.add_child(_tax_row)
	_tax_less = _make_deal_button(_tax_row, func() -> void: tax_requested.emit(Taxes.rate - Taxes.step()))
	_tax_label = _make_label("", VALUE_COLOR)
	_tax_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tax_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tax_label.mouse_filter = Control.MOUSE_FILTER_PASS
	_tax_row.add_child(_tax_label)
	_tax_more = _make_deal_button(_tax_row, func() -> void: tax_requested.emit(Taxes.rate + Taxes.step()))
	for b: Button in [_tax_less, _tax_more]:
		b.text = "−" if b == _tax_less else "+"
		b.tooltip_text = "Baisser les impôts" if b == _tax_less else "Monter les impôts"
		b.custom_minimum_size.x = 48.0
		b.visible = true

func _show_taxes(on: bool) -> void:
	if _tax_row.visible != on:
		_tax_row.visible = on
		reset_size()
	if not on:
		return
	var text: String = "Impôts : %d %%" % Taxes.rate
	if _tax_label.text != text:
		_tax_label.text = text
	_tax_label.tooltip_text = "Une part de chaque échange va au trésor : %s depuis le début. Au-dessus de %d %%, le village est mécontent ; en dessous, il est plus content." % [
		Costs.text({"pieces": Taxes.total}) if Taxes.total > 0 else "rien", Taxes.normal()]
	_tax_less.disabled = Taxes.rate <= 0
	_tax_more.disabled = Taxes.rate >= Taxes.most()

func get_price_board() -> PriceBoard:
	return _board

func get_tax_text() -> String:
	return _tax_label.text if _tax_row.visible else ""

func get_tax_button(more: bool) -> Button:
	return _tax_more if more else _tax_less

func get_mint_button() -> Button:
	return _mint

func get_offer_button(id: String) -> Button:
	for b: Button in _offer_buttons:
		if b.visible and b.get_meta("offre", "") == id:
			return b
	return null

func _set_title(text: String) -> void:
	if _title.text != text:
		_title.text = text
		reset_size()

## Les fondations en mots (#174) : « simples » (bâties par des villageois),
## « solides » à partir de SOLID_FOUNDATION ; le pourcentage est dans
## l'infobulle.
const SOLID_FOUNDATION: float = 0.5

static func foundation_word(quality: float) -> String:
	return "solides" if quality >= SOLID_FOUNDATION - 0.0001 else "simples"

static func foundation_tip(quality: float) -> String:
	var tip: String = "Fondations à %d %%" % roundi(quality * 100.0)
	if quality < SOLID_FOUNDATION - 0.0001:
		tip += " : bâties par des villageois. Un artisan peut les reprendre pour les rendre plus solides."
	else:
		tip += " : le bâtiment résiste mieux aux dégâts."
	return tip

func _show_row(key: String, on: bool) -> void:
	if (_labels[key] as Label).visible != on:
		(_labels[key] as Label).visible = on
		(_values[key] as Label).visible = on
		reset_size()

func _set_value(key: String, text: String) -> void:
	var label: Label = _values[key]
	if label.text != text:
		label.text = text

func get_value_text(key: String) -> String:
	var label: Label = _values[key]
	return label.text if label.visible else ""

func get_title() -> String:
	return _title.text

func get_cancel_button() -> Button:
	return _cancel

func get_maintain_button() -> Button:
	return _maintain

## Le prix de ce qui manque (part de 0 à 1 du prix complet), arrondi à
## l'unité supérieure pour l'afficher.
static func _rounded_up(cost: Dictionary, part: float) -> Dictionary:
	var out: Dictionary = {}
	for res: String in cost:
		out[res] = maxi(1, ceili(float(cost[res]) * part - 0.0001))
	return out

func get_rework_button() -> Button:
	return _rework

func get_research_button() -> Button:
	return _research

func get_release_button() -> Button:
	return _release

func get_forge_button(kind: String) -> Button:
	return _forge_buttons.get(kind, null)

func get_trade_button(res: String) -> Button:
	return _trade_buttons.get(res, null)

func get_release_smith_button() -> Button:
	return _release_smith

func get_release_astronomer_button() -> Button:
	return _release_astronomer
