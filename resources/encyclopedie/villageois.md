# Le villageois

![](res://assets/civilizations/bretons/units/villager/villager.png)

## Ce que c'est
L'habitant du village, produit à la [Maison commune](town-center) pour {jeu.cout_villageois}. Il récolte le bois, l'or et la [nourriture](nourriture), et peut se battre. Chacun porte un prénom breton, de garçon ou de fille.

## Comment ça marche
- Il récolte toutes les {villageois.rythme} secondes ; à chaque coup, il prend autant que sa force de récolte (environ {villageois.recolte}).
- Il porte jusqu'à {villageois.charge} unités, puis va les déposer à la [Maison commune](town-center) et revient à la même ressource.
- Quand la ressource est épuisée, il passe de lui-même à la plus proche du même type, si elle est à {villageois.voisinage} m au plus et hors de la zone d'une meute. Sinon, il rapporte ce qu'il porte à la Maison commune et attend vos ordres : il ne traverse jamais seul la carte.
- Envoyé vers une autre ressource, il jette ce qu'il porte au moment de s'y mettre. Envoyé ailleurs, il garde sa charge et la déposera à son prochain passage à la Maison commune.
- Un villageois qui n'a plus rien à faire (ni récolte, ni chantier, ni déplacement, et qui ne se repose pas) est **inactif**. Les **jumelles**, au bout du bandeau des ressources, comptent tous vos personnages ; leur ligne « Inactifs » compte les villageois et les [artisans](artisan) inactifs, et se grise quand tout le monde travaille.
- Il a environ {villageois.pv} points de vie. À zéro, il meurt : sa charge est perdue, et son corps reste {combat.cadavre} secondes au sol.
- Rarement, le personnage que vous produisez se révèle être un [intellectuel](intellectuel).

## Ce que ça change
Chaque villageois a ses propres [caractéristiques](caracteristiques), son [courage](courage) et son [humeur](humeur) : deux villageois ne sont jamais tout à fait pareils.

## Comment en tirer parti
- Cliquez sur un villageois pour lire sa fiche et l'entendre dire comment il va.
- Clic droit sur la Maison commune : il y dépose aussitôt sa charge, puis attend vos ordres.
- Un clic sur les jumelles déroule une ligne par métier. La ligne « Inactifs », ou la touche virgule, sélectionne le prochain villageois inactif et centre la vue sur lui ; cliquez encore pour passer au suivant. Les autres lignes font de même pour tous les villageois, les artisans, les soldats ou les chevaliers. Jetez-y un œil de temps en temps : un villageois qui attend, c'est de la récolte perdue.
