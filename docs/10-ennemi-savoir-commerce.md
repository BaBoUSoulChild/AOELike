# 10. L'ennemi, le savoir et le commerce

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

## 10.1 L'ennemi (Sprint 15, #56)

### Les factions
| Faction | Qui | Couleur |
|---|---|---|
| Joueur | le village | bleu 🔵 (décision 55) |
| Sauvage | sangliers, lapins, cerfs | — |
| Ennemi | soldats et chevaliers adverses | une couleur d'équipe, par recoloration automatique 🔵 |
| Allié | à terme, un village qui joue avec le joueur (#93) | une couleur d'équipe |

On n'attaque pas sa propre faction 🔵 (#39).

### Trois étapes
🔵 Décidé par le PO.

| Étape | Ce que c'est | Victoire | Défaite | Ticket |
|---|---|---|---|---|
| 1. Vagues d'attaque | Pas de village ennemi : des groupes apparaissent au bord de la carte et marchent sur le village. Mode « survie ». | Survivre à un nombre de vagues (10 🔵) | Perdre le Town Center | #79 |
| 2. Camp ennemi | Un camp à l'opposé de la carte produit les vagues, sans économie, gardé par quelques gardes. | Détruire tous ses bâtiments de production | Perdre le Town Center | #80 |
| 3. Vraie IA | Un village ennemi qui joue avec les mêmes règles que le joueur. | Détruire le Town Center adverse | Perdre le Town Center | #81 (Backlog) |

🔵 Les étapes 1 et 2 forment le MVP : des ennemis préconfigurés. Le but reste la symétrie d'Age of Empires II : chaque camp, joueur, ennemi ou allié, joue avec les mêmes unités, les mêmes bâtiments et les mêmes règles. Un camp est tenu par une IA, et plus tard peut-être par un autre joueur (#81, #93). Le socle des factions (#56) doit donc rester générique : pas de règle écrite pour « l'ennemi » seulement.

### Les vagues (#79)
🔵 Proposé, à régler.

| Règle | Valeur |
|---|---|
| Première vague | après 10 minutes |
| Rythme | une vague toutes les 5 minutes, de plus en plus forte : 2 soldats, puis 4, puis des chevaliers… |
| Annonce | un toast donne le côté et le temps restant : « Une vague ennemie approche par l'est » |
| Comportement | les ennemis attaquent les personnages et les bâtiments qu'ils rencontrent |
| Cible stratégique | la bibliothèque, dont la destruction arrête la recherche 🔵 |
| Difficulté | facile, normale, difficile |

### La vraie IA (#81)
🔵 Proposé, à régler.

- Décisions en couches : économie, construction, stratégie militaire.
- Mêmes règles que le joueur : âge, fatigue, santé, entretien, apocalypses, renouvellement des anciens.
- Elle vise la bibliothèque du joueur et protège la sienne.
- Pas de triche au niveau normal.

## 10.2 Recherche et développement
**Sprint 16** (#85). Le lieu du savoir est la [bibliothèque](05-batiments.md#bibliothèque) 🔵.

| Règle | Valeur | Statut |
|---|---|---|
| Époque | Toutes les techniques restent médiévales. | 🔵 |
| Chercheurs | Des personnages y travaillent ; la recherche avance selon leur intelligence et leur donne de l'expérience. | 🔵 |
| Coût | Chaque recherche coûte des ressources et du temps. | 🔵 |
| Bibliothèque détruite | La recherche s'arrête ; rien n'est perdu ; elle reprend à la reconstruction. | 🔵 |
| Annonce | Le narrateur annonce chaque découverte et ce qu'elle change. | 🔵 |
| Affichage | Un panneau montre l'arbre des techniques, la recherche en cours et sa progression. | 🔵 |

### Les premières techniques
🟡 Proposé, à régler.

| Technique | Ce qu'elle débloque | Coût, durée |
|---|---|---|
| Forge du métal céleste | armes et armures en métal céleste (#86) | ⚪ |
| Monnaie | pièces en métal céleste, puis commerce (#87) | ⚪ |
| Astronomie | l'observatoire (#78) | ⚪ |
| Fondations renforcées | renfort moins cher contre les séismes (#74) 🔵 | ⚪ |
| Digues | digue plus solide contre les tsunamis (#76) 🔵 | ⚪ |
| Abris | abri en pierre plus grand, contre les tornades et les météorites (#60) 🔵 | ⚪ |
| Médecine | meilleure guérison et meilleure santé (#68) | ⚪ |
| Agriculture | fermes plus productives (#71) | ⚪ |
| Outils | récolte plus rapide | ⚪ |

🔵 Fondations renforcées, digues et abris existent dès le début dans une version simple. Ces trois techniques les **améliorent** au lieu de les débloquer.

## 10.3 Monnaie et commerce
**Backlog** (#87).

| Élément | Règle | Statut |
|---|---|---|
| Pièces | Frappées en métal céleste, grâce à la technique « Monnaie ». | 🔵 |
| Trésor du village | Un compteur de pièces dans le bandeau. | 🔵 |
| Salaires | Aucun : les personnages n'ont pas d'argent et ne sont pas payés. | 🔵 |
| Marché local | Échanger des ressources contre des pièces, et inversement. Prix selon l'offre et la demande. | 🔵 principe · 🔵 prix |
| Marchands de passage | Une caravane arrive par le bord de la carte avec des marchandises rares, puis repart. Elle peut être attaquée ; il faut parfois l'escorter. | 🔵 principe · 🟡 détail |
| Autres villages | Échanges par caravanes, après le marché et les marchands. | 🔵 principe · 🟡 ordre |
| Impôts | Chaque échange rapporte une part au trésor. Niveau réglable de 0 à 30 %, 10 % par défaut. Des impôts lourds rendent le village mécontent. | 🔵 réglable et effet sur l'humeur · 🔵 valeurs |
| Usage du trésor | Acheter aux marchands et aux autres villages ; financer de grands projets (recherches coûteuses, recrues). | 🔵 |
