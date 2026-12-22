extends Building

class_name Workshop

## Un atelier où des personnages entrent travailler (#85, #86) : la
## bibliothèque (chercheurs) et la forge (forgeron). Clic droit avec des
## personnages sélectionnés : ils entrent, invisibles et hors d'atteinte, dans
## la limite des places (clé `places_cfg()` de resources/batiments.cfg). Un
## atelier détruit ou en ruine laisse sortir tout le monde.

signal workers_changed(workshop: Workshop)

## Les personnages au travail en ce moment, à l'intérieur.
var workers: Array[Human] = []

## La clé de batiments.cfg qui donne les places.
func places_key() -> String:
	return "places_atelier"

func capacity() -> int:
	return int(BuildingCatalog.sheet(type_id).get(places_key(), 1))

## Ouvert : terminé et debout.
func is_open() -> bool:
	return built and not _ruined and not health.dead

func has_room() -> bool:
	_prune()
	return workers.size() < capacity()

## Le point devant la porte, où l'on entre et d'où l'on sort.
func door() -> Vector2:
	return position + Vector2(0.0, get_footprint_half().y + 14.0)

func admit(h: Human) -> bool:
	if not is_open() or not has_room() or workers.has(h) or h.is_dead():
		return false
	workers.append(h)
	workers_changed.emit(self)
	return true

func forget(h: Human) -> void:
	if workers.has(h):
		workers.erase(h)
		workers_changed.emit(self)

## Tout le monde sort, devant la porte. Renvoie le nombre de sortants.
func release_all() -> int:
	var out: Array[Human] = workers.duplicate()
	for h: Human in out:
		if is_instance_valid(h) and not h.is_dead():
			h.leave_workshop()
	workers.clear()
	workers_changed.emit(self)
	return out.size()

func exit_point(i: int) -> Vector2:
	return door() + Vector2((i % 4 - 1.5) * 24.0, (maxi(0, i) / 4) * 16.0 + 6.0)

## Ce qu'un travailleur fait ici, pour l'expérience et la fatigue (#64, #65).
func activity() -> String:
	return Life.BUILD

## Ce qu'apporte un travailleur par seconde (savoir, travail de forge).
func worker_rate(_h: Human) -> float:
	return 0.0

## Ce qu'apportent tous les travailleurs par seconde.
func work_rate() -> float:
	if not is_open():
		return 0.0
	_prune()
	var rate: float = 0.0
	for h: Human in workers:
		if not h.is_workshop_resting():
			rate += worker_rate(h)
	return rate

func _prune() -> void:
	for h: Human in workers.duplicate():
		if not is_instance_valid(h) or h.is_dead():
			workers.erase(h)
