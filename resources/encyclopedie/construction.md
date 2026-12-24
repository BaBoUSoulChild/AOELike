# Construire un bâtiment

![Le chantier : les fondations](res://assets/shared/buildings/site_foundation.png)

## Ce que c'est
Tous les humains savent bâtir. Un bâtiment se pose en chantier, puis les bâtisseurs le montent à coups de marteau. La qualité de leur travail décide de la solidité de ses fondations.

## Comment ça marche
- Sélectionnez un ou plusieurs villageois ou [artisans](artisan) : le menu **Construire** s'affiche à gauche, avec le prix de chaque bâtiment. Un bâtiment trop cher est grisé. Un soldat ou un chevalier peut bâtir aussi, mais ce n'est pas son métier : le menu est rangé sous « Autres tâches ▸ » dans sa fiche.
- Chaque bâtiment existe **en bois** ou **en pierre** : deux boutons, deux prix. La [pierre](pierre) coûte plus cher et bâtit plus lentement, mais le bâtiment est plus solide.
- Choisissez un bâtiment : son fantôme suit la souris. Il est vert si l'emplacement est libre, rouge sinon (ressource, autre bâtiment, bord de la carte). Clic pour poser, clic droit ou Échap pour renoncer. Au doigt : un tap pour placer, puis le bouton vert « ✓ Poser », en bas de l'écran (il est gris si l'emplacement est refusé), ou « ✕ Annuler » pour renoncer.
- Le prix est payé à la pose. Les villageois sélectionnés se mettent aussitôt au travail.
- Un chantier passe par les **fondations**, puis l'**échafaudage** à partir de la moitié, puis le bâtiment terminé. Ses points de vie montent avec l'avancement.

![L'échafaudage](res://assets/shared/buildings/site_scaffold.png)

- Chaque bâtisseur fournit, par seconde, autant de travail que sa force de construction. Une maison demande {construction.travail_maison} de travail : un villageois seul la bâtit en {construction.duree_maison} secondes, un [artisan](artisan) en {artisan.duree_maison} ; plusieurs vont plus vite.
- Pour aider un chantier : sélectionnez des villageois et faites un clic droit dessus.
- **Fondations** : chaque bâtisseur a une maîtrise de {construction.maitrise} % par point de construction et d'intelligence. Un villageois arrive à environ {construction.maitrise_villageois} %, un artisan à {artisan.maitrise} %. La qualité du bâtiment est la moyenne des maîtrises, pondérée par le travail de chacun.
- **Annuler** : sélectionnez le chantier, puis « Annuler le chantier ». Vous récupérez la part du prix qui n'est pas encore bâtie : un chantier fait à 40 % rend 60 % du prix. Le travail fourni compte pour l'expérience des bâtisseurs.

## Ce que ça change
La fiche du bâtiment dit si ses fondations sont « simples » ou « solides » ; la bulle d'aide donne le chiffre exact. De bonnes fondations font un bâtiment qui s'use moins vite. Un bâtiment construit par des villageois est fragile ; confiez les chantiers importants à des artisans.

## Comment en tirer parti
- Mettez plusieurs bâtisseurs sur un chantier pressé.
- Annulez tôt un chantier mal placé : on récupère presque tout.
