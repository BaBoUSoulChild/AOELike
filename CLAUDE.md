# CLAUDE.md — AOELike

À lire avant toute tâche : `docs/HANDOFF.md` (où en est le projet, points à surveiller, conventions).
L'histoire des sprints est dans `docs/journal/`. Le « propriétaire » ci-dessous est le PO.

## Suivi commun des projets

Une page commune lit GitHub chaque matin et montre au propriétaire, pour tous ses projets, ce qui
l'attend, ce qui est en cours et la prochaine tâche. Elle n'est juste que si GitHub l'est.

- **Labels**, les mêmes dans tous les dépôts : `a-toi` (attend une action ou une décision du
  propriétaire), `en-cours` (posé au début d'une étape, retiré à la fin), `plus-tard`
  (volontairement reporté).
- **Prochaine étape** : la première case non cochée (`- [ ] …`) du corps de l'issue. Une action
  concrète, compréhensible après des semaines d'absence, qui commence par « Propriétaire : »
  quand c'est à lui d'agir.
- **À la fin de chaque tâche** : cocher ce qui est fait, vérifier la prochaine étape, mettre les
  labels à jour. S'il ne reste qu'une action du propriétaire, retirer `en-cours` et poser `a-toi`.
- **PR** : une PR ouverte et prête attend le propriétaire, sans label. La laisser en brouillon
  tant qu'elle n'est pas à relire.
- **Suite du travail** : toujours au moins une issue ouverte qui dit quoi faire ensuite.
- **Issue livrée** : écrire `Closes #N` dans la PR qui la termine, pour que GitHub ferme l'issue à
  la fusion. Une issue livrée mais restée ouverte fausse le suivi.

## Lettre mensuelle (`docs/newsletter/AAAA-MM.html`)

Rédigée le 1er de chaque mois sur le mois précédent. Si la lettre de ce mois existe déjà, la compléter
jusqu'au dernier jour au lieu d'en créer une autre.

- **Gabarit** : copier la lettre précédente (styles, polices, structure, mode sombre) et ne changer que
  le contenu. HTML autonome, sans ressource externe ; images en JPEG intégrées, 100 Ko au plus chacune.
  Numéroter (n° 1, 2…) et ajouter la ligne dans `docs/newsletter/README.md`.
- **Sections, dans cet ordre** : où en est le jeu ; la prochaine action du propriétaire, une seule ; le
  mois en chiffres ; les nouveautés par date et la liste complète des PR fusionnées ; les choix pris ;
  qui a fait quoi (lui, Claude) ; en cours ; ce qui l'attend (à essayer, à décider, avec une
  recommandation) ; le mois prochain ; pour reprendre après une pause.
- **Sources** : `git log` complet du mois (`git fetch --unshallow`, le clone est superficiel), PR et
  issues GitHub, `docs/HANDOFF.md`, `docs/journal/`, `docs/11-points-a-clarifier.md`, échanges du projet. Aucun chiffre
  inventé : dire quand une information manque.
- **Ton** : français simple, tutoiement, écrit pour quelqu'un qui revient après des semaines.
- **Dépôt public** : rien de personnel dans la lettre (proches, adresses, liens privés).
- Une PR par lettre, que le propriétaire fusionne.
