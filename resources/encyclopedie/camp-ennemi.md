# Le camp ennemi

![La caserne ennemie](res://assets/civilizations/bretons/buildings/barracks/enemy_barracks_article.png)

## Ce que c'est
Le mode **Conquête** : des pillards ont dressé leur camp à l'autre bout de la carte, à environ {camp.distance} m du village. Leur **caserne** forme des pillards et, en Normale et en Difficile, quelques [archers](archer), leur **écurie** des chevaliers, et de là partent leurs attaques. Détruisez ces deux bâtiments pour gagner. Si la Maison commune tombe, la partie est perdue.

## Comment ça marche
- Au début de la partie, un message dit dans quelle direction se trouve le camp ; la mini-carte le montre en rouge.
- Le camp n'a pas besoin de ressources : il lance une attaque à intervalles réguliers. En Facile, la première part après {camp.premiere} minutes, puis une toutes les {camp.intervalle} minutes, de plus en plus fortes : {camp.premiere_compo} d'abord, puis jusqu'à {camp.derniere_compo}, et ainsi de suite tant que le camp tient.
- Chaque attaque est annoncée {camp.annonce} secondes avant son départ. Ses pillards marchent sur la Maison commune et frappent ce qu'ils croisent.
- Un bâtiment détruit ne forme plus sa classe : sans écurie, plus de chevaliers ; sans caserne, plus de pillards ni d'archers.
- Une partie des attaques part en barque du **port des pillards**, sur la côte : c'est un [raid par la mer](raid-par-la-mer). Le port détruit, tous viennent à pied.
- Une **[palissade](palissade)** fait le tour du camp, avec deux portes du côté du village. Chaque pieu a {camp.palissade_pv} PV : on peut l'abattre, mais il est plus rapide d'entrer par une porte.
- Des **gardes** surveillent le camp : {camp.gardes_facile} en Facile, jusqu'à {camp.gardes_difficile} en Difficile. Ils attaquent tout ennemi qu'ils voient, mais ne s'éloignent pas à plus de {camp.laisse} m de leur poste. Tant que la caserne tient, elle remplace un garde tombé au bout de {camp.releve} secondes.
- La caserne ennemie a {camp.caserne_pv} PV, l'écurie {camp.ecurie_pv}. Un soldat leur retire {ennemis.soldat_batiment} PV par coup : à plusieurs, ça va vite.
- Pour attaquer un bâtiment ennemi : sélectionnez vos soldats, puis clic droit (ou tap) dessus. Sa fiche dit ce qu'il forme et quand part la prochaine attaque.
- En haut de l'écran, l'objectif montre les bâtiments ennemis encore debout, le temps avant la prochaine attaque et les assaillants en marche.

## Ce que ça change
Il ne suffit plus de tenir : il faut aussi attaquer. Le village doit à la fois se défendre et former une troupe assez forte pour aller loin de la Maison commune.

## Comment en tirer parti
- Bâtissez tôt une [caserne](caserne) : les premières attaques sont petites, mais elles grossissent.
- Envoyez votre troupe juste après le départ d'une attaque : le camp n'a plus que ses gardes, et vos soldats arrêtés près du village s'occupent des assaillants.
- Abattez d'abord l'écurie : les [chevaliers](chevalier) sont les plus dangereux.
- Gardez quelques soldats près de la Maison commune pendant que les autres sont au camp.
