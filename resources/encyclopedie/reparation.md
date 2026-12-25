# Réparer un bâtiment

![La Maison commune endommagée](res://assets/civilizations/bretons/buildings/town_center/town_center_damaged.png)

## Ce que c'est
Un bâtiment qui reçoit des coups s'abîme, et cela se voit. Les villageois peuvent le réparer, très lentement, en payant du bois ; les artisans, dix fois plus vite.

## Comment ça marche
- Au-dessus de {degats.endommage} % de ses points de vie, il est intact.
- Jusqu'à {degats.endommage} %, il est **endommagé** : des tuiles arrachées, des murs fissurés.
- Sous {degats.feu} %, il est **en feu**.

![La Maison commune en feu](res://assets/civilizations/bretons/buildings/town_center/town_center_burning.png)

- À 0, il tombe en **ruine**. Une ruine ne se répare pas.

![La ruine de la Maison commune](res://assets/civilizations/bretons/buildings/town_center/town_center_ruin.png)

- Pour réparer : sélectionnez des villageois, puis clic droit sur le bâtiment abîmé. Ceux qui portent une charge la déposent en arrivant. Sans les matériaux en réserve, l'ordre est refusé tout de suite (« Il faut du bois pour réparer la maison »).
- Un villageois répare {reparation.vitesse} point de vie par seconde : il lui faut {reparation.duree} minutes pour remettre à neuf une [Maison commune](town-center) de {town_center.pv} points de vie. Plusieurs villageois réparent plus vite.
- Un [artisan](artisan) répare {artisan.reparation} points de vie par seconde, dix fois plus vite : {artisan.duree_tc} minutes pour une Maison commune.
- La réparation coûte du [bois](bois), payé au fur et à mesure : 1 bois pour {reparation.pv_par_bois} points de vie, soit {reparation.cout} bois pour une Maison commune remise à neuf depuis zéro. C'est la moitié de ce qu'elle vaut.
- Sans bois, la réparation s'arrête et un message prévient.

## Ce que ça change
La réparation remonte les points de vie ; l'[entretien](entretien) est une autre jauge, qui baisse avec le temps. Le clic droit sur un bâtiment blessé fait les deux : les PV d'abord, puis l'entretien. Un bâtiment intact mais usé s'entretient avec le bouton « Entretenir » de sa fiche.

Un bâtiment réparé tient plus longtemps sous les coups. Un bâtiment en ruine est perdu.

## Comment en tirer parti
- Réparez tôt : un bâtiment en feu est à un tiers de la ruine.
- Gardez un peu de bois en réserve quand le village est menacé.
