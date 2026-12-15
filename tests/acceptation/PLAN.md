# Plan de tests d'acceptation par sprint (Chrome desktop)

Objectif : vérifier, dans le jeu exporté pour le Web et ouvert dans Chrome sur
ordinateur (fenêtre 1280 × 720, souris + clavier), que chaque sprint fusionné
tient ses promesses. Deux niveaux par sprint :

- **A — automatique** : les tests Godot du sprint (`--only=`), rapides, sans navigateur.
- **B — dans Chrome** : un scénario joué à la souris, vérifié sur capture d'écran.

Verdict par ligne : ✅ OK · ⚠️ OK avec remarque · ❌ KO.

## Préparation (une fois)
1. Export Web de `main` (Godot 4.3, preset « Web »), comme le déploiement GitHub Pages.
2. Serveur local avec en-têtes COOP/COEP (SharedArrayBuffer), page ouverte dans Chromium desktop.
3. Critère d'entrée : le jeu charge en moins de 30 s, sans erreur dans la console, carte et Town Center visibles.

## Sprint 5 — Corrections du jeu en ligne (#33 #34 #35 #36 #63)
- A : `click_zones`, `gather_orders`, `harvest`, `town_center_depth`, `game_start`, `crowd`.
- B1 (#36) : au lancement, ressources (arbres, mines) autour du Town Center, aucune collée au bord de carte ni sous le Town Center.
- B2 (#33) : villageois sélectionné, clic droit sur le feuillage d'un arbre et sur un rocher → récolte ; clic sur le toit → Town Center sélectionné avec anneau.
- B3 (#34) : sélectionner un villageois, clic droit sur un arbre → il coupe, dépose au Town Center, le compteur de bois monte.
- B4 (#35 #63) : villageois derrière le Town Center caché/dessiné correctement ; plusieurs villageois envoyés au même point se répartissent.

## Sprint 6 — Personnages, fiches, points de vie et combat (#37 #38 #39 #40 #61 #62)
- A : `unit_base`, `unit_stats`, `health`, `combat`, `villager_art`, `notifications`.
- B1 (#62) : sélectionner un villageois → fiche de caractéristiques et barre de vie affichées.
- B2 (#61) : instructions de souris en bas d'écran, notifications (toasts) séparées en haut.
- B3 (#38 #39 #40) : envoyer des villageois attaquer un sanglier → animation d'attaque, PV qui baissent, mort de la bête.

## Sprint 7 — Récits et encyclopédie (#82 #83 #84)
- A : `narrator`, `bubbles`, `encyclopedia`.
- B1 (#82) : un événement (début de partie, dépôt…) fait parler le narrateur ; bouton « Chronique » → l'historique s'ouvre, Échap le ferme.
- B2 (#83) : un ordre donné → bulle de réplique au-dessus d'un villageois (prénom breton, humeur).
- B3 (#84) : bouton « Encyclopédie » → sommaire, ouverture d'un article, fermeture.

## Sprint 8 — Le sanglier (#41 #42 #43 #52)
- A : `boar_art`, `boar_packs`, `boar_wild`, `food`.
- B1 (#41 #42) : des meutes de sangliers dessinées près des arbres (F3 montre leurs zones).
- B2 (#43) : un sanglier attaqué charge et riposte ; ne pas l'approcher → il n'attaque pas seul.
- B3 (#52) : sanglier abattu → carcasse ; un villageois la dépèce et le compteur de nourriture monte.

## Sprint 9 — Dégâts visibles (#44 #45)
- A : `tree_cut`, `building_damage`.
- B1 (#44) : un arbre en cours de coupe change d'aspect par étapes jusqu'à la souche.
- B2 (#45) : Town Center sélectionné, F4 ×n → dessin abîmé par paliers, barre de vie qui baisse.
- B3 (#45) : clic droit d'un villageois sur le Town Center abîmé → réparation, coût retiré, PV qui remontent.

## Relancer
```
godot --headless --export-release "Web" build/web/index.html     # export
python3 tests/acceptation/serveur.py build/web &                 # http://127.0.0.1:8060
node tests/acceptation/pilote_chrome.js &                        # Chromium 1280×720, pilotable sur :9300
curl -s localhost:9300 -d '[["click",640,422],["wait",3000],["shot","/tmp/a.png"]]'
```
Niveau A : `godot --headless res://tests/run_tests.tscn -- --only=NOM`.

## Hors périmètre
Sprint 10 (construction, en cours sur une autre branche), mobile/tactile, performances fines.
