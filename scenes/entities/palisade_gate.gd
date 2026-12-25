extends Palisade

class_name PalisadeGate

## La porte de palissade (#193) : deux grands pieux et deux battants de bois.
## Le village passe, pas les animaux ni les ennemis (voir Wall). Elle se pose
## sur un emplacement libre ou à la place d'un tronçon.
## Fiche : [porte_palissade] dans resources/batiments.cfg.

const GATE_SHEET: Texture2D = preload("res://assets/civilizations/bretons/buildings/palisade/palisade_gate.png")

func _init() -> void:
	type_id = "porte_palissade"
	gate = true

func _gate_sheet() -> Texture2D:
	return GATE_SHEET
