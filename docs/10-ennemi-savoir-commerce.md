# 10. L'ennemi, le savoir et le commerce

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

## 10.1 L'ennemi (Sprint 16, #56, #79)

### Les factions
🟢 En jeu (#56). Réglages dans `resources/factions.cfg`, classe `Factions`.

| Faction | Qui | Couleur |
|---|---|---|
| Joueur | le village | bleu `3a6fd8` 🟢 (décision 55) |
| Sauvage | sangliers, lapins, cerfs | — |
| Ennemi (« les pillards ») | pillards (sprint 17) et chevaliers adverses | rouge `c8322a` 🟢, par recoloration automatique |
| Allié | à terme, un village qui joue avec le joueur (#93) | une couleur d'équipe ⚪ |

- 🟢 La couleur de camp recolore les tissus clairs et peu colorés du dessin (tunique, cotte) par un shader (`scenes/entities/team_color.gdshader`). Seuls les combattants la portent (`couleur_de_camp` dans `classes.cfg`) : villageois et artisans gardent leurs habits.
- 🟢 🔵 **Le pillard** (sprint 17, décision 69) : l'homme d'armes des vagues, classe `pillard` de `classes.cfg` (`Raider`, dessins du soldat aux couleurs du camp) : 40 PV, attaque 4, défense 1, un coup toutes les 1,5 s, comme la milice d'Age of Empires II. Plus faible que le soldat du village (45 / 6 / 2) : trois villageois envoyés dessus le battent toujours, deux une fois sur 2,5, un soldat seul le bat (`tools/balance/simulate.py`, section « Le pillard » ; `tests/test_raider.gd`). Mesuré en jeu à la recette : trois villageois envoyés au premier coup gagnent 8 fois sur 8 ; sans ordre, ils ne s'entraident pas et le pillard les tue un par un (question ouverte au registre). Avant, les vagues envoyaient des soldats, et un soldat seul battait trois villageois (recette du sprint 16).
- 🟢 On n'attaque pas sa propre faction (#39) ; on ne s'abrite que dans ses propres bâtiments.
- 🟢 Chaque bâtiment a un camp (`Building.faction`) ; tous sont au joueur pour l'instant.
- 🟢 Un personnage d'un autre camp n'a pas de vie au village (`Unit.has_life` faux) : ni âge, ni faim, ni fatigue. Il ne compte pas dans la population et ne se sélectionne pas.

### Le combat contre les bâtiments
🟢 En jeu (#56).

| Règle | Valeur | Statut |
|---|---|---|
| Qui attaque les bâtiments | tout personnage d'un autre camp ; jamais la faune (décision du PO, #45) | 🟢 🔵 |
| Dégâts d'un coup sur un mur | attaque × 0,25 (la défense ne compte pas) : pillard 1, soldat 1,5, chevalier 2,25 | 🟢 🔵 (décision 60) |
| Exemple | deux soldats abattent la Maison commune (600 PV) en 4 minutes environ | 🟢 🔵 |
| Chantiers | ils s'attaquent aussi | 🟢 |
| Alerte | toast « La maison est attaquée », une fois par bâtiment toutes les 20 s ; récit `batiment_attaque` | 🟢 |

### Vigilance et assaut
🟢 En jeu (#56).

- **Vigilance** : un soldat, un archer ou un chevalier arrêté (`vigilant` dans `classes.cfg`) attaque de lui-même l'ennemi le plus proche qu'il voit, jamais la faune. Il regarde autour de lui toutes les 0,5 s (`vigilance`). Une fois l'ennemi tombé, il reste où il est.
- **Assaut** (`Unit.raid`) : le personnage marche sur un point ; en chemin, il attaque l'ennemi qu'il voit, sinon le bâtiment ennemi qu'il voit ; arrivé, il s'en prend au bâtiment ennemi le plus proche, puis au suivant. Attaqué pendant qu'il frappe un mur, il riposte, puis retourne au mur.
- La mini-carte montre chaque personnage à la couleur de son camp.

### Trois étapes
🔵 Décidé par le PO.

| Étape | Ce que c'est | Victoire | Défaite | Ticket |
|---|---|---|---|---|
| 1. Vagues d'attaque 🟢 | Pas de village ennemi : des groupes apparaissent au bord de la carte et marchent sur le village. Mode « Survie ». | Survivre à un nombre de vagues (5 en Facile, 10 en Normale 🔵) | Perdre la Maison commune | #79 |
| 2. Camp ennemi 🟢 | Un camp à l'opposé de la carte produit les vagues, sans économie, gardé par quelques gardes. Mode « Conquête ». | Détruire tous ses bâtiments de production (caserne et écurie) | Perdre la Maison commune | #80 |
| 3. Vraie IA | Un village ennemi qui joue avec les mêmes règles que le joueur. | Détruire la Maison commune adverse | Perdre la Maison commune | #81 (Backlog) |

🔵 Les étapes 1 et 2 forment le MVP : des ennemis préconfigurés. Le but reste la symétrie d'Age of Empires II : chaque camp, joueur, ennemi ou allié, joue avec les mêmes unités, les mêmes bâtiments et les mêmes règles. Un camp est tenu par une IA, et plus tard peut-être par un autre joueur (#81, #93). Le socle des factions (#56) doit donc rester générique : pas de règle écrite pour « l'ennemi » seulement.

### Le camp ennemi (#80)
🟢 En jeu depuis le sprint 20 : le mode **Conquête**. Réglages dans `resources/camp_ennemi.cfg` (classe `EnemyCamp`, `scripts/enemy_camp.gd`). Les bâtiments du camp : `docs/05-batiments.md`, « Bâtiments ennemis ». Toutes les valeurs sont proposées 🟡, à régler en jouant.

| Règle | Valeur | Statut |
|---|---|---|
| Le camp | Une caserne et une écurie ennemies derrière une palissade, vers le coin le plus éloigné de la Maison commune, à 210 m de son centre si la carte le permet | 🟢 🟡 |
| Production | Sans économie : une attaque sort à intervalles réguliers, quoi qu'il arrive au camp. La caserne forme les pillards, l'écurie les chevaliers (`production`) ; un bâtiment détruit ne forme plus sa classe | 🟢 |
| Facile | 3 gardes ; la première attaque après 10 minutes, puis une toutes les 5 minutes : 1 pillard, 2, 3, puis 3 pillards et 1 chevalier, puis 4 pillards et 2 chevaliers (les vagues de la Survie) | 🟢 🟡 |
| Normale | 4 gardes ; 9 minutes, puis toutes les 4 min 30 ; de 2 pillards à 5 pillards, 1 archer et 3 chevaliers ; un archer dans les deux dernières attaques (#248) | 🟢 🟡 |
| Difficile | 6 gardes ; 8 minutes, puis toutes les 4 minutes ; de 3 pillards à 6 pillards, 2 archers et 4 chevaliers ; des archers dans les deux dernières attaques (#248) | 🟢 🟡 |
| Après la dernière | La dernière composition revient à chaque attaque, tant que le camp tient | 🟢 🟡 |
| Annonce | 60 s avant le départ : toast « Le camp ennemi prépare une attaque : 3 pillards dans 1 min » et récit `camp_prepare` ; au départ, toast (un clic y mène) et récit `camp_attaque` | 🟢 |
| Les attaquants | Ils sortent devant leur bâtiment et marchent sur la Maison commune, comme une vague (assaut, `Unit.raid`) ; une attaque est repoussée quand son dernier homme tombe : toast, récit, fête | 🟢 |
| Gardes | Des pillards vigilants, postés devant les portes, puis entre les bâtiments et dans les coins. Un garde ne poursuit pas au-delà de 24 m de son poste (`laisse`) ; arrêté loin de son poste, il y retourne | 🟢 🟡 |
| Relève | Tant que la caserne tient, elle remplace un garde tombé au bout de 90 s (`releve`) | 🟢 🟡 |
| Présentation | 20 s après le départ : toast « Le camp ennemi est au nord-est » (un clic y mène), signal de 5 s sur la mini-carte, récit `objectif_conquete` avec la direction et la distance | 🟢 |
| Objectif à l'écran | « Conquête : 2 bâtiments à abattre », puis à la ligne « attaque dans 4:12 · 3 assaillants » | 🟢 |
| Victoire | La caserne et l'écurie détruites : « La caserne et l'écurie ennemies sont détruites : le camp ne lancera plus d'attaque. » | 🟢 🔵 |
| Défaite | La Maison commune tombe | 🟢 🔵 |
| Écran de fin | Le bilan ajoute les bâtiments du camp détruits, les attaques sorties et repoussées, les ennemis abattus | 🟢 |
| Difficulté et apocalypses | Le même réglage « Difficulté » que la Survie ; les apocalypses peuvent arriver (elles frappent aussi le camp) | 🟢 |
| Sauvegarde | Le calendrier des attaques, les PV de chaque bâtiment du camp, ses gardes et les attaquants en marche | 🟢 |
| Mise au point | F10 : l'annonce, puis le départ, de la prochaine attaque | 🟢 |

### Les vagues (#79)
🟢 En jeu : le mode **Survie**. Calendrier dans `resources/vagues.cfg` (classe `Waves`), déroulement par `Raids` (`scripts/raids.gd`).

| Règle | Valeur | Statut |
|---|---|---|
| Facile | 5 vagues ; la première après 10 minutes, puis une toutes les 5 minutes : 1 pillard, 2, 3, puis 3 pillards et 1 chevalier, puis 4 pillards et 2 chevaliers (une partie de 30 minutes). Des soldats avant le sprint 17. | 🟢 🔵 (décisions 59 et 69) |
| Normale | 10 vagues ; 10 minutes, puis toutes les 5 minutes ; de 2 pillards à 6 pillards, 2 archers et 5 chevaliers ; un archer remplace un pillard à partir de la 6ᵉ vague (#248) | 🟢 🟡 |
| Difficile | 10 vagues ; 8 minutes, puis toutes les 4 minutes ; de 3 pillards à 7 pillards, 3 archers et 7 chevaliers ; les archers viennent à partir de la 5ᵉ vague (#248) | 🟢 🟡 |
| Choix | dans les réglages de l'écran titre (« Difficulté »), gardé d'une partie à l'autre | 🟢 |
| Annonce | 60 s avant l'arrivée : toast « Une vague ennemie approche par l'est : dans 1 min » et récit `vague_annoncee` | 🟢 |
| Côté | une des quatre pointes de la carte, telles qu'on les voit à l'écran (nord, est, sud, ouest) ; tiré avec la carte (`map_rng("vagues")`) : une même graine donne les mêmes côtés | 🟢 |
| Apparition | à 3 tuiles de la pointe, en rangs serrés ; toast « La vague 2 sur 5 arrive par l'est » (un clic y mène) | 🟢 |
| Comportement | assaut sur la Maison commune (voir plus haut) : ils attaquent les personnages et les bâtiments qu'ils voient en chemin | 🟢 |
| Vague repoussée | quand son dernier pillard tombe : toast, récit, et le village fait la fête (#88) | 🟢 |
| Victoire | toutes les vagues repoussées | 🟢 🔵 |
| Défaite | la Maison commune tombe (dans les deux modes) | 🟢 🔵 |
| Objectif à l'écran | en haut au centre : « Survie : vague 2 sur 5 dans 4:12 · 3 ennemis sur la carte » | 🟢 |
| Écran de fin | « Victoire ! » ou « Défaite », la raison, la durée, le bilan (vagues, ennemis abattus, habitants, recrues et morts, bâtiments) et le dernier grand moment de la chronique ; « Rejouer cette carte » et « Écran titre » ; le jeu est en pause derrière | 🟢 |
| Cible stratégique | la bibliothèque, dont la destruction arrête la recherche | 🔵 (avec #85) |
| Mise au point | F10 : la vague suivante arrive tout de suite | 🟢 |

### Le raid par la mer (#230)
🟢 En jeu depuis le 22/12 (décision 105). Code : `SeaRaid` (`scripts/sea_raid.gd`) et `RaidBoat` (`scenes/entities/raid_boat.gd`). Réglages : `[mer]` et `mer` dans `resources/vagues.cfg`, `mer` et `port_distance` dans `resources/camp_ennemi.cfg`.

| Règle | Valeur | Statut |
|---|---|---|
| Vagues par la mer (Survie) | Facile : 3 et 5 ; Normale : 3, 5, 7 et 9 ; Difficile : 3, 5, 6, 8 et 10. Mêmes compositions, même calendrier | 🟢 🟡 |
| Attaques par la mer (Conquête) | Facile : 3 et 5 ; Normale : 2, 4 et 6 ; Difficile : 2 et 4 ; ensuite une sur deux. Elles partent du port des pillards | 🟢 🟡 |
| Sans mer, ou sans port ennemi | Tout vient à pied | 🟢 |
| La plage | Libre, d'où l'on marche jusqu'à la Maison commune, à 40 m au moins d'elle ; de 18 à 45 m d'un port du joueur sur la mer s'il en a un, sinon la côte la plus proche du village | 🟢 🟡 |
| La barque | 6 ennemis, 300 PV, 2,8 m/s, pas d'arme ; en Survie, elle paraît à 75 m de sa plage | 🟢 🟡 |
| Manœuvre | Les barques contournent les navires en travers de leur route, et ne se traversent pas entre elles (§ 7.8 du Monde) | 🔵 🟢 |
| Interception | Navires de guerre et archers tirent sur elle ; coulée à plus de 15 m de la rive, tous se noient, plus près ils nagent | 🟢 |
| Débarquement | Tout le monde descend et marche sur la Maison commune ; la barque repart vide et n'est plus une cible | 🟢 |
| Annonce | 60 s avant, avec le côté de la plage, qui clignote sur la mini-carte | 🟢 |
| Écran de fin | « Barques ennemies coulées » | 🟢 |
| Plus tard | Des navires de guerre ennemis ; les Vikings (#91) | 🟡 |

### La vraie IA (#81)
🔵 Proposé, à régler.

- Décisions en couches : économie, construction, stratégie militaire.
- Mêmes règles que le joueur : âge, fatigue, santé, entretien, apocalypses, renouvellement des anciens.
- Elle vise la bibliothèque du joueur et protège la sienne.
- Pas de triche au niveau normal.

## 10.2 Recherche et développement
🟢 **En jeu depuis le 21/12** (#85). Le lieu du savoir est la [bibliothèque](05-batiments.md#bibliothèque) 🔵. Code : `scripts/techniques.gd` (`Techniques` : catalogue et état de la recherche), `resources/techniques.cfg` (modifiable par le PO), panneau `scenes/ui/research_panel.gd`.

| Règle | Valeur | Statut |
|---|---|---|
| Époque | Toutes les techniques restent médiévales. | 🔵 |
| Chercheurs | Des personnages y travaillent ; la recherche avance selon leur intelligence et leur donne de l'expérience. | 🔵 |
| Coût | Chaque recherche coûte des ressources et du temps. | 🔵 |
| Bibliothèque détruite | La recherche s'arrête ; rien n'est perdu ; elle reprend à la reconstruction. | 🔵 |
| Annonce | Le narrateur annonce chaque découverte et ce qu'elle change. | 🟢 |
| Affichage | Un panneau montre l'arbre des techniques, la recherche en cours et sa progression. | 🟢 |
| Une à la fois | Une seule recherche pour tout le village ; son prix est payé au lancement ; « Abandonner » le rend, le savoir réuni est perdu. | 🟡 |
| Vitesse | Chaque chercheur apporte autant de savoir par seconde que son intelligence (villageois 4, artisan 6), freinée comme son rendement. | 🟡 |

### Les premières techniques
🟢 En jeu (valeurs 🟡, à régler en jouant). Savoir : 3 villageois en réunissent environ 12 par seconde.

| Technique | Ce qu'elle change | Prérequis | Coût | Savoir |
|---|---|---|---|---|
| Outils | +20 % à chaque coup de récolte | — | 100 bois, 50 or | 1 500 |
| Agriculture | champ de ferme +50 % (450 au lieu de 300) | Outils | 150 bois, 100 nourriture | 2 000 |
| Médecine | guérison +50 %, partout, hôpital compris (#119) | — | 100 nourriture, 100 or | 2 500 |
| Fondations renforcées | renfort contre les séismes deux fois moins cher et deux fois plus rapide (#74) 🔵 | — | 100 pierre, 50 or | 2 000 |
| Digues | −40 % de dégâts d'un tsunami sur les digues (#76) 🔵 | Fondations renforcées | 150 pierre, 50 or | 2 500 |
| Abris | +10 places par abri (15 → 25, #60) 🔵 | — | 150 bois, 100 pierre | 2 000 |
| Forge du métal céleste | la forge : armes et armures en métal céleste (#86) | Outils | 150 or, 20 métal céleste | 3 000 |
| Construction navale | le [chantier naval](05-batiments.md#chantier-naval-226) et ses navires (#226) | — | 150 bois | 300 |
| Astronomie | l'[observatoire](05-batiments.md#observatoire) (#78) | — | 100 bois, 150 or | 3 000 |
| Monnaie | pièces en métal céleste, puis commerce (#87) | Forge | 100 or, 30 métal céleste | 3 000 🟢 (sprint 25) |

🔵 Fondations renforcées, digues et abris existent dès le début dans une version simple. Ces trois techniques les **améliorent** au lieu de les débloquer.

## 10.3 Monnaie et commerce
🟢 **En jeu** (#87) : les pièces, le trésor et le marchand de passage (sprint 25) ; le cours de l'offre et de la demande, le krach et les impôts (sprint 26). Le [marché](05-batiments.md#marché) échange de l'or contre du bois ou de la nourriture, sans monnaie ni technique. Restent au backlog : l'attaque et l'escorte du marchand, les autres villages, les grands projets payés par le trésor. Réglages : `resources/marchand.cfg`. Code : `Caravan` (`scripts/caravan.gd`), `Trade` (`scripts/trade.gd`), `Taxes` (`scripts/taxes.gd`), `PriceBoard` (`scenes/ui/price_board.gd`).

| Élément | Règle | Statut |
|---|---|---|
| Pièces | Frappées en métal céleste, au marché, grâce à la technique « Monnaie » : 5 métal céleste donnent 10 pièces 🟡, tout de suite. | 🟢 |
| Trésor du village | Un compteur de pièces dans le bandeau, dès la première pièce. | 🟢 |
| Salaires | Aucun : les personnages n'ont pas d'argent et ne sont pas payés. | 🔵 |
| Marché local | Échanger des ressources contre des pièces, et inversement. Prix selon l'offre et la demande. | 🟢 cours de l'offre et de la demande (sprint 26) ; contre des pièces, avec le marchand |
| Marchands de passage | Une caravane arrive par le bord de la carte avec des marchandises rares, puis repart. Elle peut être attaquée ; il faut parfois l'escorter. | 🟢 un marchand et son âne (détail ci-dessous) · 🔵 attaque et escorte, plus tard |
| Autres villages | Échanges par caravanes, après le marché et les marchands. | 🔵 principe · 🟡 ordre |
| Impôts | Chaque échange rapporte une part au trésor. Niveau réglable de 0 à 30 %, 10 % par défaut. Des impôts lourds rendent le village mécontent. | 🟢 (sprint 26, détail ci-dessous) |
| Usage du trésor | Acheter aux marchands et aux autres villages ; financer de grands projets (recherches coûteuses, recrues). | 🟢 acheter au marchand · 🔵 le reste |

### Le marchand de passage (sprint 25)
Il vient par un bord de la carte, à pied, avec son âne, une fois la Monnaie découverte et un marché debout. Il s'installe devant le marché ; on commerce depuis la fiche du bâtiment, une fois par marchandise et par passage. Toutes les valeurs sont 🟡.

| Règle | Valeur |
|---|---|
| Premier passage | une minute après la découverte (ou l'ouverture du marché) ; puis toutes les 8 à 14 minutes |
| Séjour | 4 minutes, 3 marchandises en vente et une ressource achetée, tirées au hasard |
| Il vend | 60 or (10 pièces) ; 120 pierre (8) ; un tonneau d'hydromel, la fête au village (8) ; des remèdes d'Orient, la moitié des PV et 25 de santé à chacun (12) ; un livre savant, 1 000 de savoir pour la recherche en cours (12) ; une épée céleste, posée à la forge (15) |
| Il achète | 150 bois, 120 nourriture ou 100 pierre, contre 6 pièces |
| Selon le village | le livre demande une recherche en cours, l'épée une forge |
| Si le marché tombe | il repart |
| Prix | celui d'une ressource suit son cours ; les marchandises rares (hydromel, remèdes, livre, épée) gardent leur prix |
| Sauvegarde | les pièces, le marchand et ses offres sont gardés |

### Le cours des ressources (sprint 26)
Demande du PO du 25/12 🔵 : la valeur de chaque ressource dépend des réserves du village et bouge à chaque échange, au marché comme chez le marchand. Valeurs 🟡, dans `[cours]` de `marchand.cfg`.

`cours = rareté(réserve, habitants) × (1 + écart) × (1 + effet × peur)`, 100 % étant le prix de base.

| Élément | Règle |
|---|---|
| Rareté | `(2 × normale / (normale + réserve)) ^ 0,4`, au moins 0,75 : 132 % sans aucune réserve, 100 % à la réserve normale, 75 % quand elle déborde |
| Réserve normale | bois et nourriture : 100 + 20 par habitant ; pierre et or : 60 + 10 par habitant |
| Écart | +15 % pour ce qu'on achète, −5 % pour ce qu'on vend ; entre −50 % et +600 % ; il s'efface de moitié toutes les 2 minutes de jeu |
| Les deux ensemble | vendre une ressource la fait baisser de 5 %, mais la rend aussi plus rare : avec de petites réserves, elle peut finir plus chère, et le lot suivant un peu moins cher. La rareté est bornée, cela ne va pas loin |
| Peur | celle de la guerre, voir [le krach](#le-krach-sprint-26) |
| Prix d'un lot d'or | prix de base (75 bois ou 60 nourriture) × cours de l'or ÷ cours de ce qu'on donne, arrondi à 5 au-dessus |
| Fiche du marché | par ressource : le cours en %, une flèche (comparée à deux relevés plus tôt, à partir de 3 points) et la courbe des 24 derniers relevés, un toutes les 75 secondes, soit six mois |
| Ressources | bois, pierre, nourriture, or ; le métal céleste n'a pas de cours |

**Ce qui est gardé.** La rareté se recalcule depuis les réserves : elle n'est écrite nulle part. Seuls les écarts, la peur et les relevés sont dans la sauvegarde (clé `marche` : `ecarts`, `peur`, `krach`, `releves`, `temps_releve`). Une partie du sprint 25 (clé `cran`) se reprend : chaque cran devient l'écart d'un achat d'or. Dans l'Histoire, chaque lieu a son cours, avec sa sauvegarde.

### Le krach (sprint 26)
Idée du PO du 26/12 🔵 (décision 124) : « un crash du marché basé sur le contexte du jeu : guerre, attaque, peur ». Valeurs 🟡, dans `[krach]` de `marchand.cfg`, réglées par simulation.

La peur va de 0 à 1. Chaque mauvaise nouvelle prend une part du calme qui reste, l'ordre ne compte pas.

| Élément | Règle |
|---|---|
| Ce qui fait peur | attaque annoncée 5 %, lancée 10 % ; habitant frappé 2 % (au plus toutes les 10 secondes) ; habitant tué 200 % divisés par le nombre d'habitants, au plus 20 % ; bâtiment détruit 20 % (ni palissade, ni digue, ni usure) ; apocalypse 6 % par point de force. Mourir de vieillesse ne fait pas peur |
| Effet à la peur la plus haute | bois et pierre −50 %, nourriture +40 %, or +60 %. Un lot d'or coûte alors 3,2 fois plus de bois, mais 1,1 fois plus de nourriture : un village attaqué peut toujours payer ses soldats |
| Le calme revient | attaque repoussée : la peur est divisée par deux ; puis de moitié toutes les 90 secondes, quatre fois plus lentement tant que des ennemis marchent sur le village |
| Le krach | il commence à 50 % de peur et finit sous 25 %. Avec un marché ouvert : un toast, le narrateur, et « Marché : krach ! » en titre de la fiche |
| Aux impôts, au marchand | rien de particulier : ils suivent le cours |

**Les simulations.** `python3 -B tools/balance/market.py` joue 300 parties de Survie par case (trois joueurs types, trois difficultés) avec les règles du sprint 25, celles de la première version du sprint 26 et les règles retenues : [résultats](../tools/balance/resultats/marche.md). Le village y est simplifié : l'outil compare des règles, il ne prédit pas une partie. Il a fait baisser les prix de base (100 bois et 80 nourriture au départ) et monter le plafond de l'écart (+200 % : un village riche achetait de l'or sans fin au même prix).

### Les impôts (sprint 26)
| Règle | Valeur |
|---|---|
| Quand | la Monnaie découverte et un marché ouvert |
| Taux | de 0 à 30 %, 10 % au départ 🔵, par pas de 5 🟡, dans la fiche du marché |
| Ce qu'ils rapportent | cette part de la valeur de chaque échange, en plus : le village ne paie pas plus cher. Un lot d'or compte pour sa valeur en pièces (6 or la pièce 🟡). La fraction de pièce attend l'échange suivant. Frapper des pièces n'est pas un échange |
| Humeur | au-dessus de 10 %, jusqu'à −20 à 30 % ; en dessous, jusqu'à +4 à 0 % 🟡 (`vie.cfg`, `impots_lourds` et `impots_legers`) |
| Le village s'en souvient | l'humeur baisse dès que le taux monte, mais remonte de 4 points de taux par minute 🟡 : monter les impôts le temps d'un échange ne trompe personne |
| Sauvegarde | clé `impots` : `taux`, `ressenti`, `du`, `total` ; absente : 10 % |
