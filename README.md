# AOELike

Un jeu de stratégie en temps réel (RTS) open source inspiré d'Age of Empires II et StarCraft, développé avec Godot 4 et jouable directement dans le navigateur.

**Jouer :** [babousoulchild.github.io/AOELike](https://babousoulchild.github.io/AOELike)

---

## Vision

AOELike est un RTS médiéval où l'on fait vivre un village. Les personnages vieillissent, se fatiguent, ont faim, progressent en pratiquant et disent ce qu'ils ressentent. Les bâtiments s'usent, le temps passe, la météo change, et des apocalypses menacent.

Le projet est pensé en civilisations : chaque civilisation est un pack (sprites, prénoms, textes) qui suit les mêmes règles de jeu. On commence avec les Bretons ; les Vikings, puis le Japon féodal, viendront ensuite.

## Civilisations actuelles

| Civilisation | Statut |
|---|---|
| Bretons | En jeu, en développement |
| Vikings | Plus tard ([#91](https://github.com/BaBoUSoulChild/AOELike/issues/91)) |
| Japon féodal | Plus tard ([#91](https://github.com/BaBoUSoulChild/AOELike/issues/91)) |

## Documentation

La documentation de référence décrit chaque objet du jeu et toutes ses caractéristiques : [docs/README.md](docs/README.md).

Les textes du jeu se relisent et se corrigent sans toucher au code :
- ce que disent le narrateur et les personnages, et leurs prénoms : [resources/recits.cfg](resources/recits.cfg) ;
- l'encyclopédie du jeu, un fichier par article : [resources/encyclopedie/](resources/encyclopedie/) ;
- les caractéristiques des classes : [resources/classes.cfg](resources/classes.cfg).

## Stack technique

- **Moteur :** Godot 4.3
- **Langage :** GDScript
- **Plateforme :** HTML5 (navigateur) via GitHub Pages
- **Graphismes :** Pixel art isométrique, dessiné et validé dans l'atelier du projet (`tools/pixel-editor/`)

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

Le bilan s'affiche à la fin (`TESTS OK` ou `TESTS EN ÉCHEC`). Sur GitHub, la batterie tourne deux fois : à pleine vitesse, puis en imitant un appareil lent (`--max-fps 20`), car un jeu peut se comporter autrement avec peu d'images par seconde. Pour obtenir des captures d'écran, lancer sans `--headless` et ajouter `-- --shots=/un/dossier`. Le dossier `tests/` n'est pas inclus dans le jeu publié.

## Déploiement

Chaque push sur `main` déclenche automatiquement l'export HTML5 et le déploiement sur GitHub Pages via GitHub Actions.

---

*Projet open source — contributions bienvenues*
