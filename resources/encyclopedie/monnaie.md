# La monnaie et les marchands

![](res://assets/civilizations/bretons/units/marchand/portrait_marchand.png)

## Ce que c'est
Des pièces frappées dans le métal céleste des [météorites](meteorites), qui se dore une fois fondu, et le marchand de passage qui les accepte. Il arrive du bord de la carte avec son âne, et vend ce qu'on ne trouve pas au village.

## Comment ça marche
- Découvrez la technique **Monnaie** à la [bibliothèque](bibliotheque), après la forge du métal céleste. Il faut aussi un [marché](marche) ouvert.
- Dans la fiche du marché, « Frapper » change {monnaie.cout} en {monnaie.pieces} pièces. Elles vont au trésor, dans le bandeau du haut.
- Le marchand vient une première fois au bout de {monnaie.premiere} minute, puis toutes les {monnaie.attente_min} à {monnaie.attente_max} minutes. Il reste {monnaie.sejour} minutes au marché.
- Il propose {monnaie.ventes} marchandises, tirées au hasard, et achète une ressource contre des pièces. Chaque affaire ne se fait qu'une fois par passage.
- Ses prix pour le bois, la pierre, la nourriture et l'or suivent le même cours que le [marché](marche). Ses marchandises rares gardent leur prix.

## Les impôts
- Une fois la monnaie découverte, chaque échange, au marché ou avec le marchand, rapporte une part de sa valeur au trésor : {impots.normal} % au départ.
- Réglez ce taux dans la fiche du marché, de 0 à {impots.max} %. Les fractions de pièce s'ajoutent d'un échange à l'autre.
- Au-dessus de {impots.normal} %, le village est mécontent : jusqu'à {humeur.impots_lourds} d'[humeur](humeur) à {impots.max} %. En dessous, il est plus content : +{humeur.impots_legers} sans aucun impôt.
- Le village n'oublie pas tout de suite : après une baisse, l'humeur remonte peu à peu.

## Ce qu'il vend
- De l'or ou de la pierre.
- Un tonneau d'hydromel : tout le village fait la fête, et l'[humeur](humeur) monte.
- Des remèdes d'Orient : chacun retrouve la moitié de ses points de vie et de la [santé](sante).
- Un livre savant : la [recherche](recherche) en cours avance d'un coup. Il ne le montre que si une recherche est lancée.
- Une épée céleste, posée à la [forge](forge). Il ne la montre que si vous avez une forge.

## Ce que ça change
Le métal céleste ne sert plus seulement aux armes. Et le bois ou la nourriture en trop deviennent des pièces, même sans météorites.

## Comment en tirer parti
- Vendez-lui ce que vous avez en petite quantité dans vos réserves : il le paie mieux.
- Des impôts lourds passent mieux dans un village nourri et reposé. Avec la faim en plus, la grève menace.
- Gardez toujours une dizaine de pièces : il ne prévient pas longtemps à l'avance.
- Il ne se met pas en route tant que des pillards sont sur la carte, et repart si le marché tombe.
