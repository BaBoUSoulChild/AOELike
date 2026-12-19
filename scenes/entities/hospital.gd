extends Building

class_name Hospital

## L'hôpital (#119) : un bâtiment qui soigne. Disponible dès le départ, mais
## cher (décision du PO). Le joueur y envoie ses blessés (clic droit) : ils
## entrent, disparaissent de la carte et guérissent bien plus vite
## (vie.cfg, [sante] guerison_hopital), même en mauvaise santé. Chacun
## ressort de lui-même une fois guéri, devant la porte. Places : clé
## « patients » de resources/batiments.cfg.
## Prix, PV, chantier et emprise : resources/batiments.cfg.

signal patients_changed(hospital: Hospital)

## Dessins au nouveau style, tirés par tools/pixel-art/make_hospital_v2.py,
## à la bonne taille (emprise de 4 tuiles, échelle 1) : toile 560 × 460,
## centre de l'emprise en (280, 320).
const TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/buildings/hospital.png"),
	preload("res://assets/shared/buildings/hospital_damaged.png"),
	preload("res://assets/shared/buildings/hospital_burning.png"),
	preload("res://assets/shared/buildings/hospital_ruin.png"),
]
const CANVAS: Vector2 = Vector2(560, 460)
const ANCHOR: Vector2 = Vector2(280, 320)
## En feu : les trous du toit (pixels du dessin), tirés par make_hospital_v2.py.
const FIRE_SPOTS: Array[Vector2] = [Vector2(259.0, 124.0), Vector2(348.0, 190.0), Vector2(323.0, 125.0)]
## Zone de clic du dessin (toit compris), en coordonnées locales : tirée
## par make_hospital_v2.py (enveloppe des pixels opaques).
const HIT_SPRITE: Array[Vector2] = [Vector2(-256.0, 0.0), Vector2(-50.2, -267.0), Vector2(-48.0, -267.0),
	Vector2(118.0, -236.0), Vector2(136.0, -227.0), Vector2(208.0, -118.0), Vector2(257.0, 0.0),
	Vector2(257.0, 1.0), Vector2(0.5, 129.2), Vector2(-256.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-80.0, -149.0), Vector2(-76.0, -151.0), Vector2(-67.0, -155.0),
	Vector2(-45.0, -160.0), Vector2(7.7, -171.1), Vector2(130.0, -114.5), Vector2(172.0, -93.0),
	Vector2(257.6, 0.7), Vector2(0.5, 129.2), Vector2(-256.7, 0.6)]

## Les blessés soignés en ce moment, à l'intérieur.
var patients: Array[Human] = []

func _init() -> void:
	type_id = "hopital"

func _state_textures() -> Array[Texture2D]:
	return TEXTURES

func _drawing_tiles() -> int:
	return 4

func _sprite_scale() -> float:
	return 1.0

func _sprite_offset() -> Vector2:
	return CANVAS / 2.0 - ANCHOR

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 282.0

## Places de l'hôpital (batiments.cfg, « patients »).
func capacity() -> int:
	return int(BuildingCatalog.sheet(type_id).get("patients", 4))

## Ouvert : terminé et debout.
func is_open() -> bool:
	return built and not _ruined and not health.dead

func has_room() -> bool:
	_prune()
	return patients.size() < capacity()

## Le point devant la porte, où les blessés entrent et sortent.
func door() -> Vector2:
	return position + Vector2(0.0, get_footprint_half().y + 14.0)

## Un blessé arrivé à la porte entre : invisible et hors d'atteinte.
func admit(h: Human) -> bool:
	if not is_open() or not has_room() or patients.has(h) or h.is_dead():
		return false
	patients.append(h)
	patients_changed.emit(self)
	return true

## Il sort (guéri, un ordre, la mort) : l'hôpital l'oublie.
func forget(h: Human) -> void:
	if patients.has(h):
		patients.erase(h)
		patients_changed.emit(self)

## Tout le monde sort, devant la porte (« Faire sortir », hôpital détruit).
## Renvoie le nombre de sortants.
func release_all() -> int:
	var out: Array[Human] = patients.duplicate()
	for h: Human in out:
		if is_instance_valid(h) and not h.is_dead():
			h.leave_hospital()
	patients.clear()
	patients_changed.emit(self)
	return out.size()

## Le point où sort le n-ième patient, en rang devant la porte.
func exit_point(i: int) -> Vector2:
	return door() + Vector2((i % 4 - 1.5) * 24.0, (i / 4) * 16.0 + 6.0)

func _prune() -> void:
	for h: Human in patients.duplicate():
		if not is_instance_valid(h) or h.is_dead():
			patients.erase(h)
