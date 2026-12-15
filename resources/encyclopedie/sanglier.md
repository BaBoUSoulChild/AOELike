# Le sanglier

![La charge, en quatre temps](res://assets/shared/units/boar_attack_e.png)

## Ce que c'est
Un animal sauvage, solide et agressif, qui vit en meute. Tête massive, crinière noire sur l'échine, défenses blanches.

## Comment ça marche
- La carte compte {meute.nombre} meutes de {meute.min} à {meute.max} sangliers, chacune autour d'un arbre : son coin. Ces arbres sont loin du village, à {meute.distance} tuiles au moins du Town Center.
- Chaque sanglier erre au pas autour de l'arbre, à {meute.errance} tuile au plus. Il ne s'en éloigne pas, même si l'arbre est abattu.
- Un sanglier ne bouscule pas un villageois au travail.
- Il n'attaque jamais le premier. Attaqué, il charge son agresseur.
- Il a {sanglier.pv} points de vie, {sanglier.attaque} d'attaque et {sanglier.defense} de défense.
- Quand il charge, il affiche « !! » au-dessus de lui.

## Ce que ça change
Un villageois a {villageois.pv} points de vie : quelques coups de sanglier suffisent à le tuer. Voir [le combat](combat).

## Comment en tirer parti
- Ne l'attaquez qu'à plusieurs.
- Abattu, il laisse une carcasse de {sanglier.nourriture} de [nourriture](nourriture).
