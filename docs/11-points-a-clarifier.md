# 11. Registre des décisions

[← Sommaire](README.md)

Ce registre rassemble toutes les décisions du PO : celles qui restent ouvertes, et celles qui sont prises. Chaque question ouverte porte un numéro, une recommandation et les pages et tickets concernés. Les questions sont soumises au PO une par une, ou par petits lots. Une fois tranchée, la réponse est reportée dans les pages et dans les tickets, puis la question passe dans le journal des décisions, plus bas.

Les sprints continuent de mettre à jour leurs propres pages. Ce registre ne sert qu'à arbitrer.

## Questions ouvertes

### Valeurs proposées à la revue du 14 décembre
Elles sont 🟡 dans les pages, en attendant la décision du PO.

| # | Question | Recommandation | Où |
|---|---|---|---|
| 13 | Les conséquences concrètes d'être en souffrance | Les malus de la cause ; −2 % de santé par journée de jeu ; une récupération deux fois plus lente ; aucun gain à l'entraînement ; une humeur en baisse ; un symbole, un toast et une bulle. | [Caractéristiques](02-caracteristiques.md#en-souffrance-68), #68 |
| 14 | Le repos selon le lieu | Dans une maison ×2, avec 5 places par maison ; près du Town Center ×1 ; ailleurs ×0,5 ; la nuit ×1,5. Un personnage épuisé rejoint une maison libre à moins de 5 tuiles. | [Caractéristiques](02-caracteristiques.md#fatigue-65), #65, #90 |
| 15 | Le coût de la réparation | Payante, comme dans Age of Empires II : la moitié des matériaux du bâtiment (bois, pierre ; pas l'or) pour remettre 100 % des PV, payée au fur et à mesure. Sans stock, la réparation s'arrête et un toast prévient. **En jeu depuis #45, tel que proposé** (Town Center : 1 bois pour 6 PV) : à valider en jouant. | [Bâtiments](05-batiments.md#réparation-45), #45 |
| 16 | Le rendement du « trop vieux » | Un quart de son rendement normal, comme le plancher des malus. | [Caractéristiques](02-caracteristiques.md#âge-et-expérience-64), #89 |
| 17 | L'animal endormi | Il dort jusqu'à ce que sa fatigue retombe à 50 %. Un coup le réveille, mais il reste épuisé (−30 %). | [Animaux](04-animaux.md#41-ce-que-tous-les-animaux-ont-en-commun), #43, #65 |
| 18 | La couleur des petits | Marcassin roux clair rayé de beige, comme les vrais ; faon tacheté de blanc. | [Animaux](04-animaux.md#marcassin-69), #69 |

### Comportement des personnages
| # | Question | Recommandation | Où |
|---|---|---|---|
| 21 | Formes féminines des classes : « Soldate » et « Chevalière » ? (« Villageoise » et « Artisane » sont déjà en jeu.) | Oui, « Soldate » et « Chevalière », comme pour les deux autres classes. | [Humains](03-humains.md), #46, #47, #83 |
| 22 | Le prénom dans les toasts : « Nolwenn est morte » plutôt que « Une villageoise est morte » ? | Oui pour les morts et les naissances, où le prénom donne de l'émotion. Pas pour les toasts de récolte, regroupés. | [Interface](09-interface-et-recits.md), #61, #83 |
| 23 | Ressource épuisée : la suivante est cherchée à **4 tuiles** au plus, jamais dans la zone d'alerte d'une meute (#102, provisoire). | Garder 4 tuiles et l'évitement des meutes. Un bosquet ou une forêt reste exploité sans aide, sans longue traversée. | [Humains](03-humains.md#comportement-en-jeu), #102 |
| 24 | Bosquet de baies (#103, provisoire) : **6 buissons de 125**, à 3 à 5 tuiles du Town Center, à plus de 7 tuiles d'une meute. | Garder ces valeurs : 750 de nourriture sûre, comme dans Age of Empires II. La suite vient avec les fermes (#71). | [Ressources](06-ressources.md#buisson-de-baies), #103, #71 |

### Valeurs du sprint 10 (construction, maison, pierre, artisan, entretien)
Proposées dans la PR #113, en jeu, à valider en jouant.

| # | Question | Recommandation | Où |
|---|---|---|---|
| 25 | Le chantier : travail de la maison 60 (un villageois seul en 1 minute, l'artisan en 6 s) ; ×1,5 en pierre ; échafaudage à 50 % du travail ; un chantier démarre à 1 PV. | Valider. La recette du 15/12 a mesuré environ 70 s pour une maison de villageois, ce qui laisse le temps de voir les étapes. | [Bâtiments](05-batiments.md), #53, #70 |
| 26 | La maîtrise d'un bâtisseur : (force de construction + intelligence) × 5 %, soit villageois 25 %, artisan 80 %, soldat 20 %, chevalier 30 %. | Valider : elle colle aux repères donnés par le PO, et l'artisan vaut son prix. | [Caractéristiques](02-caracteristiques.md), #53, #54 |
| 27 | Le prix de la pierre : 1,25 fois le bois, dont un tiers en bois, pour 1,5 fois plus de PV et de travail. Les carrières : 8 sur la carte, 50 pierre chacune. | Valider. Avec 400 pierre sur la carte, on bâtit une quinzaine de maisons en pierre : assez pour le MVP, à revoir quand les autres bâtiments arriveront. | [Bâtiments](05-batiments.md), [Ressources](06-ressources.md), #70 |
| 28 | Le rythme de l'usure : un mois = 30 minutes de jeu tant que le calendrier n'existe pas. Le Town Center tombe à 0 en 100 minutes sans entretien, une maison de villageois en 40 minutes. | Valider pour le MVP. Le calendrier (#57) prendra le relais ; on réglera alors la durée du mois. | [Bâtiments](05-batiments.md), #55, #57 |
| 29 | L'entretien : sous 25 %, −5 % de PV par minute ; alerte 5 s avant l'effondrement ; 0,1 % par seconde et par point de construction (villageois 6 %/min, artisan 60 %/min) ; coût 20 % des matériaux. | Valider. | [Bâtiments](05-batiments.md), #55 |
| 30 | La reprise des fondations : la moitié du travail du chantier, pour un quart du prix. La recette a montré qu'elle peut ne rien apporter et coûter quand même (#114). | Garder les valeurs. Griser le bouton quand l'artisan ne ferait pas mieux, avec la raison au survol (« L'artisan ne ferait pas mieux : 77 % »). | [Bâtiments](05-batiments.md), #55, #114 |
| 31 | Un Town Center en ruine ne donne plus de places. | Valider : perdre le Town Center doit coûter cher, comme une maison détruite. | [Bâtiments](05-batiments.md), #90 |

### Dessins et carte
| # | Question | Recommandation | Où |
|---|---|---|---|
| 32 | Les dessins tirés par script (arbre, Town Center abîmé, chantier, maison en bois et en pierre, carrière, artisan, bâtiments négligés, combat du villageois, sanglier, baies) sont des brouillons. Sont-ils acceptables en attendant des retouches ? | Les garder en jeu. Le PO retouche dans l'atelier ceux qui le gênent ; aucun sprint n'attend les dessins. | [Atelier pixel art](https://claude.ai/artifact/DvB9kKxoECaPWKbKv9Jgwa) |
| 33 | Obstacles et eau : le PO a demandé une explication (PR #92), le point est resté 🟡. | Faire contourner l'eau par une vraie recherche de chemin, puis ajouter gués et ponts. À trancher quand #73 sortira du Backlog. | [Carte](07-carte-temps-monde.md#71-la-carte), #73 |

### Propositions des sprints à venir
Les chapitres 7 à 10 décrivent le temps, la météo, les apocalypses, l'ennemi, la recherche et le commerce. Leurs valeurs 🟡 seront soumises au PO au lancement de chaque sprint, par petits lots, plutôt que toutes maintenant.

## Journal des décisions

### 15 décembre 2026, registre des décisions (PR #116)
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 20 | Un courageux attaqué reçoit un ordre de déplacement : obéit-il, ou riposte-t-il d'abord ? | Comme dans Age of Empires II : **l'ordre de déplacement passe avant la riposte**. Il part sans se retourner ; une fois arrivé, s'il est encore attaqué, il riposte. Aujourd'hui il riposte : écart à corriger. | [Humains](03-humains.md#comportement-en-jeu), #46 |

### 15 décembre 2026, recette du sprint 9 (#108)
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| — | La vitesse de réparation, jugée lente à la recette (0,5 PV/s par villageois) | Inchangée : l'artisan (5 PV/s) est là pour réparer vite. Le coût reste la question 15. | [Bâtiments](05-batiments.md#réparation-45), #108 |

### 14 décembre 2026, en relisant le sprint 5 (PR #95)
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 19 | Un villageois porte du bois et reçoit un ordre sur de l'or : que devient sa charge ? | Comme dans Age of Empires II : il va directement à l'or et jette son bois quand il commence à miner. | [Humains](03-humains.md#comportement-en-jeu), #34 |
| — | Un objet qui n'a pas encore de dessin | Un simple rectangle de la bonne couleur, en attendant le dessin. | [Cadre](01-cadre-et-principes.md#les-principes-voulus-par-le-po) |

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
| Un courageux attaqué riposte, même si on lui ordonne de partir. | L'ordre de déplacement passe avant la riposte (question 20). | #46 |
