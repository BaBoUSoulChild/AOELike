# Naissances et arrivées

![Un marcassin, roux clair rayé de beige](res://assets/shared/animals/boar/boarlet_idle_e.png)

## Ce que c'est
Les animaux vieillissent et meurent comme les humains. Pour que la carte ne se vide pas, des petits naissent, et de nouveaux animaux arrivent par le bord de la carte.

## Comment ça marche
- Tous les {temps.vie_mois} mois, une meute de [sangliers](sanglier) a un marcassin, si elle compte au moins {faune.adultes_min} adultes et moins de {faune.meute_max} sangliers.
- Tous les {temps.vie_mois} mois, chaque couple de lapins ou de cerfs a un petit : un lapereau ou un faon, jusqu'à {faune.lapins_max} lapins et {faune.cerfs_max} cerfs.
- Le petit suit sa mère. Il est plus petit, n'attaque pas et fuit. Il devient adulte en {faune.croissance} : sa taille, ses points de vie et la nourriture de sa carcasse montent avec lui.
- Le marcassin est roux clair, rayé de beige ; le faon est tacheté de blanc ; le lapereau a le pelage plus clair.
- À la tombée de la nuit, un petit groupe entre parfois par le bord de la carte : {faune.arrivee_chance} % de chance, {faune.arrivee_chance_rare} % quand la faune a fondu de moitié. Une meute nouvelle s'installe autour d'un arbre libre, loin du village.
- Jamais plus de {faune.plafond} animaux sur la carte.

![Un faon, tacheté de blanc](res://assets/shared/animals/deer/fawn_idle.png)

## Ce que ça change
La [chasse](chasse) ne vide plus la carte pour toujours : le gibier revient. Mais une meute qui grandit, ou qui arrive, peut s'installer sur le chemin de vos récolteurs.

## Comment en tirer parti
- Chassez les adultes : un petit donne beaucoup moins de nourriture.
- Laissez deux adultes à chaque groupe : ils referont des petits tous les {temps.vie_mois} mois.
- Le matin, regardez les bords de la carte : de nouveaux animaux sont peut-être arrivés pendant la nuit.
