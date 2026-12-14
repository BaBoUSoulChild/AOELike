# 11. Points à clarifier

[← Sommaire](README.md)

Les questions qui apparaissent au fil des sprints sont rassemblées ici, chacune avec une recommandation. Une fois tranchée, la réponse est reportée dans les pages concernées et dans les tickets, puis la question rejoint le journal des décisions plus bas.

## Questions ouvertes
Les propositions faites pour répondre à la revue du 14 décembre. Elles sont 🟡 dans les pages, en attendant la décision du PO.

| # | Question | Recommandation | Où |
|---|---|---|---|
| 13 | Les conséquences concrètes d'être en souffrance | Les malus de la cause ; −2 % de santé par journée de jeu ; une récupération deux fois plus lente ; aucun gain à l'entraînement ; une humeur en baisse ; un symbole, un toast et une bulle. | [Caractéristiques](02-caracteristiques.md#en-souffrance-68), #68 |
| 14 | Le repos selon le lieu | Dans une maison ×2, avec 5 places par maison ; près du Town Center ×1 ; ailleurs ×0,5 ; la nuit ×1,5. Un personnage épuisé rejoint une maison libre à moins de 5 tuiles. | [Caractéristiques](02-caracteristiques.md#fatigue-65), #65, #90 |
| 15 | Le coût de la réparation | Payante, comme dans Age of Empires II : la moitié des matériaux du bâtiment (bois, pierre ; pas l'or) pour remettre 100 % des PV, payée au fur et à mesure. Sans stock, la réparation s'arrête et un toast prévient. | [Bâtiments](05-batiments.md#réparation-45), #45 |
| 16 | Le rendement du « trop vieux » | Un quart de son rendement normal, comme le plancher des malus. | [Caractéristiques](02-caracteristiques.md#âge-et-expérience-64), #89 |
| 17 | L'animal endormi | Il dort jusqu'à ce que sa fatigue retombe à 50 %. Un coup le réveille, mais il reste épuisé (−30 %). | [Animaux](04-animaux.md#41-ce-que-tous-les-animaux-ont-en-commun), #43, #65 |
| 18 | La couleur des petits | Marcassin roux clair rayé de beige, comme les vrais ; faon tacheté de blanc. | [Animaux](04-animaux.md#marcassin-69), #69 |

## Journal des décisions

### 14 décembre 2026 : première revue de la documentation (PR #92)
Le PO a relu les chapitres 2 à 7. Il valide presque tous les points 🟡, qui passent en 🔵 : ce sont les valeurs de départ, que les tests et la simulation régleront (#67). Ses demandes de changement :

| Sujet | Décision | Où c'est reporté |
|---|---|---|
| Santé de départ | Entre 70 et 90 %, au lieu de 60 à 90 %. | [Caractéristiques](02-caracteristiques.md#23-ce-qui-est-tiré-au-hasard-à-la-création), #68 |
| Repos | Près du Town Center, on se repose bien ; loin, moins bien. Des maisons offrent un repos parfait, avec des places limitées. Valeurs : question 14. | [Caractéristiques](02-caracteristiques.md#fatigue-65), [Maison](05-batiments.md#maison), #65, #90 |
| En souffrance | Ajouter les conséquences réelles : elles sont proposées (question 13). | [Caractéristiques](02-caracteristiques.md#en-souffrance-68), #68 |
| Trop vieux | Il produit encore un minimum, mais il faudra le remplacer. Valeur : question 16. | [Caractéristiques](02-caracteristiques.md#âge-et-expérience-64), [Humains](03-humains.md#38-recrues-et-retraités--sprint-13-89), #89 |
| Apprentissage par la pratique | Le calcul de l'exemple est retenu : gain = potentiel × part du mois passée à l'activité × valeur de départ. | [Caractéristiques](02-caracteristiques.md#âge-et-expérience-64), #64 |
| Destruction et entretien | La destruction l'emporte sur l'entretien, mais un bâtiment mal entretenu est plus fragile. | [Formules](02-caracteristiques.md#25-formules), #55 |
| Animal épuisé | Il s'essouffle, s'allonge et s'endort aussitôt : les humains peuvent en profiter pour l'attaquer. Détail : question 17. | [Animaux](04-animaux.md#41-ce-que-tous-les-animaux-ont-en-commun), #43, #65 |
| Marcassin | Une couleur adaptée, en plus de la taille réduite. Détail : question 18. | [Animaux](04-animaux.md#marcassin-69), #69 |
| Réparation | Pas gratuite. « Gratuite » voulait dire : sans ressources, seulement du temps. Une réparation payante est proposée (question 15). | [Bâtiments](05-batiments.md#réparation-45), #45 |
| Forge | Le métal céleste demande d'abord une technique débloquée. | [Forge](05-batiments.md#forge), #86 |
| Stockage | Si le stock du Town Center atteint une limite, envisager des zones de stockage par ressource. Nouveau ticket au Backlog. | [Ressources](06-ressources.md#61-les-stocks-du-village), [Ferme](05-batiments.md#ferme), #94 |
| Autres idées | Gardées, mais moins prioritaires. | [Bâtiments](05-batiments.md#autres-idées-moins-prioritaires) |
| Vitesse de jeu | Comme dans Age of Empires II : elle accélère tout le jeu, personnages et calendrier ensemble. Cela remplace la décision 4 du 13 décembre sur ce point. | [Cadre](01-cadre-et-principes.md#unités-et-repères), [Temps](07-carte-temps-monde.md#72-le-calendrier-et-les-vitesses-de-jeu-57), #57 |
| Ennemis et alliés | Pour le MVP, des ennemis préconfigurés : les vagues, puis le camp. À terme, la symétrie d'Age of Empires II entre le joueur, ses ennemis et ses alliés, tenus par une IA, et plus tard peut-être par un autre joueur. Nouveau ticket au Backlog. | [Humains](03-humains.md#39-unités-ennemies--sprint-15-56-79), [Ennemi](10-ennemi-savoir-commerce.md#101-lennemi-sprint-15-56), #56, #81, #93 |
| Alimentation | Validée. Déjà couverte par #52, #68 et #71 : pas de nouveau ticket. | [Humains](03-humains.md#31-ce-que-tous-les-humains-ont-en-commun), [Ressources](06-ressources.md#61-les-stocks-du-village) |
| Obstacles et eau | Le PO a demandé une explication, donnée dans la PR. Le point reste 🟡. | [Carte](07-carte-temps-monde.md#71-la-carte), #73 |

### 13 décembre 2026 : les 12 questions de la première version
Le PO a validé toutes les recommandations. Pour la première, il a précisé : on commence avec les Bretons, puis viendront les Vikings et le Japon féodal.

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 1 | Les civilisations du README | On commence avec les **Bretons** ; les Vikings, puis le Japon féodal, viendront ensuite. Le `README.md` et le `CONTRIBUTING_ART.md` sont mis à jour, avec l'atelier comme outil de dessin. | [Cadre](01-cadre-et-principes.md), #91 |
| 2 | La force de récolte | C'est la quantité récoltée par coup. La colonne est doublée : villageois 10, artisan 4, soldat 2, chevalier 2. | [Caractéristiques](02-caracteristiques.md#22-valeurs-de-départ-par-classe), #62 |
| 3 | La population maximale | Une maison ajoute 5 places, jusqu'à 50 au total ; 30 bois. | [Bâtiments](05-batiments.md#maison), #90 |
| 4 | Temps réel ou calendrier | L'âge, la santé, l'alimentation et l'usure suivent le calendrier ; les actions restent en temps réel. Usure : bois −30 % par mois, pierre −12 % par mois. Revu le 14 décembre : la vitesse de jeu accélère tout le jeu. | [Temps](07-carte-temps-monde.md#72-le-calendrier-et-les-vitesses-de-jeu-57), #55, #57 |
| 5 | Le cumul des bonus et malus | Ils se multiplient, avec un plancher à un quart de la valeur normale. | [Formules](02-caracteristiques.md#25-formules), #62 |
| 6 | Garçons et filles | Une chance sur deux pour chaque humain, quelle que soit la classe ; même apparence au début. | [Humains](03-humains.md), #83 |
| 7 | Obtenir la sorcière | Hutte à 75 bois dès le début ; sorcière à 50 or, 1 place, une par hutte. | [Bâtiments](05-batiments.md#hutte-de-sorcière), #78 |
| 8 | Abri, digues, fondations renforcées | Une version simple dès le début ; les techniques de la bibliothèque les améliorent. | [Apocalypses](08-apocalypses.md), [Savoir](10-ennemi-savoir-commerce.md#102-recherche-et-développement), #60, #74, #76, #85 |
| 9 | Les animaux | Espérance de vie de 8 à 12 mois ; lapin 130 px/s, cerf 140 px/s, fuite sur environ 3 tuiles. | [Animaux](04-animaux.md), #51, #69 |
| 10 | Coûts et PV des bâtiments | Le tableau proposé est validé. | [Bâtiments](05-batiments.md#coûts-et-points-de-vie), #53 |
| 11 | Un seul point de dépôt | Le Town Center, tant que la carte fait 20 × 20 tuiles. | [Ressources](06-ressources.md#61-les-stocks-du-village), #53 |
| 12 | Durée des toasts de récolte | 30 secondes pour tous, avec le regroupement des messages identiques. | [Interface](09-interface-et-recits.md), #61 |

Les deux écarts du jeu sans ticket ont aussi été rattachés : le villageois garde sa charge quand on le déplace (#34), et les villageois de départ apparaissent autour du Town Center (#36).

## Écarts connus entre le jeu et les décisions
Ce que fait le jeu en ligne aujourd'hui et qui ne correspond pas encore aux décisions. Tous sont couverts par un ticket.

| Le jeu aujourd'hui | Ce qui est décidé | Ticket |
|---|---|---|
| Un clic droit sur le feuillage d'un arbre donne un déplacement : seule la tuile au pied est cliquable. | Tout le dessin est cliquable. | #33 |
| Le Town Center ne se sélectionne que par sa tuile au sol, et sa sélection est une teinte jaune. | Clic sur tout le bâtiment ; anneau au sol. | #33 |
| Des villageois s'arrêtent après l'épuisement d'une ressource, ou ignorent un ordre de récolte. | Ils repartent vers la ressource la plus proche ; un ordre valide est toujours suivi. | #34 |
| Un villageois qui reçoit un ordre de déplacement perd ce qu'il porte. | Il garde sa charge et la dépose au prochain passage au Town Center. | #34 |
| Un villageois peut être dessiné sur le toit du Town Center. | Derrière le bâtiment, il est caché. | #35 |
| La zone sans ressource est autour du centre de la carte, pas du Town Center ; une ressource peut rester sous l'interface ; l'extérieur de la carte est gris. | Aucune ressource collée au Town Center ni sous l'interface ; extérieur d'une couleur unie sombre. | #36 |
| Les 3 villageois de départ apparaissent au centre de la carte, à 5 tuiles du Town Center. | Ils apparaissent autour du Town Center. | #36 |
| Les villageois s'empilent au même endroit. | Ils se répartissent et restent faciles à sélectionner. | #63 |
| Une seule ligne de texte sert à tout. | Zone d'instructions et toasts de 30 s. | #61 |
| Les chiffres (vitesse, récolte…) sont écrits dans le code. | Une fiche de données par classe. | #62 |
| La population est bloquée à 10. | Le Town Center donne 10 places, chaque maison 5 de plus, jusqu'à 50. | #90 |
