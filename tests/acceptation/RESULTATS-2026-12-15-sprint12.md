# Résultats des tests d'acceptation — sprint 12 « Monde vivant » — 15 décembre 2026

Version testée : branche `claude/project-thread-fyyh8x` au commit d578a9d (#57 #51 #58 #72 #97),
export Web Godot 4.3 (modèles d'export `web_nothreads` installés pour l'occasion, absents de la
machine), Chromium desktop 1280 × 720 (rendu WebGL logiciel), souris et clavier.
Chargement : < 10 s, aucune erreur dans la console (seulement les avertissements WebGL
« GPU stall due to ReadPixels » du rendu logiciel).
Une seule partie jouée de bout en bout (≈ 35 minutes réelles), du printemps de l'an 1 à l'hiver
(mois 12), en vitesse Normale puis Rapide. Le jeu continue de tourner entre deux commandes du
pilote : les durées sont approximatives. Captures dans `/tmp/rec12/`.

Images par seconde (F9) : **28** au départ (`04-depart.png`), **21-22** après ≈ 10 minutes
(`44-or-a.png`, `45-allers-retours-1.png`), puis **13 à 24** selon le temps qu'il fait (13 sous la
canicule, 15-19 sous la pluie et le brouillard, 20-24 par beau temps) ; 31 quand la caméra montre
surtout le vide hors carte. Rendu logiciel : ces valeurs ne disent rien d'une vraie carte graphique.

## Niveau A — tests automatiques : 215 / 216 ⚠️

| Fichier | Vérifications |
|---|---|
| clock | 35 / 35 ✅ |
| living_world | 34 / 34 ✅ |
| weather | 34 / 34 ✅ |
| climate | 42 / 42 ✅ |
| trails | 18 / 19 ❌ (4 lancements : 1, 2, 1, 1 échecs) |
| encyclopedia | 26 / 26 ✅ |
| narrator | 26 / 26 ✅ |

`test_trails` échoue à chaque lancement sur « l'image de l'usure garde l'état de la tuile », et
une fois sur quatre aussi sur « rester sur place ne compte pas de passage ». Le premier échec
vient de l'environnement de test : en `--headless`, `ImageTexture.get_image()` rend l'image de
départ et non celle passée à `update()` (vérifié par un petit script à part : pixel lu 0, pixel
écrit 0,333). Le jeu lui-même dessine bien les sentiers (voir B5). Le second échec est
intermittent (un autre personnage passe sans doute sur la tuile pendant l'attente).

## Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| Préparation | Écran titre : Jouer, Encyclopédie, Réglages. Réglages : ligne « Climat » réglée sur « Tempéré » ; la liste montre « Tempéré » puis, grisés, « Méditerranéen (bientôt) », « Tropical (bientôt) », « Désertique (bientôt) », « Nordique (bientôt) » ; texte « Un seul climat par carte… Les autres climats arrivent bientôt. » (`02-reglages.png`, `03-climat-liste.png`). Partie lancée, carte et Town Center visibles. | ✅ |
| B1 Horloge, nuit, menu (#57) | Horloge en haut à droite sous les boutons : demi-cadran avec le soleil, « Printemps · Mois 1 · An 1 », icône du temps. Au survol : « Jour 1 du mois · 22 h 00 » (`05-survol-horloge.png`). F6 → crépuscule orangé, puis toast « La nuit tombe » avec la lune sur le cadran (`07-crepuscule.png`, `08-nuit-toast.png`) : lumière bleutée, carte lisible, fenêtres du Town Center éclairées, petites lucioles jaunes près des souches, anneaux de sélection jaunes bien visibles la nuit (`45-allers-retours-1.png`). Bulle de froid loin du village : « Brieuc — J'ai les doigts gelés ! » (`69-neige-debut.png`). Menu : « Vitesse de jeu » Lente / Normale / Rapide avec « Un mois dure 1 heure (lente), 30 minutes (normale) ou 15 minutes (rapide) », « Ambiance » (interrupteur), « Intensité » Discrète / Moyenne / Forte, « Reprendre », « Quitter la partie » (`12-menu.png`, `13-menu-vitesse.png`). Vitesse mesurée au survol de l'horloge : en Normale 22 h 00 → 22 h 53 en 22 s ; en Rapide 23 h 29 → 1 h 16 en 23 s, soit deux fois plus vite, et les villageois marchent plus vite. | ✅ |
| B2 Monde vivant (#51) | Vu : ombres de nuages qui glissent et petits nuages, fumée du Town Center, oiseau posé au sommet d'un arbre (`56-arbre-roux-b.png`, arbre nu de `59-hiver-mois11.png`), scintillement de l'or, cerfs et lapins qui fuient l'approche d'un villageois avec un « ! » (`81-cerf.png`). Ambiance coupée : plus aucune ombre ni nuage, décor immobile (`38-ambiance-off-a/b.png`) ; Intensité Forte remise ensuite. **Chasse : trois essais sur un cerf (un villageois, puis six), les chasseurs le suivent quelques pas, le cerf s'enfuit et ils s'arrêtent ; jamais de carcasse** (`79-chasse-*.png`, `80-chasse-*.png`, `82-chasse-groupe-*.png`, `83-chasse-3*.png`). | ❌ voir point 1 |
| B3 Météo (#58) | F7 fait défiler les temps, chacun avec son toast et son icône près de l'horloge : « Le vent se lève », « Le brouillard tombe », « Il pleut », « L'orage éclate », « Il neige », « La canicule s'installe », « Le soleil revient », « Le ciel se couvre » (`64-f7-1.png`, `65-f7-2.png`). Pluie : gouttes, sol plus sombre, flaques bleues. Orage : l'écran blanchit (`66-eclair.png`), toast « La foudre frappe un arbre », puis plus tard « La foudre frappe le Town Center » (alerte rouge ; Town Center à 49 % d'entretien, 520/600 PV, `75-tc-foudre.png`). Neige : flocons, sol blanc après ≈ 100 s, touffes cachées (`70-neige-100s.png`). Canicule : herbe jaunie sur toute la carte (`68-canicule.png`). Brouillard la nuit : voile gris correct (`63-brouillard.png`). Narrateur la première fois, lu dans le cadre et la chronique : orage, neige, canicule, vent, nuageux, soleil, foudre. Toasts et cadres du narrateur restent au-dessus des effets. **Mais le brouillard de jour sur un sol enneigé devient un bruit arc-en-ciel** (`71-brouillard-jour.png`). | ⚠️ voir points 2 et 3 |
| B4 Saisons (#72) | F8 : « Printemps · Mois 2 », « Mois 3 », puis toast « L'été arrive », « Été · Mois 4 · An 1 », narrateur « L'été arrive : les nuits sont douces, plus personne n'a froid. Gare aux orages et à la canicule, plus fréquents en cette saison. » (`49-f8-2-ete.png`) ; herbe un peu jaunie. « L'automne arrive » + narrateur « … les feuilles roussissent et tombent, les papillons et les lucioles s'en vont… » (`52-automne.png`) ; les arbres roussissent un par un (un seul roux après ≈ 20 s, `54-automne-plus-tard.png`), tous roux au mois 8 (`55-automne-mois8.png`, `56-arbre-roux-a.png`). « L'hiver arrive » + narrateur « … il fait froid même le jour… Les arbres sont nus, et la neige peut tomber. » (`57-hiver.png`) ; arbres encore roux au mois 10, tous nus au mois 11 (`59-hiver-mois11.png`, `60-vue-hiver.png`), herbe terne. Un arbre nu coupé jusqu'au bout par sept villageois : souche normale, 92 → 142 bois (`62-coupe-nu-*.png`). « Le printemps revient » et l'An 2 : non atteints (partie arrêtée au mois 12). | ⚠️ voir point 6 |
| B5 Sentiers (#97) | Vitesse Rapide, sept villageois envoyés en allers-retours entre le Town Center et une zone à ≈ 6 tuiles à l'ouest (≈ 35 allers-retours, 5-6 minutes réelles). Après ≈ 2 minutes, rien de visible (`45-allers-retours-1.png`, de nuit sous la pluie) ; après ≈ 5 minutes, une bande de terre brune bien nette relie le Town Center au groupe, bords irréguliers, aucune forme de tuile (`47-allers-retours-2.png`). Plus aucun passage ensuite : F8 → la bande pâlit, F8 encore → elle n'est plus qu'une trace claire et morcelée (`50-sentier-comparaison.png`). Narrateur « Un sentier se dessine » : pas vu (voir « Non vérifié »). | ✅ |
| B6 Encyclopédie | Thème « Le monde » : « Le calendrier et la vitesse » (titre coupé dans le sommaire), « Le jour et la nuit », « Le climat et les saisons », « La météo », « Le monde vivant », « Les sentiers » (`87-encyclo-monde.png`). Dans « Les animaux » : « Lapins et cerfs : la chasse » (et non « La chasse »). Chiffres cohérents avec le jeu : 3 journées par mois, 10 min la journée, 60 / 30 / 15 min le mois ; nuit « 3,3 minutes » ; froid 10 %, abri 3 tuiles ; transition 30 s, brouillard 40 %, pluie 10 % / 10 %, orage ×1,5 ; seuils 30 / 100 / 250 ; 4 lapins et 3 cerfs, alerte 2 tuiles, lapin 130 px/s, cerf 140 px/s, fuite 3 tuiles, calme 6 s, 25 et 80 de nourriture (`88-encyclo-chasse.png`). | ✅ voir point 5 |

## Points relevés (du plus gênant au moins gênant)

1. **La chasse au cerf échoue.** Trois ordres de chasse (clic droit sur un cerf) avec un
   villageois puis avec six : les chasseurs font quelques pas, le cerf fuit (« ! ») à 140 px/s,
   plus vite qu'eux (113-121 px/s), et ils abandonnent dès qu'il sort de leur portée de poursuite ;
   ils restent plantés là, le cerf se remet à brouter plus loin. Jamais de carcasse, jamais de
   nourriture. L'encyclopédie promet pourtant « Un chasseur finit donc par les rattraper ».
   Le test automatique (`test_living_world`) lance la chasse sur un lapin à 150 px et en
   accéléré ; en jeu, l'ordre est donné de plus loin et l'abandon arrive avant le premier coup.
   Attendu : le chasseur continue jusqu'à l'animal arrêté. Le lapin n'a pas été essayé (les deux
   proches broutaient au pied d'une meute de sangliers).
2. **Brouillard de jour sur la neige : bruit arc-en-ciel.** Après la neige (sol blanc), F7 →
   « Le brouillard tombe » en plein jour : tout l'écran se couvre d'un bruit pastel rose, vert et
   bleu ; les personnages ne se lisent presque plus (`71-brouillard-jour.png`). De nuit sur l'herbe,
   le même brouillard est un voile gris correct (`63-brouillard.png`). Le bruit coloré semble être la
   texture `ground_noise.png` (en couleurs) utilisée pour le voile. À regarder.
3. **Foudre très fréquente lors du premier orage.** Pendant le premier orage (mois 11), la
   chronique compte six « La foudre frappe un arbre ! » entre 12 h 46 et 20 h 34, dont cinq espacés
   de 26 à 57 minutes de jeu (≈ 11 à 24 s de jeu), alors que le réglage dit un éclair toutes les 6 à
   14 s et une frappe une fois sur dix ; le toast affichait « ×4 » une vingtaine de secondes après
   le début. Pendant un second orage observé ≈ 2 minutes de jeu (mois 12) : aucune frappe, ce qui
   est conforme. Non reproduit : à surveiller.
4. **`test_trails` rouge au niveau A** : un échec systématique propre au mode `--headless` (lecture
   de l'image d'une `ImageTexture`) et un échec intermittent. Le jeu marche, mais la suite de tests
   n'est pas verte.
5. Encyclopédie, détails : titres coupés par la barre de défilement dans le sommaire (« Le
   calendrier et la vitesse », « Lapins et cerfs : la chasse ») ; la molette fait défiler le
   sommaire et les articles très lentement (il faut tirer la barre) ; « 3,3 minutes » au lieu de
   « 3 min 20 s » ; dans « Le calendrier », le « » » de « (« Mois 3 · An 1 ») » passe seul en début
   de ligne ; « Les sentiers » est le seul article du thème sans image.
6. Les petits nuages du ciel passent derrière le texte du bandeau du haut (ressources, date) : le
   texte reste au-dessus et lisible, mais on voit le nuage traverser l'interface (`47-allers-retours-2.png`).

## Non vérifié en jeu
- « Le printemps revient » et le passage à l'An 2 : partie arrêtée en hiver, mois 12.
- Narrateur « Un sentier se dessine » : le sentier est apparu pendant les allers-retours, mais le
  cadre n'a pas été vu sur les captures et la recherche dans la chronique n'a pas abouti.
- Narrateur de la pluie et de la nuit : toasts vus, texte du narrateur non relu.
- Vols d'oiseaux avec leur ombre, oiseaux qui s'envolent à l'approche, papillons, poussière sous les
  pas, copeaux à la hache, feuilles qui tombent, herbe et arbres au vent, air qui ondule sous la
  canicule : mouvements trop fins ou trop brefs pour des captures prises toutes les quelques secondes
  en rendu logiciel. L'intensité Forte (« plus d'oiseaux ») n'a pas pu être comparée.
- Chasse d'un lapin, carcasse et viande rapportée au Town Center : la chasse n'a jamais abouti (point 1).
- Effets en jeu de la météo (−10 % de vitesse sous la pluie, −20 % sous la neige, usure) et du
  froid (−10 % de force) : vus seulement dans les textes et les tests automatiques.
- Valeur F9 « après 10 minutes » exactement : relevée à ≈ 8 et ≈ 13 minutes.

## Corrections faites après la recette (commit suivant)
1. Chasse : un humain envoyé sur un lapin ou un cerf ne l'abandonne plus quand il s'éloigne ; il le suit jusqu'à ce qu'il s'arrête pour brouter. Nouveau test : un cerf visé à 4 tuiles est abattu (`test_living_world`).
2. Brouillard : le voile ne garde que l'intensité du bruit, en blanc ; plus de taches colorées.
3. Foudre : au plus une frappe par minute de jeu (`ecart_min` dans `meteo.cfg`, 🟡).
4. `test_trails` : lecture de l'image de l'usure dans le compteur lui-même, et passage « sur place » vérifié sur un compteur à part ; `test_living_world` vérifie la distance au village à l'apparition des animaux.
5. Encyclopédie : durée de la nuit « 3 min 20 s », guillemets insécables (plus de « » » seul en début de ligne), image pour « Les sentiers ».

Restent : la barre de défilement du sommaire et la molette lente (déjà relevées au sprint 11), les nuages qui passent sous le bandeau (voulu : le décor reste sous l'interface).
