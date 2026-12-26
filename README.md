# AOELike — Edge of Empire

**Edge of Empire** (nom du jeu depuis la V1 ; le dépôt garde le nom AOELike) est un jeu de stratégie en temps réel (RTS) open source inspiré d'Age of Empires II et StarCraft, développé avec Godot 4 et jouable directement dans le navigateur.

**Jouer :** [babousoulchild.github.io/AOELike](https://babousoulchild.github.io/AOELike)

---

## Vision

AOELike est un RTS médiéval où l'on fait vivre un village. Les personnages vieillissent, se fatiguent, ont faim, progressent en pratiquant et disent ce qu'ils ressentent. Les bâtiments s'usent, le temps passe, la météo change, et des apocalypses menacent.

Le projet est pensé en civilisations : chaque civilisation est un pack (sprites, prénoms, textes) qui suit les mêmes règles de jeu. On commence avec les Bretons ; les Vikings, puis le Japon féodal, viendront ensuite.

## Ce qu'on peut jouer aujourd'hui

« Apprendre à jouer » guide une première partie en six étapes, une dizaine de minutes. Ensuite, cinq modes :

| Mode | Le but |
|---|---|
| **Histoire** | Suivre Ewen, « le jeune guerrier », en 21 quêtes, dans une ville déjà bâtie. La meilleure façon de découvrir le jeu. [En savoir plus](docs/15-mode-histoire.md) (la page raconte la fin) |
| **Survie** | Repousser des vagues de pillards, à pied et par la mer : 5 en Facile, 10 en Normale et en Difficile |
| **Conquête** | Détruire la caserne et l'écurie d'un camp ennemi qui attaque de plus en plus fort |
| **Village paisible** | Atteindre 20 habitants, 3 maisons et une ferme, sans ennemi |
| **Cataclysme** | Déclencher soi-même les apocalypses, une à la fois |

Dans tous les modes sauf l'Histoire et le Cataclysme, on perd si la Maison commune tombe. La partie s'enregistre toute seule dans le navigateur.

**Un village qui vit.** Villageois, artisans, soldats, archers et chevaliers récoltent, bâtissent, pêchent, s'entraînent et se battent. Ils vieillissent, ont faim, se fatiguent, tombent en mauvaise santé, progressent dans ce qu'ils pratiquent, et le disent. Trop mécontents, ils font grève ou s'en vont. Une naissance sur cent, ou davantage, est un intellectuel : il ne sait pas se battre, mais il cherche cent fois plus vite.

**Une grande carte.** 576 mètres de côté : forêts, collines, grottes, lacs, mer et îlots, avec le jour et la nuit, les saisons et la météo. L'or et la pierre sont loin du village.

**Bâtir et chercher.** Une vingtaine de bâtiments, souvent en bois ou en pierre au choix, qui s'usent et s'entretiennent. La bibliothèque débloque dix techniques, toutes médiévales : la forge du métal céleste, l'observatoire, la construction navale, la monnaie…

**Commercer.** Les prix du marché suivent l'offre et la demande, et s'effondrent quand la peur gagne. Avec la monnaie viennent un marchand de passage et les impôts, que l'on règle.

**L'eau.** Pêche à la ligne, barques, navires de transport et de guerre. L'ennemi aussi vient par la mer.

**Les apocalypses.** Séisme et sa faille, tornade, pluie de météorites, tsunami. Chacune a ses signes, sa parade et ce qu'elle laisse. Une sorcière les annonce, et ment parfois ; un astronome se trompe moins.

**Le son.** Musique 8 bits médiévale qui suit la partie, bruitages et sons de la nature, tous fabriqués par du code.

Un narrateur raconte la partie, et une encyclopédie de 83 articles explique chaque règle. Ce que chaque sprint a apporté est dans le [journal](docs/journal/README.md) ; chaque mois, une [lettre](docs/newsletter/README.md) fait le point.

Le jeu est pensé pour l'ordinateur ; téléphone et tablette sont en bêta. Feuille de route : [ticket #50](https://github.com/BaBoUSoulChild/AOELike/issues/50).

## Civilisations actuelles

| Civilisation | Statut |
|---|---|
| Bretons | En jeu, en développement |
| Vikings | Plus tard ([#91](https://github.com/BaBoUSoulChild/AOELike/issues/91)) |
| Japon féodal | Plus tard ([#91](https://github.com/BaBoUSoulChild/AOELike/issues/91)) |

## Documentation

La documentation de référence décrit chaque objet du jeu et toutes ses caractéristiques : [docs/README.md](docs/README.md).

- L'architecture du code, avec ses schémas et des recettes pour ajouter un bâtiment ou un personnage : [docs/14-architecture.md](docs/14-architecture.md).
- Les décisions prises et les questions ouvertes : [le registre](docs/11-points-a-clarifier.md).
- La passation pour le développement (où en est le projet, points à surveiller, conventions) : [docs/HANDOFF.md](docs/HANDOFF.md).
- Le journal, sprint par sprint : [docs/journal](docs/journal/README.md).
- Le plan des tests d'acceptation joués dans Chrome, et les résultats de chaque sprint : [tests/acceptation/](tests/acceptation/PLAN.md).
- Cette documentation est mise à jour à la fin de chaque sprint, dans un commit dédié de la PR du sprint.

Les textes du jeu se relisent et se corrigent sans toucher au code :
- ce que disent le narrateur et les personnages, et leurs prénoms : [resources/recits.cfg](resources/recits.cfg) ;
- l'encyclopédie du jeu, un fichier par article : [resources/encyclopedie/](resources/encyclopedie/) ;
- les caractéristiques des classes : [resources/classes.cfg](resources/classes.cfg) ;
- les autres réglages (bâtiments, carte, vagues, modes, météo…) : les fichiers `.cfg` de [resources/](resources/).

## Stack technique

- **Moteur :** Godot 4.3
- **Langage :** GDScript
- **Plateforme :** HTML5 (navigateur) via GitHub Pages
- **Son :** 8 bits, fabriqué par du code (`tools/music/` : `python3 -B tools/music/build.py`, avec numpy et ffmpeg), [détails](docs/13-musique-et-bruitages.md)
- **Graphismes :** Pixel art isométrique, doux et arrondi : décors façon Pop'n TwinBee, personnages façon Chrono Trigger ([direction artistique](docs/12-direction-artistique.md)) ; dessiné et validé dans l'atelier du projet (`tools/pixel-editor/`)

## Contribuer

- **Code / Game design :** Ouvre une Issue ou une Pull Request
- **Graphismes :** Consulte [CONTRIBUTING_ART.md](CONTRIBUTING_ART.md)

## Développement local

1. Installe [Godot 4.3](https://godotengine.org/download)
2. Clone le repo
3. Ouvre `project.godot` dans Godot
4. Lance avec F5

## Tests automatisés

Le dossier `tests/` contient les recettes automatisées : chaque fichier `test_*.gd` lance une vraie partie, joue des clics et des ordres, et vérifie le résultat. Elles tournent à chaque Pull Request (GitHub Actions) et peuvent se lancer à la main :

```
godot --headless --import
godot --headless res://tests/run_tests.tscn
```

Le bilan s'affiche à la fin (`TESTS OK` ou `TESTS EN ÉCHEC`). Sur GitHub, la batterie tourne deux fois : à pleine vitesse, puis en imitant un appareil lent (`--max-fps 20`), car un jeu peut se comporter autrement avec peu d'images par seconde. Pour un seul fichier : `-- --only=NOM` (par exemple `--only=upkeep`). Pour aller plus vite, `tests/run_parallel.sh` lance un Godot par fichier, six à la fois, comme la CI. Pour obtenir des captures d'écran, lancer sans `--headless` et ajouter `-- --shots=/un/dossier`. Le dossier `tests/` n'est pas inclus dans le jeu publié.

Le contrôle de la documentation (liens, fichiers cités, articles, prix et points de vie) ne demande que Python :

```
python3 -B tools/docs/check_docs.py
```

## Déploiement

Chaque push sur `main` déclenche automatiquement l'export HTML5 et le déploiement sur GitHub Pages via GitHub Actions.

---

*Projet open source — contributions bienvenues*
