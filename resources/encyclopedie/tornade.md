# La tornade

## Ce que c'est
Un tourbillon de vent qui descend d'un orage et traverse la carte. C'est la deuxième des [apocalypses](apocalypses), après le [séisme](seisme). Sa force va de {tornade.magnitude_min} à {tornade.magnitude_max} ; le tourbillon balaie {tornade.rayon} m autour de lui par point de force.

## Comment ça marche
- Quelques secondes avant, le ciel s'assombrit, l'orage éclate (voir [la météo](meteo)), le vent se lève, les bêtes s'enfuient et les oiseaux s'envolent.
- Puis le tourbillon touche le sol et part dans une direction tirée au sort. Il serpente, à {tornade.vitesse} m/s, un peu moins vite qu'un villageois ({tornade.villageois} m/s) : **on peut lui échapper**. Il ne sort jamais de la carte : près du bord, il revient vers l'intérieur.
- Il dure de {tornade.duree_min} s (force 1) à {tornade.duree_max} s (force {tornade.magnitude_max}), puis se défait.
- **Les arbres** sous le tourbillon sont arrachés : il ne reste que leur souche.
- **Les bâtiments** sous le tourbillon perdent {tornade.degats} % de leurs PV par seconde et par point de force. La pierre résiste : elle n'en subit que {tornade.pierre} % ; le bois est arraché. Un bâtiment mal entretenu en subit jusqu'à trois fois plus (voir [l'entretien](entretien)). Un bâtiment qui n'y survit pas s'effondre.
- **Les personnages** sous le tourbillon sont projetés à {tornade.projection} m, plus {tornade.projection_par} m par point de force, en tournoyant ; ils retombent sonnés, blessés de {tornade.blessure} PV par point de force. Les plus lourds résistent mieux : le [chevalier](chevalier) vole deux fois moins loin et n'est blessé que de moitié. Ceux qui sont à l'[abri](abri) ne risquent rien.
- **Le bois semé** : {tornade.bois_seme} % du bois des arbres arrachés retombe, déjà coupé, le long de son passage, en tas de {tornade.tas} au plus. Un villageois les ramasse comme du bois ; un tas se traverse, et disparaît une fois vide.
- Quand elle se dissipe, un message fait le bilan : bâtiments touchés et détruits, habitants projetés, arbres arrachés, bois à ramasser.
- Un hurlement de vent l'accompagne, plus fort quand la caméra est près.

## Ce que ça change
Contre la tornade, la pierre vaut mieux que le bois : c'est l'inverse du séisme. Un village tout en bois souffre beaucoup ; un village tout en pierre souffre du séisme. Et la tornade bouge : on a le temps de voir où elle va.

## Comment en tirer parti
- Dès que le ciel s'assombrit, sonnez l'[alarme](apocalypses) : à l'abri, personne ne risque rien.
- Sinon, regardez sa route et écartez vos habitants de son chemin : elle va un peu moins vite qu'eux.
- Bâtissez en pierre ce qui compte le plus, et gardez vos bâtiments entretenus.
- Après son passage, envoyez des villageois ramasser le bois semé : c'est du bois sans hache. Puis réparez ce qui est abîmé.
- Voir aussi : [les apocalypses](apocalypses), [le séisme](seisme), [l'abri](abri), [l'entretien](entretien), [la météo](meteo).
