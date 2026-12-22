# La pierre

![Une carrière de granit](res://assets/shared/resources/stone_rock.png)

## Ce que c'est
Le granit de Bretagne, taillé dans les carrières. Il sert à bâtir en dur : un bâtiment en pierre coûte plus cher, mais il est plus solide.

## Comment ça marche
- Chaque carrière contient {ressource.quantite} pierre. Un petit groupe de {carte.gisement_rochers} carrières attend entre {carte.gisement_min} et {carte.gisement_max} m du village ; les autres sont loin, dans des zones inhabitées ou autour des [grottes](grotte).
- Clic droit sur une carrière avec des villageois sélectionnés : ils la taillent à la pioche, à grands coups qui font des étincelles, puis rapportent la pierre à la [Maison commune](town-center). Le compteur de pierre est en haut à gauche, à côté du bois.
- Une carrière épuisée reste vide. Les tailleurs passent d'eux-mêmes à une carrière voisine, à {villageois.voisinage} m au plus ; sinon, ils rapportent leur pierre et attendent vos ordres.

![Une carrière épuisée](res://assets/shared/resources/stone_rock_empty.png)

## Ce que ça change
Chaque bâtiment se [construit](construction) en bois ou en pierre. En pierre, il coûte environ {pierre.surcout} % de plus, surtout en pierre (environ un tiers de bois, deux tiers de pierre), son chantier est {pierre.duree} fois plus long, mais il a {pierre.pv} fois plus de points de vie. Une [maison](maison) en pierre : {maison.cout_pierre}.

## Comment en tirer parti
- Commencez en bois, pour grandir vite ; passez à la pierre quand le village a des tailleurs.
- Gardez de la pierre pour réparer : un bâtiment en pierre se répare avec de la pierre.
