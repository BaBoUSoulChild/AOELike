# 11. Points à clarifier

[← Sommaire](README.md)

Les questions qui apparaissent au fil des sprints sont rassemblées ici, chacune avec une recommandation. Une fois tranchée, la réponse est reportée dans les pages concernées et dans les tickets, puis la question rejoint le journal des décisions plus bas.

## Questions ouvertes
Aucune pour l'instant.

## Journal des décisions

### 13 décembre 2026 : les 12 questions de la première version
Le PO a validé toutes les recommandations. Pour la première, il a précisé : on commence avec les Bretons, puis viendront les Vikings et le Japon féodal.

| # | Question | Décision | Où c'est reporté |
|---|---|---|---|
| 1 | Les civilisations du README | On commence avec les **Bretons** ; les Vikings, puis le Japon féodal, viendront ensuite. Le `README.md` et le `CONTRIBUTING_ART.md` sont mis à jour, avec l'atelier comme outil de dessin. | [Cadre](01-cadre-et-principes.md), #91 |
| 2 | La force de récolte | C'est la quantité récoltée par coup. La colonne est doublée : villageois 10, artisan 4, soldat 2, chevalier 2. | [Caractéristiques](02-caracteristiques.md#22-valeurs-de-départ-par-classe), #62 |
| 3 | La population maximale | Une maison ajoute 5 places, jusqu'à 50 au total ; 30 bois. | [Bâtiments](05-batiments.md#maison), #90 |
| 4 | Temps réel ou calendrier | L'âge, la santé, l'alimentation et l'usure suivent le calendrier ; les actions restent en temps réel. Usure : bois −30 % par mois, pierre −12 % par mois. | [Temps](07-carte-temps-monde.md#72-le-calendrier-et-les-vitesses-de-jeu-57), #55, #57 |
| 5 | Le cumul des bonus et malus | Ils se multiplient, avec un plancher à un quart de la valeur normale. | [Formules](02-caracteristiques.md#25-formules), #62 |
| 6 | Garçons et filles | Une chance sur deux pour chaque humain, quelle que soit la classe ; même apparence au début. | [Humains](03-humains.md), #83 |
| 7 | Obtenir la sorcière | Hutte à 75 bois dès le début ; sorcière à 50 or, 1 place, une par hutte. | [Bâtiments](05-batiments.md#hutte-de-sorcière), #78 |
| 8 | Abri, digues, fondations renforcées | Une version simple dès le début ; les techniques de la bibliothèque les améliorent. | [Apocalypses](08-apocalypses.md), [Savoir](10-ennemi-savoir-commerce.md#102-recherche-et-développement), #60, #74, #76, #85 |
| 9 | Les animaux | Espérance de vie de 8 à 12 mois ; lapin 130 px/s, cerf 140 px/s, fuite sur environ 3 tuiles. | [Animaux](04-animaux.md), #51, #69 |
| 10 | Coûts et PV des bâtiments | Le tableau proposé est validé. | [Bâtiments](05-batiments.md#coûts-et-points-de-vie), #53 |
| 11 | Un seul point de dépôt | Le Town Center, tant que la carte fait 20 × 20 tuiles. | [Ressources](06-ressources.md#61-les-stocks-du-village), #53 |
| 12 | Durée des toasts de récolte | 30 secondes pour tous, avec le regroupement des messages identiques. | [Interface](09-interface-et-recits.md), #61 |

Les deux écarts du jeu sans ticket ont aussi été rattachés : le villageois garde sa charge quand on le déplace (#34), et les villageois de départ apparaissent autour du Town Center (#36).

## Écarts connus entre le jeu et les décisions
Ce que fait le jeu en ligne aujourd'hui et qui ne correspond pas encore aux décisions. Tous sont couverts par un ticket.

| Le jeu aujourd'hui | Ce qui est décidé | Ticket |
|---|---|---|
| Un clic droit sur le feuillage d'un arbre donne un déplacement : seule la tuile au pied est cliquable. | Tout le dessin est cliquable. | #33 |
| Le Town Center ne se sélectionne que par sa tuile au sol, et sa sélection est une teinte jaune. | Clic sur tout le bâtiment ; anneau au sol. | #33 |
| Des villageois s'arrêtent après l'épuisement d'une ressource, ou ignorent un ordre de récolte. | Ils repartent vers la ressource la plus proche ; un ordre valide est toujours suivi. | #34 |
| Un villageois qui reçoit un ordre de déplacement perd ce qu'il porte. | Il garde sa charge et la dépose au prochain passage au Town Center. | #34 |
| Un villageois peut être dessiné sur le toit du Town Center. | Derrière le bâtiment, il est caché. | #35 |
| La zone sans ressource est autour du centre de la carte, pas du Town Center ; une ressource peut rester sous l'interface ; l'extérieur de la carte est gris. | Aucune ressource collée au Town Center ni sous l'interface ; extérieur d'une couleur unie sombre. | #36 |
| Les 3 villageois de départ apparaissent au centre de la carte, à 5 tuiles du Town Center. | Ils apparaissent autour du Town Center. | #36 |
| Les villageois s'empilent au même endroit. | Ils se répartissent et restent faciles à sélectionner. | #63 |
| Une seule ligne de texte sert à tout. | Zone d'instructions et toasts de 30 s. | #61 |
| Les chiffres (vitesse, récolte…) sont écrits dans le code. | Une fiche de données par classe. | #62 |
| La population est bloquée à 10. | Le Town Center donne 10 places, chaque maison 5 de plus, jusqu'à 50. | #90 |
