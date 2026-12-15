# Usure et entretien

## Ce que c'est
Tout bâtiment s'use avec le temps, même sans être attaqué. Sa jauge d'**entretien** part de 100 % à la fin du chantier et baisse peu à peu. Elle est distincte de ses points de vie : la [réparation](reparation) rend les points de vie, l'entretien rend la jauge.

## Comment ça marche
- Le bois s'use plus vite que la [pierre](pierre) : {usure.bois} % par mois pour le bois, {usure.pierre} % pour la pierre. Un mois dure {usure.mois} minutes de jeu, soit {usure.bois_minute} % et {usure.pierre_minute} % par minute. Un bâtiment de bois et de pierre s'use selon sa composition.
- De mauvaises fondations accélèrent l'usure : ×1 pour des fondations parfaites, jusqu'à ×{usure.fondations} pour les pires. Les fondations dépendent de ceux qui ont bâti : environ {construction.maitrise_villageois} % pour des villageois, {artisan.maitrise} % pour des [artisans](artisan). Le [Town Center](town-center) a des fondations parfaites.
- Sous {usure.neglige} %, le bâtiment a l'air négligé : sa couleur se ternit.
- Sous {usure.menace} %, il menace de s'effondrer : il perd {usure.perte_pv} % de ses points de vie par seconde, et une alerte prévient.
- À 0 %, une dernière alerte, puis il s'effondre {usure.delai} secondes plus tard : il devient une ruine, et ceux qui sont à moins d'une tuile prennent {usure.degats_min} à {usure.degats_max} points de dégâts selon sa taille. Ce qu'il produisait est remboursé.

## Ce que ça change
Plus l'entretien baisse, plus les coups font mal : c'est le **coefficient de destruction**, ×1 à 100 % d'entretien, jusqu'à ×{usure.destruction} à 0 %. À 50 %, un coup de 10 en fait 20. Un bâtiment mal tenu finit par s'effondrer.

## Comment en tirer parti
- Sélectionnez des villageois ou des artisans, puis clic droit sur le bâtiment usé. Ils l'entretiennent à coups de marteau.
- Un villageois rend {entretien.villageois} % par seconde : très, très lent ({entretien.duree_villageois} minutes de 0 à 100 %). Un artisan, {entretien.artisan} % par seconde ({entretien.duree_artisan} minutes).
- L'entretien coûte les matériaux du bâtiment, payés au fur et à mesure : remettre de 0 à 100 % coûte {entretien.cout} % de son prix, hors or. Pour une [maison](maison) en bois : {entretien.cout_maison}. Sans matériaux, l'entretien s'arrête.
- Un bâtiment aux fondations fragiles (sous {reprise.seuil} %) peut être repris par un artisan : le bouton « Reprendre les fondations » de sa fiche coûte {reprise.cout} % de son prix.
- L'artisan libre le plus proche s'y met ; sinon, envoyez-en un d'un clic droit. Le travail vaut {reprise.travail} % de celui du chantier.
- Une fois finie, les fondations prennent la maîtrise des artisans : environ {artisan.maitrise} %.
- Faites bâtir par des artisans ce qui doit durer.
- Gardez un œil sur la fiche des bâtiments : l'entretien passe en orange sous {usure.neglige} %, en rouge sous {usure.menace} %.
- Avant une attaque, entretenez les bâtiments exposés : bien tenus, ils encaissent jusqu'à trois fois mieux.
