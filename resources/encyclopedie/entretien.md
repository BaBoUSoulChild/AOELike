# Usure et entretien

![Une maison négligée](res://assets/civilizations/bretons/buildings/house/house_neglected.png)

## Ce que c'est
Tout bâtiment s'use avec le temps, même sans attaque. Deux jauges sont à suivre : les points de vie, qui baissent sous les coups et se [réparent](reparation), et l'**entretien**, de 100 % à 0 %, qui baisse avec le temps et remonte quand on entretient le bâtiment.

## Comment ça marche
- L'usure suit le calendrier : le bois perd {usure.bois_mois} % tous les {temps.vie_mois} mois, la pierre {usure.pierre_mois} %. Un bâtiment fait des deux s'use selon sa composition. {temps.vie_mois} mois durent {usure.mois} minutes de jeu en vitesse normale : {usure.bois_minute} % et {usure.pierre_minute} % par minute.
- De mauvaises fondations l'usent plus vite : jusqu'à {usure.fondations_max} fois plus pour les pires ([construction](construction)).
- **Coefficient de destruction** : plus l'entretien est bas, plus le bâtiment subit de dégâts. ×1 à 100 %, jusqu'à ×{usure.destruction_max} à 0 %. À 50 %, un coup de 10 en fait 20. La fiche du bâtiment l'affiche (« Dégâts subis »).
- Sous {usure.neglige} %, le bâtiment a l'air négligé : couleurs passées, mousse, planches disjointes.
- Sous {usure.menace} %, il perd {usure.perte_pv} % de ses points de vie par minute, et une alerte prévient : « La maison menace de s'effondrer ».
- À 0 %, une alerte laisse {usure.alerte} secondes pour s'écarter, puis il **s'effondre** : il tombe en ruine, et ceux qui sont à moins de 3 m prennent de {usure.degats_min} à {usure.degats_max} points de dégâts selon sa taille. Sa file de production est remboursée.
- **Entretenir** : sélectionnez le bâtiment, puis le bouton « Entretenir » de sa fiche (son prix est écrit dessus). Le plus proche des humains libres y va, un [artisan](artisan) d'abord. Sans les matériaux en réserve, l'ordre est refusé tout de suite. Un bâtiment blessé se répare d'un clic droit : les points de vie d'abord, puis l'entretien. Un villageois le remonte de {usure.villageois} % par minute, un [artisan](artisan) de {usure.artisan} %.
- L'entretien coûte les matériaux du bâtiment (pas l'or) : remettre de 0 à 100 % coûte {usure.cout} % de son prix, payé au fur et à mesure. Sans matériaux, l'entretien s'arrête et un message prévient.
- **Reprendre les fondations** : un artisan peut refaire les fondations d'un bâtiment, pour {usure.reprise} % de son prix. Sélectionnez le bâtiment, puis « Reprendre les fondations ». Une fois fini, les fondations ont la qualité de l'artisan. Si vos artisans ne feraient pas mieux, le bouton est grisé et rien n'est payé ; sans artisan au village, il n'apparaît pas.

## Ce que ça change
Un village qui grandit demande du soin. Un bâtiment négligé tombe vite sous les coups, et finit par s'effondrer sur ses habitants.

## Comment en tirer parti
- Surveillez l'entretien dans la fiche de vos bâtiments ; entretenez avant de passer sous {usure.neglige} %.
- Construisez en pierre ce qui doit durer : elle s'use bien moins vite que le bois.
- Faites bâtir par des artisans, ou faites-leur reprendre les fondations des bâtiments construits par des villageois.
- Gardez des matériaux en réserve pour l'entretien.
