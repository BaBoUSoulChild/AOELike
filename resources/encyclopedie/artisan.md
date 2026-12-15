# L'artisan

![L'artisan : chemise bleue et tablier de cuir](res://assets/shared/units/artisan.png)

## Ce que c'est
Le bâtisseur de métier. On le reconnaît à sa chemise bleue et à son tablier de cuir. Comme tous les humains, il sait tout faire : récolter, bâtir, réparer, se battre. Mais il excelle dans le bâtiment et peine ailleurs.

## Comment ça marche
- Le [Town Center](town-center) le produit en {artisan.production} secondes, pour {artisan.cout}. Il occupe une place de [population](population).
- Sa force de construction est de {artisan.construction}, contre {villageois.construction} pour un villageois : il bâtit dix fois plus vite. Seul, il élève une [maison](maison) en {artisan.duree_maison} secondes.
- Il [répare](reparation) {artisan.reparation} points de vie par seconde : un Town Center remis à neuf en {artisan.reparation_duree} minutes.
- Ses fondations sont solides : environ {artisan.maitrise} %, contre {construction.maitrise_villageois} % pour un villageois. Elles comptent pour l'[usure](usure) du bâtiment.
- Il [entretient](usure) les bâtiments dix fois plus vite qu'un villageois ({entretien.artisan} % par seconde), et lui seul sait reprendre des fondations fragiles.
- Il récolte peu à la fois (environ {artisan.recolte} par coup, contre {villageois.recolte}) et se bat mal (attaque {artisan.attaque}).
- Comme le villageois, il est courageux ou peureux, au hasard.

## Ce que ça change
Un bâtiment fait par des artisans dure bien plus longtemps qu'un bâtiment fait par des villageois : il s'use moins vite, et un bâtiment bien entretenu résiste mieux aux coups.

## Comment en tirer parti
- Gardez vos villageois à la récolte, et confiez le bâtiment aux artisans.
- Un artisan pour bâtir, des villageois en renfort : le chantier va plus vite, mais les fondations sont moins bonnes.
- Il faut de l'[or](or) pour le produire : envoyez tôt quelques villageois à la mine.
