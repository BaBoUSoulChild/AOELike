# Équilibrage du marché (#87, sprint 26)

Fichier produit par `python3 -B tools/balance/market.py`, à partir de `resources/marchand.cfg`, `batiments.cfg` et `vagues.cfg`. Survie, 300 parties par case, les mêmes tirages pour toutes les règles. Le village est un modèle simplifié : ces chiffres comparent des règles, ils ne prédisent pas une partie.

## Le premier lot d'or et la caserne

Sans le petit gisement du départ, le cas le plus dur : tout l'or vient du marché. La première vague arrive à 10:00.

| Règle | Joueur | Premier lot | Caserne payée à |
|---|---|---|---|
| sprint 25 | débutante | 100 | 8:36 |
| sprint 25 | moyenne | 100 | 3:45 |
| sprint 25 | appliquée | 100 | 3:20 |
| sprint 26, première version | débutante | 138 | 10:03 |
| sprint 26, première version | moyenne | 145 | 4:21 |
| sprint 26, première version | appliquée | 100 | 3:20 |
| sprint 26, prix corrigés, sans krach | débutante | 104 | 8:04 |
| sprint 26, prix corrigés, sans krach | moyenne | 110 | 3:48 |
| sprint 26, prix corrigés, sans krach | appliquée | 74 | 3:20 |
| sprint 26, prix corrigés et krach | débutante | 104 | 8:04 |
| sprint 26, prix corrigés et krach | moyenne | 110 | 3:48 |
| sprint 26, prix corrigés et krach | appliquée | 74 | 3:20 |

## Le prix moyen d'un lot sur toute la partie

1 : le premier lot du sprint 25 (100 bois ou 80 nourriture). Entre parenthèses, l'armée face aux vagues : 1, juste assez forte.

| Règle | Joueur | Facile | Normale | Difficile |
|---|---|---|---|---|
| sprint 25 | débutante | 1,14 (1,32) | 1,28 (1,05) | 1,32 (0,92) |
| sprint 25 | moyenne | 1,15 (0,99) | 1,25 (0,82) | 1,57 (0,73) |
| sprint 25 | appliquée | 1,11 (0,88) | 1,19 (0,70) | 1,42 (0,51) |
| sprint 26, première version | débutante | 1,34 (1,32) | 1,51 (1,05) | 1,39 (0,81) |
| sprint 26, première version | moyenne | 1,53 (0,98) | 1,73 (0,82) | 1,84 (0,73) |
| sprint 26, première version | appliquée | 1,40 (0,88) | 1,75 (0,70) | 1,93 (0,51) |
| sprint 26, prix corrigés, sans krach | débutante | 1,06 (1,33) | 1,17 (1,05) | 1,10 (1,00) |
| sprint 26, prix corrigés, sans krach | moyenne | 1,19 (0,99) | 1,30 (0,82) | 1,39 (0,73) |
| sprint 26, prix corrigés, sans krach | appliquée | 1,05 (0,88) | 1,32 (0,70) | 1,45 (0,51) |
| sprint 26, prix corrigés et krach | débutante | 1,06 (1,33) | 1,30 (1,05) | 1,25 (0,95) |
| sprint 26, prix corrigés et krach | moyenne | 1,19 (0,99) | 1,49 (0,82) | 1,61 (0,73) |
| sprint 26, prix corrigés et krach | appliquée | 1,05 (0,88) | 1,43 (0,70) | 1,64 (0,51) |

## Le krach

| Joueur | Difficulté | Parties sans krach | Krachs par partie | Part du temps en krach |
|---|---|---|---|---|
| débutante | facile | 100 % | 0,0 | 0 % |
| débutante | normale | 76 % | 0,3 | 1 % |
| débutante | difficile | 27 % | 3,0 | 16 % |
| moyenne | facile | 99 % | 0,0 | 0 % |
| moyenne | normale | 81 % | 0,2 | 0 % |
| moyenne | difficile | 41 % | 1,0 | 3 % |
| appliquée | facile | 100 % | 0,0 | 0 % |
| appliquée | normale | 95 % | 0,1 | 0 % |
| appliquée | difficile | 66 % | 0,5 | 1 % |

Une attaque qui tourne mal, village de 20 habitants, quatre morts et deux bâtiments perdus ([courbe](marche_krach.png), le krach en rose) : la peur monte à 0,64, le bois tombe à 68 % et l'or grimpe à 138 %. Le krach dure 1,2 minutes, et le bois retrouve 95 % de son cours 2,3 minutes après la fin du combat.

Au pire (peur à 1), un lot d'or coûte 3,2 fois plus de bois, mais seulement 1,1 fois plus de nourriture : un village attaqué garde toujours de quoi payer ses soldats.

[Une partie difficile](marche_partie.png) d'une débutante, du début à la fin.

## Les impôts

Pièces perçues sur les lots d'or d'une partie moyenne (229 or achetés), et humeur d'un habitant : reposé et nourri, puis avec un souci (la faim ou l'épuisement), puis les deux. Mécontent sous 35, il peut faire grève.

| Taux | Pièces | Sans souci | Un souci | Deux soucis |
|---|---|---|---|---|
| 0 % | 0,0 | 74 | 54 | 34 (mécontent) |
| 5 % | 1,9 | 72 | 52 | 32 (mécontent) |
| 10 % | 3,8 | 70 | 50 | 30 (mécontent) |
| 15 % | 5,7 | 65 | 45 | 25 (mécontent) |
| 20 % | 7,6 | 60 | 40 | 20 (mécontent) |
| 25 % | 9,5 | 55 | 35 | 15 (mécontent) |
| 30 % | 11,4 | 50 | 30 (mécontent) | 10 (mécontent) |

## Peut-on s'enrichir sans rien produire ?

Ni le marché ni le marchand n'acceptent d'or : l'or acheté n'en rapporte jamais d'autre. La seule boucle passe par les pièces et la pierre, chez le marchand, et chaque affaire ne s'y fait qu'une fois par passage : acheter de la pierre pendant un krach pour la revendre au passage suivant est un bon coup, pas une fortune.
