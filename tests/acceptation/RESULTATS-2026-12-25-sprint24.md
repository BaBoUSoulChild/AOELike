# Recette du sprint 24 (#193, #78, #48, 25/12)

| Contrôle | Résultat |
|---|---|
| Batterie complète, sur les trois tickets réunis | 130 fichiers, tout est vert : 3 749 vérifications en normal, 3 749 à 20 images par seconde |
| `test_palisade` : pose en ligne, porte, brèches | 34 sur 34 |
| `test_observatory` : l'astronome, l'annonce, la zone | 32 sur 32 ; sur 500 apocalypses simulées, aucune ratée, et environ une alerte sur dix fausse |
| `test_loaded_walk` : la marche avec une charge | 9 sur 9 |
| Liens de la documentation | valides |

Après la batterie complète, une seule retouche du code : le narrateur dit le prix de toute la ligne posée, et non d'un seul tronçon. Les tests concernés (`test_palisade`, `test_dike`, `test_construction`, `test_narrator`) ont été relancés : verts.

## Dans Chromium (export Web, 1280 × 720, Village paisible)
- Le menu « Construire » défile à la molette et montre la palissade, sa porte et l'observatoire, grisé tant que l'Astronomie n'est pas découverte.
- Palissade tirée au cliquer-glisser : l'aperçu suit, l'aide dit « 9 tronçons, 90 bois », le stock passe de 200 à 110 bois, et les trois villageois se répartissent sur la ligne.
- Aucune erreur de script dans la console ; les avertissements WebGL « Framebuffer is incomplete » étaient déjà là avant ce sprint.

## À l'œil, sur les images des tests
- L'observatoire et ses quatre états, la zone en tirets et son texte, les sept charges portées dans les huit directions.
- L'animation de l'observatoire (ajoutée le 25/12) : la lunette au repos sans astronome, en mouvement avec lui ; la sphère armillaire tourne et l'étoile scintille.
- Le compte à rebours dans le HUD (ajouté le 25/12), en 960 × 540, la taille d'un téléphone : barre jaune, orange puis rouge, sans rien couvrir ; le nombre d'habitants baisse quand ils sortent de la zone.

## Pas vérifié
- L'observatoire n'a pas été joué dans le navigateur : il faut d'abord une longue recherche. Il est couvert par les tests et par le film du sprint, tournés dans le jeu.
- Rien n'a été essayé sur un vrai téléphone : tracer une palissade et faire défiler le menu au doigt, étape B4, pour le PO.
- La fluidité avec beaucoup de pillards bloqués devant une enceinte fermée n'a pas été mesurée.
