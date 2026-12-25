extends Dike

class_name DikeGate

## La porte de digue (demande du PO, 22/12) : un tronçon de digue percé d'une
## porte de bois (voir Wall). Elle arrête l'eau comme une digue. Elle se pose
## sur un emplacement libre ou à la place d'un tronçon.
## Fiche : [porte_digue] dans resources/batiments.cfg.

const GATE_SHEET: Texture2D = preload("res://assets/civilizations/bretons/buildings/dike/dike_gate.png")

func _init() -> void:
	type_id = "porte_digue"
	gate = true

func _gate_sheet() -> Texture2D:
	return GATE_SHEET
