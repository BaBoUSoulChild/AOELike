# La météo

![L'orage, à côté de l'horloge](res://assets/shared/ui/weather_storm.png)

## Ce que c'est
Tous les temps sont possibles : grand soleil, nuages, vent fort, brouillard, pluie, orage, neige, canicule. L'icône à côté de l'horloge montre le temps qu'il fait ; un message annonce chaque changement.

## Comment ça marche
- Chaque temps dure quelques minutes, puis laisse la place à un temps voisin, avec une transition douce d'environ {meteo.transition} secondes. Jamais de neige juste après la canicule.
- **Nuageux** : plus d'ombres de nuages sur le sol. **Vent fort** : arbres et herbe plus agités.
- **Brouillard** : un voile qui se lève peu à peu dans la matinée. On voit {meteo.brouillard_vue} % moins loin.
- **Pluie** : gouttes, sol plus sombre, flaques. Vos humains marchent {meteo.pluie_deplacement} % moins vite et récoltent {meteo.pluie_recolte} % moins vite.
- **Orage** : pluie forte, éclairs. Les bâtiments s'usent {meteo.orage_usure} fois plus vite. La foudre frappe parfois un arbre, qui perd la moitié de son bois, ou un bâtiment mal entretenu, qui prend {meteo.foudre_degats} points de dégâts. En mer, les [bateaux](bateaux) souffrent et la [pêche](peche) s'arrête.
- **Neige** : flocons, et le sol blanchit peu à peu ; il fond ensuite. Déplacements {meteo.neige_deplacement} % plus lents, le même froid que la nuit loin des bâtiments ([le jour et la nuit](jour-et-nuit)), usure ×{meteo.neige_usure}.
- **Canicule** : l'air ondule, l'herbe jaunit. En plein soleil, la récolte ralentit de {meteo.canicule_recolte} %.
- La fréquence de chaque temps dépend du climat et de la saison.

## Ce que ça change
Une pluie ou une neige ralentit tout le village ; un orage use et menace les bâtiments négligés.

## Comment en tirer parti
- Avant l'hiver, entretenez vos bâtiments : la neige et l'orage les usent plus vite ([entretien](entretien)).
- Sous la neige, gardez vos humains près des bâtiments : ils n'y ont pas froid.
