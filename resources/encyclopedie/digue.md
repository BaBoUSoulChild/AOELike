# La digue

## Ce que c'est
Un mur de pierre bas, bâti tuile par tuile, qui protège le village du [tsunami](tsunami).

## Comment ça marche
- Une tuile de digue coûte {digue.cout}, a {digue.pv} PV et occupe {digue.emprise} m de côté. Elle se construit comme les autres [chantiers](construction).
- Elle se pose en ligne, sans repasser par le menu : un clic par tronçon, ou cliquer-glisser pour tirer toute une ligne ; clic droit ou Échap pour arrêter. Au doigt, « Poser » avance le tronçon suivant tout seul, et un tap plus loin tire la ligne jusque-là. Les bâtisseurs passent d'un tronçon à l'autre. Les tuiles voisines se relient en un seul mur.
- La **porte de digue** ({digue.porte_cout}) laisse passer vos habitants, pas les animaux ni les ennemis, et arrête l'eau comme un tronçon. À vous de choisir : posez-la à la place d'un tronçon, ou posez-la d'abord et raccordez les tronçons de chaque côté.
- Personne ne la traverse, ni les vôtres, ni les animaux, ni les ennemis : on en fait le tour, dès le chantier. Si elle ferme tout le passage, un ordre de l'autre côté est refusé. Un ennemi bloqué l'attaque ; en ruine, elle laisse passer, jusqu'à ce qu'un tronçon neuf prenne sa place.
- Elle arrête l'eau. Chaque vague lui retire {tsunami.digue_choc} PV par point de force : une digue neuve tient jusqu'à la force {tsunami.digue_tient}. Une digue abîmée ou mal entretenue cède plus vite (voir [l'entretien](entretien)).
- Si elle cède, l'eau passe la brèche, mais va {tsunami.digue_frein} % moins loin. Une digue en ruine n'arrête plus rien.
- Elle ne brûle pas.

## Ce que ça change
La côte devient défendable : derrière une ligne de digues, on peut bâtir près de la mer sans craindre les petites vagues. Contre une très forte, la digue cède mais freine l'eau.

## Comment en tirer parti
- Fermez toute la côte devant le village : l'eau passe par le moindre trou.
- Mettez une porte dans une ligne fermée, pour garder l'accès à la plage.
- Réparez-la après chaque vague (voir [la réparation](reparation)).
- Voir aussi : [le tsunami](tsunami), [la mer et les lacs](eau), [la pierre](pierre).
