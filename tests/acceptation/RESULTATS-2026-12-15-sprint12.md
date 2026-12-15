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

---

## Contre-recette — sprint 12 « Monde vivant » — 15 décembre 2026

Version testée : commit b03ab57 (corrections faites après la première recette, et nouveaux seuils
des sentiers décidés par le PO : herbe foulée à 10 passages, sentier à 33, terre battue à 83,
+10 % de vitesse sur sentier et terre battue).
Export Web Godot 4.3 (preset « Web »), servi par `serveur.py` (COOP/COEP) sur 8060, Chromium
piloté par `pilote_chrome.js` (1280 × 720, rendu WebGL logiciel SwiftShader), souris et clavier.
Chargement en moins de 30 s ; sur toute la séance, la console n'a montré que les avertissements
WebGL « GPU stall due to ReadPixels » du rendu logiciel, aucune erreur.
Une seule partie (≈ 20 minutes réelles), en vitesse Normale puis Rapide, du printemps de l'an 1
au printemps de l'an 2 (avec F7 et F8). Le jeu tourne entre deux commandes du pilote : les durées
sont approximatives. Captures dans `/tmp/rec12b/`.

Images par seconde (F9) : **31** au départ (`10-depart.png`) ; **17** après ≈ 10 minutes, de nuit
sous l'orage (`60-orage-debut.png`) ; 20 à 23 pendant les allers-retours (pluie), 15 sous le
brouillard sur la neige, 16-17 pendant les saisons, **21** à la fin (≈ 20 minutes,
`104-fin-fps.png`) ; 26 à 30 quand la caméra montre en partie le vide hors carte. Rendu logiciel :
ces valeurs ne disent rien d'une vraie carte graphique.

### Niveau A — tests automatiques : 255 / 255 ✅

| Fichier | Vérifications |
|---|---|
| clock | 35 / 35 ✅ |
| living_world | 35 / 35 ✅ |
| weather | 34 / 34 ✅ |
| climate | 42 / 42 ✅ |
| trails | 22 / 22 ✅ (3 lancements, 0 échec) |
| encyclopedia | 26 / 26 ✅ |
| narrator | 26 / 26 ✅ |
| knight | 35 / 35 ✅ |

`test_trails`, rouge à la première recette, passe désormais à chaque lancement.

### Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| B1 Horloge, nuit, menu (#57) — rapide | Horloge sous les boutons : cadran, « Printemps · Mois 1 · An 1 », icône du temps ; au survol « Jour 2 du mois · 20 h 26 » puis « Jour 3 du mois · 8 h 55 » (`60-orage-debut.png`, `63-orage-150s.png`). Nuit : toast « La nuit tombe », lune sur le cadran, lumière bleutée, carte lisible, fenêtres du Town Center éclairées, anneaux de sélection jaunes visibles (`60-orage-debut.png`, `88-cerf3-large.png`). F6 fait passer au moment suivant (`75-printemps-jour.png`). Menu : « Vitesse de jeu » avec la liste Lente / Normale / Rapide, « Ambiance », « Intensité », « Reprendre », « Quitter la partie » (`26-vitesse-liste.png`, `59-menu.png`). Vitesse Rapide utilisée ensuite. | ✅ |
| B2 Chasse (#51, correction 1) | **Lapin** : après l'ordre pris (`28-lapin-ordre2.png`), le villageois le poursuit et l'abat en ≈ 18 s réelles (vitesse Normale) ; carcasse au sol (`31-carcasse.png`) ; chronique « Un lapin est abattu. Sa carcasse donne 25 de nourriture ». Découpe demandée (`34-decoupe.png`), mais la découpeuse, Gwenaëlle, s'approche d'une meute de sangliers : « Gwenaëlle s'est approchée trop près d'une meute », « Gwenaëlle est morte… ce qu'elle portait est perdu » (`97-chr-c.png`) ; nourriture restée à 0 (`35-nourriture.png`). **Cerf** (vitesse Rapide, deux villageois) : le troisième clic droit est pris pour une attaque (bulle « Il va voir ce qu'il va voir ! », « ! » sur le cerf, `84-cerf-ordre3.png`) ; le cerf fuit, les chasseurs le suivent hors de l'écran sans abandonner ; il est abattu moins de 32 s réelles après l'ordre, carcasse entre les deux chasseurs (`90-cerf3-zoom.png`) ; chronique « Un cerf est abattu : 80 de nourriture ». Découpe demandée : 45 s plus tard, **60 de nourriture au Town Center** (`92-cerf-45s.png`). Mais la fuite a mené les chasseurs près d'une meute : « Une meute de sangliers charge Gwenaël ! », Gwenaël s'abrite au Town Center (10/25 PV), puis « Le village pleure Tugdual. Population : 3 » (`94-chronique-fin2.png`). Les deux premiers clics droits sur le cerf sont devenus des déplacements (bulles « En route ! », « C'est parti. », `77-cerf-ordre.png`, `80-cerf-ordre2.png`). | ⚠️ poursuite corrigée ; voir points 1 et 5 |
| B3 Météo (#58, corrections 2 et 3) | **Brouillard de jour sur sol enneigé** : neige forcée par F7, sol blanc après ≈ 60 s réelles (`67-neige-60s.png`) ; F7 → « La canicule s'installe », « Le soleil revient », « Le ciel se couvre », « Le vent se lève », « Le brouillard tombe » (`c-f7.png`, `68-brouillard-jour-neige.png`), à 14 h en plein jour : voile blanc-gris uniforme, aucune tache colorée, personnages et bâtiments lisibles (`68-brouillard-jour-neige.png`, vue large `69-brouillard-jour-large.png`). Mesure sur la zone centrale : aucun pixel rose ou violet, couleurs plus ternes qu'avant le brouillard. **Orage** : un orage naturel (chronique : « L'orage éclate » jour 2 à 7 h 04, « Il pleut » à 13 h 42, soit ≈ 2,8 minutes de jeu) avec une seule frappe « La foudre frappe un arbre ! » à 11 h 47 ; puis un orage forcé par F7 à 20 h 26 (vitesse Rapide), toujours en cours 50 s réelles plus tard (≈ 1,7 minute de jeu, `61-orage-50s.png`), fini à 100 s réelles (`62-orage-100s.png`), avec une seule frappe à 22 h 07 (`65-chronique-fin.png`). Au total 2 frappes en ≈ 4,5 minutes de jeu d'orage, à plus de 4 minutes de jeu d'écart : conforme à « au plus une par minute ». Toasts et bulles au-dessus des effets. | ✅ |
| B4 Saisons (#72) | F8 ×3 : toast « L'été arrive », « Été · Mois 4 · An 1 », narrateur (`70-ete.png`). ×3 : « L'automne arrive » + narrateur, « Automne · Mois 7 » ; ×3 : « L'hiver arrive » + narrateur, « Hiver · Mois 10 » (`c-71-72.png`). ×3 : **« Le printemps revient »**, **« Printemps · Mois 1 · An 2 »**, narrateur « Le printemps revient : les arbres reverdissent, l'herbe aussi. Le froid ne vient plus que la nuit… » (`73-printemps-an2.png`) ; un arbre encore nu au moment du toast, puis au mois 2 de l'an 2, de jour : arbres feuillus et verts, herbe verte (`75-printemps-jour.png`). Mais la neige tombée au mois 1 de l'an 1 était encore au sol en été, en automne et au retour du printemps (`70-ete.png`, `73-printemps-an2.png`). | ✅ voir point 4 |
| B5 Sentiers (#97, nouveaux seuils) | Vitesse Rapide, quatre villageois envoyés entre le Town Center et un rocher d'or ≈ 6 tuiles au sud-ouest, ≈ 2 minutes d'allers-retours puis 10 allers-retours forcés (≈ 80 s) : à ≈ 4 minutes réelles, une large bande de terre brune relie le Town Center au rocher, bords irréguliers, aucune forme de tuile (`50-b5-sentier-zoom.png`). Les vues à 1 et 2 minutes (`46-b5-1min.png`, `48-b5-2min.png`) sont trop éloignées pour dater l'apparition. Première recette : ≈ 5 minutes avec sept villageois ; ici ≈ 4 minutes avec quatre : plus rapide, sans mesure fine. Narrateur, lu dans la chronique : « Un sentier se dessine : à force de passer au même endroit, vos humains usent l'herbe. Herbe foulée, puis sentier, puis terre battue. Sur un sentier, on marche 10 % plus vite. Si plus personne n'y passe, l'herbe repousse peu à peu. » (`64-chronique-orage.png`), daté « Mois 1, jour 1, 10 h 51 », soit ≈ 2 minutes après le début, **avant** les allers-retours (voir point 3). Comparaison à l'œil, même villageois (115 px/s), même pluie, 1,2 s de marche : ≈ 470 px sur le sentier contre ≈ 440 px sur l'herbe (`55`–`58-v-*.png`) : cohérent avec +10 %, mais la latence du pilote rend la mesure imprécise. Après les 12 F8 des saisons, sans passage, plus de trace du sentier (`75-printemps-jour.png`). | ✅ voir point 3 |
| B6 Encyclopédie (correction 5) — rapide | « Le jour et la nuit » : nuit de « 3 min 20 s » (`03-jour-nuit.png`). « Les sentiers » : image avec légende « Un sentier, de la terre battue à l'herbe foulée », « Après 10 passages… foulée », « Après 33 passages… sentier », « Après 83 passages… terre battue », passages des humains et des animaux, « Sur un sentier ou de la terre battue, on marche 10 % plus vite » (`c-101.png`, `c-103.png`). **« Le calendrier » : « (« Mois 3 · An 1 » puis « ») » seul en début de ligne suivante** (`100-calendrier.png`, `c-100.png`), alors que le texte source contient bien une espace insécable (U+00A0) avant « » ». Titres encore coupés dans le sommaire (« Le calendrier et la vitesse », « Lapins et cerfs : la chasse », `98-encyclo-jeu.png`, `99-encyclo-sommaire.png`), déjà connu. | ⚠️ voir point 2 |
| F9 | 31 au départ, 17 vers 10 minutes (nuit, orage), 21 vers 20 minutes ; 15 au plus bas (brouillard sur la neige). | ✅ (indicatif) |

### Points encore relevés (du plus gênant au moins gênant)

1. **La chasse mène les chasseurs dans les meutes de sangliers.** Les deux chasses de la séance
   finissent par la mort d'un villageois : Gwenaëlle, en découpant ou en rapportant le lapin,
   s'approche d'une meute et meurt (la nourriture qu'elle portait est perdue) ; le cerf fuit vers
   l'arbre d'une meute, Tugdual meurt et Gwenaël s'abrite à 10/25 PV. La poursuite elle-même est
   corrigée (l'animal est rattrapé et abattu), mais le chasseur suit sa proie sans tenir compte
   des meutes, et la carcasse peut tomber à côté de leur arbre. À juger côté jeu (avertissement,
   abandon près d'une meute, ou simple conseil dans l'encyclopédie).
2. **« » » encore seul en début de ligne dans « Le calendrier »** (`c-100.png`) : l'espace
   insécable est dans le texte, mais l'affichage coupe quand même la ligne avant « » ». Mineur.
3. **Premier message « Un sentier se dessine » trop tôt et attribué aux humains.** Il arrive
   ≈ 2 minutes après le début (10 h 51 du premier jour), avant tout aller-retour demandé ; on voit
   des taches de terre autour des arbres des meutes de sangliers (`48-b5-2min.png`,
   `90-cerf3-zoom.png`). Les animaux comptent aussi des passages (l'encyclopédie le dit), mais le
   narrateur parle de « vos humains ». Probable, non prouvé : l'endroit du premier sentier n'a pas
   été vu. Mineur.
4. **Neige qui reste au sol pendant des mois après F8.** La neige du mois 1 de l'an 1 était
   encore là en été (`70-ete.png`), en automne et au printemps de l'an 2 (`73-printemps-an2.png`),
   puis partie au mois 2 de l'an 2 après quelques secondes de jeu. Vu seulement avec F8 (raccourci
   de débogage) : en partie normale, non vérifié. Dans le même esprit, F8 ×12 empile des dizaines
   de « La nuit tombe » / « Le jour se lève » à la même heure dans la chronique (`95-chr-a.png`,
   toast « La nuit tombe ×37 »). Mineur, débogage.
5. **Viser un cerf ou un lapin demande plusieurs clics** : deux clics droits sur trois, sur un
   cerf qui broutait, sont devenus des déplacements (`77-cerf-ordre.png`, `80-cerf-ordre2.png`) ;
   même difficulté sur le lapin. Mineur, ergonomie.
6. Déjà connus et laissés : titres coupés dans le sommaire de l'encyclopédie, molette lente,
   nuages qui passent sous le bandeau.

### Non vérifié
- Moment exact où le sentier apparaît sur le trajet des allers-retours (vues à 1 et 2 minutes trop
  éloignées) ; cadre du narrateur « Un sentier se dessine » vu seulement dans la chronique, pas à
  l'écran.
- Gain de 10 % sur sentier : seulement estimé à l'œil (≈ +7 %, mesure imprécise).
- Nourriture du lapin rapportée au Town Center : la découpeuse a été tuée par une meute avant.
- Pâlissement du sentier d'un état par mois (F8 ×2) : seule la disparition complète après
  12 mois a été vue.
- Éclairs sans frappe (fréquence), effets de la météo sur la vitesse et la récolte, monde vivant
  fin (oiseaux, papillons, poussière, copeaux), Ambiance et Intensité : non refaits dans cette
  contre-recette.
- Vitesse Lente / Normale / Rapide re-mesurée à l'horloge : non refait (seule la liste a été vue).
