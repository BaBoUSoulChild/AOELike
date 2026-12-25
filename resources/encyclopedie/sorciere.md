# La sorcière

![](res://assets/civilizations/bretons/units/witch/portrait_witch.png)

## Ce que c'est
Une femme qui n'est pas du village. Elle vit seule dans une hutte, au milieu d'une forêt, comme les bêtes sauvages, et lit l'avenir dans la fumée de son chaudron. On ne la fait pas venir : elle s'installe d'elle-même, quelques minutes après le début d'une partie avec des [apocalypses](apocalypses). Son but : retourner les esprits des habitants pour renverser le village.

## Comment ça marche
- Elle s'installe environ {sorciere.apparition} minutes après le début de la partie, au milieu d'une forêt, à {sorciere.distance} mètres au moins de la Maison commune. Un toast dit de quel côté ; un clic dessus mène à sa hutte.
- De temps en temps, toutes les {sorciere.visite_min} à {sorciere.visite_max} minutes environ, elle sort de la forêt et vient au village. Elle y reste {sorciere.duree} secondes et va de personne en personne.
- Elle amadoue ceux qui passent à moins de {sorciere.portee} mètres d'elle. Plus un habitant est intelligent, mieux il lui résiste : un villageois (intelligence {sorciere.villageois}) lui résiste à {sorciere.resiste_villageois} %, un artisan ({sorciere.artisan}) à {sorciere.resiste_artisan} %. Elle a {sorciere.intelligence} d'intelligence. Un villageois est amadoué après environ {sorciere.contact} secondes à son contact.
- Un habitant amadoué perd {sorciere.humeur} points d'[humeur](humeur) et tout son courage : il fuit au lieu de se battre. Il refuse parfois un ordre pénible (jusqu'à {sorciere.refus} % des fois quand elle le tient tout entier). Loin d'elle, il se libère peu à peu, en {sorciere.liberation} minutes environ.
- Quand trop d'habitants sont mécontents, c'est la grève, puis les départs : c'est ainsi qu'elle cherche à renverser le village.
- Elle crie à l'apocalypse : quand une vraie apocalypse approche (environ {sorciere.avance} minutes avant, deux journées de jeu), elle vient l'annoncer au village. Un toast dit quoi, où et dans combien de temps. Elle n'en rate jamais une vraie, mais elle ment aussi : environ {sorciere.fausses} alertes sur 10 sont fausses.
- Une fausse alerte qui passe sans rien met tout le village de mauvaise humeur : {sorciere.rancoeur} points de moins pendant {sorciere.rancoeur_duree} minutes.

## Ce que ça change
La sorcière est à la fois une menace et un avertissement. Ses visites gâtent l'humeur du village, mais ses cris disent aussi ce qui vient : sans elle ni [observatoire](observatoire), plus aucune annonce, seulement les signes naturels quelques secondes avant le choc.

## Comment en tirer parti
- Pour la chasser, sélectionnez des habitants et faites un clic droit sur elle : au premier coup, elle s'enfuit. Elle ne meurt pas.
- Vous pouvez aussi casser sa hutte ({hutte.pv} PV) : clic droit dessus avec des habitants sélectionnés.
- Chassée, ou sa hutte cassée, elle disparaît et s'installe environ {sorciere.absence} minutes plus tard dans une autre forêt, au moins {sorciere.plus_loin} mètres plus loin du village. Plus elle est loin, plus ses visites sont longues à venir.
- Envoyez de préférence vos habitants les plus intelligents (les artisans) au-devant d'elle : ils lui résistent mieux.
- La chasser, c'est aussi perdre ses annonces pour un temps : à vous de choisir quand. Avec un astronome à l'[observatoire](observatoire), vous n'avez plus besoin d'elle.
- Voir aussi : [les apocalypses](apocalypses), [l'humeur](humeur), [le séisme](seisme).
