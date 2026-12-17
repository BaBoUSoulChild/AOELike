extends Soldier

class_name Raider

## Le pillard (sprint 17, choix du PO du 17/12) : l'homme d'armes des vagues
## d'attaque (#79). Ses valeurs viennent de sa fiche (resources/classes.cfg) :
## 40 PV, attaque 4, défense 1, un coup toutes les 1,5 s, comme la milice
## d'Age of Empires II. Plus faible que le soldat du village : trois
## villageois le battent. Il garde les dessins du soldat, aux couleurs de son
## camp (rouge pour les pillards).

func _init() -> void:
	class_id = "pillard"
