# Recette du sprint « Confort » — 17 décembre 2026

Tickets : #117 (prénoms dans les toasts), #119 (guérison et hôpital). #159 (fiche réduite au doigt) était déjà livré par un fil précédent : rien à refaire.

Jeu exporté en local (`godot --headless --export-release "Web"`), joué dans Chromium 1280 × 720 par le pilote (`pilote_chrome.js`). Captures dans `/mnt/project-files/recette-confort/`.

## Niveau A
78 fichiers, 1 828 vérifications, vertes en passe normale et en passe lente (`--max-fps 20`). Nouveau fichier `test_healing` (32 vérifications).

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Prénom à l'arrivée | Village paisible, « Produire villageois » à la Maison commune : toast « Nouvelle villageoise : Sterenn » avec son portrait (`03-toast-prenom.png`). La mort (« Nolwenn est morte ») est vérifiée au niveau A (`test_health`, `test_age`). | ✅ |
| B2 Menu « Construire » | Villageoise sélectionnée : « Hôpital en bois · 300 bois et 200 or » en dernière ligne, grisé à 200 bois et 0 or ; le menu tient sur cinq lignes, sans déborder (`02-menu-construire-hopital.png`). | ✅ |
| B3 Encyclopédie | « La guérison » après « La santé et la nourriture » : 6 PV par minute, 2 fois plus vite à 18 m de la Maison commune, 10 secondes après un coup, 5 fois à l'hôpital. « L'hôpital » dans Les bâtiments, avec son dessin : 300 bois et 200 or, 500 PV, 12 m, 4 blessés (`04-…`, `05-…`). | ✅ |
| B4 Hôpital en jeu | Joué par `test_healing` (capture `06-hopital-en-jeu.png`, rendu OpenGL) : le dessin tient dans son emprise, l'enseigne à croix verte près de la porte ; entrée du blessé seul, « Patients 1 / 4 », sortie guérie devant la porte, refus à la cinquième place, « Faire sortir les patients ». | ✅ |

## Défauts
Aucun.

## Points à surveiller
- Bâtir un hôpital dans une vraie partie demande 200 or : pas joué de bout en bout dans le navigateur (le pilote n'a pas de raccourci de ressources). À vérifier pendant la prochaine partie du PO.
- La Maison commune propose « Entretenir (1 bois) » dès le départ : déjà le cas avant ce sprint (usure du premier instant), sans lien avec ces tickets.
- Les toasts de souffrance (« Une villageoise est en souffrance : blessée ») gardent la classe : la décision 22 ne vise que les morts et les naissances.
