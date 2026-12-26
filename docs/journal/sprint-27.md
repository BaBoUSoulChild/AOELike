# Sprint 27 : la documentation (#313, 26/12)

Demandé par le PO : « Prépare un sprint de documentation après le sprint 26. Audit général, histoire, fonctionnalité, architecture etc ». Une seule PR vers `main`, un commit par ticket. Aucune règle du jeu ne change. Retour au [journal](README.md).

## Ce qui est livré
- **#307, les erreurs et le contrôle** : une cinquantaine de lignes fausses ou dépassées corrigées dans les pages 01 à 09 et l'encyclopédie. `tools/docs/check_docs.py` compare la documentation au dépôt (liens, titres, fichiers cités, articles, prix, PV, fiches, scripts situés dans l'architecture) et tourne à chaque PR, avant les tests. Il a trouvé deux erreurs que la relecture n'avait pas vues : la ferme et l'abri avaient un prix en pierre, alors qu'ils ne se bâtissent qu'en bois.
- **#308, la passation** : de 207 Ko à moins de 20 Ko. L'historique est passé tel quel dans ce journal.
- **#309, l'architecture** : [la page 14](../14-architecture.md).
- **#310, les fonctionnalités** : les pages du jeu confrontées au code, un seul statut par ligne ; dans l'encyclopédie, les chiffres et les liens des 83 articles contrôlés, quatre articles corrigés.
- **#311, le mode Histoire** : [la page 15](../15-mode-histoire.md), sortie de la page 09.
- **#312, l'accueil du dépôt** : README, guide des graphistes, plan de recette, registre des décisions.

## Points à surveiller
- Le contrôle ne lit que ce qui a une forme connue : les tableaux de prix et de fiches, les « Produire … (coût) », les chemins entre accents graves. Une phrase libre peut encore vieillir.
- Dans `resources/vie.cfg` et les pages 02 à 06, un « mois » d'âge, de repas ou d'usure est une période de vie de 30 minutes, soit 6 mois du calendrier affiché. Le jeu est juste ; le mot prête à confusion.
