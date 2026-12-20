extends Control

## Écran titre : « Jouer », l'encyclopédie (#84) et les réglages du
## joueur : narration (#82), bulles des personnages (#83), climat de la
## carte (#72), graine de la carte (#132), difficulté du mode Survie (#79)
## et, avant « Jouer », le choix du mode : Survie, Conquête (#80), Village
## paisible (#145) ou Cataclysme (les cataclysmes à la demande).
## Sous « Jouer », « Apprendre à jouer » : le tutoriel (#149).
## Derrière le menu, une carte vivante survolée par une caméra de drone
## (`TitleBackdrop`), voilée ; le menu suit la charte graphique (`Charte`).

@onready var _play_button: Button = $CenterContainer/VBoxContainer/PlayButton

var _settings_button: Button
var _settings_panel: PanelContainer
var _narration_choice: OptionButton
var _bubbles_choice: OptionButton
var _music_choice: OptionButton
var _sfx_choice: OptionButton
## La musique de l'écran titre : le thème du village, sans la basse.
var music: Music = null
var _icons_choice: OptionButton
var _edge_choice: OptionButton
var _ui_choice: OptionButton
var _colors_choice: OptionButton
var _climate_choice: OptionButton
var _difficulty_choice: OptionButton
var _apocalypse_choice: OptionButton
## Le choix du mode (#145), avant « Jouer » : un bouton par mode, et une
## phrase qui explique celui qui est choisi.
var mode_buttons: Dictionary = {}
var mode_help: Label
var _seed_edit: LineEdit
var _encyclopedia_button: Button
var _encyclopedia: EncyclopediaPanel

const NARRATION_HELP: String = "Complète : le narrateur raconte tout.\nRéduite : seulement les premières fois et les grands événements.\nCoupée : il se tait. La chronique garde tout, quel que soit le choix."
const SETTINGS_WIDTH: float = 680.0
const COLORS_HELP: String = "« Vives » avive un peu les couleurs passées du monde, sans toucher aux pastels ; « D'origine » montre les dessins tels quels, et soulage un ordinateur qui peine."
const UI_HELP: String = "La taille des textes et des panneaux sur un grand écran. « Moyenne » garde l'écran de 1280 × 720 tel quel et montre plus de carte sur un écran Full HD ou 2K ; « Grande » agrandit tout comme l'écran."
const EDGE_HELP: String = "Sur ordinateur, la souris posée contre un bord de l'écran fait glisser la caméra de ce côté. Les flèches, ZQSD et le bouton du milieu marchent toujours."
const ICONS_HELP: String = "Une petite icône au-dessus de chaque villageois dit ce qu'il fait, en montrant ce qu'il vise : planches, pierres, or, baies, blé, gibier, chantier, réparation, combat, repos."
const CLIMATE_HELP: String = "Un seul climat par carte : il décide des saisons, de la météo et du froid.\nTempéré : printemps, été, automne et hiver, de 3 mois chacun. Les autres climats arrivent bientôt."
const SEED_HELP: String = "Une même graine donne toujours la même carte. Vide : une carte au hasard.\nLa graine de la partie s'affiche dans son menu, avec « Rejouer cette carte »."
const DIFFICULTY_HELP: String = "Survie et Conquête : le nombre et la force des pillards.\nSurvie, Facile : 5 vagues, la première après 10 minutes ; Normale : 10 vagues ; Difficile : 10 vagues plus tôt et plus fortes.\nConquête : plus de gardes au camp ennemi, des attaques plus tôt et plus fortes."
const APOCALYPSE_HELP: String = "Séismes et autres catastrophes, en Survie, en Conquête et en Village paisible (en mode Cataclysme, on les déclenche soi-même).\nRares : une toutes les 40 à 60 minutes ; normales : 25 à 40 ; fréquentes : 12 à 20. Jamais avant 20 minutes de jeu."
const SOUND_HELP: String = "Musique et bruitages en 8 bits, fabriqués par le jeu. La musique suit la partie : le jour, la nuit, l'alerte, le combat, la victoire. Les bruitages s'entendent près de ce que l'on regarde."
const BUBBLES_HELP: String = "Toutes : les personnages disent ce qu'ils ressentent et répondent aux ordres.\nImportantes : douleur, peur, deuil, et leur réponse quand on clique sur eux.\nAucune : ils se taisent."

var backdrop: TitleBackdrop = null

func _ready() -> void:
	set_process_input(true)
	Settings.ensure_loaded()
	# la taille de l'interface suit la taille de l'écran (écrans 2K)
	UiScale.apply(get_tree())
	_build_backdrop()
	# le thème du village (le navigateur attend un premier clic pour jouer du son)
	music = Music.new()
	music.name = "Musique"
	add_child(music)
	music.play("titre")
	_play_button.pressed.connect(_on_play_pressed)
	_build_mode_choice()
	_settings_button = Button.new()
	_settings_button.text = "Réglages"
	_settings_button.custom_minimum_size = Vector2(140, 40)
	Charte.style_button(_settings_button, Charte.Kind.QUIET)
	_settings_button.pressed.connect(func() -> void: _settings_panel.visible = not _settings_panel.visible)
	$CenterContainer/VBoxContainer.add_child(_settings_button)
	_build_settings_panel()
	# encyclopédie (#84) : lisible en entier dès le début
	_encyclopedia = EncyclopediaPanel.new()
	add_child(_encyclopedia)
	_encyclopedia.place(get_viewport().get_visible_rect().size)
	_encyclopedia_button = Button.new()
	_encyclopedia_button.text = "Encyclopédie"
	_encyclopedia_button.custom_minimum_size = Vector2(140, 40)
	Charte.style_button(_encyclopedia_button, Charte.Kind.QUIET)
	_encyclopedia_button.pressed.connect(func() -> void:
		_settings_panel.visible = false
		_encyclopedia.open("", false))
	$CenterContainer/VBoxContainer.add_child(_encyclopedia_button)
	$CenterContainer/VBoxContainer.move_child(_encyclopedia_button, _settings_button.get_index())
	_build_tutorial_button()
	_build_continue()
	_dress_title()

## La carte vivante derrière le menu, et le voile prune avant qu'elle arrive.
func _build_backdrop() -> void:
	($Background as ColorRect).color = Charte.VOILE
	backdrop = TitleBackdrop.new()
	backdrop.name = "Vitrine"
	add_child(backdrop)
	move_child(backdrop, $Background.get_index() + 1)
	# un voile plus dense à gauche, sous le menu : le texte se lit sur
	# n'importe quel décor, la carte se voit à droite
	scrim = TextureRect.new()
	scrim.name = "Voile"
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	var grad := Gradient.new()
	grad.set_color(0, Color(Charte.VOILE, 0.9))
	grad.set_color(1, Color(Charte.VOILE, 0.0))
	grad.add_point(0.66, Color(Charte.VOILE, 0.84))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 256
	tex.height = 4
	scrim.texture = tex
	add_child(scrim)
	move_child(scrim, backdrop.get_index() + 1)
	resized.connect(_layout_menu)
	_layout_menu()

var scrim: TextureRect = null
## Au-delà de cette largeur, le menu passe à gauche et laisse voir la carte.
const MENU_SIDE_MIN_WIDTH: float = 900.0
const MENU_SIDE_WIDTH: float = 520.0

## Le menu à gauche sur un écran large, au centre sinon (téléphone).
func _layout_menu() -> void:
	var center: Control = $CenterContainer
	var side: bool = size.x >= MENU_SIDE_MIN_WIDTH
	center.anchor_right = 0.0 if side else 1.0
	center.offset_left = 32.0 if side else 0.0
	center.offset_right = 32.0 + MENU_SIDE_WIDTH if side else 0.0
	if scrim != null:
		scrim.anchor_right = 0.0 if side else 1.0
		scrim.offset_right = (MENU_SIDE_WIDTH + 240.0) if side else 0.0
		(scrim.texture as GradientTexture2D).gradient.set_color(1, Color(Charte.VOILE, 0.0 if side else 0.6))

## Le nom du jeu, le sous-titre et les textes du menu, selon la charte.
func _dress_title() -> void:
	var vbox: VBoxContainer = $CenterContainer/VBoxContainer
	vbox.add_theme_constant_override("separation", 14)
	Charte.style_game_title($CenterContainer/VBoxContainer/Title as Label)
	Charte.style_on_map($CenterContainer/VBoxContainer/Subtitle as Label, Charte.SIZE_SUBTITLE, Charte.OR_CLAIR)
	var info := $CenterContainer/VBoxContainer/Info as Label
	Charte.style_on_map(info, Charte.SIZE_SMALL, Charte.CREME)

	# un filet d'or sous le nom du jeu
	var rule := TextureRect.new()
	rule.name = "Filet"
	rule.texture = _rule_texture()
	rule.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	rule.custom_minimum_size = Vector2(0, 14)
	vbox.add_child(rule)
	vbox.move_child(rule, ($CenterContainer/VBoxContainer/Subtitle as Label).get_index())
	# de l'air entre le titre et les boutons
	var gap := Control.new()
	gap.name = "Respiration"
	gap.custom_minimum_size = Vector2(0, 10)
	vbox.add_child(gap)
	vbox.move_child(gap, info.get_index() + 1)
	Charte.style_on_map(mode_help, Charte.SIZE_SMALL + 1)
	Charte.style_on_map(save_info, Charte.SIZE_SMALL + 1)
	Charte.style_on_map(tutorial_offer, Charte.SIZE_TEXT, Charte.OR_CLAIR)
	_settings_panel.theme = Charte.panel_theme()
	if confirm_dialog != null:
		confirm_dialog.theme = Charte.panel_theme()

## Le filet : un trait d'or qui s'efface aux deux bouts, un losange au milieu.
func _rule_texture() -> Texture2D:
	var w: int = 360
	var h: int = 14
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var mid: int = h / 2
	for x in w:
		var d: float = absf(float(x) - w * 0.5) / (w * 0.5)
		var a: float = clampf(1.0 - d, 0.0, 1.0)
		img.set_pixel(x, mid, Color(Charte.OR, a))
		img.set_pixel(x, mid + 1, Color(Charte.PRUNE, a * 0.6))
	for y in h:
		var half: int = mid - absi(y - mid)
		for x in range(w / 2 - half, w / 2 + half + 1):
			img.set_pixel(x, y, Charte.OR if absi(x - w / 2) + absi(y - mid) < mid - 1 else Charte.PRUNE)
	return ImageTexture.create_from_image(img)

func _build_mode_choice() -> void:
	var vbox: VBoxContainer = $CenterContainer/VBoxContainer
	# deux par ligne : quatre de front débordent du menu (mode Cataclysme)
	var row := GridContainer.new()
	row.columns = 2
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 8)
	var group := ButtonGroup.new()
	for id: String in GameModes.ids():
		var b := Button.new()
		b.text = GameModes.name_of(id)
		b.toggle_mode = true
		b.button_group = group
		b.custom_minimum_size = Vector2(200, 40)
		# le mode choisi : or plein, bien visible (recette du sprint 16)
		Charte.style_toggle(b)
		b.button_pressed = Settings.mode == id
		b.pressed.connect(_choose_mode.bind(id))
		row.add_child(b)
		mode_buttons[id] = b
	vbox.add_child(row)
	vbox.move_child(row, _play_button.get_index())
	mode_help = Label.new()
	mode_help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mode_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mode_help.custom_minimum_size.x = 460.0
	mode_help.add_theme_font_size_override("font_size", 15)

	vbox.add_child(mode_help)
	vbox.move_child(mode_help, _play_button.get_index())
	_choose_mode(Settings.mode)

func _choose_mode(id: String) -> void:
	Settings.set_mode(id)
	for k: String in mode_buttons:
		(mode_buttons[k] as Button).set_pressed_no_signal(k == Settings.mode)
	mode_help.text = Encyclopedia.french_spacing(GameModes.phrase_of(Settings.mode))

## « Apprendre à jouer » (#149), sous « Jouer ». Au premier lancement, une
## phrase le propose et le bouton est encadré d'or.
var tutorial_button: Button
var tutorial_offer: Label
const TUTORIAL_OFFER: String = "Première partie ? « Apprendre à jouer » vous guide en six étapes, en moins de dix minutes."

func _build_tutorial_button() -> void:
	var vbox: VBoxContainer = $CenterContainer/VBoxContainer
	tutorial_button = Button.new()
	tutorial_button.text = "Apprendre à jouer"
	tutorial_button.custom_minimum_size = Vector2(170, 40)
	tutorial_button.pressed.connect(_on_tutorial_pressed)
	# sous « Jouer », une seule rangée : Apprendre à jouer, Encyclopédie,
	# Réglages (l'écran titre tient dans 720 pixels de haut, recette du sprint 17)
	var row := HBoxContainer.new()
	row.name = "Secondaires"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	vbox.add_child(row)
	vbox.move_child(row, _play_button.get_index() + 1)
	row.add_child(tutorial_button)
	for b: Button in [_encyclopedia_button, _settings_button]:
		b.reparent(row)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tutorial_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tutorial_offer = Label.new()
	tutorial_offer.text = Encyclopedia.french_spacing(TUTORIAL_OFFER)
	tutorial_offer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# sur deux lignes : d'un trait, la phrase élargissait tout le menu, qui
	# débordait à gauche au tout premier lancement (recette en ligne du 20/12)
	tutorial_offer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tutorial_offer.custom_minimum_size.x = 460.0
	tutorial_offer.add_theme_font_size_override("font_size", 16)
	tutorial_offer.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	vbox.add_child(tutorial_offer)
	vbox.move_child(tutorial_offer, row.get_index())
	tutorial_offer.visible = not Settings.tutorial_offered
	# le bouton à presser est doré, l'autre cerclé d'or (#178) : « Jouer »
	# d'habitude, « Apprendre à jouer » au tout premier lancement
	var first: bool = not Settings.tutorial_offered
	_style_main(tutorial_button if first else _play_button, true)
	_style_main(_play_button if first else tutorial_button, false)
	if first:
		# proposé une fois : au lancement suivant, « Jouer » repasse devant
		Settings.tutorial_offered = true
		Settings.save()

## Doré plein (le bouton à presser) ou cerclé d'or (#178).

## Charte : or plein (MAIN) ou crème (NORMAL).
func _style_main(b: Button, filled: bool) -> void:
	var size: int = Charte.SIZE_MAIN_BUTTON if b == _play_button else Charte.SIZE_BUTTON
	Charte.style_button(b, Charte.Kind.MAIN if filled else Charte.Kind.NORMAL, size)
	b.set_meta("principal", filled)

func _on_tutorial_pressed() -> void:
	_confirm_new_game(func() -> void:
		Settings.tutorial_requested = true
		get_tree().change_scene_to_file("res://scenes/game/game.tscn"))

func _on_play_pressed() -> void:
	_confirm_new_game(func() -> void: get_tree().change_scene_to_file("res://scenes/game/game.tscn"))

# -------------------------------------------------------------------------------
# Reprendre une partie (#152)
# -------------------------------------------------------------------------------
## « Continuer », au-dessus du choix du mode, quand une partie est enregistrée ;
## dessous, ce qu'elle est (« Survie · Mois 2 · An 1 · 7 habitants »).
var continue_button: Button
var save_info: Label
## « Jouer » avec une partie enregistrée : on demande avant de l'écraser.
var confirm_dialog: ConfirmationDialog
var _confirmed_action: Callable = Callable()
## La largeur du texte de la confirmation « Nouvelle partie », en pixels.
const CONFIRM_TEXT_WIDTH: float = 480.0
const OLD_SAVE_TEXT: String = "La partie enregistrée vient d'une ancienne version du jeu : elle ne peut pas être reprise. La prochaine partie la remplacera."

func _build_continue() -> void:
	var vbox: VBoxContainer = $CenterContainer/VBoxContainer
	continue_button = Button.new()
	continue_button.text = "Continuer"
	continue_button.custom_minimum_size = Vector2(240, 56)
	Charte.style_button(continue_button, Charte.Kind.MAIN, Charte.SIZE_MAIN_BUTTON)
	continue_button.pressed.connect(_on_continue_pressed)
	vbox.add_child(continue_button)
	save_info = Label.new()
	save_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	save_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	save_info.custom_minimum_size.x = 460.0
	save_info.add_theme_font_size_override("font_size", 15)

	vbox.add_child(save_info)
	# au-dessus du choix du mode : reprendre passe avant
	var first: int = mode_buttons.values()[0].get_parent().get_index() if not mode_buttons.is_empty() else _play_button.get_index()
	vbox.move_child(continue_button, first)
	vbox.move_child(save_info, first + 1)
	confirm_dialog = ConfirmationDialog.new()
	confirm_dialog.title = "Nouvelle partie"
	confirm_dialog.ok_button_text = "Nouvelle partie"
	confirm_dialog.cancel_button_text = "Annuler"
	confirm_dialog.dialog_autowrap = true
	# largeur de lecture fixe : sans elle, la fenêtre prend la hauteur du
	# texte replié sur une colonne étroite et garde un grand vide (#188)
	confirm_dialog.get_label().custom_minimum_size.x = CONFIRM_TEXT_WIDTH
	confirm_dialog.confirmed.connect(func() -> void:
		SaveGame.delete()
		if _confirmed_action.is_valid():
			_confirmed_action.call())
	add_child(confirm_dialog)
	refresh_save()

## Montre « Continuer » s'il y a une partie à reprendre, ou dit pourquoi une
## ancienne ne peut pas l'être.
func refresh_save() -> void:
	var st: String = SaveGame.status()
	continue_button.visible = st == "ok"
	save_info.visible = st != "aucune"
	# deux lignes de plus : on resserre pour tenir dans un écran de 720 px
	$CenterContainer/VBoxContainer.add_theme_constant_override("separation", 10 if save_info.visible else 16)
	if st == "ok":
		save_info.text = Encyclopedia.french_spacing("Partie en cours : " + SaveGame.summary(SaveGame.read()))
		save_info.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))
	elif st == "ancienne":
		save_info.text = Encyclopedia.french_spacing(OLD_SAVE_TEXT)
		save_info.add_theme_color_override("font_color", Color(1.0, 0.75, 0.45))

func _on_continue_pressed() -> void:
	var data: Dictionary = SaveGame.read()
	if int(data.get("version", 0)) != SaveGame.VERSION:
		refresh_save()
		return
	SaveGame.pending = data
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")

## Une nouvelle partie : tout de suite s'il n'y a rien à perdre, sinon
## après confirmation (la partie enregistrée est alors effacée).
func _confirm_new_game(action: Callable) -> void:
	if not SaveGame.exists():
		action.call()
		return
	_confirmed_action = action
	confirm_dialog.dialog_text = Encyclopedia.french_spacing("Une partie est en cours (%s). Une nouvelle partie la remplacera : elle ne pourra plus être reprise." % SaveGame.summary(SaveGame.read()))
	_popup_confirm()

## Ouvre la confirmation au centre, à la taille de son texte.
func _popup_confirm() -> void:
	confirm_dialog.popup_centered()
	# la fenêtre se mesure avant que le texte ne soit replié à sa vraie
	# largeur : on la rajuste à son contenu, puis on la recentre (#188)
	confirm_dialog.reset_size()
	confirm_dialog.move_to_center()

## Les aides des Réglages : prune adouci, bien lisible sur le crème.
const HELP_COLOR: Color = Charte.PRUNE_MOYEN

func _build_settings_panel() -> void:
	_settings_panel = PanelContainer.new()
	_settings_panel.visible = false
	# parchemin crème plein : le titre du jeu ne transparaît plus, et les
	# textes prune du thème se lisent bien (contraste)
	var style: StyleBoxFlat = Charte.panel_box()
	style.bg_color = Charte.CREME
	style.set_content_margin_all(16.0)
	_settings_panel.add_theme_stylebox_override("panel", style)
	# la liste défile si l'écran est trop bas ; les aides passent à la ligne
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_settings_panel.add_child(scroll)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	var title := Label.new()
	title.text = "Réglages"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Charte.BOIS_SOMBRE)
	box.add_child(title)
	_narration_choice = _add_choice(box, "Narration", Settings.NARRATION_LABELS, int(Settings.narration), NARRATION_HELP)
	_narration_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_narration(i as Settings.Narration))
	_bubbles_choice = _add_choice(box, "Bulles", Settings.BUBBLES_LABELS, int(Settings.bubbles), BUBBLES_HELP)
	_bubbles_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_bubbles(i as Settings.BubbleMode))
	# musique et bruitages (8 bits) : un volume chacun
	_music_choice = _add_choice(box, "Musique", Settings.SOUND_LABELS, Settings.music_level, "")
	_music_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_music_level(i)
		Music.apply_volumes())
	_sfx_choice = _add_choice(box, "Bruitages", Settings.SFX_LABELS, Settings.sfx_level, SOUND_HELP)
	_sfx_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_sfx_level(i)
		Music.apply_volumes())
	# icônes d'action au-dessus des villageois (#151)
	_icons_choice = _add_choice(box, "Icônes", ["Affichées", "Cachées"] as Array[String], 0 if Settings.action_icons else 1, ICONS_HELP)
	_icons_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_action_icons(i == 0))
	# la taille de l'interface (écrans 2K et plus)
	_ui_choice = _add_choice(box, "Interface", UiScale.LABELS, Settings.ui_size, UI_HELP)
	_ui_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_ui_size(i)
		UiScale.apply(get_tree()))
	# les couleurs du monde : vives (par défaut) ou d'origine
	_colors_choice = _add_choice(box, "Couleurs", ["Vives", "D'origine"] as Array[String], 0 if Settings.vivid_colors else 1, COLORS_HELP)
	_colors_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_vivid_colors(i == 0))
	# la souris contre un bord de l'écran fait glisser la caméra
	_edge_choice = _add_choice(box, "Bords de l'écran", ["Font défiler", "Inactifs"] as Array[String], 0 if Settings.edge_scroll else 1, EDGE_HELP)
	_edge_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_edge_scroll(i == 0))
	# difficulté du mode Survie (#79)
	var diffs: Array[String] = Waves.difficulties()
	var diff_labels: Array[String] = []
	for d: String in diffs:
		diff_labels.append(Waves.name_of(d))
	_difficulty_choice = _add_choice(box, "Difficulté", diff_labels, maxi(0, diffs.find(Settings.difficulty)), DIFFICULTY_HELP)
	_difficulty_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_difficulty(diffs[i]))
	# les apocalypses (#60) : jamais, rares, normales, fréquentes
	var freqs: Array[String] = Apocalypses.FREQUENCIES
	var freq_labels: Array[String] = []
	for f: String in freqs:
		freq_labels.append(str(Apocalypses.FREQUENCY_NAMES[f]))
	_apocalypse_choice = _add_choice(box, "Apocalypses", freq_labels, maxi(0, freqs.find(Settings.apocalypses)), APOCALYPSE_HELP)
	_apocalypse_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_apocalypses(freqs[i]))
	# climat de la carte (#72) : les climats pas encore jouables sont grisés
	var ids: Array = Climate.ids()
	var labels: Array[String] = []
	for cid: Variant in ids:
		labels.append(Climate.name_of(str(cid)) if Climate.is_available(str(cid)) else "%s (bientôt)" % Climate.name_of(str(cid)))
	var current: int = maxi(0, ids.find(Climate.make(Settings.climate).id))
	_climate_choice = _add_choice(box, "Climat", labels, current, CLIMATE_HELP)
	for i in ids.size():
		_climate_choice.set_item_disabled(i, not Climate.is_available(str(ids[i])))
	_climate_choice.item_selected.connect(func(i: int) -> void:
		Settings.set_climate(str(ids[i])))
	# graine de la carte (#132) : vide, une carte au hasard
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var label := Label.new()
	label.text = "Graine"
	label.custom_minimum_size.x = 90.0
	row.add_child(label)
	_seed_edit = LineEdit.new()
	_seed_edit.placeholder_text = "au hasard"
	_seed_edit.custom_minimum_size.x = 140.0
	_seed_edit.max_length = 9
	_seed_edit.text = str(Settings.map_seed) if Settings.map_seed > 0 else ""
	_seed_edit.text_changed.connect(func(t: String) -> void: Settings.map_seed = Settings.parse_seed(t))
	# la case garde Échap pour elle (elle lâche la saisie) : on ferme quand même
	_seed_edit.gui_input.connect(func(e: InputEvent) -> void:
		if e.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			close_settings())
	row.add_child(_seed_edit)
	var help := Label.new()
	help.text = SEED_HELP
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_theme_font_size_override("font_size", 13)
	help.add_theme_color_override("font_color", HELP_COLOR)
	box.add_child(help)
	var close := Button.new()
	close.text = "Fermer"
	close.pressed.connect(close_settings)
	box.add_child(close)
	# au centre, 680 pixels de large, toute la hauteur moins une marge
	_settings_panel.anchor_left = 0.5
	_settings_panel.anchor_right = 0.5
	_settings_panel.anchor_top = 0.0
	_settings_panel.anchor_bottom = 1.0
	_settings_panel.offset_left = -SETTINGS_WIDTH * 0.5
	_settings_panel.offset_right = SETTINGS_WIDTH * 0.5
	_settings_panel.offset_top = 16.0
	_settings_panel.offset_bottom = -16.0
	add_child(_settings_panel)

## Une ligne de réglage : son nom, la liste des choix, puis une aide.
func _add_choice(box: VBoxContainer, title: String, labels: Array[String], current: int, help_text: String) -> OptionButton:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var label := Label.new()
	label.text = title
	label.custom_minimum_size.x = 90.0
	row.add_child(label)
	var choice := OptionButton.new()
	for i in labels.size():
		choice.add_item(labels[i], i)
	choice.selected = current
	row.add_child(choice)
	var help := Label.new()
	help.text = help_text
	help.visible = help_text != ""
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_theme_font_size_override("font_size", 13)
	help.add_theme_color_override("font_color", HELP_COLOR)
	box.add_child(help)
	return choice

## Dans le navigateur, le son reste coupé jusqu'au premier geste (règle des
## navigateurs). La page le réveille alors (web/shell.html) ; à ce moment, le
## thème repart de son début, pour qu'on entende l'intro.
var _music_waiting: bool = true
var _music_poll: float = 0.0

func _process(delta: float) -> void:
	if not _music_waiting or music == null:
		return
	if not OS.has_feature("web"):
		_music_waiting = false
		return
	# on demande à la page dix fois par seconde, pas à chaque image
	_music_poll -= delta
	if _music_poll > 0.0:
		return
	_music_poll = 0.1
	if JavaScriptBridge.eval("window.eoeAudioWoke === true", true):
		_music_waiting = false
		music.play("titre")

## Échap ferme les Réglages, comme les autres fenêtres du jeu (#187).
## L'encyclopédie et la confirmation « Nouvelle partie » ferment les leurs.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _settings_panel.visible:
		get_viewport().set_input_as_handled()
		close_settings()

func close_settings() -> void:
	_settings_panel.visible = false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
