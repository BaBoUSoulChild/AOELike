# Recette du sprint 21 « La sorcière de la forêt » — 19 décembre 2026

Ticket : #183 (la sorcière devient une entité indépendante de la forêt).

Jeu exporté en local (`godot --headless --export-release "Web"`), joué dans Chromium 1280 × 720 par le pilote (`pilote_chrome.js`), en Village paisible avec le réglage par défaut des apocalypses (« Rares ») ; la sorcière est appelée par F5. Captures dans `/mnt/project-files/recette-sorciere/`.

## Niveau A
82 fichiers, 2 025 vérifications, vertes en passe normale et en passe lente (`--max-fps 20`). `test_witch` réécrit (45 vérifications).

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Menu | Villageoise sélectionnée : le menu « Construire » n'a plus la hutte de la sorcière (`09-bulle.png`) | ✅ |
| B2 Installation | F5 : toast « Une sorcière s'est installée dans la forêt, à l'ouest » et récit « … à 95 m du village » ; un clic sur le toast mène à la hutte. Premier passage : la hutte disparaissait sous les grands arbres de la forêt. Corrigé (une clairière autour, les arbres devant elle s'effacent), revérifié sur un nouvel export : la hutte et son chaudron se voient au milieu des arbres (`03-installee.png`, `04-hutte.png`) | ✅ après correction |
| B3 Visite | F5 : toast « La sorcière sort de la forêt et vient au village » ; une trentaine de secondes plus tard, elle est au pied de la Maison commune, parmi les villageois (`05-visite.png`, `06-marche.png`, `07-village.png`) | ✅ |
| B4 Emprise | Vingt-cinq secondes plus tard, l'humeur du village passe de content à neutre ; Klervi, cliquée : « La sorcière a peut-être raison. », humeur neutre (`08-amadoue.png`, `09-bulle.png`) | ✅ |
| B5 Chasse | Klervi sélectionnée, clic droit sur la sorcière : elle attaque, la sorcière s'enfuit ; toast « La sorcière s'enfuit : elle ira s'installer plus loin » et récit « … Elle reviendra, dans 4 min environ, plus loin du village » (`10-chassee.png`) | ✅ |
| B6 Le reste | Joué par `test_witch` : prophétie criée au village, fausse alerte qui fâche le village, réinstallation au moins 40 m plus loin, hutte cassée, sauvegarde et reprise | ✅ niveau A |

## Défauts
Trouvé et corrigé pendant la recette (dans le commit du ticket) :
- La hutte de la sorcière disparaissait sous les grands arbres de sa forêt.

## Points à surveiller
- La sorcière n'a été vue que dans une partie fraîche : une vraie partie avec des visites espacées de 4 à 8 minutes reste à jouer pour régler l'emprise.
- Un habitant amadoué obéit encore à un ordre d'attaque : c'est voulu (on peut l'envoyer chasser la sorcière).
