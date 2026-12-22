# Le chantier naval

## Ce que c'est
Une grande cale où grandit une coque, une grue de bois et des piles de planches. On y construit les grands bateaux, et l'on y répare tous les autres.

## Comment ça marche
- Il se débloque par la technique « Construction navale » de la [bibliothèque](bibliotheque) ({tech_construction_navale.cout}). Avant, il reste grisé dans le menu Construire.
- Il coûte {chantier_naval.cout}, a {chantier_naval.pv} PV et occupe {chantier_naval.emprise} m de côté. Comme le [port de pêche](port-de-peche), il se pose à cheval sur la rive.
- Il construit le [navire de transport](navire-de-transport) ({transport.cout}, {transport.duree} s) et le [navire de guerre](navire-de-guerre) ({guerre.cout}, {guerre.duree} s).
- **Réparer** : un bateau arrêté à son quai retrouve {chantier_naval.reparation} PV par seconde. Le remettre entièrement à neuf coûte {chantier_naval.reparation_part} % de son prix, pris peu à peu dans vos réserves.

## Ce que ça change
Le village peut passer l'eau en nombre et se battre depuis la mer.

## Comment en tirer parti
- Un bateau à moitié détruit se répare pour le quart de son prix : ramenez-le plutôt que de le perdre.
- Un chantier sur un petit lac ne sert guère : préférez la mer.
- Voir aussi : [les bateaux](bateaux), [le tsunami](tsunami).
