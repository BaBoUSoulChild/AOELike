# La population

![](res://assets/shared/ui/icon_population.png)

## Ce que c'est
Le nombre d'habitants du village, et ses places, affichés en haut à gauche : « 3/{jeu.places_depart} » veut dire 3 habitants pour {jeu.places_depart} places.

## Comment ça marche
- Chaque [villageois](villageois) occupe une place, dès qu'il est commandé à la Maison commune.
- La [Maison commune](town-center) produit un villageois en {town_center.production} secondes, pour {jeu.cout_villageois}. Les commandes suivantes attendent leur tour.
- La Maison commune donne {jeu.places_depart} places, chaque [maison](maison) terminée {maison.places} de plus, jusqu'à {jeu.population_plafond} en tout.
- Sans place libre, la Maison commune refuse de produire : « Population maximum : construisez une maison ».
- Une maison détruite emporte ses places : personne ne part, mais la production attend qu'il y ait de nouveau de la place.
- Un villageois mort libère sa place.
- Chaque habitant a un prénom : un toast l'annonce à son arrivée (« Nouvelle artisane : Nolwenn ») et à sa mort (« Erwan est mort »). Un clic sur le toast mène à lui.

## Ce que ça change
Un village plus peuplé récolte plus vite, mais chaque nouveau villageois coûte de la [nourriture](nourriture).

## Comment en tirer parti
- Produisez sans attendre tant que vous avez de la nourriture et de la place.
- Bâtissez une maison avant d'être à l'étroit.
- Envoyez le nouveau venu au travail dès sa sortie.
