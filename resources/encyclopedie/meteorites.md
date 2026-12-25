# La pluie de météorites

## Ce que c'est
Des pierres en feu tombent du ciel sur une zone proche du village. C'est la troisième des [apocalypses](apocalypses), après le [séisme](seisme) et la [tornade](tornade). Sa force va de 1 à 5 ; la zone s'étend sur {meteores.rayon} m par point de force autour de son centre. Elle laisse derrière elle un trésor : le **métal céleste**.

## Comment ça marche
- Quelques secondes avant, des traînées de feu zèbrent le ciel, les bêtes s'enfuient et les oiseaux s'envolent.
- Puis les météorites tombent une à une, à des points tirés au hasard dans la zone : de {meteores.impacts_min} (force 1) à {meteores.impacts_max} (force 5).
- **L'ombre** : {meteores.ombre} s avant chaque impact, un cercle d'ombre cerclé de rouge grandit au sol. C'est le moment d'écarter vos habitants.
- **Le souffle** : de {meteores.souffle_min} m (force 1) à {meteores.souffle_max} m (force 5) autour de l'impact. En plein dessus, les bâtiments perdent {meteores.degats} % de leurs PV par point de force ; la pierre n'en subit que {meteores.pierre} %. Un bâtiment mal entretenu souffre davantage (voir [l'entretien](entretien)), et s'il n'y survit pas, il s'effondre. Les personnages sont blessés de {meteores.blessure} PV par point de force et sonnés un instant. Au bord du souffle, c'est bien moins. Ceux qui sont à l'[abri](abri) ne risquent rien.
- **Le feu** : un arbre tout près de l'impact est arraché ; ceux qui sont à {meteores.feu} m autour prennent souvent feu. Ils brûlent {meteores.feu_duree} s, puis il ne reste qu'une souche : leur bois est perdu.
- **Le cratère** : chaque météorite laisse un cratère de terre brûlée, qui s'efface en {meteores.cratere} minutes. Il ne gêne pas le passage.
- **Le métal céleste** : au fond d'un cratère sur cent, {meteores.metal} environ, et au moins un par pluie, reste un gisement de métal céleste, de {meteores.metal_min} à {meteores.metal_max} unités. C'est une ressource rare, qu'on ne trouve nulle part ailleurs. Un villageois l'extrait à la pioche, comme de l'[or](or), et le rapporte à la Maison commune ou au [camp de mineur](camps) le plus proche. Dès le premier dépôt, il apparaît dans la barre des réserves, à côté de l'or.
- À la fin, un message fait le bilan : impacts, bâtiments touchés et détruits, habitants blessés, arbres arrachés ou en feu, et le métal à extraire.

## Ce que ça change
C'est la seule apocalypse qu'on voit venir point par point : chaque ombre au sol laisse le temps de s'écarter. Et c'est la seule qui apporte une ressource nouvelle. Le métal céleste sert à forger des armes et des armures, une fois la [forge](forge) ouverte par la [recherche](recherche).

## Comment en tirer parti
- L'[observatoire](observatoire) montre la zone longtemps avant : videz-la à temps.
- Aux premières traînées de feu, sonnez l'[alarme](apocalypses) : à l'abri, personne ne risque rien.
- Sinon, sélectionnez ceux qui sont dans la zone et écartez-les des ombres.
- Bâtissez en pierre ce qui compte le plus ; réparez vite après la pluie.
- Envoyez des villageois au fond des cratères dès la fin de la pluie : le métal céleste est rare.
- Voir aussi : [les apocalypses](apocalypses), [le séisme](seisme), [la tornade](tornade), [l'abri](abri), [l'or](or).
