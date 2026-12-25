# L'archer

![](res://assets/civilizations/bretons/units/archer/archer.png)

## Ce que c'est
Un tireur en tunique et capuchon vert, l'arc à la main et le carquois au dos. Il frappe de loin, mais il encaisse mal : c'est le contraire du [soldat](soldat).

## Comment ça marche
- La [caserne](caserne) le produit pour {archer.cout}, en {archer.production} secondes. Il occupe une place de [population](population).
- Il a environ {archer.pv} points de vie et {archer.attaque} d'attaque, contre {soldat.pv} et {soldat.attaque} pour un soldat, et aucune défense.
- Il tire une flèche toutes les {archer.cadence} secondes, jusqu'à {archer.portee} m. Il s'arrête dès que sa cible est à portée : il ne court pas au contact.
- **La flèche vole en cloche** et ne blesse qu'à l'arrivée. Si sa cible est tombée entre-temps, elle se plante au sol.
- Elle passe par-dessus les [digues](digue), les murs et l'eau : de la plage, il atteint un [bateau](bateaux) qui passe à portée.
- Rejoint au contact, il sort un **couteau**, qui ne vaut que {archer.couteau} % de son attaque.
- Comme le soldat, il riposte toujours, attaque de lui-même les ennemis qu'il voit quand il est arrêté, et accourt [défendre le village](combat).

## Ce que ça change
Il se paie en nourriture et en bois : une troupe se forme sans or. Et une digue ne protège plus seulement : elle devient un poste de tir.

## Comment en tirer parti
- Postez-le derrière une digue ou une [palissade](palissade), ou derrière des soldats qui retiennent l'ennemi.
- Groupez vos archers et visez la même cible : elle tombe avant d'arriver.
- Faites-le monter sur un [navire de guerre](navire-de-guerre) : à bord, il vaut {guerre.tir_archer} soldat.
- La [forge](forge) l'équipe aussi : un arc plus fort, une armure.
- Contre des archers ennemis, courez dessus : au contact, ils ne valent plus grand-chose.
