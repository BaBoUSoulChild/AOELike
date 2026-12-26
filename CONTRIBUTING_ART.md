# Appel à contribution — Graphiste Pixel Art Isométrique
## Projet : AOELike — Jeu de stratégie en temps réel open source

---

## 1. Présentation du projet

**AOELike** est un jeu de stratégie en temps réel (RTS) open source inspiré d'Age of Empires II et StarCraft, développé sous Godot 4 et distribué gratuitement via navigateur web (HTML5 / GitHub Pages).

Le projet est communautaire par nature : chaque civilisation est un pack indépendant (assets + code + config) que n'importe quel contributeur peut créer et soumettre. L'objectif est de construire un jeu extensible à l'infini, enrichi progressivement par des graphistes, développeurs et game designers du monde entier.

**Ambition :** Un RTS médiéval accessible et vivant, où chaque civilisation est un univers visuel autonome. On commence avec les **Bretons** ; les **Vikings**, puis le **Japon féodal**, viendront ensuite ([#91](https://github.com/BaBoUSoulChild/AOELike/issues/91)).

**Référence :** la [documentation du jeu](docs/README.md) décrit chaque objet, ses caractéristiques et les sprites attendus.

**Licence :** le code et les dessins sont publics, mais la licence du projet n'est pas encore choisie. Elle le sera avant d'accepter une contribution extérieure : ouvre d'abord une Issue.

**Plateforme :** Navigateur web (HTML5), potentiellement desktop ensuite.

---

## 2. Direction artistique

### Style général
- **Pixel art isométrique, doux et arrondi** (choix du PO du 19 décembre 2026, détaillé dans la [direction artistique](docs/12-direction-artistique.md)).
- Décors façon **Pop'n TwinBee** (Konami, 1993) : couleurs apaisantes, grands aplats clairs, ombres colorées, pas de noir, arbres en « sucettes ».
- Personnages façon **Chrono Trigger** (Square, 1995) : environ trois têtes de haut, silhouette propre à chaque métier, contour sombre mais teinté.
- Lisibilité d'un jeu de stratégie (Age of Empires II) : le décor reste calme, les unités ressortent.
- Un dessin est fait **à sa taille d'affichage** et montré à l'échelle 1 (voir la direction artistique, § 12.4).

### Règle fondamentale
Chaque civilisation possède son **propre langage visuel** (palette, matériaux, architecture, silhouettes d'unités). L'identification ami/ennemi en jeu se fait via un **overlay couleur joueur** superposé aux sprites, comme dans AOE2 — non par un code couleur imposé au design.

### Les civilisations
On commence avec les Bretons. Les Vikings, puis le Japon féodal, viendront ensuite : leur direction artistique est posée dès maintenant.

#### Civilisation 1 — Bretons (en jeu)
La palette du jeu, « Pop'n soir », est dans la [direction artistique](docs/12-direction-artistique.md#123-la-palette--popn-soir-). Le tableau donne l'esprit.

| Élément | Direction |
|---|---|
| Palette | Vert bocage, gris granit, brun chaume et chêne, bleu ardoise, touches d'ocre |
| Matériaux | Granit, bois de chêne, chaume, ardoise, laine et lin |
| Terrain | Bocage, landes, forêts de chênes ; plages de sable et lacs |
| Unités | Silhouettes trapues et terriennes, tuniques de laine ; chaque classe reconnaissable au premier coup d'œil (tablier et marteau de l'artisan, robe et chapeau de la sorcière) |
| Bâtiments | Longères en pierre ou en bois au toit de chaume, chapelle, moulin, forge |
| Mood | Rude, solidaire, terrien, nourri de légendes |

#### Civilisation 2 — Vikings (plus tard)
| Élément | Direction |
|---|---|
| Palette | Gris fer, brun bois sombre, bleu nordique profond, rouge sang |
| Matériaux | Bois brut, fer forgé, peaux, runes gravées |
| Terrain | Fjords, forêts denses, neige, brume maritime |
| Unités | Silhouettes massives, lourdes, expressives, imposantes |
| Bâtiments | Mead hall en rondins, longships à quai, tours en bois brut, forge |
| Mood | Brut, puissant, mythologique, nordique |

#### Civilisation 3 — Japon féodal (plus tard)
| Élément | Direction |
|---|---|
| Palette | Blanc, rouge torii, vert bambou et pin, or, gris pierre volcanique |
| Matériaux | Bois lacqué, papier washi, pierre taillée, soie, acier poli |
| Terrain | Montagnes brumeuses, cerisiers en fleur, rizières, bambouseraies |
| Unités | Silhouettes légères, précises, épurées, rapides |
| Bâtiments | Pagodes, torii, dojos, château (tenshu), jardins zen |
| Mood | Élégant, discipliné, spirituel, raffiné |

---

## 3. Spécifications techniques

### Outil de travail
Tous les sprites du jeu passent par **l'atelier du projet** (`tools/pixel-editor/`) : c'est là qu'ils sont retouchés et validés avant d'entrer dans le jeu. Claude y prépare des ébauches.

Tu peux dessiner avec Aseprite ou l'outil de ton choix, puis proposer ton PNG : il sera intégré et validé dans l'atelier.

### Résolutions

| Élément | Taille (px) | Notes |
|---|---|---|
| Tile de terrain | 128 × 64 | Isométrique standard, losange |
| Unité / personnage | 64 × 92 | Image de 64 × 92, pieds à la ligne 89 ; le personnage y fait environ 46 pixels de haut (villageois au nouveau style) |
| Chevalier (à cheval) | 96 × 100 | Ombre des sabots à la ligne 97 ; environ 74 pixels du sabot au casque (2,4 m), à l'échelle 1 |
| Arbre | 214 à 408 × 432 (arbre adulte) | À sa hauteur réelle, 30 pixels par mètre ; une image par espèce, taille et saison |
| Rocher, buisson | 132 × 126, 64 × 52 | |
| Bâtiment | 400 × 372 (maison, 3 × 3 tuiles), 800 × 780 (Maison commune, 6 × 6 tuiles) | À la taille de son emprise, échelle 1 |
| Icône UI | 64 × 64 | Ressources, boutons, portraits |

### Animations requises par unité
Le standard actuel du jeu :
- **8 directions** pour les humains (e, se, s, sw, w, nw, n, ne). Les animaux peuvent n'en dessiner que 5 (sud, sud-est, est, nord-est, nord) : les 3 autres s'obtiennent par effet miroir.
- **Bandes horizontales** : une bande par direction, avec ses images de même taille côte à côte (512 × 92 pour une marche de 8 images de 64 × 92). Les démarches de course et de charge mettent leurs 5 vues les unes sous les autres, dans un seul fichier.

| Animation | Images |
|---|---|
| Repos | 1 |
| Marche, course, charge | 8 (marche du chevalier : 4) |
| Attaque, outils | 6, dans des images de 96 × 92 |
| Coup reçu | aucune : le jeu fait clignoter et reculer le personnage |
| Mort | 4, puis le corps au sol |

> Les humains ont aussi la récolte (hache, pioche), le transport (bois, or…) et l'entraînement. Le détail par unité est dans la [documentation](docs/README.md).

### Structure de contribution
Aujourd'hui, les sprites du jeu sont rangés par type :
```
/assets
    /civilizations/bretons
        /units/<qui>          → personnages (villager/, artisan/…), avec leur portrait et leur tête de loin
        /buildings/<bâtiment> → bâtiments, leurs dégâts, leur neige et leurs animations
        /boats/<bateau>       → barques et navires
    /story/<qui>              → personnages, lieux et objets du mode Histoire (ewen/, bao/, herons/…)
    /shared                   → commun à toutes les parties
        /animals/<espèce>     → sanglier, cerf, lapin, et leurs petits
        /buildings            → chantiers et flammes
        /resources            → arbres, rochers (tree_chene_adulte.png, gold_rock.png…)
        /terrain  /world      → sols, grotte
        /fx  /ambience        → flèche, éclats, nuages, oiseaux
        /ui                   → icônes
        /audio                → musique et bruitages
```

> Le rangement est écrit dans un seul fichier, `resources/dessins.cfg` (le début du nom → le dossier), lu par le jeu (`scripts/art.gd`) et par les scripts de dessin (`tools/pixel-art/art_paths.py`). Un nouveau dessin s'y annonce ; `test_art_paths` signale les égarés. Les Vikings et le Japon féodal auront leur dossier à côté des Bretons ([#91](https://github.com/BaBoUSoulChild/AOELike/issues/91)).

### Contraintes techniques Godot 4
- Fond transparent (PNG avec canal alpha)
- Origine du sprite cohérente entre toutes les animations d'une même unité
- Bandes d'images de même taille, une par direction
- Palette de couleurs fixe par civilisation

---

## 4. Périmètre — ce qu'on cherche à créer ensemble

Tout ce que le jeu montre aujourd'hui a son dessin, en brouillon ou validé. On cherche surtout des regards pour le reprendre et l'améliorer, et de quoi ouvrir les civilisations suivantes.

### Terrain partagé
- En jeu : herbe selon les saisons, sentiers, sable, mer et lacs ; arbres, rochers, carrières, buissons, carcasses, cratères
- À dessiner : les sols et les arbres des autres climats (méditerranéen, tropical, désertique, nordique)

### Civilisation bretonne (en cours)
**Unités, en jeu :** Villageois, Artisan, Intellectuel, Soldat, Archer, Chevalier, Sorcière, Marchand
**Animaux, en jeu :** Sanglier, Lapin, Cerf, et leurs petits
**Bâtiments, en jeu :** tous ceux de la [page des bâtiments](docs/05-batiments.md)
**À dessiner :** des villageoises différentes des villageois ; l'abri en pierre ; une animation de transe pour la sorcière. Ce qui reste est tenu à jour dans la [direction artistique](docs/12-direction-artistique.md#126-ce-quil-reste-à-redessiner)

### Civilisations suivantes (plus tard)
Idées de départ, à revoir quand on attaquera chaque civilisation :
- **Vikings :** Villageois, Guerrier (hache), Archer, Berserker ; Maison commune, Caserne, Ferme, Tour de guet, Forge, Quai
- **Japon féodal :** Villageois, Samouraï, Archer (Yumi), Ninja ; Maison commune, Dojo, Rizière, Tour de guet, Forge, Sanctuaire

### UI de base (partagée)
- En jeu : icônes des ressources, portraits des unités (64 × 64 pixels), icônes des bâtiments
- Pour une nouvelle civilisation : ses portraits et ses icônes de bâtiments

Tu peux contribuer sur l'ensemble ou sur une seule partie — chaque élément est utile.

---

## 5. Profil idéal

- Intérêt pour le **pixel art isométrique** (exemples dans ton portfolio bienvenus)
- À l'aise avec **Aseprite** ou équivalent
- Sensibilité aux jeux de stratégie (connaissance d'AOE2, StarCraft ou similaires est un plus)
- Envie de poser une **charte graphique durable** : le travail sur la civilisation bretonne servira de référence à tous les contributeurs futurs
- Disponible pour des échanges ponctuels de validation

Débutants motivés bienvenus — la qualité de l'intention compte autant que l'expérience.

---

## 6. Pourquoi contribuer

- Ton nom et ton portfolio dans les **crédits du jeu**
- Tes assets deviennent le **standard visuel** suivi par tous les contributeurs futurs
- Un projet vivant, jouable dans le navigateur, avec des retours réguliers de vrais joueurs
- Liberté créative dans un cadre clair — la direction artistique est posée, pas figée
- Communauté accueillante, projet piloté avec méthode

---

## 7. Comment contribuer

1. Explore le repo : **github.com/babousoulchild/aoelike**
2. Ouvre une **Issue** pour te présenter et indiquer sur quoi tu veux travailler
3. On échange pour aligner les visions
4. Tu soumets une première ébauche (ex : un artisan breton) pour valider la direction
5. Pull Request → review → merge

Pas besoin de tout faire d'un coup. Une icône, un tile, une unité — chaque contribution compte.

---

*Document version 3.1 — 26 décembre 2026*
*Projet AOELike — github.com/babousoulchild/aoelike*
