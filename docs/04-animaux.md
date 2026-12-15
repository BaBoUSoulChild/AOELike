# 4. Les animaux et la petite faune

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

Aucun animal n'est encore placé sur la carte. Le socle des animaux existe déjà (#37) : les tests en créent un, affiché en rectangle brun.

## 4.1 Ce que tous les animaux ont en commun
- **Socle** 🟢 (#37) : famille `Animal`, au-dessus du socle commun `Unit`. Un animal erre au pas (40 % de sa vitesse) autour de son coin, dans un rayon de 96 pixels, avec une pause de 2 à 5 secondes entre deux balades. Attaqué, un animal craintif (lapin, cerf) s'enfuit à toute allure à l'opposé, sur 192 pixels ; un animal agressif (sanglier) charge son attaquant, puis retourne errer quand il est mort ou parti 🟢 (#39). Son tempérament est lu dans sa fiche. Sans dessin, un animal mort s'affaisse au sol (son rectangle s'aplatit).
- **Sanglier de test** 🟢 (#39) : le bouton « + Sanglier (test) » (ou la touche B) fait apparaître un sanglier, un rectangle brun, à droite du centre de l'écran, pour essayer le combat. Il n'attaque jamais de lui-même. Ce bouton disparaîtra quand les vrais sangliers seront sur la carte (#41).
- **Faction** 🟢 : sauvage.
- **Fiche commune** : mêmes caractéristiques que les humains ([Caractéristiques](02-caracteristiques.md)), avec ±10 % par individu.
- **Pas de collision** avec les humains : ils ne gênent ni la récolte ni les déplacements 🔵 (#42, #51).
- **Ne s'attaquent pas aux bâtiments** 🔵 (#45).
- **Fatigue** 🔵 (#43, #65) : un animal qui charge longtemps s'essouffle, puis s'allonge et s'endort aussitôt. C'est l'occasion pour les humains de l'attaquer. Il dort jusqu'à ce que sa fatigue retombe à 50 % ; un coup le réveille, mais il reste épuisé (−30 %) 🟡.
- **Âge** : ils vieillissent et meurent de vieillesse, avec une espérance de vie de 8 à 12 mois, comme les humains 🔵 (#64, #69).
- **Nuit** : plus nombreux et plus actifs ; les sangliers s'éloignent davantage de leur arbre 🔵 (#57).
- **Expression** 🟢 (#83) : des symboles plutôt que des mots, dans une bulle au-dessus de lui : « !! » en rouge quand il charge, « ! » quand il fuit. Pas plus d'une fois toutes les 6 secondes.
- **Mort** : une carcasse qui se récolte comme nourriture ([Ressources](06-ressources.md#carcasse)).

### Renouvellement de la faune (#69)
| Règle | Prévu | Statut |
|---|---|---|
| Naissances | Un petit par mois et par groupe, si le groupe compte au moins deux adultes et n'a pas atteint sa taille maximale. | 🔵 |
| Le petit | Plus petit et d'une couleur adaptée, suit les adultes, n'attaque pas et fuit. Adulte en 2 mois : ses valeurs montent jusqu'à celles d'un adulte. | 🔵 |
| Tirages du petit | Potentiel et espérance de vie, comme tout personnage. | 🔵 |
| Arrivées | De petits groupes entrent par le bord de la carte et s'installent près d'un arbre libre. | 🔵 |
| Quand | Surtout la nuit, et plus souvent quand la faune a beaucoup diminué. Plus de naissances au printemps (#72). | 🔵 |
| Plafond | Un nombre maximal d'animaux sur la carte. | 🔵 principe · ⚪ valeur |

## 4.2 Sanglier — Sprint 8 (#41, #42, #43)
**Rôle** : le danger sauvage, et la première source de nourriture.

### Caractéristiques
| Caractéristique | Prévu | Source |
|---|---|---|
| Valeurs de départ | 40 PV · attaque 4 · défense 1 · construction 0 · intelligence 1 · récolte 0 · endurance 6 🔵 | #42, #62 |
| Vitesse | 100 px/s 🔵 (le villageois va à 120) | #42 |
| Combat | Corps à corps : charge et coup de boutoir | #41 |
| Carcasse | 100 de nourriture 🔵 | #52 |

### Comportement (#42, #43)
🔵 Validé par le PO ; les valeurs se régleront en test.

| Règle | Valeur |
|---|---|
| Meutes au début de la partie | 3 meutes de 2 à 4 sangliers, chacune autour d'un arbre, à plus de 6 tuiles du Town Center. |
| Errance | Promenade lente autour de leur arbre, dans un rayon d'environ 1,5 tuile, avec des pauses. |
| Zone d'alerte | 3 tuiles autour de l'arbre. |
| Charge | Quand un humain entre dans la zone, **toute la meute** charge l'humain le plus proche. |
| Laisse | Si la cible s'éloigne à plus de 6 tuiles de l'arbre, la meute abandonne et rentre. |
| Défense collective | Si un sanglier est attaqué, toute la meute se défend. |
| Réglages | Regroupés en constantes, avec une option de débogage pour afficher la zone. |

### Apparence (#41)
🔵 Décidé par le PO.

- 5 directions dessinées (sud, sud-est, est, nord-est, nord) ; les 3 autres par **effet miroir** 🔵.
- Format 64 × 48, mis à l'échelle pour arriver à la taille d'un villageois 🔵.
- Animations : repos (2 images, respiration), marche, attaque (charge, coup de boutoir), coup reçu, mort, puis carcasse au sol.

### Marcassin (#69)
Le petit du sanglier. Voir le renouvellement de la faune plus haut. Sprites en version réduite de l'adulte, avec une couleur adaptée 🔵 : pelage roux clair rayé de beige, comme les vrais marcassins 🟡. Même idée pour le faon, tacheté de blanc 🟡.

## 4.3 Lapin — Sprint 12 (#51, lot 3)
| Caractéristique | Prévu | Source |
|---|---|---|
| Valeurs de départ | 5 PV · attaque 0 · défense 0 · intelligence 1 · endurance 3 🔵 | #62 |
| Vitesse | 130 px/s 🔵 | #51 |
| Vision | ⚪ | |
| Comportement | Sautille ; s'enfuit quand un humain s'approche, sur environ 3 tuiles, puis s'arrête 🔵 : un chasseur finit par le rattraper | #51 |
| Chasse | Chassable 🔵 ; carcasse de 25 de nourriture 🔵 | #51 |
| Petit | Lapereau (#69) | #69 |

## 4.4 Cerf — Sprint 12 (#51, lot 3)
| Caractéristique | Prévu | Source |
|---|---|---|
| Valeurs de départ | 20 PV · attaque 0 · défense 0 · intelligence 1 · endurance 7 🔵 | #62 |
| Vitesse | 140 px/s 🔵 | #51 |
| Vision | ⚪ | |
| Comportement | Broute à l'orée des groupes d'arbres ; s'enfuit quand un humain s'approche, sur environ 3 tuiles, puis se remet à brouter 🔵 | #51 |
| Chasse | Chassable 🔵 ; carcasse de 80 de nourriture 🔵 | #51 |
| Petit | Faon (#69) | #69 |

## 4.5 Faune de décor (non cliquable) — Sprint 12 (#51)
Ces animaux font vivre le monde. Ils ne se sélectionnent pas, ne bloquent rien et ne passent pas au-dessus de l'interface.

| Objet | Comportement | Apparence | Statut |
|---|---|---|---|
| Oiseaux en vol | De temps en temps, un petit groupe traverse la carte, avec battements d'ailes et ombre au sol. | Oiseau en 3 ou 4 images, et son ombre. | 🔵 |
| Oiseaux posés | Sur les arbres ; ils s'envolent quand un humain approche ou qu'on coupe leur arbre. Ils s'envolent aussi avant un séisme (#74). | Mêmes sprites. | 🔵 |
| Papillons | Volettent près des fleurs de l'herbe. | ⚪ | 🔵 |
| Lucioles | La nuit, près des arbres (#57). | ⚪ | 🔵 |

Un interrupteur « Ambiance » dans le menu coupe ces effets, et un réglage dose leur nombre 🔵 (#51).
