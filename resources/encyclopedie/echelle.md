# L'échelle du monde

## Ce que c'est
Le monde du jeu respecte les vraies proportions : un humain mesure {echelle.humain} m, et les distances, la vue et les vitesses se comptent en mètres.

## Comment ça marche
- Le sol est découpé en carrés de {echelle.tuile} m de côté, vus en losange. Les bâtiments se posent sur ces carrés.
- La carte mesure {echelle.carte_largeur} × {echelle.carte_hauteur} m.
- Une distance se mesure toujours au sol. Vers le haut ou le bas de l'écran, le terrain paraît écrasé : un même pas y semble deux fois plus court.
- Chaque personnage marche à sa vitesse, en mètres par seconde : un [villageois](villageois) à {villageois.vitesse} m/s, aussi vite dans toutes les directions.
- La vue se compte aussi en mètres : un villageois voit à {villageois.vision} m.

## Ce que ça change
Les distances que donnent l'encyclopédie et le narrateur sont des mètres au sol : un abri à {temps.abri} m, une meute qui défend son coin jusqu'à {meute.alerte} m.

## Comment en tirer parti
- Pour juger une distance, comptez les carrés du sol plutôt que les pixels de l'écran.
- Les [caractéristiques](caracteristiques) de chaque personnage montrent sa vitesse et sa vue.
