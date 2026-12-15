# Résultats des tests d'acceptation — sprint 11 « L'armée » — 15 décembre 2026

Version testée : branche `claude/project-thread-3jtk9i` au commit 5b39006 (#46 #47 #114 #115),
export Web Godot 4.3, Chromium desktop 1280 × 720 (rendu WebGL logiciel), souris et clavier.
Chargement : < 5 s, aucune erreur dans la console (seulement les avertissements WebGL
« GPU stall due to ReadPixels » du rendu logiciel).
Une seule partie jouée de bout en bout (≈ 45 minutes), départ à 100 bois et 3 villageois. Le jeu
continue de tourner entre deux commandes du pilote : les durées sont approximatives.

## Niveau A — tests automatiques : 162 / 162 ✅

| Fichier | Vérifications |
|---|---|
| soldier | 41 / 41 ✅ |
| knight | 32 / 32 ✅ |
| upkeep | 40 / 40 ✅ |
| notifications | 23 / 23 ✅ |
| encyclopedia | 26 / 26 ✅ |

## Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| B1 Caserne et soldat | Menu « Construire » : « Caserne en bois · 225 bois et 50 or », « Caserne en pierre · 95 bois, 185 pierre et 50 or », grisées sans les moyens. Chantier 2 × 2, bâti en ≈ 50 s par six humains dont une artisane ; toast « La caserne est terminée », fondations 79 %. Fiche de la caserne + bouton « Produire soldat (40 nourriture et 20 or) » avec portrait, consigne « Caserne · Produire : un soldat pour 40 nourriture et 20 or ». File ×2 avec barre jaune. Les soldats sortent au pied de la caserne, toast « Nouvelle soldate », fiche « Soldate », 41-49 PV, courageuse. Dessin : cotte blanche à mouchetures d'hermine, casque gris, épée levée. Katell attaque un sanglier seul et l'abat sans perdre un PV ; Gwenola, envoyée sur une meute de quatre, meurt (« Une soldate est morte »). F4 ×3 sur la caserne : 10/450, « en feu », flammes sur le toit, toast « La caserne est en feu ». | ✅ |
| B2 Déplacement avant riposte (PO) | Deux soldates au contact d'un sanglier, clic droit au loin : elles partent aussitôt, dos au sanglier, qui les suit et les frappe (Bleuenn clignote en rouge, « Même pas mal ») sans qu'elles se retournent. Arrivées, toujours attaquées, elles ripostent et l'abattent (carcasse, narrateur). | ✅ voir point 3 |
| B3 Écurie et chevalier | « Écurie en bois · 250 bois et 125 or » (et la version pierre). Chantier ≈ 50 s à huit, toast « L'écurie est terminée ». Bouton « Produire chevalier (60 nourriture et 75 or) », 75 or retirés à la mise en file. ≈ 14 s plus tard, « Nouvelle chevalière », Klervi à cheval (caparaçon blanc, cheval bai), bulle « Qui faut-il charger ? ». Bandeau Pop 9/15 → 11/15 : deux places. Fiche : 93 PV, 158 px/s (soldate : 41-49 PV, 113-121 px/s). Course vers un même point : la chevalière arrive loin devant la soldate. Contre une meute, elle tient (93 → 39 PV) là où une soldate est tombée ; un ordre de repli la fait partir sans se retourner, PV inchangés pendant le trajet. | ⚠️ voir points 1 et 2 |
| B4 Reprise des fondations (#114, #115) | Caserne bâtie avec une artisane (79 %) : bouton grisé « Fondations au niveau de vos artisans » dès la fin du chantier. Maison en pierre bâtie par des villageois (26 %) : bouton actif « Reprendre les fondations (4 bois et 7 pierre) » ; clic → toast « Reprise des fondations : 4 bois et 7 pierre » sur deux lignes, en entier ; 145 → 141 bois, 100 → 93 pierre ; fiche « 26 % (reprise : 0 %) » puis toast « Fondations reprises : 79 % ». Le bouton devient grisé « Fondations au niveau de vos artisans » ; deux clics dessus : rien n'est payé (141 bois, 93 pierre). Écurie à 55 % sans or : « Pas assez d'or (32 nécessaires) ». | ✅ |
| B5 Encyclopédie | Sommaire : « Construire un bâtiment », « Réparer un bâtiment », « Usure et entretien » lisibles en entier. Articles « Le soldat », « Le chevalier », « La caserne », « L'écurie » : images (soldat, chevalier à cheval, bâtiments en bois et en pierre) avec leurs légendes, chiffres cohérents avec le jeu (40 nourriture et 20 or, 2 places, 170 contre 110 px/s…). | ✅ voir point 5 |

## Points relevés (du plus gênant au moins gênant)

1. **L'or de la carte ne suffit pas pour une armée.** La carte compte 8 rochers de 50 or, soit
   400 or en tout. Après une artisane, la caserne (50), trois soldats (60), l'écurie (125) et un
   seul chevalier (75), tous les rochers étaient vides et il restait 5 or : impossible de
   produire un deuxième soldat (« Pas assez d'or (20 nécessaires) ») ou un deuxième chevalier, ni
   de reprendre les fondations de l'écurie (32 or). Attendu : pouvoir lever une petite armée,
   comme le promettent les articles (« Gardez de la nourriture et de l'or d'avance pour produire
   des soldats »). À trancher par le PO (plus d'or sur la carte, ou des coûts plus bas).
2. **Icône du bouton « Produire chevalier » presque invisible.** Le portrait du chevalier y est
   réduit à ≈ 10 px, contre ≈ 32 px pour le soldat sur « Produire soldat » : le texte, plus long,
   remplit le bouton de 300 px et écrase l'icône. Attendu : le portrait à la même taille que sur
   les autres boutons (captures `112b-icone-chevalier.png`, `164b-icone-soldat.png`).
3. **L'alerte dit « villageois » pour tout le monde.** Une soldate ou une chevalière attaquée
   déclenche « Un villageois est attaqué » (« ×4 » pendant le combat de Klervi), alors que le
   toast de mort donne la classe (« Une soldate est morte »). Attendu : « Une soldate est
   attaquée », « Un chevalier est attaqué »… comme pour la mort.
4. Le bouton grisé dit seulement « Fondations au niveau de vos artisans » : le mot « Reprendre »
   disparaît, on ne sait plus quel bouton c'est. Conforme à la doc ; remarque de confort.
5. Sommaire de l'encyclopédie : une barre de défilement horizontale apparaît sous la liste, et
   la barre verticale mord sur le bord droit des titres. Rien n'est coupé ; détail visuel.

## Non vérifié en jeu
- Caserne et écurie **en pierre** : vues seulement dans le menu « Construire » (coûts) et dans
  l'encyclopédie (images) ; plus de pierre ni d'or pour les bâtir.
- Réparation, ruine et effondrement de la caserne ou de l'écurie : seulement F4 (dégâts, feu)
  et les tests `upkeep`.
- Toasts au masculin (« Nouveau soldat », « Nouveau chevalier ») : le hasard n'a donné que des
  femmes (Gwenola, Bleuenn, Katell, Klervi) ; le féminin est correct partout.
- Production d'un chevalier sans places (Pop à 14/15) : non joué, faute d'or.
- Durées de chantier d'un artisan seul (40 s caserne, 45 s écurie) : chantiers faits à plusieurs ;
  vérifiées par l'encyclopédie et les tests.

## Suites données (avant la PR du sprint)
- Point 1 (or) : question posée au PO dans la PR du sprint ; rien n'est changé.
- Point 2 (icône) : corrigé, le bouton s'élargit pour garder la place du portrait.
- Point 3 (alerte) : corrigé, l'alerte d'attaque donne la classe (« Une soldate est attaquée »).
- Points 4 et 5 : laissés en l'état (confort), signalés dans la PR.
