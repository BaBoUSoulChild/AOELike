# La population

![](res://assets/shared/ui/icon_population.png)

## Ce que c'est
Le nombre d'habitants du village, affiché en haut à gauche : « 3/{jeu.population_max} » veut dire 3 habitants sur {jeu.population_max} au plus.

## Comment ça marche
- Chaque [villageois](villageois) occupe une place, dès qu'il est commandé au Town Center.
- Le [Town Center](town-center) produit un villageois en {town_center.production} secondes, pour {jeu.cout_villageois} bois. Les commandes suivantes attendent leur tour.
- Au-delà de {jeu.population_max} habitants, le Town Center refuse de produire.
- Un villageois mort libère sa place.

## Ce que ça change
Un village plus peuplé récolte plus vite, mais chaque nouveau villageois coûte du bois.

## Comment en tirer parti
- Produisez sans attendre tant que vous avez du bois et de la place.
- Envoyez le nouveau venu au travail dès sa sortie.
