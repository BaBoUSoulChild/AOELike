# 11. Points à clarifier

[← Sommaire](README.md)

En rassemblant toutes les décisions, quelques contradictions et quelques trous sont apparus. Chaque question vient avec une recommandation : il suffit de répondre « oui » ou de corriger. Une fois tranchée, la réponse est reportée dans les pages concernées, puis la question est retirée d'ici.

## Questions pour le PO

<a id="q1"></a>
### Q1. Les civilisations du README
**Constat.** Le `README.md` décrit un projet de « packs de civilisations », « du médiéval humain à l'extraterrestre », et présente des civilisations « Vikings » et « Japon féodal », « en développement ». Le `CONTRIBUTING_ART.md` décrit leur direction artistique et cite Aseprite, alors que les dessins passent aujourd'hui par l'atelier du projet. Or le PO a décidé : Moyen Âge, prénoms uniquement bretons, pas d'époques.

**Recommandation.** Mettre ces deux fichiers à jour pour décrire le cadre actuel : un village médiéval breton, avec l'atelier comme outil de dessin. Les civilisations sont retirées, ou gardées comme idée lointaine dans le Backlog.

<a id="q2"></a>
### Q2. La force de récolte du villageois
**Constat.** La fiche (#62) donne au villageois une force de récolte de 5. Le jeu en ligne lui fait récolter 10 à chaque coup. Si l'on branche la fiche telle quelle, le villageois récoltera deux fois moins vite qu'aujourd'hui.

**Recommandation.** Doubler la colonne « Récolte » de la fiche, pour garder le rythme actuel : villageois 10, artisan 4, soldat 2, chevalier 2. La force de récolte est alors directement la quantité par coup.

<a id="q3"></a>
### Q3. La population maximale
**Constat.** La population est bloquée à 10, et rien ne permet de l'augmenter. Avec des chevaliers qui prennent 2 places, des artisans, une sorcière et des chercheurs, le village sera vite à l'étroit. Aucun ticket ne traite ce point.

**Recommandation.** Une **maison** à construire, qui ajoute 5 places, avec un plafond général (par exemple 50). Proposition de coût : 30 bois. Elle entrerait au Sprint 10 avec la construction (#53).

<a id="q4"></a>
### Q4. Temps réel ou calendrier ?
**Constat.** Certaines règles comptent en minutes réelles : l'usure des bâtiments (−1 % par minute pour le bois), la fatigue, l'entraînement. D'autres comptent en mois de jeu : l'âge, la santé, l'alimentation. Or la vitesse de jeu change la durée du mois (15, 30 ou 60 minutes). En vitesse lente, un bâtiment en bois s'use donc en moins de deux mois, contre sept en vitesse rapide.

**Recommandation.**
- Tout ce qui se joue à l'échelle d'une action reste en temps réel : récolte, construction, production, fatigue, entraînement.
- Tout ce qui se joue sur la durée suit le calendrier : âge, santé, alimentation, et **l'usure des bâtiments**.
- L'usure devient : bois −30 % par mois, pierre −12 % par mois. C'est exactement la valeur actuelle en vitesse normale.

<a id="q5"></a>
### Q5. Le cumul des bonus et des malus
**Constat.** Plusieurs règles modifient les forces : nuit, fatigue, santé, humeur, pluie, neige, armes célestes. Il n'est pas dit comment elles se cumulent.

**Recommandation.** Les appliquer l'une après l'autre, en multipliant. Exemple : la nuit (−10 %) et 80 % de fatigue (−30 %) donnent 0,9 × 0,7 = 0,63, soit −37 %. Avec un plancher : jamais moins d'un quart de la valeur normale.

<a id="q6"></a>
### Q6. Garçons et filles
**Constat.** La liste des prénoms bretons compte des garçons et des filles, mais rien ne dit comment le jeu choisit, ni si l'apparence change.

**Recommandation.** Chaque humain reçoit au hasard un prénom de garçon ou de fille, une chance sur deux, quelle que soit sa classe. L'apparence reste la même au début ; des variantes viendront plus tard dans l'atelier.

<a id="q7"></a>
### Q7. Comment obtenir la sorcière
**Constat.** La sorcière est « là dès le début » et vit dans une hutte, qui est un bâtiment à construire. Ni le coût de la hutte, ni la façon dont la sorcière arrive ne sont fixés.

**Recommandation.** La hutte se construit dès le début de la partie, pour 75 bois. Une fois finie, on y produit une sorcière : 50 or, 1 place, une seule par hutte.

<a id="q8"></a>
### Q8. Abri, digues et fondations renforcées : avec ou sans recherche ?
**Constat.** Les tickets d'apocalypses (#60, #74, #76, Sprint 14) rendent ces parades disponibles directement. Mais la recherche (#85, Sprint 16) les liste comme des techniques à débloquer. Si elles demandent la recherche, les apocalypses du Sprint 14 n'auront pas de parade avant le Sprint 16.

**Recommandation.** Une version simple est disponible dès le début : un abri en bois, une digue de terre, des fondations renforcées par un artisan. La technique de la bibliothèque les **améliore** : abri en pierre plus grand, digue plus solide, renfort moins cher.

<a id="q9"></a>
### Q9. Les animaux : espérance de vie et chasse
**Constat.** Les animaux meurent de vieillesse, mais leur espérance de vie n'est pas fixée. Leur vitesse non plus. Or les lapins et les cerfs s'enfuient, et les humains ne combattent qu'au corps à corps : s'ils courent plus vite, on ne pourra jamais les chasser.

**Recommandation.**
- Même espérance de vie que les humains : 8 à 12 mois.
- Lapin 130 px/s, cerf 140 px/s, mais ils ne fuient que sur environ 3 tuiles, puis s'arrêtent pour brouter. Un chasseur finit donc par les rattraper.

<a id="q10"></a>
### Q10. Les coûts et les points de vie des autres bâtiments
**Constat.** Seuls le Town Center, la caserne et l'écurie ont un coût. Aucun bâtiment, sauf le Town Center, n'a de points de vie.

**Recommandation**, en version bois. La version pierre suit la règle de #70 : environ 1/3 de bois et 2/3 de pierre, pour 25 % de plus, et des PV ×1,5. L'or reste inchangé.

| Bâtiment | Coût proposé | PV proposés |
|---|---|---|
| Town Center (référence) | 200 bois | 600 |
| Caserne | 225 bois et 50 or (déjà proposé) | 450 |
| Écurie | 250 bois et 125 or (déjà proposé) | 500 |
| Maison (si Q3 = oui) | 30 bois | 100 |
| Ferme | 60 bois | 100 |
| Hutte de sorcière | 75 bois | 150 |
| Abri | 100 bois | 300 |
| Marché | 175 bois | 350 |
| Forge | 150 bois et 50 or | 350 |
| Bibliothèque | 200 bois et 100 or | 400 |
| Observatoire (pierre seulement) | 100 bois, 250 pierre et 100 or | 600 |
| Digue (par tuile) | 30 pierre | 200 |

<a id="q11"></a>
### Q11. Un seul point de dépôt ?
**Constat.** Toutes les ressources se déposent au Town Center. Aucun ticket ne prévoit d'autre dépôt (camp de bûcherons, mine…).

**Recommandation.** Garder le Town Center comme seul dépôt tant que la carte fait 20 × 20 tuiles. On en reparlera si la carte s'agrandit.

<a id="q12"></a>
### Q12. La durée des toasts de récolte
**Constat.** Le ticket #61 pose encore une question : les toasts de récolte, très fréquents, restent-ils 30 secondes comme les alertes ?

**Recommandation.** Oui, 30 secondes pour tous, comme demandé, avec le regroupement des messages identiques pour éviter l'avalanche.

## Écarts connus entre le jeu et les décisions
Ce que fait le jeu en ligne aujourd'hui et qui ne correspond pas encore aux décisions. Tous sont couverts par un ticket, sauf les deux derniers.

| Le jeu aujourd'hui | Ce qui est décidé | Ticket |
|---|---|---|
| Un clic droit sur le feuillage d'un arbre donne un déplacement : seule la tuile au pied est cliquable. | Tout le dessin est cliquable. | #33 |
| Le Town Center ne se sélectionne que par sa tuile au sol, et sa sélection est une teinte jaune. | Clic sur tout le bâtiment ; anneau au sol. | #33 |
| Des villageois s'arrêtent après l'épuisement d'une ressource, ou ignorent un ordre de récolte. | Ils repartent vers la ressource la plus proche ; un ordre valide est toujours suivi. | #34 |
| Un villageois peut être dessiné sur le toit du Town Center. | Derrière le bâtiment, il est caché. | #35 |
| La zone sans ressource est autour du centre de la carte, pas du Town Center ; une ressource peut rester sous l'interface ; l'extérieur de la carte est gris. | Aucune ressource collée au Town Center ni sous l'interface ; extérieur d'une couleur unie sombre. | #36 |
| Les villageois s'empilent au même endroit. | Ils se répartissent et restent faciles à sélectionner. | #63 |
| Une seule ligne de texte sert à tout. | Zone d'instructions et toasts de 30 s. | #61 |
| Les chiffres (vitesse, récolte…) sont écrits dans le code. | Une fiche de données par classe. | #62 |
| Les 3 villageois de départ apparaissent au centre de la carte, à 5 tuiles du Town Center. | **Aucun ticket.** Proposition : les faire apparaître autour du Town Center, dans le cadre de #36. | — |
| Un villageois qui reçoit un ordre de déplacement perd ce qu'il porte. | **Aucun ticket.** Proposition : il garde sa charge et la dépose au prochain passage au Town Center, dans le cadre de #34. | — |
