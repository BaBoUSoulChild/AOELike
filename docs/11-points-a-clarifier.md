# 11. Registre des décisions

[← Sommaire](README.md)

Ce registre rassemble toutes les décisions du PO : celles qui restent ouvertes, et celles qui sont prises. Chaque question ouverte porte un numéro, une recommandation et les pages et tickets concernés. Les questions sont soumises au PO une par une, ou par petits lots. Une fois tranchée, la réponse est reportée dans les pages et dans les tickets, puis la question passe dans le journal des décisions, plus bas.

Les sprints continuent de mettre à jour leurs propres pages. Ce registre ne sert qu'à arbitrer.

## Questions ouvertes
Toutes les questions posées jusqu'au 15 décembre sont tranchées. Restent à soumettre au prochain formulaire :

| Sujet | Proposition actuelle | Où |
|---|---|---|
| Emprise de la caserne et de l'écurie | 2 × 2 tuiles | [Bâtiments](05-batiments.md#caserne), #46, #47 |
| Travail du chantier de l'écurie | 450 (un artisan seul en 45 s) | [Bâtiments](05-batiments.md#écurie), #47 |
| Taille du sanglier | Affiché à 80 %, à mi-hauteur d'un villageois | [Animaux](04-animaux.md), #41 |
| Zones de stockage | Une zone par ressource quand la Maison commune atteint une limite | [Ressources](06-ressources.md#61-les-stocks-du-village), #94 |
| Panneau de sélection à venir | Âge, potentiel, santé, boutons s'entraîner et retraite | [Interface](09-interface-et-recits.md#panneau-de-sélection), #64, #68, #89 |
| Son | Ambiance, voix, musique des apocalypses (la musique et les bruitages sont en jeu, décision 86) | [Carte et temps](07-carte-temps-monde.md#77-le-son-59), [Musique](13-musique-et-bruitages.md), #59 |
| Premières techniques, marchands de passage, ordre des échanges | Voir le chapitre | [Savoir et commerce](10-ennemi-savoir-commerce.md), #85, #87 |
| Encyclopédie | Thèmes à venir ; page web lisible sans jouer | [Interface](09-interface-et-recits.md#lencyclopédie-84), #84 |
| Tutoriel : la caserne coûte plus que le bois restant | Réglé par l'audit de la V1 (#169) : 100 bois offerts au départ du tutoriel, en plus des 70 or ; la phrase « Il manque encore … bois » reste pour qui dépense ailleurs (`resources/tutoriel.cfg`, clés `bois` et `manque`) | [Interface](09-interface-et-recits.md#le-tutoriel-149), #169 |
| Vitesse du calendrier | Pendant l'audit, l'horloge a semblé avancer moins vite que le temps réel (point 17). Le PO chronomètre le tutoriel avant tout ticket. | [Monde](07-carte-temps-monde.md), audit de la V1 |
| Valeurs du sprint 19 (apocalypses) | Abri 15 places ; séisme : 10 % des PV par point de magnitude, bois ×0,6, renfort ×0,5 (20 % du prix), répliques, filons ; sorcière : intelligence 12, fausses alertes −3 points par point d'intelligence, −1 par mois, plancher 15 % ; hutte et abri en bois seulement. À régler en jouant. | [Apocalypses](08-apocalypses.md#84-le-séisme-dans-le-jeu-sprint-19), [HANDOFF](HANDOFF.md) |
| Le camp ennemi (sprint 20) | Un troisième mode, « Conquête », plutôt qu'un camp ajouté à la Survie : le camp remplace les vagues. Camp à 210 m, attaque annoncée 1 min avant, gardes relevés en 90 s ; Normale : première attaque à 9 min puis toutes les 4 min 30, jusqu'à 6 pillards et 3 chevaliers. Pour valider : jouer une Conquête. | [Ennemi](10-ennemi-savoir-commerce.md#le-camp-ennemi-80), `resources/camp_ennemi.cfg`, #80 |
| Défense du village (décision 85) | 100 m proposés : un soldat les parcourt en 27 s, avant qu'un pillard ait entamé la Maison commune ; 200 m couvriraient un tiers de la carte et videraient les camps de bûcheron éloignés. À régler dans `resources/distances.cfg`, `[village] defense`. | [Humains](03-humains.md) |
| La sorcière de la forêt (sprint 21) | Installation à 5 min et 60 m ; visites toutes les 4 à 8 min, 60 s ; emprise à 6 m (un villageois amadoué en 15 s), humeur −25, refus jusqu'à 50 % ; 4 alertes sur 10 fausses, −15 d'humeur après une fausse ; chassée, 4 min d'absence et 40 m plus loin. Pour valider : jouer une partie avec des apocalypses. | [Humains](03-humains.md#36-sorcière-de-la-forêt---en-jeu-78-au-sprint-19-refondue-par-183), `resources/sorciere.cfg`, #183 |
| Pêche et marine (sprint 23) | Choix de Claude à confirmer en jouant : emprises carrées (port 3 × 3, chantier naval 4 × 4 au lieu de 2 × 3 et 3 × 4) ; un ordre sur la terre débarque tout le monde ; seuls des soldats (et des archers depuis #248) arment le navire de guerre ; réparation à quai automatique, à moitié prix ; bateaux posés sur le sable dès les signes du tsunami ; « Construction navale » à 300 de savoir, bien moins que les autres techniques (1 500 à 3 000). | [Bateaux](07-carte-temps-monde.md#78-les-bateaux-sprint-23-223-à-229), [Pêche](06-ressources.md#pêche) |
| Valeurs réglées en jeu aux sprints 12 et 13 | Heure du lever et du coucher, froid et météo des saisons, plafond de la faune, santé, souffrance à l'entraînement, seuils de l'humeur, rendement de la moisson | [Caractéristiques](02-caracteristiques.md), [Animaux](04-animaux.md), [Bâtiments](05-batiments.md#ferme), [Carte](07-carte-temps-monde.md) |
| Boutons de pose au doigt (#207) | Choix de Claude à confirmer au téléphone : « ✓ Poser » en vert et « ✕ Annuler » en rouge sourd, 60 pixels de haut, en bas au centre ; « Poser » est grisé quand l'emplacement est refusé. | [Interface](09-interface-et-recits.md) |
| Limon fertile (décision 51, #285) | Choix de Claude à confirmer en jouant : 50 % de nourriture en plus pendant 2 mois (10 minutes), sans vider le champ plus vite ; pas de cumul ; le temps passe aussi en hiver, quand rien ne pousse. | [Bâtiments](05-batiments.md#ferme), `resources/apocalypses.cfg` |
| Coquillages (décision 51, #286) | Choix de Claude à confirmer en jouant : 1 tas, plus 1 pour 2 points de force, de 20 nourriture chacun (moitié d'un tas de poissons). | [Ressources](06-ressources.md#opportunités-du-tsunami), `resources/apocalypses.cfg` |
| Valeurs de l'or, de la pierre et du marché (décisions 100 et 101) | 3 rochers de chaque vers 50 m, le reste à 120 m au moins ; marché : 20 or contre 75 bois ou 60 nourriture (100 et 80 avant le sprint 26), +15 % par achat, baisse en 2 minutes. À régler en jouant. | [Ressources](06-ressources.md), [Bâtiments](05-batiments.md#marché) |
| Valeurs de l'archer (décision 102) | 50 nourriture et 40 bois, 12 s ; 30 PV, attaque 5, 18 m, une flèche toutes les 1,8 s ; couteau à 40 % ; 1,5 soldat à bord du navire de guerre ; archers ennemis : aucun en Facile, 1 à 3 par vague en Normale (dès la 6ᵉ) et en Difficile (dès la 5ᵉ). À régler en jouant. | [Humains](03-humains.md#larcher-248-décision-102) |
| Valeurs du raid par la mer (décision 105) | Barque de 300 PV à 2,8 m/s, 6 ennemis à bord ; vagues 3 et 5 par la mer en Facile (mêmes compositions qu'avant), 3, 5, 7, 9 en Normale, 3, 5, 6, 8, 10 en Difficile ; en Conquête, un port ennemi sans gardes, qui ne compte pas pour la victoire. À régler en jouant. | [Ennemi](10-ennemi-savoir-commerce.md#le-raid-par-la-mer-230) |

| Le chapitre 2 de l'Histoire (décisions 111 à 113) | Choix de Claude à confirmer en jouant : 6 navires, 40 lances ; Bao grogne à 15 m de Kevin et se cache à 12 m du guide ; le guide masqué lui fait peur sans qu'on dise pourquoi ; temps de lecture d'une réplique (1,5 s, plus 0,055 s par lettre) ; le reste de l'histoire est écrit, pas encore en jeu. | [Interface](09-interface-et-recits.md#le-chapitre-2-de-lhistoire), `resources/histoire.cfg` |
| La digue et le débarquement (#269, quêtes 3 et 4) | Choix de Claude à confirmer en jouant : la digue se pose d'un seul tap ; les trois marées sont un décor, on ne peut pas perdre la quête, mais les lances percent la digue et volent 80 pierres par barque (« un peu plus dur », PO du 23/12) ; barques de 420 PV, une toutes les 6 secondes, 16 secondes au pied du mur. Mesuré : trois brèches et 240 à 320 pierres avec les seuls archers, 160 pierres avec le navire de guerre ; Kevin vient après trois barques repoussées. | [Interface](09-interface-et-recits.md#le-chapitre-2-de-lhistoire), `resources/histoire.cfg` |
| Corentin, l'îlot, la ville pillée et la sorcière (#269, quêtes 5 à 8) | Choix de Claude à confirmer en jouant : dix baies et 9 secondes de soin ; toute l'armée part pour l'îlot, sans choix ; quatre tentes de 420 PV (environ 12 secondes chacune avec l'armée) ; toute la pierre et le métal sont pris, pas l'or ; les trois réparations sont gratuites et prennent 15 à 30 secondes chacune ; la quête 8 se passe la nuit suivante. | [Interface](09-interface-et-recits.md#le-chapitre-2-de-lhistoire), `resources/histoire.cfg`, `resources/ilot.cfg` |
| Le duel, la digue en rond et le départ (#269, quêtes 9 à 11) | Choix de Claude à confirmer en jouant : Ewen part avec trois soldats seulement ; deux navires gris de 420 PV, écartés à la moitié (10 à 15 secondes chacun) ; le duel dure un peu moins de vingt secondes et ne se perd pas ; 180 secondes pour 24 tronçons (il en faut environ 70) ; la vague ne blesse personne ; 600 or contre 600 pierres, sans passer par les prix du marché. | [Interface](09-interface-et-recits.md#le-chapitre-2-de-lhistoire), `resources/histoire.cfg` |
| Le monde ouvert (décision 113, #270) | Choix de Claude à confirmer en jouant : sept compagnons au plus ; un lieu quitté est figé ; les techniques suivent Ewen, les réserves restent sur place ; Port-Héron se visite avant que l'histoire n'y mène. Le troisième lieu, choisi par le PO le 23/12, est en jeu : l'îlot aux pierres, avec la quête 6. | [Interface](09-interface-et-recits.md#la-carte-du-monde), `resources/monde.cfg` |

Les dessins marqués « brouillon » 🟡 restent en jeu en attendant les retouches du PO dans l'atelier (décision 32) : ce ne sont pas des questions.
| Le mode Histoire (décisions 103 et 104) | Choix de Claude à confirmer en jouant : graine 344, place de la ville, ni repas ni usure, recherche 6 fois plus vite, jour 5 fois plus lent, 8 gardes, plafond de 120 habitants ; Ewen : cape rouge, 220 PV, attaque 14, ne meurt pas ; blason d'or sur rouge | [Interface](09-interface-et-recits.md#le-mode-histoire) |

## Journal des décisions

### 26 décembre 2026, le sprint 26
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 123 | Que contient le sprint 26 ? | « Go sprint 26 » : le cours de l'offre et de la demande (demande du PO du 25/12) et les impôts, qui prolongent #87. Les valeurs et la façon de garder les données (l'écart et la courbe dans la sauvegarde, la rareté recalculée) sont des choix de Claude 🟡. | [Commerce](10-ennemi-savoir-commerce.md#le-cours-des-ressources-sprint-26), #314 |
| 124 | Les nouveaux prix sont-ils justes, et le marché peut-il s'effondrer ? | « Il faut faire des simulations pour être sûr. On peut imaginer un crash du marché basé sur le contexte du jeu : guerre, attaque, peur. » Les simulations ont fait baisser les prix de base à 75 bois et 60 nourriture. Le krach vient de la peur ; ses valeurs sont des choix de Claude 🟡. | [Le krach](10-ennemi-savoir-commerce.md#le-krach-sprint-26), [résultats](../tools/balance/resultats/marche.md) |
| 125 | De quelle couleur sont les pièces ? | « Pièce bleue, ça ne marche pas trop. Couleur logique. » Elles sont dorées, tirant sur le cuivre, avec une étoile claire ; les pépites d'or restent jaunes et le métal céleste bleu : il se dore une fois fondu. | [Ressources](06-ressources.md) |

### 25 décembre 2026, l'intellectuel
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 121 | Qui apprendra la langue du peuple ancien ? | Un intellectuel : « 1 chance sur 100 quand on crée un villageois », « aucune capacité artisan et combat : châtain clair et des lunettes rondes et fines », « sa place est dans les lieux adaptés ». Dans l'Histoire, il apparaîtra au bon moment. « Plus la population du village augmente, plus les chances d'avoir un intellectuel augmentent. » La progression (1 % jusqu'à 10 habitants, 5 % à 50) est une proposition de Claude 🟡. | [Humains](03-humains.md#lintellectuel--2512-décision-121) |
| 122 | Qui peut être intellectuel, et que vaut-il ? | « Lorsque tu crées un personnage quelconque et il finit par être un intellectuel ». « Il s'isole s'il n'est pas pris en charge ». Sa recherche est « 100 fois plus rapide qu'un villageois ». Compris par Claude : cela se révèle dès sa création 🟡. | [Humains](03-humains.md#lintellectuel--2512-décision-121) |

### 25 décembre 2026, le sprint 25
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 120 | Que contient le sprint 25, et quand le lancer ? | Les trois tickets proposés, lancés le jour même : ranger les dessins par civilisation (#91, première tâche), la monnaie et les marchands de passage (#87, première partie), les sons de la nature (#59, en partie). Une seule PR finale, que le PO essaie et fusionne. Reportés : les impôts, les autres villages, les voix. | [HANDOFF](journal/sprints-24-a-26.md#sprint-25--ranger-et-commercer-297-2512), #297 |

### 25 décembre 2026, le sprint 24
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 118 | Que contient le sprint 24 ? | Les trois tickets proposés : la palissade du village (#193), l'observatoire (#78) et la marche animée avec une charge (#48). Le rangement des assets (#91) attend le sprint 25. | [HANDOFF](journal/sprints-24-a-26.md#sprint-24--défendre-et-prévoir-292-2512), #292 |
| 119 | Lancer le sprint 24 ? | Oui, le 25/12 : les trois tickets développés d'une traite, une seule PR finale que le PO essaie et fusionne. | [HANDOFF](journal/sprints-24-a-26.md#sprint-24--défendre-et-prévoir-292-2512), #292 |

### 24 décembre 2026, le sprint pilote
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 117 | Un sprint peut-il avancer tout seul ? | Essai choisi par le PO : une tâche planifiée passe toutes les 2 heures, traite un ticket, le fait relire par une nouvelle session, puis passe au suivant. Rien ne va dans `main` avant la PR finale, que le PO essaie et fusionne. Tickets : #207, #285, #286. | [HANDOFF](journal/marine-et-histoire.md#sprint-pilote-287-2412), #287 |

### 23 décembre 2026, le chapitre 2 de l'Histoire
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 116 | Comment marquer les seuils de sa force ? | « Pourquoi pas mettre des levels sur les héros pour déterminer les seuils » : huit niveaux, gagnés avec les quêtes 🟡 (choix de Claude : pas aux combats, pour garder le chapitre 1 court et l'équilibre des chapitres), visibles sur la fiche d'Ewen. | [Interface](09-interface-et-recits.md#le-mode-histoire) |
| 115 | Faut-il allonger le chapitre 1 ? | « Si on est d'accord que le chapitre 1 c'est le tuto il faut le garder court. » : six à huit minutes, ni scène ni quête en plus. | [Interface](09-interface-et-recits.md#le-mode-histoire) |
| 114 | Ewen devient-il plus fort au fil de l'histoire ? | Demande du PO : un « personnage qui devient plus fort et plus expérimenté au fur et à mesure des chapitres ». « Oui les 4 corrections » de l'audit, dont celle-ci : de 60 points de vie et 5 d'attaque au début à 220 et 14 à la fin. Chapitre 1 en jeu le 23/12 ; chaque chapitre ajoute ses paliers. | [Interface](09-interface-et-recits.md#le-mode-histoire) |
| 113 | L'histoire se passe-t-elle sur une seule carte ? | « Je me demande si on est arrivé sur un open world que je trouve très intéressant. […] il va falloir persister le village d'Ewen, le village de Kevin, et différents et principaux lieux qui vont être utiles durant l'histoire. Je valide. » : chaque lieu est gardé et se retrouve comme on l'a laissé. En jeu le 23/12, avec la ville d'Ewen et Port-Héron. | [Interface](09-interface-et-recits.md#la-carte-du-monde), #270 |
| 112 | Que pense Bao de Kevin ? | « Bao ressent les choses et n'aime pas Kevin et va grogner à chaque fois que Kevin s'approche. » À sa première apparition, Bao est énervé et Ewen lui demande de se calmer. | [Interface](09-interface-et-recits.md#le-chapitre-2-de-lhistoire), #269 |
| 111 | Que se passe-t-il après la ville ennemie, et sur quel ton ? | Kevin, jeune chef blond venu de loin avec ses troupes, veut l'épée, le métal et de la pierre ; Ewen refuse. « Un jeu comique dans les dialogues » : Ewen abuse du second degré et change de sujet « d'un coup de vent » ; Kevin prend tout au premier degré, ne comprend jamais et s'offusque vite. Onze quêtes écrites, validées par le PO. | [Interface](09-interface-et-recits.md#le-chapitre-2-de-lhistoire), #269 |

### 22 décembre 2026, la vue du mode Histoire
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 110 | Que fait Bao quand Ewen ne bouge plus ? | « Quand Ewen ne bouge plus et que Bao est à 2 mètres d'un autre personnage, il lui saute dessus, ce qui génère des dégâts de 1 %. Il suffit que je prenne Ewen et l'éloigne pour que cela s'arrête. » Il ne tue personne : « on bloque au dernier point de vie ». Amis comme ennemis. | [Interface](09-interface-et-recits.md#le-mode-histoire), #267 |
| 109 | Qui accompagne Ewen ? | « Bao, le chiot de Ewen, croisé labrador. Il le suit partout avec son collier bleu. À intégrer dans l'histoire, la narration. Pour l'instant il ne fait que suivre partout. » | [Interface](09-interface-et-recits.md#le-mode-histoire), #266 |
| 108 | Comment retrouver Ewen quand on change de quête ? | « Refaire un zoom sur lui, un coucou et un dézoom qui va permettre de le recentrer à chaque fois. » : à chaque nouvelle quête, de près, coucou, recul, puis le but. | [Interface](09-interface-et-recits.md#le-mode-histoire), #264 |
| 107 | À quelle distance suivre Ewen ? | « Il faudrait prévoir des dézooms en arrière, histoire de voir Ewen se déplacer et ses objectifs. Juste le zoom est fait quand on se focus sur Ewen (temporairement). » : la vue recule pour montrer Ewen et son but, et ne se rapproche que quelques secondes. | [Interface](09-interface-et-recits.md#le-mode-histoire), #261 |

### 22 décembre 2026, le raid par la mer
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 105 | Faire venir l'ennemi par la mer ? | « Oui […] Que tu fasses le raid ennemi » : des vagues en barques en Survie, un port pour le camp ennemi en Conquête, que les navires de guerre du joueur interceptent. | [Ennemi](10-ennemi-savoir-commerce.md#le-raid-par-la-mer-230), #230 |
| 106 | Le film du raid convient-il ? | « Top la vidéo mais attention les bateaux se passent à travers, pas de manœuvre d'évitement ou blocage » : tous les bateaux, de tous les camps, s'évitent ou se bloquent. | [Monde](07-carte-temps-monde.md#78-les-bateaux-sprint-23-223-à-229) |

### 22 décembre 2026, le mode Histoire
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 104 | Quel est le fil de l'histoire ? | « On suit l'aventure de Ewen le jeune guerrier qui découvre la ville à travers des quêtes. » Il aide exceptionnellement villageois, artisans et soldats à toutes les étapes, et l'histoire se centre sur lui. Il est brun ; son blason est un lionceau. | [Interface](09-interface-et-recits.md#le-mode-histoire) |
| 103 | Comment montrer tout le jeu à quelqu'un qui ne le connaît pas ? | Un mode Histoire : une partie où tout est déjà prêt (maisons en pierre, au moins 10 soldats de chaque type, port, bateaux, village au travail), puis de petites missions. La graine peut être bloquée, la ville et la nature imposées en dur. Une première version d'abord, pour la tester « au plus tôt » ; les autres missions suivent. | [Interface](09-interface-et-recits.md#le-mode-histoire) |

### 22 décembre 2026, les archers
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 102 | La trajectoire en cloche du navire de guerre pour des arcs à terre ? | « Oui les archers » : une flèche commune (#247), puis l'archer (#248). Lancé d'un « Go » le 22/12. Les flèches passent par-dessus les murs et l'eau ; le navire de guerre prend des archers. | [Humains](03-humains.md#larcher-248-décision-102), #247, #248 |

### 22 décembre 2026, l'or et la pierre
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 100 | La pierre et l'or suffisent-ils pour une bonne ville et une bonne armée ? | Doubler le contenu des rochers (50 → 100). Les gisements ne sont pas amassés près de la ville : « un tout petit pourcentage autour des 50 mètres et le reste doit être isolé dans des zones inhabitées ». | [Ressources](06-ressources.md), [Monde](07-carte-temps-monde.md) |
| 101 | Quelle source d'or ne s'épuise pas ? | Un marché simple : du bois ou de la nourriture contre de l'or, à un prix qui monte à chaque achat. | [Bâtiments](05-batiments.md#marché) |

### 21 décembre 2026, la pêche et la marine
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 97 | Que faire de l'eau ? | Un sprint « Pêche et marine » : un port de pêche et un port de bâtiments de guerre pour construire les bateaux ; on pêche à la ligne ou en bateau ; le tsunami abîme ports et bateaux. Lancé le 22/12. | [Ressources](06-ressources.md#pêche), [Bâtiments](05-batiments.md#port-de-pêche-225), #223 à #229 |
| 98 | Qui fait avancer un bateau ? | Un équipage pris au village. Le bateau ne prend pas de place de population, ses occupants si ; sans équipage, il ne fait rien. | [Monde](07-carte-temps-monde.md#78-les-bateaux-sprint-23-223-à-229), #223 |
| 99 | Des îlots au large ? | Oui, deux, avec des richesses, atteints seulement en bateau (22/12). | [Monde](07-carte-temps-monde.md#les-îlots-228-décision-99), #228 |

### 22 décembre 2026, les coups d'outils
| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 94 | Comment rendre visibles les coups de hache, de marteau et d'épée ? | Des gestes plus expressifs, où l'on voit le coup, et un effet de bande dessinée, voire scintillant, à l'impact, pour le villageois, l'artisan, le soldat et le chevalier. Claude y ajoute la pioche : les mineurs n'avaient aucun geste. | [Humains](03-humains.md), [Direction artistique](12-direction-artistique.md) |
| 95 | Donner un marteau au villageois et au soldat sur les chantiers, à la place de la hache et de l'épée ? | Oui, « logique ». Pour bâtir et pour réparer. | [Humains](03-humains.md) |
| 96 | Animer aussi la cueillette des baies et la moisson ? Et les animations suivantes ? | Oui. Claude mène les chantiers d'animation sans demander, puis fournit des images et un mp4 que le PO valide. | [Humains](03-humains.md) |

### 21 décembre 2026, le zoom sur le personnage choisi

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 93 | Que fait la caméra quand on choisit un personnage ? | D'un clic ou d'un tap, seul : zoom à fond sur lui, centré dans la place qui reste à droite de la fiche et du menu. Pas au rectangle ni en multi-sélection. Il fait coucou de la main, babille, et sa réplique « comment il va » reste lisible ; puis la vue revient au zoom d'avant, lui toujours centré (22/12). Complète la décision 64. | [Interface](09-interface-et-recits.md#93-commandes) |

### 21 décembre 2026, la charte de l'interface

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 92 | Quel habillage pour l'interface de la partie, pour suivre la charte de l'accueil ? | Deux surfaces, celles de l'accueil (21/12) : le voile prune pour ce qui reste sur la carte (barres, notifications, narrateur, fiches, tutoriel), le parchemin crème pour ce qu'on lit le jeu arrêté (fin de partie, menu, encyclopédie, chronique). | [Direction artistique](12-direction-artistique.md#127-la-charte-graphique-de-linterface) |

### 21 décembre 2026, la recherche et le développement

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 91 | Comment livrer la recherche et la forge ? | « Beaucoup de nouveauté » : une PR distincte par nouveauté, la bibliothèque et la recherche (#85) d'abord, puis la forge (#86), dans une PR posée sur celle de la bibliothèque. Les coûts, le savoir et les effets des techniques sont des propositions de Claude 🟡, à régler en jouant. | [HANDOFF](HANDOFF.md), [Savoir](10-ennemi-savoir-commerce.md#102-recherche-et-développement), `resources/techniques.cfg` |

### 21 décembre 2026, l'eau sur la carte

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 90 | Quelle eau mettre sur la carte avant le tsunami ? | La mer sur un bord (tirée au sort ; Claude la met sur le bord le plus proche de la Maison commune) et 2 ou 3 petits lacs. Le tsunami est toujours possible. Pas de réglage à l'écran titre ni de rivière pour l'instant. | [Monde](07-carte-temps-monde.md#71-la-carte), #73, #76 |

### 20 décembre 2026, la suite des cataclysmes

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 89 | Dans quel ordre faire les cataclysmes restants ? | « J'ai hâte de faire ce mode jusqu'au bout » : la tornade (#75), puis la pluie de météorites (#77), puis le tsunami (#76), après l'eau sur la carte (#73) : les trois sont en jeu depuis le 21/12. Le reste du jeu se développe ensuite autour. | [Apocalypses](08-apocalypses.md), #75, #77, #76 |

### 20 décembre 2026, la fiche et les ordres au doigt

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 87 | Que fait un tap sur la carte quand la fiche du personnage est ouverte ? | Proposition du PO : la fiche ouverte, il n'y a que trois issues, choisir une action, toucher ✕, ou toucher la carte (même un personnage), qui ferme la fiche sans perdre la sélection. Le tap suivant donne l'ordre. | [Interface](09-interface-et-recits.md), `test_fold_panels` |
| 88 | Au doigt, que devient la sélection après un ordre ? | Elle se vide, pour avoir les mains libres (parcourir la carte, toucher un bâtiment) ; l'anneau du personnage s'efface doucement pour confirmer l'ordre. Pendant la pose d'un chantier, la sélection reste ; le chantier posé, elle se vide. Une question « pas son métier » en attente la garde. Validé par le PO (« Yes parfait »). | [Interface](09-interface-et-recits.md), `test_fold_panels`, `test_tap_select` |

### 19 décembre 2026, la musique et les bruitages (#59)

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 86 | Quel son pour le jeu ? | Du 8 bits médiéval, « pour vraiment marquer le coup sur un jeu de type old school, rétro ». Les signaux sont codés (rien d'enregistré) ; la musique suit la partie avec des changements brutaux sur les événements, et des bruitages glissés par-dessus. Le PO donne des mélodies à une voix et des idées (gamme, accords) ; Claude les code, en notation ABC. Le prototype est intégré tel quel (« on fera les modifications au fur et à mesure »). | [Musique](13-musique-et-bruitages.md), [Le monde](07-carte-temps-monde.md#77-le-son-59), #59 |

### 19 décembre 2026, la défense du village

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 85 | Les soldats restent plantés pendant que la ville brûle à 10 m (retour du PO) | Un ennemi tout proche reste la priorité ; sinon, quand un ennemi frappe un bâtiment ou un habitant, les soldats et les chevaliers à 100 m ou moins (🟡, le PO proposait « 200 m au plus, à évaluer ») lâchent ce qu'ils font et accourent, puis reprennent leur tâche. L'ordre de déplacement passe avant (décision 20). Les villageois gardent l'entraide à 10 m. | [Humains](03-humains.md), `resources/distances.cfg`, `Game.call_defenders` |

### 19 décembre 2026, le nouveau style
| N° | Question | Décision | Où |
|---|---|---|---|
| 83 | Quel style graphique ? | Un style plus doux et plus arrondi, en gardant le pixel art : les décors façon Pop'n TwinBee (1993) (« J'ai grandi avec ce jeu ! »), avec des couleurs apaisantes ; les personnages façon Chrono Trigger. Le modèle d'arbre en « sucette » est validé (« design parfait »), le villageois redessiné aussi (« Très beau ! »). | [Direction artistique](12-direction-artistique.md) |
| 84 | Quelle résolution ? | On garde une bonne résolution (« on est en 2026 ») : pas de passage à la résolution de la Super Nintendo. Les dessins sont faits à leur taille d'affichage et montrés à l'échelle 1. | [Direction artistique](12-direction-artistique.md#124-taille-daffichage-et-échelle) |

### 19 décembre 2026, la sorcière de la forêt (#183)

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 82 | Quel sprint après le camp ennemi, et quelle sorcière ? | La nouvelle sorcière (#183) avant la recherche. « Oui pour les 3 » propositions : elle crie des apocalypses vraies et fausses (les fausses fâchent le village) ; un amadoué perd humeur et courage et refuse parfois un ordre, jusqu'à la grève ; la hutte et la sorcière produites sont retirées. Précisions du PO : l'emprise dépend de l'intelligence ; elle apparaît au milieu d'une forêt et peut venir jusqu'au centre du village au contact des gens ; chassée, ou sa hutte cassée, elle recommence dans une forêt plus loin. Valeurs proposées 🟡. | [HANDOFF](HANDOFF.md), [Humains](03-humains.md#36-sorcière-de-la-forêt---en-jeu-78-au-sprint-19-refondue-par-183), `resources/sorciere.cfg` |

### 17 décembre 2026, la suite après la V1

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 80 | Quel sprint après la V1 ? | D'abord un petit sprint « Confort » (prénoms dans les toasts #117, guérison et hôpital #119 ; la fiche réduite au doigt #159 était déjà livrée), puis le sprint 19 « Apocalypses ». Valeurs de la guérison et de l'hôpital proposées 🟡, à régler en jouant. | [HANDOFF](HANDOFF.md), [Caractéristiques](02-caracteristiques.md), [Bâtiments](05-batiments.md#hôpital-119) |
| 81 | La mesure F9 sur ordinateur | Environ 50 images par seconde : on garde la carte de 192 × 192 tuiles. Pas de mesure sur téléphone pour l'instant. L'horloge suit bien le temps réel (point 17 de l'audit, sans ticket). | [HANDOFF](HANDOFF.md) |

### 17 décembre 2026, audit de la V1 en ligne

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 79 | Les solutions de l'audit de la V1 (18 constats, une solution par constat) | Toutes validées par le PO, sauf les boutons + et − de zoom : on zoome à la molette ou en pinçant. Zoom de départ 0,45, silhouettes, départ sans grand arbre, tutoriel plus court, toasts du tutoriel, glissement de caméra, baies signalées, fiche courte, fondations en mots, date avec le jour, écran de chargement, bouton principal, bandeau sombre (#166 à #179, milestone « Audit de la V1 — lisibilité »). Le point 17 (horloge plus lente que le temps réel) attend une mesure au chronomètre du PO. | [Interface](09-interface-et-recits.md#lisibilité-après-laudit-de-la-v1), [Passation](HANDOFF.md) |
| 78 | Le nom anglais « Town Center » détonne dans un jeu en français | « Maison commune » (proposé, accepté avec le reste de l'audit) : textes du jeu, encyclopédie, documentation. Le code garde `TownCenter` et l'article garde l'identifiant `town-center`. | [Bâtiments](05-batiments.md#maison-commune), #176 |

### 17 décembre 2026, sprint 18 (finitions V1)

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 77 | Les souches empêchent de bâtir (retour du test) | Un arbre abattu, un gisement vide ou un buisson vidé libère sa tuile ; un chantier posé dessus efface la souche. | [Bâtiments](05-batiments.md), `Game._clear_stumps` |
| 76 | Une tâche hors du métier (un chevalier qui coupe du bois), retour du test validé par le PO | Le jeu prévient et demande confirmation (« Oui, quand même » / « Non ») ; ceux dont c'est le métier obéissent sans question. Métiers : villageois récolte et construit, artisan construit, soldat et chevalier s'entraînent (`taches` de `classes.cfg`). | [Humains](03-humains.md), `resources/classes.cfg`, `Game.off_class` |
| 75 | « À quoi sert la ferme, comment l'utiliser ? » (question pendant le test) | Comme dans Age of Empires : ceux qui ont bâti la ferme se mettent à moissonner tout seuls ; le narrateur dit comment en envoyer d'autres. | [Bâtiments](05-batiments.md), `Game._on_building_completed` |
| 74 | Les couleurs sont un peu ternes (quatrième retour du test, carte blanche du PO) | Une passe sur le monde : saturation ×1,25, contraste ×1,08 (🟡 à valider), adoucie au nouveau style (vibrance 0,2, contraste ×1,03), puis renforcée le 22/12 car le PO ne voyait pas la différence (vibrance 0,6, saturation ×1,1, contraste ×1,06, 🟡) ; l'interface ne change pas ; réglage « Couleurs » pour revenir à l'original. | [Interface](09-interface-et-recits.md), `scenes/world/color_grade.gdshader` |
| 73 | Textes et panneaux trop grands sur un écran 2K (troisième retour du test) | L'interface grossit moins vite que l'écran au-delà de 1280 × 720 : au plus 810 pixels de jeu en hauteur (« Moyenne », 🟡) ; un grand écran montre plus de carte ; réglage « Interface ». | [Interface](09-interface-et-recits.md), `scripts/ui_scale.gd` |
| 72 | Que prend le double-clic sur un personnage ? (deuxième retour du test de la V1, 17/12) | Les personnages de sa classe visibles à l'écran, au zoom du moment ; ni les autres classes, ni ceux hors de la vue. | [Interface](09-interface-et-recits.md), `Game._select_all_visible_from` |
| 71 | Naviguer sur la carte à la souris (premier test de la V1, 17/12) | Comme dans Age of Empires : la souris contre un bord de l'écran fait glisser la caméra de ce côté, sur ordinateur ; le clavier, la molette et le glisser restent. Zone de 8 px, vitesse du clavier (🟡 à valider), réglage pour le couper. | [Interface](09-interface-et-recits.md), `Game.edge_scroll_dir` |
| 70 | Le village se défend-il tout seul ? (recette du sprint 17) | Oui : l'entraide. Quand un pillard frappe un villageois, les courageux à 10 m ou moins lâchent leur travail et frappent le pillard, puis le reprennent ; les peureux s'abritent comme avant ; contre la faune, rien ne change. | [Humains](03-humains.md), `resources/distances.cfg`, `Game.call_for_help` |

### 17 décembre 2026, sprint 17 (première partie)

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 69 | Un soldat ennemi seul bat trois villageois (recette du sprint 16) | Une classe « pillard » pour les vagues : 40 PV, attaque 4, défense 1, un coup toutes les 1,5 s (comme la milice d'Age of Empires II). Le soldat du village ne change pas. Trois villageois battent un pillard. | [Ennemi](10-ennemi-savoir-commerce.md), `resources/classes.cfg`, `resources/vagues.cfg` |

### 16 décembre 2026, après la recette du sprint 16
Décisions prises dans les fils de correction (PR 143 et 157), reportées le 17/12 au rattrapage de la documentation.

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 62 | Lancer l'entretien | Depuis la fiche du bâtiment : bouton « Entretenir (3 bois) », dès qu'il manque 1 % ; le plus proche des humains libres y va, un artisan d'abord. Le clic droit et le tap n'entretiennent plus un bâtiment intact ; un bâtiment blessé se répare toujours d'un clic droit (les PV, puis l'entretien). | [Bâtiments](05-batiments.md#fondations-usure-et-entretien-55), #155 |
| 63 | Entretenir ou réparer sans matériaux | L'ordre est refusé tout de suite : « Il faut du bois pour entretenir la maison » (ou « pour réparer »). | [Bâtiments](05-batiments.md#fondations-usure-et-entretien-55), [Interface](09-interface-et-recits.md), #155 |
| 64 | Une sélection cachée par la fiche | La caméra glisse à l'horizontale pour la montrer dans le tiers droit de l'écran. | [Interface](09-interface-et-recits.md#93-commandes), #144 |

### 16 décembre 2026, bilan avant la V1
Bilan : Claude Doc « Bilan checkpoint : Edge of Empire avant une V1 ». Feuille de route mise à jour dans #50.

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 65 | La V1 | Une première partie de 30 à 45 minutes qu'une joueuse débutante comprend seule, gagne et termine. Sprints 16 à 18 ; les apocalypses passent après (sprint 19). | [Passation](HANDOFF.md), #50 |
| 66 | Les modes de la V1 | Deux modes : Survie (5 vagues en Facile) et Village paisible. Pas de mode Découverte : âge, fatigue, humeur et usure restent inchangés en V1. | [Interface](09-interface-et-recits.md#objectif-et-écran-de-fin), #79, #145 |
| 67 | Le départ | Villageois payé 50 nourriture ; départ à 200 nourriture et 200 bois. Livré au sprint 17 🟢. | [Humains](03-humains.md#production), [Ressources](06-ressources.md), #148 |
| 68 | Les appareils | Ordinateur d'abord ; téléphone en bêta. | #50 |

### 16 décembre 2026, au lancement du sprint 16 (V1)
Le PO valide telles quelles les valeurs proposées pour les vagues et le mode Village paisible (carte de décision du fil du sprint 16).

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 59 | Les vagues en Facile | 5 vagues : la première à 10 minutes, puis toutes les 5 minutes ; 1, 2, 3 soldats, puis 3 soldats et 1 chevalier, puis 4 soldats et 2 chevaliers. 10 vagues restent la référence en Normale (décision 53). | [Ennemi](10-ennemi-savoir-commerce.md#les-vagues-79), #79 |
| 60 | Les dégâts d'un coup sur un bâtiment | Un quart de l'attaque (la défense ne compte pas) : deux soldats abattent le Town Center en 4 minutes environ. | [Ennemi](10-ennemi-savoir-commerce.md#le-combat-contre-les-bâtiments), #56 |
| 61 | L'objectif du Village paisible | 20 habitants, 3 maisons et une ferme. | [Interface](09-interface-et-recits.md#objectif-et-écran-de-fin), #145 |

### 16 décembre 2026, au lancement du sprint 13
Le PO valide les cinq propositions qui touchent le sprint, telles quelles. Elles avaient été tranchées la veille dans le formulaire du registre (PR #116) : le PO les confirme.

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 13 | Les conséquences d'être en souffrance | Les malus de la cause ; −2 % de santé par journée de jeu ; une récupération deux fois plus lente ; aucun gain à l'entraînement ; une humeur en baisse ; un symbole, la cause dans la fiche, un toast et une bulle. | [Caractéristiques](02-caracteristiques.md#en-souffrance-68), #68 |
| 14 | Le repos selon le lieu | Dans une maison ×2, autant de places que sa population (5) ; près du Town Center ×1 ; ailleurs ×0,5 ; la nuit ×1,5. Un personnage épuisé rejoint une maison libre à moins de 5 tuiles. | [Caractéristiques](02-caracteristiques.md#fatigue-65), #65, #90 |
| 16 | Le rendement du « trop vieux » | Un quart de son rendement normal. | [Caractéristiques](02-caracteristiques.md#âge-et-expérience-64), #89 |
| 17 | L'animal endormi | Il dort jusqu'à ce que sa fatigue retombe à 50 %. Un coup le réveille, mais il reste épuisé (−30 %). | [Animaux](04-animaux.md#41-ce-que-tous-les-animaux-ont-en-commun), #65 |
| 18 | La couleur des petits | Marcassin roux clair rayé de beige ; faon tacheté de blanc. | [Animaux](04-animaux.md#marcassin-69), #69 |

### 15 décembre 2026, registre des décisions et formulaire (PR #116)
Les questions 13 à 58 ont été tranchées une à une, puis par un [formulaire](https://claude.ai/artifact/9i2c1KD18eVtsqrHA7npy4). Toutes les recommandations ont été suivies, sauf pour les sentiers (45).

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 13 | Être en souffrance | Validé : malus de la cause, −2 % de santé par journée, récupération 2 fois plus lente, pas de gain à l'entraînement, humeur en baisse, symbole, toast et bulle. | [Caractéristiques](02-caracteristiques.md#en-souffrance-68), #68 |
| 16 | Le « trop vieux » | Validé : un quart de son rendement normal. | [Caractéristiques](02-caracteristiques.md), #64, #89 |
| 17 | L'animal endormi | Validé : il dort jusqu'à 50 % de fatigue ; réveillé par un coup, il reste épuisé (−30 %). | [Animaux](04-animaux.md), #43, #65 |
| 18 | La couleur des petits | Validé : marcassin roux clair rayé de beige, faon tacheté de blanc. | [Animaux](04-animaux.md#marcassin-69), #69 |
| 32 | Les dessins brouillons | Ils restent en jeu ; le PO retouche dans l'atelier ceux qui le gênent. | [Atelier pixel art](https://claude.ai/artifact/DvB9kKxoECaPWKbKv9Jgwa) |
| 33 | L'eau sur la carte | Validé pour #73 : recherche de chemin pour contourner l'eau, puis gués et ponts. | [Carte](07-carte-temps-monde.md#71-la-carte), #73 |
| 34 | Blessé (sous 50 % de PV) | Validé : −20 % de vitesse. | [Caractéristiques](02-caracteristiques.md), #68 |
| 35 | L'humeur | Validé : 70 sans ressenti, content dès 60, mécontent sous 35 ; douleur, peur, deuil et joie comme proposés. | [Caractéristiques](02-caracteristiques.md#humeur-aujourdhui-83), #83, #88 |
| 36 | Les bulles à venir | Validé : fatigue, faim, froid, mécontentement, vieillesse, fierté. | [Interface](09-interface-et-recits.md#les-bulles-des-personnages-83) |
| 37 | La cadence d'attaque | Validé : artisan 1,5 s, soldat 1,2 s, chevalier 1,4 s, sanglier 1,5 s. | [Caractéristiques](02-caracteristiques.md#22-valeurs-de-départ-par-classe) |
| 38 | La vision | Validé : villageois 4, artisan 4, soldat 5, chevalier 6, sanglier 3, lapin 4, cerf 5 tuiles. | [Caractéristiques](02-caracteristiques.md#22-valeurs-de-départ-par-classe) |
| 39 | La vitesse de l'artisan | Validé : 120 px/s. | [Caractéristiques](02-caracteristiques.md#22-valeurs-de-départ-par-classe), #54 |
| 40 | Le prix du villageois | Il passera à 50 nourriture quand les fermes arriveront ; en bois d'ici là. | [Ressources](06-ressources.md), #71 |
| 41 | Le narrateur | Validé : 2 s + 1 s par 15 caractères (5 à 18 s), 3 textes en attente au plus. | [Interface](09-interface-et-recits.md#le-narrateur-82), #82 |
| 42 | Les bulles | Validé : 1,2 s + 1 s par 16 caractères (2,5 à 6 s), 4 bulles à l'écran au plus, pause de 6 s. | [Interface](09-interface-et-recits.md#les-bulles-des-personnages-83), #83 |
| 43 | Le bandeau, plus tard | Validé : métal céleste, pièces, consommation de nourriture, horloge et météo, humeur moyenne, boutons d'alarme et de renouvellement. | [Interface](09-interface-et-recits.md) |
| 44 | Les réglages du menu | Validé, tels que proposés. | [Interface](09-interface-et-recits.md#réglages-du-menu) |
| 45 | Les sentiers | **Seuils divisés par 3** (10, 33 et 83 passages ; le PO les trouvait étonnamment hauts), repousse d'un état par mois, et **on marche 10 % plus vite sur un sentier**. | [Carte](07-carte-temps-monde.md#71-la-carte), #97 |
| 46 | Climats et saisons | Validé : tempéré d'abord, effets des saisons comme proposés. | [Carte](07-carte-temps-monde.md), #72 |
| 47 | La météo | Validé : tous les effets proposés, transitions douces. | [Carte](07-carte-temps-monde.md#75-la-météo-58), #58 |
| 48 | Le monde vivant | Validé : ciel et vent, oiseaux, petite faune, puis détails. | [Carte](07-carte-temps-monde.md#76-le-monde-vivant-51), #51 |
| 49 | Apocalypses : règles communes | Validé, telles que proposées. | [Apocalypses](08-apocalypses.md#81-règles-communes-60), #60 |
| 50 | Le catalogue des apocalypses | Validé : les déroulés proposés. | [Apocalypses](08-apocalypses.md#82-le-catalogue), #74 à #77 |
| 51 | Ce que laisse le tsunami | Validé : bois flotté, poissons et coquillages, limon fertile. En jeu depuis le 21/12 : bois flotté et poissons ; depuis le 24/12, le limon fertile (#285) et les coquillages (#286). | [Apocalypses](08-apocalypses.md#82-le-catalogue), #76 |
| 52 | Sorcière et observatoire | Validé : sorcière 4 fausses alertes sur 10 au début, environ un jour avant ; observatoire 1 sur 10, plusieurs jours avant. | [Apocalypses](08-apocalypses.md#83-prévoir-les-apocalypses-78), #78 |
| 53 | Les vagues | Validé : première après 10 minutes, puis toutes les 5 minutes, 10 vagues pour gagner. | [Ennemi](10-ennemi-savoir-commerce.md), #79 |
| 54 | Attaquer son propre camp | Jamais. | [Ennemi](10-ennemi-savoir-commerce.md), #39 |
| 55 | La couleur du joueur | Bleu. | [Ennemi](10-ennemi-savoir-commerce.md), #56 |
| 56 | La vraie IA | Validé : décisions en couches, mêmes règles, pas de triche au niveau normal. | [Ennemi](10-ennemi-savoir-commerce.md), #81 |
| 57 | La recherche | Validé, telle que proposée. | [Savoir](10-ennemi-savoir-commerce.md#102-recherche-et-développement), #85 |
| 58 | Le commerce | Validé : trésor en pièces, prix selon l'offre et la demande, impôts de 0 à 30 % (10 % par défaut). | [Commerce](10-ennemi-savoir-commerce.md), #87 |
| 20 | Un courageux attaqué reçoit un ordre de déplacement : obéit-il, ou riposte-t-il d'abord ? | Comme dans Age of Empires II : **l'ordre de déplacement passe avant la riposte**. Il part sans se retourner ; une fois arrivé, s'il est encore attaqué, il riposte. En jeu depuis le sprint 11. | [Humains](03-humains.md#comportement-en-jeu), #46 |
| 21 | Les formes féminines des classes militaires | « Soldate » et « Chevalière », comme « Villageoise » et « Artisane » : fiche, toasts et aide. | [Humains](03-humains.md), #46, #47 |
| 22 | Le prénom dans les toasts | Oui pour les morts et les naissances (« Nolwenn est morte ») ; pas pour les toasts de récolte, regroupés. | [Interface](09-interface-et-recits.md), #117 |
| 23 | Ressource épuisée : jusqu'où chercher la suivante ? | Gardé tel quel : 4 tuiles au plus autour de l'ancienne, jamais dans la zone d'alerte d'une meute. | [Humains](03-humains.md#comportement-en-jeu), #102 |
| 24 | Le bosquet de baies | Gardé tel quel : 6 buissons de 125, à 3 à 5 tuiles du Town Center, à plus de 7 tuiles d'une meute. | [Ressources](06-ressources.md#buisson-de-baies), #103 |
| 25 | Le chantier | Validé : maison 60 de travail (un villageois seul en 1 minute, l'artisan en 6 s) ; ×1,5 en pierre ; échafaudage à 50 % du travail ; un chantier démarre à 1 PV. | [Bâtiments](05-batiments.md), #53, #70 |
| 26 | La maîtrise d'un bâtisseur | Validé : (force de construction + intelligence) × 5 %, soit villageois 25 %, artisan 80 %, soldat 20 %, chevalier 30 %. | [Caractéristiques](02-caracteristiques.md), #53, #54 |
| 27 | Le prix de la pierre et les carrières | Validé : 1,25 fois le bois, dont un tiers en bois, pour 1,5 fois plus de PV et de travail ; 8 carrières de 50 pierre. | [Bâtiments](05-batiments.md), [Ressources](06-ressources.md), #70 |
| 28 | Le rythme de l'usure | Gardé : un mois = 30 minutes de jeu tant que le calendrier n'existe pas (une maison de villageois sans entretien tient 40 minutes, le Town Center 1 h 40). C'est aussi la durée du mois à vitesse normale prévue pour le calendrier (#57). | [Bâtiments](05-batiments.md), #55, #57 |
| 29 | L'entretien | Validé : sous 25 %, −5 % de PV par minute ; alerte 5 s avant l'effondrement ; 0,1 % par seconde et par point de construction ; coût 20 % des matériaux. | [Bâtiments](05-batiments.md), #55 |
| 30 | La reprise des fondations | Gardée : un quart du prix, la moitié du travail du chantier ; bouton grisé quand les artisans ne feraient pas mieux (#114). | [Bâtiments](05-batiments.md), #55, #114 |
| 15 | Le coût de la réparation | Gardé : la moitié des matériaux du bâtiment (bois, pierre ; pas l'or) pour remettre 100 % des PV, payée au fur et à mesure ; sans stock, la réparation s'arrête. Town Center : 1 bois pour 6 PV. | [Bâtiments](05-batiments.md#réparation-45), #45 |
| 14 | Le repos selon le lieu | Validé : dans une maison ×2, 5 places par maison ; près du Town Center ×1 ; ailleurs ×0,5 ; la nuit ×1,5 en plus. Un personnage épuisé rejoint une maison libre à moins de 5 tuiles. | [Caractéristiques](02-caracteristiques.md#fatigue-65), #65, #90 |
| 31 | Le Town Center en ruine | Validé : il ne donne plus de places. | [Bâtiments](05-batiments.md), #90 |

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
| Trop vieux | Il produit encore un minimum, mais il faudra le remplacer. Valeur : question 16. | [Caractéristiques](02-caracteristiques.md#âge-et-expérience-64), [Humains](03-humains.md#38-recrues-et-retraités---en-jeu-89), #89 |
| Apprentissage par la pratique | Le calcul de l'exemple est retenu : gain = potentiel × part du mois passée à l'activité × valeur de départ. | [Caractéristiques](02-caracteristiques.md#âge-et-expérience-64), #64 |
| Destruction et entretien | La destruction l'emporte sur l'entretien, mais un bâtiment mal entretenu est plus fragile. | [Formules](02-caracteristiques.md#25-formules), #55 |
| Animal épuisé | Il s'essouffle, s'allonge et s'endort aussitôt : les humains peuvent en profiter pour l'attaquer. Détail : question 17. | [Animaux](04-animaux.md#41-ce-que-tous-les-animaux-ont-en-commun), #43, #65 |
| Marcassin | Une couleur adaptée, en plus de la taille réduite. Détail : question 18. | [Animaux](04-animaux.md#marcassin-69), #69 |
| Réparation | Pas gratuite. « Gratuite » voulait dire : sans ressources, seulement du temps. Une réparation payante est proposée (question 15). | [Bâtiments](05-batiments.md#réparation-45), #45 |
| Forge | Le métal céleste demande d'abord une technique débloquée. | [Forge](05-batiments.md#forge), #86 |
| Stockage | Si le stock du Town Center atteint une limite, envisager des zones de stockage par ressource. Nouveau ticket au Backlog. | [Ressources](06-ressources.md#61-les-stocks-du-village), [Ferme](05-batiments.md#ferme), #94 |
| Autres idées | Gardées, mais moins prioritaires. | [Bâtiments](05-batiments.md#autres-idées-moins-prioritaires) |
| Vitesse de jeu | Comme dans Age of Empires II : elle accélère tout le jeu, personnages et calendrier ensemble. Cela remplace la décision 4 du 13 décembre sur ce point. | [Cadre](01-cadre-et-principes.md#unités-et-repères), [Temps](07-carte-temps-monde.md#72-le-calendrier-et-les-vitesses-de-jeu-57), #57 |
| Ennemis et alliés | Pour le MVP, des ennemis préconfigurés : les vagues, puis le camp. À terme, la symétrie d'Age of Empires II entre le joueur, ses ennemis et ses alliés, tenus par une IA, et plus tard peut-être par un autre joueur. Nouveau ticket au Backlog. | [Humains](03-humains.md#39-unités-ennemies--sprint-16-56-79), [Ennemi](10-ennemi-savoir-commerce.md#101-lennemi-sprint-16-56-79), #56, #81, #93 |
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
| 9 | Les animaux | Espérance de vie de 8 à 12 mois ; lapin 4,3 m/s, cerf 4,7 m/s (130 et 140 px/s avant #124), fuite sur environ 9 m. | [Animaux](04-animaux.md), #51, #69 |
| 10 | Coûts et PV des bâtiments | Le tableau proposé est validé. | [Bâtiments](05-batiments.md#coûts-et-points-de-vie), #53 |
| 11 | Un seul point de dépôt | Le Town Center, tant que la carte fait 20 × 20 tuiles. | [Ressources](06-ressources.md#61-les-stocks-du-village), #53 |
| 12 | Durée des toasts de récolte | 30 secondes pour tous, avec le regroupement des messages identiques. | [Interface](09-interface-et-recits.md), #61 |

Les deux écarts du jeu sans ticket ont aussi été rattachés : le villageois garde sa charge quand on le déplace (#34), et les villageois de départ apparaissent autour du Town Center (#36).

## Écarts connus entre le jeu et les décisions
Ce que fait le jeu en ligne aujourd'hui et qui ne correspond pas encore aux décisions. Tous sont couverts par un ticket.

| Le jeu aujourd'hui | Ce qui est décidé | Ticket |
|---|---|---|
