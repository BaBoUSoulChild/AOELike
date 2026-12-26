# Documentation de référence d'AOELike

Ce dossier décrit **chaque objet du jeu et toutes ses caractéristiques**, pour la civilisation bretonne, la première (#91) : ce qui est déjà en jeu, ce que le PO a décidé, et ce qui reste proposé ou à définir. C'est la référence commune du PO et du développement : en cas de doute sur une règle ou un chiffre, c'est ici qu'on vérifie.

État : à jour au 26 décembre 2026, avec le [sprint 26](journal/sprints-24-a-26.md#sprint-26--prix-et-impôts-314-2612) : le [cours des ressources](10-ennemi-savoir-commerce.md#le-cours-des-ressources-sprint-26), le [krach](10-ennemi-savoir-commerce.md#le-krach-sprint-26) et les [impôts](10-ennemi-savoir-commerce.md#les-impôts-sprint-26) (#87), avec le [sprint 25](journal/sprints-24-a-26.md#sprint-25--ranger-et-commercer-297-2512) : la [monnaie et le marchand de passage](10-ennemi-savoir-commerce.md#103-monnaie-et-commerce) (#87), les [sons de la nature](13-musique-et-bruitages.md#135-bis-la-nature-sprint-25) (#59) et les dessins rangés par civilisation (#91), avec le [sprint 24](journal/sprints-24-a-26.md#sprint-24--défendre-et-prévoir-292-2512) : la [palissade du village](05-batiments.md#palissade) (#193), l'[observatoire](05-batiments.md#observatoire) (#78) et la marche animée avec une charge (#48), avec les gros boutons « Poser » et « Annuler » au doigt (#207), le [limon fertile](05-batiments.md#ferme) (#285) et les [coquillages](06-ressources.md#opportunités-du-tsunami) (#286) après un tsunami, avec la [fluidité d'une grande ville](journal/marine-et-histoire.md#la-fluidité-dune-grande-ville-259-2212) et de la vitesse rapide (#261), avec le [mode Histoire](09-interface-et-recits.md#le-mode-histoire) et le coucou d'Ewen à chaque quête (#264) et son chiot Bao (#266), les bannières précises et la musique des quêtes (#267), et le [début du chapitre 2](09-interface-et-recits.md#le-chapitre-2-de-lhistoire) (#269), avec [la carte du monde](09-interface-et-recits.md#la-carte-du-monde) et Port-Héron (#270), avec la pêche et la marine du sprint 23 ([pêche](06-ressources.md#pêche), [ports](05-batiments.md#port-de-pêche-225), [bateaux](07-carte-temps-monde.md#78-les-bateaux-sprint-23-223-à-229)), les coups d'outils expressifs ([3. Humains](03-humains.md)), toute l'interface à la charte de l'accueil ([12.7](12-direction-artistique.md#127-la-charte-graphique-de-linterface)), la forge du métal céleste ([forge](05-batiments.md#forge)), la bibliothèque et la recherche ([10.2](10-ennemi-savoir-commerce.md#102-recherche-et-développement), [bibliothèque](05-batiments.md#bibliothèque)), le tsunami et la digue ([8.8](08-apocalypses.md#88-le-tsunami-dans-le-jeu-76), [digue](05-batiments.md#digue)), l'eau sur la carte (la mer et des lacs, [7.1](07-carte-temps-monde.md#71-la-carte)), la pluie de météorites et le métal céleste ([8.7](08-apocalypses.md#87-la-pluie-de-météorites-dans-le-jeu-77)), la tornade ([8.6](08-apocalypses.md#86-la-tornade-dans-le-jeu-75)), la musique et les bruitages 8 bits ([13](13-musique-et-bruitages.md)), le nouveau style (tous les humains, tous les bâtiments et tout l'environnement redessinés, [direction artistique](12-direction-artistique.md)), le sprint 21 (« La sorcière de la forêt »), le sprint 20 (« Le camp ennemi » : le mode Conquête), le sprint 19 (« Apocalypses » : séisme, abri, sorcière), le sprint « Confort » (prénoms dans les toasts, guérison des blessés, hôpital), l'audit de la V1 en ligne (lisibilité : zoom de départ, silhouettes, tutoriel plus court, toasts, fiche courte, date, Maison commune, écran de chargement), après le sprint 18 (« Finitions V1 », PR #165) et le sprint 17 (« Première partie »). La passation pour le développement est dans [HANDOFF.md](HANDOFF.md).

## Comment lire ces pages
Chaque valeur porte un statut :

| Statut | Sens |
|---|---|
| 🟢 **En jeu** | Présent dans le jeu en ligne aujourd'hui. La valeur vient du code. |
| 🔵 **Décidé** | Décision du PO, ou chiffre validé par lui, pas encore dans le jeu. Un chiffre validé peut encore être réglé en jouant, d'accord avec le PO. |
| 🟡 **Proposé** | Proposition faite dans un ticket, à régler en jouant. |
| ⚪ **À définir** | Pas encore de valeur. Voir les [points à clarifier](11-points-a-clarifier.md). |

Les numéros comme #62 renvoient aux tickets GitHub. La feuille de route est le ticket #50.

## Sommaire
1. [Cadre et principes](01-cadre-et-principes.md) : le jeu, l'époque, les principes du PO, les unités, le glossaire.
2. [Caractéristiques, jauges et formules](02-caracteristiques.md) : la fiche commune, les valeurs par classe, la fatigue, la santé, l'humeur, l'âge, l'entraînement.
3. [Les humains](03-humains.md) : villageois, artisan, soldat, archer, chevalier, sorcière, recrues et retraités, unités ennemies.
4. [Les animaux et la petite faune](04-animaux.md) : sanglier, lapin, cerf, leurs petits, oiseaux et papillons.
5. [Les bâtiments](05-batiments.md) : règles communes, bois ou pierre, usure, puis chaque bâtiment.
6. [Les ressources](06-ressources.md) : les stocks du village et chaque point de ressource.
7. [La carte, le temps et le monde](07-carte-temps-monde.md) : carte, calendrier, jour et nuit, saisons, climats, météo, monde vivant, son.
8. [Les apocalypses](08-apocalypses.md) : règles communes, catalogue, prévisions.
9. [L'interface et les récits](09-interface-et-recits.md) : écran, commandes, toasts, panneau, narrateur, bulles, encyclopédie.
10. [L'ennemi, le savoir et le commerce](10-ennemi-savoir-commerce.md) : factions, vagues, recherche, techniques, monnaie.
11. [Registre des décisions](11-points-a-clarifier.md) : les questions ouvertes, le journal des décisions, et les écarts connus entre le jeu et les décisions.
12. [Direction artistique](12-direction-artistique.md) : le nouveau style (décors façon Pop'n TwinBee, personnages façon Chrono Trigger), la palette, la taille d'affichage et la façon de dessiner.
13. [La musique et les bruitages](13-musique-et-bruitages.md) : le son 8 bits fabriqué par du code, les sections, ce qui change la musique, les bruitages, le format des mélodies.

Chaque mois, une [lettre](newsletter/README.md) résume les nouveautés, les choix pris et ce qui attend le PO.

## Index des objets
| Objet | Famille | État | Arrive au | Fiche |
|---|---|---|---|---|
| Civilisations : Bretons, puis Vikings et Japon féodal | Cadre | Bretons en jeu ; les autres à venir | Backlog | [Cadre](01-cadre-et-principes.md#le-cadre-décisions-du-po) |
| Villageois | Humain | 🟢 en jeu | — (évolue dès le Sprint 5) | [Humains](03-humains.md#32-villageois--en-jeu) |
| Artisan | Humain | 🟢 en jeu (#54) | Sprint 10 | [Humains](03-humains.md#33-artisan---en-jeu-54) |
| Intellectuel | Humain | 🟢 en jeu (valeurs 🟡) | Après le sprint 25 | [Humains](03-humains.md#lintellectuel--2512-décision-121) |
| Soldat | Humain | 🟢 en jeu (#46) | Sprint 11 | [Humains](03-humains.md#34-soldat--sprint-11-46) |
| Archer | Humain | 🟢 en jeu (#247, #248 ; valeurs 🟡) | Après le sprint 23 | [Humains](03-humains.md#larcher-248-décision-102) |
| Chevalier | Humain | 🟢 en jeu (#47) | Sprint 11 | [Humains](03-humains.md#35-chevalier--sprint-11-47) |
| Sorcière de la forêt | Humain (camp sauvage) | 🟢 en jeu (#78, #183) | Sprints 19 et 21 | [Humains](03-humains.md#36-sorcière-de-la-forêt---en-jeu-78-au-sprint-19-refondue-par-183) |
| Recrue, retraité | Humain | 🟢 en jeu (#89) | Sprint 13 | [Humains](03-humains.md#38-recrues-et-retraités---en-jeu-89) |
| Soldat et chevalier ennemis (pillards) | Humain | 🟢 en jeu (#56, #79) | Sprint 16 | [Humains](03-humains.md#39-unités-ennemies--sprint-16-56-79) |
| Sanglier, marcassin | Animal | 🟢 en jeu (#42, #69) | Sprint 8 (petits : Sprint 13) | [Animaux](04-animaux.md#42-sanglier--sprint-8-41-42-43) |
| Lapin, lapereau | Animal | 🟢 en jeu (#51, #69) | Sprint 12 (petits : Sprint 13) | [Animaux](04-animaux.md#43-lapin--sprint-12-51-lot-3) |
| Cerf, faon | Animal | 🟢 en jeu (#51, #69) | Sprint 12 (petits : Sprint 13) | [Animaux](04-animaux.md#44-cerf--sprint-12-51-lot-3) |
| Oiseaux, papillons, lucioles | Décor | 🟢 en jeu (#51, #57) | Sprint 12 | [Animaux](04-animaux.md#45-faune-de-décor-non-cliquable--sprint-12-51) |
| Maison commune | Bâtiment | 🟢 en jeu | — | [Bâtiments](05-batiments.md#maison-commune) |
| Maison | Bâtiment | 🟢 en jeu (#90) | Sprint 10 | [Bâtiments](05-batiments.md#maison) |
| Caserne | Bâtiment | 🟢 en jeu (#46) | Sprint 11 | [Bâtiments](05-batiments.md#caserne) |
| Écurie | Bâtiment | 🟢 en jeu (#47) | Sprint 11 | [Bâtiments](05-batiments.md#écurie) |
| Ferme | Bâtiment | 🟢 en jeu (#71) | Sprint 13 | [Bâtiments](05-batiments.md#ferme) |
| Camps de bûcheron et de mineur | Bâtiment | 🟢 en jeu (#135) | Sprint 15 | [Bâtiments](05-batiments.md#camps-de-récolte-135) |
| Hôpital | Bâtiment | 🟢 en jeu (#119) | Confort (après la V1) | [Bâtiments](05-batiments.md#hôpital-119) |
| Hutte de sorcière | Bâtiment (de la sorcière) | 🟢 en jeu (#78, #183) | Sprints 19 et 21 | [Bâtiments](05-batiments.md#hutte-de-sorcière) |
| Abri | Bâtiment | 🟢 en jeu (#60) | Sprint 19 | [Bâtiments](05-batiments.md#abri) |
| Observatoire | Bâtiment | 🟢 en jeu (#78) | sprint 24 | [Bâtiments](05-batiments.md#observatoire) |
| Camp ennemi (caserne, écurie, palissade) | Bâtiment | 🟢 en jeu (#80) | Sprint 20 | [Bâtiments](05-batiments.md#bâtiments-ennemis) |
| Bibliothèque | Bâtiment | 🟢 en jeu (#85) | 21/12 | [Bâtiments](05-batiments.md#bibliothèque) |
| Forge | Bâtiment | 🟢 en jeu (#86 : armes et armures en métal céleste) | 21/12 | [Bâtiments](05-batiments.md#forge) |
| Palissade et sa porte | Bâtiment | 🟢 en jeu (#193) | sprint 24 | [Bâtiments](05-batiments.md#palissade) |
| Digue | Bâtiment | 🟢 en jeu (#76) | 21/12 | [Bâtiments](05-batiments.md#digue) |
| Port de pêche, chantier naval | Bâtiment | 🟢 en jeu (#225, #226) | Sprint 23 | [Bâtiments](05-batiments.md#port-de-pêche-225) |
| Marché | Bâtiment | 🟢 en jeu (décision 101) ; pièces et marchand de passage, cours et impôts (#87) | 22/12, sprints 25 et 26 | [Bâtiments](05-batiments.md#marché) |
| Bois, or | Stock | 🟢 en jeu | — | [Ressources](06-ressources.md#61-les-stocks-du-village) |
| Nourriture | Stock | 🟢 en jeu (#52, #71) | Sprint 8 | [Ressources](06-ressources.md#61-les-stocks-du-village) |
| Pierre | Stock | 🟢 en jeu (#70) | Sprint 10 | [Ressources](06-ressources.md#61-les-stocks-du-village) |
| Métal céleste | Stock | 🟢 en jeu (#77, #86) | 20/12 | [Ressources](06-ressources.md#61-les-stocks-du-village) |
| Pièces, trésor, marchand de passage | Stock | 🟢 en jeu (#87) | sprint 25 | [Commerce](10-ennemi-savoir-commerce.md#103-monnaie-et-commerce) |
| Cours des ressources, krach, impôts | Commerce | 🟢 en jeu (#87, valeurs 🟡) | sprint 26 | [Commerce](10-ennemi-savoir-commerce.md#le-cours-des-ressources-sprint-26) |
| Arbre (six espèces, trois tailles), souche | Point de ressource | 🟢 en jeu (#126, #136) | — | [Ressources](06-ressources.md#arbre) |
| Rocher d'or | Point de ressource | 🟢 en jeu | — | [Ressources](06-ressources.md#rocher-dor) |
| Carcasse | Point de ressource | 🟢 en jeu (#52) | Sprint 8 | [Ressources](06-ressources.md#carcasse) |
| Carrière de pierre | Point de ressource | 🟢 en jeu (#70) | Sprint 10 | [Ressources](06-ressources.md#carrière-de-pierre) |
| Buisson de baies, champ | Point de ressource | 🟢 en jeu (#103, #71) | Sprint 10 et 13 | [Ressources](06-ressources.md#buisson-de-baies) |
| Filons | Point de ressource | 🟢 en jeu (#74) | Sprint 19 | [Ressources](06-ressources.md#filons-dor-et-de-pierre) |
| Cratère de métal céleste | Point de ressource | 🟢 en jeu (#77, décision 89) | 20/12 | [Ressources](06-ressources.md#cratère-de-métal-céleste) |
| Bois dispersé | Point de ressource | 🟢 en jeu (#75, tas de bois laissés par la tornade) | 20/12 | [Ressources](06-ressources.md#bois-dispersé) |
| Banc de poissons | Point de ressource | 🟢 en jeu (#224) | Sprint 23 | [Ressources](06-ressources.md#pêche) |
| Grande carte, grottes, sentiers | Monde | 🟢 en jeu (#132, #133, #97) | Sprints 12 et 15 | [Monde](07-carte-temps-monde.md#71-la-carte) |
| Échelle (mètres, vraies proportions) | Monde | 🟢 en jeu (#124 à #129) | Sprint 14 | [Cadre](01-cadre-et-principes.md#unités-et-repères) |
| Calendrier, jour et nuit | Monde | 🟢 en jeu (#57) | Sprint 12 | [Monde](07-carte-temps-monde.md#72-le-calendrier-et-les-vitesses-de-jeu-57) |
| Saisons, climats, météo | Monde | 🟢 en jeu : météo (#58), climat tempéré et saisons (#72) | Sprint 12 | [Monde](07-carte-temps-monde.md#74-les-saisons-et-les-climats-72) |
| Eau : la mer sur un bord et des lacs | Monde | 🟢 en jeu (#73, décision 90) | 21/12 | [Monde](07-carte-temps-monde.md#71-la-carte) |
| Barque de pêche, navire de transport, navire de guerre | Bateau | 🟢 en jeu (#223, #225 à #227) | Sprint 23 | [Monde](07-carte-temps-monde.md#78-les-bateaux-sprint-23-223-à-229) |
| Îlots au large | Monde | 🟢 en jeu (#228) | Sprint 23 | [Monde](07-carte-temps-monde.md#les-îlots-228-décision-99) |
| Séisme | Apocalypse | 🟢 en jeu (#74) | Sprint 19 | [Apocalypses](08-apocalypses.md#84-le-séisme-dans-le-jeu-sprint-19) |
| Pluie de météorites | Apocalypse | 🟢 en jeu (#77, décision 89) | 20/12 | [Apocalypses](08-apocalypses.md#87-la-pluie-de-météorites-dans-le-jeu-77) |
| Tornade | Apocalypse | 🟢 en jeu (#75, décision 89) | 20/12 | [Apocalypses](08-apocalypses.md#86-la-tornade-dans-le-jeu-75) |
| Tsunami | Apocalypse | 🟢 en jeu (#76, décision 89) ; limon et coquillages (#285, #286) | 21/12, sprint pilote | [Apocalypses](08-apocalypses.md#88-le-tsunami-dans-le-jeu-76) |
| Modes Survie et Village paisible, écran de fin | Partie | 🟢 en jeu (#79, #145) | Sprint 16 | [Interface](09-interface-et-recits.md#objectif-et-écran-de-fin) |
| Mode Histoire (la démonstration : ville bâtie et quêtes d'Ewen) | Partie | 🟢 en jeu, dix quêtes (demandes du PO du 22/12), puis les onze du chapitre 2 (#269), les niveaux d'Ewen (décisions 114 et 116) et la carte du monde (#270) | — | [Interface](09-interface-et-recits.md#le-mode-histoire) |
| Mode Cataclysme (les apocalypses à la demande) | Partie | 🟢 en jeu (demande du PO du 20/12) | — | [Interface](09-interface-et-recits.md#objectif-et-écran-de-fin) |
| Vagues d'attaque | Ennemi | 🟢 en jeu (#79) | Sprint 16 | [Ennemi](10-ennemi-savoir-commerce.md#les-vagues-79) |
| Raid par la mer, port du camp ennemi | Ennemi | 🟢 en jeu (#230, décision 105) | 22/12 | [Ennemi](10-ennemi-savoir-commerce.md#le-raid-par-la-mer-230) |
| Pause, villageois inactif, tutoriel | Partie | 🟢 en jeu (#146, #147, #149) | Sprint 17 | [Interface](09-interface-et-recits.md#le-tutoriel-149) |
| Départ : 200 bois, 200 nourriture, villageois à 50 nourriture | Partie | 🟢 en jeu (#148) | Sprint 17 | [Ressources](06-ressources.md) |
| Pillard des vagues | Ennemi | 🟢 en jeu (décision 69) | Sprint 17 | [Ennemi](10-ennemi-savoir-commerce.md) |
| Défense du village : les soldats et chevaliers à 100 m accourent quand un ennemi frappe un bâtiment ou un habitant | Personnages | 🟢 en jeu (décision 85, 100 m 🟡) | Après le sprint 21 | [Humains](03-humains.md) |
| Sauvegarde, narrateur discret, icônes d'action, entraide, défilement par les bords, double-clic, taille de l'interface, couleurs, ferme qui se met au travail, ordre hors du métier, bâtir sur les souches | Partie | 🟢 en jeu (#150 à #153, décisions 70 à 77) | Sprint 18 | [Interface](09-interface-et-recits.md) |
| Lisibilité : zoom 0,45, silhouette derrière les arbres, baies signalées, fiche courte, date avec le jour, Maison commune, écran de chargement | Interface | 🟢 en jeu (#166 à #179, décision 79) | Audit de la V1 | [Interface](09-interface-et-recits.md#lisibilité-après-laudit-de-la-v1) |
| Musique, bruitages et sons de la nature 8 bits, volumes | Son | 🟢 en jeu (#59, décision 86) | Après le sprint 21, sprint 25 | [Musique](13-musique-et-bruitages.md) |
| Bandeau, boutons, caméra, mini-carte | Interface | 🟢 en jeu (mini-carte #134) | — | [Interface](09-interface-et-recits.md#92-écran-de-jeu-aujourdhui) |
| Zone d'instructions, toasts | Interface | 🟢 en jeu | Sprint 6 | [Interface](09-interface-et-recits.md#toasts-61) |
| Narrateur, chronique | Récits | 🟢 en jeu | Sprint 7 | [Récits](09-interface-et-recits.md#le-narrateur-82) |
| Bulles, prénoms, humeur | Récits | 🟢 en jeu | Sprint 7 | [Récits](09-interface-et-recits.md#les-bulles-des-personnages-83) |
| Encyclopédie | Récits | 🟢 en jeu | Sprint 7 | [Récits](09-interface-et-recits.md#lencyclopédie-84) |
| Techniques de la bibliothèque | Savoir | 🟢 en jeu (#85 : neuf techniques, dont la forge #86, la construction navale #226 et l'astronomie #78 et la monnaie #87) | 21/12 | [Savoir](10-ennemi-savoir-commerce.md#102-recherche-et-développement) |

## Règles de mise à jour
1. **Une PR qui change un objet met à jour sa fiche dans la même PR.** La valeur passe au statut 🟢, avec le chiffre réel du jeu. C'est ajouté à la règle de fin de ticket (#50).
2. **Un chiffre change d'abord ici**, ou dans le fichier des fiches de classes (`resources/classes.cfg`, #62), jamais seulement dans le code.
3. **Une décision du PO** est reportée ici en 🔵, avec le numéro du ticket où elle a été prise.
4. **Une question tranchée** quitte les [points à clarifier](11-points-a-clarifier.md) et rejoint la page concernée.
5. Les réglages vivent dans `resources/*.cfg` : ces pages gardent les règles et renvoient à ces fichiers pour les chiffres.
6. **À la fin de chaque sprint**, avant la PR du sprint, un commit dédié fait le point sur la documentation (cette page et son index, la passation, l'encyclopédie du jeu, le plan et les résultats de recette, le README) : voir la [passation](HANDOFF.md#fin-de-sprint--la-documentation).

Cette documentation s'adresse au PO et au développement. L'encyclopédie du jeu (#84) s'adresse au joueur, et s'appuie sur ces pages.
