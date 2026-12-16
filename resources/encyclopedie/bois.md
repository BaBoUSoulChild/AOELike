# Le bois

![Un arbre](res://assets/shared/resources/tree.png)

## Ce que c'est
La première ressource du village. Il sert à produire des villageois et à bâtir.

## Comment ça marche
- Les arbres ont leur vraie taille. Un jeune arbre mesure {arbres.jeune_hauteur} m et donne {arbres.jeune_bois} bois ; un arbre adulte, {arbres.adulte_hauteur} m et {arbres.adulte_bois} bois ; un grand chêne, plus rare, {arbres.chene_hauteur} m et {arbres.chene_bois} bois.
- Clic droit sur un arbre avec des villageois sélectionnés : ils le coupent, puis rapportent le bois au [Town Center](town-center).
- Jusqu'à {ressource.places} villageois travaillent autour d'un même arbre, chacun à sa place.
- À chaque coup de hache, l'arbre tremble. Il s'abîme à mesure qu'on le coupe : entaillé dès le premier coup de hache, penché et dégarni à la moitié de son bois.

![Un arbre entaillé](res://assets/shared/resources/tree_notched.png)

![Un arbre penché](res://assets/shared/resources/tree_leaning.png)

- Au dernier coup, l'arbre tombe et laisse une souche. Le bûcheron prévient : « Attention, ça tombe ! ». Les bûcherons passent d'eux-mêmes à un arbre voisin, à {villageois.voisinage} m au plus ; sinon, ils rapportent leur bois et attendent.

![Une souche](res://assets/shared/resources/tree_stump.png)

## Ce que ça change
Un nouveau villageois coûte {jeu.cout_villageois} bois : le bois fait grandir le village.

## Comment en tirer parti
- Choisissez des arbres proches du Town Center : les allers-retours sont plus courts.
- Envoyez plusieurs villageois sur des arbres voisins : quand l'un est épuisé, ils passent au suivant sans détour.
