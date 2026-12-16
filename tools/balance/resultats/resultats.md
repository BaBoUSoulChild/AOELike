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
