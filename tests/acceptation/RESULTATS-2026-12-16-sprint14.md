# Résultats des tests d'acceptation — sprint 14 « À l'échelle » — 16 décembre 2026

Version testée : branche `claude/project-thread-84f7zb`, export Web Godot 4.3, Chromium desktop
1280 × 720 (rendu WebGL logiciel), souris et clavier, piloté par `tests/acceptation/pilote_chrome.js`.
Chargement en moins de 10 s, aucune erreur dans la console (seulement les avertissements de
performance du rendu logiciel). Trois parties jouées, du printemps de l'an 1 à l'hiver (mois 11),
en avançant le temps avec F8. Captures dans `/home/user/rec14/`.
Chaque défaut trouvé a été corrigé pendant la recette, le jeu réexporté et le point revu
(voir « Défauts trouvés et corrigés »).

## Niveau A — tests automatiques : 1 128 / 1 128 ✅

Passe complète sur la version finale : **48 fichiers, 1 128 vérifications, 0 échec**, en passe
normale comme en passe lente (`--max-fps 20`). Trois vérifications ajoutées pendant la recette
(vue de loin un cran après le départ, ligne d'aide longue et courte). Fichiers du sprint :

| Fichier | Vérifications |
|---|---|
| scale (#124 #125 #127 #129) | ✅ |
| trees (#126 #136) | 30 / 30 ✅ |
| far_view (#128) | 15 / 15 ✅ (dont la nouvelle : pas de pastilles un cran après le départ) |
| town_center_depth, game_start | ✅ |
| notifications | 25 / 25 ✅ (dont les deux nouvelles sur la ligne d'aide) |
| encyclopedia | 28 / 28 ✅ |
| narrator | 26 / 26 ✅ |

## Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| B1 Départ (#124 #125) | Après correction (point 1), la partie démarre au zoom 0,5 : Town Center entier, les trois villageois, les buissons de baies, l'or, la pierre, un saule pleureur et un pin parasol autour (`19-depart.png`). Aucune ressource sous l'interface ni collée au Town Center. | ✅ |
| B2 Arbres (#126 #136) | Chênes de trois tailles, sapins, bouleaux, pin parasol et saules en bosquets (`04-dezoom.png`, `23-bouleaux.png`). Trois villageois sur un jeune bouleau : il est coupé en une vingtaine de secondes, il reste une souche, narrateur « Cet arbre est entièrement coupé : il n'en reste qu'une souche… à 12 m au plus » avec « 12 m » sur la même ligne (`25-coupe-bouleau.png`). Un chêne adulte coupé dans la première partie : toasts « +bois », souche (`09-coupe.png`). | ✅ |
| B3 Proportions (#127) | Villageois petits à côté d'un chêne adulte ; cerfs, lapins, sangliers à leur taille ; rochers d'or et carrières bien visibles (`29-un-cran.png`, `31-transparence.png`). Chevalier non produit pendant la recette. | ✅ |
| B4 Caméra (#128) | Molette de 0,2 à 2,5. De loin : pastilles bleues pour les villageois, rouges pour les sangliers, brunes pour le gibier, icônes sur l'or, la pierre et les baies (`21-loin.png`). Après correction (point 4), un cran plus loin que le départ montre encore les personnages dessinés (`29-un-cran.png`). La transparence d'un arbre ou du Town Center devant un villageois n'a pas été provoquée en jeu (voir « Non vérifié »). | ✅ |
| B5 Saisons | F8 jusqu'au mois 8 : chênes roux, bouleaux jaunes (`27-automne2.png`). Mois 11 : chênes et bouleaux nus, sapin toujours vert, narrateur « L'hiver arrive… 10 % de leur force » sans coupure (`28-hiver.png`). | ✅ |
| B6 Encyclopédie et aide (#129) | « L'échelle du monde » : carrés de 3 m, carte de 96 × 96 m, 4 m/s, vue à 12 m (`17-echelle.png`). « Le bois » : trois tailles (7, 14 et 20 m ; 50, 100 et 200 bois), cinq espèces avec leurs images (`14-bois.png`, `15-bois-especes.png`). « Les commandes » : la vue de loin. Narrateur des sangliers : « jusqu'à 9 m… à plus de 18 m de l'arbre » (`31-transparence.png`). Après correction (point 5), la ligne d'aide de deux villageois passe à la ligne (`30-aide.png`). | ✅ |

## Défauts trouvés et corrigés pendant la recette

1. **Town Center plein écran au départ.** Avec ses vraies dimensions (18 m), le Town Center
   remplissait l'écran au zoom 1 (`02-partie.png`). La partie démarre maintenant au zoom 0,5
   (`START_ZOOM` dans `game.gd`) ; le placement des ressources hors de l'interface en tient
   compte. Les tests gardent le zoom 1.
2. **« : » seul en début de ligne dans le narrateur.** « Un sanglier est solide » puis « : n'y
   allez… » à la ligne suivante : le narrateur et la chronique ne passaient pas par les espaces
   insécables de l'encyclopédie. C'est fait.
3. **Unités coupées de leur nombre.** « 12 » en fin de ligne et « m » au début de la suivante.
   Un nombre et son unité (m, m/s, %) sont maintenant liés par l'espace insécable du jeu.
4. **Vue de loin trop tôt.** Elle s'affichait sous le zoom 0,45 : un seul cran de molette depuis
   le départ (0,5) remplaçait déjà les villageois par des pastilles, alors qu'ils mesurent encore
   20 px. Seuil abaissé à 0,3.
5. **Ligne d'aide hors de l'écran.** Avec plusieurs villageois sélectionnés, la ligne sortait à
   droite (« Clic dans le vide : désélecti… »). Trop longue, elle passe maintenant à la ligne et
   son cadre prend toute la largeur.

## Reste à savoir

- La carte de 96 m est petite pour les nouvelles proportions : au zoom le plus éloigné, la
  caméra montre beaucoup de vide autour (`22-sud.png`). C'est l'objet de la grande carte du
  sprint 15.
- Un chêne de meute ressemble à n'importe quel autre arbre : envoyer des villageois le couper
  déclenche la charge (vu dans la troisième partie, une villageoise tuée). Le narrateur
  l'explique ensuite, mais rien ne prévient avant.
- Le menu « Construire » sur deux colonnes passe sous l'encadré du narrateur quand celui-ci est
  ouvert (`31-transparence.png`).

## Non vérifié en jeu

Transparence d'un arbre ou du Town Center devant un villageois : pas obtenue pendant la partie
(les villageois envoyés derrière un chêne sont tombés sur une meute), couverte par
`test_far_view`. Chute d'un sapin et chevalier : couverts par `test_trees` et `test_scale`.

## Valeurs 🟡 à valider par le PO

- Zoom de départ 0,5 ; vue de loin sous 0,3 ; zoom de 0,2 à 2,5, ×1,15 par cran.
- Arbres : jeune 7 m / 50 bois, adulte 14 m / 100 bois, grand 20 m / 200 bois ; part des
  espèces : chêne 30 %, sapin 25 %, bouleau 20 %, pin parasol 15 %, saule pleureur 10 %.
- Distances : alerte d'une meute 9 m, poursuite jusqu'à 18 m ; gibier qui fuit à 6 m ; abri à 9 m.
