# Le marché

![](res://assets/civilizations/bretons/buildings/market/market.png)

## Ce que c'est
Une petite halle de bois au toit rose, avec son étal à l'auvent rayé et la balance du changeur. On y échange du [bois](bois) ou de la [nourriture](nourriture) contre de l'[or](or). C'est la seule source d'or qui ne s'épuise pas.

## Comment ça marche
- Il coûte {marche.cout}, a {marche.pv} PV et occupe {marche.emprise} m de côté. Il se bâtit dès le début, sans or ni recherche, en bois ou en pierre.
- Sélectionnez le marché : sa fiche propose un lot de {marche.lot} or contre {marche.prix_bois} bois, ou contre {marche.prix_nourriture} nourriture. L'échange est immédiat.
- Ces prix sont ceux d'un cours normal. **Le cours** suit l'offre et la demande : abondante dans vos réserves, une ressource vaut moins ; rare, elle vaut plus. Plus le village compte d'habitants, plus il lui faut de réserves.
- **Chaque échange le fait bouger** : l'or acheté monte de {marche.hausse} %, la ressource donnée baisse de {marche.vente} %. Mais s'il vous en reste peu, elle devient rare, et peut valoir plus qu'avant. Sans nouvel échange, la moitié de l'écart s'efface toutes les {marche.baisse} minutes.
- La fiche montre le cours de chaque ressource, une flèche s'il monte ou baisse, et sa courbe des derniers mois.
- Le prix est le même pour tout le village : un second marché n'y change rien.

## Le krach
- **La peur fait bouger les prix** : une attaque annoncée ou lancée, un habitant frappé ou tué, un bâtiment perdu, une apocalypse. L'or et la nourriture montent, le bois et la pierre baissent.
- Trop de malheurs d'un coup, et c'est **le krach** : la fiche du marché l'annonce. Au pire, le bois ne vaut plus que la moitié de son cours.
- Une attaque repoussée calme déjà la peur, puis elle diminue de moitié toutes les {krach.accalmie} secondes. Tant que des ennemis marchent sur le village, elle retombe bien plus lentement.

## Ce que ça change
Quand les rochers proches sont vides, le village peut encore payer ses soldats. Mais l'or du marché est cher : les gisements lointains restent la meilleure affaire.

## Comment en tirer parti
- Achetez peu, mais souvent : un gros achat d'un coup coûte bien plus cher.
- Donnez ce que vous avez en trop, et attendez qu'une flèche redescende avant d'acheter.
- Achetez votre or avant la bataille. Pendant un krach, donnez de la nourriture plutôt que du bois.
- Après un malheur, la pierre du marchand est bradée : c'est le moment de rebâtir.
- Gardez de la nourriture pour vos habitants avant d'en vendre.
- Avec la technique « Monnaie », on y frappe des pièces, des marchands y passent et le village paie des impôts : voir [la monnaie](monnaie).
- Voir aussi : [l'or](or), [les camps de récolte](camps), [la grande carte](carte).
