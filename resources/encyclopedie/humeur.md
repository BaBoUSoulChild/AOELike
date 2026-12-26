# L'humeur

## Ce que c'est
Ce que ressent un personnage, de 0 (mécontent) à 100 (content). Elle s'affiche dans son panneau par un petit visage : vert et souriant, jaune, ou rouge et triste. Le visage du bandeau, en haut, donne l'humeur moyenne du village.

## Comment ça marche
- Sans souci, l'humeur est à {humeur.base}. Content à partir de {humeur.content}, mécontent sous {humeur.mecontent}.
- **Ce qui dure** tant que la cause dure : la faim ({humeur.faim}), l'épuisement ({humeur.epuisement}), le froid loin des bâtiments ({humeur.froid}), la maladie ({humeur.maladie}), le surmenage après {humeur.surmenage_minutes} minutes de travail sans pause ({humeur.surmenage}), l'emprise de la [sorcière](sorciere) ({humeur.amadoue}), des [impôts](monnaie) lourds (jusqu'à {humeur.impots_lourds}) ; le repos au chaud dans une maison ({humeur.chaleur}), pas d'impôts du tout (+{humeur.impots_legers}).
- **Douleur** : un blessé perd jusqu'à {humeur.douleur} points, selon ses blessures.
- **Peur** : un villageois attaqué perd {humeur.peur} points pendant {humeur.peur_duree} secondes ; un courageux deux fois moins.
- **Deuil** : quand un villageois meurt, tout le village perd {humeur.deuil} points pendant {humeur.deuil_duree} secondes. Une [retraite](retraite) n'est pas un deuil.
- **Joie** : un animal abattu réjouit ceux qui sont près : {humeur.joie} points pendant {humeur.joie_duree} secondes. Un bâtiment terminé rend tout le village fier : {humeur.fierte} points. Une fausse alerte de la sorcière, au contraire, fâche tout le monde : {humeur.fausse_alerte} points pendant {sorciere.rancoeur_duree} minutes.
- **La contagion** : l'humeur se propage. Un mécontent fait baisser celle de ses voisins, un content la fait monter, jusqu'à {humeur.contagion_max} points.
- Cliquez sur un villageois : il dit comment il va, par exemple « J'ai faim et je suis épuisé. »

## Ce que ça change
- **Le cœur à l'ouvrage** : à partir de {humeur.tres_content}, il travaille {humeur.bonus} % plus vite.
- **Les bras qui traînent** : mécontent, il travaille de {humeur.malus_min} à {humeur.malus_max} % moins bien.
- **Le refus** : sous {humeur.refus}, il refuse une fois sur deux un ordre pénible (récolter, bâtir, réparer, s'entraîner), et il dit pourquoi.
- **La grève** : quand la moitié du village est mécontente, les mécontents arrêtent le travail. Le narrateur dit pourquoi ; la grève cesse quand moins d'un tiers du village est mécontent.
- **Le départ** : mécontent depuis {humeur.depart}, il quitte le village par le bord de la carte. Sa place se libère, son expérience est perdue.
- **La fête** : après une grande réussite (une meute vaincue, une belle récolte), le village fait la fête : +{humeur.fete} pendant {humeur.fete_duree} secondes.

## Comment en tirer parti
- Nourrissez le village et laissez reposer les épuisés : la faim et l'épuisement font les grèves.
- Bâtissez des maisons près du travail : on y dort au chaud, à l'abri du froid.
- Gardez un œil sur le visage du bandeau : jaune, il est temps d'agir ; rouge, la grève menace.
