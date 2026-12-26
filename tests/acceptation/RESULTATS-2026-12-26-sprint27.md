# Recette du sprint 27 (documentation, #313, 26/12)

Le sprint ne change ni le code du jeu, ni ses réglages, ni ses scènes : seulement la documentation, les textes de l'encyclopédie et un contrôle dans la CI.

| Contrôle | Résultat |
|---|---|
| `python3 -B tools/docs/check_docs.py` | aucune erreur : 480 liens, 678 fichiers cités, 621 articles, 128 prix et PV, 141 fiches, 203 scripts |
| Le contrôle voit bien une erreur : prix de la caserne faussé, puis PV du soldat faussés | les deux signalés, puis remis en place |
| `test_encyclopedia` (chiffres, liens, images des 83 articles) | 29 sur 29 |
| `test_narrator` et `test_narrator_place` | 60 sur 60 |
| `test_market`, `test_taxes` | 35 et 26, tous verts |
| Les quatre schémas de la page d'architecture, dessinés par Mermaid dans Chromium | ils s'affichent |

Non fait ici : la batterie complète, aux deux vitesses, qui passe sur la PR ; la lecture des articles dans le jeu, à l'écran (B1 du plan) ; l'affichage des schémas sur GitHub (B2).
