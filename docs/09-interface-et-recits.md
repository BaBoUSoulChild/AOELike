# 9. L'interface et les récits

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

## 9.1 Écran titre
🟢 En jeu.

- Un bouton « Jouer ».
- Sur mobile, le premier toucher passe le navigateur en plein écran.

## 9.2 Écran de jeu aujourd'hui
🟢 En jeu.

| Élément | Contenu |
|---|---|
| Bandeau des ressources | En haut à gauche : bois, or, population (« 3/10 »). Icônes de 64 × 64 affichées à 32 × 32, avec une bulle d'aide au survol. |
| Bouton Menu | Retour à l'écran titre. |
| Bouton plein écran | « ⛶ Plein écran » / « ✕ Fenêtré ». |
| Bouton « Produire villageois (50 bois) » | Visible quand le Town Center est sélectionné, avec le portrait du villageois (64 × 64) en icône. |
| Ligne d'information | Une seule ligne en bas de l'écran (`InfoLabel`), qui sert à tout. Chaque message efface le précédent. |
| Rectangle de sélection | Cadre bleu clair quand on glisse avec le bouton gauche. |

### Les messages affichés aujourd'hui
🟢 En jeu.

| Situation | Message |
|---|---|
| Rien de sélectionné | « Gauche : sélectionner \| ZQSD/molette : caméra \| Glisser (mobile) » |
| Un villageois sélectionné | « Gauche : désélectionner \| Droit/tap ressource : collecter \| ZQSD : caméra » |
| Plusieurs villageois | « N villageois sélectionnés \| Droit/tap : déplacer ou collecter » |
| Town Center sélectionné | « Town Center — produire des villageois (50 bois) » |
| Ordre de déplacement | « Déplacement vers (x, y) » |
| Récolte qui commence | « Collecte en cours... » |
| Dépôt | « +10 bois déposé », « +30 or déposé »… |
| Dépôt demandé (clic droit sur le Town Center) | « Dépôt au Town Center » |
| Ressource épuisée visée | « Ressource épuisée » ; aucun ordre n'est donné |
| Production | « Production : 3s restantes (file : 2) », puis « Nouveau villageois ! » |
| Refus | « Pas assez de bois (50 nécessaires) », « Population maximum atteinte (10) » |

## 9.3 Commandes
🟢 En jeu.

| Action | Souris et clavier | Tactile |
|---|---|---|
| Sélectionner | Clic gauche sur un villageois ou le Town Center | Tap |
| Sélection multiple | Glisser avec le bouton gauche (au-delà de 12 pixels) | — |
| Villageois suivant d'une pile | Nouveau clic au même endroit (à 8 pixels près) : le suivant, du plus en avant au plus en arrière, puis on reboucle (#63) | — |
| Tous les villageois visibles | Double-clic sur un villageois (#63) | — |
| Toute une pile | — | Appui long (une demi-seconde) sur la pile (#63) |
| Désélectionner | Clic gauche dans le vide | Tap sur un villageois déjà sélectionné, s'il n'est pas caché par l'objet touché |
| Récolter | Clic droit sur un arbre ou un rocher d'or | Tap sur la ressource, avec des villageois sélectionnés |
| Se déplacer | Clic droit sur le sol (hors de la carte : ignoré) | Tap sur le sol |
| Déposer la charge | Clic droit sur le Town Center | Tap sur le Town Center |
| Déplacer la caméra | ZQSD, WASD ou flèches, 400 px/s (plus vite quand on dézoome) | Glisser un doigt (au-delà de 20 pixels) |
| Zoomer | Molette : de 0,5 à 2,5, par pas de 0,15 | Pincer |

- La caméra démarre sur le Town Center. Elle ne sort pas de la carte de plus de 200 pixels.

## 9.4 Ce qui est prévu

### Zone d'instructions et toasts (#61, Sprint 6)
🔵 Décidé par le PO.

| Élément | Règle | Statut |
|---|---|---|
| Zone d'instructions | Fixe et discrète, réservée aux commandes souris, clavier et tactile. Son contenu suit la sélection. Les événements ne l'effacent plus. | 🔵 |
| Bouton « ? » | Replie la zone d'instructions. | 🟡 |
| Toasts | Une pile de petites bulles, à droite sous le bandeau. Chaque toast glisse, reste **30 secondes**, puis s'efface en fondu. Les plus récents en haut. | 🔵 30 s pour tous, récolte comprise · 🟡 le reste |
| Catégories | Récolte, production, alerte, refus : une icône et une couleur chacune. | 🟡 |
| Anti-avalanche | Au plus 5 toasts visibles ; les messages identiques se regroupent (« +10 bois déposé ×4 »). | 🟡 |
| Clic sur un toast | Une alerte centre la caméra sur l'événement ; un clic ferme le toast. | 🟡 |
| Production | Le compte à rebours devient une barre sur le bouton ou dans le panneau. | 🟡 |

### Panneau de sélection
Ce qu'il affichera, ticket par ticket 🟡 :

| Pour un personnage | Pour un bâtiment |
|---|---|
| Prénom (#83) | Points de vie (#38) |
| Caractéristiques (#62), avec des flèches de hausse ou de baisse (#64) | Matériau, bois ou pierre (#70) |
| Barre de vie, barre de fatigue (#38, #65) | Fondations, entretien, coefficient de destruction (#55) |
| Âge, potentiel en étoiles, mention « âgé » ou « trop vieux pour travailler » (#64, #89) | File de production et sa barre (#53, #61) |
| Santé, par un cœur (#68) | |
| Humeur, par un petit visage (#83) | |
| Tempérament, par une petite icône (#39) | |
| Boutons : s'entraîner (#66), mettre à la retraite (#89) | |

### Bandeau, plus tard
🟡 Proposé, à régler.

- Compteurs de nourriture (#52), de pierre (#70), de métal céleste (#77), de pièces (#87).
- Consommation de nourriture à côté de son compteur (#68).
- Horloge, date et icône de météo (#57, #58).
- Humeur moyenne du village (#88).
- Boutons « Sonner l'alarme » (#60) et « Renouveler les anciens » (#89).

### Écrans de fin
🔵 Décidé par le PO.

Un écran de victoire et un écran de défaite (#56).

### Réglages du menu
🟡 Proposé, à régler.

| Réglage | Choix | Source |
|---|---|---|
| Ambiance | interrupteur, et intensité : oiseaux, nuages, vent | #51 |
| Vitesse de jeu | rapide, normale, lente ; modifiable en cours de partie 🔵 | #57 |
| Narration | complète, réduite, coupée | #82 |
| Bulles | toutes, seulement les importantes, aucune | #83 |
| Apocalypses | jamais, rare, normale, fréquente | #60 |
| Son | volume de l'ambiance, volume des effets, muet | #59 |
| Difficulté | facile, normale, difficile | #79 |
| Climat | au lancement de la partie | #72 |
| Impôts | de 0 à 30 %, 10 % par défaut | #87 |

## 9.5 Les récits (Sprint 7)

### Le narrateur (#82)
| Règle | Valeur | Statut |
|---|---|---|
| Ton | Sobre : des phrases simples et claires, toujours explicites sur les conséquences. | 🔵 |
| Forme | Un encadré de texte lors des événements marquants. Il se referme seul ou d'un clic, sans mettre le jeu en pause. | 🟡 |
| Contenu | Ce qui arrive, puis ce que cela change. | 🔵 |
| La première fois | Quand une règle entre en jeu pour la première fois, le texte est plus long, avec un lien vers l'encyclopédie. Ensuite, il se fait bref. | 🟡 |
| La chronique | Tous les textes sont gardés dans un journal daté (« Mois 3, an 1 »). | 🟡 |
| Rangement | Dans un fichier de données séparé du code, que le PO peut relire. | 🟡 |
| Voix | Plus tard (#59). | 🔵 |

Exemple : « La caserne n'est plus entretenue depuis longtemps. Ses murs fragilisés subiront deux fois plus de dégâts. »

### Les bulles des personnages (#83)
| Ressenti | Déclencheur | Exemple |
|---|---|---|
| Fatigue | fatigue au-dessus de 80 % | « Je n'en peux plus… » |
| Faim | stock de nourriture vide | « Le ventre vide, on ne coupe pas de bois ! » |
| Froid | nuit ou hiver, loin d'un abri | « Brrr, il gèle… » |
| Douleur | blessé | « Aïe, ma jambe ! » |
| Peur | attaque, apocalypse | « Au secours, un sanglier ! » |
| Mécontentement | trop de travail, faim, un camarade mort | « On nous traite comme des bêtes de somme ! » |
| Vieillesse | personnage âgé | « Mes vieux os ne me portent plus. » |
| Joie, fierté | bâtiment terminé, progrès, victoire | « Regardez ce que nous avons bâti ! » |
| Réponse à un ordre | ordre reçu | « J'y vais ! », « Encore du bois ? » |

- Plusieurs phrases par ressenti, tirées au hasard 🟡. Un courageux et un peureux ne parlent pas pareil 🟡.
- Un clic sur un personnage lui fait dire comment il va 🟡.
- Pas de bavardage : pas de répétition rapprochée, un nombre de bulles limité, priorité aux personnages proches de la caméra ou sélectionnés 🟡.
- Les animaux s'expriment par des symboles (« !! ») 🟡.

### L'encyclopédie (#84)
| Règle | Valeur | Statut |
|---|---|---|
| Accès | Depuis le menu, et par les liens du narrateur. | 🟡 |
| Lisible | En entier dès le début. | 🔵 |
| Thèmes | Les humains, les animaux, les ressources, les bâtiments, le temps, les apocalypses, le savoir, l'ennemi. | 🟡 |
| Article | Ce que c'est, comment ça marche, ce que ça change, comment en tirer parti. Illustré avec les sprites de l'atelier. | 🟡 |
| Chiffres | Lus dans les fichiers de réglages, pour rester exacts. | 🟡 |
| Rangement | Des fichiers texte dans le dépôt. Option : publiée aussi en page web. | 🟡 |

L'encyclopédie s'adresse au joueur. Cette documentation s'adresse au PO et au développement ; l'encyclopédie s'en nourrit.
