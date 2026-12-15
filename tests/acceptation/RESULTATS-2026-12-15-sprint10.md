# Résultats des tests d'acceptation — sprint 10 — 15 décembre 2026

Version testée : `main` au commit aab1d24 (PR #113 fusionnée), export Web Godot 4.3,
Chromium desktop 1280 × 720 (rendu WebGL logiciel), souris et clavier.
Chargement : < 5 s, aucune erreur dans la console.

## Niveau A — tests automatiques : 133 / 133 ✅

| Fichier | Vérifications |
|---|---|
| construction | 30 / 30 ✅ |
| house | 20 / 20 ✅ |
| stone | 21 / 21 ✅ |
| artisan | 25 / 25 ✅ |
| upkeep | 37 / 37 ✅ |

## Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| B1 Construire une maison en bois | Menu « Construire » à la sélection. Fantôme vert sur l'herbe, rouge sur le Town Center. 30 bois retirés à la pose. Chantier → échafaudage (≈ 40 s) → maison (≈ 70 s) avec un villageois. Toast « La maison est terminée : +5 places », bandeau 3/10 → 3/15. Fondations 25 %. | ✅ |
| B2 La pierre | « Maison en pierre · 15 bois et 25 pierre » grisée au départ. Un villageois taille une carrière, « +20 pierre déposée », compteur à 50, bouton actif. | ✅ |
| B3 L'artisan | Town Center : deux boutons. Artisan produit (50 bois et 25 or retirés, « Nouvel artisan », 4/15). Il bâtit seul une maison en pierre en ≈ 10 s, 150 PV, fondations 77 %, ardoises et granit bien dessinés. Bandeau 4/20. | ✅ |
| B4 Usure, réparation, fondations | Fiche : Matériau, État, Fondations, Entretien, Dégâts subis, bouton « Reprendre les fondations (4 bois et 7 pierre) ». F4 → 50/150, « en feu », flammes. 3 villageois réparent (+0,5 PV/s chacun), bois et pierre payés au fur et à mesure ; sans bois, toast « Pas assez de bois (4 nécessaires) ». Town Center à 96 % d'entretien (×1,1) : F4 retire 108 PV. | ⚠️ voir points 1 et 2 |
| B5 Encyclopédie | Articles « L'artisan », « La pierre », « La maison », « Usure et entretien » lisibles, images et légendes sur leur ligne. | ⚠️ voir point 3 |

## Points relevés (du plus gênant au moins gênant)

1. **La reprise des fondations peut ne rien apporter et coûte quand même.** Sur la maison
   en pierre bâtie par l'artisan (fondations 77 %), le bouton reste proposé. L'artisan l'a
   faite (4 bois et 7 pierre payés) et le résultat est « Fondations reprises : 77 % ». Attendu :
   bouton grisé, ou un avertissement, quand l'artisan ne ferait pas mieux.
2. **Toast coupé** : « Reprise des fondations : 4 bois et … » ne tient pas sur une ligne.
3. **Sommaire de l'encyclopédie** : « Construire un bâtime… » est tronqué.
4. Le reste du sprint se comporte comme annoncé dans la PR #113.

## Non vérifié en jeu
- L'usure sur la durée (≈ 1 %/min pour le bois) : il faudrait 30 minutes de partie. Vérifiée par
  la fiche (Entretien 99-100 % après quelques minutes) et par les tests `upkeep`.
- L'effondrement d'un bâtiment à 0 % d'entretien : couvert seulement par les tests automatiques.
