# 3. Les humains

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

Les caractéristiques, les jauges et les formules communes sont dans [Caractéristiques](02-caracteristiques.md). Cette page donne ce qui est propre à chaque classe.

## 3.1 Ce que tous les humains ont en commun
- **Socle** 🟢 (#37) : tous les personnages héritent d'un socle commun `Unit` (déplacement, orientation sur 8 directions, contournement des bâtiments, écartement doux, sélection, camp). Les humains en ont une famille, `Human`, qui porte la récolte et le dépôt. Le villageois (`villager.gd`) ne garde que ses dessins et leur cadrage. Un nouvel humain se crée sans recopier de code : sans dessin, il s'affiche en rectangle de couleur et sait déjà récolter.
- **Animations** 🟢 (#37) : chaque classe décrit ses activités (repos, marche, attaque, coup reçu, mort) avec 8 directions, ou 5 et l'effet miroir, ou une seule image retournée vers la gauche. Une activité pas encore dessinée prend l'image de repos.
- **Démarches** 🟢 (#300) : trois allures de 8 images. **Calme** : la marche de tous les jours, à vide ou chargé. **Course** : quand il fuit, ou quand un ordre du joueur l'envoie à plus de 15 m ; il finit en marchant, à 4 m du but 🟡. **Charge** : quand il court vers l'ennemi ou le bâtiment qu'il attaque, l'arme brandie, avec de la poussière et des traits de vitesse. Le chevalier galope pour la course et la charge. Seul le dessin change : la vitesse reste celle de la fiche. Blessé, il ne court pas pour un ordre ; chargé, il garde sa marche avec sa charge.
- **Tous les humains peuvent tout faire** : se déplacer, récolter et déposer, construire, réparer, entretenir, attaquer, s'entraîner, se reposer.
- **États communs** 🟢 (#37, #38, #39) : repos, déplacement, attaque, fuite, touché et mort. En plus pour les humains : récolte et dépôt 🟢 ; réparation 🟢 (#45) ; construction 🟢 (#53) ; entraînement 🟢 (#66).
- **Faction** 🟢 (#37) : joueur, sauvage ou ennemi. Deux camps différents sont ennemis ; aucune règle n'est écrite pour un camp en particulier (#93).
- **Physique** 🟢 : les personnages ne se bloquent pas entre eux, mais sont arrêtés par les obstacles.
- **Recherche de chemin** 🟢 (#131) : une grille de cases de 1,5 m (deux par tuile, `scripts/path_grid.gd`, A* de Godot). Arbres, rochers d'or et de pierre et bâtiments (sauf la ferme) bouchent leurs cases ; une souche ou une mine vide se traverse. En ligne droite quand rien ne gêne ; sinon un chemin lissé (seulement les virages), sans couper un coin entre deux obstacles. Chemins gardés en cache tant qu'aucune case ne se remplit. Un ordre de groupe donne un seul chemin, puis chacun rejoint sa place. Un endroit fermé de tous côtés est refusé (« Impossible d'y aller : le passage est bouché », narrateur la première fois) ; un détour de plus de 1,5 fois la ligne droite (au-delà de 12 m) fait dire « Il va falloir faire le tour ». Les animaux suivent la même grille ; un sanglier dont l'arbre est au milieu d'un bosquet serré se faufile entre les troncs.
- **Bâtiments** 🟢 (#35) : ils ne marchent jamais sur un bâtiment. Depuis #131, ils le contournent par la recherche de chemin. Un ordre de déplacement sur le bâtiment les arrête à son bord, de leur côté. Derrière le bâtiment, ils sont cachés par lui ; devant, ils sont dessinés par-dessus.
- **Répartition** 🟢 (#63) :
  - **écartement doux** : arrêtés ou au travail, deux personnages à moins d'un corps l'un de l'autre (losange de 44 × 22 pixels) s'écartent à 40 pixels par seconde, sans jamais monter sur un bâtiment. En marche, ils se croisent librement : personne n'est jamais bloqué ;
  - **places de récolte** : 8 places autour de chaque arbre ou rocher, sur une ellipse de 56 × 28 pixels (90 × 45 autour d'un rocher, plus gros depuis #127). Chaque récolteur prend la place libre la plus proche de lui et la garde pendant ses allers-retours. Au-delà de 8, ils partagent une place et l'écartement doux les sépare ;
  - **à la Maison commune** : le dépôt est instantané, ils repartent aussitôt. Ceux qui y restent (dépôt demandé, plus de ressource) s'écartent le long du bâtiment ;
  - **arrivée en groupe** : les places d'arrivée évitent les personnages déjà arrêtés à cet endroit et l'emprise de la Maison commune.
- **Prénom breton** 🟢 (#83), affiché dans le panneau, les bulles et la chronique. La liste est dans `resources/recits.cfg` (section `[prenoms]`) ; un prénom déjà porté au village n'est repris que si tous le sont.
  - Garçons : Erwan, Ewen, Yann, Ronan, Gwenaël, Tanguy, Loïc, Malo, Brieuc, Corentin, Tugdual, Gurvan, Maël, Goulven, Riwal, Youenn, Elouan, Gwendal, Jakez, Morvan, Konan.
  - Filles : Nolwenn, Maïwenn, Soazig, Katell, Annaig, Klervi, Bleuenn, Gwenola, Enora, Tifenn, Sterenn, Aziliz, Morgane, Gwenaëlle, Gwendoline, Gaïd, Awen.
  - 🟢 Chaque humain est un garçon ou une fille, une chance sur deux, quelle que soit sa classe, et reçoit un prénom de la liste correspondante. Sa classe s'accorde dans le panneau (« Villageoise », `nom_feminin` dans `resources/classes.cfg`). L'apparence reste la même au début ; des variantes viendront plus tard dans l'atelier.
  - Les Vikings et le Japon féodal auront leurs propres prénoms (#91).
- **Alimentation** 🟢 (#68) : 10 de nourriture par humain et par période de vie (30 minutes de jeu, 6 mois du calendrier), prise dans le stock.
- **Âge, fatigue, santé, humeur, entraînement** : voir [Caractéristiques](02-caracteristiques.md#24-les-jauges-qui-changent-en-cours-de-partie).
- **Parole** 🟢 (#83) : bulles de ressenti, réponses aux ordres, phrase « comment je vais » au clic. Voir [Les bulles des personnages](09-interface-et-recits.md#les-bulles-des-personnages-83).
- **Humeur** 🟢 (#83) : affichée dans le panneau. Voir [Humeur aujourd'hui](02-caracteristiques.md#humeur-aujourdhui-83).
- **Points de vie** 🟢 (#38) : ceux de sa fiche. Un coup reçu le fait clignoter en rouge pendant 0,15 s, et son corps recule de 3 pixels, à l'opposé de l'attaquant (#40). Ce recul tient lieu de dessin de coup reçu : une classe qui en aura un l'affichera à la place.
- **Barre de vie** 🟢 (#38) : au-dessus de sa tête quand il est sélectionné ou blessé. Verte, jaune sous la moitié, rouge sous le quart. Elle le suit et passe devant les autres personnages.
- **Mort** 🟢 (#38, #40) : à 0 PV, il joue son dessin de chute (le villageois bascule en arrière en 4 images, en une demi-seconde, et lâche sa hache) ; un humain sans dessin de mort tombe sur le côté. Il lâche sa charge. Son corps reste 10 secondes au sol, puis s'efface en une seconde. Il quitte aussitôt la sélection et la population, et un toast d'alerte l'annonce ; un clic sur le toast amène la caméra sur lui. Un corps ne se sélectionne pas et ne reçoit plus de coups.
- **Combat** 🟢 (#39) :
  - **ordre d'attaque** : clic droit (ou tap) sur un animal ou un ennemi. Le personnage le poursuit, s'arrête à portée et frappe à sa cadence : dégâts = attaque − défense, au moins 1. Chaque coup joue son dessin d'attaque une fois ; entre deux coups, il reste en garde, tourné vers la cible (#40). Sans dessin d'attaque, son corps fait un petit élan vers la cible. L'anneau de la cible clignote en rouge ;
  - **fin de poursuite** : la cible meurt (il s'arrête et attend un ordre), ou elle s'éloigne au-delà de sa vue (4 tuiles pour un villageois) ;
  - **jamais son propre camp** : un ordre d'attaque sur un villageois est ignoré ;
  - **courageux attaqué** : il riposte, puis reprend sa tâche (récolte, dépôt, déplacement) quand l'attaquant est mort ou parti ;
  - **entraide** 🟢 (décision 70, 17/12) : quand un pillard (un autre camp, pas la faune) frappe un humain du joueur, les courageux à 10 m ou moins (`resources/distances.cfg`, `[village] entraide`) qui ne se battent pas déjà, ne sont pas à l'abri et n'ont pas d'ordre de déplacement viennent l'attaquer, puis reprennent leur tâche (`Game.call_for_help`). Récit `entraide` la première fois, bulle « Tiens bon, j'arrive ! ». Sans aucun ordre, trois villageois battent un pillard (`test_entraide`) ;
  - **défense du village** 🟢 (décision 85, 19/12) : un ennemi tout proche reste la priorité (un vigilant arrêté attaque celui qu'il voit) ; sinon, quand un ennemi (pas la faune) frappe un bâtiment ou un humain du joueur, les soldats et les chevaliers (les vigilants de `classes.cfg`) à 100 m ou moins de l'agresseur (`resources/distances.cfg`, `[village] defense`, 🟡) accourent, même hors de vue, puis reprennent leur tâche. Pas ceux qui se battent déjà, ni ceux qu'on envoie ailleurs (marche, ou attaque d'un bâtiment ennemi), ni ceux qui sont à l'abri (`Game.call_defenders`, `Game.call_for_help`). Récit `defense` la première fois, bulle « Aux armes ! On attaque le village ! » (`test_defense`) ;
  - **ordre de déplacement pendant un combat** 🟢 (décision 20, #46) : comme dans Age of Empires II, il obéit d'abord. Il part sans se retourner ; une fois arrivé, s'il est encore attaqué, il riposte. Un déplacement décidé par le jeu (s'écarter d'un chantier) ne change rien ;
  - **peureux attaqué** : il court s'abriter dans la Maison commune (il disparaît et ne peut plus être visé). Il en ressort et reprend sa tâche quand personne ne l'attaque plus depuis 2 secondes. Sans Maison commune debout, il fuit à l'opposé de l'attaquant ;
  - **un ordre d'attaque du joueur est obéi, même par un peureux** : frappé en retour, il continue de se battre ;
  - **alerte** : un toast « Un villageois est attaqué », qui mène à lui ; pas plus d'un toutes les 10 secondes.
- **Affichage** 🟢 : barre de fatigue sous la barre de vie (#65), « z z z » au repos (#65), « ! » orange quand il souffre (#68).

## 3.2 Villageois — en jeu
**Rôle** : la main-d'œuvre du village. Il récolte, rapporte à la Maison commune, construit, répare et se défend.

### Caractéristiques
Toutes ses valeurs sont dans sa fiche (`resources/classes.cfg`, #62), avec ±10 % par villageois 🟢. Son panneau les affiche quand on le sélectionne 🟢.

| Caractéristique | En jeu aujourd'hui 🟢 | Prévu | Source |
|---|---|---|---|
| Points de vie | **25** (23 à 28 selon le villageois) ; affichés dans son panneau (« 20 / 25 ») | — | #38, #62 |
| Attaque | **3** (2,7 à 3,3), corps à corps, 1 coup toutes les **1,5 s** (1,35 à 1,65) | — | #39, #62 |
| Défense | 0 | — | #62 |
| Construction | 1 dans la fiche : il bâtit à 1 de travail par seconde (une maison en une minute) et répare (voir plus bas) ; maîtrise 25 % : des fondations médiocres | — | #45, #53 |
| Intelligence | 4 | — | #62 |
| Récolte | **10 par coup** (9 à 11 selon le villageois), un coup toutes les **1,5 s** | — | #62 |
| Capacité de transport | **30** : le dernier coup s'arrête à 30, jamais plus | — | |
| Endurance | 5 ; ralentit la fatigue 🟢 | — | #62, #65 |
| Vitesse | **4 m/s** au sol (3,6 à 4,4 selon le villageois), dans toutes les directions (#124) | — | #62 |
| Courage | tiré à la naissance, une chance sur deux, définitif : **courageux** (riposte) ou **peureux** (s'abrite). Affiché dans son panneau, en vert ou en orange | — | #39, #62 |
| Potentiel | tiré à la naissance (0 à 0,10) ; il fait progresser l'intelligence avec l'âge et les forces avec la pratique 🟢 | — | #64 |
| Réparation | **0,5 PV/s** (0,45 à 0,55 selon le villageois), un coup de marteau par seconde : une Maison commune de 600 PV en 20 minutes. Payée en bois au fur et à mesure. Lenteur confirmée par le PO après la recette du 15/12 : l'artisan (#54) répare 10 fois plus vite. Le narrateur annonce la vitesse de la classe (0,5) | — | #45, #108 |
| Fondations qu'il bâtit | autour de 25 % 🟢 | — | #53, #55 |
| Entretien | **6 % par minute** (0,1 % par seconde), payé avec les matériaux du bâtiment, après la réparation, avec le même clic droit 🟢 | — | #55 |

### Production
| | En jeu aujourd'hui 🟢 |
|---|---|
| Où | Maison commune |
| Coût | **50 nourriture** (décision 67, #148, sprint 17 ; 50 bois avant), comme dans Age of Empires II |
| Durée | 5 secondes |
| Population | 1 place, sur 10 au départ ; +5 par maison, jusqu'à 50 (#90). |
| File | Le coût est retiré à la commande. Les villageois en file comptent déjà dans la population. |
| Sortie | Sur la première tuile libre autour de la Maison commune. |
| Au départ | 3 villageois autour de la Maison commune, devant elle : tuiles (6, 11), (6, 10) et (5, 11) (#36). |

### Comportement en jeu
1. **Libre** : il attend un ordre.
2. **Vers la ressource** : sur un clic droit (ou un tap) sur un arbre ou un rocher d'or, il y va. Il va à sa place de récolte, autour de la ressource (#63). Un ordre de récolte valide est toujours suivi, d'où qu'il parte 🟢 (#34).
3. **Récolte** : 10 unités toutes les 1,5 s, jusqu'à porter 30.
4. **Vers le dépôt** : il rapporte au bord de la Maison commune, dépose, puis repart vers la même ressource.
5. Quand la ressource est épuisée, comme dans Age of Empires II 🟢 (#102) : il passe à **la plus proche du même type, à 4 tuiles au plus** de l'ancienne (décision 23), et jamais dans la zone d'alerte d'une meute. Sinon, il dépose ce qu'il porte puis redevient libre. Il ne traverse jamais seul la carte.
- **Ce que devient sa charge** 🟢 (#34) :
  - un ordre de déplacement annule la récolte, mais il garde ce qu'il porte, et on le voit marcher avec sa charge (#48 🟢, dans les 8 directions ; arrêté, il se tient de face) ;
  - un nouvel ordre sur le même type de ressource : il complète sa charge ; si elle est pleine, il passe d'abord la déposer ;
  - un ordre sur un autre type (du bois porté, ordre sur de l'or), comme dans Age of Empires II : il va directement à la nouvelle ressource, sa charge sur le dos, et la **jette** quand il commence à récolter. D'ici là, un clic droit sur la Maison commune permet encore de la sauver ;
  - un clic droit (ou un tap) sur la Maison commune : il va y déposer sa charge, puis attend un ordre. Ceux qui ne portent rien s'y déplacent, comme avant.
- Un clic droit sur une souche ou une mine vide ne donne aucun ordre : message « Ressource épuisée » 🟢 (#34).
- Un ordre de groupe répartit jusqu'à 10 places autour du point visé ; au-delà, les places se répètent.
- Chaque villageois garde un petit décalage aléatoire (±12 × ±6 pixels) dans sa façon de viser la Maison commune, pour ne pas suivre exactement le même chemin qu'un autre.

### Apparence
🟢 En jeu.

| Élément | Fichier | Taille |
|---|---|---|
| Debout | `assets/civilizations/bretons/units/villager/villager.png` | 64 × 92 |
| Porte du bois / de l'or | `villager_carry_wood.png`, `villager_carry_gold.png` | 64 × 92 |
| Marche | `villager_walk_<direction>.png`, 8 directions (e, se, s, sw, w, nw, n, ne) | bandes de 8 images, 512 × 92 (#300) |
| Course et charge (#300) | `villager_run.png`, `villager_charge.png` : 5 vues de haut en bas, le jeu retourne les 3 autres | 8 images de 96 × 92 par vue |
| Entraînement (#300) | `villager_train.png` : quatre exercices de haut en bas | 8 images de 64 × 92 par exercice |
| Coup de hache (#40, refait le 21/12) | `villager_attack_<direction>.png`, 8 directions : élan, hache levée qui brille, coup lancé avec sa traînée, impact, rebond, garde | bandes de 6 images de 96 × 92 (576 × 92), une durée par image (`Villager.ATTACK_TIMES`) ; la garde reste affichée entre deux coups |
| Coup de pioche (21/12) | `villager_mine_<direction>.png`, 5 directions, le jeu retourne les 3 autres | bandes de 6 images de 96 × 92, sur la pierre, l'or et le métal céleste |
| Coup de marteau (22/12) | `villager_build_<direction>.png`, 5 directions, le jeu retourne les 3 autres | bandes de 6 images de 96 × 92, pour bâtir et réparer |
| Moisson, à la faucille (22/12) | `villager_reap_<direction>.png`, 5 directions ; l'artisan et le soldat aussi | bandes de 6 images de 96 × 92 |
| Cueillette des baies, à la main, le panier au bras (22/12) | `villager_gather_<direction>.png`, 5 directions ; l'artisan et le soldat aussi | bandes de 6 images de 96 × 92 |
| Découpe de la viande, au couteau (22/12) | `villager_butcher_<direction>.png`, 5 directions ; l'artisan et le soldat aussi | bandes de 6 images de 96 × 92 |
| Éclat du coup (21/12) | `assets/shared/fx/hit_axe.png`, `hit_hammer.png` (marteau et pioche), `hit_sword.png`, `hit_sickle.png` (faucille), `hit_berry.png` (baies), `hit_knife.png` (couteau) | bandes de 6 images de 64 × 64 |
| Mort (#40) | `villager_death.png`, de profil, retourné quand il regarde à gauche : il recule, bascule en arrière, reste allongé, la hache tombée devant lui | bande de 4 images, 256 × 92, 8 images par seconde ; la dernière reste affichée |
| Anneau de sélection | tracé par le jeu (`scenes/entities/selection_ring.gd`) : un trait d'or bordé de prune, en pixel art | 50 × 25 |
| Portrait, en icône du bouton de production | `assets/civilizations/bretons/units/villager/portrait_villager.png` | 64 × 64 |

- Au nouveau style ([direction artistique](12-direction-artistique.md)) : dessiné à sa taille d'affichage et montré à l'échelle 1.
- **Zone de clic** : le losange au sol ou un rectangle de 32 × 54 pixels au-dessus des pieds. Si plusieurs villageois se superposent, celui qui est le plus en avant est choisi. Un villageois caché derrière la Maison commune ne se sélectionne pas à travers elle : le clic va au bâtiment (#33). Au doigt, un tap sur un villageois sélectionné le désélectionne seulement s'il est dessiné devant ; s'il est caché par un arbre ou un rocher, le tap donne l'ordre de récolte (#34).
- Une sélection affiche l'anneau au sol.
- **Coup d'outil** 🟢 (21/12) : l'élan se joue juste avant le coup, qui compte au moment où l'outil part ; l'impact, 0,06 s plus tard, fait éclater une étoile de bande dessinée puis des étincelles (`HitSpark`). Les dégâts, la récolte et les cadences ne changent pas. Entre deux coups, il reste tourné vers l'ouvrage, en garde. Devant un tronc, il fait un pas vers lui à chaque coup.
- **Coup reçu** : pas de dessin ; le code le fait clignoter en rouge et reculer (#40).
- Tous ses dessins (repos, coup de hache, charges, chute, portrait) sont tirés de `tools/pixel-art/make_humans_v2.py`, et ses démarches et son entraînement de `tools/pixel-art/make_gaits.py`, au nouveau style 🟢. Ils se retouchent dans l'atelier de dessin ; relancer le script écrase les retouches.

## 3.3 Artisan — 🟢 en jeu (#54)
**Rôle** : le bâtisseur de métier. Il construit vite et solide, répare et entretient 10 fois plus vite qu'un villageois, et reprend les fondations (#55).

| Caractéristique | En jeu | Source |
|---|---|---|
| Valeurs de départ | 30 PV · attaque 2 · défense 1 · construction 10 · intelligence 6 · récolte 4 · endurance 5, lues dans `resources/classes.cfg` 🟢 | #62 |
| Production | Maison commune · 50 bois et 25 or · 8 s · 1 place 🟢. Bouton « Produire artisan (50 bois et 25 or) » sous celui du villageois | #54 |
| Réparation | 5 PV/s 🟢 (une Maison commune de 600 PV en 2 minutes), payée en bois comme pour le villageois | #45, #54 |
| Construction | 10 de travail par seconde 🟢 : une maison en 6 s seul. Une caserne en 40 s 🟢 (#46) | #53 |
| Fondations qu'il bâtit | environ 80 % 🟢 (maîtrise = (construction + intelligence) × 5 %) | #53 |
| Reprise des fondations | Il remonte la qualité des fondations d'un bâtiment à la sienne, pour un quart de son prix (bouton de la fiche du bâtiment) 🟢 | #55 |
| Entretien | 60 % par minute, contre 6 % pour un villageois 🟢 | #55 |
| Fondations renforcées | « Renforcer contre les séismes » (fiche du bâtiment, quand les apocalypses sont actives) : 20 % du prix, moitié bois moitié pierre, 10 de chaque au moins, 25 % du travail ; le séisme fait alors deux fois moins de dégâts 🟢 🟡 | #74 |
| Autres ordres | Comme tout humain : récolter, déposer, se battre, se mettre à l'abri 🟢. Il récolte 4 par coup et frappe à 2 : moins bien qu'un villageois | #54 |
| Courage | Au hasard, comme le villageois 🟢 | #54 |
| Nom | Prénom breton ; « Artisan » ou « Artisane » dans sa fiche, ses toasts et l'aide 🟢 | #83, #54 |

### Apparence 🟢 (brouillon 🟡)
| Image | Fichier | Format |
|---|---|---|
| Repos | `assets/civilizations/bretons/units/artisan/artisan.png` | 64 × 92 |
| Marche, 8 directions | `artisan_walk_<direction>.png` | bandes de 8 images, comme le villageois |
| Coup de marteau, 8 directions | `artisan_attack_<direction>.png` (et la pioche, `artisan_mine_<direction>.png`) | bandes de 6 images de 96 × 92, comme le villageois ; joué au combat, au chantier et à la réparation |
| Mort | `artisan_death.png` | bande de 4 images |
| Charges | `artisan_carry_<ressource>.png` (bois, or, pierre, viande, baies) | 64 × 92 |
| Marche avec une charge (#48) | `artisan_carry_walk_<ressource>.png` : 5 vues (e, se, s, ne, n) de haut en bas, 8 images ; le jeu retourne les 3 autres | 512 × 460 |
| Portrait | `assets/civilizations/bretons/units/artisan/portrait_artisan.png` | 64 × 64 |

- Chemise bleu-gris, tablier de cuir sur le devant, marteau à la place de la hache. Même cadrage et même zone de clic que le villageois.
- Au nouveau style, tirés de `tools/pixel-art/make_humans_v2.py` (le villageois habillé en artisan) 🟢. Ils se retouchent dans l'atelier de dessin.
- **Coup reçu** : comme le villageois, il clignote en rouge et recule.

### L'intellectuel 🟢 (25/12, décision 121)
**Rôle** : le savant du village. Rare, il ne se commande pas : n'importe quel personnage produit peut se révéler en être un.

| Caractéristique | En jeu |
|---|---|
| Naissance | Chaque personnage produit, quel que soit son métier (décision 122), a une chance sur cent d'en être un, et cette chance grandit avec la population : 1 % jusqu'à 10 habitants, 2 % à 20, 5 % à 50 🟡 (`chance_intellectuel` et `habitants_par_chance`, `resources/classes.cfg`). On a payé le prix du métier demandé. Jamais au hasard dans le tutoriel ni dans l'Histoire |
| Ce qu'il ne sait pas faire | Bâtir, réparer, entretenir, forger, s'entraîner, se battre (`interdits`). Envoyé le faire, il refuse d'un mot et reste où il est. Attaqué, il fuit, même courageux |
| Sa place | La bibliothèque (il cherche 100 fois plus vite qu'un villageois, `recherche_fois`) et l'observatoire (il lit le ciel sans étudier d'abord) |
| Isolement | Sans rien à faire pendant 60 s 🟡 (`isolement`), il part à l'écart (21 m 🟡), le dit, et son humeur perd 30 points 🟡. Un ordre le fait revenir, un travail lui rend le moral. Pas dans le tutoriel ni l'Histoire |
| Récolte | 3 par coup 🟡, hors de son métier : le jeu demande confirmation |
| Dessins | `assets/civilizations/bretons/units/scholar/`, tirés de `make_humans_v2.py scholar` : châtain clair, lunettes rondes et fines, robe bordeaux, livre bleu |
| À venir | Dans l'Histoire, il apparaîtra au bon moment et apprendra la langue du peuple ancien (#276) |

## 3.4 Soldat — 🟢 en jeu (#46)
**Rôle** : la première unité militaire.

| Caractéristique | En jeu | Source |
|---|---|---|
| Valeurs de départ | 45 PV · attaque 6 · défense 2 · construction 1 · intelligence 3 · récolte 2 · endurance 8, lues dans `resources/classes.cfg` 🟢 | #46, #62 |
| Vitesse | 3,7 m/s 🟢 | #46 |
| Combat | Corps à corps, à l'épée, un coup toutes les 1,2 s. Riposte toujours 🟢 (`toujours_courageux`). Contre un sanglier : il frappe à 5 et en reçoit 2 🟢 | #39, #46 |
| Production | Caserne · 40 nourriture et 20 or · 10 s · 1 place 🟢. Bouton « Produire soldat (40 nourriture et 20 or) » sous la fiche de la caserne | #46 |
| Hiérarchie | Plus cher qu'un villageois, moins qu'un chevalier 🟢 | #46 |
| Autres ordres | Comme tout humain : récolter, déposer, bâtir, réparer 🟢. Il récolte 2 par coup et bâtit comme un villageois (maîtrise 20 %) | #46 |
| Nom | Prénom breton ; « Soldat » ou « Soldate » dans sa fiche, ses toasts et l'aide (« 3 soldats ») 🟢. Toast « Nouveau soldat » ou « Nouvelle soldate », bulle d'arrivée « À vos ordres ! » | #83, #46 |

Il part fort au combat et faible ailleurs, et progresse dans ce qu'il pratique : un soldat qui construit beaucoup devient bon bâtisseur (#64).

### Apparence 🟢 (brouillon 🟡)
| Image | Fichier | Format |
|---|---|---|
| Repos | `assets/civilizations/bretons/units/soldier/soldier.png` | 64 × 92 |
| Marche, 8 directions | `soldier_walk_<direction>.png` | bandes de 8 images, comme le villageois |
| Coup d'épée, 8 directions | `soldier_attack_<direction>.png` (et la pioche, `soldier_mine_<direction>.png` ; le marteau des chantiers, `soldier_build_<direction>.png`) | bandes de 6 images de 96 × 92, comme le villageois |
| Mort | `soldier_death.png` | bande de 4 images |
| Charges | `soldier_carry_<ressource>.png` (bois, or, pierre, viande, baies) | 64 × 92 |
| Portrait | `assets/civilizations/bretons/units/soldier/portrait_soldier.png` | 64 × 64 |

- Cotte claire qui prend la couleur du camp, casque d'acier, épée à la place de la hache. Même cadrage et même zone de clic que le villageois.
- Au nouveau style, tirés de `tools/pixel-art/make_humans_v2.py` (le villageois habillé en soldat) 🟢. Le pillard reprend ses dessins, recolorés au rouge de son camp.
- **Coup reçu** : comme le villageois, il clignote en rouge et recule.

### L'archer (#248, décision 102)
**Rôle** : la première unité à pied qui frappe de loin. 🟢 En jeu.

| Caractéristique | Valeur | Statut |
|---|---|---|
| Valeurs de départ | 30 PV · attaque 5 · défense 0 · construction 1 · intelligence 3 · récolte 3 · endurance 7 · 3,8 m/s · vision 21 m | 🟢 🟡 |
| Production | Caserne · 50 nourriture et 40 bois · 12 s · 1 place | 🟢 🟡 |
| Tir | 18 m, une flèche toutes les 1,8 s ; il bande son arc avant la première. Il s'arrête à portée et ne va pas au contact de lui-même | 🟢 🟡 |
| La flèche (#247) | En cloche, dessinée dans 32 directions ; dégâts à l'arrivée seulement ; elle suit une cible qui marche ; cible morte en route, elle se plante au sol 2,5 s. Rangée par profondeur avec les arbres et les bâtiments (`Volley`, `scripts/volley.gd`, commune au navire de guerre) | 🟢 |
| Murs et eau | Elle passe par-dessus la digue, la palissade, les bâtiments et l'eau ; un bateau se vise s'il est à portée de la rive | 🟢 |
| Au contact | Le couteau, à 40 % de son attaque (`couteau`, `classes.cfg`). Frappé au contact pendant qu'il tire de lui-même au loin, il se retourne ; un ordre du joueur est tenu | 🟢 🟡 |
| Bâtiments | Il tire de loin, un quart de son attaque comme les autres | 🟢 |
| Comme le soldat | Riposte toujours, vigilant, défend les bâtiments, entraide, forge (+30 %), entraînement, sauvegarde | 🟢 |
| À bord du navire de guerre | Admis ; il compte pour 1,5 soldat (`tir_archer`, fiche `[guerre]`) | 🟢 🟡 |

Dessins : `archer*.png`, tirés de `make_humans_v2.py` : tunique claire qui prend la couleur du camp, capuchon vert, carquois. Le tir : `archer_attack_<direction>.png`, 8 directions, 6 images ; le couteau : `archer_knife_<direction>.png`, 5 directions. La flèche : `fx/arrow.png` (`make_arrow.py`), l'éclat `fx/hit_arrow.png`. Bruitages `arc` et `fleche`.

## 3.5 Chevalier — 🟢 en jeu (#47)
**Rôle** : l'unité à cheval, plus rapide et plus solide que le soldat.

| Caractéristique | En jeu | Source |
|---|---|---|
| Valeurs de départ | 100 PV · attaque 9 · défense 4 · construction 1 · intelligence 5 · récolte 2 · endurance 9, lues dans `resources/classes.cfg` 🟢 | #47, #62 |
| Vitesse | 5,7 m/s 🟢 | #47 |
| Combat | Corps à corps, à l'épée depuis la selle, un coup toutes les 1,4 s. Riposte toujours 🟢. Contre un sanglier : il frappe à 8 et en reçoit 1 🟢 | #39 |
| Production | Écurie · 60 nourriture et 75 or · 14 s · 2 places 🟢 (la population compte les places de chaque classe). Bouton « Produire chevalier (60 nourriture et 75 or) » sous la fiche de l'écurie | #47 |
| Hiérarchie | La plus chère des unités 🟢 | #47 |
| Autres ordres | Comme tout humain : récolter, déposer, bâtir, réparer 🟢. Sans dessin de charge : il garde son dessin à cheval | #47 |
| Nom | « Chevalier » ou « Chevalière » ; toast « Nouveau chevalier », bulle d'arrivée « En selle ! » 🟢 | #83, #47 |
| Particularité | Plus lourd : résiste mieux à la tornade | #75 |

### Apparence 🟢 (brouillon 🟡)
| Image | Fichier | Format |
|---|---|---|
| Repos | `assets/civilizations/bretons/units/knight/knight_idle_<direction>.png` (et `knight.png`, vu de profil) | 96 × 100, échelle 1 : 2,4 m du sabot au casque (#127) ; anneau de sélection 1,8 fois plus large ; le repos est une seule image |
| Marche | `knight_walk_<direction>.png` | bandes de 4 images |
| Galop, en course et en charge (#300) | `knight_run.png`, `knight_charge.png` : 5 vues de haut en bas | 8 images de 128 × 100 par vue |
| Coup d'épée | `knight_attack_<direction>.png` | bandes de 6 images de 128 × 100, le même geste que le soldat |
| Mort | `knight_death.png` : le cheval s'affaisse, jambes pliées, le cavalier avec lui | bande de 4 images |
| Portrait | `assets/civilizations/bretons/units/knight/portrait_knight.png` | 64 × 64 |

- 5 directions dessinées (e, se, s, ne, n), les 3 autres en miroir, comme le sanglier. Le soldat redessiné, assis sur un cheval bai aux tons doux, sous un caparaçon clair qui prend la couleur du camp.
- Au nouveau style, tirés de `tools/pixel-art/make_knight_v2.py` 🟢 (le cheval y est dessiné × 1,2 pour garder la hauteur de 2,4 m). Ils se retouchent dans l'atelier.
- Anneau de sélection 1,8 fois plus large ; **coup reçu** : il clignote en rouge et recule, comme les autres.

## 3.6 Sorcière de la forêt — 🟢 en jeu (#78 au sprint 19, refondue par #183)
**Rôle** : une entité indépendante du village, voulue par le PO (18 et 19/12, #183) : on ne la produit pas ; elle vit dans une hutte au milieu d'une forêt, comme la faune, amadoue les habitants et « crie à l'apocalypse ». Son but : renverser le village en manipulant les esprits. Classe `Witch` (`scenes/entities/witch.gd`), comportement `ForestWitch` (`scripts/forest_witch.gd`), réglages dans `resources/sorciere.cfg`, fiche `[sorciere]` de `resources/classes.cfg`.

| Caractéristique | En jeu | Source |
|---|---|---|
| Camp | Sauvage (comme la faune) : ni les soldats ni les pillards ne l'attaquent d'eux-mêmes 🟢. Toujours une femme : « la sorcière » 🟢 | #183 |
| Valeurs | PV 25, **intelligence 12** (la force de son emprise), vitesse 4 🟡 | #78, #183 |
| Quand | Seulement dans une partie avec des apocalypses ; elle s'installe 5 min 🟡 après le début 🟢 | #183 |
| Lieu | Une hutte ([Bâtiments](05-batiments.md#hutte-de-sorcière)) dans une clairière au milieu de la forêt la plus dense, à 60 m 🟡 au moins de la Maison commune 🟢 | #183 |
| Visites | Toutes les 4 à 8 min 🟡, elle vient au village et y reste 60 s 🟡, de personne en personne 🟢 | #183 |
| Emprise | À 6 m 🟡 d'elle, un habitant gagne 0,05 d'emprise par seconde 🟡 × (1 − son intelligence / 12) : un villageois (4) est amadoué en 15 s environ, un artisan (6) en 20 s 🟢. Loin d'elle, −0,004 par seconde 🟡 | #183 |
| Amadoué (emprise ≥ 0,5 🟡) | Humeur −25 🟡 ; plus courageux (il fuit au lieu de riposter) ; refuse un ordre pénible avec une chance de 50 % × emprise 🟡 ; la grève et les départs suivent les règles de l'humeur (#88) 🟢 | #183 |
| Prédictions | Une vraie apocalypse à moins de 600 s 🟡 (deux journées de jeu) : elle vient la crier au village 🟢 (« La sorcière crie à l'apocalypse : un séisme au nord, d'ici 8 min ») ; elle n'en rate aucune tant qu'elle est là, et ment 4 fois sur 10 🟡 | #183 |
| Fausse alerte | Passée sans rien, elle fâche le village : humeur −15 pendant 3 min 🟡 | #183 |
| La chasser | Un coup suffit : elle ne meurt pas, elle s'enfuit 🟢. Sa hutte cassée (150 PV), elle s'en va aussi 🟢. Elle revient 4 min 🟡 plus tard dans une autre forêt, 40 m 🟡 plus loin au moins 🟢 | #183 |
| Apparence | Robe violette, chapeau pointu, bâton à pierre verte 🟢 (nouveau style, `tools/pixel-art/make_humans_v2.py`) ; animation de transe ⚪ (pas encore) | #78 |

## 3.7 Rôles tenus par n'importe quel humain
Ce ne sont pas des classes : n'importe quel humain peut tenir ces rôles, avec plus ou moins de talent selon sa fiche.

| Rôle | Où | Ce qui compte | Source |
|---|---|---|---|
| Chercheur | Bibliothèque | 🟢 En jeu (#85) : l'intelligence fait avancer la recherche, qui fait progresser l'intelligence. | #85 |
| Forgeron | Forge | 🟢 En jeu (#86) : la force de construction règle la vitesse de forge ; une place par forge. | #86 |
| Astronome | Observatoire | 🟢 En jeu (#78) : il faut au moins 5 d'intelligence 🟡 ; tant qu'il observe, les apocalypses sont annoncées 30 min avant. | #78 |
| Fermier | Ferme | Il cultive le champ. | #71 |
| Pêcheur 🟢 | Plage, ou barque | Force de récolte et intelligence. À la ligne depuis la plage, ou au filet dans une barque ; il gagne l'expérience de la récolte. | #224, #225 |
| Équipage 🟢 | Bateau | Un bateau n'avance qu'avec quelqu'un à bord ; un navire de guerre ne prend que des soldats et des archers. À bord, on compte toujours dans la population. | #223, #227 |
| Bâtisseur 🟢 | Chantier | Force de construction et intelligence : vitesse et qualité des fondations. Il gagne déjà du travail fourni, compté pour sa future expérience. | #53, #55 |

## 3.8 Recrues et retraités — 🟢 en jeu (#89)
🟢 **En jeu**. Réglage `rendement_vieux` dans `resources/vie.cfg` (section `[age]`).

| Règle | En jeu | Statut |
|---|---|---|
| Trop vieux | Les 2 derniers mois de l'espérance de vie : récolte, chantier, réparation et entretien au quart (`Human.work_efficiency`). La fiche dit « 9 mois · trop vieux » en orange ; toast « Un villageois est trop vieux : pensez à le remplacer », narrateur et bulle. | 🟢 · 🟡 valeur |
| Mise à la retraite | Bouton « Mettre à la retraite » sous la fiche (pour un personnage ou toute la sélection). Il lâche sa charge, quitte la population et la sélection, n'est plus une cible, marche jusqu'au bord de la carte le plus proche et disparaît. Toast « Erwan prend sa retraite » et narrateur. | 🟢 |
| Remplacement | Une recrue de la même classe entre aussitôt dans la file du bâtiment qui la produit (Maison commune, caserne, écurie) : jeune, sans expérience, nouveau potentiel, nouveau courage, nouveau prénom. | 🟢 |
| Prix de la recrue | Le prix normal de sa classe et son temps de production ; sans les ressources, le toast habituel le dit et la recrue n'est pas lancée. | 🟢 |
| Renouveler les anciens | Bouton de la Maison commune « Renouveler les anciens (N) » : tous les trop vieux partent, leurs remplaçants entrent en production tant que les ressources suffisent. Toast de bilan « Renouvellement : 3 retraites, 2 remplaçants en production ». | 🟢 |
| Renouvellement automatique | Case de la Maison commune : chaque personnage qui devient trop vieux part aussitôt et se fait remplacer. | 🟢 |
| Deuil | Une retraite n'entraîne pas de deuil. Un petit moment de fête au départ d'un ancien est décidé, mais pas encore fait : la fête du village (#88) ne se déclenche pas pour une retraite. | 🟢 pas de deuil · 🔵 fête |
| Narration | « Après une vie de labeur, Erwan prend sa retraite. » ; bulle d'au revoir ; article « Retraite et renouvellement ». | 🟢 |
| Ennemi | Le camp ennemi ne vieillit pas. Il renouvellera ses anciens avec la vraie IA (#81). | 🔵 plus tard |

## 3.9 Unités ennemies — Sprint 16 (#56, #79)
- **Aujourd'hui** 🟢 : des ennemis préconfigurés, des pillards (leur propre fiche), des archers et des chevaliers aux mêmes caractéristiques que ceux du joueur (`classes.cfg`), dans le camp « ennemi » (#56).
- **À terme** 🔵 : la symétrie d'Age of Empires II. Chaque camp, joueur, ennemi ou allié, a les mêmes unités, les mêmes bâtiments et les mêmes règles. Un adversaire ou un allié est tenu par une IA qui fait la même chose que le joueur, et plus tard peut-être par un autre joueur (#81, #93).
- 🟢 Recolorés automatiquement à la couleur de leur camp (rouge), pour ne pas tout redessiner ; les soldats et chevaliers du joueur portent son bleu (décision 55).
- 🟢 Ils attaquent les personnages et les bâtiments du joueur, chantiers compris ; un coup sur un mur ne retire que 25 % des dégâts 🔵. Viser la bibliothèque en priorité 🔵 reste à faire (#81).
- 🟢 Ils n'ont pas de vie au village : ni âge, ni faim, ni fatigue. Les mêmes règles que le joueur (âge, fatigue, santé, renouvellement) viendront avec la vraie IA 🔵 (#81, #89).
- 🟢 Vigilance (#56) : les soldats, archers et chevaliers, du joueur comme de l'ennemi, attaquent d'eux-mêmes l'ennemi qu'ils voient quand ils sont arrêtés, jamais la faune.
- Voir [Ennemi, savoir et commerce](10-ennemi-savoir-commerce.md).
