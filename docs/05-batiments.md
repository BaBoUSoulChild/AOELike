# 5. Les bâtiments

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

Le système de construction est en jeu (#53) 🟢 : les villageois bâtissent la maison, qui augmente la population (#90). Les autres bâtiments arrivent un par un dans les sprints suivants.

## 5.1 Règles communes à tous les bâtiments
Une base commune `Building` 🟢 (#53), dont la Maison commune hérite, regroupe tout ce qui suit. Les bâtiments constructibles sont décrits dans `resources/batiments.cfg` (nom, coût, PV, travail, emprise, couleur) : on peut changer une valeur sans toucher au code 🟢.

### Jauges d'un bâtiment
| Jauge | Échelle | Ce qu'elle mesure | Source |
|---|---|---|---|
| Points de vie | 0 → maximum | Les dégâts reçus. Remontent par la réparation. | #38, #45 |
| Fondations | 0 → 100 % | La qualité de la construction, fixée à la fin du chantier. | #55 |
| Entretien | 100 → 0 % | L'usure due au temps. Baisse même sans attaque, remonte quand on entretient. | #55 |
| Coefficient de destruction | ×1 → ×3 | Le multiplicateur des dégâts subis, qui monte quand l'entretien baisse. | #55 |

### États de dégâts (#45)
🟢 En jeu sur la Maison commune. Seuils validés par le PO, à régler en test. La règle est commune (`scripts/damage_states.gd`) : la caserne et l'écurie la reprendront (#53).

| État | Points de vie | Apparence |
|---|---|---|
| Intact | au-dessus de 66 % | normale |
| Endommagé | de 33 à 66 % | tuiles arrachées (trous sombres où l'on voit les chevrons), murs fissurés |
| En feu | sous 33 % | trous plus grands, suie ; des flammes animées (6 images, 8 par seconde, au nouveau style) sortent des trous du toit |
| Ruine | 0 | il ne reste que le soubassement et le bas des murs, noircis, des gravats et des poutres calcinées ; ne se répare pas |

- Le dessin suit les points de vie dans les deux sens : un bâtiment réparé redevient endommagé, puis intact 🟢.
- La première fois qu'il est endommagé, le narrateur explique les dégâts et la réparation. Quand il prend feu : un toast d'alerte « La Maison commune est en feu » et le narrateur 🟢.
- Nouveau style ([direction artistique](12-direction-artistique.md)) : chaque bâtiment a son script `tools/pixel-art/make_<nom>_v2.py`, qui dessine l'image intacte et ses états à la taille de l'emprise, montrés à l'échelle 1 🟢. Leur zone de clic suit la silhouette du dessin (`tools/building_hit_shapes.py`) : à côté d'un toit pointu, un clic dans le vide ne sélectionne plus le bâtiment 🟢. Les flammes aussi (`fire.png`, 6 images de 64 × 104, `tools/pixel-art/make_fire_v2.py`) 🟢.
- Neige sur les toits 🟢 : en hiver, la neige se pose peu à peu sur les toits de tous les bâtiments, pendant le premier mois de la saison (clé `neige` de `resources/climats.cfg`), et aussi quand il neige ; elle fond au printemps. Chaque dessin a sa couche de neige (`<dessin>_snow.png`, `tools/pixel-art/make_snow_v2.py`), posée en fondu selon `Building.roof_snow`, recopiée de `Game.snow_level`. Pas de neige sur un bâtiment en feu ni sur une ruine.
- Débogage 🟢 : **F4** inflige 100 dégâts à la Maison commune, en attendant l'ennemi (#56).

Les bâtiments sont attaqués par l'ennemi, pas par les sangliers 🟢.

### Bois ou pierre
🟢 En jeu (#70) : le menu Construire propose chaque bâtiment en bois et en pierre (« Maison en bois · 30 bois », « Maison en pierre · 15 bois et 25 pierre »). Chaque version a son apparence ; la fiche du bâtiment affiche son matériau. Les résistances (usure, attaques, cataclysmes) viendront avec leurs tickets.

| | Bois | Pierre |
|---|---|---|
| Coût 🟢 | bois seulement | règle : un total 25 % plus élevé ; le bois en fait le tiers, arrondi à 5 (la moitié vers le haut), la pierre le reste, arrondi à 5 ; l'or ne change pas. Maison : 15 bois et 25 pierre. Un prix à part peut s'écrire dans `batiments.cfg` (`cout_pierre`) |
| Durée du chantier 🟢 | normale | ×1,5 🔵 (maison : 90 de travail au lieu de 60) |
| Points de vie 🟢 | normaux | ×1,5 |
| Réparation 🟢 | du bois | la moitié de ses matériaux : de la pierre et un peu de bois |
| Usure 🔵 | −30 % d'entretien par mois | −12 % par mois |
| Attaques | normal | résiste mieux |
| Feu et foudre | brûle | résiste |
| Séisme | souple : résiste mieux | rigide : se fissure davantage |
| Tornade | arraché | résiste |
| Tsunami | emporté | résiste mieux |

### Construction (#53)
🟢 En jeu. Les valeurs du sprint 10 sont validées par le PO 🔵 (décisions 25 à 31) ; celles encore marquées 🟡 sont à régler.

| Règle | Valeur | Statut |
|---|---|---|
| Qui construit | Tous les humains. Au joueur de s'organiser. | 🟢 |
| Menu | Bouton **Construire** à gauche, quand des villageois sont sélectionnés : la liste des bâtiments avec leur coût (« Maison · 30 bois »), grisés si les ressources manquent. | 🟢 |
| Placement | Un fantôme suit la souris : losange vert si l'emplacement est libre, rouge sinon (ressource, bâtiment, chantier, bord de carte). Clic pour poser, clic droit ou Échap pour annuler. Au doigt : tap pour placer le fantôme, puis boutons ✓ et ✕. Un clic sur une place rouge : toast « Emplacement occupé ». | 🟢 |
| Coût | Retiré à la pose. Les villageois sélectionnés partent aussitôt bâtir (« Au chantier ! »). | 🟢 |
| Étapes du chantier | Fondations (des pieux et des cordeaux), puis échafaudage à partir de 50 % du travail 🔵, puis terminé. Au nouveau style, un dessin par taille d'emprise (`site_foundation_N.png`, `site_scaffold_N.png`, `make_construction_site_v2.py`), à l'échelle 1. Le chantier démarre à 1 PV ; les PV montent avec le travail. | 🟢 |
| Vitesse | Chaque bâtiment demande une quantité de travail ; chaque bâtisseur fournit 1 de travail par seconde et par point de force de construction, un coup de marteau par seconde. Maison : 60 de travail 🔵, soit une minute pour un villageois seul. Plusieurs bâtisseurs s'additionnent. Un artisan seul bâtit une maison en 6 s 🟢, et bâtira une caserne en 40 s 🔵. | 🟢 |
| Reprendre un chantier | Clic droit de villageois sur le chantier. | 🟢 |
| Fin du chantier | Toast « La maison est terminée », le narrateur donne la qualité des fondations, un bâtisseur s'en réjouit. Les bâtisseurs s'arrêtent sur place. | 🟢 |
| Annulation | Bouton « Annuler le chantier » dans son panneau. On récupère le pourcentage restant : un chantier fait à 40 % rend 60 % des matériaux, arrondis vers le bas. Les bâtisseurs gardent l'expérience du travail fourni. | 🟢 |
| Panneau du chantier | En haut à gauche, quand aucun villageois n'est sélectionné : « Chantier : la maison », PV, étape, avancement, bâtisseurs et qualité des fondations en cours. | 🟢 |
| Chantier détruit | Il disparaît, sans ruine. | 🟢 |
| Échelle des coûts | Maison commune < caserne < écurie. | 🟢 |
| File de production | Chaque bâtiment déclare ce qu'il produit : coût, durée, places de population (`resources/classes.cfg`).  Le personnage produit sort devant le bâtiment, sur une tuile libre, à l'écart des autres (#156). | 🟢 |

### Coûts et points de vie
🔵 Validés par le PO (#53). Version bois ; la version pierre suit la règle de #70, en jeu 🟢 (`BuildingCatalog.stone_cost`) : environ 1/3 de bois et 2/3 de pierre, pour 25 % de plus, et des PV ×1,5. L'or ne change pas.

| Bâtiment | Coût (bois) | PV (bois) | Coût (pierre) | PV (pierre) |
|---|---|---|---|---|
| Maison commune | 200 bois (référence, non constructible) | 600 | — | — |
| Maison | 30 bois | 100 | environ 15 bois et 25 pierre | 150 |
| Ferme | 60 bois | 100 | environ 25 bois et 50 pierre | 150 |
| Camp de bûcheron, camp de mineur (#135) | 100 bois 🔵 | 200 🔵 | — (bois seulement) | — |
| Hôpital (#119) | 300 bois et 200 or 🟡 | 500 🟡 | — (bois seulement) | — |
| Port de pêche (#225) | 100 bois 🟡 | 250 🟡 | environ 40 bois et 85 pierre | 375 |
| Chantier naval (#226) | 250 bois et 100 or 🟡 | 500 🟡 | environ 105 bois, 210 pierre et 100 or | 750 |
| Hutte de sorcière (celle de la sorcière, #183) | — | 150 | — | — |
| Abri | 100 bois | 300 | environ 40 bois et 85 pierre | 450 |
| Marché | 175 bois | 350 | environ 75 bois et 145 pierre | 525 |
| Forge | 150 bois et 50 or | 350 | environ 65 bois, 125 pierre et 50 or | 525 |
| Bibliothèque | 200 bois et 100 or | 400 | environ 85 bois, 165 pierre et 100 or | 600 |
| Caserne | 225 bois et 50 or | 450 | 95 bois, 185 pierre et 50 or | 675 |
| Écurie | 250 bois et 125 or | 500 | environ 105 bois, 210 pierre et 125 or | 750 |
| Observatoire | — (pierre seulement) | — | 100 bois, 250 pierre et 100 or | 600 |
| Digue, par tuile | — (pierre seulement) | — | 30 pierre | 200 |
| Palissade, par tuile | 10 bois | 120 🟡 | — (bois seulement) | — |
| Porte de palissade | 25 bois 🟡 | 150 🟡 | — (bois seulement) | — |

Les montants « environ » sont calculés avec la règle de #70 et arrondis à 5 près.

### Fondations, usure et entretien (#55)
Les réglages sont regroupés dans `scripts/upkeep.gd`.

| Règle | Valeur | Statut |
|---|---|---|
| Qualité des fondations | Moyenne des maîtrises des bâtisseurs, pondérée par le travail de chacun, fixée à la fin du chantier et affichée dans le panneau. Maîtrise = (force de construction + intelligence) × 5 % 🔵, au plus 100 %. | 🟢 |
| Repères | Bâti par des artisans : environ 80 %. Par des villageois : environ 25 %. La Maison commune de départ : 100 %. | 🟢 |
| Vitesse d'usure | Elle suit le calendrier : bois −30 % par mois, pierre −12 % par mois, en moyenne selon la composition (l'or ne s'use pas). Tant que le calendrier (#57) n'existe pas, un mois dure 30 minutes de jeu 🔵 (décision 28, comme la vitesse normale du calendrier) : −1 % et −0,4 % par minute. Sans entretien, une maison de villageois s'effondre en 40 minutes, la Maison commune en 1 h 40. Multipliée par 1 pour des fondations parfaites, jusqu'à 3 pour les pires. | 🟢 |
| Coefficient de destruction | ×1 à 100 % d'entretien, montée régulière jusqu'à ×3 à 0 %. À 50 %, un coup de 10 en fait 20. Il s'applique à tous les coups reçus. | 🟢 |
| Sous 50 % d'entretien | Le bâtiment a l'air négligé : couleurs passées, mousse, planches disjointes (dessins `*_neglected.png` de la Maison commune et des maisons, tirés par leurs scripts `_v2` : mousse, fleurs fanées, taches). Endommagé ou en feu, ce sont les dessins de dégâts qui l'emportent. | 🟢 |
| Sous 25 % | Il perd 5 % de ses PV par minute 🔵. Toast d'alerte « La maison menace de s'effondrer » et narrateur, une fois par passage sous le seuil. | 🟢 |
| À 0 % | Toast d'alerte « La maison va s'effondrer : écartez-vous ! », puis 5 secondes 🔵 plus tard il s'effondre et devient une ruine. La file de production est remboursée. | 🟢 |
| Effondrement | Blesse les unités à moins de 3 m (une tuile) de l'emprise : 20 dégâts pour une maison (3 tuiles de côté), +5 par tuile de côté en plus (caserne 30, Maison commune 35), 40 au plus (#125). | 🟢 |
| Entretenir | Bouton « Entretenir (3 bois) » de la fiche du bâtiment, dès qu'il manque 1 % (décision du PO, 16/12, #155) : le plus proche des humains libres y va, un artisan d'abord ; grisé « Entretien en cours » pendant ce temps. Le clic droit n'entretient plus un bâtiment intact ; sur un bâtiment blessé, il répare les PV, puis remonte l'entretien. Sans les matériaux en réserve, l'ordre est refusé tout de suite : « Il faut du bois pour entretenir la maison » (ou « pour réparer »). Vitesse : 0,1 % par seconde et par point de force de construction 🔵 (villageois 6 % par minute, artisan 60 %). Bulles « Un coup d'entretien, et ça repart. », « Bien entretenu, il tiendra. ». | 🟢 |
| Coût de l'entretien | Les matériaux du bâtiment, hors or : remettre de 0 à 100 % coûte 20 % de ses matériaux, payés au fur et à mesure, une unité à la fois. Exemple : caserne en bois, 4,5 bois par tranche de 10 %. Sans stock, l'entretien s'arrête : toast « Plus de bois : l'entretien s'arrête » et narrateur. | 🟢 |
| Reprise des fondations | Bouton « Reprendre les fondations (8 bois) » dans la fiche du bâtiment. Il coûte un quart du prix (arrondi au-dessus) et demande la moitié du travail du chantier 🔵 (décision 30). L'artisan le plus proche s'y met, et d'autres artisans peuvent l'aider d'un clic droit ; un villageois ne le peut pas. À la fin, les fondations prennent la qualité des artisans, si elle est meilleure. Sans artisan, le bouton est grisé : « Reprendre les fondations : il faut un artisan ». Quand aucun artisan ne ferait mieux (d'au moins 1 point), il est grisé aussi : « Fondations au niveau de vos artisans », et rien n'est payé (#114, recette du sprint 10). | 🟢 |
| Intempéries | L'orage et la neige accéléreront l'usure (#58) : un facteur prévu dans les réglages, à 1 tant qu'il n'y a pas de météo. | 🔵 |
| Panneau | Affiche les fondations, l'entretien, les dégâts subis (« ×1,4 ») et le matériau. | 🟢 |

### Réparation (#45)
- Clic droit de villageois sélectionnés sur un bâtiment abîmé 🟢 : ils y vont (« Je prends mon marteau. »), déposent leur charge s'ils en portent, puis réparent à coups de marteau, un par seconde.
- La vitesse dépend de la force de construction 🟢 : 0,5 PV par seconde et par point. Villageois : 0,5 PV/s (de 0,45 à 0,55 selon le villageois), très, très, très lent : 20 minutes pour une Maison commune de 600 PV. Plusieurs villageois s'additionnent 🟢. Artisan : 5 PV/s 🟢 (#54).
- Payante, comme dans Age of Empires II 🟢 🔵 (décision 15) : remettre un bâtiment de 0 à 100 % de ses PV coûte la moitié de ses matériaux (bois, pierre ; pas l'or), payés au fur et à mesure. La Maison commune vaut 200 bois : 100 bois pour 600 PV, soit 1 bois pour 6 PV, payé d'avance une unité à la fois. Exemple, plus tard : une caserne en bois à moitié détruite coûtera environ 56 bois à réparer.
- Sans bois, la réparation s'arrête : toast « Plus de bois : la réparation s'arrête » et narrateur 🟢. Il faut relancer d'un clic droit.
- Réparé : toast « La Maison commune est réparée », et le villageois s'en réjouit (« Comme neuf ! ») 🟢.
- Attaqué pendant la réparation : il riposte ou s'abrite, puis reprend son marteau 🟢.
- Une ruine ne se répare pas : clic droit refusé, « Une ruine ne se répare pas » 🟢.
- La réparation remonte les PV ; l'entretien est une autre jauge (#55). Le clic droit sur un bâtiment blessé fait les deux : les PV d'abord, puis l'entretien 🟢 ; un bâtiment intact s'entretient depuis sa fiche (#155).

## 5.2 Les bâtiments

### Maison commune
🟢 **En jeu**. Appelée « Town Center » jusqu'à l'audit de la V1 (#176, décision 78) ; le code garde `TownCenter`. Le cœur du village : dépôt des ressources et production des villageois.

| Caractéristique | En jeu aujourd'hui 🟢 | Prévu | Source |
|---|---|---|---|
| Position | Tuile (5, 10) | — | |
| Emprise | 6 × 6 tuiles, 18 m de côté, un manoir (#125) ; avant, 1 tuile. Le dessin d'origine est agrandi six fois en attendant d'être redessiné à la bonne taille 🟡. Le dessin est trié en profondeur par le centre de l'emprise. Les villageois contournent l'emprise. | — | #35, #125 |
| Points de vie | **600**, barre de vie au-dessus du toit quand elle est sélectionnée ou abîmée ; remontent par la réparation | — | #38, #45 |
| États de dégâts | intact, endommagé, en feu (flammes animées), ruine, selon ses PV | — | #45 |
| Ruine | à 0 PV : la ruine dessinée, plus basse (sa zone de clic aussi) ; plus de production (file vidée) ni de dépôt (les villageois gardent leur charge) ; elle reste un obstacle et ne se répare pas. Toast d'alerte « La Maison commune est détruite ». Ceux qui s'y étaient réfugiés errent sur son sol, visibles (voir « À l'abri dans une ruine ») | — | #38, #45 |
| Coût de référence | non constructible | 200 bois 🔵, toujours non constructible | #53 |
| Fondations | parfaites | — | #53, #55 |
| Produit | Villageois : 50 bois, 5 s, 1 place ; artisan : 50 bois et 25 or, 8 s, 1 place 🟢 (lus dans `resources/classes.cfg`) | — | #53, #54 |
| File | Sans limite propre ; bornée par les places de population. Un villageois prêt sans place attend dans la file (#90) | barre de progression sur le bouton 🟢 | #61, #90 |
| Population | Donne les 10 places de départ ; +5 par maison terminée, jusqu'à 50 (#90). En ruine, il ne donne plus de places 🔵 | — | #90 |
| Dépôt | Toutes les ressources récoltées, au bord de l'emprise. Depuis #135, les camps de bûcheron et de mineur prennent le bois, l'or et la pierre quand ils sont plus près 🟢 | — | #53, #135 |
| Sélection | Clic sur tout le bâtiment, toit compris ; anneau doré au sol, à la taille de l'emprise | — | #33 |
| Refuge | — | les peureux s'y abritent 🔵 ; pas de froid à proximité 🔵 ; on s'y repose bien, moins bien au loin 🔵 (le repos parfait est dans les maisons) | #39, #57, #65 |
| Défaite | — | perdre la Maison commune fait perdre la partie 🔵 | #56 |
| Ambiance | — | fumée de cheminée, fenêtres éclairées la nuit 🔵 | #51, #57 |

**Apparence** 🟢 (nouveau style) : un manoir au toit rose en écailles, murs crème à colombages, fenêtres en arc et jardinières, grande porte en arc, lanterne lilas et fanion. `assets/civilizations/bretons/buildings/town_center/town_center.png`, 800 × 780, dessiné à la taille de son emprise (6 tuiles) et montré à l'échelle 1, tiré par `tools/pixel-art/make_town_center_v2.py`. La caméra démarre centrée sur lui. États (#45, #55), à la même taille : `town_center_neglected.png`, `town_center_damaged.png`, `town_center_burning.png`, `town_center_ruin.png`, et les vitres allumées du soir `town_center_lights.png` ; flammes : `fire.png`, une bande de 6 images de 64 × 104 au nouveau style (`make_fire_v2.py`).

**Anneau de sélection** 🟢 : un trait d'or en pixel art, tracé au sol juste au large des coins du bâtiment (`SelectionRing`, comme celui des personnages). Il remplace la teinte jaune (#33).

**Zone de clic** 🟢 (#33) : l'emprise au sol et tout le dessin. Un villageois ou une ressource dessiné derrière le bâtiment est caché : un clic à cet endroit va à la Maison commune. Devant elle, c'est l'objet de devant qui est choisi.

### Caserne
🟢 **En jeu** (#46, #53). Produit le soldat et l'archer (#248). Classe `Barracks` (`scenes/entities/barracks.gd`), fiche `[caserne]` de `resources/batiments.cfg`.

| Caractéristique | En jeu |
|---|---|
| Coût en bois | 225 bois et 50 or 🟢 |
| Coût en pierre | 95 bois, 185 pierre et 50 or 🟢 |
| Points de vie | 450 en bois, 675 en pierre 🟢 |
| Emprise | 5 × 5 tuiles, 15 m (#125) ; dessin d'origine agrandi 2,5 fois, à redessiner 🟡 |
| Chantier | 400 de travail 🟢 : un artisan seul en 40 s, un villageois seul en 6 min 40 ; en pierre ×1,5 |
| Produit | Soldat : 40 nourriture et 20 or, 10 s, 1 place 🟢. Archer : 50 nourriture et 40 bois, 12 s, 1 place 🟢 🟡. Bouton « Produire soldat » sous sa fiche ; clé `produit` de sa fiche |
| Places de population | aucune 🟢 |
| Apparence | Nouveau style 🟢 : longue salle au toit à deux pans, étendard bleu aux épées croisées qui flotte au vent, cour d'entraînement (mannequins de paille, râtelier de lances et de boucliers, cibles, tonneaux, clôture basse) ; en bois (colombages, toit rose) et en pierre (pierres rondes, toit lilas), avec les états de dégâts. Emprise de 5 tuiles, échelle 1, `tools/pixel-art/make_barracks_v2.py` |
| Récit | Toast « La caserne est terminée », le narrateur explique qu'elle produit des soldats 🟢 |

### Écurie
🟢 **En jeu** (#47, #53). Produit le chevalier. Le bâtiment le plus cher 🟢. Classe `Stable` (`scenes/entities/stable.gd`), fiche `[ecurie]` de `resources/batiments.cfg`.

| Caractéristique | En jeu |
|---|---|
| Coût en bois | 250 bois et 125 or 🟢 |
| Coût en pierre | 105 bois, 210 pierre et 125 or 🟢 |
| Points de vie | 500 en bois, 750 en pierre 🟢 |
| Emprise | 5 × 5 tuiles, 15 m (#125) ; dessin d'origine agrandi 2,5 fois, à redessiner 🟡 |
| Chantier | 450 de travail 🟡 : un artisan seul en 45 s, un villageois seul en 7 min 30 ; en pierre ×1,5 |
| Produit | Chevalier : 60 nourriture et 75 or, 14 s, 2 places 🟢 |
| Places de population | aucune 🟢 |
| Apparence | Nouveau style 🟢 : grange basse et longue, grandes portes, porte du fenil et sa poulie, quatre box (deux chevaux qui hochent la tête et clignent des yeux ; ils ont fui quand elle brûle), lanterneau et girouette ; devant, un paddock avec abreuvoir, bottes de foin, selle et clôture ; en bois et en pierre, avec les états de dégâts. Emprise de 5 tuiles, échelle 1, `tools/pixel-art/make_stable_v2.py` |
| Récit | Toast « L'écurie est terminée », le narrateur explique qu'elle produit des chevaliers 🟢 |

### Bibliothèque
🟢 **En jeu depuis le 21/12** (#85). Le lieu de la recherche et du développement 🔵. Code : `scenes/entities/library.gd` (`Library`), `[bibliotheque]` de `resources/batiments.cfg` ; dessin `tools/pixel-art/make_library_v2.py` (salle d'étude en pierre, toit d'ardoises bleues, enseigne au livre ouvert, pupitre, cadran solaire).

| Caractéristique | En jeu |
|---|---|
| Matériau | Bois ou pierre 🟢 |
| Coût, PV | 200 bois et 100 or, 400 PV (version bois) 🟢 ; travail 400, emprise 4 tuiles (12 m) 🟡 |
| Fonctionnement | Clic droit avec des personnages sélectionnés : ils entrent comme chercheurs (4 places 🟡), invisibles et hors d'atteinte. Chacun apporte son intelligence en savoir par seconde, freinée par la fatigue, la santé, l'humeur et l'âge 🟢. Chercher fatigue de 2 points par minute 🟡 et fait progresser l'intelligence (#64) 🟢. Épuisé, un chercheur souffle sur place sans rien apporter 🟡 |
| Fiche | Chercheurs, recherche en cours ; « Recherches… » ouvre l'arbre des techniques ; « Faire sortir les chercheurs » 🟢 |
| Si elle est détruite | Les chercheurs sortent ; la recherche s'arrête, sans rien perdre ; elle reprend à la reconstruction (narrateur) 🟢 |
| Stratégie | Cible prioritaire de l'ennemi : il faut la protéger 🔵 (l'ennemi ne la vise pas encore en particulier) |

Techniques : voir [Ennemi, savoir et commerce](10-ennemi-savoir-commerce.md#102-recherche-et-développement).

### Forge
🟢 **En jeu** (#86, 21/12). Débloquée par la technique « Forge du métal céleste » 🔵.

| Caractéristique | En jeu |
|---|---|
| Matériau | Bois ou pierre 🔵 |
| Coût, PV | 150 bois et 50 or, 350 PV (version bois) 🔵 ; emprise 3 × 3, travail 350 🟡 |
| Accès | Grisée au menu « Construire » tant que la technique « Forge du métal céleste » (#85) n'est pas découverte ; le chantier est refusé 🟢. Le métal vient des cratères de météorite (#77) 🟢 |
| Forgeron | Clic droit avec un personnage sélectionné : il entre (1 place 🟡), invisible et hors d'atteinte. Il forge selon sa force de construction (#62) : villageois 1, artisan 10 par seconde, freinée comme son rendement 🟢. Forger compte comme construire (expérience, fatigue) 🟢 |
| Produit | Depuis la fiche : « Forger une arme » (15 métal céleste, 20 or 🟡, travail 120 🟡) et « Forger une armure » (20 métal, 30 or 🟡, travail 160 🟡), payées tout de suite et forgées dans l'ordre 🟢 |
| S'équiper | Les pièces finies attendent à la forge (« Prêt à porter ») ; un soldat, un archer ou un chevalier, clic droit sur la forge, va prendre ce qui lui manque, devant le côté droit de la cour et à côté de ceux qui y sont déjà : arme +30 % d'attaque, armure +30 % de défense 🔵. Les autres classes n'en portent pas 🟡 |
| Apparence | Atelier de pierre et de bois, toit de tuiles, cheminée, foyer rougeoyant, enclume, lingots bleus ; lueur bleutée et étoile sur les soldats équipés 🟢 |
| Si elle est détruite | Le forgeron sort ; la commande en cours attend une forge debout 🟢 |

### Marché
🟢 **En jeu** (décision 101, 22/12) : de l'or contre du bois ou de la nourriture, sans fin, dès le départ. Depuis le sprint 25, avec la technique « Monnaie », on y frappe des pièces et un [marchand de passage](10-ennemi-savoir-commerce.md#le-marchand-de-passage-sprint-25) s'y installe 🟢 (#87) ; depuis le sprint 26, les prix suivent l'offre et la demande, et les [impôts](10-ennemi-savoir-commerce.md#les-impôts-sprint-26) s'y règlent 🟢 ; les autres villages restent au backlog. Code : `Market` (`scenes/entities/market.gd`), `Trade` (`scripts/trade.gd`, le cours), `[marche]` de `batiments.cfg`.

| Caractéristique | Valeur |
|---|---|
| Matériau | Bois ou pierre 🔵 (même dessin) 🟢 |
| Coût, PV | 175 bois, 350 PV (version bois) 🔵 🟢 ; travail 200, 3 × 3 tuiles 🟡 |
| Condition | Aucune : ni or, ni technique, pour dépanner un village à sec 🟡 |
| Échange | Depuis sa fiche : 20 or contre 75 bois ou contre 60 nourriture au cours de base (100 et 80 avant le sprint 26), tout de suite 🟡 |
| Prix | Il suit [le cours des ressources](10-ennemi-savoir-commerce.md#le-cours-des-ressources-sprint-26) : les réserves du village, et +15 % sur l'or, −5 % sur ce qu'on donne à chaque achat, effacés de moitié toutes les 2 minutes ; la guerre et les malheurs peuvent provoquer un [krach](10-ennemi-savoir-commerce.md#le-krach-sprint-26) 🟡 |
| Plusieurs marchés | Le prix est commun à tout le village 🟡 |
| Apparence | Petite halle de bois au toit rose, étal à l'auvent rayé, balance et pièces, bûches, sacs et cageots (`make_market.py`) ; pas de couche de neige 🟢 |
| S'il est détruit | Plus d'échange ni de frappe, et le marchand repart ; le cours continue de revenir à la normale 🟢 |

### Hutte de sorcière
🟢 **En jeu** (sprint 19, #78 ; depuis #183, c'est celle de la sorcière de la forêt). `WitchHut` (`scenes/entities/witch_hut.gd`), `[hutte_sorciere]` de `batiments.cfg`.

| Caractéristique | Valeur |
|---|---|
| Qui la bâtit | La sorcière, au milieu d'une forêt (`ForestWitch`) ; elle n'est plus au menu « Construire » (`constructible = false`) 🟢 |
| PV | 150 PV 🟢 ; 2 × 2 tuiles ; une clairière autour, et les arbres devant elle s'effacent pour qu'on la voie 🟢 |
| La casser | Habitants sélectionnés, clic droit dessus : en ruine, la sorcière s'en va plus loin 🟢 |
| Produit | Rien (on ne produit plus de sorcière, #183) 🟢 |
| Apparence | Nouveau style 🟢 : hutte ronde et tordue sous un chaume pointu lilas, chaudron, champignons ; avec les états de dégâts (`tools/pixel-art/make_witch_hut_v2.py`) |

### Observatoire
🟢 En jeu depuis le sprint 24 (#78). Débloqué par la technique « Astronomie » de la bibliothèque (#85). Réglages : `[observatoire]` de `resources/batiments.cfg`.

| Caractéristique | En jeu |
|---|---|
| Matériau | Pierre seulement 🟢 |
| Coût, PV | 100 bois, 250 pierre et 100 or, 600 PV 🟢 |
| Emprise, travail | 3 × 3 tuiles (9 m), 600 de travail 🟡 |
| Astronome | une place 🟡 ; clic droit avec des personnages sélectionnés : le plus intelligent y entre, s'il a au moins 5 d'intelligence 🟡 (villageois 4, artisan 6 ; elle monte en étudiant). Sinon, un refus expliqué. Observer compte comme étudier (expérience, fatigue) 🟢 |
| Annonce | tant que l'astronome y est, même quand il se repose : chaque vraie apocalypse 30 min de jeu avant (six journées) 🟡, avec sa force et sa zone exacte ; 1 alerte sur 10 est fausse 🟢. Voir [8.3](08-apocalypses.md#83-prévoir-les-apocalypses-78) |
| Fiche | l'astronome, ce que le ciel annonce, « Faire sortir l'astronome » 🟢 |
| Détruit | l'astronome sort, plus rien n'est annoncé 🟢 |
| Apparence | Nouveau style 🟢 : tour ronde de pierre, coupole bleue fendue, lunette de laiton, sphère armillaire ; avec les états de dégâts (`tools/pixel-art/make_observatory_v2.py`) |
| Tenu par | Un personnage intelligent 🔵 |
| Prédictions | Zone précise, plusieurs journées à l'avance ; 1 alerte sur 10 est fausse 🔵 ; ne rate jamais une vraie apocalypse 🔵 |
| Apparence | Tour avec coupole et lunette 🔵 |

### Abri
🟢 **En jeu** (sprint 19, #60). Refuge pendant les catastrophes : une cave à demi enterrée sous un tertre. `Shelter` (`scenes/entities/shelter.gd`), `[abri]` de `batiments.cfg`.

| Caractéristique | Valeur |
|---|---|
| Forme | Dès le début, un abri en bois 🟢. La technique « Abris » (#85) donne un abri en pierre plus grand 🔵. |
| Protège contre | Toutes les apocalypses : à l'abri, personne n'est touché (au séisme : ni l'équilibre perdu, ni les effondrements) 🟢 ; la tornade et les météorites viendront 🔵 |
| Utilisation | Le bouton « Alarme » y envoie tous les personnages (l'abri le plus proche qui a de la place, à 150 m au plus 🟡, sinon la Maison commune) ; « Fin d'alerte » les renvoie au travail 🟢 |
| Coût, PV | 100 bois, 300 PV 🟢 ; travail 100, 3 × 3 tuiles 🟡 |
| Capacité | 15 personnes 🟡 (`[abri] places` d'`apocalypses.cfg`) |
| Disponible | Dès le début, sans recherche 🟢 |
| En ruine | N'accueille plus personne 🟢 |

### Palissade
🟢 En jeu depuis le sprint 24 (#193). Le mur de bois du village : `Palisade` et `PalisadeGate`, sur la base commune `Wall` (`scenes/entities/wall.gd`), partagée avec la digue.

| Caractéristique | Valeur |
|---|---|
| Rôle | Fermer le passage aux animaux et aux ennemis ; elle n'arrête ni les flèches ni l'eau 🟢 |
| Pose en ligne | À la souris, cliquer-glisser du premier au dernier tronçon ; aperçu de chaque case (rouge : prise, elle reste vide), nombre de tronçons et prix total dans l'aide. Au doigt, un tap loin du dernier tronçon posé tire la ligne jusque-là. Un seul coude, le plus long côté d'abord. Si les réserves manquent, la ligne s'arrête avant. La digue se pose pareil 🟢 |
| Bâtisseurs | Répartis le long de la ligne, ils passent d'un tronçon à l'autre ; un seul message quand toute la ligne est finie 🟢 |
| Porte | « Porte de palissade » : le village passe, pas les animaux ni les ennemis ; sur une case libre ou à la place d'un tronçon 🟢 |
| Coût, PV, travail | Tronçon : 10 bois, 120 PV, 20 de travail. Porte : 25 bois, 150 PV, 30 de travail 🟡 |
| Ennemis | Ils cherchent un passage, puis passent par la brèche ; si tout est fermé, ils attaquent le mur qui les arrête. Un mur n'est jamais leur but 🟢 |
| Brèche | Un tronçon en ruine laisse passer tout le monde ; un tronçon neuf se pose à sa place (digue comprise) 🟢 |
| Usure | Aucune (`usure = false`) : seuls les coups, le feu et les catastrophes l'abîment 🟡 |
| Apparence | Comme celle du camp ennemi, au fanion bleu dans les angles ; dessin par combinaison de voisins, `tools/pixel-art/make_palisade_v2.py` 🟢 |
| Pas encore | Une version en pierre ⚪ |

### Digue
🟢 En jeu depuis le 21/12 (#76), avec le tsunami (voir docs/08 § 8.8).

| Caractéristique | Valeur |
|---|---|
| Rôle | Construite le long de la côte, elle arrête la vague du tsunami ; si elle cède, l'eau passe en allant moitié moins loin 🟢 |
| Pose | Une tuile (3 m) par chantier ; la pose recommence aussitôt pour la tuile suivante, à la souris et au doigt (`en_ligne = true`), et les bâtisseurs passent d'un tronçon au suivant (22/12) ; les tuiles voisines se relient en un seul mur (`Dike`, dessin par combinaison de voisins comme la palissade, `make_dike.py`) 🟢 |
| Porte | « Porte de digue » (`DikeGate`, demande du PO, 22/12) : le village passe, pas les animaux ni les ennemis ; elle arrête l'eau comme un tronçon et peut en remplacer un. 20 bois et 30 pierre, 200 PV, 30 s de travail 🟡 |
| Passage | Personne ne la traverse, dès le chantier (décision du PO, 22/12) : on la contourne ; un passage entièrement fermé fait refuser l'ordre, et un ennemi bloqué attaque la digue ; en ruine, elle laisse passer. Elle ne brûle pas 🟢 |
| Entretien | Une digue mal entretenue cède plus vite (le choc de la vague × entretien) 🟢 |
| Coût, PV | 30 pierre et 200 PV par tuile de digue, 20 s de travail ; pierre seulement, sans le × 1,5 de la pierre (`BuildingCatalog.stone_only`) 🔵 🟢 |
| Disponible | Dès le début, en digue simple 🔵. La technique « Digues » (#85) la rend plus solide 🔵. |

### Maison
🟢 **En jeu** (#90). Augmente la population.

| Caractéristique | En jeu aujourd'hui 🟢 | Prévu |
|---|---|---|
| Construction | Par le menu Construire (#53). En bois : 30 bois, 100 PV, 60 de travail 🔵 (une minute pour un villageois seul). En pierre (#70) : 15 bois et 25 pierre, 150 PV, 90 de travail | — |
| Emprise | 3 × 3 tuiles, 9 m de côté (#125) ; avant, 1 tuile. Dessin d'origine agrandi trois fois, à redessiner 🟡 | longère rectangulaire 4 × 2 🟡 |
| Places | **+5 places** de population, une fois terminée (un chantier n'en donne pas). La Maison commune donne les 10 de départ ; jamais plus de **50** au total, quel que soit le nombre de maisons. Valeurs dans `resources/batiments.cfg` (`places`) | — |
| Bandeau | La population et les places, par exemple « 12/15 » | — |
| Refus | Toast « Population maximum : construisez une maison » ; à 50 : « Population maximum atteinte (50) ». Le narrateur conseille de bâtir une maison | — |
| Fin du chantier | Toast « La maison est terminée : +5 places », le narrateur, et un bâtisseur : « Enfin un toit ! » | — |
| Détruite | Une ruine, qui ne se répare pas. Ses places disparaissent : toast « La maison est détruite : −5 places ». Personne ne meurt ni ne part, mais la production attend tant que la population dépasse les places : un villageois déjà prêt reste dans la file, et sort dès qu'une place se libère. Le narrateur l'explique | effondrement par l'usure (#55) 🔵 |
| États de dégâts | intacte, endommagée (chaume arraché, torchis fissuré), en feu (flammes sur le chaume), ruine ; réparation comme la Maison commune (#45) | — |
| Repos (#65) | Le meilleur lieu pour se reposer : repos parfait (×2), autant de places de repos que de places de population (5). Un personnage épuisé à moins de 5 tuiles d'une maison libre la rejoint et s'y repose, invisible et hors d'atteinte, puis ressort 🟡 valeurs | — |

**Apparence** 🟢 (nouveau style) : une petite maison au toit à deux pans et à la cheminée de pierre, soubassement de pierres rondes, murs crème à colombages, toit rose, fenêtres à jardinières. `assets/civilizations/bretons/buildings/house/house.png`, dessinée à la taille de son emprise (3 tuiles) et montrée à l'échelle 1, et ses états `house_neglected.png`, `house_damaged.png`, `house_burning.png`, `house_ruin.png`, tirés par `tools/pixel-art/make_house_v2.py`. En pierre (#70) : murs de pierres rondes et toit lilas, `house_stone.png` et ses états, tirés par le même script.

### Ferme
🟢 **En jeu** (#71). Source de nourriture durable. Réglages dans `resources/batiments.cfg` (section `[ferme]`).

| Caractéristique | En jeu |
|---|---|
| Fonction | Terminée, elle porte un champ de 300 nourriture que les villageois moissonnent comme un buisson de baies (« Aux champs ! »). Moissonné, il reste en chaume ; un ordre sur le champ en chaume le ressème pour 30 bois, et les villageois s'y remettent 🟢 (quantités 🟡) |
| Emprise | 8 × 8 tuiles, 24 m de côté (#125) ; avant, 2 × 2. Dessin d'origine agrandi quatre fois, à redessiner 🟡 |
| Mise en route | Ceux qui ont bâti la ferme se mettent à moissonner dès qu'elle est terminée (sprint 18, décision 75) 🟢 |
| Passage | On marche à travers champs : la ferme ne bloque pas les personnages 🟢 |
| Saisons | Rien ne pousse en hiver en climat tempéré (`cultures = false` dans `resources/climats.cfg`) ; le narrateur le dit au premier hiver avec une ferme 🟢 |
| Stockage | La récolte va à la Maison commune. Si son stock atteint une limite, des zones de stockage par ressource prendront le relais 🟡 (#94) |
| Bonus | Technique « Agriculture » (#85) ; **limon fertile** après un tsunami 🔵 (décision 51, #285) 🟢 : une ferme atteinte par l'eau et encore debout donne 50 % 🟡 de nourriture en plus pendant 2 mois 🟡 (10 min), sans vider son champ plus vite ; un second tsunami remet le temps à neuf, sans cumul ; en ruine, elle le perd. La fiche montre « Limon fertile : +50 %, encore 8:20 ». Réglages : `limon_bonus` et `limon_mois` dans `resources/apocalypses.cfg` |
| Coût, PV | 60 bois, 100 PV, bois seulement 🟢 |
| Rendement | Un quart de la cueillette des baies (`rendement = 0.25`) : à la recette du 16/12, un champ de 300 se vidait en 40 secondes avec deux villageois 🟡 |
| Apparence | Champ de blé bordé d'une haie, avec un épouvantail : semé, en pousse, mûr, en chaume. `farm_*.png`, au nouveau style, à la taille de l'emprise (8 tuiles) et à l'échelle 1, tirés par `tools/pixel-art/make_farm_v2.py`. Le champ est à plat sous ceux qui y marchent ; sa clôture (`farm_fence.png`) passe devant ceux qui sont derrière elle 🟢 |
| Récits | Narrateur à la fin du chantier, au champ moissonné, au champ ressemé, au premier hiver ; article « La ferme » 🟢 |

### Camps de récolte (#135)
🟢 **En jeu**. Deux dépôts à bâtir près des ressources, sur la grande carte où la Maison commune est loin des forêts et des gisements. Réglages dans `resources/batiments.cfg` (sections `[camp_bucheron]` et `[camp_mineur]`). Une partie de #94.

| Caractéristique | En jeu |
|---|---|
| Fonction | **Camp de bûcheron** : dépôt de bois. **Camp de mineur** : dépôt d'or et de pierre. La nourriture va à la Maison commune, ou au [port de pêche](#port-de-pêche-225) 🟢 |
| Dépôt le plus proche | Un récolteur chargé va au dépôt le plus proche, en ligne droite, qui accepte sa charge : la Maison commune (tout) ou un camp terminé et debout. Un camp en ruine ne prend plus rien : il repart vers le suivant 🟢 |
| Ordre | Clic droit (ou tap) sur un camp avec des villageois chargés : ceux qui portent ce qu'il accepte y déposent (« ordre_depot ») 🟢 |
| Emprise | 3 × 3 tuiles, 9 m de côté 🔵 |
| Coût, PV, chantier | 100 bois chacun, 200 PV, 50 de travail (un villageois seul en 50 s), bois seulement 🔵 |
| Conseil | Un récolteur porte sa charge sur plus de 45 m sans camp pour cette ressource : le narrateur conseille d'en bâtir un (au plus toutes les 4 minutes) 🔵 |
| Apparence | Appentis de planches ; rondins, chevalet et billot pour le bûcheron ; caisses, brouette d'or, blocs de pierre et pics pour le mineur ; endommagé, en feu, en ruine. Au nouveau style, à la bonne taille (`lumber_camp*.png`, `mining_camp*.png`, 420 × 340), tirés par `tools/pixel-art/make_camps_v2.py` 🟢 |
| Récits | Narrateur à la fin du chantier et au long trajet ; bulle au dépôt dans un camp (« Moins de marche, plus de récolte. ») ; article « Les camps de récolte » 🟢 |

### Port de pêche (#225)
🟢 **En jeu** depuis le sprint 23. Réglages dans `resources/batiments.cfg` (`[port_peche]`) ; classe `Port` (`scenes/entities/port.gd`).

| Caractéristique | En jeu |
|---|---|
| Pose (« bâtiment de rive », `rive = true`) | Sur la mer ou sur un lac : un côté entier de l'emprise dans l'eau (le ponton), la moitié au moins à terre. Le fantôme se tourne tout seul vers l'eau et se cale sur la rive proche ; ailleurs, le toast « Un port se bâtit au bord de l'eau » 🟢 |
| Emprise | 3 × 3 tuiles 🟡 (le ticket proposait 2 × 3 ; tous les bâtiments du jeu ont une emprise carrée) |
| Coût, PV, chantier | 100 bois, 250 PV, 120 de travail 🟡 ; en bois ou en pierre |
| Fonction | Dépôt de nourriture : les pêcheurs et les barques y déchargent ; il produit la barque de pêche (50 bois, 25 s 🟡) |
| Quai | Le point d'eau devant le ponton : les bateaux en sortent, y accostent, et l'on monte à bord depuis le pied du port |
| Fiche | Bateaux rattachés, nourriture apportée |
| Détruit | Ses barques rejoignent un autre port du même plan d'eau ; s'il n'y en a pas, elles s'arrêtent |
| Apparence | Cabane de planches (ou de granit) au toit bleu, filets qui sèchent, caisses de poissons, ponton sur pilotis et lanterne ; endommagé, en feu, en ruine, toit enneigé. Deux vues et leurs images dans un miroir, selon le côté de l'eau : `fishing_port*.png`, `tools/pixel-art/make_ports.py` 🟢 |

### Chantier naval (#226)
🟢 **En jeu** depuis le sprint 23, une fois la technique « Construction navale » découverte (docs/10 § 10.2). Même classe et même règle de pose que le port.

| Caractéristique | En jeu |
|---|---|
| Emprise | 4 × 4 tuiles 🟡 (3 × 4 au ticket) |
| Coût, PV, chantier | 250 bois et 100 or, 500 PV, 300 de travail 🟡 ; en bois ou en pierre |
| Production | Navire de transport (150 bois, 45 s) et navire de guerre (200 bois et 75 or, 60 s) 🟡 |
| Réparation à quai | Un bateau abîmé, arrêté à son quai, est réparé tout seul : 5 PV par seconde, pour la moitié de son prix s'il était à zéro 🟡 |
| Apparence | Une coque en membrures sur sa cale, une grue de bois, un atelier au toit orangé, des planches et des rondins ; mêmes états que le port : `shipyard*.png`, `make_ports.py` 🟢 |

### Hôpital (#119)
🟢 **En jeu** depuis le sprint « Confort » (après la V1). Un bâtiment qui soigne activement les blessés, disponible dès le départ mais cher (décision du PO). Réglages dans `resources/batiments.cfg` (`[hopital]`) et `resources/vie.cfg` (`[sante]`, `guerison_hopital`). Règles de la guérison : `docs/02-caracteristiques.md`.

| Caractéristique | En jeu |
|---|---|
| Coût, PV, chantier | 300 bois et 200 or, 500 PV, 500 de travail (un artisan seul en 50 s), bois seulement 🟡 |
| Emprise | 4 × 4 tuiles, 12 m de côté (le ticket proposait 2 tuiles, avant les vraies proportions) 🟡 |
| Ordre | Clic droit (ou tap) sur l'hôpital ouvert : les blessés de la sélection y vont (bulle « ordre_hopital ») ; ceux qui n'ont rien restent où ils sont. Sans blessé : refus « Personne n'est blessé dans la sélection » 🟢 |
| Patients | 4 à la fois 🟡 ; au-delà, refus « L'hôpital est plein (4 patients) ». À l'intérieur : invisibles, hors d'atteinte, hors de la sélection et des villageois inactifs 🟢 |
| Soin | Guérison ×5, même sous 50 % de santé (la souffrance la divise toujours par deux) 🟡 |
| Sortie | Guéri, chacun ressort devant la porte et attend ; « Faire sortir les patients » dans la fiche ; un hôpital détruit ou en ruine laisse sortir tout le monde 🟢 |
| Fiche | Ligne « Patients 2 / 4 » et bouton « Faire sortir les patients » 🟢 |
| Sauvegarde | Les patients reprennent leur place à l'hôpital 🟢 |
| Médecine | La technique « Médecine » (#85) : guérison ×1,5 en plus, partout, hôpital compris 🟢 (valeur 🟡) |
| Apparence | Nouveau style : longue salle à colombages, toit lilas à deux pans, porte en arc, enseigne à croix verte douce, jardin de simples, banc et draps qui flottent au vent ; endommagé, en feu, en ruine. `hospital*.png` (560 × 460), tirés par `tools/pixel-art/make_hospital_v2.py` 🟢 |
| Récits | Narrateur à la fin du chantier (`hopital_finie`), à l'entrée d'un patient (`hopital_entree`), à sa sortie guéri (`gueri_hopital`) ; article « L'hôpital » 🟢 |

### Autres idées, moins prioritaires
🔵 Le PO les garde pour plus tard.

| Objet | Idée | Source |
|---|---|---|
| Zones de stockage | Une zone par ressource (bois, or, pierre, nourriture), quand la Maison commune atteint sa limite de stockage 🟡 | #94 |
| Haie brise-vent | À planter ; affaiblit la tornade qui la traverse 🔵 | #75 |
| Terrain d'entraînement | Pour progresser plus vite à l'entraînement (idée pour plus tard) | #66 |
| Pont, gué | Pour franchir l'eau (plus tard) | #73 |

### Bâtiments ennemis
🟢 **En jeu** depuis le sprint 20 (#80), dans le mode **Conquête** : un camp préconfiguré à l'autre bout de la carte, sans économie. Ses bâtiments sont ceux du catalogue (`resources/batiments.cfg`), avec la base commune `Building` ; seul leur camp (`Building.faction`) change. Réglages du camp : `resources/camp_ennemi.cfg` (classe `EnemyCamp`, `scripts/enemy_camp.gd`). Règles du mode : `docs/10-ennemi-savoir-commerce.md`.

| Caractéristique | En jeu |
|---|---|
| Place | Vers le coin de la carte le plus éloigné de la Maison commune, à 210 m de son centre si la carte le permet, à 3 tuiles au moins du bord 🟡. Le plan de la carte (`MapGen._reserve_camp`) dégage la place et un tour de 2 tuiles (4 devant), sans grand arbre ni saule à 10 tuiles devant ; on la rejoint toujours depuis le village 🟢 |
| Taille | 17 × 13 tuiles (51 × 39 m), palissade comprise 🟡 |
| Caserne ennemie | La caserne du catalogue (450 PV, 5 × 5 tuiles), en bois ; elle forme les pillards du camp 🟢 |
| Écurie ennemie | L'écurie du catalogue (500 PV, 5 × 5 tuiles), en bois ; elle forme ses chevaliers 🟢 |
| Port des pillards (#230) | Un chantier naval ennemi sur la côte, à 110 m 🟡 au moins de la Maison commune, si la carte a une mer ; ses barques amènent une partie des attaques. Pas de gardes, et il ne compte pas pour la victoire. Détruit, tout vient à pied 🟢 |
| Palissade | Un pieu par tuile tout autour du camp (`Palisade`, `[palissade]` : 120 PV 🟡 ; le joueur a la même depuis #193) ; deux portes de trois tuiles, au milieu des deux côtés qui regardent le village. Un pieu abattu ouvre une brèche : on y passe 🟢 |
| Nom | « Caserne ennemie », « Écurie ennemie », « Palissade ennemie » : l'adjectif du camp (`adjectif` dans `factions.cfg`) 🟢 |
| Sans économie | Ni usure, ni entretien, ni réparation ; terminés dès le départ, avec tous leurs PV 🟢 |
| Fiche | Son camp (« Les pillards »), ses PV et son état, ce qu'il forme et le temps avant la prochaine attaque ; ni fondations, ni entretien, ni bouton de production 🟢 |
| Ordre | Clic droit (ou tap) dessus avec des personnages sélectionnés : ils l'attaquent (bulle « ordre_assaut ») ; personne ne peut : refus « Personne dans la sélection ne peut attaquer » 🟢 |
| Mini-carte | À la couleur du camp (rouge) 🟢 |
| Apparence | Nouveau style 🟢 : mêmes formes que celles du village, aux couleurs des pillards, sans noir : toit prune, bois sombre, enduit ocre, tentures rouille, étendard rouille à tête de mort crème, pieux aiguisés ; `enemy_barracks*.png`, `enemy_stable*.png` (états de dégâts), tirés par `make_barracks_v2.py` et `make_stable_v2.py`. Palissade de pieux arrondis en planches de 16 cases (`palisade*.png`, un dessin par combinaison de voisins), tirée par `tools/pixel-art/make_palisade_v2.py` |
| Détruits | La caserne et l'écurie détruites : victoire (voir docs/10) 🟢 |

🔵 À terme, la symétrie d'Age of Empires II : un ennemi ou un allié a les mêmes bâtiments que le joueur, et les construit lui-même (#81, #93).

## À l'abri dans une ruine
🟢 En jeu (demande du PO du 21/12 : « la maison est détruite mais encore des survivants dedans : comme il n'y a quasi plus de mur et pas de toit, on devrait les voir à l'intérieur »).

- Tant qu'un bâtiment est couvert, ceux qui y sont à l'abri restent invisibles (rien à dessiner). S'il tombe en ruine alors qu'ils sont dedans (repos dans une maison, refuge d'un peureux dans la Maison commune, alarme dans l'abri ou la Maison commune), on les voit : ils errent au hasard sur le sol de la ruine, au pas de flânerie (35 % de leur vitesse), avec des pauses de 1 à 3 secondes, loin des murs (60 % de l'emprise).
- Ils restent à l'abri : hors d'atteinte, leur repos continue. 🟡 Proposé : on garde la protection, faute de décision sur les coups reçus dans une ruine.
- On peut les sélectionner (clic, rectangle, jumelles) : un ordre les fait sortir, par où ils étaient entrés. Reposés ou la fin de l'alerte venue, ils sortent d'eux-mêmes.
- Dessin : dans la moitié arrière de la ruine, ils sont dessinés devant elle (sinon son sol les couvrirait) ; la ruine ne s'efface pas et ne leur met pas de silhouette, puisqu'on les voit.
- Une grotte n'est pas un bâtiment et ne tombe pas en ruine ; l'hôpital en ruine renvoie déjà ses malades dehors.
- Code : `Unit.shelter_building` (redéfini par `Human` : maison du repos, refuge, hôpital), `is_in_ruin`, `ruin_point`, `outside_position` (la place dehors, pour l'enregistrement), `RUIN_AREA`, `RUIN_SPEED` ; `game.find_covers` ; tests : `test_ruin_shelter`.
