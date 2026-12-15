# Le villageois

![](res://assets/shared/units/villager.png)

## Ce que c'est
L'habitant du village. Il récolte le bois, l'or et la [nourriture](nourriture), et peut se battre. Chacun porte un prénom breton, de garçon ou de fille.

## Comment ça marche
- Il récolte toutes les {villageois.rythme} secondes ; à chaque coup, il prend autant que sa force de récolte (environ {villageois.recolte}).
- Il porte jusqu'à {villageois.charge} unités, puis va les déposer au [Town Center](town-center) et revient à la même ressource.
- Quand la ressource est épuisée, il part de lui-même vers la plus proche du même type.
- Envoyé vers une autre ressource, il jette ce qu'il porte au moment de s'y mettre. Envoyé ailleurs, il garde sa charge et la déposera à son prochain passage au Town Center.
- Il a environ {villageois.pv} points de vie. À zéro, il meurt : sa charge est perdue, et son corps reste {combat.cadavre} secondes au sol.

## Ce que ça change
Chaque villageois a ses propres [caractéristiques](caracteristiques), son [courage](courage) et son [humeur](humeur) : deux villageois ne sont jamais tout à fait pareils.

## Comment en tirer parti
- Cliquez sur un villageois pour lire sa fiche et l'entendre dire comment il va.
- Clic droit sur le Town Center : il y dépose aussitôt sa charge, puis attend vos ordres.
