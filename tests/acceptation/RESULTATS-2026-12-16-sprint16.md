# Résultats des tests d'acceptation — sprint 16 « Une vraie partie » — 16 décembre 2026

Version testée : branche `claude/project-thread-t1h4xw`, export Web Godot 4.3, Chromium desktop
1280 × 720 (rendu WebGL logiciel), souris et clavier, piloté par `tests/acceptation/pilote_chrome.js`.
Carte au hasard (graine 71638 pour la partie de Survie rejouée). Aucune erreur dans la console
(seulement les avertissements de performance du rendu logiciel). Captures dans
`/mnt/project-files/recette-sprint16/`. Chaque défaut trouvé a été corrigé pendant la recette, le jeu
réexporté et le point revu (voir « Défauts trouvés et corrigés »).

## Niveau A — tests automatiques

Passe complète sur la version finale : **57 fichiers, 1 359 vérifications, 0 échec**, en passe normale comme en passe
lente (`--max-fps 20`). Fichiers du sprint :

| Fichier | Vérifications |
|---|---|
| enemy (#56) | 36 / 36 ✅ |
| waves (#79) | 40 / 40 ✅ |
| peaceful (#145) | 23 / 23 ✅ |
| encyclopedia, narrator, game_start | ✅ (nouveaux articles et récits) |

## Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| B1 Écran titre (#145) | Deux boutons au-dessus de « Jouer » : Survie et Village paisible, avec la phrase du mode choisi (`01-titre.png`, `08-titre-paisible.png`). Après correction, le mode choisi a un cadre doré (`10-titre-corrige.png`). Le choix est gardé pour la partie suivante. | ✅ après correction |
| B2 Objectif en Survie (#79) | En haut au centre : « Survie : vague 1 sur 5 dans 9:47 » (`02-depart.png`), puis « vague 2 sur 5 dans 4:58 · 1 ennemi » une fois la vague arrivée (`12-objectif-court.png`). | ✅ après correction |
| B3 Annonce et arrivée (#79) | Toasts « Une vague ennemie approche par le nord : dans 1 min » puis « La vague 1 sur 5 arrive par le nord » ; le narrateur annonce le côté et la composition (« avec 1 soldat ») et explique comment défendre (`03-vague1.png`). | ✅ |
| B4 Le pillard (#56) | Un clic sur la pointe nord de la mini-carte montre le soldat ennemi, tunique et casque rouges, bien distinct des villageois (`04-pillard.png`). Il quitte la lisière et marche sur le village. | ✅ |
| B5 Assaut (#56) | Arrivé au Town Center, il tue deux villageois restés sans ordre (les courageux ripostent un par un), puis frappe le mur : toast « Le Town Center est attaqué », barre de vie, fumée (`05-attaque.png`, `13-assaut.png`). Un pillard derrière le Town Center était caché : corrigé. | ✅ après correction |
| B6 Défaite (#79) | F4 jusqu'à la ruine du Town Center : écran « Défaite », la raison, la durée, le mode, les vagues, les ennemis abattus, les habitants, les recrues et les morts, les bâtiments, et un moment de la chronique ; le jeu est en pause derrière (`06-defaite.png`). | ✅ après correction |
| B7 Rejouer (#79) | « Rejouer cette carte » relance la même carte, objectif remis à 10 minutes (`07-rejouer.png`). « Quitter la partie » ramène à l'écran titre. | ✅ |
| B8 Village paisible (#145) | « Objectif : 3/20 habitants · 0/3 maisons · 0/1 ferme » en haut ; pas de vague ; le narrateur explique l'objectif (`09-paisible.png`), désormais après son mot d'accueil. | ✅ après correction |
| B9 Victoire (#79, #145) | Couverte par les tests automatiques (5 vagues repoussées ; objectif paisible atteint) : même écran de fin que la défaite, titre « Victoire ! » en doré. Pas jouée en entier dans Chrome (30 minutes de jeu). | ✅ (niveau A) |

## Défauts trouvés et corrigés

1. **Mode choisi peu lisible** à l'écran titre : le bouton enfoncé était plus sombre que l'autre, on pouvait croire l'inverse. Il a maintenant un cadre et un fond dorés.
2. **L'objectif passait par-dessus l'encyclopédie** (et les autres panneaux) : il est maintenant sous eux (`11-encyclo-objectif.png`).
3. **L'objectif touchait le cadran du soleil** quand des ennemis étaient sur la carte : « 1 ennemi sur la carte » devient « 1 ennemi ».
4. **Un pillard qui frappe le Town Center par derrière était invisible** : comme pour les villageois, le bâtiment s'efface devant un ennemi caché (test ajouté dans `test_enemy`).
5. **En Village paisible, l'objectif remplaçait aussitôt le mot d'accueil** du narrateur : il est dit 20 secondes plus tard.
6. **L'écran de défaite citait deux fois la chute du Town Center** (raison et chronique) : la citation de la chronique saute les événements de fin.
7. Mise au point : F10 mène d'abord à l'annonce de la vague suivante, puis à son arrivée.

## Points à surveiller (pas des défauts, à décider par le PO)

- **Équilibrage de la première vague.** Un seul soldat ennemi (45 PV, 6 d'attaque, 2 de défense) bat trois villageois : chaque coup de villageois ne lui retire qu'un point. Avec 6 à 8 villageois qui l'attaquent ensemble, il tombe en une dizaine de secondes, en emportant un ou deux d'entre eux. Une débutante qui n'a ni caserne ni soldat à 10 minutes perdra donc des villageois. À revoir après la session de test de la V1, avec le départ à 200 nourriture et 200 bois (#148) et le tutoriel (#149).
- Le Town Center n'a pas de défense propre (pas de tir depuis l'intérieur) : seule la réparation le protège sans soldats.
