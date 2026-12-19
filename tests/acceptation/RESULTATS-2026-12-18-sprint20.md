# Recette du sprint 20 « Le camp ennemi » — 18 décembre 2026

Ticket : #80 (le camp ennemi, mode « Conquête »).

Jeu exporté en local (`godot --headless --export-release "Web"`), joué dans Chromium 1280 × 720 par le pilote (`pilote_chrome.js`), en Conquête, difficulté Normale ; les attaques sont avancées par F10. Captures dans `/mnt/project-files/recette-sprint20/`.

## Niveau A
82 fichiers, 2 005 vérifications, vertes en passe normale et en passe lente (`--max-fps 20`). Nouveau fichier : `test_enemy_camp` (81 : plan du camp, fiche, calendrier des attaques, perte de l'écurie, gardes et relève, ordre d'assaut, brèche dans la palissade, sauvegarde et reprise, réservation sur la carte, textes, victoire) ; `test_peaceful` attend trois modes.

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Écran titre | Trois boutons de mode côte à côte (« Survie », « Conquête », « Village paisible ») ; Conquête : « Un camp de pillards envoie ses troupes. Détruisez sa caserne et son écurie pour gagner. » (`01-titre.png`, `02-titre-conquete.png`) | ✅ |
| B2 Annonce | Au départ, toast « Le camp ennemi est au nord », point sur la minicarte, le narrateur donne l'objectif et la distance (214 m) ; un clic sur le toast fait glisser la caméra jusqu'au camp : palissade, deux portes tournées vers le village, caserne et écurie aux bannières rouges, gardes (`03-depart.png`, `04-annonce.png`, `05-camp.png`) | ✅ |
| B3 Fiche ennemie | Clic sur la caserne ennemie : « Caserne ennemie », ce qu'elle forme, la prochaine attaque, aucun bouton ; l'aide en bas dit comment l'attaquer (`06-fiche-caserne.png`) | ✅ |
| B4 Attaque | F10 : toast « Le camp ennemi prépare une attaque : 2 pillards dans 1 min », récit « Bruits d'armes au camp ennemi » ; la troupe part et marche sur la Maison commune (`07-attaque.png`, `13-objectif.png`) | ✅ |
| B5 Objectif | Premier passage : le libellé passait sur trois lignes et touchait l'horloge. Corrigé : « Conquête : 2 bâtiments à abattre », puis à la ligne « attaque dans 0:58 · 1 assaillant », revérifié sur un nouvel export (`07-attaque.png`, `13-objectif.png`) | ✅ après correction |
| B6 Menu Construire | La palissade n'y figure pas (`08-virgule.png`) | ✅ |
| B7 Ordre d'assaut | Villageois sélectionné, clic droit sur l'écurie ennemie : sa tâche passe à « combat » et il y marche (`09-vers-camp.png`, `10-ordre-assaut.png`) | ✅ |
| B8 Reprise | « Continuer » : « Partie en cours : Conquête · Mois 1 · An 1 · 2 habitants », le camp et son calendrier reviennent tels quels (`11-titre.png`, `12-reprise.png`) | ✅ |
| B9 Victoire | Jouée par `test_enemy_camp` (caserne et écurie détruites : « La caserne et l'écurie ennemies sont détruites : le camp ne lancera plus d'attaque. », bilan avec les lignes du camp) | ✅ niveau A |
| B10 Encyclopédie | Article « Le camp ennemi » dans le thème « Les ennemis », chiffres lus dans `camp_ennemi.cfg` : vérifié par `test_encyclopedia` | ✅ niveau A |

## Défauts
Trouvé et corrigé pendant la recette (commit « #80 Recette … ») :
- L'objectif de Conquête passait sur trois lignes et touchait l'horloge.

## Points à surveiller
- Une Conquête entière n'a pas été jouée dans le navigateur : la difficulté est à régler en jouant (valeurs 🟡).
- Un grand arbre peut cacher une partie du camp vu de face.
- Dans l'encadré du narrateur, une espace fine apparaît avant les deux-points de « (1 pillard) : elle partira… » : c'est l'espace insécable française, rendue un peu étroite par la police.
