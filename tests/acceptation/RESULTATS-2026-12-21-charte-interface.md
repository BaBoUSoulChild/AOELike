# Recette de la charte dans toute l'interface — 21 décembre 2026

Demande du PO du 21/12 (décision 92) : habiller tous les écrans de la partie comme l'écran d'accueil. Pas de ticket.

Recette par `test_charte_jeu` avec captures (Godot sous écran virtuel, 1280 × 720, partie de test de 32 × 32). Captures dans `/mnt/project-files/charte-interface/` (une planche de six écrans : `planche.png`).

## Niveau A
93 fichiers, 2 485 vérifications en passe normale et 2 486 en passe lente (`--max-fps 20`), toutes vertes. Nouveau : `test_charte_jeu` (19 vérifications).

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| B1 Barres | Bandeau des ressources, boutons, date et ligne d'aide en voile prune, Philosopher, valeurs en or clair (`barres.png`) | ✅ |
| B2 Notifications et narrateur | Voile prune ; liseré et pastille de la couleur de la catégorie ; narrateur bordé d'or (`fiche_personnage.png`) | ✅ |
| B3 Fiches et « Construire » | Fiche d'un villageois, de la Maison commune, multi-sélection, menu « Construire » en voile prune (`fiche_*.png`, `multi_selection.png`) | ✅ |
| B4 Menu et pause | Parchemin, titre en Cinzel, filet d'or, interrupteurs or ou lilas, « Reprendre » en or ; bandeau Pause en voile bordé d'or (`menu.png`, `pause.png`) | ✅ |
| B5 Encyclopédie et chronique | Parchemin, intertitres en bois sombre, liens en bleu d'eau sombre, sommaire assorti (`encyclopedie.png`, `chronique.png`) | ✅ |
| B6 Fin de partie | Parchemin bordé d'or ou de brique, « Rejouer cette carte » en or (`fin_victoire.png`, `fin_defaite.png`) | ✅ |

## Défauts
Trouvés et corrigés pendant la recette :
- Les interrupteurs du menu prenaient le fond des boutons crème (une grande barre pour « Ambiance ») : cases et interrupteurs n'ont plus de fond de bouton.
- L'interrupteur allumé de Godot (blanc) disparaissait sur le parchemin : interrupteurs dessinés aux couleurs de la charte.

## Points à surveiller
- Restent à l'ancien style des images : anneaux de sélection, icônes du bandeau, portraits des boutons de production.
- Pas joué dans le navigateur ni sur téléphone : à faire par le PO dans la version en ligne.
