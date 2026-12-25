extends RefCounted

class_name StoryQuest

## Une quête du mode Histoire dans sa propre classe (depuis la quête 5 du
## chapitre 2, #269) : StoryGuide garde le cadre, la flèche, la vue et les
## scènes, et demande le reste ici. Les textes et les places :
## resources/histoire.cfg, à la section de la quête.

var guide: StoryGuide = null
var game: Node2D = null
var id: String = ""

## La quête de ce nom, ou null : elle est encore écrite dans StoryGuide.
static func of(quest: String, g: StoryGuide) -> StoryQuest:
	var q: StoryQuest = null
	match quest:
		"porte_banniere":
			q = QuestBearer.new()
		"embarquement":
			q = QuestSailing.new()
		"camp_vide":
			q = QuestIslet.new()
		"pillage":
			q = QuestLooted.new()
		"sorciere":
			q = QuestWitch.new()
		"duel":
			q = QuestDuel.new()
		"digue_ronde":
			q = QuestRing.new()
		"sil_te_plait":
			q = QuestPlease.new()
	if q != null:
		q.id = quest
		q.guide = g
		q.game = g.game
	return q

func value(key: String, fallback: Variant = null) -> Variant:
	return StoryVillage.cfg().get_value(id, key, fallback)

func spot(key: String) -> Vector2:
	return HeronCamp.place(value(key, [0, 0]))

func hero() -> Hero:
	return guide.hero()

## Ewen est arrivé là, et ne marche plus.
func is_at(place: Vector2, tiles: float = 0.7) -> bool:
	return not hero()._moving and Boar.tile_distance(hero().position, place) < guide.reach_of(place, tiles)

# --- Une coupe au noir -----------------------------------------------------------------
var _change: Callable = Callable()

## Un geste fait dans le noir ; coupé court (hurry) ou passé, il est fait quand
## même, une seule fois.
func cut(change: Callable) -> Callable:
	_change = change
	return guide.scene.cut(make_the_cut)

func make_the_cut() -> void:
	if _change.is_valid():
		var todo: Callable = _change
		_change = Callable()
		todo.call()

# --- Ce que StoryGuide demande --------------------------------------------------------
func enter() -> void:
	pass

## La quête finie, ou passée : la suivante trouve ce qu'il lui faut.
func leave() -> void:
	pass

## L'histoire est quittée : plus rien de la mise en scène.
func clear() -> void:
	pass

func run(_delta: float) -> void:
	pass

## Le village peut-il faire la fête pendant cette quête ?
func is_festive() -> bool:
	return true

## La scène qui ouvre la quête, ou "".
func opening() -> String:
	return ""

func gesture(_what: String) -> Callable:
	return Callable()

func hurry(_what: String) -> void:
	make_the_cut()
	guide.scene._shown = 60.0

func phase() -> int:
	return guide.ask()

func is_busy() -> bool:
	return hero()._moving

func count() -> int:
	return 0

func total() -> int:
	return 0

## Un compte à rebours dans la consigne ({temps}), en secondes.
func seconds_left() -> int:
	return 0

## La bannière est-elle déjà plantée ?
func shows_flag() -> bool:
	return true

## L'alarme laisse celui-là dehors.
func stays_out(_h: Human) -> bool:
	return false

func is_done() -> bool:
	return false

func goal(_p: int) -> Variant:
	return guide._flag

## Où va la vue ; INF : sur ce que montre la flèche.
func place() -> Vector2:
	return Vector2.INF

func takes_order(_at: Vector2) -> bool:
	return false

## Dans une scène : la vue reste où un geste l'a mise, même quand on parle.
func holds_view() -> bool:
	return false

func needs_army() -> bool:
	return false
