# Équilibrage : l'évolution des personnages (#67)

Fichier produit par `python3 -B tools/balance/simulate.py`, à partir de `resources/vie.cfg` et `resources/classes.cfg`. Personnage type : espérance de vie 10 mois, santé de départ 80 %, repos près du Town Center, toujours nourri.

| Scénario | Mort à (mois) | Attaque | Défense | Intelligence | Construction | Récolte | Santé finale | Temps épuisé (> 80 %) |
|---|---|---|---|---|---|---|---|---|
| Un villageois qui ne s'entraîne jamais | 12.0 | −5 % | +0 % | +48 % | +0 % | +32 % | 100 % | 0 % |
| Un villageois qui s'entraîne 5 minutes par mois | 11.9 | +25 % | +0 % | +44 % | +0 % | +23 % | 99 % | 25 % |
| Un soldat qui s'entraîne 10 minutes par mois | 10.0 | +24 % | +25 % | +40 % | +0 % | +17 % | 64 % | 29 % |
| Potentiel 0 | 11.9 | −2 % | +0 % | +0 % | +0 % | +0 % | 99 % | 13 % |
| Potentiel 0,05 | 12.0 | −5 % | +0 % | +60 % | +0 % | +40 % | 100 % | 0 % |
| Potentiel 0,10 | 12.0 | −5 % | +0 % | +120 % | +0 % | +80 % | 100 % | 0 % |
| Un soldat qui construit beaucoup (potentiel 0,10) | 12.0 | −5 % | −5 % | +120 % | +91 % | +0 % | 100 % | 0 % |
| Un blessé (40 % de PV) qui s'entraîne quand même | 10.0 | −5 % | +0 % | +40 % | +0 % | +17 % | 27 % | 24 % |
| Une armée du début de partie : quand la renouveler ? | 12.0 | −5 % | −5 % | +48 % | +0 % | +32 % | 100 % | 0 % |

## Combien de temps vit un personnage, en temps réel

| Vitesse | Un mois | 8 mois | 10 mois | 12 mois |
|---|---|---|---|---|
| rapide | 15 min | 2.0 h | 2.5 h | 3.0 h |
| normale | 30 min | 4.0 h | 5.0 h | 6.0 h |
| lente | 60 min | 8.0 h | 10.0 h | 12.0 h |

## Les repères

| Repère | Mesure | Verdict |
|---|---|---|
| L'entraînement compense le vieillissement sans le dépasser largement | à 9 mois, attaque −2 % sans entraînement, +25 % avec 5 min par mois | ⚠️ à régler |
| Un personnage très doué devient nettement meilleur en une partie (2 h = 4 mois), sans écraser les autres | intelligence à 4 mois : +40 % (potentiel 0,10) contre +0 % (potentiel 0) | ✅ |
| Un personnage qui travaille normalement n'est jamais épuisé plus de 10 % du temps | 0 % du temps au-dessus de 80 % de fatigue | ✅ |

Les courbes sont dans ce dossier, une image par scénario (100 % = valeur de départ).

## Trajets de récolte (#129)

Un villageois récolte 10 par coup toutes les 1.5 s, porte 30, marche à 4 m/s dans toutes les directions. Le Town Center fait 18 m de côté : ses dépôts sont au bord, à 9 m de son centre.

| Distance du bord du Town Center | Remplir sa charge | Aller-retour | Rapporté par minute |
|---|---|---|---|
| 3 m | 4.5 s | 1.5 s | 300 |
| 6 m | 4.5 s | 3.0 s | 240 |
| 9 m | 4.5 s | 4.5 s | 200 |
| 12 m | 4.5 s | 6.0 s | 171 |
| 15 m | 4.5 s | 7.5 s | 150 |
| 21 m | 4.5 s | 10.5 s | 120 |
| 30 m | 4.5 s | 15.0 s | 92 |
| 45 m | 4.5 s | 22.5 s | 67 |
| 60 m | 4.5 s | 30.0 s | 52 |
| 90 m | 4.5 s | 45.0 s | 36 |

Au départ (resources/distances.cfg) : rien ne pousse à moins de 15 m du centre du Town Center, soit 6 m de son bord (240 par minute pour l'arbre le plus proche) ; les baies sont entre 15 et 21 m du centre (171 par minute au plus loin) ; les meutes à 27 m au moins, le gibier à 21 m au moins.

Sur la grande carte (sprint 15), une ressource à 90 m rapporte quatre fois moins qu'à 15 m : les camps de récolte (#135) servent à raccourcir ces trajets.

## Les premières minutes (#148)

Une joueuse appliquée : le Town Center produit sans arrêt quand il le peut, chaque nouveau villageois va à la ressource qui paie le suivant, une maison est posée dès qu'il ne reste qu'une place. Avant le sprint 17 : villageois à 50 bois, départ à 100 bois et 0 nourriture. Depuis (#148, décision du PO) : villageois à 50 nourriture, départ à 200 nourriture et 200 bois (`resources/classes.cfg`, `resources/carte.cfg`). Le village mange aussi, au début de chaque mois (30 min) : rien pendant ces 12 minutes.

| Minute | Villageois avant | Villageois depuis | Nourriture depuis | Bois depuis | Attente du Town Center avant | depuis |
|---|---|---|---|---|---|---|
| 1 | 10 | 10 | 464 | 637 | 0 s | 0 s |
| 2 | 15 | 15 | 1174 | 1251 | 0 s | 0 s |
| 3 | 16 | 16 | 2280 | 2200 | 0 s | 0 s |
| 4 | 20 | 20 | 3799 | 3343 | 0 s | 0 s |
| 5 | 25 | 25 | 5469 | 4744 | 0 s | 0 s |
| 6 | 30 | 30 | 7390 | 6383 | 0 s | 0 s |
| 8 | 35 | 35 | 12591 | 10438 | 0 s | 0 s |
| 10 | 44 | 44 | 18771 | 15404 | 0 s | 0 s |
| 12 | 50 | 50 | 26487 | 21582 | 0 s | 0 s |

À la première seconde : avant, 2 villageois commandés vident le bois (reste 0 bois, 0 nourriture sans usage) ; depuis, 4 villageois commandés, et il reste 200 bois, de quoi poser 6 maisons.

Pour une joueuse appliquée, le modèle de récolte de cet outil (trajets ci-dessus, sans fatigue ni détour) est si rapide que les deux règles se rejoignent dès la première minute : c'est la population (les maisons) qui limite ensuite, pas les ressources. L'effet de #148 porte donc sur le tout début, et sur une joueuse débutante : la nourriture a un usage dès le départ, le bois reste pour les bâtiments, et le Town Center ne reste plus bloqué faute de bois. La recette du sprint 17 le vérifie en jeu.

## Le pillard (sprint 17)

Combats simulés 400 fois, chaque combattant tiré à ±10 % de sa fiche (`resources/classes.cfg`), tous à l'attaque dès le début (sur ordre : un villageois peureux fuirait). Le pillard des vagues (choix du PO du 17/12) : 40 PV, attaque 4, défense 1, un coup toutes les 1.5 s.

| Combat | Le village gagne | Survivants du village (moyenne) |
|---|---|---|
| 1 villageois contre 1 pillard | 0 % | 0.0 |
| 2 villageois contre 1 pillard | 40 % | 0.4 |
| 3 villageois contre 1 pillard | 100 % | 2.3 |
| 3 villageois contre 1 soldat (les vagues d'avant) | 0 % | 0.0 |
| 1 soldat contre 1 pillard | 100 % | 1.0 |
| 1 soldat contre 2 pillards | 79 % | 0.8 |
| 2 soldats contre 3 pillards | 100 % | 1.8 |
