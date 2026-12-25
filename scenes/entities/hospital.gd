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
	preload("res://assets/civilizations/bretons/buildings/hospital/hospital.png"),
	preload("res://assets/civilizations/bretons/buildings/hospital/hospital_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/hospital/hospital_burning.png"),
	preload("res://assets/civilizations/bretons/buildings/hospital/hospital_ruin.png"),
]
## Les draps du fil à linge, au vent, et leur place dans le dessin (tirés par
## make_motion.py).
const TEX_SHEETS: Texture2D = preload("res://assets/civilizations/bretons/buildings/hospital/motion_sheets.png")
const TEX_SHEETS_BURNING: Texture2D = preload("res://assets/civilizations/bretons/buildings/hospital/motion_sheets_burning.png")
const SHEETS_AT: Vector2 = Vector2(301.0, 333.0)
const CANVAS: Vector2 = Vector2(560, 460)
const ANCHOR: Vector2 = Vector2(280, 320)
## En feu : les trous du toit (pixels du dessin), tirés par make_hospital_v2.py.
const FIRE_SPOTS: Array[Vector2] = [Vector2(259.0, 124.0), Vector2(348.0, 190.0), Vector2(323.0, 125.0)]
## Zone de clic du dessin (toit compris), en coordonnées locales : tirée
## par make_hospital_v2.py (enveloppe des pixels opaques).
const HIT_SPRITE: Array[Vector2] = [Vector2(-256.0, 0.0), Vector2(-150.0, -52.0), Vector2(-148.0, -57.0), Vector2(-144.0, -55.0), Vector2(-143.0, -57.0),
	Vector2(-140.0, -57.0), Vector2(-139.0, -59.0), Vector2(-132.0, -61.0), Vector2(-132.0, -63.0), Vector2(-124.0, -65.0),
	Vector2(-124.0, -68.0), Vector2(-120.0, -67.0), Vector2(-100.0, -77.0), Vector2(-100.0, -171.0), Vector2(-50.0, -267.0),
	Vector2(98.0, -193.0), Vector2(99.0, -193.0), Vector2(99.0, -227.0), Vector2(117.0, -236.0), Vector2(136.0, -227.0),
	Vector2(136.0, -174.0), Vector2(156.0, -165.0), Vector2(156.0, -163.0), Vector2(158.0, -163.0), Vector2(162.0, -158.0),
	Vector2(164.0, -158.0), Vector2(172.0, -149.0), Vector2(174.0, -149.0), Vector2(182.0, -140.0), Vector2(184.0, -140.0),
	Vector2(192.0, -131.0), Vector2(194.0, -131.0), Vector2(202.0, -122.0), Vector2(204.0, -122.0), Vector2(208.0, -118.0),
	Vector2(208.0, -24.0), Vector2(257.0, 0.0), Vector2(257.0, 1.0), Vector2(1.0, 129.0), Vector2(-256.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-256.0, 0.0), Vector2(-82.0, -86.0), Vector2(-80.0, -149.0), Vector2(-66.0, -155.0), Vector2(-66.0, -107.0),
	Vector2(-64.0, -107.0), Vector2(-60.0, -109.0), Vector2(-59.0, -112.0), Vector2(-51.0, -115.0), Vector2(-51.0, -157.0),
	Vector2(-45.0, -160.0), Vector2(-44.0, -155.0), Vector2(-38.0, -158.0), Vector2(-36.0, -158.0), Vector2(-36.0, -155.0),
	Vector2(-29.0, -158.0), Vector2(-28.0, -139.0), Vector2(-21.0, -143.0), Vector2(-21.0, -159.0), Vector2(-8.0, -166.0),
	Vector2(-5.0, -165.0), Vector2(1.0, -168.0), Vector2(1.0, -139.0), Vector2(7.0, -137.0), Vector2(7.0, -171.0),
	Vector2(14.0, -168.0), Vector2(16.0, -162.0), Vector2(22.0, -160.0), Vector2(23.0, -134.0), Vector2(30.0, -131.0),
	Vector2(30.0, -142.0), Vector2(36.0, -140.0), Vector2(37.0, -136.0), Vector2(43.0, -133.0), Vector2(45.0, -133.0),
	Vector2(45.0, -142.0), Vector2(51.0, -139.0), Vector2(52.0, -145.0), Vector2(60.0, -142.0), Vector2(60.0, -108.0),
	Vector2(67.0, -105.0), Vector2(67.0, -101.0), Vector2(75.0, -98.0), Vector2(75.0, -136.0), Vector2(82.0, -133.0),
	Vector2(82.0, -113.0), Vector2(90.0, -110.0), Vector2(90.0, -125.0), Vector2(96.0, -123.0), Vector2(97.0, -85.0),
	Vector2(103.0, -82.0), Vector2(105.0, -82.0), Vector2(105.0, -102.0), Vector2(112.0, -99.0), Vector2(112.0, -112.0),
	Vector2(119.0, -109.0), Vector2(119.0, -85.0), Vector2(126.0, -81.0), Vector2(127.0, -115.0), Vector2(141.0, -107.0),
	Vector2(142.0, -64.0), Vector2(155.0, -57.0), Vector2(157.0, -57.0), Vector2(157.0, -81.0), Vector2(164.0, -78.0),
	Vector2(164.0, -96.0), Vector2(172.0, -93.0), Vector2(172.0, -66.0), Vector2(179.0, -63.0), Vector2(179.0, -54.0),
	Vector2(186.0, -56.0), Vector2(187.0, -60.0), Vector2(189.0, -60.0), Vector2(189.0, -33.0), Vector2(257.0, 0.0),
	Vector2(257.0, 1.0), Vector2(1.0, 129.0), Vector2(-256.0, 1.0)]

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

func _make_motions() -> Array[BuildingMotion]:
	return [BuildingMotion.wind(TEX_SHEETS, TEX_SHEETS_BURNING, SHEETS_AT)]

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
