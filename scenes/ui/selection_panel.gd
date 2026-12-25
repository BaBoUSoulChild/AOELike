extends PanelContainer

class_name SelectionPanel

## Panneau de sélection (#62) : la fiche de caractéristiques du personnage
## sélectionné, en haut à gauche sous le bandeau des ressources. Il ne
## s'affiche que pour un seul personnage sélectionné. En titre : son humeur
## en petit visage, son prénom et sa classe (#83). Pour un groupe, le
## nombre de personnages par classe (#121). Le bouton ✕ désélectionne,
## sans viser un personnage qui bouge (#120).
##
## Tâches selon la classe (#162) : les tâches principales de la sélection
## (classes.cfg, clé `taches`) sont en avant ; les autres passent sous le
## bouton « Autres tâches ▸ », où le personnage est moins doué.

## Le joueur a touché ✕ : la sélection se vide.
signal deselect_requested
## Le joueur a touché « S'entraîner » (#66).
signal train_requested
## « Mettre à la retraite » (#89).
signal retire_requested
## Le joueur a touché « Autres tâches » : elles se montrent ou se cachent (#162).
signal others_toggled

const FONT_SIZE: int = 12
const TITLE_SIZE: int = 15
const LABEL_COLOR: Color = Color("d2c4dc")  # brume moyenne (charte)
const VALUE_COLOR: Color = Charte.OR_CLAIR
## Tempérament (#39) : il riposte (vert) ou il fuit (orange).
const BRAVE_COLOR: Color = Color("a9cf9c")  # feuillage clair
const FEARFUL_COLOR: Color = Color("f1b874")  # automne clair
const CLASS_COLOR: Color = Charte.LILAS
## « âgé » (#64) : en orange, pour qu'on pense à le remplacer.
const OLD_COLOR: Color = Color("f1b874")  # automne clair
## Humeur (#83) : content, neutre, mécontent (MoodFace.COLORS).
const MOOD_WORDS: Array[String] = ["content", "neutre", "mécontent"]
## La fiche courte (#173) : ce qu'un débutant regarde. « Détails ▸ » montre
## le reste.
const COMPACT_KEYS: Array[String] = ["pv", "tache", "humeur"]
## Ce que fait le personnage (#173), selon son icône d'action (#151).
const TASK_WORDS: Dictionary = {
	"bois": "coupe du bois", "pierre": "taille la pierre", "or": "extrait de l'or",
	"metal": "extrait du métal céleste",
	"baies": "cueille des baies", "poisson": "pêche", "ble": "moissonne", "viande": "chasse",
	"chantier": "bâtit", "reparation": "répare", "ennemi": "combat", "siege": "attaque un bâtiment",
	"entrainement": "s'entraîne", "repos": "se repose", "": "attend",
}

var unit: Unit = null
var _title: Label
var _class_label: Label
var _face: MoodFace
var _values: Dictionary = {}
var _grid: GridContainer
## Le groupe sélectionné (#121) : « 2 villageois · 1 artisan ».
var _group_label: Label
var _close: Button
var _fold: Button
## Tout sauf la ligne du titre : caché quand la fiche est réduite (#159).
var _body: VBoxContainer
## Fiche réduite à sa ligne de titre (#159) : après un ordre donné sur la
## carte au doigt, pour dégager l'écran. Le bouton ▸ la déroule.
var collapsed: bool = false:
	set(value):
		if collapsed == value:
			return
		collapsed = value
		if _body != null:
			_body.visible = not value
			_fold.text = "▸" if value else "▾"
			_fold.tooltip_text = "Afficher le détail" if value else "Réduire la fiche"
			reset_size.call_deferred()
var _suffer_label: Label
var _train: Button
## « Autres tâches ▸ / ▴ » (#162).
var _others: Button
## « S'entraîner » est une tâche principale de la sélection (#162).
var train_primary: bool = true
## La sélection a des tâches hors de ses tâches principales (#162).
var has_others: bool = false
## « Autres tâches » ouvert (#162).
var others_open: bool = false
var _retire: Button
## « Détails ▸ / ▴ » (#173) : la fiche courte ou toutes les caractéristiques.
var _details: Button
## Les étiquettes de la grille, par caractéristique.
var _labels: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP  # un clic sur le panneau ne sélectionne rien derrière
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
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	box.add_child(head)
	_face = MoodFace.new()
	head.add_child(_face)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", TITLE_SIZE)
	head.add_child(_title)
	_class_label = _make_label("", CLASS_COLOR)
	_class_label.size_flags_vertical = Control.SIZE_SHRINK_END
	head.add_child(_class_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(spacer)
	_close = Button.new()
	_close.text = "✕"
	_close.tooltip_text = "Désélectionner"
	_close.focus_mode = Control.FOCUS_NONE
	_close.custom_minimum_size = Vector2(32.0, 28.0)
	_close.add_theme_font_size_override("font_size", 14)
	_close.pressed.connect(func() -> void: deselect_requested.emit())
	_fold = Button.new()
	_fold.text = "▾"
	_fold.tooltip_text = "Réduire la fiche"
	_fold.focus_mode = Control.FOCUS_NONE
	_fold.custom_minimum_size = Vector2(32.0, 28.0)
	_fold.add_theme_font_size_override("font_size", 14)
	_fold.pressed.connect(func() -> void: collapsed = not collapsed)
	head.add_child(_fold)
	head.add_child(_close)
	var outer: VBoxContainer = box
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	outer.add_child(box)
	_body = box
	_group_label = _make_label("", VALUE_COLOR)
	_group_label.visible = false
	box.add_child(_group_label)
	# en souffrance (#68) : sa cause, sous le titre
	_suffer_label = _make_label("", Unit.SUFFER_COLOR)
	_suffer_label.visible = false
	box.add_child(_suffer_label)
	var grid := GridContainer.new()
	_grid = grid
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 1)
	box.add_child(grid)
	var keys: Array[String] = ["pv", "tache"]
	keys.append_array(UnitStats.KEYS.filter(func(k: String) -> bool: return k != "pv"))
	keys.append_array(["potentiel", "courage", "humeur", "age", "fatigue", "sante"])
	var extra: Dictionary = {"potentiel": "Potentiel", "courage": "Courage", "humeur": "Humeur", "age": "Âge",
		"fatigue": "Fatigue", "sante": "Santé", "tache": "Tâche"}
	for key: String in keys:
		_labels[key] = _make_label(UnitStats.LABELS.get(key, extra.get(key, key)), LABEL_COLOR)
		grid.add_child(_labels[key])
		_values[key] = _make_label("—", VALUE_COLOR)
		_values[key].custom_minimum_size = Vector2(58.0, 0.0)
		grid.add_child(_values[key])
	# la fiche courte ou détaillée (#173)
	_details = Button.new()
	_details.focus_mode = Control.FOCUS_NONE
	_details.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_details.add_theme_font_size_override("font_size", 13)
	_details.pressed.connect(func() -> void: set_detailed(not Settings.sheet_detailed))
	box.add_child(_details)
	# les tâches des autres métiers (#162), où il est moins doué
	_others = Button.new()
	_others.focus_mode = Control.FOCUS_NONE
	_others.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_others.add_theme_font_size_override("font_size", 13)
	_others.pressed.connect(func() -> void: others_toggled.emit())
	box.add_child(_others)
	# l'ordre « S'entraîner » (#66), pour lui seul ou tout le groupe
	_train = Button.new()
	_train.text = "S'entraîner"
	_train.tooltip_text = "Pas de côté, sauts en étoile et genoux hauts, sur place : +1 % d'attaque et de défense toutes les 30 secondes, en forme"
	_train.focus_mode = Control.FOCUS_NONE
	_train.add_theme_font_size_override("font_size", 13)
	_train.pressed.connect(func() -> void: train_requested.emit())
	box.add_child(_train)
	# la retraite (#89) : il part, une jeune recrue le remplace
	_retire = Button.new()
	_retire.text = "Mettre à la retraite"
	_retire.tooltip_text = "Il quitte le village par le bord de la carte ; une jeune recrue de sa classe le remplace, au prix normal"
	_retire.focus_mode = Control.FOCUS_NONE
	_retire.add_theme_font_size_override("font_size", 13)
	_retire.pressed.connect(func() -> void: retire_requested.emit())
	box.add_child(_retire)
	_apply_tasks()
	_apply_detail()
	visible = false

## La fiche détaillée ou courte (#173) ; le choix est gardé dans les réglages.
func set_detailed(on: bool) -> void:
	if Settings.sheet_detailed != on:
		Settings.set_sheet_detailed(on)
	_apply_detail()

func is_detailed() -> bool:
	return Settings.sheet_detailed

func get_details_button() -> Button:
	return _details

func _apply_detail() -> void:
	var all: bool = Settings.sheet_detailed
	for key: String in _values:
		var shown: bool = all or COMPACT_KEYS.has(key)
		(_labels[key] as Control).visible = shown
		(_values[key] as Control).visible = shown
	_details.text = "Moins de détails ▴" if all else "Détails ▸"
	_details.tooltip_text = "Revenir à la fiche courte" if all else "Toutes ses caractéristiques : attaque, vision, âge, santé…"
	reset_size.call_deferred()

## Tâches de la sélection (#162) : « S'entraîner » principale ou non, des
## tâches hors des principales, « Autres tâches » ouvert ou non.
func set_tasks(train_is_primary: bool, others: bool, open: bool) -> void:
	if train_primary == train_is_primary and has_others == others and others_open == open:
		return
	train_primary = train_is_primary
	has_others = others
	others_open = open
	_apply_tasks()

func _apply_tasks() -> void:
	_train.visible = train_primary or others_open
	# une tâche principale avant « Autres tâches », une autre après
	_train.get_parent().move_child(_train, _others.get_index() + (0 if train_primary else 1))
	_others.visible = has_others
	_others.text = "Autres tâches ▴" if others_open else "Autres tâches ▸"
	_others.tooltip_text = "Cacher les tâches des autres métiers" if others_open \
		else "Les tâches des autres métiers : il les fait, mais moins bien"
	reset_size.call_deferred()

func get_others_button() -> Button:
	return _others

func get_fold_button() -> Button:
	return _fold

func _make_label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	return label

## La sélection : la fiche d'un personnage seul, le résumé d'un groupe
## (#121), rien si elle est vide.
func show_selection(units: Array[Human]) -> void:
	if units.size() == 1:
		show_unit(units[0])
	else:
		show_group(units)

## Un groupe (#121) : son nombre en titre, puis le nombre par classe.
func show_group(units: Array[Human]) -> void:
	unit = null
	visible = units.size() > 1
	if not visible:
		return
	_face.visible = false
	_retire.visible = true
	_suffer_label.visible = false
	_suffer_label.text = ""
	if _grid.visible:
		_grid.visible = false
		_details.visible = false
		_group_label.visible = true
		reset_size.call_deferred()
	var title: String = group_title(units)
	if _title.text != title:
		_title.text = title
	_class_label.text = ""
	var text: String = group_text(units)
	if _group_label.text != text:
		_group_label.text = text
		reset_size.call_deferred()

## « 4 personnages » ; « 3 villageois » si tous sont de la même classe.
static func group_title(units: Array[Human]) -> String:
	var counts: Dictionary = class_counts(units)
	if counts.size() == 1:
		return "%d %s" % [units.size(), _plural(counts.keys()[0], units.size())]
	return "%d personnages" % units.size()

## « 2 villageois · 1 artisan · 1 soldate » : par classe, dans l'ordre de
## la sélection.
static func group_text(units: Array[Human]) -> String:
	var counts: Dictionary = class_counts(units)
	var parts: Array[String] = []
	for label: String in counts:
		parts.append("%d %s" % [counts[label], _plural(label, counts[label])])
	return " · ".join(parts)

## Nombre de personnages par classe (le nom de la classe en minuscules).
static func class_counts(units: Array[Human]) -> Dictionary:
	var counts: Dictionary = {}
	for h: Human in units:
		if not is_instance_valid(h):
			continue
		var label: String = (h.stats.display_name if h.stats != null else h.get_class_label()).to_lower()
		counts[label] = counts.get(label, 0) + 1
	return counts

static func _plural(word: String, n: int) -> String:
	if n <= 1 or word.ends_with("s") or word.ends_with("x"):
		return word
	return word + "s"

## Affiche la fiche de ce personnage (ou cache le panneau s'il n'en a pas).
func show_unit(u: Unit) -> void:
	unit = u
	visible = u != null and u.stats != null
	if not visible:
		return
	if not _grid.visible:
		_grid.visible = true
		_details.visible = true
		_group_label.visible = false
		reset_size.call_deferred()
	if (_labels["attaque"] as Control).visible != Settings.sheet_detailed:
		_apply_detail()
	var suffer: String = suffering_text(u)
	if _suffer_label.text != suffer:
		_suffer_label.text = suffer
		_suffer_label.visible = suffer != ""
		reset_size.call_deferred()
	_title.text = u.get_display_name()
	_retire.visible = not u is Hero  # l'histoire a besoin de lui
	# un humain a un prénom : on rappelle sa classe à côté
	_class_label.text = u.get_class_label() if u.get_display_name() != u.get_class_label() else ""
	if u is Hero:
		_class_label.text += " · niveau %d" % (u as Hero).level()
	var human := u as Human
	_face.visible = human != null
	_set_value("humeur", "—")
	if human != null:
		var level: Mood.Level = human.mood.level()
		_face.level = level
		_set_value("humeur", gendered(MOOD_WORDS[level], human.female))
		_set_color("humeur", MoodFace.COLORS[level])
	for key: String in UnitStats.KEYS:
		# une petite flèche si elle a monté ou baissé depuis sa création (#64)
		var arrow: String = ""
		if u.life != null and key != "pv":
			arrow = [" ↓", "", " ↑"][u.life.trend(key) + 1]
		_set_value(key, format_stat(key, u.stats.get_stat(key)) + arrow)
	# ce qu'il fait (#173)
	_set_value("tache", task_text(human) if human != null else "—")
	# PV : actuels sur maximum (#38) ; « guérit » quand ils remontent (#119)
	_set_value("pv", "%d / %d" % [ceili(u.health.hp), roundi(u.health.max_hp)]
		+ (" · " + ("guérit" if u.is_healing() else "blessé" + ("e" if u.is_female() else "")) if u.health.is_wounded() else ""))
	_set_value("potentiel", _decimal(u.stats.potential, 2))
	# l'âge (#64), en mois, et « âgé » dans ses derniers mois ; le potentiel en étoiles
	_set_value("age", "—")
	if u.life != null:
		_set_value("potentiel", "%s %s" % [_decimal(u.stats.potential, 2), stars_text(u.life.stars())])
		_set_value("age", age_text(u.life, u.is_female()))
		_set_color("age", OLD_COLOR if u.life.is_old() else VALUE_COLOR)
		# la fatigue (#65) : en orange au-dessus de 50, « au repos » s'il souffle
		_set_value("fatigue", fatigue_text(u))
		# la santé (#68) : un cœur, le pourcentage, une flèche selon sa pente
		_set_value("sante", health_text(u.life))
		_set_color("sante", Unit.SUFFER_COLOR if u.life.is_unhealthy() and Life.gauges else VALUE_COLOR)
		_set_color("fatigue", OLD_COLOR if u.life.fatigue_factor() < 1.0 else VALUE_COLOR)
	# tempérament (#39) : il riposte ou il fuit
	_set_value("courage", gendered("courageux" if u.stats.brave else "peureux", u.is_female()))
	_set_color("courage", BRAVE_COLOR if u.stats.brave else FEARFUL_COLOR)

## « coupe du bois », « bâtit », « attend » (#173).
static func task_text(h: Human) -> String:
	if h.is_resting():
		return TASK_WORDS["repos"]
	return str(TASK_WORDS.get(h.activity(), TASK_WORDS[""]))

## L'âge en mois et en années du calendrier (#64) : « 3 mois », « 1 an et
## 3 mois », « 4 ans · trop vieux » ; « moins d'un mois » au début (#175).
## life.age se compte en périodes de vie (6 mois du calendrier).
static func age_text(life: Life, female: bool) -> String:
	var months: int = floori(life.age * GameClock.LIFE_PERIOD_MONTHS)
	var text: String = GameClock.life_text(float(months) / GameClock.LIFE_PERIOD_MONTHS)
	if months < 1:
		text = "moins d'un mois"
	if life.is_old():
		text += " · " + ("trop vieille" if female else "trop vieux")
	return text

## « 35 % », « 100 % · au repos » (#65).
static func fatigue_text(u: Unit) -> String:
	var text: String = "%d %%" % roundi(u.life.fatigue)
	if u.is_resting():
		text += " · au repos"
	return text

## « ♥ 78 % ↑ » (#68) : la flèche dit si elle monte ou baisse en ce moment.
static func health_text(life: Life) -> String:
	var text: String = "♥ %d %%" % roundi(life.fitness)
	if Life.gauges and absf(life.fitness_rate) >= 1.0:
		text += " ↑" if life.fitness_rate > 0.0 else " ↓"
	return text

## « En souffrance : blessé et épuisé » (#68), ou rien.
static func suffering_text(u: Unit) -> String:
	if u.life == null or not u.life.is_suffering():
		return ""
	return "En souffrance : " + " et ".join(PackedStringArray(u.life.suffering_causes(u.is_female())))

## Le potentiel en étoiles pleines et vides, sur 5 (#64).
static func stars_text(n: int) -> String:
	return "★".repeat(n) + "☆".repeat(5 - n)

## La couleur d'une valeur, seulement si elle change : la reposer à chaque
## image referait tout le texte pour rien (22/12).
func _set_color(key: String, color: Color) -> void:
	var label: Label = _values[key]
	if not label.has_theme_color_override("font_color") or label.get_theme_color("font_color") != color:
		label.add_theme_color_override("font_color", color)

func _set_value(key: String, text: String) -> void:
	var label: Label = _values[key]
	if label.text != text:
		label.text = text

## Accord au féminin : courageux → courageuse, peureux → peureuse,
## content → contente ; « neutre » ne change pas.
static func gendered(word: String, female: bool) -> String:
	if not female:
		return word
	if word.ends_with("eux"):
		return word.trim_suffix("x") + "se"
	if word.ends_with("e"):
		return word
	return word + "e"

func get_value_text(key: String) -> String:
	return (_values[key] as Label).text

## Une valeur telle que le joueur la lit.
static func format_stat(key: String, v: float) -> String:
	match key:
		"portee":
			return "contact" if v < 0.05 else "%s m" % _decimal(v, 1)
		"cadence":
			return "—" if v < 0.05 else "1 / %s s" % _decimal(v, 1)
		"vision":
			return "%s m" % _decimal(v, 1)
		"vitesse":
			return "%s m/s" % _decimal(v, 1)
	return _decimal(v, 1)

## Nombre à la française : virgule, sans décimale inutile.
static func _decimal(v: float, digits: int) -> String:
	if absf(v - roundf(v)) < 0.5 * pow(10.0, -digits):
		return str(roundi(v))
	return String.num(v, digits).replace(".", ",")
