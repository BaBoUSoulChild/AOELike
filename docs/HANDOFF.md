# Passation du projet AOELike

À lire en premier pour reprendre le développement : où en est le projet, ce qu'il faut savoir avant de toucher au code, et comment on travaille. Ce qui a été livré sprint par sprint est dans le [journal](journal/README.md) ; la référence du jeu, dans les [pages numérotées](README.md) ; l'organisation du code, dans [l'architecture](14-architecture.md).

## 1. Le projet en bref
- RTS isométrique dans l'esprit d'Age of Empires II, en **Godot 4.3** (GDScript, rendu GL Compatibility), jouable dans le navigateur.
- Chaque fusion sur `main` déploie le jeu sur GitHub Pages.
- Le **PO** est un ancien BA/PM, pas développeur. Il parle **français** : toutes les réponses, la doc, les textes du jeu et les messages de commit sont en français.
- Claude fait tout le développement. Le PO relit, teste le jeu déployé et décide.
- Cadre : Moyen Âge, civilisation **bretonne** d'abord (prénoms bretons), Vikings et Japon féodal plus tard (#91).

## 2. Où en est le projet
État au 26 décembre 2026.

- **En ligne** : les sprints 5 à 26. Cinq modes de jeu : Histoire (deux chapitres, 21 quêtes, trois lieux), Survie, Conquête, Village paisible et Cataclysme, plus le tutoriel.
- **Dernier sprint** : le [sprint 27](journal/sprint-27.md), la documentation (#313), après le [sprint 26](journal/sprints-24-a-26.md#sprint-26--prix-et-impôts-314-2612), le cours des ressources et les impôts (#87).
- **La suite n'est pas choisie.** Les chantiers prêts ou presque :

| Ticket | Sujet | Ce qui le retient |
|---|---|---|
| #278, #276 | Histoire, chapitre 3, et la première ruine | la relecture du scénario par le PO |
| #255 | Histoire, quêtes en plus | l'avis du PO après avoir rejoué |
| #87 | Attaque et escorte du marchand, autres villages, grands projets | rien |
| #91 | Le socle des civilisations, puis les Vikings | rien |
| #59 | Les voix, la musique des autres apocalypses, les bruits manquants | rien |
| #81, #93 | La vraie IA ennemie, puis des camps symétriques | gros chantier, à découper |
| #273, #94 | Rivière, gués et ponts ; zones de stockage | reportés |
| #284 | Le wording et ses visuels | le brainstorming du PO |

- **À essayer par le PO** : une Conquête entière, le krach du marché, une partie en ligne sur téléphone (fluidité, boutons « Poser » et « Annuler », #287).

## 3. Décisions du PO à retenir
Toutes les décisions, numérotées et datées, sont dans le [registre](11-points-a-clarifier.md). Les plus structurantes :
- Tous les humains savent tout faire ; les classes ne diffèrent que par leurs valeurs (`resources/classes.cfg`, ±10 % par individu).
- Un objet sans dessin s'affiche comme un rectangle (ou bloc) de la bonne couleur : le jeu n'attend pas les dessins.
- Toasts de 30 s ; instructions de souris séparées en bas d'écran.
- Chaque ticket de jeu apporte : textes du narrateur, répliques, article d'encyclopédie, docs passées en 🟢 (règle de fin de ticket).
- Réparation payante (moitié des matériaux, hors or), villageois très lent (0,5 PV/s), artisan 5 PV/s.
- Annuler un chantier rend la part restante ; les bâtisseurs gardent l'expérience.
- Dépôts : la Maison commune (`TownCenter` dans le code, décision 78) prend tout ; les camps de bûcheron (bois), de mineur (or, pierre, métal céleste) et le port de pêche (nourriture) prennent ce qu'ils acceptent quand ils sont plus près. Maison +5 places, plafond 50.
- Usure : bois −30 %, pierre −12 % par période de vie (30 minutes de jeu, soit 6 mois du calendrier rapide).
- Au doigt (20/12, décisions 87 et 88) : la fiche ouverte, un tap sur la carte la ferme seulement (sélection gardée) ; l'ordre donné, la sélection se vide et l'anneau s'efface (`Game.sheet_open`, `release_after_order`, `Unit.fade_order_ring`) ; la pose d'un chantier garde la sélection jusqu'à « ✓ Poser ».
- Entretien lancé depuis la fiche du bâtiment (« Entretenir (3 bois) ») ; le clic droit n'entretient plus un bâtiment intact ; sans matériaux, l'ordre est refusé tout de suite (16/12, #155, décisions 62 et 63).

### Questions en attente du PO
- La **licence** du dépôt : le code n'en a pas ; le PO réfléchit à l'avenir du dépôt (#317). Ne rien ajouter ni changer avant sa réponse.
- Les valeurs 🟡 à confirmer en jouant : la liste est dans le [registre](11-points-a-clarifier.md#questions-ouvertes).

## Points à surveiller
Ce qui reste vrai aujourd'hui et peut surprendre. Les points propres à un sprint sont dans son entrée du [journal](journal/README.md).

### Code et performances
- `scenes/game/game.gd` concentre presque toutes les règles de la partie (plus de 9 000 lignes) : voir [les points fragiles](14-architecture.md#148-les-points-fragiles) avant d'y ajouter quoi que ce soit.
- La fluidité (F9) a été mesurée à environ 50 images par seconde sur l'ordinateur du PO ; jamais sur téléphone. Leviers : carte de 128 × 128 (`resources/carte.cfg`), ambiance, carte de l'écran titre.
- Un dessin de ressource qui dépasserait son pied de plus de 700 pixels disparaîtrait au bord de l'écran (`OffscreenCuller.MARGIN`).
- Un nouveau bus de son se déclare dans `default_bus_layout.tres`, sinon il reste muet dans la version web.
- Neige : `Game.snow_level` est la source unique, lue par les toits (`Building.roof_snow`) et le décor. L'observatoire, la bibliothèque, la forge et le marché n'ont pas encore de neige sur le toit.

### Règles du jeu
- L'ennemi n'a ni économie, ni âge, ni équipement de forge, ni navire de guerre ; il ne vise pas encore la bibliothèque en priorité (#81).
- Un fort séisme ou une tornade de force 5 peut abattre la Maison commune mal entretenue, donc faire perdre la partie. La faille du séisme, elle, l'épargne.
- La sorcière n'existe que si les apocalypses sont activées ; pas dans le tutoriel ni en mode Cataclysme. Un habitant amadoué obéit encore aux ordres d'attaque.
- L'archer se paie sans or : si les armées d'archers dominent, monter le bois ou la cadence.
- La monnaie arrive tard : il faut la forge, donc du métal céleste.
- Sans or en réserve, l'or vaut 132 % au marché ; les impôts rapportent peu. Une valeur de `[cours]`, `[krach]`, `[impots]` ou `[marche]` se vérifie avec `python3 -B tools/balance/market.py`, qui refait `scripts/trade.gd` en Python : changer une règle dans l'un, c'est la changer dans l'autre.
- Le limon fertile s'use aussi en hiver, quand rien ne pousse.

### Dessins et interface
- Après avoir régénéré des dessins, lancer `godot --headless --path . --import` avant les tests et les captures, sinon le jeu garde les anciennes images.
- Après un redessin de bâtiment, relancer `tools/building_hit_shapes.py`. `Building.point_in_shape()` remplace `Geometry2D.is_point_in_polygon`, qui se trompait sur ces polygones.
- Les arbres et les icônes d'action se retouchent dans leurs scripts, pas dans l'atelier : le script écrase les retouches.
- L'atelier pixel art (artefact) est à republier après chaque lot de dessins ; l'hôpital, la hutte, l'abri et la bibliothèque n'y sont pas.
- Le Godot sans écran des tests ne sait pas survoler un élément d'interface : la molette de l'encyclopédie n'est vérifiée qu'en recette.
- La fiche du marché est haute quand le marchand est là : une ligne de plus demanderait une liste qui défile.

## 4. Conventions du projet

### Git et GitHub
- Branche de travail : celle que donne la session (chaque fil a la sienne, `claude/project-thread-…`). Ne pousser nulle part ailleurs sans accord.
- **Un commit par ticket**, message en français commençant par le numéro (`#53 Construction de bâtiments`).
- Fin de sprint : Claude ouvre **la PR du sprint** vers `main` ; **le PO fusionne** (déploiement), puis Claude repart de `main` pour le sprint suivant (la branche est remise sur `origin/main`).
- Pas de fusion ni d'approbation sans demande du PO. Commentaires GitHub rares.
- Pas d'identifiant de modèle dans les commits, PR ou fichiers.
- Accès GitHub : `gh api` REST seulement (pas de GraphQL ni `gh pr`/`gh issue`).

### Fin de sprint : la documentation
Règle du PO (instructions du projet, 17/12) : à la fin de chaque sprint, **avant d'ouvrir la PR du sprint**, faire le point sur la documentation et la mettre à jour pour refléter ce que le sprint a livré, dans **un commit dédié** inclus dans la PR (par exemple « Sprint 17 : documentation à jour »). À vérifier à chaque fois :
1. `docs/journal/` : **une entrée pour le sprint** (ce qui est livré, valeurs 🔵 / 🟡, points à surveiller, suite) et sa ligne dans les deux tableaux du [journal](journal/README.md). Cette passation, elle, ne grossit pas : on y met à jour l'état du jour, on ajoute un point à surveiller seulement s'il reste vrai après le sprint, et on retire ceux qui ne le sont plus.
2. `docs/README.md` : date de l'état, index des objets (statut 🟢 et sprint d'arrivée). Un script ou un fichier de réglages nouveau a sa ligne dans [l'architecture](14-architecture.md).
3. Les pages du jeu (`docs/01` à `docs/15`) : chaque ticket les met déjà à jour ; vérifier qu'il ne reste ni « à venir » pour ce qui est livré, ni ancien numéro de sprint (la feuille de route #50 fait foi).
4. `docs/11-points-a-clarifier.md` : décisions du PO du sprint dans le journal (numérotées à la suite), questions ouvertes, écarts connus.
5. L'encyclopédie du jeu (`resources/encyclopedie/`, `sommaire.cfg`) : un article par nouveauté, et les articles touchés relus (chiffres, commandes, liens).
6. La recette : `tests/acceptation/PLAN.md` (section du sprint : niveau A, scénarios B, hors périmètre) et le rapport `RESULTATS-<date>-sprint<N>.md`.
7. `README.md` : ce qu'on peut jouer, liens, façon de lancer les tests.
8. Contrôles : `python3 -B tools/docs/check_docs.py` sans erreur (liens, fichiers cités, prix, PV, fiches ; il tourne aussi à chaque PR), tests `encyclopedia` et `narrator` verts.

### Travail avec le PO
- Répondre en français, simplement ; expliquer chaque commande en une phrase claire.
- Travailler en autonomie, sans demander d'autorisation pour le développement courant.
- Ne pas modifier les réglages de Claude Code (dossier `.claude/`) sans son accord.

### Code
- GDScript typé, commentaires `##` en français qui expliquent la règle du jeu.
- Données modifiables par le PO dans `resources/*.cfg` (classes, bâtiments, récits).
- Iso : tuiles 128 × 64, `IsoUtils.tile_to_screen` / `screen_to_tile` ; fenêtre 960 × 540.
- Échelle (#124) : une tuile = 3 m, 30 pixels par mètre de haut ; distances et vitesses en mètres (`Echelle`, `Distances`), jamais en pixels dans les réglages.
- Dessins générés par des scripts Python dans `tools/pixel-art/` (lancer avec `python3 -B`, supprimer `__pycache__`). Nouveau style : dessins à leur taille d'affichage, montrés à l'échelle 1 ([direction artistique](12-direction-artistique.md)). Zones de clic : `python3 tools/hit_shapes.py`, recopier les constantes.
- Atelier pixel art : `python3 tools/pixel-editor/build.py`, puis republier l'artefact « Atelier pixel art — AOELike » depuis `tools/pixel-editor/index.html` (jamais d'édition directe de l'artefact).

### Tests
- `tests/run_tests.tscn` lance tous les `tests/test_*.gd` (une partie neuve par fichier). Aides : `check`, `frames`, `wait_until`, `shot`, `nearest_resource`.
- Lancer : `godot --headless res://tests/run_tests.tscn [-- --only=NOM]` ; passe lente avec `--max-fps 20` ; captures avec `xvfb-run … -- --shots=DOSSIER`.
- En parallèle (comme la CI) : `tests/run_parallel.sh [--max-fps 20]` (variables `GODOT`, `JOBS`) : un Godot par fichier, six à la fois, moins de 3 minutes par passe au lieu de 9.
- Les deux passes (normale et lente) doivent être à 100 % avant un commit de ticket.
- **Objet effacé** (25/12) : après `queue_free()`, oublier aussi la variable qui le nomme (`= null`), ou passer par `is_instance_valid`. Sinon, une boucle typée (`for e: Extra in [kevin, guide]`) ne donne qu'un message dans les tests, mais lit de la mémoire libérée dans la version en ligne : le jeu se fige net. C'est arrivé au début de la quête « Trois marées », quand le guide de Kevin montait à bord (`HeronLanding._forget`). `run_parallel.sh` échoue désormais si un journal contient « previously freed ». Pour vérifier comme en ligne : lancer le même test avec le modèle d'export `linux_release.x86_64 --headless --path .`.
- Dans un message de test formaté avec `%`, écrire `%%` pour un pourcentage.
- Vérifier aussi la présence des nouveaux fichiers dans l'export Web.
