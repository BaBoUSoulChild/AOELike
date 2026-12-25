# 8. Les apocalypses

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

Les apocalypses arrivent après la V1 (décision du PO, 16/12) : le socle commun (#60), le séisme 🔵 (#74) et leur prévision (#78) au **Sprint 19** (🟢 livré le 18/12) ; puis, à la demande du PO (décision 89, 20/12 : finir le mode Cataclysme), la tornade (#75, 🟢 livrée le 20/12), la pluie de météorites (#77, 🟢 livrée le 20/12) et le tsunami (#76, 🟢 livré le 21/12, après l'eau sur la carte, #73).

## 8.1 Règles communes (#60)
| Règle | Valeur | Statut |
|---|---|---|
| Déclenchement | Aléatoire : chaque apocalypse a un moment, une zone (épicentre à 120 m au plus de la Maison commune 🟡 ; rarement sur elle, décision du PO du 20/12 : à 40 m au moins 🟡, sauf une fois sur dix 🟡 — un séisme peut donc encore faire perdre la partie, mais rarement), une intensité (magnitude) et une durée. Seulement en Survie, en Conquête et en Village paisible. En mode Cataclysme (demande du PO du 20/12), aucune n'est tirée au sort : le joueur choisit le type, la force et les signes, et la déclenche au centre de l'écran, une à la fois. | 🟢 |
| Fréquence | Réglage « Apocalypses » de l'écran titre : jamais, rares (une toutes les 40 à 60 min), normales (25 à 40), fréquentes (12 à 20) ; jamais avant 20 minutes de jeu 🟡. | 🟢 |
| Prévision | Tant que la sorcière de la forêt est là, elle vient crier chaque vraie apocalypse au village ; avec un astronome à l'observatoire, c'est lui qui l'annonce, 30 min 🟡 avant, avec sa zone et sa force (#78). Sans l'un ni l'autre, seulement les signes naturels, 10 s 🟡 avant : le sol gronde, les bêtes à 60 m 🟡 fuient, les oiseaux s'envolent, l'écran tremble un peu. | 🟢 |
| Alerte | Un toast ; un clic amène la caméra sur la zone, qui clignote sur la mini-carte. | 🟢 |
| Sonner l'alarme | Bouton « Alarme », après « Pause » : tout le monde court à l'abri le plus proche qui a de la place (à 150 m 🟡 au plus), sinon à la Maison commune ; « Fin d'alerte » renvoie chacun à sa tâche, sauf s'il a reçu un autre ordre. | 🟢 |
| Se protéger | Chaque apocalypse a sa parade. Une version simple existe dès le début : l'**abri** (100 bois, 300 PV, 15 places 🟡) et les **fondations renforcées** par un artisan sont en jeu ; la **digue** est en jeu depuis le tsunami (21/12). La bibliothèque les améliore (#85, en jeu : techniques « Fondations renforcées », « Digues », « Abris »). | 🟢 |
| Matériau | Bois ou pierre change la résistance des bâtiments ([tableau](05-batiments.md#bois-ou-pierre)) ; au séisme, le bois ne subit que 60 % 🟡 des dégâts ; à la tornade, c'est l'inverse : la pierre n'en subit que 35 % 🟡. | 🟢 |
| Dégâts aux bâtiments | Multipliés par le coefficient de destruction (entretien) et selon le matériau. | 🟢 |
| Dégâts aux personnages | Au séisme : l'équilibre perdu, et les blessures des effondrements. Ceux qui sont à l'abri ne risquent rien. | 🟢 |
| Dégâts aux ressources | Au séisme, des arbres penchent (ils gardent leur bois) ; ceux que la faille engloutit sont détruits. | 🟢 |
| Effondrements | Un bâtiment détruit blesse les unités proches. | 🟢 |
| Opportunités | Chaque apocalypse laisse des ressources à récolter ; au séisme, des filons d'or et de pierre, et les débris rejetés au bord de la faille. | 🟢 séisme |
| Traces | Au séisme, une faille qui reste toute la partie 🔵 (20/12) ; les répliques, des fissures fines qui s'effacent en 1 minute 🟡. | 🟢 séisme |
| Débogage | Touche F2 : un séisme dans 10 secondes, avec ses signes. | 🟢 |

Réglages : `resources/apocalypses.cfg`. Article de l'encyclopédie : « Les apocalypses ».

## 8.2 Le catalogue
| | Séisme (#74) | Tornade (#75) | Tsunami (#76) | Pluie de météorites (#77) |
|---|---|---|---|---|
| **Ordre** | le premier 🔵 | | le dernier (décision 89), sur la côte (#73) | |
| **Signes** | animaux qui fuient, oiseaux qui s'envolent, léger grondement | naît d'un orage ; ciel qui s'assombrit, vent très fort | la mer se retire, les animaux fuient vers l'intérieur | traînées de feu ; un cercle d'ombre au sol avant chaque impact |
| **Déroulé** | secousse de l'écran selon la magnitude (1 à 5) et la distance à l'épicentre ; répliques plus faibles dans les minutes qui suivent | un tourbillon traverse la carte sur une trajectoire sinueuse, à peu près à la vitesse d'un villageois : on peut lui échapper | une vague envahit la bande côtière, plus ou moins loin selon l'intensité ; l'eau se retire et laisse un sol détrempé qui ralentit | impacts à des points tirés au hasard dans une zone |
| **Bâtiments** | dégâts selon la distance, × coefficient de destruction ; les mal entretenus s'effondrent | lourds dégâts | endommagés | dégâts de zone |
| **Personnages** | perdent l'équilibre, immobilisés quelques secondes | projetés et blessés ; les plus lourds (chevalier) résistent mieux | emportés et gravement blessés | dégâts de zone |
| **Décor** | une faille qui reste, infranchissable, vue en profondeur (paroi en strates de terre jusqu'au gouffre) ; arbres qui penchent | arbres arrachés, débris | ressources submergées un moment | cratères ; arbres qui prennent feu autour |
| **Se protéger** | bon entretien ; le **bois** résiste mieux que la pierre ; fondations renforcées par un artisan ; éloigner les gens des bâtiments fragiles | **abri** ; bâtiments en **pierre** ; haies brise-vent | **digues** 🔵 ; construire loin du rivage ; pierre plutôt que bois ; évacuer | **abri** ; évacuer la zone annoncée par l'observatoire |
| **Opportunité** | **filons** d'or et de pierre le long des brèches 🔵 | **bois déjà coupé** dispersé, à ramasser 🔵 | bois flotté, poissons et coquillages, limon fertile 🔵 | **métal céleste** dans les cratères 🔵 |

Sauf mention 🔵, le contenu de ce tableau est 🔵 proposé. Le séisme est en jeu 🟢 depuis le sprint 19 (voir 8.4), la tornade depuis le 20/12 (voir 8.6), sans les haies brise-vent, la pluie de météorites depuis le 20/12 aussi (voir 8.7), le tsunami depuis le 21/12 (voir 8.8).

## 8.3 Prévoir les apocalypses (#78)
🔵 Ni la sorcière ni l'observatoire ne ratent une vraie apocalypse (100 % de rappel). Les deux peuvent donner de fausses alertes.

| | Sorcière | Observatoire |
|---|---|---|
| Disponible | elle s'installe seule dans la forêt, 5 min après le début 🟢 (#183) | après la technique « Astronomie » (#85), avec un astronome à l'intérieur 🟢 |
| Ce qu'elle annonce | le type et une zone approximative 🔵 | la force et la zone exacte, dessinée en tirets sur la carte et la mini-carte jusqu'au choc 🟢 |
| Délai | 10 min de jeu avant (deux journées) 🟢 | 30 min avant (six journées) 🟢 🟡 |
| Fausses alertes | 4 sur 10 : elle ment pour semer la peur 🟢 (#183) | 1 sur 10 🟢 |

- Toast 🟢 : « La sorcière crie à l'apocalypse : un séisme au nord, d'ici 8 min ».
- Toast de l'observatoire 🟢 : « L'observatoire annonce un séisme de force 3 au nord, d'ici 28 min ». Tant qu'il observe, la sorcière n'annonce plus rien.
- Une fausse alerte se termine sans rien, suivie d'un toast « Fausse alerte » 🟢, et le village est de mauvaise humeur (−15 pendant 3 min 🟡, #183) ; celles de l'observatoire ne fâchent personne 🟢 🟡.
- Le joueur peut alors évacuer, sonner l'alarme, se mettre à l'abri ou entretenir ses bâtiments.

## 8.4 Le séisme dans le jeu (sprint 19)
| Règle | Valeur | Statut |
|---|---|---|
| Magnitude, zone | 2 à 5 ; 24 m de rayon par point de magnitude | 🟢 🟡 |
| Bâtiments | à l'épicentre, 10 % des PV max par point de magnitude, jusqu'à 0 au bord ; × matériau (bois 0,6, pierre 1) × renfort (0,5) × coefficient de destruction ; s'il n'y survit pas, il s'effondre | 🟢 🟡 |
| Personnages | immobiles et vacillants environ 1 s par point de magnitude (moins au bord) ; pas à l'abri | 🟢 🟡 |
| Arbres | 8 % de chances par point de magnitude de pencher | 🟢 🟡 |
| Faille | 🔵 demande du PO du 20/12 (« un cataclysme : il ne faut pas hésiter à faire fort ») : un chemin tiré au hasard à travers l'épicentre, qui serpente sans se replier ; deux bras de 16 m 🟡 par point de magnitude, une ou deux branches dès magnitude 4 ; large de 2 m (magnitude 1) à 3,5 m (magnitude 5) 🟡 ; elle ne se referme jamais | 🟢 |
| Dans la faille | tout est détruit : bâtiments (en ruine, posée sur la faille : décision du PO du 20/12) ; une ferme, qui n'a pas de ruine à montrer, disparaît avec son champ (recette en ligne du 20/12) ; chantiers, arbres, rochers, baies ; les arbres à 8 m 🟡 de ses bords tombent aussi, laissant leur souche (🔵 recette en ligne du 20/12 : en forêt, la faille se voit) ; les personnages qui s'y trouvent y tombent (pas ceux qui sont à l'abri), leur corps reste au bord. Personne ne la traverse plus (cases bloquées pour la recherche de chemin), on ne bâtit plus dessus | 🟢 🔵 |
| Eau | 🔵 demande du PO du 21/12 (« si ça touche l'eau, il faut pouvoir la remplir, ça fera une gorge, telle une rivière ») : la faille entame la rive au lieu de la longer ; si elle touche la mer ou un lac, l'eau y entre et avance à 15 m/s 🟡 jusqu'au bout de ses bras : une gorge pleine d'eau, toujours infranchissable | 🟢 |
| Maison commune | la faille s'arrête devant elle ou la contourne (une tuile de marge) ; un épicentre sous elle fait partir la faille d'à côté. Sans cela, une partie avec objectif serait perdue d'un coup | 🟢 🟡 (choix de Claude, à valider) |
| Débris | rejetés sur les bords, au plus près de ce qu'ils étaient, en tas de 60 🟡 au plus : 60 % 🟡 du bois d'un arbre et de la pierre ou de l'or d'un rocher, 50 % 🟡 des matériaux d'un bâtiment (son prix ; pour un chantier, la part bâtie). Ils se ramassent comme du bois, de la pierre ou de l'or, se traversent, disparaissent vides | 🟢 🟡 |
| Vibrations | en plus des dégâts, elles fragilisent : l'entretien baisse de 5 % 🟡 par point de magnitude à l'épicentre (moins au bord), donc le coefficient de destruction monte | 🟢 🟡 |
| Filons | un filon d'or ou de pierre tous les deux points de magnitude, au bord de la faille | 🟢 🟡 |
| Répliques (fissures) | des fissures fines, qui s'effacent en 1 min | 🟢 🟡 |
| Répliques | une ou deux, magnitude − 2, entre 60 et 180 s après | 🟢 🟡 |
| Secousse de l'écran | selon la magnitude et la distance de la caméra | 🟢 |
| Fondations renforcées | « Renforcer contre les séismes » sur la fiche (s'il y a un artisan, quand les apocalypses sont actives) : 20 % du prix, moitié bois moitié pierre, 10 de chaque au moins ; 25 % du travail ; une fois par bâtiment | 🟢 🟡 |
| Son | 🔵 demande du PO du 20/12 : un grondement grave de 4,5 s aux signes (sourd), au choc et aux répliques, plus fort avec la magnitude (3 dB de moins par point sous 5) et quand la caméra est près ; un fracas quand la faille avale un bâtiment ou des arbres ; la musique : la sirène et la tension aux signes, la musique du séisme au choc pendant 20 s 🟡, puis le calme (voir [13.4](13-musique-et-bruitages.md#134-ce-qui-change-la-musique)) | 🟢 |

## 8.5 La sorcière dans le jeu (sprint 19, refondue par #183)
| Règle | Valeur | Statut |
|---|---|---|
| Qui elle est | Une entité indépendante qui vit dans la forêt ; on ne la produit plus (voir [Humains, 3.6](03-humains.md#36-sorcière-de-la-forêt---en-jeu-78-au-sprint-19-refondue-par-183)) | 🟢 |
| Délai | Quand une vraie apocalypse est à moins de 600 s (deux journées de jeu), elle part la crier au village ; l'annonce tombe à son arrivée | 🟢 🟡 |
| Ce qu'elle dit | le type et la direction depuis le village (« au nord », « tout près du village ») | 🟢 |
| Fausses alertes | 4 sur 10 ; une fausse alerte passée fâche le village | 🟢 🟡 |
| Sans elle | (chassée, ou pas encore là) seulement les signes naturels, 10 s avant | 🟢 |
| Observatoire | avec un astronome à l'observatoire, elle n'a plus rien à annoncer (voir 8.3) ; elle continue d'amadouer les habitants | 🟢 |

## 8.6 La tornade dans le jeu (#75)
| Règle | Valeur | Statut |
|---|---|---|
| Force, zone | 1 à 5 ; le tourbillon balaie 2 m 🟡 autour de lui par point de force | 🟢 🟡 |
| Signes | l'orage éclate (la météo passe à « Orage »), le ciel s'assombrit, les bêtes fuient ; toast « Le ciel s'assombrit… : une tornade se forme » | 🟢 |
| Route | elle touche le sol à l'épicentre et part dans une direction tirée au sort ; elle serpente à 3,5 m/s 🟡, un peu moins vite qu'un villageois (4 m/s) : on peut lui échapper ; près du bord, elle revient vers l'intérieur | 🟢 🔵 |
| Durée | 25 s 🟡 plus 5 s 🟡 par point de force (30 à 50 s) ; elle grandit en 2 s, se défait en 3 s | 🟢 🟡 |
| Bâtiments | sous le tourbillon, 6 % 🟡 de leurs PV max par seconde et par point de force ; × matériau (bois 1, pierre 0,35 🟡) × coefficient de destruction (entretien) ; s'il n'y survit pas, il s'effondre | 🟢 🟡 |
| Personnages | projetés de côté, hors de sa route, à 2 m + 1,5 m 🟡 par point de force, en tournoyant ; blessés de 4 PV 🟡 par point de force ; sonnés 1 s à l'atterrissage ; une seule fois par passage (6 s 🟡) ; le chevalier, plus lourd, deux fois moins (🔵) ; pas ceux qui sont à l'abri | 🟢 🟡 |
| Arbres | arrachés, il reste leur souche | 🟢 |
| Opportunité | 🔵 60 % 🟡 du bois des arbres arrachés retombe, déjà coupé, en tas de 40 🟡 au plus, à quelques mètres de sa trace | 🟢 |
| Bilan | à la fin, un toast : bâtiments touchés et détruits, habitants projetés (et tués), arbres arrachés ; un autre : le bois à ramasser ; le narrateur | 🟢 |
| Son | un hurlement de vent en boucle tant qu'elle est là, plus fort quand la caméra est près ; la musique : alerte aux signes, musique du séisme au contact | 🟢 |
| Mode Cataclysme | un seul cataclysme à la fois : le bouton attend qu'elle se soit dissipée, le panneau dit « Une tornade de force 4 traverse la carte (encore 41 s) » | 🟢 |
| Sauvegarde | une tornade en route reprend là où elle en était (clé `tornades`) | 🟢 |
| Pas encore | les haies brise-vent (proposition), plus fréquente en climat tropical (#72) | ⚪ |

## 8.7 La pluie de météorites dans le jeu (#77)
| Règle | Valeur | Statut |
|---|---|---|
| Force, zone | 1 à 5 ; les météorites tombent dans un rayon de 7 m 🟡 par point de force autour du centre | 🟢 🟡 |
| Signes | des traînées de feu zèbrent le ciel, les bêtes fuient ; toast « Des traînées de feu zèbrent le ciel… : une pluie de météorites approche » | 🟢 |
| Impacts | 3 + 3 🟡 par point de force (6 à 18), à des points tirés au hasard dans la zone, étalés sur 6 s + 2 s 🟡 par point | 🟢 🟡 |
| L'ombre | 2,5 s 🟡 avant chaque impact, une ombre cerclée de rouge grandit au sol : le temps de s'écarter | 🟢 |
| Souffle | 3 m + 0,4 m 🟡 par point de force autour de l'impact ; tout est moins touché au bord (jusqu'à 30 % au bord) | 🟢 🟡 |
| Bâtiments | 10 % 🟡 de leurs PV max par point de force au centre ; × matériau (bois 1, pierre 0,7 🟡) × entretien ; s'il n'y survit pas, il s'effondre | 🟢 🟡 |
| Personnages | blessés de 6 PV 🟡 par point de force au centre, sonnés 1 s ; pas ceux qui sont à l'abri | 🟢 🟡 |
| Arbres | arrachés tout près de l'impact ; à 6 m 🟡 autour, ils prennent feu (60 % 🟡), brûlent 12 s 🟡 puis il reste une souche, le bois est perdu | 🟢 🟡 |
| Cratère | de la terre brûlée et des braises, qui s'efface en 5 min 🟡 ; on passe dessus | 🟢 |
| Opportunité | 🔵 le **métal céleste** : un gisement au fond de 15 % 🟡 des cratères (au moins un par pluie), de 60 à 120 🟡 unités ; il s'extrait à la pioche comme l'or ; il apparaît dans la barre des réserves au premier gisement | 🟢 🟡 |
| Bilan | à la fin, un toast : impacts, bâtiments touchés et détruits, habitants blessés (et tués), arbres arrachés ou en feu ; un autre : le métal à extraire ; le narrateur | 🟢 |
| Son | chaque météorite siffle en tombant puis explose ; la musique : alerte aux signes, musique du séisme quand la pluie commence | 🟢 |
| Mode Cataclysme | bouton « Météorites » ; le bouton attend la fin de la pluie, le panneau dit « Les météorites tombent (encore … s) » | 🟢 |
| Sauvegarde | une pluie en cours reprend là où elle en était, les cratères restent (clés `meteores`, `crateres`) | 🟢 |
| Monnaie | frappée au marché (#87, sprint 25) ; la forge l'utilise depuis #86 | 🟢 |

## 8.8 Le tsunami dans le jeu (#76)
| Règle | Valeur | Statut |
|---|---|---|
| Où | seulement s'il y a une mer (#73) ; jamais sur les lacs. Il frappe la côte face au centre visé (au hasard en partie, au centre de l'écran en mode Cataclysme) | 🟢 |
| Force, côte | 1 à 5 ; une côte de 2 × (30 m + 12 m 🟡 par point de force) de large (84 à 180 m) | 🟢 🟡 |
| Signes | la mer se retire de 2 + 1 🟡 tuile par point de force (9 à 21 m) et laisse le sable à nu ; les bêtes fuient ; toast « La mer se retire… : un tsunami approche » | 🟢 |
| La vague | elle avance à 7 m/s 🟡 (un villageois marche à 4 m/s), anneau de tuiles par anneau de tuiles (voisins par les côtés : l'eau ne passe pas en diagonale entre deux digues) ; elle entre de 6 m + 7,5 m 🟡 par point de force (13,5 à 43,5 m) face à son centre, moins loin vers les bouts (demi-ellipse) ; l'eau reste 6 s 🟡 puis se retire en 6 s 🟡 | 🟢 🟡 |
| Bâtiments | 15 % 🟡 de leurs PV max par point de force, moins loin du rivage ; × matériau (bois 1, pierre 0,5 🟡) × entretien ; s'il n'y survit pas, il s'effondre | 🟢 🟡 |
| Personnages | emportés vers l'intérieur de 2 m + 1 m 🟡 par point de force, blessés de 8 PV 🟡 par point de force ; pas ceux qui sont à l'abri | 🟢 🟡 |
| Arbres | l'eau éteint ceux qui brûlent (météorites) | 🟢 |
| Digue | 🔵 30 pierre, 200 PV par tuile ; la vague lui retire 60 PV 🟡 par point de force × entretien : une digue neuve tient jusqu'à la force 3 ; si elle cède, l'eau passe la brèche en perdant la moitié 🟡 de ce qui lui restait à parcourir | 🟢 🟡 |
| Après | le sol reste détrempé 90 s 🟡 (marche × 0,6 🟡, `Trails.soggy`), une boue qui sèche peu à peu | 🟢 🟡 |
| Opportunité | 🔵 du **bois flotté** (1 + 1 🟡 tas par point de force, 30 bois), des **poissons** (1 + 0,5 🟡 par point, 40 nourriture) et des **coquillages** (#286 : 1 + 0,5 🟡 par point, 20 nourriture 🟡) sur les tuiles libres du rivage | 🟢 🟡 |
| Limon fertile (#285) | 🔵 les fermes du village atteintes par l'eau et encore debout donnent 50 % 🟡 de nourriture en plus pendant 2 mois 🟡 (10 min) ; le champ ne se vide pas plus vite ; pas de cumul d'un tsunami à l'autre ; le temps passe aussi en hiver, quand rien ne pousse | 🟢 🟡 |
| Bilan | quand l'eau se retire, un toast : bâtiments touchés et détruits, habitants emportés (et tués), digues qui ont tenu ou cédé ; un autre : le bois flotté, les poissons et les coquillages ; un autre : les fermes enrichies par le limon ; le narrateur | 🟢 |
| Son | le fracas de la vague (`vague.ogg`) ; la musique : alerte aux signes, musique du séisme au choc | 🟢 |
| Mode Cataclysme | bouton « Tsunami » seulement s'il y a une mer ; le bouton attend que l'eau soit retirée | 🟢 |
| Sauvegarde | un tsunami en cours reprend là où il en était (clé `tsunamis`) ; le temps de limon qu'il reste est gardé avec chaque ferme (clé `limon`) ; les tas laissés sur la plage sont gardés aussi, avec leur dessin (clé `coquillages`) | 🟢 |
| Ports et chantiers navals (#229) | touchés avant tous les autres bâtiments, dégâts × 1,5 🟡 ; aucune digue ne protège le quai | 🟢 🟡 |
| Bateaux (#229) | aux signes, ceux du bord se posent sur le sable et ne bougent plus ; la vague leur retire 40 % 🟡 de leurs PV max par point de force à moins de 15 m de la rive, 5 % 🟡 à plus de 30 m. Celui de la côte qui ne se brise pas (forces 1 et 2) est jeté à terre, de 2 m 🟡 plus 2 m 🟡 par point de force ; son équipage le pousse à l'eau (20 s 🟡 de travail pour une barque, 60 🟡 pour un transport, 80 🟡 pour un navire de guerre, divisées par le nombre à bord). La parade : les envoyer au large avant les signes. Le bilan compte les bateaux touchés, coulés et jetés à terre | 🟢 🟡 |
| Bancs de la côte (#229) | vides pendant 2 min 🟡, puis une fois et demie plus fournis pendant un mois 🟡 | 🟢 🟡 |
| Pas encore | la technique « Digues » (#85) | ⚪ |

## 8.9 Autres idées, à ouvrir en tickets plus tard
Incendie de forêt qui se propage, inondation, sécheresse, blizzard, éruption volcanique, éclipse, épidémie (liée à la santé, #68), nuée de criquets (liée à la nourriture).
