extends "res://tests/base_test.gd"

## Instructions et notifications (#61) : la zone d'instructions dépend de la
## sélection et n'est jamais écrasée par un événement ; les événements
## arrivent en toasts de 30 secondes, regroupés et plafonnés ; la production
## s'affiche en barre sur le bouton.

var toasts: ToastStack
var help: HelpBar

func run() -> void:
	toasts = game._toasts
	help = game._help
	await _check_help_follows_selection()
	await _check_events_become_toasts()
	await _check_grouping_and_cap()
	await _check_lifetime()
	await _check_click_focus()
	await _check_production_bar()
	await _check_long_text()

# --- Un texte long passe à la ligne (#115) ------------------------------------
func _check_long_text() -> void:
	_clear_toasts()
	var short: ToastStack.Toast = toasts.notify(ToastStack.Category.PRODUCTION, "Nouveau villageois")
	var text: String = "Reprise des fondations : 4 bois et 7 pierre, pour la maison en pierre"
	var long: ToastStack.Toast = toasts.notify(ToastStack.Category.PRODUCTION, text)
	await frames(2)
	check(long.label.text == text and long.label.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING
		and long.label.autowrap_mode != TextServer.AUTOWRAP_OFF,
		"un texte long n'est plus coupé : il passe à la ligne")
	check(long.label.get_line_count() >= 2 and long.size.y > short.size.y and long.size.x == ToastStack.WIDTH,
		"le toast garde sa largeur et grandit en hauteur (%d lignes)" % long.label.get_line_count())
	_clear_toasts()

func _clear_toasts() -> void:
	for t: ToastStack.Toast in toasts.get_toasts().duplicate():
		toasts.dismiss(t)

# --- Zone d'instructions ---------------------------------------------------
func _check_help_follows_selection() -> void:
	game._touch_mode = false
	await frames(1)
	check(help.get_text().begins_with("Clic : sélectionner"), "sans sélection : comment sélectionner et bouger la caméra")
	var v0: Villager = game._villagers[0]
	game._handle_select(v0.position)
	await frames(1)
	check(help.get_text().begins_with(v0.get_class_label() + " · Clic droit"),
		"un villageois sélectionné : sa classe (« %s ») et ses ordres au clic droit" % v0.get_class_label())
	game._select_all_visible_from(v0.position)
	await frames(1)
	check(help.get_text().begins_with("%d villageois" % game._selected_units.size()), "plusieurs villageois : leur nombre et leurs ordres")
	# recette du sprint 14 : à 1280 px, cette ligne sortait de l'écran à droite
	var keep_text: String = help.get_text()
	help.set_text(keep_text + " · " + keep_text)
	await frames(2)
	var view: Rect2 = game.get_viewport().get_visible_rect()
	check(help.is_wrapped() and help.get_global_rect().end.x <= view.end.x + 0.5
		and help._label.get_line_count() >= 2,
		"une ligne d'aide trop longue passe à la ligne au lieu de sortir de l'écran")
	help.set_text("Clic")
	check(not help.is_wrapped(), "une ligne courte reste sur une ligne")
	help.set_text(keep_text)
	game._touch_mode = true
	await frames(1)
	# fiche ouverte, elle dit d'abord comment la fermer (20/12)
	check(help.get_text().contains("Tap : récolter") or help.get_text().contains("tapez la carte"),
		"au doigt, les instructions parlent de taps")
	game._touch_mode = false
	game._deselect_all()
	game._handle_select(game._town_center.position + Vector2(0, -40))
	await frames(1)
	check(help.get_text().begins_with("Maison commune · Produire"), "Maison commune sélectionnée : comment produire")
	var menu: Button = game._back_button
	check(not help.get_global_rect().intersects(menu.get_global_rect()), "la zone d'instructions ne chevauche pas le bouton Menu")
	help.toggle()
	await frames(1)
	var folded: bool = not help.is_open()
	help.toggle()
	await frames(1)
	check(folded and help.is_open(), "le bouton « ? » replie puis déplie les instructions")

# --- Les événements passent en toasts, les instructions restent -----------
func _check_events_become_toasts() -> void:
	_clear_toasts()
	var v0: Villager = game._villagers[0]
	game._deselect_all()
	game._set_tc_selected(false)
	game._handle_select(v0.position)
	await frames(1)
	var before: String = help.get_text()
	game._on_villager_collected(ResourceNode.Type.WOOD, 30)
	game._on_villager_collected(ResourceNode.Type.GOLD, 20)
	var food: int = game._food
	game._food = 0
	game._on_produce_pressed()
	game._food = food
	game.notify(ToastStack.Category.ALERT, "Un villageois est attaqué", v0.position)
	await frames(2)
	check(help.get_text() == before, "pendant les événements, les instructions ne changent pas")
	var harvest: ToastStack.Toast = toasts.find_toast("+30 bois déposé")
	check(harvest != null and harvest.category == ToastStack.Category.HARVEST and toasts.find_toast("+20 or déposé") != null,
		"un dépôt de bois ou d'or donne un toast de récolte")
	var refusal: ToastStack.Toast = toasts.find_toast("Pas assez de nourriture (%d nécessaires)" % int(game.villager_cost()["nourriture"]))
	check(refusal != null and refusal.category == ToastStack.Category.REFUSAL, "pas assez de nourriture : toast de refus")
	check(toasts.get_toasts()[0].text == "Un villageois est attaqué", "le plus récent est en haut de la pile")
	await wait_until(func() -> bool: return false, 0.5)
	await shot("toasts", game._town_center.position, 1.0)
	game._touch_mode = true
	await frames(1)
	await shot("toasts_au_doigt", game._town_center.position, 1.0)
	game._touch_mode = false
	game._deselect_all()

# --- Regroupement et plafond ----------------------------------------------
func _check_grouping_and_cap() -> void:
	_clear_toasts()
	for i in 4:
		game._on_villager_collected(ResourceNode.Type.WOOD, 30)
	await frames(1)
	var grouped: ToastStack.Toast = toasts.find_toast("+30 bois déposé")
	check(toasts.get_toasts().size() == 1 and grouped.count == 4 and grouped.label.text == "+30 bois déposé ×4",
		"4 dépôts identiques : un seul toast « +30 bois déposé ×4 »")
	_clear_toasts()
	for i in 7:
		game.notify(ToastStack.Category.PRODUCTION, "message %d" % (i + 1))
	await frames(1)
	var shown: Array[ToastStack.Toast] = toasts.get_toasts()
	check(shown.size() == ToastStack.MAX_VISIBLE, "7 messages différents : 5 toasts au plus")
	check(shown[0].text == "message 7" and toasts.find_toast("message 1") == null and toasts.find_toast("message 2") == null,
		"les plus anciens partent en premier")
	# sous la flèche du tutoriel, un toast s'efface et laisse passer le clic (#170)
	await wait_until(func() -> bool: return false, 0.6)
	var under: ToastStack.Toast = shown[0]
	toasts.yield_rect = under.get_global_rect().grow(-2.0)
	await frames(2)
	check(under.modulate.a <= ToastStack.YIELD_ALPHA + 0.001 and under.mouse_filter == Control.MOUSE_FILTER_IGNORE
			and shown[2].modulate.a > 0.9, "un toast sous la flèche du tutoriel s'efface, les autres restent")
	toasts.yield_rect = Rect2()
	await frames(3)
	check(under.modulate.a > 0.9 and under.mouse_filter == Control.MOUSE_FILTER_STOP, "la flèche partie, il revient")

# --- 30 secondes -----------------------------------------------------------
func _check_lifetime() -> void:
	_clear_toasts()
	game.notify(ToastStack.Category.HARVEST, "toast de 30 s")
	Engine.time_scale = 10.0
	await wait_until(func() -> bool: return false, 29.0)
	var still: bool = toasts.find_toast("toast de 30 s") != null
	var gone: bool = await wait_until(func() -> bool: return toasts.find_toast("toast de 30 s") == null, 2.0)
	Engine.time_scale = 1.0
	check(still and gone, "un toast reste 30 secondes, puis disparaît seul")

# --- Clic sur une alerte : la caméra s'y centre, le toast se ferme --------
func _check_click_focus() -> void:
	_clear_toasts()
	var target: Vector2 = game._villagers[0].position + Vector2(300, 150)
	game.notify(ToastStack.Category.ALERT, "Alerte de test", target)
	await wait_until(func() -> bool: return false, 0.5)
	var toast: ToastStack.Toast = toasts.find_toast("Alerte de test")
	var at: Vector2 = toast.get_global_rect().get_center()
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = at
	press.global_position = at
	get_viewport().push_input(press, true)  # position déjà dans la vue du jeu
	await frames(1)
	var release: InputEventMouseButton = press.duplicate()
	release.pressed = false
	get_viewport().push_input(release, true)
	await frames(2)
	await wait_until(func() -> bool: return not game.is_gliding(), 1.5)  # la vue glisse (#171)
	check(cam.position.distance_to(target) < 1.0, "clic sur une alerte : la caméra se centre sur l'événement")
	check(toasts.find_toast("Alerte de test") == null, "et le toast se ferme")
	check(game._selected_units.is_empty() and not game._town_center.is_selected, "le clic ne sélectionne rien sur la carte")
	cam.position = game._town_center.position

# --- Barre de production ---------------------------------------------------
func _check_production_bar() -> void:
	_clear_toasts()
	game._handle_select(game._town_center.position + Vector2(0, -40))
	game._wood = 200
	game._on_produce_pressed()
	game._on_produce_pressed()
	await wait_until(func() -> bool: return false, 2.0)
	var bar: ProgressBar = game._production_bar
	check(bar.visible and bar.value > 0.2 and bar.value < 0.8 and game._queue_badge.text == "×2",
		"en production : une barre se remplit sur le bouton, avec la file (×2)")
	await shot("barre_de_production", game._town_center.position, 1.0)
	var count: int = game._villagers.size()
	var born: bool = await wait_until(func() -> bool: return game._villagers.size() > count, 5.0)
	var toast: ToastStack.Toast = toasts.find_toast(game.arrival_text(game._villagers[count])) if born else null
	check(born and toast != null and toast.category == ToastStack.Category.PRODUCTION
		and toast.world_pos.distance_to(game._villagers[count].position) < 8.0, "un nouveau villageois : toast de production, qui mène à lui")
	await wait_until(func() -> bool: return game._town_center.get_queue_size() == 0, 8.0)
	await frames(1)
	check(not bar.visible and not game._queue_badge.visible, "file vide : la barre disparaît")
