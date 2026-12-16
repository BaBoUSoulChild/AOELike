# Équilibrage : l'évolution des personnages (#67)

Fichier produit par `python3 -B tools/balance/simulate.py`, à partir de `resources/vie.cfg` et `resources/classes.cfg`. Personnage type : espérance de vie 10 mois, santé de départ 80 %, repos près du Town Center, toujours nourri.

| Scénario | Mort à (mois) | Attaque | Défense | Intelligence | Construction | Récolte | Santé finale | Temps épuisé (> 80 %) |
|---|---|---|---|---|---|---|---|---|
| Un villageois qui ne s'entraîne jamais | 11.9 | −2 % | +0 % | +44 % | +0 % | +28 % | 99 % | 22 % |
| Un villageois qui s'entraîne 5 minutes par mois | 10.6 | +25 % | +0 % | +40 % | +0 % | +19 % | 86 % | 21 % |
| Un soldat qui s'entraîne 10 minutes par mois | 10.0 | +22 % | +23 % | +40 % | +0 % | +16 % | 58 % | 20 % |
| Potentiel 0 | 11.9 | −2 % | +0 % | +0 % | +0 % | +0 % | 99 % | 26 % |
| Potentiel 0,05 | 12.0 | −5 % | +0 % | +60 % | +0 % | +37 % | 100 % | 21 % |
| Potentiel 0,10 | 12.0 | −5 % | +0 % | +120 % | +0 % | +75 % | 100 % | 21 % |
| Un soldat qui construit beaucoup (potentiel 0,10) | 12.0 | −5 % | −5 % | +120 % | +91 % | +0 % | 100 % | 0 % |
| Un blessé (40 % de PV) qui s'entraîne quand même | 10.0 | −5 % | +0 % | +40 % | +0 % | +15 % | 31 % | 37 % |
| Une armée du début de partie : quand la renouveler ? | 12.0 | −5 % | −5 % | +48 % | +0 % | +31 % | 100 % | 6 % |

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
| Un personnage qui travaille normalement n'est jamais épuisé plus de 10 % du temps | 22 % du temps au-dessus de 80 % de fatigue | ⚠️ à régler |

Les courbes sont dans ce dossier, une image par scénario (100 % = valeur de départ).
