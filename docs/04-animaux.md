# 4. Les animaux et la petite faune

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

Sangliers, lapins et cerfs vivent sur la carte, avec leurs petits. Au départ de la grande carte : 6 meutes de sangliers, 8 lapins et 6 cerfs (`resources/carte.cfg`). Les loups et les ours sont une idée pour plus tard (#79).

## 4.1 Ce que tous les animaux ont en commun
- **Socle** 🟢 (#37) : famille `Animal`, au-dessus du socle commun `Unit`. Un animal erre au pas (40 % de sa vitesse) autour de son coin, dans un rayon de 96 pixels, avec une pause de 2 à 5 secondes entre deux balades. Attaqué, un animal craintif (lapin, cerf) s'enfuit à toute allure à l'opposé, sur 192 pixels ; un animal agressif (sanglier) charge son attaquant, puis retourne errer quand il est mort ou parti 🟢 (#39). Son tempérament est lu dans sa fiche. Sans dessin, un animal mort s'affaisse au sol (son rectangle s'aplatit).
- **Sanglier de test** : le bouton « + Sanglier (test) » et la touche B (#39) ont disparu avec l'arrivée des meutes 🟢 (#42). Les tests automatiques savent toujours poser un sanglier isolé, sans meute.
- **Faction** 🟢 : sauvage.
- **Fiche commune** : mêmes caractéristiques que les humains ([Caractéristiques](02-caracteristiques.md)), avec ±10 % par individu.
- **Pas de collision** avec les humains : ils ne gênent ni la récolte ni les déplacements. L'écartement doux ne joue qu'entre animaux, ou entre humains : un sanglier ne bouscule pas un villageois au travail 🟢 (#42).
- **Ne s'attaquent pas aux bâtiments** 🟢 (#45).
- **Fatigue** 🟢 (#43, #65) : un animal qui charge longtemps s'essouffle, puis s'allonge et s'endort aussitôt. C'est l'occasion pour les humains de l'attaquer. Il dort jusqu'à ce que sa fatigue retombe à 50 % ; un coup le réveille, mais il reste épuisé (−30 %) 🔵 (question 17, validée le 16 décembre).
- **Âge** : ils vieillissent et meurent de vieillesse, avec une espérance de vie de 8 à 12 mois, comme les humains 🟢 (#64). Un sanglier mort de vieillesse laisse sa carcasse. Des petits naissent et des animaux arrivent pour les remplacer 🟢 (#69).
- **Nuit** : plus nombreux et plus actifs ; les sangliers s'éloignent davantage de leur arbre 🔵 (#57).
- **Expression** 🟢 (#83) : des symboles plutôt que des mots, dans une bulle au-dessus de lui : « !! » en rouge quand il charge, « ! » quand il fuit. Pas plus d'une fois toutes les 6 secondes.
- **Mort** 🟢 (#52) : le sanglier laisse une carcasse qui se récolte comme nourriture ([Ressources](06-ressources.md#carcasse)). Le lapin et le cerf aussi (#51).

### Renouvellement de la faune (#69)
🟢 **En jeu**. Réglages dans `resources/vie.cfg`, section `[faune]` ; code dans `scripts/wildlife.gd`.

| Règle | En jeu | Statut |
|---|---|---|
| Naissances | À chaque période de vie (30 minutes de jeu, 6 mois du calendrier) : un marcassin par meute qui compte au moins deux adultes et moins de 6 sangliers ; un lapereau ou un faon par couple d'adultes, jusqu'à 10 lapins et 8 cerfs sur la carte. Lapins et cerfs vivent seuls sur la carte : le « groupe » est l'espèce entière, d'où un petit par couple. | 🟢 · 🟡 valeurs |
| Le petit | Il naît à 60 % de la taille, 40 % des PV et 30 % de la nourriture d'un adulte ; tout monte avec lui, et il est adulte en 2 mois. Il suit sa mère, n'attaque pas et fuit. Son nom : marcassin, lapereau, faon. | 🟢 |
| Couleurs | Marcassin roux clair rayé de beige, faon tacheté de blanc et sans bois, lapereau au pelage plus clair (question 18). Au nouveau style, dessinés avec les adultes par `tools/pixel-art/make_animals_v2.py` (mêmes modèles, autres robes). | 🟢 |
| Tirages du petit | Potentiel et espérance de vie, comme tout personnage. | 🟢 |
| Arrivées | À chaque tombée de la nuit : 15 % de chance qu'un groupe de 2 ou 3 lapins, cerfs ou sangliers entre par le bord de la carte ; 50 % quand la faune a fondu de moitié. Lapins et cerfs vont s'installer loin du village ; une meute nouvelle s'installe autour d'un arbre libre, loin de la Maison commune et des autres meutes. Un toast, le narrateur et une bulle du villageois le plus proche l'annoncent. | 🟢 · 🟡 valeurs |
| Plafond | 40 animaux sur la carte : au-delà, ni naissance ni arrivée. | 🟢 · 🟡 valeur |
| Printemps | Plus de naissances au printemps (#72). | 🔵 plus tard |

## 4.2 Sanglier — Sprint 8 (#41, #42, #43)
**Rôle** : le danger sauvage, et la première source de nourriture.

### Caractéristiques
| Caractéristique | Prévu | Source |
|---|---|---|
| Valeurs de départ | 40 PV · attaque 4 · défense 1 · construction 0 · intelligence 1 · récolte 0 · endurance 6 🔵 | #42, #62 |
| Vitesse | 3,3 m/s 🔵 (le villageois va à 4) | #42 |
| Combat | Corps à corps : charge et coup de boutoir | #41 |
| Carcasse | 100 de nourriture 🔵 | #52 |

### Comportement (#42, #43)
Validé par le PO ; les valeurs se régleront en test.

| Règle | Valeur | Statut |
|---|---|---|
| Meutes au début de la partie | 3 meutes de 2 à 4 sangliers, chacune autour d'un arbre, à plus de 6 tuiles de la Maison commune (en carré). Deux arbres de meute sont à 5 tuiles au moins l'un de l'autre et à une tuile au moins du bord. Ils comptent parmi les 15 arbres de la carte. Aucune meute n'est visible au début : on les découvre en explorant. | 🟢 (#42) |
| Errance | Promenade lente (40 % de sa vitesse) autour de leur arbre, entre 0,6 et 1,5 tuile du tronc, avec une pause de 2 à 5 secondes. Sans sortir de la carte. Ils restent autour de leur arbre, même s'il est abattu. | 🟢 (#42) |
| Meutes des grottes | Sur la grande carte (#133), les premières meutes vivent chacune dans une grotte et tournent devant son entrée ; les suivantes autour d'un arbre. Une meute anéantie laisse sa grotte libre : le narrateur l'annonce, elle devient un abri. | 🟢 (#133) · 🔵 valeurs |
| Découverte | La première fois qu'une meute apparaît à l'écran, le narrateur la présente, avec un lien vers l'article du sanglier. Les suivantes vont dans la chronique. | 🟢 (#42) |
| Zone d'alerte | 3 tuiles autour de l'arbre (la meute regarde autour d'elle 4 fois par seconde). | 🟢 (#43) |
| Charge | Quand un humain entre dans la zone, **toute la meute** charge l'humain le plus proche de l'arbre, avec un « !! » au-dessus de chacun. Le narrateur l'explique la première fois. | 🟢 (#43) |
| Laisse | Pendant la charge, un sanglier ne lâche pas sa cible quand elle sort de sa vue : seule la laisse compte. Si la cible s'éloigne à plus de 6 tuiles de l'arbre, s'abrite ou meurt, la meute renonce et rentre au trot. | 🟢 (#43) |
| Défense collective | Si un sanglier est attaqué, même de loin (jusqu'à la laisse), toute la meute se défend. | 🟢 (#43) |
| Vitesse | Un sanglier (3,3 m/s) est moins rapide qu'un villageois (4 m/s) : celui qui s'enfuit lui échappe. | 🟢 |
| Sans meute | Un sanglier isolé (posé par les tests) n'attaque jamais le premier. | 🟢 |
| Réglages | Regroupés en constantes en tête de `scenes/entities/boar_pack.gd`. **F3** montre les zones de chaque meute : l'alerte en orange, la laisse en rouge. | 🟢 (#43) |
| Sommeil | Épuisé par une longue charge, il s'allonge et s'endort ; endormi, il ne suit plus sa meute. | 🟢 (#65) |

### Apparence (#41)
🟢 En jeu, en ébauches à retoucher dans l'atelier de dessin.

- 5 directions dessinées (sud, sud-est, est, nord-est, nord) ; les 3 autres par **effet miroir** 🟢.
- Images de 64 × 48, affichées à 80 % : le sanglier arrive à mi-hauteur d'un villageois, comme en vrai 🟡.
- Tête massive et sombre, crinière noire sur l'échine, groin rose, défenses blanches, pattes courtes et sombres 🟢.
- Animations 🟢 :

| Activité | Images | Vitesse |
|---|---|---|
| Repos (respiration) | 2 | 2 par seconde |
| Marche (pas alterné) | 4 | 8 par seconde |
| Attaque : recul, charge tête basse, coup de boutoir, garde | 4 | 12 par seconde ; la garde reste entre deux coups |
| Coup reçu : il recule, tête relevée | 2 | 12 par seconde |
| Mort : il titube, bascule, tombe sur le flanc | 4 | 8 par seconde ; il reste couché |
| Carcasse pleine, puis entamée (pour la nourriture, #52) | 1 + 1 | — |

- Au nouveau style ([direction artistique](12-direction-artistique.md)) 🟢 : un modèle en volume (`tools/pixel-art/make_animals_v2.py`, qui reprend celui de `make_boar.py`), brun prune sans noir, aplats, contour coloré. Images de 64 × 48 à l'échelle 1, point au sol en (32, 33). Les 5 directions se ressemblent forcément. Elles se retouchent dans l'atelier.

### Marcassin (#69)
Le petit du sanglier. Voir le renouvellement de la faune plus haut. Sprites en version réduite de l'adulte, avec une couleur adaptée : pelage roux clair rayé de beige, comme les vrais marcassins ; faon tacheté de blanc 🟢 (question 18, `boarlet_*.png`, `fawn_*.png`, `kit_*.png`).

## 4.3 Lapin — Sprint 12 (#51, lot 3)
🟢 En jeu depuis le sprint 12 : `Rabbit` (`scenes/entities/rabbit.gd`), sur le socle commun du petit gibier `SmallGame`. Dessins de profil (repos en broutant, bonds, chute, carcasse entière puis entamée) au nouveau style, tirés d'un modèle en volume par `tools/pixel-art/make_animals_v2.py` (images de 16 × 14, échelle 1). À l'échelle (#127) : 30 cm, oreilles comprises 🟢. Au doigt, un animal se touche dans un carré d'au moins 44 pixels d'écran, quel que soit le zoom ; à la souris, seulement sur son dessin 🟢. 8 lapins au départ, à 7 tuiles au moins de la Maison commune 🟡.

| Caractéristique | Prévu | Source |
|---|---|---|
| Valeurs de départ | 5 PV · attaque 0 · défense 0 · intelligence 1 · endurance 3 🔵 | #62 |
| Vitesse | 4,3 m/s 🔵 | #51 |
| Vision | ⚪ | |
| Comportement | Sautille ; s'enfuit quand un humain s'approche, sur environ 3 tuiles, puis s'arrête 🔵 : un chasseur finit par le rattraper. En jeu : un humain à moins de 2 tuiles le fait fuir ; après une fuite, il broute 6 secondes sans se soucier de qui approche ; chaque coup le fait fuir de nouveau 🟡 🟢 | #51 |
| Chasse | Chassable 🔵 ; carcasse de 25 de nourriture 🔵 🟢. Un chasseur envoyé sur un lapin ou un cerf ne lâche pas sa proie, même si elle l'entraîne près d'une meute de sangliers 🔵 (décision du PO, 15/12) 🟢 | #51 |
| Petit | Lapereau (#69) | #69 |

## 4.4 Cerf — Sprint 12 (#51, lot 3)
🟢 En jeu depuis le sprint 12 : `Deer` (`scenes/entities/deer.gd`), mêmes règles que le lapin. À l'échelle (#127) : 1,75 m, bois compris 🟢. Au nouveau style, tiré de `tools/pixel-art/make_animals_v2.py` (images de 80 × 60, échelle 1). 6 cerfs au départ, à côté d'un arbre, à 7 tuiles au moins de la Maison commune 🟡.

| Caractéristique | Prévu | Source |
|---|---|---|
| Valeurs de départ | 20 PV · attaque 0 · défense 0 · intelligence 1 · endurance 7 🔵 | #62 |
| Vitesse | 4,7 m/s 🔵 | #51 |
| Vision | ⚪ | |
| Comportement | Broute à l'orée des groupes d'arbres ; s'enfuit quand un humain s'approche, sur environ 3 tuiles, puis se remet à brouter 🔵 🟢 | #51 |
| Chasse | Chassable 🔵 ; carcasse de 80 de nourriture 🔵 🟢. Un chasseur envoyé sur un lapin ou un cerf ne lâche pas sa proie, même si elle l'entraîne près d'une meute de sangliers 🔵 (décision du PO, 15/12) 🟢 | #51 |
| Petit | Faon (#69) | #69 |

## 4.5 Faune de décor (non cliquable) — Sprint 12 (#51)
Ces animaux font vivre le monde. Ils ne se sélectionnent pas, ne bloquent rien et ne passent pas au-dessus de l'interface.

| Objet | Comportement | Apparence | Statut |
|---|---|---|---|
| Oiseaux en vol | De temps en temps (toutes les 25 à 45 secondes, pas la nuit), un groupe de 3 à 5 oiseaux traverse la carte, avec battements d'ailes et ombre au sol. | Oiseau en 4 images, et son ombre (`bird_fly.png`, `bird_shadow.png`). | 🔵 🟢 |
| Oiseaux posés | Jusqu'à 4, sur les arbres ; ils arrivent en volant. Ils s'envolent quand un humain approche à moins de 2 tuiles ou qu'on coupe leur arbre 🟢. Ils s'envoleront aussi avant un séisme (#74). | 2 images : tête droite, il picore (`bird_perched.png`). | 🔵 🟢 |
| Papillons | Volettent près des fleurs de l'herbe, de préférence près du village ; le jour seulement. | 2 images, en jaune, blanc ou bleu (`butterfly.png`). | 🔵 🟢 |
| Lucioles | La nuit, près des arbres (#57). | De petites lumières qui clignotent. | 🔵 🟢 |

Un interrupteur « Ambiance » dans le menu coupe ces effets, et un réglage dose leur nombre 🔵 (#51) 🟢. Les dessins sont tirés par `tools/pixel-art/make_living_world.py` (dossier `assets/shared/ambience/`), à retoucher dans l'atelier.
