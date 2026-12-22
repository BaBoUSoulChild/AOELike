# Recette du zoom sur le personnage choisi — 21 décembre 2026

Demande du PO (décision 93) : un villageois choisi seul, d'un clic ou d'un tap, sa fiche s'ouvre ; la vue zoome à fond sur lui et le centre dans la place qui reste à droite de la fiche et du menu.

Recette dans Chromium (Playwright, 1280 × 720), mode Survie, nouvelle partie. Captures dans `/mnt/project-files/zoom-selection/`.

## Niveau A
93 fichiers, 2 481 vérifications vertes (passe parallèle). Nouveau : `test_zoom_on_select` (15 vérifications, coucou compris) ; `test_reveal_selection` passe désormais par une sélection sans clic.

## Niveau B

| Scénario | Observé | Résultat |
|---|---|---|
| Avant, version en ligne | Au clic, la caméra glisse seulement à l'horizontale, sans zoom ; le villageois finit près du bord droit (`avant-en-ligne.png`) | ❌ (demande) |
| B1 Clic | Version compilée de la branche : zoom 2,5, le villageois au milieu de la place à droite du menu « Construire » (`apres-zoom-centre.png`) | ✅ |
| B1b Coucou | Il lève la main et la fait aller et venir pendant le zoom ; sa bulle « Je vais bien ! » reste au-dessus de sa tête (`coucou-en-jeu.png`, `coucou-planche.png`) | ✅ |
| B1c Babil (22/12) | Une syllabe aiguë par image du geste, 8 en 1,3 s : `coucou-babil.mp4` (le geste et le son ensemble), `babil.ogg` ; joué au zoom par `test_zoom_on_select` | ✅ (à écouter par le PO) |
| B1d Dézoom (22/12) | Le coucou fini, la vue revient au zoom du départ, la villageoise toujours au milieu de la place à droite du menu (`apres-dezoom.png`) | ✅ |
| B1e Plus rapide (22/12) | Zoom en 0,4 s, coucou et babil finis 1,3 s après le clic, dézoom aussitôt : 1,8 s en tout (`rapide-avant-zoom-dezoom.png` : avant, pendant le coucou, après) ; 98 fichiers, 2 684 vérifications vertes | ✅ |
| B2 Tap | Joué par `test_zoom_on_select` | ✅ niveau A |
| B3 Rectangle, reprise de la caméra | Joué par `test_zoom_on_select` : pas de zoom au rectangle ; glisser arrête le zoom | ✅ niveau A |

## Points à surveiller
- Pas joué au doigt sur un vrai téléphone : à faire par le PO dans la version en ligne.
