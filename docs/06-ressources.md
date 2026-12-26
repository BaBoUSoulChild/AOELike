# 6. Les ressources

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

## 6.1 Les stocks du village
| Ressource | Statut | D'où elle vient | À quoi elle sert | Source |
|---|---|---|---|---|
| **Bois** | 🟢 | arbres ; bois dispersé par la tornade 🟢, bois flotté du tsunami 🟢 | bâtiments, entretien, ressemer les fermes (les villageois se paient en nourriture depuis #148) | #53, #55, #148 |
| **Or** | 🟢 | rochers d'or ; filons ouverts par un séisme 🟢 ; [marché](05-batiments.md#marché), contre du bois ou de la nourriture 🟢 | artisan, soldat, chevalier, caserne, écurie, armes célestes | #46, #47, #54 |
| **Nourriture** | 🟢 (#52, #103, #71) | buissons de baies, carcasses de sanglier, de lapin et de cerf, fermes (#71), poissons et coquillages échoués par le tsunami 🟢, pêche à la ligne et au filet 🟢 (#224, #225) | villageois (50, #148), soldat, chevalier, alimentation de chacun | #52, #68, #148 |
| **Pierre** | 🟢 (#70) | carrières ; filons ouverts par un séisme 🟢 | bâtiments en pierre (et leur réparation) ; fondations renforcées contre les séismes 🟢 ; leur entretien 🟢 | #70 |
| **Métal céleste** | 🟢 (#77) | cratères de météorites | armes et armures (#86), monnaie (#87) | #77 |
| **Pièces (trésor)** | 🟢 (#87, sprint 25) | dorées 🔵 (décision 125), frappées au marché avec du métal céleste ; ventes au marchand de passage ; [impôts](10-ennemi-savoir-commerce.md#les-impôts-sprint-26) sur chaque échange (sprint 26) | acheter au [marchand de passage](10-ennemi-savoir-commerce.md#le-marchand-de-passage-sprint-25) ; plus tard les autres villages et de grands projets | #87 |

| Règle | Valeur | Statut |
|---|---|---|
| Stock de départ | **200 nourriture et 200 bois**, ni or ni pierre ; réglable dans `resources/carte.cfg`, section `[reserves]` (#148, sprint 17 ; 100 bois avant) | 🔵 (décision 67) 🟢 |
| Point de dépôt | Le dépôt le plus proche qui accepte la charge : la Maison commune (toutes les ressources), le camp de bûcheron (bois) ou le camp de mineur (or, pierre et, depuis le 22/12, métal céleste), #135. La nourriture va à la Maison commune ou au port de pêche (#225). | 🟢 |
| Bandeau | Un compteur avec icône par ressource. En jeu : bois, pierre, or, nourriture (un jambon), population ; le métal céleste et les pièces apparaissent quand le village en a. | 🟢 |
| Alimentation | 10 de nourriture par humain et par période de vie (30 minutes de jeu, 6 mois du calendrier), avec le nombre de mois de réserve affiché. La consommation du bandeau (« −30/mois », où ce mois est une période de vie) reste discrète tant que les réserves couvrent plus d'un mois, et passe en rouge sinon (#148). | 🔵 (#68) 🟢 |
| Limite de stockage | Aucune pour l'instant. Si la Maison commune reçoit une limite, des zones de stockage par ressource prendront le relais. | 🟡 idée du PO (#94) |

## 6.2 Les points de ressource sur la carte

### Placement au début de la partie
🟢 En jeu.

- **L'or et la pierre sont loin de la ville** (décision 100, 22/12) 🔵 : sur la grande carte, 3 rochers d'or et 3 carrières entre 42 et 60 m de la Maison commune (300 de chaque : 4,8 % de l'or et 3,4 % de la pierre de la carte, en moyenne) 🟡 ; tous les autres groupes à 120 m au moins, et à 60 m au moins du centre du camp ennemi 🟡. Seule la pierre des grottes, repaires de meutes, peut être plus près : les grottes sont à 90 m au moins. Réglages : `carte.cfg`, `[gisements]` et `[depart]`.
- En tout, environ 6 300 or et 8 700 pierre par carte (mesuré sur 60 graines).
- Sur la petite carte des tests : 15 arbres et 8 rochers d'or, placés au hasard, un par tuile.
- **Zone libre autour de la Maison commune** (#36) : aucune ressource à 2 tuiles ou moins d'elle, diagonales comprises. Les 2 rangées de tuiles qui l'entourent restent libres pour les villageois de départ, ceux qui sortent de la Maison commune et les dépôts.
- **Vue de départ dégagée** (#36) : au démarrage, aucune ressource n'apparaît sous un élément d'interface (barre de ressources, bouton de production, texte d'aide, boutons Menu et Plein écran), avec une marge de 8 pixels.
- **Jamais coincée sous l'interface** (#36) : la caméra peut centrer n'importe quelle tuile de la carte, donc toute ressource peut être dégagée. Les tests automatisés le vérifient pour chaque ressource.

### Règles communes de récolte
🟢 En jeu.

- Clic droit (ou tap) d'un humain sur la ressource : il récolte, rapporte au dépôt le plus proche et repart.
- **Zone de clic** 🟢 (#33) : le losange de la tuile au pied du dessin, et tout le dessin (feuillage de l'arbre, rocher entier). Si deux ressources se superposent, celle de devant est choisie. Une ressource cachée derrière la Maison commune n'est pas ciblée à travers elle ; aucune n'est posée là en début de partie (#125).
- Une ressource épuisée n'est plus ciblable 🟢. Un clic droit sur sa tuile ne donne aucun ordre, avec le message « Ressource épuisée » 🟢 (#34).
- Une carcasse est plus petite : seul son corps compte pour le clic, pas toute la tuile 🟢 (#52).
- Au dépôt, un toast par ressource : « +30 bois déposé », « +30 or déposé », « +30 nourriture déposée » 🟢.
- Après l'épuisement, les villageois partent vers la plus proche du même type, à 4 tuiles (12 m) au plus de l'ancienne 🟢 (#102, décision 23) ; sinon, ils déposent ce qu'ils portent et attendent.

### Arbre
🟢 **En jeu**.

| Caractéristique | En jeu aujourd'hui 🟢 | Prévu | Source |
|---|---|---|---|
| Donne | Bois | — | |
| Tailles | Trois tailles, à leur vraie hauteur (#126, `resources/arbres.cfg`) : jeune arbre 7 m (la moitié des arbres), arbre adulte 14 m (40 %), grand arbre 20 m (10 %) 🟡 parts | | #126 |
| Espèces | Six espèces (#136, `resources/arbres.cfg`) : chêne 27 %, sapin 22 %, bouleau 18 %, pin parasol 13 %, saule pleureur 10 %, érable roux 10 % (ajouté le 19/12/2026) 🟡 parts. Elles se regroupent en bosquets : un arbre à moins de 4 tuiles d'un autre prend son espèce 7 fois sur 10 🟡. Nom affiché : taille et espèce (« Jeune sapin », « Grand saule pleureur ») 🟢. Même bois pour toutes, selon la taille 🟢 | châtaignier, espèces selon le terrain (saules au bord de l'eau) 🔵 | #136 |
| Quantité | Selon la taille : 50, 100, 200 bois 🟡 | — | #126 |
| Nombre au départ | Des massifs et des bosquets sur 27 % de la carte (15 arbres sur la petite carte des tests) | — | #132 |
| Coup de hache | À chaque prise de bois (toutes les 1,5 s), le villageois donne un coup de hache tourné vers l'arbre, et l'arbre tremble à l'impact | — | #44 |
| Étapes de coupe | Penché sous la moitié de son bois : l'arbre tourne un peu autour de son pied (toutes les espèces). L'entaille du chêne a disparu avec le nouveau style | — | #44, #104 |
| Épuisé | Au dernier coup, l'arbre tombe tout entier depuis son pied et s'efface (0,8 s) ; le bûcheron crie « Attention, ça tombe ! ». Il reste une souche, qui reste sur la carte et n'est plus ciblable | — | #44 |
| Vie | Feuillage dans le vent, oiseaux posés, feuilles qui tombent, copeaux à chaque coup | — | #51 |
| Selon le climat | Feuilles rousses en automne, arbres nus en hiver, à chaque étape de coupe (#72) | palmiers, sapins des autres climats 🔵 | #72 |
| Dangers | La foudre lui prend la moitié de son bois pendant l'orage ; la tornade l'arrache | peut prendre feu autour d'un cratère 🔵 | #58, #75, #77 |
| Sangliers | Une meute vit autour de 3 arbres de la carte, et les défend | — | #42, #43 |

**Apparence** 🟢 (nouveau style, [direction artistique](12-direction-artistique.md)) : des arbres « sucettes », une boule de touffes rondes éclairées en haut à gauche, sans contour noir. Une image par espèce, par taille et par saison, dessinée à sa hauteur d'affichage et montrée à l'échelle 1 : `tree_<espèce>_<taille>.png` (jeune 210 pixels, adulte 420, grand 600 ; `_autumn` et `_winter`), et une souche par espèce et par taille (`tree_<espèce>_<taille>_stump.png`). Pied à 10 pixels du bas de l'image. Tirés par `tools/pixel-art/make_trees_v2.py` (relancer le script écrase les retouches de l'atelier). Sapin et pin restent verts, avec des pousses claires au printemps et de la neige en hiver ; le chêne fleurit au printemps (fleurs roses et crème), le bouleau et le saule prennent un vert tendre ; chêne roux, bouleau doré et saule jaune à l'automne, nus en hiver. L'érable roux (demande du PO du 19/12) a une cime en œuf, plus étroite en haut que la boule du chêne, et un tronc gris lisse qui se fourche ; vert l'été, vert tendre semé de petites fleurs rouges au printemps, rouge vif mêlé d'orange (une touffe sur quatre) à l'automne, nu l'hiver (`_spring`, `_autumn`, `_winter`). La zone de clic est calculée par le jeu sur le dessin de chaque espèce et taille (pixels opaques, sans l'ombre). L'oiseau se pose en haut du feuillage, quelle que soit la taille.

**Espèces** 🟢 (#136) : chêne, sapin, pin parasol, bouleau, saule pleureur et érable roux, chacune avec son dessin (clé `dessin` dans `arbres.cfg`).

### Rocher d'or
🟢 **En jeu**.

| Caractéristique | En jeu aujourd'hui 🟢 | Prévu | Source |
|---|---|---|---|
| Donne | Or | — | |
| Quantité | 100 (50 avant le 22/12, décision 100) 🔵 | — | |
| Nombre au départ | Une soixantaine, par groupes de 4 à 7 (voir plus haut) | — | |
| Épuisé | Devient un rocher vide, non ciblable | — | |
| Vie | Scintillement discret, éclats à chaque coup | — | #51 |

**Apparence** 🟢 (nouveau style) : `gold_rock.png` et `gold_rock_empty.png`, un tas de blocs taupe rosé aux pépites abricot, puis vidé (creux prune). Dessinés à leur taille d'affichage (132 × 126) par `tools/pixel-art/make_resources_v2.py` et montrés à l'échelle 1 : le rocher fait 2,55 m de haut et presque toute sa tuile (#127). Sa zone de clic suit le dessin ; les récolteurs se placent autour, hors du rocher. Même taille pour la carrière de pierre.

### Carcasse
**Sprint 8** (#52), puis Sprint 12 pour le lapin et le cerf (#51).

| Caractéristique | Prévu |
|---|---|
| Donne | Nourriture 🟢 |
| Apparition | Quand le sanglier a fini de tomber (une demi-seconde), sa carcasse le remplace, couchée comme lui 🟢 |
| Quantité | Sanglier 100 🟢 (clé `nourriture` de sa fiche, `resources/classes.cfg`) ; lapin 25, cerf 80 🟢 (#51) |
| Épuisée | Disparaît 🟢 ; le narrateur l'explique la première fois |
| Récolte | Comme le bois et l'or ; quand elle est vide, le récolteur passe à une nourriture voisine (#102) ; sinon, il rapporte sa charge puis attend 🟢 |
| Apparence | Carcasse pleine, puis entamée sous la moitié (les côtes apparaissent) ; villageois qui porte un jambon ; icône jambon 🟢, ébauches à retoucher dans l'atelier |
| Usage | Elle paie le soldat (40 nourriture et 20 or, #46) et le chevalier (60 nourriture et 75 or, #47) et, depuis le sprint 17, le villageois (50 nourriture, #148) 🟢. Les prix s'écrivent bois, pierre, nourriture, or |

### Buisson de baies
🟢 **En jeu** (#103, recette du 15/12 : une meute est imbattable en début de partie, il fallait une nourriture sûre ; saisons au sprint 13, #71).

| Caractéristique | Prévu |
|---|---|
| Donne | Nourriture, récoltée comme les arbres 🟢 |
| Placement | Un bosquet de 6 buissons serrés, à 3 à 5 tuiles de la Maison commune, à plus de 7 tuiles de l'arbre d'une meute, jamais sous l'interface : visible dès le début 🟢 🔵 (décision 24) |
| Quantité | 125 par buisson, comme dans Age of Empires II 🟢 🔵 (décision 24) |
| Épuisé | Reste sur place, sans baies, non ciblable 🟢 ; le narrateur l'explique la première fois |
| Apparence | Buisson pastel aux baies framboise, puis cueilli, 1,2 m de haut ; en hiver, des rameaux nus avec quelques baies, sous la neige, dessiné à sa taille d'affichage (64 × 52) et montré à l'échelle 1 par `tools/pixel-art/make_resources_v2.py` (nouveau style) ; villageois qui porte un panier 🟢 |
| Saisons | Plus abondant en été : chaque cueillette donne 25 % de plus (`baies = 1.25` dans `resources/climats.cfg`) 🟢 (#71) |

### Champ de ferme
🟢 **En jeu** (#71). Une ressource de nourriture posée sur la ferme terminée : voir la [ferme](05-batiments.md#ferme).

### Carrière de pierre
🟢 **En jeu** (#70).

| Caractéristique | En jeu |
|---|---|
| Donne | Pierre, récoltée comme l'or : clic droit sur une carrière (« À la carrière ! »), dépôt à la Maison commune ou au camp de mineur, toast « +30 pierre déposée » 🟢 |
| Placement | Placées comme les rochers d'or, plutôt sur les collines, et autour des grottes 🟢 |
| Quantité | 100 par carrière, comme un rocher d'or (50 avant le 22/12, décision 100) 🔵 |
| Épuisée | Reste sur place, vide, non ciblable ; les tailleurs passent à une carrière voisine (#102) ; le narrateur l'explique la première fois 🟢 |
| Compteur | Dans le bandeau, entre le bois et l'or, avec son icône ; 0 au départ 🟢 |
| Apparence | Tas de blocs lilas aux faces taillées claires, puis carrière vide aux creux prune ; 2,55 m de haut, montré à l'échelle 1 (`tools/pixel-art/make_resources_v2.py`, nouveau style) ; villageois qui porte des pierres ; icône 🟢 |

### Filons d'or et de pierre
🟢 **En jeu** (sprint 19, #74). Le séisme ouvre des fissures dans le sol, et de nouveaux filons apparaissent le long des fissures : environ un tous les deux points de magnitude 🟡, or et pierre en alternance, sur une tuile libre (ni sous un bâtiment, ni sous un personnage, ni près d'une grotte). Ce sont des rochers d'or et des carrières ordinaires, de la quantité habituelle 🟡. Un toast dit « Le séisme a ouvert 2 filons le long des fissures » (`Game.open_veins`).

### Bois dispersé
🟢 **En jeu** (#75). La tornade disperse du bois déjà coupé le long de son passage : il n'y a plus qu'à le ramasser, sans abattre d'arbre 🔵. 60 % 🟡 du bois des arbres arrachés retombe en tas de 40 🟡 au plus.

### Cratère de métal céleste
🟢 **En jeu** (#77). Les météorites laissent du métal céleste dans les cratères 🔵 : un gisement au fond de 15 % 🟡 des cratères, au moins un par pluie, de 60 à 120 🟡 unités. Il se récolte comme l'or, à la pioche, mais il est rare 🔵. Apparence : roche aux éclats bleu glacier, icône assortie, et un panier de blocs bleutés pour celui qui le rapporte (22/12) ; il apparaît dans la barre des réserves au premier gisement. Depuis le 21/12, il sert à la forge : armes et armures (#86) ; au sprint 25, à frapper des pièces au marché (#87).

### Opportunités du tsunami
🟢 **En jeu** (#76). Quand l'eau se retire, la mer laisse sur les tuiles libres du rivage du **bois flotté** (1 + 1 🟡 tas par point de force, 30 bois 🟡 chacun), des **poissons** échoués (1 + 0,5 🟡 tas par point de force, 40 nourriture 🟡 chacun) 🔵, et des **coquillages** (#286 : 1 + 0,5 🟡 tas par point de force, 20 nourriture 🟡 chacun) 🔵. Ce sont des tas de débris : un villageois les ramasse comme du bois ou de la nourriture, poissons et coquillages à la main, dans le panier du pêcheur (`debris_fish.png`, `make_fish.py` ; `debris_shells.png`, `make_shells.py`). Ils restent dans la sauvegarde. Elle laisse aussi un **limon fertile** sur les fermes atteintes et encore debout : 50 % 🟡 de nourriture en plus pendant 2 mois 🟡 (#285, voir la [ferme](05-batiments.md#ferme)) 🔵.

### Pêche
🟢 **En jeu** depuis le sprint 23 (#224, #225). Réglages dans `resources/carte.cfg`, `[bancs]` ; classe `Shoal` (`scripts/shoal.gd`).

| Règle | Valeur | Statut |
|---|---|---|
| Bancs | Sur la grande carte : 6 le long de la côte (150 nourriture), 4 au large (400), 2 par lac (100) | 🟢 🟡 |
| À la ligne | Clic droit sur un banc à 9 m au plus de la plage : jusqu'à 6 pêcheurs par banc ; une prise de la moitié d'une récolte (5 pour un villageois) toutes les 6 à 12 s | 🟢 🟡 |
| Au large | Refus avec un toast : il faut une barque | 🟢 |
| Au filet | La barque prend 4 nourriture toutes les 3 s, jusqu'à 40, décharge au port et repart seule ; le banc vide, elle en cherche un autre à 90 m au plus | 🟢 🟡 |
| Renouvellement | Le banc rend 1 nourriture toutes les 10 s ; vidé, il se laisse de nouveau pêcher à 20 % | 🟢 🟡 |
| Saison et météo | En hiver, les prises sont deux fois plus rares ; pendant l'orage, on ne pêche plus | 🟢 🟡 |
| Dépôt | La Maison commune ou un port de pêche, au plus proche | 🟢 |
| Apparence | Des poissons grands et petits qui nagent en rond (un dessin par direction, `make_shoal.py`), des ronds dans l'eau et un saut argenté ; le pêcheur tient sa canne, le bouchon plonge quand ça mord et le poisson sort de l'eau au bout du fil | 🟢 |
