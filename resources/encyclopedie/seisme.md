# Le séisme

## Ce que c'est
La terre tremble autour d'un épicentre proche du village. C'est la première des [apocalypses](apocalypses). Sa force, la magnitude, va de {seisme.magnitude_min} à {seisme.magnitude_max} ; la zone touchée s'étend sur {seisme.rayon} m par point de magnitude autour de l'épicentre.

## Comment ça marche
- Quelques secondes avant, le sol gronde, les bêtes s'enfuient et les oiseaux s'envolent. Puis l'écran tremble, d'autant plus fort que la magnitude est grande et que la caméra est près.
- **La faille** : le choc ouvre dans le sol un chemin tiré au hasard, qui traverse l'épicentre : deux bras de {seisme.faille} m par point de magnitude (jusqu'à {seisme.faille_max} m de bout en bout), et une ou deux branches à partir de magnitude 4. Elle est large de {seisme.largeur_min} m à {seisme.largeur_max} m selon la magnitude, et **ne se referme jamais**.
- Tout ce qui est sur son chemin est détruit : les bâtiments tombent en ruine (une ferme disparaît avec son champ), les arbres et les rochers sont engloutis, les personnages qui s'y trouvaient y tombent. Les arbres à {seisme.arbres_abattus} m de ses bords tombent aussi et laissent leur souche : même en forêt, la faille se voit. Seuls ceux qui sont à l'[abri](abri) en réchappent. La faille s'arrête devant la [Maison commune](town-center), ou la contourne.
- Personne ne la traverse plus : les chemins en font le tour, et l'on ne bâtit plus dessus.
- **La gorge** : une faille qui arrive au bord de l'[eau](eau) (la mer, un lac) ne longe pas la rive, elle l'entame. L'eau s'y engouffre et avance dans le trou à {seisme.remplissage} m par seconde, jusqu'au bout de ses bras et de ses branches : la faille devient une gorge pleine d'eau, comme le lit d'une rivière. Elle reste infranchissable, et l'on ne bâtit pas dessus. Une faille qui frôle la rive se remplit aussi.
- Sur ses bords, elle rejette des **débris** à ramasser, en tas de {seisme.tas} au plus : {seisme.debris_ressource} % du bois d'un arbre ou de la pierre et de l'or d'un rocher engloutis, {seisme.debris_batiment} % des matériaux d'un bâtiment englouti (du bois pour une maison de bois, de la pierre pour une maison de pierre). Un villageois les ramasse comme du bois ou de la pierre ; un tas se traverse, et disparaît une fois vide.
- Les vibrations abîment les bâtiments de la zone : à l'épicentre, ils perdent {seisme.degats} % de leurs PV par point de magnitude ; moins à mesure qu'on s'en éloigne, rien au bord de la zone.
- Elles les **fragilisent** aussi : leur entretien baisse de {seisme.fragilise} % par point de magnitude à l'épicentre. Un bâtiment fragilisé subit plus de dégâts ensuite (voir [l'entretien](entretien)) : réparez et entretenez vite.
- Le bois, souple, ne subit que {seisme.bois} % de ces dégâts ; la pierre, qui se fissure, les subit en entier.
- Des fondations renforcées les réduisent encore de {seisme.renfort} %. Un bâtiment mal entretenu en subit jusqu'à trois fois plus (voir [l'entretien](entretien)).
- Un bâtiment qui n'y survit pas s'effondre, et blesse ceux qui sont tout près.
- Les personnages de la zone perdent l'équilibre : ils restent immobiles environ {seisme.etourdi} seconde par point de magnitude. Ceux qui sont à l'[abri](abri) ne sentent rien.
- Chaque arbre de la zone a {seisme.arbres} % de chances par point de magnitude de pencher ; il garde son bois.
- Au bord de la faille s'ouvrent de nouveaux filons d'or et de pierre, à peu près un tous les deux points de magnitude.
- Une ou deux répliques suivent, plus faibles, dans les trois minutes. Elles ne font que des fissures fines, qui s'effacent.
- **Renforcer les fondations** : sélectionnez un bâtiment debout : « Renforcer contre les séismes » envoie un [artisan](artisan) au travail. C'est possible dès le début, une fois par bâtiment, seulement dans les parties où les séismes peuvent arriver.
- Le prix : {renfort.part} % du prix du bâtiment, moitié bois, moitié pierre, {renfort.min} de chacun au moins (une maison : {renfort.maison}). Le travail : {renfort.travail} % de celui du chantier.
- La fiche du bâtiment indique « renforcées » à côté des fondations.

## Ce que ça change
Le village ne peut plus bâtir n'importe comment : la pierre résiste mieux aux ennemis, le bois aux séismes. L'entretien et les artisans comptent davantage. Et la carte change pour de bon : une faille peut couper un chemin vers la forêt ou la mine, et allonger les trajets.

## Comment en tirer parti
- Renforcez d'abord les bâtiments en pierre et les plus chers : la Maison commune, la caserne, l'hôpital.
- Gardez vos bâtiments entretenus : un bâtiment négligé s'effondre bien plus vite.
- Aux premiers grondements, sonnez l'alarme ; après le choc, réparez vite : une réplique peut achever un bâtiment abîmé.
- Aux premiers grondements, éloignez vos habitants de l'épicentre : la faille ne pardonne pas.
- Après le choc, envoyez des villageois ramasser les débris : le bois et la pierre des bâtiments perdus reviennent en partie au village, et de l'or neuf attend parfois au bord de la faille.
- Voir aussi : [les apocalypses](apocalypses), [l'abri](abri), [l'entretien](entretien), [la réparation](reparation).
