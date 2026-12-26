# Plan de tests d'acceptation par sprint (Chrome desktop)

Objectif : vérifier, dans le jeu exporté pour le Web et ouvert dans Chrome sur
ordinateur (fenêtre 1280 × 720, souris + clavier), que chaque sprint fusionné
tient ses promesses. Deux niveaux par sprint :

- **A — automatique** : les tests Godot du sprint (`--only=`), rapides, sans navigateur.
- **B — dans Chrome** : un scénario joué à la souris, vérifié sur capture d'écran.

Verdict par ligne : ✅ OK · ⚠️ OK avec remarque · ❌ KO.

## Préparation (une fois)
1. Export Web de `main` (Godot 4.3, preset « Web »), comme le déploiement GitHub Pages.
2. Serveur local (`tests/acceptation/serveur.py`), page ouverte dans Chromium desktop. L'export se fait sans threads : aucun en-tête particulier n'est nécessaire, comme sur GitHub Pages.
3. Critère d'entrée : le jeu charge en moins de 30 s, sans erreur dans la console, carte et Town Center visibles.

## Sprint 5 — Corrections du jeu en ligne (#33 #34 #35 #36 #63)
- A : `click_zones`, `gather_orders`, `harvest`, `town_center_depth`, `game_start`, `crowd`.
- B1 (#36) : au lancement, ressources (arbres, mines) autour du Town Center, aucune collée au bord de carte ni sous le Town Center.
- B2 (#33) : villageois sélectionné, clic droit sur le feuillage d'un arbre et sur un rocher → récolte ; clic sur le toit → Town Center sélectionné avec anneau.
- B3 (#34) : sélectionner un villageois, clic droit sur un arbre → il coupe, dépose au Town Center, le compteur de bois monte.
- B4 (#35 #63) : villageois derrière le Town Center caché/dessiné correctement ; plusieurs villageois envoyés au même point se répartissent.

## Sprint 6 — Personnages, fiches, points de vie et combat (#37 #38 #39 #40 #61 #62)
- A : `unit_base`, `unit_stats`, `health`, `combat`, `villager_art`, `notifications`.
- B1 (#62) : sélectionner un villageois → fiche de caractéristiques et barre de vie affichées.
- B2 (#61) : instructions de souris en bas d'écran, notifications (toasts) séparées en haut.
- B3 (#38 #39 #40) : envoyer des villageois attaquer un sanglier → animation d'attaque, PV qui baissent, mort de la bête.

## Sprint 7 — Récits et encyclopédie (#82 #83 #84)
- A : `narrator`, `bubbles`, `encyclopedia`.
- B1 (#82) : un événement (début de partie, dépôt…) fait parler le narrateur ; bouton « Chronique » → l'historique s'ouvre, Échap le ferme.
- B2 (#83) : un ordre donné → bulle de réplique au-dessus d'un villageois (prénom breton, humeur).
- B3 (#84) : bouton « Encyclopédie » → sommaire, ouverture d'un article, fermeture.

## Sprint 8 — Le sanglier (#41 #42 #43 #52)
- A : `boar_art`, `boar_packs`, `boar_wild`, `food`.
- B1 (#41 #42) : des meutes de sangliers dessinées près des arbres (F3 montre leurs zones).
- B2 (#43) : un sanglier attaqué charge et riposte ; ne pas l'approcher → il n'attaque pas seul.
- B3 (#52) : sanglier abattu → carcasse ; un villageois la dépèce et le compteur de nourriture monte.

## Sprint 9 — Dégâts visibles (#44 #45)
- A : `tree_cut`, `building_damage`.
- B1 (#44) : un arbre en cours de coupe change d'aspect par étapes jusqu'à la souche.
- B2 (#45) : Town Center sélectionné, F4 ×n → dessin abîmé par paliers, barre de vie qui baisse.
- B3 (#45) : clic droit d'un villageois sur le Town Center abîmé → réparation, coût retiré, PV qui remontent.

## Sprint 10 — Construction et artisan (#53 #90 #70 #54 #55)
- A : `construction`, `house`, `stone`, `artisan`, `upkeep`.
- B1 (#53 #90) : villageois sélectionné, menu « Construire », maison en bois (30 bois) : fantôme vert sur l'herbe, rouge sur le Town Center ; chantier → échafaudage → maison en ≈ 1 min ; bandeau « 3/10 » → « 3/15 ».
- B2 (#70) : maison en pierre grisée sans pierre ; récolte d'une carrière, compteur « Pierre » qui monte ; le bouton s'active.
- B3 (#54) : Town Center : « Produire villageois » et « Produire artisan (50 bois et 25 or) » ; l'artisan bâtit une maison en pierre en ≈ 10 s, fondations ≈ 80 % (villageois ≈ 25 %).
- B4 (#55) : fiche d'une maison (Fondations, Entretien, Dégâts subis, « Reprendre les fondations ») ; F4 sur la maison → en feu ; clic droit de villageois → réparation payée en bois et pierre ; F4 sur le Town Center usé (×1,1) → plus de 100 dégâts.
- B5 : encyclopédie, articles « L'artisan », « La pierre », « La maison », « Usure et entretien ».

## Sprint 11 — L'armée (#46 #47 #114 #115)
- A : `soldier`, `knight`, `upkeep`, `notifications`, `encyclopedia`.
- Préparation : une seule partie pour B1 à B5. Récolter bois, or, baies ; produire des villageois et un artisan ; une maison pour les places.
- B1 (#46) : menu « Construire » : « Caserne en bois · 225 bois et 50 or » et sa version pierre, grisées tant qu'on ne peut pas payer. Chantier de 2 × 2 tuiles, toast « La caserne est terminée ». Caserne sélectionnée : fiche + bouton « Produire soldat (40 nourriture et 20 or) » avec portrait ; le soldat sort de la caserne (toast « Nouveau soldat » / « Nouvelle soldate »), cotte blanche, casque, épée ; clic droit sur un sanglier → il l'attaque et l'abat. F4 sur la caserne → dégâts et feu.
- B2 (PO, #46) : soldat qui se bat contre un sanglier, clic droit au loin → il part sans se retourner (le sanglier le suit et le frappe) ; arrivé, encore attaqué, il riposte.
- B3 (#47) : « Écurie en bois · 250 bois et 125 or » ; bouton « Produire chevalier (60 nourriture et 75 or) » ; chevalier à cheval, bandeau Pop +2 ; course chevalier contre soldat vers un même point (nettement plus rapide) ; fiche (PV ≈ 100 contre ≈ 45) ; contre une meute, il tient là où un soldat tombe. Ordre de repli : il part sans se retourner.
- B4 (#114 #115) : maison bâtie par des villageois (fondations ≈ 25 %) : bouton actif, toast « Reprise des fondations : … » lisible en entier, matériaux payés, « Fondations reprises : ≈ 80 % » ; ensuite (et sur un bâtiment bâti par un artisan) bouton grisé « Fondations au niveau de vos artisans », un clic ne paie rien.
- B5 (#115, encyclopédie) : sommaire, « Construire un bâtiment » en entier ; articles « Le soldat », « Le chevalier », « La caserne », « L'écurie » lisibles, images et légendes présentes.

## Sprint 12 — Monde vivant (#57 #51 #58 #72 #97)
- A : `clock`, `living_world`, `weather`, `climate`, `trails`, `encyclopedia`, `narrator`.
- Préparation : écran titre, « Réglages » : ligne « Climat » (Tempéré ; les quatre autres grisés « (bientôt) »). Une seule partie pour B1 à B6 ; F9 affiche les images par seconde (noter la valeur au départ et après 10 minutes).
- B1 (#57) : horloge en haut à droite sous les boutons : cadran avec le soleil, « Printemps · Mois 1 · An 1 », icône du temps ; au survol, jour et heure. F6 jusqu'à la nuit : toast « La nuit tombe », lumière bleutée mais carte lisible, fenêtres du Town Center éclairées, lucioles près des arbres, anneaux de sélection restés clairs ; bulle « froid » possible loin des bâtiments. Bouton « Menu » : vitesse Lente / Normale / Rapide (les personnages et l'horloge accélèrent ensemble), Ambiance, Intensité, « Reprendre », « Quitter ».
- B2 (#51) : ombres de nuages qui glissent, arbres et touffes d'herbe qui bougent au vent, vols d'oiseaux avec ombre, oiseaux posés qui s'envolent quand un villageois approche, papillons, fumée du Town Center, poussière sous les pas, copeaux à la hache, scintillement de l'or. Menu : Ambiance coupée → tout s'arrête ; Intensité Forte → plus d'oiseaux. Lapins et cerfs : ils fuient un villageois qui approche ; un villageois envoyé sur un lapin le chasse, carcasse et nourriture au Town Center.
- B3 (#58) : F7 fait défiler les temps : toast et icône à chaque fois (« Il pleut », « L'orage éclate »…), pluie (gouttes, sol plus sombre, flaques), orage (éclairs), neige (flocons, sol qui blanchit peu à peu, touffes cachées), brouillard (voile), canicule (air qui ondule, herbe jaunie). Le narrateur explique chaque temps la première fois. L'interface reste au-dessus des effets.
- B4 (#72) : F8 (+1 mois) ×3 : toast « L'été arrive », saison « Été » à côté de la date, herbe un peu jaunie. ×3 encore : « L'automne arrive », arbres qui roussissent un par un pendant le mois (F8 encore : tous roux), feuilles qui tombent. ×3 : « L'hiver arrive », arbres nus, herbe terne ; un arbre nu coupé jusqu'au bout (entaillé, penché, chute) reste nu, souche normale. Narrateur à chaque première saison. ×3 : « Le printemps revient », An 2.
- B5 (#97) : envoyer plusieurs villageois faire des allers-retours (bois lointain) pendant plusieurs minutes, en vitesse rapide : l'herbe se couche puis un sentier de terre apparaît entre le Town Center et l'arbre, bords irréguliers sans forme de tuile ; narrateur « Un sentier se dessine » ; on y marche 10 % plus vite. Puis plus aucun passage : F8 ×2 → le sentier pâlit d'un état par mois.
- B6 (encyclopédie) : thème « Le monde » : « Le calendrier », « Le jour et la nuit », « Le climat et les saisons », « La météo », « Le monde vivant », « Les sentiers » ; « La chasse » dans « Les animaux ». Chiffres cohérents avec le jeu.

## Sprint 13 — La vie des personnages (#120 #121 #64 #65 #68 #66 #67 #71 #69 #89 #88)
- A : `tap_select`, `multi_select`, `age`, `fatigue`, `fitness`, `training`, `farm`, `births`, `retirement`, `mood_effects`, `encyclopedia`, `narrator`.
- Préparation : une seule partie pour B1 à B7.
- B1 (#120 #121, souris) : clic sur un villageois puis ✕ de la fiche → désélection ; Ctrl+clic sur un deuxième → fiche de groupe « 2 villageois » ; rectangle avec Maj → ajoute au groupe.
- B2 (#64 #65 #68) : fiche d'un villageois : lignes Âge (« 0 mois »), potentiel en étoiles, Fatigue, Santé (« ♥ … % »). Plusieurs minutes de récolte : la fatigue monte ; F8 (+1 mois) : âge 1 mois, toast « −N/mois » de nourriture près du compteur, narrateur du progrès.
- B3 (#66) : bouton « S'entraîner » sous la fiche : le villageois sautille sur place, bulle, narrateur.
- B4 (#71) : menu « Construire » : « Ferme en bois · 60 bois » (pas de version pierre) ; chantier, champ mûr, narrateur ; clic droit sur le champ → « Aux champs ! », récolte rapportée au Town Center ; on marche à travers le champ.
- B5 (#89) : F8 jusqu'à ce qu'un villageois soit « trop vieux » (toast) ; bouton « Mettre à la retraite » : il part vers le bord de la carte, toast « … prend sa retraite », un villageois entre dans la file du Town Center. Town Center sélectionné : « Renouveler les anciens (N) » et la case « Renouvellement automatique ».
- B6 (#88) : visage du village à droite du bandeau (au survol « Humeur du village : … / 100 »). Fiche : humeur et ressentis au clic (« J'ai faim et je suis épuisé. »).
- B7 (#69, encyclopédie) : F8 plusieurs fois : narrateur « Un marcassin est né » ou un petit près d'une meute (roux clair rayé) ; articles « La ferme », « Naissances et arrivées », « Retraite et renouvellement », « L'humeur », « La fatigue », « La santé », « L'entraînement » ; guillemets jamais seuls en début de ligne dans « Le calendrier ».

## Sprint 14 — À l'échelle (#124 #125 #126 #136 #127 #128 #129)
- A : `scale`, `trees`, `far_view`, `town_center_depth`, `game_start`, `living_world`, `combat`, `notifications`, `encyclopedia`, `narrator`.
- Préparation : une seule partie pour B1 à B6.
- B1 (#124 #125, départ) : la partie démarre au zoom 0,5, centrée sur le Town Center (6 × 6 tuiles, 18 m) : on voit le village, les trois villageois, les baies, l'or et la pierre autour ; aucune ressource sous l'interface ni collée au Town Center (2 tuiles libres tout autour).
- B2 (#126 #136, arbres) : trois tailles (jeune, adulte, grand) et six espèces en bosquets : chêne, sapin, pin parasol, bouleau, saule pleureur, érable roux. Envoyer les trois villageois sur un jeune arbre : copeaux, toasts « +bois », l'arbre penche puis tombe, souche à sa taille, narrateur « Cet arbre est entièrement coupé… à 12 m au plus » (« 12 m » jamais coupé en fin de ligne).
- B3 (#127, proportions) : villageois de 1,6 m (environ 50 px au zoom 1), lapin petit, cerf, sanglier, chevalier plus haut qu'un villageois ; rochers d'or et carrières plus gros que des cailloux.
- B4 (#128, caméra) : molette de 0,2 à 2,5, chaque cran ×1,15. Un cran plus loin que le départ : toujours les personnages dessinés. Sous 0,3 : pastilles bleues (les siens), brunes (gibier), rouges (sangliers), icônes sur l'or, la pierre et les baies. Un villageois derrière un arbre ou le Town Center : l'arbre ou le bâtiment s'efface en partie.
- B5 (saisons) : F8 jusqu'à l'automne puis l'hiver : chênes roux puis nus, bouleaux jaunes puis nus, sapins et pins toujours verts.
- B6 (#129, encyclopédie et aide) : « L'échelle du monde » (carrés de 3 m, carte de 96 × 96 m, 4 m/s, vue à 12 m) ; « Le bois » (trois tailles, cinq espèces avec leurs images) ; « Les commandes » (vue de loin) ; distances en mètres partout. Trois villageois sélectionnés : la ligne d'aide passe à la ligne au lieu de sortir de l'écran. Narrateur : « : » et « m » jamais seuls en début de ligne.

## Sprint 15 — La grande carte (#130 #131 #132 #133 #135 #134)
- A : `big_map`, `pathfinding`, `map_gen`, `caves`, `camps`, `mini_map`, `encyclopedia`, `narrator`.
- Préparation : une seule partie pour B1 à B6 ; F9 affiche les images par seconde.
- B1 (#130 #132, grande carte) : pays de 192 × 192 tuiles (576 m) ; forêts en massifs avec trouées, clairières, bosquets dans les prés, collines plus claires, groupes de rochers d'or et de pierre ; de loin, grottes et pastilles lisibles. Graine dans le menu, « Rejouer cette carte » relance la même.
- B2 (#130, fluidité) : F9 « N images/s (objectif 60) » ; après 15 s sous 60 % de l'objectif, le narrateur le dit (« Le jeu peine… »).
- B3 (#131, déplacements) : un villageois envoyé loin, au-delà d'une forêt, contourne les arbres ; « Impossible d'y aller » vers un point fermé ; bulle d'un grand détour.
- B4 (#133, grottes) : colline de roche, entrée sombre, rochers de pierre autour, meute devant l'entrée ; abri refusé tant qu'une meute y vit ; fiche « N / 20 personnes », « Faire sortir ».
- B5 (#135, camps) : menu « Construire » : « Camp de bûcheron en bois · 100 bois » et « Camp de mineur en bois · 100 bois » ; les récolteurs déposent au camp le plus proche qui accepte leur charge ; conseil du narrateur après un long trajet sans camp.
- B6 (#134, mini-carte) : en bas à droite, en losange, tournée comme la vue ; clic : la vue s'y rend ; clic droit : la sélection y va ; bouton « Carte » ou touche M ; jamais sous la barre d'aide.

## Sprint 16 — Une vraie partie (#56 #79 #145)
- A : `enemy`, `waves`, `peaceful`, `encyclopedia`, `narrator`, `game_start`.
- B1 (#145, écran titre) : deux boutons de mode au-dessus de « Jouer », Survie et Village paisible, avec la phrase du mode ; le mode choisi a un cadre doré et reste choisi pour la partie suivante. Difficulté dans les réglages.
- B2 (#79, objectif) : en Survie, en haut au centre, « Survie : vague 1 sur 5 dans 9:47 », puis le nombre d'ennemis sur la carte ; l'objectif passe sous l'encyclopédie et les panneaux.
- B3 (#79, annonce) : toast « Une vague ennemie approche par le nord : dans 1 min », puis « La vague 1 sur 5 arrive… » ; le narrateur annonce le côté, la composition et comment défendre (F10 : vague suivante).
- B4 (#56, pillards) : soldat ennemi en rouge, bien distinct ; il marche sur le village, frappe le Town Center (toast « Le Town Center est attaqué », barre de vie, fumée) ; un bâtiment s'efface devant un pillard caché.
- B5 (#79, fin) : F4 jusqu'à la ruine du Town Center : écran « Défaite » (raison, durée, mode, vagues, ennemis abattus, habitants, bâtiments, un moment de la chronique), jeu en pause ; « Rejouer cette carte » relance la même carte, « Écran titre » y ramène.
- B6 (#145, Village paisible) : « Objectif : 3/20 habitants · 0/3 maisons · 0/1 ferme », pas de vague ; le narrateur explique l'objectif après son mot d'accueil. La victoire (même écran, « Victoire ! » en doré) est couverte par le niveau A.

## Corrections après le sprint 16 (PR 143 et 157 : #141 #142 #144 #155 #156)
- A : `pick_behind`, `reveal_selection`, `upkeep`, `spawn_front`.
- B1 (#141) : un villageois derrière un arbre ou un bâtiment transparent se sélectionne d'un clic ; un arbre ou un bâtiment opaque cache toujours ce qui est derrière.
- B2 (#142) : un villageois à l'abri dans une grotte ne se sélectionne plus au clic.
- B3 (#144) : un villageois sélectionné caché par sa fiche ou par le menu « Construire » : la caméra glisse pour le montrer dans le tiers droit de l'écran ; rien ne bouge s'il était visible.
- B4 (#155) : fiche d'une maison usée : bouton « Entretenir (3 bois) », le plus proche des humains libres y va (un artisan d'abord), bouton grisé « Entretien en cours » ; sans bois, refus immédiat « Il faut du bois pour entretenir la maison ». Clic droit sur une maison intacte : pas d'entretien ; sur une maison blessée : réparation.
- B5 (#156) : trois villageois produits à la suite sortent devant le Town Center, chacun à sa place ; au doigt, un tap sur le sélectionné passe au suivant quand d'autres sont sous le doigt.

## Sprint 17 — Première partie (#146 #147 #148 #149, pillard)
- A : `pause`, `idle`, `start_stock`, `raider`, `tutorial`, `tutorial_quit`, `tutorial_screen`, `waves`, `encyclopedia`, `narrator`.
- B1 (#146, pause) : P, Échap ou le bouton « Pause » (en bas à gauche) : bandeau « Pause » en haut, plus rien ne bouge (personnages, file du Town Center, horloge) ; l'encyclopédie et la chronique s'ouvrent ; un clic droit ne donne pas d'ordre. La même touche, ou « ▶ Reprendre », relance. Le menu ouvert met aussi en pause ; « Reprendre » relance.
- B2 (#147, inactifs) : au bout du bandeau des ressources, les jumelles et le nombre d'inactifs (3 au départ) ; ligne « Inactifs » de leur liste ou touche virgule : le suivant est sélectionné et la vue se centre sur lui ; nombre pâle à 0 quand tout le monde travaille ; le narrateur le présente la première fois.
- B3 (#148, départ) : 200 nourriture et 200 bois au départ ; « Produire villageois (50 nourriture) » ; quatre villageois commandés vident la nourriture, pas le bois ; « −30/mois » discret, pas en rouge.
- B4 (pillard) : en Survie, F10 : la vague 1 envoie « 1 pillard » (annonce du narrateur), en rouge ; trois villageois envoyés dessus dès le premier coup le battent ; laissés sans ordre, ils ne s'entraident pas (à noter, pas un défaut du sprint).
- B5 (#149, tutoriel) : écran titre : « Apprendre à jouer » sous « Jouer », avec la phrase dorée au premier lancement ; en jeu, le cadre « 1 / 6 · Cueillir des baies », la flèche sur un villageois puis sur un buisson ; chaque étape se valide toute seule ; le cadre doré sur « Produire villageois », « Maison », « Caserne », « Produire soldat » ; « Passer l'étape », « Quitter le tutoriel » ; la pointe de la flèche jamais sous un panneau, un clic droit sous elle vise bien la ressource ; caserne trop chère : « Il manque encore … bois » ; le narrateur ne dit que les étapes ; écran de fin « Victoire ! » après le soldat ; « Rejouer cette carte » relance le tutoriel.

## Sprint 18 — Finitions V1 (#150 #151 #152 #153, entraide, bords de l'écran)
- A : `narrator_place`, `narrator`, `encyclopedia`, `action_icons`, `save`, `entraide`, `edge_scroll`, `crowd`, `ui_scale`, `farm`, `off_class`, `build_on_stumps`, `big_map`, `tutorial`, `tutorial_screen`.
- B1 (#150, narrateur) : réglage par défaut « Réduite » ; un encadré compact (trois lignes au plus) en bas au centre, jamais sur une fiche, le menu Construire, la mini-carte ou le cadre du tutoriel ; en haut sous l'objectif si le bas est pris ; « En savoir plus → » déplie le texte, puis « Ouvrir l'article → » ; ✕ le ferme. Le jeu qui peine ne passe plus par le narrateur : la phrase s'ajoute à l'affichage F9 (au centre, sous l'objectif).
- B2 (#151, lisibilité) : la partie commence au zoom 0,7 ; au-dessus de chaque villageois occupé, une icône (hache, panier, pioche, marteau, repos, épée), de la même taille à tous les zooms ; « Icônes d'action » dans le menu, « Icônes » dans les réglages.
- B3 (#152, sauvegarde) : après une minute de jeu, recharger la page : « Continuer » au-dessus des modes, avec « Partie en cours : Survie · Mois 1 · An 1 · 3 habitants » ; l'écran titre tient en 720 px ; « Continuer » reprend la partie (toast « Partie reprise »), mêmes réserves et habitants ; « Jouer » demande « Nouvelle partie » avant d'écraser la partie en cours, le texte passe à la ligne.
- B4 (entraide) : un pillard frappe un villageois : les courageux à moins de 10 m viennent l'aider sans ordre (bulle et narrateur) ; les peureux et ceux qui ont un ordre de déplacement continuent.
- B5 (#153, finitions) : écran titre « Edge of Empire », « Pensé pour l'ordinateur · téléphone et tablette en bêta » ; pas d'erreur dans la console du navigateur ; Village paisible : objectif « 3/20 habitants · 0/3 maisons · 0/1 ferme ».
- B6 (bords de l'écran) : souris contre un bord : la caméra glisse de ce côté, à la vitesse du clavier ; rien quand la souris quitte la fenêtre ; « Défilement par les bords » dans le menu, « Bords de l'écran » dans les réglages.
- B7 (double-clic) : double-clic sur un soldat : les soldats à l'écran seulement ; sur un villageois : les villageois à l'écran seulement ; rien hors de la vue.
- B8 (écran 2K) : `["viewport",2560,1440]` : textes et panneaux à ×1,78 (pas ×2,67), plus de carte ; réglage « Interface » : Grande, Moyenne, Petite.
- B9 (couleurs) : « Couleurs : Vives » (par défaut) puis « D'origine » : le monde plus vif, l'interface inchangée ; les réglages de l'écran titre défilent.

## Audit de la V1 — lisibilité (#166 à #179)
- A : `action_icons`, `map_gen`, `tutorial`, `tutorial_screen`, `tutorial_quit`, `notifications`, `idle`, `berries`, `unit_stats`, `upkeep`, `clock`, `climate`, `age`, `far_view`, `encyclopedia`, `narrator`.
- B1 (#178) : premier lancement : « Apprendre à jouer » plein et doré, « Jouer » encadré ; ensuite l'inverse.
- B2 (#166, #179, #175, #172) : la partie commence au zoom 0,45, la Maison commune et ses abords visibles ; bandeau et boutons sur fond sombre ; date « Printemps · Jour 1 · Mois 1 · An 1 » ; toast « Des baies au … » et cercle doré sur la mini-carte pendant 5 s ; un clic tout près d'un villageois le sélectionne, même dézoomé.
- B3 (#173) : fiche courte (PV, tâche, humeur) ; la tâche change quand on l'envoie récolter ; « Détails ▸ » montre le reste, gardé d'une partie à l'autre.
- B4 (#169, #170, #171) : tutoriel : 300 bois et 70 or au départ ; la maison puis la caserne sans repartir couper ; « Chantier : … % » dans le cadre ; trois toasts au plus, un toast sur la flèche s'efface ; la vue glisse vers la cible.
- B5 (#167, #168) : pas de grand arbre ni de saule près de la Maison commune ; un villageois derrière un arbre se voit en silhouette bleue.
- B6 (#174, #176, #177) : fiche d'une maison : fondations « simples » ou « solides », pourcentage au survol, pas de « Reprendre les fondations » sans artisan ; « Maison commune » partout ; écran de chargement sombre et doré, sans logo Godot.

## Confort (#117 #119)
- A : `healing` (nouveau), `notifications`, `health`, `age`, `artisan`, `soldier`, `knight`, `fitness`, `unit_stats`, `encyclopedia`, `narrator`.
- B1 (#117) : produire un villageois à la Maison commune : toast « Nouveau villageois : Erwan » ou « Nouvelle villageoise : Sterenn », avec le portrait ; un mort : « Nolwenn est morte ».
- B2 (#119) : villageois sélectionné : « Hôpital en bois · 300 bois et 200 or » dans le menu « Construire », grisé sans les moyens ; le menu tient sans déborder.
- B3 (#119) : encyclopédie : « La guérison » (thème Les humains) et « L'hôpital » (thème Les bâtiments), chiffres lus dans les réglages, liens entre les deux.
- B4 (#119, niveau A avec capture) : hôpital bâti ; clic droit avec un blessé et un valide : seul le blessé y entre ; « Patients 1 / 4 » ; il ressort guéri devant la porte ; cinq blessés pour quatre places : « L'hôpital est plein (4 patients) » ; « Faire sortir les patients ».

## Sprint 19 — Apocalypses (#60 #74 #78)
- A : `apocalypses` (nouveau), `earthquake` (nouveau), `witch` (nouveau), `save`, `upkeep`, `building_damage`, `encyclopedia`, `narrator`.
- B1 (#60) : réglages de l'écran titre : « Apocalypses : Rares », avec la fréquence de chacun.
- B2 (#60) : Village paisible : le bouton « Alarme » à droite de « Pause » ; villageois sélectionné : « Abri en bois · 100 bois » et « Hutte de la sorcière en bois · 75 bois » au menu « Construire ».
- B3 (#60) : « Alarme » : toast « Alarme : tous à l'abri ! (3) », les villageois entrent dans la Maison commune, le bouton devient « Fin d'alerte » ; pas de récit « de nature peureuse » ; le bouton passe sous l'encyclopédie.
- B4 (#74) : F2 : « Le sol gronde … : un séisme approche », 10 s plus tard « Séisme de magnitude N … : … bâtiment abîmé », l'écran tremble, « Le séisme a ouvert N filons » ; un clic sur le toast mène à l'épicentre : fissures et filons.
- B5 (#78, niveau A avec captures) : hutte bâtie, « Produire sorcière (50 or) », refus de la seconde, la sorcière arrive et annonce aussitôt le séisme qui vient.
- B6 : encyclopédie : thème « Les apocalypses » (apocalypses, séisme, abri, sorcière), chiffres lus dans les réglages.

## Sprint 20 — Le camp ennemi (#80)
- A : `enemy_camp` (nouveau), `peaceful` (trois modes), `save`, `encyclopedia`, `narrator`, `waves`.
- B1 : écran titre : trois modes, « Conquête » et sa phrase.
- B2 : départ en Conquête : toast « Le camp ennemi est au … », point sur la minicarte, récit de l'objectif ; un clic sur le toast mène au camp (palissade, deux portes, caserne et écurie ennemies, gardes).
- B3 : fiche d'un bâtiment ennemi : ce qu'il forme, la prochaine attaque, aucun bouton.
- B4 : F10 : toast une minute avant l'attaque, récit, la troupe sort et marche sur la Maison commune.
- B5 : l'objectif en haut tient sur deux lignes : « Conquête : 2 bâtiments à abattre », puis « attaque dans M:SS · N assaillants ».
- B6 : la palissade n'est pas dans le menu « Construire ».
- B7 : clic droit sur un bâtiment ennemi avec un villageois : ordre d'assaut.
- B8 : « Continuer » reprend le camp et son calendrier.
- B9, B10 (niveau A) : victoire quand caserne et écurie tombent ; article « Le camp ennemi ».

## Sprint 21 — La sorcière de la forêt (#183)
- A : `witch` (réécrit), `apocalypses`, `earthquake`, `mood`, `save`, `encyclopedia`, `narrator`.
- B1 : Village paisible, apocalypses « Rares » : le menu « Construire » n'a plus la hutte de la sorcière.
- B2 : F5 : toast « Une sorcière s'est installée dans la forêt, … » et récit ; un clic sur le toast mène à sa hutte, dans une clairière, visible malgré les arbres.
- B3 : F5 encore : « La sorcière sort de la forêt et vient au village » ; elle marche jusqu'à la Maison commune et va vers les habitants.
- B4 : après une vingtaine de secondes près d'elle, l'humeur baisse ; un clic sur un habitant amadoué : « La sorcière a peut-être raison. »
- B5 : habitant sélectionné, clic droit sur la sorcière : « La sorcière s'enfuit : elle ira s'installer plus loin » et récit.
- B6 (niveau A) : prophétie au village (« La sorcière crie à l'apocalypse : … »), fausse alerte qui fâche le village, réinstallation plus loin, hutte cassée, sauvegarde.

## Nouveau style (1) — les personnages et les animaux
- A : toute la batterie (les humains sont partout), passe normale et passe lente, après `godot --headless --path . --import`.
- B1 : début de partie : les 3 villageois au nouveau style, à la même taille qu'avant, pieds sur le sol, pixels nets au zoom 1 et 2.
- B2 : un ordre de marche dans plusieurs directions : la marche s'anime dans chacune, sans saut du visage.
- B3 : récolte, coup de hache, charges et mort du villageois : au nouveau style, à la bonne taille.
- B4 : artisan, soldat, pillard et sorcière côte à côte : même taille que le villageois, silhouette reconnaissable par métier.
- B5 : chevaliers en marche dans 6 directions : cheval et cavalier au nouveau style, pas plus petits qu'avant, sabots sur le sol, caparaçon à la couleur du camp.
- B6 : sanglier, marcassin, cerf, faon et lapins posés côte à côte : au nouveau style, aux tailles d'avant (lapin 30 cm, cerf 1,75 m), pattes au sol, sans noir.

## Nouveau style (2) — les bâtiments
- A : toute la batterie (zones de clic, dégâts, chantier, camp ennemi, abri, hôpital…), passe normale.
- B1 : début de partie : la Maison commune au nouveau style, pixels nets au zoom 1, sans noir ; le soir, ses vitres s'allument.
- B2 : chaque bâtiment posé et terminé (maison bois et pierre, ferme, abri, caserne, écurie, camps, hôpital, hutte) : à sa taille, posé sur son emprise, cohérent avec la Maison commune.
- B3 : dégâts : endommagé, en feu (flammes dans les trous du toit), ruine ; négligé pour la Maison commune et les maisons.
- B4 : chantier : fondations puis échafaudage, à la taille de l'emprise.
- B5 : mode Conquête : caserne, écurie et palissade ennemies lisibles comme ennemies.
- B6 : retouches : les flammes au nouveau style (orange et sable, fumée lilas, sans noir) remplissent les trous du toit ; un clic dans le vide à côté d'un grand toit sélectionne l'unité ou le bâtiment derrière, un clic sur le toit sélectionne le bâtiment.
- B7 : hiver : un mois dans l'hiver, tous les toits sont enneigés (Maison commune, maisons, casernes, écuries, hôpital, camps, abri, hutte) ; au printemps, la neige fond ; un bâtiment en feu n'a pas de neige.

## Nouveau style (3) — l'environnement
- A : toute la batterie (arbres, coupe, climat, météo, minicarte, zones de clic, échelle), passe normale et passe lente.
- B1 : début de partie : prairie pastel en aplats, sans grain ni noir ; hors de la carte, brume lilas.
- B2 : forêt : arbres « sucettes » des 5 espèces et 3 tailles, pixels nets (échelle 1), pied posé au sol ; un arbre coupé penche puis tombe entier et laisse sa souche.
- B3 : rocher d'or, carrière, baies et grotte au nouveau style, à leur taille (2,55 m pour les rochers) ; les récolteurs se placent autour.
- B4 : saisons et météo : automne roux, hiver nu et enneigé, pluie (flaques bleutées), neige lilas, brouillard, canicule (fissures prune), orage ; la nuit lilas.
- B5 : horloge (soleil, lune, icônes de météo) et minicarte aux couleurs du décor.
## Les jumelles (demande du PO du 19/12)
- A : `binoculars`, `idle`, `encyclopedia`, `narrator`.
- B1 : un clic sur les jumelles déroule, juste dessous, Inactifs, Villageois, Artisans, Soldats, Chevaliers avec portrait et nombre ; un métier absent est grisé.
- B2 : produire un artisan, puis cliquer plusieurs fois sur « Artisans » (et « Villageois ») : la vue glisse d'un personnage au suivant, puis revient au premier ; la liste reste ouverte.
- B3 : Échap replie la liste sans mettre en pause ; un clic sur les jumelles aussi.

## Écran titre animé
- A : `test_title_screen`, puis toute la batterie, passe normale et passe lente.
- B1 : à l'ouverture, le menu s'affiche sur le voile prune, puis la carte apparaît en fondu ; le nom du jeu en or, filet d'or, boutons à la charte.
- B2 : pendant deux minutes : plans variés (village, survol, animal, villageois, forêt), fondus, saisons et heures qui changent ; sur ordinateur, une nouvelle carte.
- B3 : les clics et les touches ne font rien à la carte ; « Jouer », « Continuer », « Apprendre à jouer », l'encyclopédie et les réglages marchent comme avant.
- B4 : écran étroit (téléphone) : menu au centre ; écran large et 2K : menu à gauche, carte visible à droite. Mesure F9 en partie ensuite : rien n'a changé.

## Défense du village (décision 85)
- A : `defense`, `entraide`, `raider`, `encyclopedia`, `narrator`.
- B1 : Survie, F10 : un soldat qui coupe du bois à une quarantaine de mètres de la Maison commune ; quand le pillard frappe un bâtiment, il lâche sa hache et accourt (bulle « Aux armes ! »), puis reprend son bois.

## Érable roux et plumet du chevalier (demande du PO du 19/12)
- A : `trees`, `far_view`, `map_gen`, `encyclopedia`.
- B1 : nouvelle partie : des érables roux en bosquets (cime en œuf, tronc gris) ; « Érable roux » dans la fiche de l'arbre. Couper un érable : il penche, tombe et laisse sa souche grise.
- B2 : laisser passer les saisons (calendrier rapide) : fleurs rouges au printemps, vert l'été, rouge vif mêlé d'orange à l'automne, nu l'hiver.
- B3 : former un chevalier et un soldat, dézoomer au plus loin : le médaillon du chevalier porte un plumet rouge qui dépasse au-dessus du cercle, celui du soldat non.
- B4 : encyclopédie, article « Le bois » : six espèces et l'image de l'érable à l'automne ; « Les saisons » cite l'érable.

## Musique et bruitages 8 bits (#59, décision 86)
- A : `music`, `encyclopedia`, `narrator`, `title_screen`, `pause`.
- B1 : écran titre, au premier clic ou à la première touche (même pendant le chargement) : le thème du village joue depuis son début, sans basse ni batterie ; en partie, le même thème avec la basse, le charleston et le clap ; Réglages : « Musique » et « Bruitages » (normaux par défaut) ; « Coupée » coupe tout de suite, le choix revient après un rechargement.
- B2 : Survie, un villageois sur un arbre puis sur une carrière : la hache, puis la pioche ; un chantier : le marteau ; « Produire villageois » : le « ding » à la sortie. La caméra loin du villageois : on ne l'entend plus.
- B3 : F6 jusqu'à la nuit : la berceuse prend la suite à la fin de la mesure ; F6 jusqu'au jour : le thème revient.
- B4 : Survie, F10 (l'annonce de la vague) : la musique coupe net sur la sirène, puis la tension ; F10 encore, la vague arrive : le combat ; la vague repoussée : la fanfare, puis le calme.
- B5 : menu de la partie ouvert (pause) : la musique continue, les bruitages s'arrêtent ; vitesse rapide : la musique garde son tempo.
- Vérifié au niveau machine (Chromium sans écran, 19/12) : le contexte audio du navigateur tourne et le signal de sortie atteint 0,5 à 0,7 à l'écran titre et en partie.

## Le séisme cataclysmique : la faille (demande du PO du 20/12)
- A : `earthquake`, `apocalypses`, `save`, `encyclopedia`, `narrator`, `pathfinding`, `music`, `cataclysm`.
- B1 : Survie avec apocalypses, F2 (un séisme dans 10 s) : une faille large et sombre traverse l'épicentre et ne s'efface pas ; ce qui était sur son chemin est détruit (bâtiment en ruine, arbres et rochers disparus, personnage tombé) ; toasts « englouti par la faille » et « Des débris à ramasser ».
- B2 : des tas de rondins, de pierres (et d'or) au bord de la faille ; un villageois les ramasse ; vide, le tas disparaît. Ordonner de traverser la faille : le villageois en fait le tour. Le fantôme d'un chantier posé sur la faille est rouge.
- B3 : les bâtiments de la zone ont perdu de l'entretien (fiche : « Entretien ») ; la Maison commune n'est jamais traversée.
- B4 : sauvegarder, recharger : la faille et les tas sont toujours là.
- B5 (20/12) : mode Cataclysme, caméra sur la forêt, séisme de magnitude 1 : les arbres autour de la faille tombent, souches et tas de bois ; la faille se voit. Sélectionner un villageois : le panneau Cataclysme se replie, « Construire » ne se superpose plus ; le bouton « Cataclysme » le rouvre et vide la sélection.
- B6 : navigateur neuf (sans sauvegarde), 1280 × 720 : « Jouer », « Apprendre à jouer » et « Première partie ? » ne débordent plus à gauche.
- B7 (20/12, soir) : mode Cataclysme, une ferme terminée, séisme de magnitude 5 qui la traverse : la ferme et son champ disparaissent, il reste des rondins au bord ; une maison sur la faille garde sa ruine.
- B8 : son allumé, séisme avec ses signes : aux signes, un grondement sourd, la sirène puis la tension ; au choc, un grondement fort, un fracas si la faille avale quelque chose, et la musique du séisme ; une vingtaine de secondes plus tard, la paix revient. Magnitude 1 : le grondement est nettement plus doux.
- B9 : mode Cataclysme, séismes de magnitude 5 sur le village jusqu'à ce que la Maison commune tombe et que tout le monde meure : écran « Le village a disparu », « Rejouer cette carte » relance la même carte.

## Le mode Cataclysme (demande du PO du 20/12)
- A : `cataclysm`, `peaceful` (les quatre modes), `apocalypses`, `earthquake`.
- B1 : écran titre : quatre modes en deux lignes (Survie, Conquête ; Village paisible, Cataclysme), rien ne déborde du menu ; « Cataclysme » choisi, sa phrase s'affiche.
- B2 : en partie : pas d'objectif en haut ; en bas, « Alarme » puis « Cataclysme » ; le panneau « Déclencher un cataclysme » est ouvert en bas à gauche, le bouton le ferme et le rouvre.
- B3 : choisir la force 4, viser un endroit, « Déclencher au centre de l'écran » : « Le sol gronde… », le bouton est grisé et le panneau compte les secondes ; 10 s plus tard, la faille s'ouvre au centre de l'écran ; le bouton redevient actif.
- B4 : décocher « Avec ses signes » : le choc est immédiat. Aucun cataclysme ne vient tout seul, même après 20 minutes.

## La tornade (#75, décision 89)
- A : `tornado` (44), `cataclysm` (la tornade dans le panneau), `apocalypses`, `witch`, `encyclopedia`, `narrator`, `save`.
- B1 : mode Cataclysme, « Tornade », force 4, avec ses signes : « Le ciel s'assombrit… », l'orage éclate ; 10 s plus tard, un entonnoir gris descend d'un nuage d'orage au centre de l'écran, la poussière tourne à son pied, le vent hurle.
- B2 : il serpente, au pas d'un villageois ; le panneau dit « Une tornade de force 4 traverse la carte (encore … s) » et le bouton attend ; une fois dissipée, le bouton redevient actif.
- B3 : des villageois sur sa route volent de côté en tournoyant, retombent sonnés et blessés (« Aïe ! »), une seule fois par passage ; à l'abri (« Alarme »), rien.
- B4 : une maison de bois sur sa route est très abîmée ou détruite ; une maison de pierre résiste mieux.
- B5 : les arbres sur sa route deviennent des souches ; des tas de rondins retombent le long de son passage ; à la fin, le toast du bilan et « Du bois déjà coupé à ramasser » ; un villageois ramasse un tas.
- B6 : sauvegarder pendant qu'elle passe, recharger : elle reprend sa route.
- Captures en jeu du 20/12 : `/mnt/project-files/recette-tornade/`.

## L'eau sur la carte (#73, décision 90)
- A : `water` (26), `map_gen`, `pathfinding`, `meteors`, `encyclopedia`, `narrator`.
- B1 : nouvelle partie : la minicarte montre une bande bleue sur un bord, et quelques taches bleues (les lacs).
- B2 : aller voir la mer : une côte qui ondule, une plage de sable, l'écume qui va et vient, des reflets qui bougent ; le narrateur dit « Voici la mer… ».
- B3 : un lac : envoyer un villageois de l'autre côté, il le contourne sans entrer dans l'eau ; un ordre au milieu du lac, il s'arrête sur la rive.
- B4 : on ne peut pas poser un bâtiment sur l'eau (fantôme rouge).
- B5 : mode Cataclysme, météorites sur un lac : une gerbe d'écume, pas de cratère.
- B6 : en Survie, une vague qui vient du côté de la mer arrive sur la terre ferme.
- Captures en jeu du 21/12 : `/mnt/project-files/recette-eau/`.

## La pluie de météorites et le métal céleste (#77, décision 89)
- A : `meteors` (43), `cataclysm` (« Météorites » dans le panneau), `apocalypses`, `encyclopedia`, `narrator`, `save`.
- B1 : mode Cataclysme, « Météorites » (le bouton ne déborde pas), force 4, avec ses signes : « Des traînées de feu zèbrent le ciel… », des traînées traversent le ciel ; 10 s plus tard, des ombres cerclées de rouge apparaissent au sol.
- B2 : une boule de feu tombe sur chaque ombre, siffle, explose dans un éclair orange ; il reste un cratère de terre brûlée ; le panneau dit « Les météorites tombent (encore … s) », le bouton attend.
- B3 : un villageois sous une ombre est blessé et sonné ; à l'abri (« Alarme »), rien ; une maison touchée est abîmée, la pierre résiste mieux.
- B4 : des arbres près d'un impact prennent feu, brûlent quelques secondes puis deviennent des souches.
- B5 : à la fin, le toast du bilan et « Du métal céleste au fond des cratères : N à extraire » ; un gisement bleu glacier est visible dans un cratère ; un villageois l'extrait ; au premier dépôt, le métal apparaît dans la barre des réserves, qui ne touche pas le bouton Encyclopédie.
- B6 : sauvegarder pendant la pluie, recharger : elle reprend, les cratères et le métal sont là.
- Captures en jeu du 20/12 : `/mnt/project-files/recette-meteorites/`.

## Le tsunami et la digue (#76, décision 89)
- A : `tsunami` (37), `cataclysm` (« Tsunami » dans le panneau), `apocalypses`, `encyclopedia`, `narrator`, `save`.
- B1 : mode Cataclysme, caméra près de la mer, « Tsunami », force 4, avec ses signes : « La mer se retire… : un tsunami approche » ; la mer recule, le sable mouillé apparaît, les bêtes fuient.
- B2 : 10 s plus tard, le fracas de la vague ; l'eau envahit la terre avec une crête d'écume, plus loin face au centre qu'aux bouts ; le panneau attend que l'eau soit retirée.
- B3 : une maison en bois près du rivage est abîmée, une en pierre moins ; un villageois pris par l'eau est emporté vers l'intérieur et blessé ; à l'abri (« Alarme »), rien.
- B4 : construire une ligne de digues (la pose recommence pour la tuile suivante ; les tuiles se relient) : une vague de force 2 s'arrête devant ; une vague de force 4 les fait céder, l'eau passe moins loin ; le toast dit combien ont tenu ou cédé.
- B5 : l'eau se retire, la boue reste et sèche peu à peu ; on y marche plus lentement ; toasts du bilan et du bois flotté, des poissons et des coquillages, qu'un villageois ramasse.
- B5 bis (#285) : une ferme près du rivage, inondée mais debout : toast « Limon fertile sur 1 ferme… », le narrateur l'explique, la fiche de la ferme dit « Limon fertile : +50 %, encore 10:00 » et le temps descend ; une ferme hors de l'eau n'a rien.
- B5 ter (#286) : les tas de coquillages (rose, lilas, crème, un escargot de mer corail, sur un peu de sable) se distinguent des poissons au téléphone ; sauvegarder, recharger : les tas sont encore là, avec le même dessin.
- B6 : sauvegarder pendant la vague, recharger : elle reprend là où elle en était.
- Captures en jeu du 21/12 : `/mnt/project-files/recette-tsunami/`.

## La bibliothèque et la recherche (#85, décision 91)
- A : `research` (44), `encyclopedia` (thème « Le savoir »), `narrator`, `construction`, `healing`, `save`.
- B1 : sélectionner un villageois : « Bibliothèque en bois » et « en pierre » au menu Construire ; poser et bâtir : « La bibliothèque est terminée », le narrateur explique la règle ; le dessin (toit bleu, livre ouvert au-dessus de la porte, pupitre, cadran solaire).
- B2 : sélectionner cinq villageois, clic droit sur la bibliothèque : quatre entrent et disparaissent, le cinquième reçoit « La bibliothèque est pleine » ; la fiche dit « Chercheurs 4 / 4 ».
- B3 : « Recherches… » : le panneau au milieu de l'écran ; Outils, Médecine, Fondations renforcées, Abris disponibles ; Agriculture, Digues et Forge du métal céleste verrouillées (ce qu'il faut avant) ; Astronomie et Monnaie « bientôt ». Échap le ferme sans mettre en pause.
- B4 : « Rechercher » Outils : 100 bois et 50 or payés, la barre avance, le temps restant s'affiche ; « Abandonner » rend le prix ; relancer et attendre (environ 1 min 30 avec quatre villageois) : toast et narrateur « Découverte : Outils ! », petit arpège ; un bûcheron rapporte 12 au lieu de 10 par coup.
- B5 : détruire la bibliothèque (ou la laisser brûler) pendant une recherche : les chercheurs sortent, « la recherche s'arrête » ; en rebâtir une : « la recherche reprend », au même pourcentage.
- B6 : sauvegarder pendant une recherche avec des chercheurs, recharger : ils sont toujours dedans, la recherche au même point.

## La forge du métal céleste (#86, décision 91)
- A : `forge` (34), `research`, `encyclopedia`, `narrator`, `save`.
- B1 : au menu Construire, « Forge » grisée, l'infobulle dit qu'il faut découvrir « Forge du métal céleste » ; découvrir Outils puis la forge à la bibliothèque : le bouton s'allume.
- B2 : poser et bâtir la forge : « La forge est terminée », le narrateur explique ; le dessin (toit de tuiles, cheminée, foyer, enclume, lingots bleus).
- B3 : deux villageois, clic droit sur la forge : un seul entre ; l'autre reçoit « Personne ne peut forger » ; la fiche dit « Forgeron 1 / 1 ».
- B4 : il faut du métal céleste (pluie de météorites en Cataclysme, ou réserve de départ) : « Forger une arme » et « Forger une armure » : le métal et l'or partent tout de suite ; « En forge » avance ; « Forgée : une arme en métal céleste », coup d'enclume.
- B5 : un soldat, clic droit sur la forge : il va à la porte, prend l'arme et l'armure, une lueur bleutée l'entoure ; un second soldat reçoit « Rien à prendre à la forge ».
- B6 : sauvegarder avec un forgeron dedans, une commande en cours et un soldat équipé, recharger : tout est au même point.
- B7 : détruire la forge : le forgeron sort.
- B8 : un camp de mineur près d'un cratère : le villageois qui extrait le métal céleste le dépose au camp (« +N métal céleste déposé ») au lieu de rentrer à la Maison commune.

## La faille qui touche l'eau : une gorge (demande du PO du 21/12)
- A : `water` (10 vérifications sur la faille), `earthquake`, `encyclopedia`, `narrator`, `save`.
- B1 : mode Cataclysme, caméra près de la mer ou d'un lac, « Séisme », force 5, visé à deux tuiles de la rive : la faille entame la rive (elle ne la longe plus) ; le bruit de l'eau, puis l'eau entre par l'embouchure et avance dans le trou en quelques secondes, jusqu'au bout des bras et des branches ; « La faille a entamé la rive… ».
- B2 : pleine, la gorge montre le haut de la paroi, un liseré d'écume et des reflets ; aucune lèvre ni caillou par-dessus l'eau du lac ; aucun tas de débris dans l'eau.
- B3 : ordonner de traverser la gorge : le villageois en fait le tour. Un séisme visé au milieu d'un lac : la faille part de la rive.
- B4 : sauvegarder, recharger : la gorge est toujours pleine.
- Captures du 21/12 : `/mnt/project-files/faille-gorge/`.

## La charte dans toute l'interface (décision 92)
- A : `charte_jeu` (19), `title_screen`, `pause`, `encyclopedia`, `narrator`, et la batterie entière (les écrans touchés sont partout).
- B1 : en partie, bandeau des ressources, boutons du haut et du bas, ligne d'aide et date en voile prune, textes en Philosopher, plus de brun presque noir.
- B2 : notifications (récolte, alerte, monde) et narrateur en voile prune, liseré de la couleur de la catégorie ou d'or.
- B3 : fiche d'un villageois, d'un bâtiment, menu « Construire », multi-sélection : voile prune, valeurs en or clair.
- B4 : « Menu » : parchemin, titre en Cinzel et filet d'or, interrupteurs or ou lilas, « Reprendre » en or ; P : bandeau Pause en voile bordé d'or.
- B5 : encyclopédie et chronique en parchemin (aussi l'encyclopédie de l'écran titre) ; liens lisibles.
- B6 : écran de fin : parchemin bordé d'or (victoire) ou de brique (défaite), « Rejouer cette carte » en or.
- Captures du 21/12 : `/mnt/project-files/charte-interface/`.

## Zoom sur le personnage choisi (21/12, décision 93)
- A : `zoom_on_select` (10), `reveal_selection`.
- B1 : nouvelle partie, cliquer un villageois : sa fiche s'ouvre, la vue zoome à fond et le montre au milieu de la place à droite de la fiche et du menu « Construire ».
- B2 : au doigt, même chose avec un tap.
- B2b : pendant le zoom, il fait coucou de la main et sa réplique (« Je vais bien ! »…) reste lisible une fois le zoom fini ; il babille d'une petite voix aiguë, une syllabe par geste de la main (22/12) ; puis la vue revient aussitôt au zoom d'avant, lui toujours au milieu de la place libre : moins de 2 s en tout.
- B2c : même chose sur un chevalier (22/12) : il fait coucou depuis sa selle, le cheval reste en place.
- B3 : un rectangle autour d'un seul villageois, ou un double-clic : pas de zoom ni de coucou ; glisser la vue ou la molette pendant le zoom l'arrête.
- Captures du 21/12 : `/mnt/project-files/zoom-selection/`.

## Les coups d'outils (22/12, décision 94)
- A : `villager_art` (élan, coup, éclat, garde, pioche), `tree_cut`, `building_damage`.
- B1 : envoyer un villageois couper un arbre, zoomer : il lève sa hache, frappe avec une traînée, une étoile éclate sur le tronc et des étincelles scintillent ; l'arbre tremble au même moment.
- B2 : même chose sur la pierre ou l'or, à la pioche ; et sur un chantier ou une réparation, au marteau, avec un artisan, un villageois et un soldat.
- B2b : au champ, il moissonne à la faucille et des brins volent ; au buisson, il cueille à la main, le panier au bras, avec quelques étincelles roses ; son corps reste en place, à un pixel près. À la carcasse, il se penche et découpe au couteau, sans avancer ni reculer.
- B3 : un soldat et un chevalier contre un sanglier ou un pillard : traînée et éclat bleus.
- Aperçu du 22/12 : `/mnt/project-files/coups-outils/`.

## Pêche et marine (sprint 23, décisions 97 et 98)
- A : `boats`, `fishing`, `ships`, `marine_storms` ; aides communes dans `marine_test.gd`.
- B1 : « Construire », Port de pêche : le fantôme n'est vert qu'à cheval sur la rive ; loin de l'eau ou tout entier dans l'eau, la pose est refusée. Même chose au bord d'un lac.
- B2 : choisir un habitant, clic droit sur un banc près de la plage : il lance sa ligne (icône poisson, « Ça mord ! »), puis rapporte son poisson à la Maison commune ou au port. Sur un banc du large, un toast refuse.
- B3 : produire une barque au port, y envoyer un habitant, puis clic droit sur un banc du large : filet, retour au port, décharge, et elle repart. Sans pêcheur, elle ne bouge pas.
- B4 : rechercher « Construction navale » à la bibliothèque, bâtir un chantier naval, produire un transport, y faire monter jusqu'à 8 habitants ; clic droit sur la terre, plus loin : tout le monde débarque.
- B5 : navire de guerre avec 2 à 4 soldats : il tire sur un pillard de la plage, et ses soldats restent à bord ; vide, il ne tire pas. Un bateau abîmé à quai se répare.
- B6 : mode Cataclysme, tsunami : aux signes, les bateaux à quai se posent sur le sable ; au large, la vague passe sous eux ; les ports sont frappés d'abord. À la force 1 ou 2, les bateaux de la côte sont jetés à terre : y envoyer un habitant, il pousse la barque à l'eau en 20 s environ. Tempête : la pêche s'arrête, les bateaux en mer s'abîment.
- B7 : enregistrer, recharger la page, continuer : bateaux, occupants, bancs et ports sont à leur place.
- B8 (#228) : sur la grande carte, aller à la mini-carte sur un îlot : le narrateur les présente. Un ordre à pied vers lui est refusé (« il faut un bateau »). Y débarquer avec un transport, bâtir un camp de mineur, extraire : l'or rejoint les réserves ; remonter à bord et rentrer.
- Aperçu du 22/12 : `/mnt/project-files/recette-marine/`.

## L'or, la pierre et le marché (22/12, décisions 100 et 101)
- A : `map_gen` (3 rochers de chaque vers 50 m, le reste à 120 m au moins, 100 par rocher), `market` (échange, hausse, baisse, sauvegarde, ruine).
- B1 : nouvelle partie : sur la mini-carte, un petit groupe d'or et un de pierre près du village, les autres loin. Miner l'or du départ, bâtir une caserne, former un soldat.
- B2 : bâtir un marché (175 bois), échanger du bois puis de la nourriture : +20 or à chaque fois, les deux prix montent ; attendre 2 minutes, ils baissent d'un cran.
- B3 : poser un camp de mineur près d'un gisement lointain : les mineurs y déposent.

## Les archers (22/12, décision 102)
- A : `volley` (cloche, dégâts à l'arrivée, cible morte en route), `archer` (production, tir, couteau, digue, bâtiment, vagues, sauvegarde), `archer_sea` (plage, navire de guerre) ; `ships` inchangé.
- B1 : caserne : « Produire archer (50 nourriture et 40 bois) » ; un archer sort, le narrateur le présente, il a sa ligne dans les jumelles.
- B2 : l'archer contre un pillard immobile, dans plusieurs directions : il bande, lâche, la flèche part de l'arc et vole en cloche ; le pillard ne perd de la vie qu'à l'arrivée.
- B3 : un pillard au contact : l'archer sort son couteau.
- B4 : une ligne d'archers derrière une digue, des pillards devant : les flèches passent par-dessus.
- B5 : des archers sur la plage et un navire de guerre armé d'archers : ils se tirent dessus par-dessus l'eau.
- Aperçu du 22/12 : `/mnt/project-files/archers/`.

## Le mode Histoire (22/12, décisions 103 et 104)
- A : `story` (la ville posée, chacun au travail, les dix quêtes d'Ewen jouées jusqu'à l'écran de fin par des taps, sauvegarde) ; `peaceful` compte cinq modes.
- B1 : écran titre, « Histoire », « Jouer » : la ville, l'armée au nord, les bateaux, Ewen et son nom, la bannière au lionceau, le cadre « 1 / 10 ».
- B2 : les dix quêtes à la souris, en suivant la flèche, jusqu'à « Fin de l'histoire ».
- B3 : les mêmes au doigt, sur un écran de téléphone couché (915 × 412).
- B4 : recharger la page au milieu, « Continuer » : la même quête, Ewen sélectionné.
- B5 : désélectionner Ewen : la flèche le montre, « Où est Ewen ? » le reprend, et la vue repart vers le but.

## Le raid par la mer (#230, 22/12, décision 105)
- A : `sea_raid` (plage, barque, débarquement, naufrage, interception, sauvegarde), `enemy_port` (port du camp, attaques par la mer, destruction, anciennes parties).
- B1 : Survie en Facile, vague 3 (F10) : l'annonce dit « par la mer », la plage clignote sur la mini-carte.
- B2 : les barques rament vers la plage ; un navire de guerre posté devant en coule une.
- B3 : l'autre débarque son monde sur la plage et repart vide ; les soldats et archers repoussent la vague.
- B4 : Conquête : le port des pillards sur la côte ; une barque pour 6 ennemis en part ; détruit, les attaques viennent à pied.
- A : `boat_traffic` (face à face, croisement, couloir, même destination, port plein, raid de trois barques : jamais une coque dans une autre, et tous arrivent).
- B5 : deux navires face à face et une barque en travers ; trois bateaux rentrent au port ; trois barques de pillards contournent un navire.
- Aperçu du 22/12 : `/mnt/project-files/raid-par-la-mer/`.

## La fluidité d'une grande ville (#259, 22/12)

- A : `test_offscreen` (mêmes dessins effacés que le calcul complet ; tout ce qui touche l'écran est dessiné, à quatre zooms).
- B1 : mode Histoire dans l'export Web, première quête : le calcul par image, avant et après, processeur normal puis ralenti trois fois.
- B2 : à l'œil, la ville, les champs et la forêt ont le même aspect ; rien n'apparaît ni ne disparaît au bord de l'écran quand la vue glisse.
- B3 (en ligne) : le téléphone et l'ordinateur du PO.

## Mode Histoire : vue reculée et vitesse rapide (#261, 23/12)

- A : `test_story` (Ewen et son but ensemble à l'écran, zoom du joueur gardé, « Où est Ewen ? » de près puis de loin, assaut qui passe au second bâtiment), `test_pathfinding` (la ligne de vue rapide répond comme la complète), `test_living_world` (l'arbre de l'oiseau), `test_mini_map`, `test_action_icons`.
- B1 : export Web, première quête, vitesse normale et rapide, vue proche et reculée, avant et après, processeur normal puis ralenti trois fois : calcul médian et pire image.
- B2 : à l'œil, les pastilles d'action et la mini-carte ont le même aspect ; les quêtes 1 à 4 cadrent Ewen et son but.
- B3 (en ligne) : le téléphone du PO, en vitesse rapide.

## Les listes au doigt (#298, 25/12)

- A : `test_touch_lists` (un doigt ou la molette sur une liste ne bouge pas la carte, la liste des recherches reste où on la met pendant la quête 7), `test_mini_map`, `test_research`.
- B2 : export Web, Chromium, téléphone simulé : faire défiler au doigt les recherches (aussi depuis un bouton), l'encyclopédie, la chronique et les réglages.
- B3 (en ligne) : le PO, au téléphone : les mêmes, et le menu « Construire ».

## Mode Histoire : le coucou à chaque quête (#264, 23/12)

- A : `test_story` (à chaque nouvelle quête, Ewen fait coucou, de près, hors des panneaux ; « Où est Ewen ? » aussi).
- B2 : export Web, passage aux quêtes 2 et 3, vitesse normale et rapide, ordinateur et format téléphone : de près, coucou, recul, puis le but.
- B3 (en ligne) : le téléphone du PO.

## Mode Histoire : Bao, le chiot d'Ewen (#266, 23/12)

- A : `test_story` (il trotte derrière Ewen, est à côté de lui à chaque quête, s'assied à la proue, attend à la porte de la bibliothèque, ne compte pas dans la population).
- B2 : export Web, à l'œil : à pied, assis, au coucou, en barque ; le narrateur parle de lui à chaque quête.
- B3 (en ligne) : le téléphone du PO, et sa ressemblance.

## Mode Histoire : bannières et musique de victoire (#267, 23/12)

- A : `test_story` (à une tuile et demie, la bannière est toujours là ; Ewen la rejoint à son pied, même si on touche le haut du tissu ; quête réussie, sa musique), `test_music` (3 à 4 secondes, puis le calme).
- A : `test_story` (Ewen arrêté, Bao saute à moins de deux mètres, pas à trois ; 1 % par saut, jamais le dernier point ; il s'arrête dès qu'Ewen part).
- B2 : film image par image : le saut, la bulle, le retour.
- B3 (en ligne) : le PO écoute la musique et rejoint les bannières.

## Mode Histoire : chapitre 2, quêtes 1 et 2 (#269, 23/12)

- A : `test_story` (les dix quêtes du chapitre 1, puis la première scène du chapitre 2), `test_story_kevin` (les deux quêtes de bout en bout : répliques de 60 lettres au plus, portraits, taps, « Passer la scène », alarme qui laisse Ewen dehors, 43 figurants, Bao qui grogne puis se cache, sauvegarde, « À suivre… »).
- B2 : film des deux quêtes, au temps de lecture réel.
- B3 (en ligne) : le PO, au téléphone : lire les répliques à son rythme, toucher la suite, reprendre la partie après « À suivre… ».

## Mode Histoire : le monde ouvert (#270, 23/12)

- A : `test_world` (« Continuer librement », la carte, les compagnons, le voyage aller et retour, la ville retrouvée à l'identique, « Continuer » à Port-Héron, les parties d'avant), `test_save`, `test_story`, `test_story_kevin`.
- B2 : film du voyage ; images de la carte et de Port-Héron.
- B3 (en ligne) : le PO, au téléphone : ouvrir la carte, partir à Port-Héron avec quelques habitants, fermer le jeu, « Continuer », revenir.

## Mode Histoire : chapitre 2, quêtes 3 et 4 (#269, 23/12)

- A : `test_story_digue` (la digue d'un tap, le chantier jusqu'au bout, l'îlot, les archers, les barques, Kevin au mur, Corentin oublié, la bannière, reprise et quête passée), `test_story_kevin`, `test_story`, `test_world` (une partie d'avant reprend à la quête 3).
- B2 : film des deux quêtes, au temps de lecture réel.
- B3 (en ligne) : le PO, au téléphone : poser la digue du doigt, poster les archers, mener le navire de guerre.

## Mode Histoire : chapitre 2, quêtes 5 à 8 (#269, 23/12)

- A : `test_story_fumee` (les quatre quêtes de bout en bout, avec les voyages vers l'îlot et retour, puis une visite de l'îlot vide), `test_story_passer` (chaque quête passée sans y toucher ; reprises sur l'îlot et la nuit du pillage), `test_story_digue`, `test_story_kevin`, `test_story`, `test_world`.
- B2 : film des quatre quêtes, au temps de lecture réel.
- B3 (en ligne) : le PO, au téléphone : soutenir Corentin jusqu'à l'hôpital, embarquer l'armée, abattre les tentes, éteindre les trois feux, trouver la cabane.

## Mode Histoire : les niveaux d'Ewen (décisions 114 et 116, 23/12)

- A : `test_story` (niveau 1 au début, 2 après l'entraînement, 3 avant l'assaut, la fiche, la notification, une partie d'avant ramenée au niveau de sa quête), `test_story_kevin`, `test_story_digue`, `test_story_fumee`, `test_story_passer`, `test_world`, `test_save`.
- B3 (en ligne) : le PO, au téléphone : l'assaut paraît-il plus tendu, sans être plus long ?

## Mode Histoire : chapitre 2, quêtes 9 à 11 (#269, 23/12)

- A : `test_story_duel`, `test_story_vague`, `test_story_depart` (une quête chacun, de bout en bout, à 12, 20 et 60 images par seconde), `test_story_sauter` (quêtes passées ; reprises à bord, au chantier et sur le quai), `test_story_quitter` (l'histoire quittée, la mer au loin), puis `test_story_fumee`, `test_story_passer`, `test_story_digue`, `test_story_kevin`, `test_story`, et les tests des tsunamis, digues et bateaux.
- B2 : film des trois quêtes, au temps de lecture réel.
- B3 (en ligne) : le PO, au téléphone : mener le navire de guerre, le duel, la digue en rond avant la vague, l'échange au marché, le départ.

## Sprint pilote (#207 #285 #286, 24/12)

- A : `test_place_buttons`, `test_silt`, `test_shells`, puis `test_construction`, `test_fold_panels`, `test_tsunami`, `test_farm`, `test_save`, `test_encyclopedia`, `test_narrator`.
- B1 (#207) : au doigt, « Construire », une maison, un tap sur l'herbe : « ✓ Poser » en vert et « ✕ Annuler » en rouge, en bas au centre ; ni la barre d'aide, ni la mini-carte, ni le narrateur ne les couvrent ; un tap sur un arbre ou un bâtiment : « Poser » devient gris et ne pose rien.
- B2 (#285, #286) : le tsunami, étapes B5 bis et B5 ter de [sa section](#le-tsunami-et-la-digue-76-décision-89).
- B3 (en ligne) : le PO, sur son téléphone : la taille des deux boutons, les coquillages et les poissons qu'on distingue du premier coup d'œil.

## Sprint 24 : défendre et prévoir (#193 #78 #48, 25/12)

- A : `test_palisade`, `test_observatory`, `test_loaded_walk`, puis `test_dike`, `test_enemy_camp`, `test_construction`, `test_research`, `test_apocalypses`, `test_witch`, `test_villager_art`, `test_save`, `test_encyclopedia`, `test_narrator`.
- B1 (#193) : « Construire », Palissade, glisser la souris : la ligne de fantômes suit, l'aide dit le nombre et le prix ; au relâchement, les chantiers se posent et les bâtisseurs se répartissent. Une porte posée sur un tronçon le remplace, s'ouvre devant un villageois et se referme derrière lui. Le menu « Construire » défile à la molette.
- B2 (#78) : l'Astronomie découverte, bâtir l'observatoire, y envoyer un villageois (refus expliqué) puis un artisan (il entre). À l'annonce : le toast avec la force et le délai, le cercle en tirets sur la carte et la mini-carte, la fiche qui dit la même chose.
- B3 (#48) : envoyer un villageois au bois, puis à l'or : au retour, ses jambes bougent et sa charge se voit, quelle que soit la direction.
- B4 (en ligne) : le PO, sur ordinateur et sur son téléphone : tracer une palissade au doigt (un tap au départ, un tap plus loin), faire défiler le menu « Construire », lire la zone annoncée.

## Sprint 25 : ranger et commercer (#91 #87 #59, 25/12)

- A : batterie complète (881 dessins déplacés : tout le jeu est concerné), dont `test_art_paths`, `test_currency`, `test_ambient_sound`.
- B1 (#91) : dans le navigateur, lancer une partie de Survie et le mode Histoire : aucun dessin ne manque (ni bloc de couleur, ni erreur de chargement dans la console).
- B2 (#87) : la Monnaie découverte, fiche du marché : frapper des pièces, le trésor paraît dans le bandeau. Une minute après, le marchand et son âne viennent du bord de la carte ; acheter, vendre, le voir repartir.
- B3 (#59) : le son sort dans le navigateur ; menu de la partie, « Nature » coupée puis forte.
- B4 (en ligne) : le PO, à l'oreille : les oiseaux au matin, les grillons à la nuit, la pluie et le vent ; dire s'ils sont trop forts ou trop présents.

## Sprint 26 : prix et impôts (#87, 26/12)

- A : batterie complète, dont `test_market`, `test_crash`, `test_taxes`, `test_treasury_bar`, `test_currency`, `test_save`, `test_mood_effects`, `test_encyclopedia`.
- B1 : bâtir un marché, ouvrir sa fiche : le cours des quatre ressources. Acheter de l'or : l'or monte, ce qu'on donne baisse, les prix des deux boutons changent.
- B2 : quitter puis « Continuer » : le cours reprend où il en était. Reprendre une partie du sprint 25 : elle se charge.
- B3 : la Monnaie découverte, monter les impôts à 30 % : les habitants s'en plaignent, le visage du bandeau change ; les baisser : l'humeur remonte peu à peu.
- B4 (en ligne) : le PO, au téléphone : lire la courbe et la flèche, toucher « − » et « + ».
- B5 : en Difficile, un marché ouvert, laisser une vague faire des dégâts : la fiche passe à « Marché : krach ! », l'or et la nourriture montent, le bois et la pierre baissent ; la vague repoussée, les prix reviennent en quelques minutes.
- C (simulation) : `python3 -B tools/balance/market.py`, puis lire `tools/balance/resultats/marche.md`.

## Les poissons en pixel art (25/12)
- A : `test_fishing` (dessins, directions).
- B1 : quête « Partir en mer », zoom au plus près : les poissons du banc ont une tête, des nageoires et une queue qui bat, et regardent où ils nagent ; celui qui saute et celui de la ligne sont argentés.
- B2 : les ronds dans l'eau et le sillage d'une barque sont en gros pixels, comme les reflets de l'eau, et se défont sans devenir transparents ; l'écume ne tremble pas quand la barque avance.

## La chasse aux courbes lisses (25/12)
- A : `test_pixels`.
- B1 : zoom au plus près sur un pêcheur : le fil est en escalier, d'un pixel de large.
- B2 : mode Cataclysme, chaque catastrophe à la force 5 : failles, eau qui y entre, tornade, météorites et cratères sont en gros pixels ; pas de saccade quand la faille s'ouvre.
- B3 : vue de loin : médaillons ronds, bord de la couleur du camp bien visible. Les trois visages d'humeur se distinguent.

## Mode Histoire : la bannière sous un buisson (24/12)

- A : `test_story_banniere` (un buisson plein, un buisson cueilli, une maison sur la bannière : Ewen y va et la quête avance), puis tous les `test_story_*`.
- B3 (en ligne) : le PO, au téléphone : reprendre sa partie à « Six voiles grises » et toucher la bannière.

## Mode Histoire : le cadre de la quête, plus petit (25/12)

- A : `test_story_bandeau` (taille du cadre sur trois quêtes et avec la plus longue consigne, blason inchangé, boutons, « ⋯ », notifications dessous).
- B3 (en ligne) : le PO, au téléphone : lire la consigne, toucher chaque bouton, ouvrir « ⋯ ».

## Les démarches et l'entraînement (25/12)

- A : `test_gaits` (dessins, choix de la démarche, séance), `test_loaded_walk`, `test_training`.
- B1 : envoyer un groupe au loin : il court, puis marche en arrivant ; l'envoyer tout près : il marche. Le chevalier galope.
- B2 : attaquer un pillard ou un sanglier : l'arme brandie, la poussière et les traits de vitesse jusqu'au contact, puis les coups habituels.
- B3 : « S'entraîner » sur plusieurs métiers à la fois : ils font les mêmes exercices ensemble, l'outil posé.
- B4 : un villageois chargé garde sa charge en main quand on l'envoie au loin.

## L'intellectuel (25/12)

- A : `test_scholar`, puis `test_gaits`, `test_loaded_walk`, `test_far_view`, `test_binoculars`.
- B1 : mettre `chance_intellectuel = 1.0` dans `resources/classes.cfg`, produire un villageois : le toast, le narrateur et son portrait l'annoncent.
- B2 : l'envoyer sur un chantier, un ennemi, une forge : il refuse d'un mot et ne bouge pas. À la bibliothèque et à l'observatoire : il y entre.
- B3 : même réglage, produire un soldat : c'est aussi un intellectuel. Le laisser une minute sans rien faire : il s'éloigne, le dit, et sa fiche montre un moral plus bas. L'envoyer à la bibliothèque : une recherche finit en quelques secondes.

## Sprint 27 : documentation (#307 à #313, 26/12)
- A : `python3 -B tools/docs/check_docs.py` sans erreur ; `test_encyclopedia`, `test_narrator`.
- B1 : dans le jeu, ouvrir l'encyclopédie et lire « La sauvegarde », « La recherche », « Les grottes » et « Le climat et les saisons » : aucun nombre manquant, chaque lien mène à son article.
- B2 : sur GitHub, ouvrir `docs/14-architecture.md` : les quatre schémas s'affichent.

## Relancer
```
godot --headless --export-release "Web" build/web/index.html     # export (puis git clean -f -- '*.import')
python3 tests/acceptation/serveur.py build/web &                 # http://127.0.0.1:8060
node tests/acceptation/pilote_chrome.js &                        # Chromium 1280×720, pilotable sur :9300
curl -s localhost:9300 -d '[["click",640,422],["wait",3000],["shot","/tmp/a.png"]]'
# ["reload"] recharge la page en gardant la sauvegarde du navigateur (#152)
# ["viewport",2560,1440] change la taille de la fenêtre (écran 2K)
```
Niveau A : `godot --headless res://tests/run_tests.tscn -- --only=NOM`.

## Hors périmètre
Mobile/tactile, performances fines, usure sur 30 minutes de jeu (vérifiée par la fiche et F4),
casernes et écuries en pierre (même code que le bois, vérifiées par le menu et l'encyclopédie),
progression des soldats par la pratique (#64, couverte par `test_age`).
Sprint 12 : les climats autres que le tempéré (« bientôt »), le son (#59, en jeu depuis le 19/12 : voir sa section).
Musique et bruitages : la qualité du son, à juger à l'oreille par le PO (la recette ne fait que mesurer qu'il sort).
Sprint 13 : grève, départ et contagion (couverts par les tests automatiques : il faut des dizaines de minutes de mécontentement pour les voir en jeu), arrivées d'animaux (aléatoires, la nuit).
Sprint 15 : la fluidité réelle (le rendu logiciel de la recette ne la mesure pas : à vérifier sur un vrai navigateur).
Sprint 16 : une partie de Survie jouée en entier jusqu'à la victoire (30 minutes ; couverte par `test_waves`).
Sprint 17 : le tutoriel au doigt (consignes et flèches vérifiées par `test_tutorial`, V1 sur ordinateur, téléphone en bêta).
