# Le séisme

## Ce que c'est
La terre tremble autour d'un épicentre proche du village. C'est la première des [apocalypses](apocalypses). Sa force, la magnitude, va de {seisme.magnitude_min} à {seisme.magnitude_max} ; la zone touchée s'étend sur {seisme.rayon} m par point de magnitude autour de l'épicentre.

## Comment ça marche
- Quelques secondes avant, le sol gronde, les bêtes s'enfuient et les oiseaux s'envolent. Puis l'écran tremble, d'autant plus fort que la magnitude est grande et que la caméra est près.
- Les bâtiments de la zone perdent, à l'épicentre, {seisme.degats} % de leurs PV par point de magnitude ; moins à mesure qu'on s'en éloigne, rien au bord de la zone.
- Le bois, souple, ne subit que {seisme.bois} % de ces dégâts ; la pierre, qui se fissure, les subit en entier.
- Des fondations renforcées les réduisent encore de {seisme.renfort} %. Un bâtiment mal entretenu en subit jusqu'à trois fois plus (voir [l'entretien](entretien)).
- Un bâtiment qui n'y survit pas s'effondre, et blesse ceux qui sont tout près.
- Les personnages de la zone perdent l'équilibre : ils restent immobiles environ {seisme.etourdi} seconde par point de magnitude. Ceux qui sont à l'[abri](abri) ne sentent rien.
- Chaque arbre de la zone a {seisme.arbres} % de chances par point de magnitude de pencher ; il garde son bois.
- Le sol se fend : les fissures s'effacent en {seisme.fissures} minutes. Le long des fissures s'ouvrent de nouveaux filons d'or et de pierre, à peu près un tous les deux points de magnitude.
- Une ou deux répliques suivent, plus faibles, dans les trois minutes.
- **Renforcer les fondations** : sélectionnez un bâtiment debout : « Renforcer contre les séismes » envoie un [artisan](artisan) au travail. C'est possible dès le début, une fois par bâtiment, seulement dans les parties où les séismes peuvent arriver.
- Le prix : {renfort.part} % du prix du bâtiment, moitié bois, moitié pierre, {renfort.min} de chacun au moins (une maison : {renfort.maison}). Le travail : {renfort.travail} % de celui du chantier.
- La fiche du bâtiment indique « renforcées » à côté des fondations.

## Ce que ça change
Le village ne peut plus bâtir n'importe comment : la pierre résiste mieux aux ennemis, le bois aux séismes. L'entretien et les artisans comptent davantage.

## Comment en tirer parti
- Renforcez d'abord les bâtiments en pierre et les plus chers : la Maison commune, la caserne, l'hôpital.
- Gardez vos bâtiments entretenus : un bâtiment négligé s'effondre bien plus vite.
- Aux premiers grondements, sonnez l'alarme ; après le choc, réparez vite : une réplique peut achever un bâtiment abîmé.
- Allez voir les fissures : de l'or neuf vous y attend parfois.
- Voir aussi : [les apocalypses](apocalypses), [l'abri](abri), [l'entretien](entretien), [la réparation](reparation).
