# Résultats des tests d'acceptation — audit de la V1, « lisibilité » — 17 décembre 2026

Version testée : branche `claude/project-thread-7rhnae`, export Web Godot 4.3 (sans threads),
Chromium desktop 1280 × 720 (rendu WebGL logiciel : la fluidité n'est pas mesurable ici),
souris et clavier, piloté par `tests/acceptation/pilote_chrome.js`. Premier lancement (écran
titre), une partie de Survie (départ, sélection, récolte), rechargement, le tutoriel. La
silhouette et l'écran de chargement ont été vus pendant leurs tickets (captures de test sous Xvfb
et Playwright). Captures dans le dossier `recette-audit-v1` des fichiers du projet.

## Niveau A — tests automatiques : 1 795 / 1 795 ✅

Passe complète sur la version finale des tickets : **77 fichiers, 1 795 vérifications, 0 échec**,
en passe normale comme en passe lente (`--max-fps 20`). Fichiers touchés :

| Fichier | Ce qu'il vérifie |
|---|---|
| action_icons | le zoom de départ 0,45 |
| map_gen | aucun grand arbre ni saule à 11 tuiles ou moins de la Maison commune |
| tutorial | 100 bois offerts, chantiers ×3, « Chantier : … % », toasts limités à 3, zone de la flèche, attente du glissement |
| notifications | un toast sur la flèche s'efface et laisse passer les clics ; glissement vers le lieu d'un toast |
| idle | la touche virgule fait glisser la vue (0,6 s), interrompue si le joueur reprend la caméra |
| berries | direction des baies (8 directions), toast, cercle sur la mini-carte |
| unit_stats | fiche courte, « Détails ▸ », tâche en mots, réglage gardé |
| upkeep | fondations « simples » ou « solides », bouton caché sans artisan |
| clock, climate, age | « Jour N · Mois · An », âge en jours le premier mois |
| tutorial_quit | bouton principal selon le premier lancement |
| far_view | silhouette d'un villageois caché par un arbre, bleue, retirée quand il sort |
| encyclopedia, narrator | articles relus (date avec le jour, Maison commune), texte des baies |

## Niveau B — scénarios dans Chrome

| Scénario | Ce qui a été vu | Verdict |
|---|---|---|
| B1 Bouton principal (#178) | Premier lancement : « Apprendre à jouer » plein et doré, phrase « Première partie ? » (`01-titre.png`). Après une partie : « Jouer » plein et doré, « Apprendre à jouer » encadré (`05-titre-ensuite.png`). | ✅ |
| B2 Départ (#166, #179, #175, #172) | Survie : la Maison commune et ses abords à l'écran, bandeau et boutons sur fond sombre, « Printemps · Jour 1 · Mois 1 · An 1 », toast « Des baies au sud-est » (les baies sont bien au sud-est de la Maison commune) (`02-depart.png`). | ✅ |
| B3 Fiche courte (#173) | Villageoise sélectionnée : PV, « Tâche : attend », humeur, « Détails ▸ » (`03-fiche-courte.png`) ; envoyée aux baies : « Tâche : récolte », icône du panier (`04-tache.png`). | ✅ |
| B4 Tutoriel (#169) | Départ à 300 bois et 70 or, cadre « 1 / 6 Cueillir des baies », flèche sur un villageois (`06-tutoriel.png`). | ✅ |
| B5 Silhouette (#168) | Villageois derrière un grand feuillage : silhouette bleue unie par-dessus (`silhouette.png`). | ✅ |
| B6 Chargement, nom (#177, #176) | Écran sombre, titre, barre dorée, en français, sans logo Godot (`chargement.png`). « Maison commune » dans les textes vus. | ✅ |

## Hors périmètre
- Le point 17 de l'audit (l'horloge semble plus lente que le temps réel) : à mesurer au
  chronomètre par le PO avant tout ticket.
- La fluidité réelle de la silhouette avec beaucoup d'habitants en forêt (rendu logiciel).
- Le tutoriel complet jusqu'au soldat : couvert par `test_tutorial` (niveau A).
