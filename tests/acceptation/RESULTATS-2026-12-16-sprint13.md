# Résultats des tests d'acceptation — sprint 13 « La vie des personnages » — 16 décembre 2026

Version testée : branche `claude/project-thread-70tz43`, export Web Godot 4.3, Chromium desktop
1280 × 720 (rendu WebGL logiciel), souris et clavier, piloté par `tests/acceptation/pilote_chrome.js`.
Chargement en moins de 10 s, aucune erreur dans la console. Une partie jouée du printemps de l'an 1
à l'automne (mois 9), en avançant le temps avec F8. Captures dans `/home/user/rec13/`.
Chaque défaut trouvé a été corrigé pendant la recette, la partie rejouée et le point revu
(voir « Défauts trouvés et corrigés »).

## Niveau A — tests automatiques : 1 064 / 1 064 ✅

Passe complète sur la version finale (commit 01f17ea) : **45 fichiers, 1 064 vérifications,
0 échec**, en passe normale comme en passe lente (`--max-fps 20`). Une passe précédente avait
montré deux tests instables, corrigés : `test_births` (le plafond de 40 animaux pouvait être
atteint par les arrivées aléatoires d'avant) et `test_tap_select` en passe lente (le villageois
était encore en route vers le Town Center). Fichiers du sprint :

| Fichier | Vérifications |
|---|---|
| tap_select, multi_select | ✅ |
| age | ✅ |
| fatigue | ✅ |
| fitness | ✅ |
| training | ✅ |
| farm | 34 / 34 ✅ |
| births | 33 / 33 ✅ (3 lancements) |
| retirement | 24 / 24 ✅ |
| mood_effects | 29 / 29 ✅ |
| encyclopedia | 28 / 28 ✅ (dont les deux nouvelles vérifications sur l'espace insécable) |
| narrator, bubbles | ✅ |

## Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| B1 Sélection (#120 #121) | Clic sur un villageois puis ✕ de la fiche : désélection. Ctrl+clic sur un deuxième : fiche de groupe « 2 villageois » (`06-ctrl-clic.png`). | ✅ |
| B2 Fiche, âge, fatigue, santé (#64 #65 #68) | Fiche de Gwendoline : Âge « 1 mois », Potentiel « 0,06 ★★★☆☆ », Fatigue « 0 % », Santé « ♥ 96 % ↑ », Humeur « contente », Courage « peureuse », boutons « S'entraîner » et « Mettre à la retraite » (`12-mois2.png`). « −30/mois » à côté du compteur de nourriture. Les symboles ★ ♥ ↑ ✕ s'affichent (ils étaient des carrés vides au début de la recette, point 1). | ✅ |
| B3 Entraînement (#66) | Bouton « S'entraîner » : le villageois s'entraîne sur place, bulle et narrateur (`11-entrainement.png`). | ✅ |
| B4 Ferme (#71) | Menu Construire : « Ferme en bois · 60 bois », pas de version pierre (`14-menu-2col.png`). Chantier, champ mûr et narrateur (`07-ferme-pose.png`, `08-ferme-30s.png`). Clic droit sur le champ : « Aux champs ! », récolte rapportée au Town Center (`09-moisson-ordre.png`, `10-moisson-depot.png`). Après correction, la moisson va quatre fois moins vite que la cueillette des baies (point 3). | ✅ |
| B5 Retraite (#89) | F8 jusqu'au mois 8 : « 8 mois · trop vieille » sur la fiche, toast « Une villageoise est trop vieille : pensez à la remplacer », narrateur « Soazig n'a plus la force de bien travailler… » (`15-mois8.png`, `19-visage.png`). « Mettre à la retraite » : elle marche vers le bord de la carte, bulle, toast « Annaig prend sa retraite », un villageois entre dans la file du Town Center (`17-retraite.png`). Town Center sélectionné : « Renouveler les anciens (2) » et la case « Renouvellement automatique » (`18-tc-renouveler.png`). | ✅ |
| B6 Humeur (#88) | Visage du village à droite du bandeau, vert au départ puis neutre. Au survol : « Humeur du village : 53 / 100 » (`19-visage.png`). | ✅ |
| B7 Naissances et encyclopédie (#69) | Toast « Des lapins arrivent par le bord de la carte ». Articles lus en entier : « Retraite et renouvellement », « L'humeur », « Naissances et arrivées » (avec l'image du marcassin), « La ferme » (avec le champ mûr) (`22-retraite-article.png`, `25-humeur.png`, `26-naissances.png`, `28-ferme.png`). Le texte dit bien « quatre fois moins vite qu'on ne cueille des baies ». « Le calendrier » : le « » » reste maintenant collé à « 1 » (`34-calendrier.png`, point 2). | ✅ |

## Défauts trouvés et corrigés pendant la recette

1. **Symboles invisibles sur le web.** ★ ☆ ♥ ↑ ↓ ✕ ⛶ s'affichaient en carrés vides : la police
   du jeu ne les contient pas. Ajout d'une police de secours (`assets/fonts/symboles.ttf`, extrait
   de DejaVu, licence jointe) branchée au démarrage ; ⛶ remplacé par ⊡.
2. **Guillemets encore orphelins sur le web.** La correction du sprint 12 (espace insécable)
   marchait dans les tests mais pas dans Chrome : sur le web, Godot n'a pas les règles de coupure
   de ligne d'ICU et coupe à toute espace, même insécable (U+00A0 et U+202F, vérifié par un petit
   projet exporté à part : 126 à 137 largeurs coupées sur 520). Même défaut dans « L'humeur »
   (« ; le repos » seul en début de ligne). L'encyclopédie écrit maintenant U+E000, que Godot ne
   prend pas pour une espace, et la police des symboles le dessine comme une espace fine
   (`tools/fonts/espace_insecable.py`). 0 largeur coupée sur le web comme sur ordinateur.
3. **Moisson trop rapide.** 300 de nourriture tirés d'un champ en 40 s. La moisson va
   maintenant quatre fois moins vite que la cueillette (`rendement = 0.25` dans `[ferme]` de
   `batiments.cfg`).
4. **Menu Construire coupé en bas.** La ferme, dernière ligne, sortait de l'écran. Le menu passe
   sur deux colonnes sous la fiche quand il ne tient pas (il cachait les toasts quand on l'a mis
   en haut à droite).
5. **Trop de fêtes.** Une fête à chaque champ moissonné : au plus une par mois et par raison.
6. Toast « trop vieuille » corrigé en « trop vieille ».

## Reste à savoir

- Le titre « Retraite et renouvellement » est coupé dans le sommaire, comme « Le calendrier et
  la vitesse ». Lisible, mais le sommaire gagnerait à être un peu plus large.
- Avec F8, la chronique empile « La nuit tombe » et « Le jour se lève » à la même heure : c'est
  l'effet du saut de temps, pas du jeu normal.
- Les autres textes (narrateur, bulles, toasts) ne passent pas par l'encyclopédie : ils peuvent
  encore laisser un « » » seul en début de ligne sur le web. Non vu pendant cette recette.

## Non vérifié en jeu

Grève, départ et contagion de l'humeur : il faut des dizaines de minutes de mécontentement
(couverts par `test_mood_effects`). Naissance d'un marcassin vue seulement dans les tests
(`test_births`) : aucune meute assez grande près du village pendant la partie.

## Valeurs 🟡 à valider par le PO

- Ferme : 300 de nourriture par champ, 60 bois, moisson au quart de la cueillette.
- Faune : 6 sangliers par meute, 10 lapins et 8 cerfs au plus ; un petit devient adulte en 2 mois.
- Humeur : contente à partir de 60, mécontente sous 35 ; faim −20, épuisement −20, froid −10,
  maladie −15, surmenage −10 après 15 minutes, chaleur +10.
- Vieillesse : 25 % du rendement dans les 2 derniers mois.
- Fatigue : récolte 3, marche 1 (choisi pendant le sprint).
