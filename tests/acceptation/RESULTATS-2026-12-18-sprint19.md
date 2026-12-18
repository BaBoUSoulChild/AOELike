# Recette du sprint 19 « Apocalypses » — 18 décembre 2026

Tickets : #60 (socle commun, alarme, abri), #74 (séisme), #78 (la sorcière ; l'observatoire attend la recherche, #85).

Jeu exporté en local (`godot --headless --export-release "Web"`), joué dans Chromium 1280 × 720 par le pilote (`pilote_chrome.js`), en Village paisible avec le réglage par défaut (« Rares ») ; le séisme est déclenché par F2. Captures dans `/mnt/project-files/recette-sprint19/`.

## Niveau A
81 fichiers, 1 924 vérifications, vertes en passe normale et en passe lente (`--max-fps 20`). Nouveaux fichiers : `test_apocalypses` (37), `test_earthquake` (35), `test_witch` (25).

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Réglage | Écran titre, Réglages : « Apocalypses : Rares », sous la difficulté, avec « Rares : une toutes les 40 à 60 minutes ; normales : 25 à 40 ; fréquentes : 12 à 20. Jamais avant 20 minutes de jeu. » (`01-reglage-apocalypses.png`) | ✅ |
| B2 Bouton et menu | « Alarme » à droite de « Pause » ; menu « Construire » : « Abri en bois · 100 bois » et « Hutte de la sorcière en bois · 75 bois » ; la hutte posée, le narrateur l'annonce (`02-menu-construire.png`, `03-hutte-posee.png`) | ✅ |
| B3 Alarme | « Alarme : tous à l'abri ! (3) », les trois villageois entrent dans la Maison commune, le bouton devient « Fin d'alerte ». Premier passage : le narrateur disait « Loïc, de nature peureuse, s'est réfugié dans la Maison commune » et le bouton restait au-dessus de l'encyclopédie : corrigés, revérifiés sur un nouvel export (`04-alarme-signes.png`, `08-alarme-sous-encyclopedie.png`) | ✅ après correction |
| B4 Séisme (F2) | « Le sol gronde à l'est : un séisme approche », puis « Séisme de magnitude 3 à l'est : 1 bâtiment abîmé » (la Maison commune à 579 / 600 PV) et « Le séisme a ouvert 2 filons le long des fissures » ; l'écran tremble. Un clic sur le toast d'un second séisme mène à l'épicentre : fissures sombres et filons d'or et de pierre à leur bout (`05-seisme-toasts.png`, `06-fissures-filons.png`) | ✅ |
| B5 Sorcière | Joué par `test_witch` (captures `09-sorciere-en-jeu.png`, `10-hutte-en-jeu.png`, rendu OpenGL) : hutte bâtie, « Produire sorcière (50 or) », refus « Chaque hutte loge une seule sorcière », la sorcière arrive (robe violette, chapeau pointu) et annonce aussitôt le séisme qui vient ; l'aide dit « une sorcière » (corrigé, elle disait « un sorcière ») | ✅ |
| B6 Encyclopédie | Thème « Les apocalypses » : Les apocalypses, Le séisme, L'abri, La sorcière ; « Le séisme » donne 10 % par point de magnitude, bois 60 %, renfort −50 %, 1 s d'équilibre perdu, 8 % des arbres, fissures 2 min (`07-encyclopedie-seisme.png`) | ✅ |

## Défauts
Trouvés et corrigés pendant la recette (commit « #60 Recette … ») :
- Le bouton « Alarme » passait au-dessus de l'encyclopédie et des autres panneaux.
- À l'alarme, le narrateur racontait l'entrée dans la Maison commune comme la fuite d'un peureux.

## Points à surveiller
- Dézoomé, les fissures sont fines : elles se voient, mais sans attirer l'œil.
- Pas de son (le jeu n'en a pas encore, #59).
- Bâtir la hutte et produire une sorcière dans une vraie partie demande 50 or : pas joué de bout en bout dans le navigateur.
- La Maison commune, en pierre, peut perdre la moitié de ses PV dans un fort séisme tout près.
