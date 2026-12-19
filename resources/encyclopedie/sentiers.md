# Les sentiers

![Un sentier, de la terre battue à l'herbe foulée](res://assets/shared/ui/encyclo_sentier.png)

## Ce que c'est
L'herbe s'use là où l'on passe souvent. Peu à peu, les allées et venues de vos humains dessinent des sentiers entre la Maison commune, les arbres et les mines : la carte raconte où vit le village.

## Comment ça marche
- Chaque fois qu'un personnage (humain ou animal) entre sur une tuile, elle compte un passage.
- Après {sentiers.foulee} passages, l'herbe est **foulée** : couchée, plus claire.
- Après {sentiers.sentier} passages, c'est un **sentier** : la terre apparaît, avec quelques cailloux.
- Après {sentiers.terre} passages, c'est de la **terre battue**.
- Les bords suivent le terrain, sans dessiner les tuiles.
- Une tuile où personne n'est passé depuis {temps.vie_mois} mois repousse d'un état : la terre battue redevient sentier, puis herbe foulée, puis herbe.

## Ce que ça change
Sur un sentier ou de la terre battue, on marche {sentiers.vitesse} % plus vite. L'herbe foulée ne change rien. Les sentiers montrent aussi les chemins que prennent vos humains.

## Comment en tirer parti
- Plus vos humains font le même trajet, plus il devient rapide.
- Un long sentier entre la Maison commune et une ressource lointaine dit que vos villageois marchent beaucoup : des ressources plus proches leur feraient gagner du temps.
