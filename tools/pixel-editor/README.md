# Atelier pixel art

Éditeur de sprites calé sur les dimensions, l'échelle et l'ancrage au sol
réels du jeu (villageois, arbre, rocher d'or, Town Center).

- Ouvrir `index.html` dans un navigateur : rien à installer.
- Le sprite actuel s'affiche en calque fantôme pour le retracer.
- L'aperçu « en jeu » pose le sprite sur une tuile 128×64 comme dans Godot.
- « Télécharger le PNG » produit un fichier aux dimensions exactes, à déposer
  dans `assets/shared/...` à la place de l'ancien.

## Régénérer la page

`index.html` est généré à partir de `template.html` : les sprites de
référence et leurs constantes (`SPRITE_SCALE`, `SPRITE_OFFSET`…) sont lus
dans `assets/` et dans les scripts GDScript. Après un changement de sprite ou
de constante :

```
python3 tools/pixel-editor/build.py
```

Modifier `template.html`, jamais `index.html` directement.

Le dossier `tools/` contient un `.gdignore` : Godot l'ignore entièrement.
