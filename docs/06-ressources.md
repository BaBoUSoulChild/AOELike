# 6. Les ressources

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

## 6.1 Les stocks du village
| Ressource | Statut | D'où elle vient | À quoi elle sert | Source |
|---|---|---|---|---|
| **Bois** | 🟢 | arbres ; plus tard bois dispersé par la tornade, bois flotté | villageois, bâtiments, entretien, ressemer les fermes | #53, #55 |
| **Or** | 🟢 | rochers d'or ; plus tard filons ouverts par un séisme | artisan, soldat, chevalier, caserne, écurie, armes célestes | #46, #47, #54 |
| **Nourriture** | Sprint 8 | carcasses de sanglier ; puis lapins, cerfs, baies, fermes | soldat, chevalier ; alimentation de chacun | #52, #68 |
| **Pierre** | Sprint 10 | carrières ; plus tard filons ouverts par un séisme | bâtiments en pierre, entretien, fondations renforcées | #70 |
| **Métal céleste** | Sprint 14 | cratères de météorites | armes et armures (#86), monnaie (#87) | #77 |
| **Pièces (trésor)** | Backlog | impôts sur les échanges | acheter aux marchands et aux autres villages, financer de grands projets | #87 |

| Règle | Valeur | Statut |
|---|---|---|
| Stock de départ | 100 bois, 0 or | 🟢 |
| Point de dépôt | Le Town Center, pour toutes les ressources. Il reste le seul dépôt tant que la carte fait 20 × 20 tuiles. | 🟢 · 🔵 |
| Bandeau | Un compteur avec icône par ressource. En jeu : bois, or, population. | 🟢 |
| Alimentation | 10 de nourriture par humain et par mois, avec le nombre de mois de réserve affiché | 🔵 (#68) |
| Limite de stockage | Aucune pour l'instant. Si le Town Center reçoit une limite, des zones de stockage par ressource prendront le relais. | 🟡 idée du PO (#94) |

## 6.2 Les points de ressource sur la carte

### Placement au début de la partie
🟢 En jeu.

- 15 arbres et 8 rochers d'or, placés au hasard, un par tuile.
- **Zone libre autour du Town Center** (#36) : aucune ressource à 2 tuiles ou moins de lui, diagonales comprises. Les 2 rangées de tuiles qui l'entourent restent libres pour les villageois de départ, ceux qui sortent du Town Center et les dépôts.
- **Vue de départ dégagée** (#36) : au démarrage, aucune ressource n'apparaît sous un élément d'interface (barre de ressources, bouton de production, texte d'aide, boutons Menu et Plein écran), avec une marge de 8 pixels.
- **Jamais coincée sous l'interface** (#36) : la caméra peut centrer n'importe quelle tuile de la carte, donc toute ressource peut être dégagée. Les tests automatisés le vérifient pour chaque ressource.

### Règles communes de récolte
🟢 En jeu.

- Clic droit (ou tap) d'un humain sur la ressource : il récolte, rapporte au Town Center et repart.
- **Zone de clic** 🟢 (#33) : le losange de la tuile au pied du dessin, et tout le dessin (feuillage de l'arbre, rocher entier). Si deux ressources se superposent, celle de devant est choisie. Une ressource cachée derrière le Town Center n'est pas ciblée à travers lui.
- Une ressource épuisée n'est plus ciblable 🟢. Un clic droit sur sa tuile ne donne aucun ordre, avec le message « Ressource épuisée » 🟢 (#34).
- Après l'épuisement, les villageois partent vers la plus proche du même type, **où qu'elle soit sur la carte** 🟢 (#34, vérifié par les tests automatisés).

### Arbre
🟢 **En jeu**.

| Caractéristique | En jeu aujourd'hui 🟢 | Prévu | Source |
|---|---|---|---|
| Donne | Bois | — | |
| Quantité | 50 | — | |
| Nombre au départ | 15 | — | |
| Épuisé | Devient une souche, qui reste sur la carte et n'est plus ciblable | — | |
| Étapes de coupe | aucune | une entaille à 2/3 du bois restant, un arbre penché ou dégarni à 1/3 ; secousse à chaque coup ; chute en option 🔵 | #44 |
| Vie | immobile | feuillage dans le vent, oiseaux posés, feuilles qui tombent, copeaux à chaque coup 🔵 | #51 |
| Selon le climat | — | feuillus, palmiers, sapins ; feuilles d'automne, arbres nus en hiver 🔵 | #72 |
| Dangers | — | foudre pendant l'orage 🔵 ; arraché par la tornade 🔵 ; peut prendre feu autour d'un cratère 🔵 | #58, #75, #77 |
| Sangliers | — | les meutes vivent autour de certains arbres 🔵 | #42 |

**Apparence** 🟢 : `tree.png` et `tree_stump.png` (souche), 96 × 116, échelle 0,72.

### Rocher d'or
🟢 **En jeu**.

| Caractéristique | En jeu aujourd'hui 🟢 | Prévu | Source |
|---|---|---|---|
| Donne | Or | — | |
| Quantité | 50 | — | |
| Nombre au départ | 8 | — | |
| Épuisé | Devient un rocher vide, non ciblable | — | |
| Vie | immobile | scintillement discret, éclats à chaque coup 🔵 | #51 |

**Apparence** 🟢 : `gold_rock.png` et `gold_rock_empty.png`, 96 × 92, échelle 0,72.

### Carcasse
**Sprint 8** (#52), puis Sprint 12 pour le lapin et le cerf (#51).

| Caractéristique | Prévu |
|---|---|
| Donne | Nourriture 🔵 |
| Quantité | Sanglier 100, lapin 25, cerf 80 🔵 |
| Épuisée | Disparaît 🔵 |
| Récolte | Comme le bois et l'or ; quand elle est vide, le récolteur passe à la plus proche 🔵 |
| Apparence | Carcasse pleine, puis entamée ; villageois qui porte de la viande ; icône nourriture 🔵 |

### Buisson de baies
**Sprint 13** (#71).

| Caractéristique | Prévu |
|---|---|
| Donne | Nourriture, récoltée comme les arbres 🔵 |
| Placement | Quelques groupes près du départ 🔵 |
| Saisons | Plus abondant en été 🔵 |
| Quantité | ⚪ |
| Apparence | Buisson plein, puis vide 🔵 |

### Champ de ferme
**Sprint 13** (#71). Voir la [ferme](05-batiments.md#ferme).

### Carrière de pierre
**Sprint 10** (#70).

| Caractéristique | Prévu |
|---|---|
| Donne | Pierre, récoltée comme l'or 🔵 |
| Placement | Des rochers gris sur la carte, comme les rochers d'or 🔵 |
| Quantité, nombre | ⚪ |
| Apparence | Rocher plein, puis épuisé ; personnage qui porte de la pierre ; icône 🔵 |

### Filons d'or et de pierre
**Sprint 14** (#74). Le séisme ouvre des brèches dans le sol, et de nouveaux filons apparaissent le long des fissures 🔵. Quantité ⚪.

### Bois dispersé
**Sprint 14** (#75). La tornade disperse du bois déjà coupé le long de son passage : il n'y a plus qu'à le ramasser, sans abattre d'arbre 🔵. Quantité ⚪.

### Cratère de métal céleste
**Sprint 14** (#77). Les météorites laissent du métal céleste dans les cratères 🔵. Il se récolte comme l'or, mais il est rare 🔵. Quantité ⚪. Apparence : cratère avec du métal, icône 🔵.

### Opportunités du tsunami (propositions)
**Sprint 14** (#76), si la carte a une côte (#73) : bois flotté échoué, poissons et coquillages (nourriture), limon fertile qui rend les fermes plus productives un temps 🔵.

### Pêche
Idée pour plus tard, quand il y aura de l'eau (#71, #73).
