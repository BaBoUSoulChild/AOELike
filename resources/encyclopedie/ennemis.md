# Les ennemis

![Un soldat ennemi, aux couleurs de son camp](res://assets/shared/units/soldier.png)

## Ce que c'est
D'autres camps veulent la perte de votre village. Leurs soldats et leurs chevaliers sont les mêmes que les vôtres, avec les mêmes forces et les mêmes règles, mais ils portent la couleur de leur camp : le rouge.

## Comment ça marche
- Un ennemi attaque vos personnages et vos bâtiments, chantiers compris. Les sangliers, eux, ne s'en prennent jamais aux bâtiments.
- Contre un mur, une épée porte mal : un coup ne retire que {ennemis.degats_batiments} % de ses dégâts habituels. Un soldat retire {ennemis.soldat_batiment} points de vie au bâtiment à chaque coup, un chevalier {ennemis.chevalier_batiment}. Le Town Center en a {ennemis.town_center_pv}.
- Vos soldats et vos chevaliers sont **vigilants** : arrêtés, ils attaquent d'eux-mêmes tout ennemi qu'ils voient, jamais la faune.
- Un villageois attaqué réagit selon son [courage](courage) : il riposte ou court s'abriter dans le Town Center.
- Un bâtiment attaqué vous est signalé par une alerte ; la mini-carte montre les ennemis en rouge.
- En mode Survie, ils arrivent par [vagues](vagues). Si le Town Center tombe, la partie est perdue.

## Ce que ça change
Le combat suit les règles de toujours : chaque coup retire l'attaque, moins la défense de celui qui le reçoit (voir [le combat](combat)). Un ennemi n'a ni faim ni fatigue : il ne vit pas au village.

## Comment en tirer parti
- Postez vos soldats près du Town Center : vigilants, ils accueilleront l'ennemi.
- Pendant le combat, envoyez des villageois [réparer](reparation) le bâtiment attaqué.
- Attaquez à plusieurs : les coups s'additionnent.
