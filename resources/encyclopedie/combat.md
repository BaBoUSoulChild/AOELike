# Le combat

![Le coup de hache, en six temps : il prend son élan, la hache brille, elle part, elle touche, elle rebondit, il se remet en garde](res://assets/civilizations/bretons/units/villager/villager_attack_e.png)

## Ce que c'est
Les personnages peuvent s'attaquer : vos villageois contre les animaux, vos soldats contre [les ennemis](ennemis).

## Comment ça marche
- Sélectionnez des villageois, puis clic droit sur la cible : son anneau clignote en rouge, et ils la poursuivent jusqu'à la frapper.
- Chaque coup retire l'attaque de celui qui frappe, moins la défense de celui qui reçoit, et au moins 1 point de vie.
- **De loin** : l'[archer](archer) et le [navire de guerre](navire-de-guerre) tirent des flèches, en cloche, par-dessus les murs et l'eau. Une flèche ne blesse qu'à l'arrivée.
- Un villageois frappe toutes les {villageois.cadence} secondes.
- Attaqué, un personnage réagit selon son [courage](courage) : il riposte ou il fuit. Contre un pillard, les courageux tout proches viennent l'aider (l'entraide).
- **Défense du village** : quand un ennemi frappe un de vos bâtiments ou un de vos villageois, vos soldats, vos archers et vos chevaliers à {defense.distance} m ou moins lâchent ce qu'ils font et accourent, puis reprennent leur tâche. Un ennemi tout proche passe avant : celui qui se bat déjà continue. Ceux que vous envoyez ailleurs continuent leur route.
- Un mort lâche ce qu'il porte ; sa place dans la [population](population) se libère.

## Ce que ça change
Un [sanglier](sanglier) a {sanglier.pv} points de vie et {sanglier.defense} de défense : chaque coup de villageois ne lui retire que {combat.villageois_sanglier} points. Lui en retire {combat.sanglier_villageois} à chaque coup, à un villageois qui en a {villageois.pv}.

## Comment en tirer parti
- Attaquez à plusieurs : les coups s'additionnent, le combat est plus court.
- Sélectionnez un villageois blessé pour suivre sa barre de vie.
