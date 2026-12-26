# 2. Caractéristiques, jauges et formules

[← Sommaire](README.md)

Cette page décrit la **fiche commune** à tous les personnages (#62), les **jauges** qui changent en cours de partie et les **formules** qui les relient. Les pages [Humains](03-humains.md) et [Animaux](04-animaux.md) renvoient ici.

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

## 2.1 La fiche commune
Tous les personnages ont les mêmes caractéristiques : villageois, artisan, soldat, chevalier, sorcière, sanglier, lapin, cerf, et les unités ennemies. 🔵 (#62)

🟢 En jeu (#62) : les fiches sont dans le fichier `resources/classes.cfg`. On peut changer une valeur sans toucher au code. Le jeu lit déjà la vitesse et la récolte du villageois dans sa fiche ; la construction et la réparation lisent la force de construction ; les autres valeurs attendent leur système (combat, fatigue). Le panneau du personnage sélectionné affiche toute sa fiche.

| Caractéristique | Ce qu'elle règle | Comment elle évolue |
|---|---|---|
| **Points de vie (PV)** | La résistance avant la mort (#38). | Baissent sous les coups. Guérison lente en bonne santé (#68). |
| **Force d'attaque** | Les dégâts infligés par coup (#39). | −5 % tous les 6 mois (âge). +1 % par 30 s d'entraînement. Progresse en combattant. |
| **Force de défense** | Réduit les dégâts reçus. | Comme la force d'attaque. |
| **Force de construction** | La vitesse de construction, de réparation et d'entretien (#45, #53, #55). Aussi le travail du forgeron (#86). | Progresse en construisant, réparant, entretenant. |
| **Intelligence** | La qualité du travail : à force égale, un bâtisseur plus intelligent fait de meilleures fondations (#55). La vitesse de la recherche (#85). La fiabilité de la sorcière (#78). | Monte chaque mois selon le potentiel. |
| **Potentiel** | La vitesse de progression. | Tiré au hasard entre 0 et 0,10 à la création, puis fixe. |
| **Force de récolte** | La quantité récoltée à chaque coup de hache ou de pioche : c'est directement ce nombre 🔵. | Progresse en récoltant. |
| **Endurance** | Ralentit la fatigue (#65). | Progresse avec l'effort en général. |
| **Courage** | Riposter ou fuir quand on est attaqué (#39). | Tiré au hasard à la création, puis fixe. |
| **Vitesse** | Le déplacement, en mètres par seconde au sol (#124). | Baisse avec la fatigue, la pluie, la neige. |
| **Portée et cadence** | La distance et le rythme d'attaque. | — |
| **Vision** | La distance à laquelle l'unité voit, en mètres (#124). Sert la nuit et dans le brouillard (#57, #58). | Baisse dans le brouillard. |

## 2.2 Valeurs de départ par classe
🔵 Valeurs de départ validées par le PO (#62 et les tickets de chaque classe). Les tests et la simulation (#67) serviront à les régler. 🟡 : valeur provisoire, mise dans le fichier pour que la fiche soit complète, à régler en jouant. ⚪ : encore à définir.

| Classe | PV | Attaque | Défense | Construction | Intelligence | Récolte | Endurance | Vitesse (m/s) | Portée | Cadence | Vision (m) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Villageois | 25 | 3 | 0 | 1 | 4 | 10 🟢 | 5 | 4 🟢 | corps à corps | 1 coup / 1,5 s | 12 🔵 |
| Artisan | 30 | 2 | 1 | 10 | 6 | 4 🔵 | 5 | 4 🔵 | corps à corps | 1 coup / 1,5 s 🔵 | 12 🔵 |
| Intellectuel (25/12) | 20 🟡 | 0 🔵 | 0 | 0 🔵 | 12 🟡 | 3 🟡 | 4 🟡 | 4 | — (il fuit) | — | 12 |
| Soldat | 45 | 6 | 2 | 1 | 3 | 2 🔵 | 8 | 3,7 | corps à corps (épée) | 1 coup / 1,2 s 🔵 | 15 🔵 |
| Archer (#248) | 30 🟡 | 5 🟡 (au couteau : 40 %) | 0 | 1 | 3 | 3 🟡 | 7 🟡 | 3,8 🟡 | 18 m 🟡 | 1 flèche / 1,8 s 🟡 | 21 🟡 |
| Chevalier | 100 | 9 | 4 | 1 | 5 | 2 🔵 | 9 | 5,7 | corps à corps | 1 coup / 1,4 s 🔵 | 18 🔵 |
| Sorcière | ⚪ | ⚪ | ⚪ | ⚪ | **élevée** 🔵 | ⚪ | ⚪ | ⚪ | ⚪ | ⚪ | ⚪ |
| Sanglier | 40 | 4 | 1 | 0 | 1 | 0 | 6 | 3,3 | corps à corps (charge) | 1 coup / 1,5 s 🔵 | 9 🔵 |
| Lapin | 5 | 0 | 0 | 0 | 1 | 0 | 3 | 4,3 🔵 | — | — | 12 🔵 |
| Cerf | 20 | 0 | 0 | 0 | 1 | 0 | 7 | 4,7 🔵 | — | — | 15 🔵 |
| Barque de pêche (#225) | 80 🟡 | 0 | 0 | — | — | 4 toutes les 3 s, au filet 🟡 | — | 2,5 🟡 | — | — | 15 |
| Navire de transport (#226) | 200 🟡 | 0 | 0 | — | — | — | — | 3,5 🟡 | — | — | 18 |
| Navire de guerre (#227) | 350 🟡 | 6 par soldat à bord, 9 par archer 🟡 | 1 | — | — | — | — | 3 🟡 | 18 m 🟡 | 1 volée / 2 s 🟡 | 26 |
| Barque de pillards (#230) | 300 🟡 | 0 | 0 | — | — | — | — | 2,8 🟡 | — | — | 15 |

- La sorcière a sa fiche dans `classes.cfg` depuis le sprint 19 (PV 25, intelligence 12) ; depuis #183, son intelligence est la force de son emprise : un habitant lui résiste d'autant mieux qu'il est intelligent.
- Affichage : PV, récolte et vitesse sont arrondis à l'unité ; les autres valeurs au dixième, pour que la variation de ±10 % reste visible (une attaque de 3 vaut de 2,7 à 3,3).
- La colonne « Récolte » a été doublée par rapport à la première proposition de #62, pour garder le rythme actuel du jeu (10 par coup pour le villageois) 🔵.
- Lapins et cerfs courent plus vite que les humains, mais ne fuient que sur environ 3 tuiles : un chasseur finit par les rattraper 🔵 (#51).
- Les petits des animaux partent plus bas et rejoignent les valeurs adultes en 2 mois 🔵 (#69).

## 2.3 Ce qui est tiré au hasard à la création
| Tirage | Valeurs | Statut | Source |
|---|---|---|---|
| Variation individuelle | Chaque valeur de la fiche, entre −10 % et +10 % autour de celle de la classe. | 🟢 | #62 |
| Courage | Courageux (riposte) ou peureux (fuit), une chance sur deux. Définitif. | 🟢 | #39, #62 |
| Potentiel | Entre 0 et 0,10, puis fixe. La plupart entre 0,03 et 0,05 ; les très doués sont rares. En jeu : tirage autour de 0,04 (écart type 0,012), environ 6 sur 10 entre 0,03 et 0,05. | 🟢 tiré · 🔵 effet (#64) | #62, #64 |
| Espérance de vie | Entre 8 et 12 mois de jeu, pour les humains comme pour les animaux. | 🔵 | #64, #69 |
| Santé de départ | Entre 70 et 90 %. | 🔵 | #68 |
| Garçon ou fille | Une chance sur deux, quelle que soit la classe. L'apparence reste la même au début. Les textes s'accordent : « Villageoise », « courageuse », « Nolwenn est morte ». | 🟢 | #83 |
| Prénom | Un prénom breton de garçon ou de fille, pour les humains. Un prénom déjà porté au village n'est repris que si tous le sont. | 🟢 | #83 |

Exceptions au courage : les soldats, les archers et les chevaliers ripostent toujours 🟢 (`toujours_courageux` dans leur fiche ; le soldat et le chevalier sont en jeu depuis #46 et #47). Un ordre d'attaque du joueur est obéi, même par un peureux 🟢 (#39).

## 2.4 Les jauges qui changent en cours de partie
| Jauge | Échelle | Ce qu'elle mesure | Elle change… | Source |
|---|---|---|---|---|
| Points de vie | 0 → maximum | les blessures | à chaque coup | #38 |
| Fatigue | 0 % (frais) → 100 % (épuisé) | l'effort récent | en quelques minutes | #65 |
| Santé | 0 → 100 % | la forme physique | au fil des mois | #68 |
| Humeur | 0 (mécontent) → 100 (content) | ce que vit le personnage | selon ses ressentis et les événements ; 🟢 affichée et en jeu (voir ci-dessous) | #83, #88 |
| Âge | en mois | le temps passé | chaque mois | #64 |

🔵 La fatigue et l'entraînement se comptent en secondes de jeu ; les valeurs « par minute » sont données en vitesse normale. L'âge, la santé et l'alimentation suivent le calendrier (#57). Comme dans Age of Empires II, la vitesse de jeu accélère ou ralentit tout à la fois : en un mois, un personnage travaille et se fatigue autant, quelle que soit la vitesse.

Les bâtiments ont leurs propres jauges (PV, entretien, fondations) : voir [Bâtiments](05-batiments.md#51-règles-communes-à-tous-les-bâtiments).

### Fatigue (#65)
🟢 En jeu depuis le sprint 13. Réglages dans `resources/vie.cfg` (section `[fatigue]`), jauge dans `Life` ; les valeurs se régleront avec l'outil d'équilibrage (#67).

Points de fatigue par minute, avant l'effet de l'endurance :

| Activité | Fatigue par minute |
|---|---|
| Repos | −20 |
| Marche | +1 (décision du PO du 16 décembre, après l'outil d'équilibrage ; +2 avant) |
| Récolte | +3 (décision du PO du 16 décembre ; +5 avant) |
| Construction, réparation, entretien | +6 |
| Fuite | +8 |
| Combat | +10 |
| Entraînement | +12 |

| Niveau de fatigue | Effet |
|---|---|
| au-dessus de 50 % | −10 % de vitesse, de rendement (récolte, construction) et d'attaque |
| au-dessus de 80 % | −30 % |
| 100 % | le personnage s'assoit et se repose de lui-même jusqu'à 50 %, puis reprend sa tâche |

- L'endurance réduit la fatigue gagnée 🟢 : gain × 5 / endurance. Un villageois (endurance 5) suit le tableau ; un soldat (8) se fatigue 1,6 fois moins vite 🟡.
- La nuit et la canicule fatiguent davantage (`Conditions.fatigue`, #57, #58) 🟢.
- 🟢 La fatigue est gérée automatiquement ; un ordre du joueur remet le personnage en marche aussitôt, avec les malus.
- 🟢 Les malus s'appliquent à la vitesse, à la récolte, à la construction, à la réparation, à l'entretien et à l'attaque. Les bonus et malus se multiplient, jamais sous un quart.
- 🟢 Épuisé, il garde sa tâche, s'arrête (« z z z » au-dessus de lui, le corps tassé, en attendant un dessin « assis » dans l'atelier), puis la reprend à 50 %. Le narrateur (`epuise`) l'explique la première fois ; une bulle (`epuise`).
- 🟢 Affichage : une petite barre bleue sous la barre de vie du personnage sélectionné, et la ligne « Fatigue 35 % » (« 100 % · au repos ») dans sa fiche, en orange au-dessus de 50 %.
- Le lieu et l'heure comptent pour le repos : voir le tableau ci-dessous.
- Rester longtemps épuisé abîme la santé (#68).
- 🟢 Les animaux aussi (question 17, validée le 16 décembre) : épuisé, il s'allonge et s'endort, même en pleine charge ; il ne répond plus à l'appel de sa meute ; un coup le réveille, encore épuisé (−30 %). Le narrateur (`animal_endormi`) le signale la première fois.

Où se reposer : 🟢 en jeu · 🔵 valeurs validées par le PO le 16 décembre (question 14).

| Lieu | Efficacité du repos |
|---|---|
| Dans une maison | Parfaite : ×2. Les places sont limitées : 5 par maison, comme ses places de population. |
| Près de la Maison commune, à moins de 3 tuiles | Normale : la valeur du tableau plus haut. |
| Ailleurs, loin de la Maison commune | Réduite : ×0,5. |
| La nuit | ×1,5 en plus, quel que soit le lieu. |

Un personnage épuisé rejoint la maison libre la plus proche si elle est à moins de 5 tuiles ; sinon, il s'assoit sur place. 🟢 Dans la maison, il est invisible et hors d'atteinte, comme à l'abri ; il ressort une fois reposé, ou au premier ordre.

### Santé (#68)
🟢 En jeu depuis le sprint 13. Réglages dans `resources/vie.cfg` (sections `[sante]`, `[souffrance]`, `[alimentation]`), jauge dans `Life` ; les valeurs 🟡 se régleront avec l'outil d'équilibrage (#67).

En jeu, en points de santé par mois de jeu 🟢 · 🟡 valeurs :

| Cause | Effet |
|---|---|
| Repos | +8 par mois passé au repos (un quart du mois au repos : +2) |
| Nourri ce mois-ci | +3 par mois |
| Faim | −5 par mois, fois le nombre de mois de faim d'affilée |
| Âge | −2 par mois après 6 mois |
| En souffrance (blessures, épuisement, mauvaise santé) | −2 par journée de jeu, soit −6 par mois |
| Entraînement | voir #66 |

| Fait monter | Fait baisser |
|---|---|
| l'entraînement quand on est en forme | rester longtemps sous 50 % de PV |
| un repos régulier | passer beaucoup de temps au-dessus de 80 % de fatigue |
| être bien nourri 🔵 | l'entraînement quand on souffre |
| | l'âge, un peu chaque mois après un certain âge |
| | la faim |
| | plus tard, les maladies et les intempéries |

Effets 🟢 :
- **forces** : +10 % à 100 % de santé (de ×1 à 70 % jusqu'à ×1,1 à 100 %), −20 % sous 30 % ; sur la vitesse, le rendement et l'attaque, multiplié avec la fatigue ;
- **récupération** : à partir de 70 % de santé, le repos est 1,2 fois plus efficace ; à partir de 50 %, les blessures guérissent seules (voir « Guérison », #119) ;
- **vieillissement** : au-dessus de 80 % de santé, la perte de 5 % tous les 6 mois est réduite de moitié, et l'espérance de vie gagne jusqu'à 2 mois ;
- **maladies** : une santé basse rend plus fragile aux épidémies (#60, à venir).

#### Guérison (#119) 🟢
Réglages dans `resources/vie.cfg` (`[sante]`) et `resources/distances.cfg` (`[village] guerison`). Valeurs proposées 🟡, à régler en jouant.
- Hors combat, un blessé regagne 6 PV par minute (un PV toutes les 10 s), à partir de 50 % de santé ; deux fois moins en souffrance (par exemple sous la moitié de ses PV).
- ×2 au repos, inactif, ou à 18 m ou moins du centre de la Maison commune ; ×5 à l'hôpital (#119, `docs/05`), même en mauvaise santé.
- Pas de guérison au combat : tant qu'il frappe, et 10 s après chaque coup reçu.
- La fiche dit « PV 18 / 40 · guérit » (ou « · blessé » quand rien ne guérit) ; un grand blessé remis sur pied : narrateur `gueri` et bulle `gueri`.
- La technique Médecine (#85) accélère la guérison 🟢 (`Techniques.factor("guerison")` dans `scripts/life.gd`). Les animaux gardent la guérison de #68 (hors périmètre).

Affichage 🟢 : la ligne « Santé ♥ 78 % ↑ » de la fiche (la flèche suit sa pente du moment, en orange sous 30 %).

Alimentation 🟢 (décision du PO : la nourriture entretient la santé) : au début de chaque période de vie (30 minutes de jeu, soit 6 mois du calendrier), chaque humain prend 10 de nourriture dans le stock 🟡. Sans stock, il a faim : toast « Le village a faim : 3 sans nourriture » et le narrateur (`faim`). Sous 2 mois de réserve, toast « Nourriture : 1 mois de réserve ». Le bandeau montre la consommation à côté du compteur : « −50/mois ».

### En souffrance (#68)
🟢 En jeu depuis le sprint 13. Conséquences validées par le PO le 16 décembre (question 13).

Un personnage est **en souffrance** s'il est blessé (moins de 50 % de PV), épuisé (plus de 80 % de fatigue) ou en mauvaise santé (moins de 30 %).

Ce que cela change concrètement 🟢 :

| Conséquence | Détail |
|---|---|
| Il travaille moins bien | Les malus de sa cause s'appliquent : −30 % s'il est épuisé, −20 % en mauvaise santé ; blessé, il marche 20 % moins vite. Plusieurs causes se cumulent, comme tous les bonus et malus (voir plus bas). |
| Sa santé baisse | −2 % par journée de jeu tant que dure la souffrance, soit −6 % par mois. |
| Il récupère moins bien | La fatigue descend et les blessures guérissent deux fois moins vite. |
| Il ne progresse plus à l'entraînement (#66) | Aucun gain, et il risque d'y perdre quelques PV (voir l'entraînement plus bas). |
| Son humeur baisse | Il devient peu à peu mécontent (#88). |
| On le voit | Un « ! » orange au-dessus de lui, « En souffrance : blessé » dans sa fiche, un toast quand il entre en souffrance (au plus un toutes les deux minutes pour le même) : « Un villageois est en souffrance : blessé ». Le narrateur l'explique (`souffrance`) ; il le dit dans une bulle (`souffrance`). |
| Il en sort | Dès que la cause disparaît : repos (le mieux, dans une maison), nourriture, PV qui remontent. |

### Humeur aujourd'hui (#83)
🟢 En jeu. Ses effets sur le travail, le refus, la grève et les départs sont décrits à la [section suivante](#humeur-88). Les valeurs sont validées par le PO (décision 35).

- De 0 à 100. Sans aucun ressenti : 70. **Content** dès 60, **neutre** de 35 à 60, **mécontent** sous 35.
- Elle s'affiche dans le panneau de sélection : un petit visage (vert et souriant, jaune, rouge et triste) à côté du prénom, et le mot sur la ligne « Humeur ».
- Un clic sur le personnage lui fait dire ses ressentis du moment, du plus fort au plus faible (voir [les bulles](09-interface-et-recits.md#les-bulles-des-personnages-83)).

| Ressenti | Quand | Effet | Durée |
|---|---|---|---|
| Douleur | il est blessé | jusqu'à −40, selon les PV perdus ; il compte dès 10 % de PV perdus | tant qu'il est blessé |
| Peur | il est attaqué | −30 ; −15 pour un courageux | 20 s de jeu, relancée à chaque coup |
| Deuil | un villageois meurt : tout le village | −25 | 60 s de jeu |
| Joie | un animal abattu à moins de 400 pixels de lui | +20 | 30 s de jeu |

Un même ressenti qui revient relance sa durée et s'additionne, jusqu'à deux fois son effet. La fatigue, la faim, le froid et la maladie comptent aussi, tant que leur cause dure : voir la section suivante.

### Humeur (#88)
🟢 **En jeu** (sprint 13). Réglages dans `resources/vie.cfg`, section `[humeur]` ; règles dans `scripts/mood.gd` et `scenes/game/game.gd` (partie « L'humeur change le jeu »).

| Fait monter | Fait baisser | Statut |
|---|---|---|
| — | la faim, −20 | 🟢 (#68) |
| le repos au chaud dans une maison, +10 | l'épuisement (fatigue au-dessus de 80 %), −20 ; le froid loin des bâtiments, −10 | 🟢 (#65, #57) |
| — | la maladie (santé fragile ou souffrance), −15 ; les blessures, jusqu'à −40 | 🟢 (#68, #83) |
| une victoire (+20 près de l'animal abattu), un bâtiment terminé (+10 pour tous, 60 s) ; une découverte | la mort d'un camarade, −25 ; la peur, −30 ; une défaite, une apocalypse | 🟢 · 🔵 découverte, défaite, apocalypse (#85, #60) |
| des pauses | le surmenage : 15 minutes de travail sans pause de 30 s, −10 | 🟢 |
| une place pour l'intellectuel, à la bibliothèque | l'isolement d'un intellectuel sans rien à faire, −30 | 🟢 · 🟡 valeur |
| des impôts légers, jusqu'à +4 sans impôts | des impôts lourds, jusqu'à −20 à 30 % | 🟢 (#87, sprint 26) · 🟡 valeurs |

Les 8 scénarios, validés par le PO :

| # | Scénario | En jeu | Statut |
|---|---|---|---|
| 1 | Le cœur à l'ouvrage | À partir de 75, il travaille +10 % (récolte, chantier, réparation, entretien). | 🟢 · 🟡 seuil |
| 2 | Les bras qui traînent | Mécontent (sous 35) : −10 % à 35, jusqu'à −30 % à 0. | 🟢 |
| 3 | Le refus | Sous 20, il refuse une fois sur deux un ordre pénible (récolter, bâtir, réparer, s'entraîner), avec une bulle selon la cause (« Pas question, je suis épuisé ! ») et le narrateur. | 🟢 · 🟡 valeurs |
| 4 | La grève | Au moins la moitié du village (et au moins 3 personnes) mécontente : les mécontents arrêtent le travail et refusent tout ordre pénible. Toast d'alerte, narrateur avec la cause et le remède. Fin quand moins d'un tiers est mécontent. | 🟢 · 🟡 valeurs |
| 5 | Le départ | Mécontent un mois d'affilée : il quitte le village par le bord de la carte, sa place se libère, son expérience est perdue. Personne ne le remplace d'office. | 🟢 |
| 6 | La fête | Une meute entière abattue, un champ entièrement moissonné : +40 pour tout le village pendant 120 s, toast, narrateur, bulles ; pas plus d'une fête par mois pour la même raison. Plus tard : une découverte (#85). | 🟢 |
| 7 | Le deuil | À la mort d'un personnage, le village perd 25 points pendant 60 s (#83). | 🟢 |
| 8 | La contagion | Toutes les 5 s, l'humeur de chacun se rapproche de celle de ses voisins (3 tuiles) : 20 % de l'écart, 15 points au plus. | 🟢 · 🟡 valeurs |

Une retraite n'entraîne pas de deuil 🟢 (#89) : ceux qui sont près ont un petit moment de joie.

Un visage dans le bandeau du haut donne l'humeur moyenne du village (au survol : « Humeur du village : 66 / 100 », et « grève ! » pendant une grève) 🟢.

### Âge et expérience (#64)
🟢 En jeu depuis le sprint 13. Réglages dans `resources/vie.cfg` (sections `[age]` et `[experience]`), règles dans `scripts/life.gd` (`Life`), une par personnage, humains et animaux.

| Règle | Valeur | Statut |
|---|---|---|
| Âge | En mois de jeu, depuis l'arrivée du personnage : chacun compte ses propres mois (30 minutes de jeu en vitesse normale, 15 en rapide, une heure en lente). F8 (débogage) fait vieillir tout le monde d'un mois. | 🟢 |
| Espérance de vie | 8 à 12 mois, tirée à la création. Jusqu'à +2 mois en très bonne santé (#68). | 🟢 · 🔵 santé |
| Vieillissement | Tous les 6 mois : −5 % d'attaque et de défense (5 % de la valeur de départ). | 🟢 |
| Plancher du vieillissement | Jamais sous la moitié de la valeur de départ. | 🟢 |
| « Âgé » | Les 2 derniers mois de l'espérance de vie : depuis #89, « 9 mois · trop vieux » en orange dans la fiche, le toast « Un villageois est trop vieux : pensez à le remplacer », le narrateur (`age_avance`) et une bulle (`vieux`). | 🟢 |
| « Trop vieux » | Les 2 derniers mois de l'espérance de vie : « 9 mois · trop vieux » en orange dans la fiche (remplace « âgé »). Il produit encore, mais au minimum : un quart de son rendement (question 16, validée le 16 décembre). Voir la [retraite](03-humains.md#38-recrues-et-retraités---en-jeu-89). | 🟢 |
| Mort de vieillesse | Pour toutes les classes, animaux compris : il s'allonge, sans coup ni cri. Libère la place de population. Toast « Erwan est mort de vieillesse », avec le prénom (sans alerte rouge, #117), narrateur `mort_vieillesse`. Le deuil des camarades reste. | 🟢 |
| Intelligence | À la fin de chacun de ses mois : + potentiel × intelligence de départ. Potentiel 0 : jamais ; 0,10 : +10 % par mois. | 🟢 |
| Apprentissage par la pratique | À la fin de chacun de ses mois, chaque activité pratiquée fait progresser sa caractéristique : gain = potentiel × part du mois passée à cette activité × valeur de départ. Le premier progrès du village est expliqué par le narrateur (`progres`). | 🟢 |
| Affichage | Dans la fiche : l'âge en mois, le potentiel en étoiles (une par 0,02, sur 5) et de petites flèches ↑ ↓ sur les caractéristiques qui ont monté ou baissé depuis l'arrivée. | 🟢 |
| L'expérience reste acquise | Annuler un chantier ne retire pas l'expérience du travail fourni. | 🔵 (#53) |

Activités comptées 🟢 : récolte (à la hache, à la pioche, à la cueillette), construction (bâtir, réparer, entretenir), combat, fuite, marche (aller et venir), repos (attendre).

| Activité pratiquée | Caractéristique qui progresse |
|---|---|
| Récolte | force de récolte |
| Construction, réparation, entretien | force de construction |
| Combat | force d'attaque et de défense |
| Efforts en général | endurance |

Exemple 🔵 : avec un potentiel de 0,10, un personnage qui passe la moitié du mois à construire gagne +5 % de force de construction.

### Entraînement (#66)
🟢 En jeu depuis le sprint 13. Réglages dans `resources/vie.cfg` (section `[entrainement]`).

| Règle | Valeur | Statut |
|---|---|---|
| L'ordre | Bouton « S'entraîner » dans la fiche, pour un personnage ou tout un groupe : en avant pour un soldat ou un chevalier, sous « Autres tâches ▸ » pour un villageois ou un artisan (#162). Il s'entraîne sur place ; réplique (`ordre_entrainement`) et narrateur la première fois (`entrainement`). | 🟢 |
| Gain en forme | Toutes les 30 s d'entraînement sans interruption : +1 % (de la valeur de départ) d'attaque et de défense. | 🟢 |
| Santé | +20 par mois d'entraînement en forme ; −20 en souffrance 🟡. | 🟢 |
| En souffrance | L'ordre est obéi, mais aucun gain ; la santé baisse ; à chaque demi-minute, 3 chances sur 10 de perdre 5 % de ses PV 🟡 ; toast « Ce villageois est blessé : l'entraînement lui fait du mal ». | 🟢 |
| Plafond | +25 % au-dessus de la valeur de départ. | 🟢 |
| Fatigue | +12 par minute : trop s'entraîner fait basculer en souffrance, puis épuisé, il s'arrête. | 🟢 |
| Interruption | Une attaque ou un autre ordre arrête l'entraînement ; il ne reprend pas de lui-même. | 🟢 |
| Pendant ce temps | Il ne récolte pas et ne bâtit pas. | 🟢 |
| Qui | Tous les humains, pas les animaux. | 🟢 |
| Dessins (#299) | Une séance de quatre exercices, les mains vides : pas de côté bras levés (4 s), sauts en étoile (7 s), pas de côté (4 s), marche sur place (4 s), genoux hauts (7 s), marche (4 s). Un tour dure 30 s, comme une période de gain. En souffrance, il s'en tient aux pas de côté et à la marche. Le chevalier, en selle, sautille sur place. | 🟢 séance · 🟡 durées |

### L'outil d'équilibrage (#67)
🟢 En place depuis le sprint 13. `python3 -B tools/balance/simulate.py` simule, minute par minute de jeu, un personnage sur toute sa vie : âge, potentiel, apprentissage par la pratique, vieillissement, mort de vieillesse, entraînement, fatigue et santé. Il lit les mêmes fichiers que le jeu (`resources/vie.cfg`, `resources/classes.cfg`) : une seule source pour tous les réglages. Il écrit dans `tools/balance/resultats/` un tableau (`resultats.md`, avec les trois repères du PO et leur verdict) et une image de courbes par scénario : un villageois qui ne s'entraîne jamais, un peu, un soldat qui s'entraîne souvent, les potentiels 0, 0,05 et 0,10, un soldat qui construit beaucoup, un blessé qui s'entraîne, une armée du début de partie, et la durée d'une vie aux trois vitesses. Les courbes sont jointes à la PR de chaque changement de réglage. Depuis #129, il calcule aussi les **trajets de récolte** : ce qu'un villageois rapporte par minute selon la distance à la Maison commune (de 300 à 3 m de son bord à 36 à 90 m), avec `resources/distances.cfg`.

## 2.5 Formules
| Formule | Règle | Statut | Source |
|---|---|---|---|
| Dégâts sur un personnage | attaque − défense, au moins 1. | 🔵 | #62 |
| Dégâts sur un bâtiment | dégâts × coefficient de destruction (×1 à 100 % d'entretien, jusqu'à ×3 à 0 %). Un bon entretien n'empêche pas la destruction ; mais un bâtiment mal entretenu est plus fragile. | 🟢 | #55 |
| Réparation | 0,5 PV par seconde et par point de force de construction : villageois 0,5 PV/s 🟢, artisan 5 PV/s 🟢. | 🟢 | #45, #54 |
| Coût de la réparation | Remettre un bâtiment de 0 à 100 % de ses PV coûte la moitié de ses matériaux, payés au fur et à mesure (Maison commune : 1 bois pour 6 PV). En jeu, à valider par le PO. | 🟢 | #45 |
| Construction | 1 de travail par seconde et par point de force de construction. Maison : 60 de travail 🔵. | 🟢 | #53 |
| Maîtrise d'un bâtisseur | (force de construction + intelligence) × 5 %, au plus 100 % : villageois 25 %, artisan 80 %. Valeur 🔵. | 🟢 | #53 |
| Qualité des fondations | Moyenne des maîtrises des bâtisseurs, pondérée par le travail fourni par chacun. | 🟢 | #53, #55 |
| Variation individuelle | valeur de classe × (1 + un tirage entre −0,10 et +0,10). | 🔵 | #62 |

### Bonus et malus à appliquer aux forces
| Cause | Effet | Statut | Source |
|---|---|---|---|
| Froid (nuit ou hiver, loin d'un abri) | −10 % sur les forces, fatigue ×1,5 | 🔵 | #57 |
| Fatigue > 50 % / > 80 % | −10 % / −30 % | 🔵 | #65 |
| Santé à 100 % / sous 30 % | +10 % / −20 % | 🔵 | #68 |
| Blessé (sous 50 % de PV) | vitesse −20 % | 🔵 (décision 34) | #68 |
| Content / mécontent | +10 % / −10 à −30 % | 🟢 | #88 |
| Pluie / neige | vitesse −10 % / −20 % | 🔵 | #58 |
| Arme / armure en métal céleste | +30 % attaque / +30 % défense (soldat, archer, chevalier) | 🟢 | #86 |
| Trop vieux (2 derniers mois) | rendement ×0,25 | 🟢 | #64, #89 |

**Cumul** 🔵 (#62) : les bonus et malus s'appliquent l'un après l'autre, en multipliant. Exemple : la nuit (−10 %) et 80 % de fatigue (−30 %) donnent 0,9 × 0,7 = 0,63, soit −37 %. Plancher : jamais moins d'un quart de la valeur normale.
