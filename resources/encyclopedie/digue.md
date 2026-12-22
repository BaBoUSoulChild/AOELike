# La digue

## Ce que c'est
Un mur de pierre bas, bâti tuile par tuile, qui protège le village du [tsunami](tsunami).

## Comment ça marche
- Une tuile de digue coûte {digue.cout}, a {digue.pv} PV et occupe {digue.emprise} m de côté. Elle se construit comme les autres [chantiers](construction).
- À la souris, elle se pose en ligne : après une tuile, la suivante est proposée tout de suite ; clic droit ou Échap pour arrêter. Les tuiles voisines se relient en un seul mur.
- Personne ne la traverse, ni les vôtres, ni les animaux, ni les ennemis : on en fait le tour, dès le chantier. Si elle ferme tout le passage, un ordre de l'autre côté est refusé. Un ennemi bloqué l'attaque ; en ruine, elle laisse passer.
- Elle arrête l'eau. Chaque vague lui retire {tsunami.digue_choc} PV par point de force : une digue neuve tient jusqu'à la force {tsunami.digue_tient}. Une digue abîmée ou mal entretenue cède plus vite (voir [l'entretien](entretien)).
- Si elle cède, l'eau passe la brèche, mais va {tsunami.digue_frein} % moins loin. Une digue en ruine n'arrête plus rien.
- Elle ne brûle pas.

## Ce que ça change
La côte devient défendable : derrière une ligne de digues, on peut bâtir près de la mer sans craindre les petites vagues. Contre une très forte, la digue cède mais freine l'eau.

## Comment en tirer parti
- Fermez toute la côte devant le village : l'eau passe par le moindre trou.
- Avant de fermer la ligne, vérifiez que personne ne reste du mauvais côté.
- Réparez-la après chaque vague (voir [la réparation](reparation)).
- Voir aussi : [le tsunami](tsunami), [la mer et les lacs](eau), [la pierre](pierre).
