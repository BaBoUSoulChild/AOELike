# Le sanglier

![La charge, en quatre temps](res://assets/shared/animals/boar/boar_attack_e.png)

## Ce que c'est
Un animal sauvage, solide et agressif, qui vit en meute. Tête massive, crinière noire sur l'échine, défenses blanches.

## Comment ça marche
- La carte compte {meute.nombre} meutes de {meute.min} à {meute.max} sangliers, chacune autour d'un arbre : son coin. Ces arbres sont loin du village, à {meute.distance} m au moins de la Maison commune.
- Chaque sanglier erre au pas autour de l'arbre, à {meute.errance} m au plus. Il ne s'en éloigne pas, même si l'arbre est abattu.
- Un sanglier ne bouscule pas un villageois au travail.
- Un humain qui s'approche à {meute.alerte} m de l'arbre : **toute la meute** charge l'humain le plus proche de l'arbre.
- Si sa cible s'éloigne à plus de {meute.laisse} m de l'arbre, ou s'abrite dans la Maison commune, la meute renonce et rentre.
- Attaqué, même de loin, un sanglier n'est jamais seul : toute la meute se défend.
- Il a {sanglier.pv} points de vie, {sanglier.attaque} d'attaque et {sanglier.defense} de défense.
- Quand il charge, il affiche « !! » au-dessus de lui.

## Ce que ça change
Un villageois a {villageois.pv} points de vie : quelques coups de sanglier suffisent à le tuer. Voir [le combat](combat). Les arbres des meutes sont dangereux à couper.

## Comment en tirer parti
- Ne l'attaquez qu'à plusieurs : la meute entière répondra.
- Un sanglier est moins rapide qu'un villageois : celui qui s'enfuit lui échappe, et un [peureux](courage) court s'abriter.
- Abattu, il laisse une carcasse de {sanglier.nourriture} de [nourriture](nourriture).
