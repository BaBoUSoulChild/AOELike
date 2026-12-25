# La maison

![La maison bretonne, en bois](res://assets/civilizations/bretons/buildings/house/house.png)

## Ce que c'est
Une petite maison bretonne : soubassement de pierres rondes, murs crème à colombages, toit de tuiles roses et cheminée de pierre. Elle loge les habitants : sans maison, le village ne grandit pas au-delà des places de la [Maison commune](town-center).

## Comment ça marche
- Elle se [construit](construction) comme tout bâtiment, sur {maison.emprise} m de côté, en bois ou en pierre. En bois (colombages et tuiles roses) : {maison.cout} bois, {maison.pv} points de vie ; un villageois seul la bâtit en {construction.duree_maison} secondes.
- En [pierre](pierre) (murs de granit et toit lilas) : {maison.cout_pierre}, {maison.pv_pierre} points de vie ; un villageois seul la bâtit en {maison.duree_pierre} secondes.
- Terminée, elle donne **{maison.places} places** de [population](population). La Maison commune en donne {jeu.places_depart} ; le village ne dépasse jamais {jeu.population_plafond} habitants, quel que soit le nombre de maisons.
- Un chantier ne donne aucune place : seulement la maison terminée.
- Abîmée, elle se répare comme la Maison commune (voir [la réparation](reparation)). Elle prend feu sous un tiers de ses points de vie.

![La maison en pierre](res://assets/civilizations/bretons/buildings/house/house_stone.png)

![Une maison en feu](res://assets/civilizations/bretons/buildings/house/house_burning.png)

- **Détruite**, ce n'est plus qu'une ruine : ses places disparaissent. Personne ne meurt ni ne part, mais la Maison commune ne produit plus tant qu'il y a plus d'habitants que de places. Un villageois déjà prêt attend dans la file.
- Sans toit ni murs, la ruine laisse voir ceux qui s'y reposaient : ils errent sur ses décombres, toujours à l'abri, jusqu'à la fin de leur repos. Sélectionnez-les et donnez-leur un ordre pour les en faire sortir.

## Ce que ça change
Le village peut grandir : plus d'habitants, c'est plus de récolte et de bâtisseurs.

## Comment en tirer parti
- Bâtissez une maison avant d'être à court de places : la production ne s'arrête pas.
- Protégez vos maisons : en perdre une bloque la production.
