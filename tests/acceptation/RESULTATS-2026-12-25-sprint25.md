# Recette du sprint 25 (#91, #87, #59, 25/12)

| Contrôle | Résultat |
|---|---|
| Batterie complète, sur les trois tickets réunis | 136 fichiers, tout est vert : 3 894 vérifications en normal, 3 894 à 20 images par seconde |
| `test_art_paths` : chaque dessin à sa place | vert ; les 881 dessins déplacés sont identiques, au bit près |
| `test_currency` : frapper, le marchand, les échanges, la sauvegarde | 35 sur 35 |
| `test_ambient_sound` : l'heure, le temps, la saison, le danger, le volume | 26 sur 26 |
| Liens de la documentation | valides |

## Dans Chromium (export Web, 1280 × 720)
- L'écran titre, une Survie et le mode Histoire se lancent ; aucun dessin ne manque et aucune erreur de script n'apparaît dans la console.
- Le volume « Nature » est dans les Réglages de l'écran titre et dans le menu de la partie, sur la même ligne que la musique et les bruitages.
- Le son, mesuré à la sortie du navigateur, musique et bruitages coupés : les oiseaux par beau temps (0,01 à 0,02), le vent fort (0,09), le brouillard muet, la pluie (0,06), et le silence complet dès que la partie est en pause. La musique, elle, est autour de 0,2.

## À l'œil, sur les images et le film des tests
- Le marchand et son âne dans les cinq vues, leur arrivée, leur place devant le marché, de jour, de nuit et sous l'orage.
- La fiche du marché avec ses offres et le trésor dans le bandeau tiennent en 960 × 540, la taille d'un téléphone.

## Pas vérifié
- Le marchand n'a pas été joué dans le navigateur : il faut d'abord la forge, puis la Monnaie. Il est couvert par les tests et par le film, tourné dans le jeu.
- La qualité des sons : Claude mesure qu'ils sortent, mais ne les entend pas. C'est au PO d'en juger (étape B4).
- Rien n'a été essayé sur un vrai téléphone.
