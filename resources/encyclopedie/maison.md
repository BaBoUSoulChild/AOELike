# La maison

![La maison bretonne, en bois](res://assets/shared/buildings/house.png)

## Ce que c'est
Une petite maison bretonne : soubassement de granit, murs à colombages, toit de chaume. Elle loge les habitants : sans maison, le village ne grandit pas au-delà des places du [Town Center](town-center).

## Comment ça marche
- Elle se [construit](construction) comme tout bâtiment, pour {maison.cout} bois, avec {maison.pv} points de vie. Un villageois seul la bâtit en {construction.duree_maison} secondes.
- Terminée, elle donne **{maison.places} places** de [population](population). Le Town Center en donne {jeu.places_depart} ; le village ne dépasse jamais {jeu.population_plafond} habitants, quel que soit le nombre de maisons.
- Un chantier ne donne aucune place : seulement la maison terminée.
- Abîmée, elle se répare comme le Town Center (voir [la réparation](reparation)). Elle prend feu sous un tiers de ses points de vie.

![Une maison en feu](res://assets/shared/buildings/house_burning.png)

- **Détruite**, ce n'est plus qu'une ruine : ses places disparaissent. Personne ne meurt ni ne part, mais le Town Center ne produit plus tant qu'il y a plus d'habitants que de places. Un villageois déjà prêt attend dans la file.

## Ce que ça change
Le village peut grandir : plus d'habitants, c'est plus de récolte et de bâtisseurs.

## Comment en tirer parti
- Bâtissez une maison avant d'être à court de places : la production ne s'arrête pas.
- Protégez vos maisons : en perdre une bloque la production.
