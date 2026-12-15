# Résultats des tests d'acceptation — 15 décembre 2026

Version testée : `main` au commit 6249d29 (sprint 9 fusionné), export Web Godot 4.3,
Chromium desktop 1280 × 720 (rendu WebGL logiciel), souris et clavier.
Chargement : < 5 s, aucune erreur dans la console.

## Niveau A — tests automatiques par sprint : 366 / 366 ✅

| Sprint | Fichiers | Vérifications |
|---|---|---|
| 5 | click_zones, gather_orders, harvest, town_center_depth, game_start, crowd | 89 / 89 ✅ |
| 6 | unit_base, unit_stats, health, combat, villager_art, notifications | 107 / 107 ✅ |
| 7 | narrator, bubbles, encyclopedia | 78 / 78 ✅ |
| 8 | boar_art, boar_packs, boar_wild, food | 62 / 62 ✅ |
| 9 | tree_cut, building_damage | 30 / 30 ✅ |

## Niveau B — scénarios dans Chrome

| Sprint | Scénario | Verdict |
|---|---|---|
| 5 | B1 ressources autour du Town Center, rien sous l'interface au départ | ✅ |
| 5 | B2 clic droit sur le feuillage → récolte ; clic sur le toit → Town Center + anneau | ✅ |
| 5 | B3 coupe, dépôt, compteurs bois et or qui montent | ✅ |
| 5 | B4 groupe envoyé au même point : se répartit en ligne | ✅ |
| 6 | B1 fiche de caractéristiques et barre de vie à la sélection | ✅ |
| 6 | B2 instructions en bas, toasts en haut à droite | ✅ |
| 6 | B3 attaque d'un sanglier : coups, PV, morts, fuite des peureux | ✅ |
| 7 | B1 narrateur + Chronique horodatée, Échap ferme | ✅ |
| 7 | B2 bulles avec prénoms bretons (« Je prends ma hache », « Adieu, Gwenola… ») | ✅ |
| 7 | B3 Encyclopédie : sommaire, article « Le sanglier », Fermer | ⚠️ légende d'image coupée (« La charge, en / quatre temps ») |
| 8 | B1 meutes dessinées près des arbres, F3 montre les zones | ✅ |
| 8 | B2 meute qui charge quand on approche | ✅ |
| 8 | B3 sanglier abattu → carcasse → nourriture | ❌ pas atteignable en partie (voir point 2) ; couvert par les tests automatiques |
| 9 | B1 arbre : entaille visible, puis souche | ⚠️ étape « penché » trop brève pour être vue (arbre de 50 bois ≈ 5 coups) |
| 9 | B2 F4 : Town Center abîmé, barre jaune, toasts « en feu » / « détruit », ruine | ✅ |
| 9 | B3 réparation : bois retiré (100 → 91), PV qui remontent | ⚠️ très lent : ≈ +10 % des PV en 40 s à 3 villageois |

## Points à signaler au PO

1. **Les villageois partent seuls se faire tuer.** Quand leur arbre ou leur rocher est épuisé, ils
   repartent d'eux-mêmes vers la ressource la plus proche, même dans la zone d'une meute.
   Observé dans les 2 parties où on les a laissés récolter : 2 puis 3 villageois morts en moins d'une minute, sans ordre.
2. **Une meute est imbattable en début de partie.** 3 villageois puis 5 (après 2 productions)
   contre une meute de 3-4 sangliers : 0 sanglier tué, 3 morts et 2 réfugiés. Calcul :
   un villageois fait (3 − 1) / 1,5 ≈ 1,3 dégât/s, un sanglier a 40 PV ; un sanglier fait
   4 / 1,5 ≈ 2,7 dégâts/s, un villageois a 25 PV et tombe en ≈ 9 s. La nourriture (#52) est
   donc hors d'atteinte en jeu normal.
3. **Réparation lente** (question ouverte n° 2) : confirmée en jeu, à arbitrer.
4. **Le narrateur garde un message en retard** : après la destruction du Town Center, il affiche
   encore « Le Town Center est endommagé… » alors que les toasts disent « détruit ».
5. **Écran d'accueil** : il affiche toujours « Sprint 1 — Pipeline opérationnel ».
