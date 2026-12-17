# 8. Les apocalypses

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

Les apocalypses arrivent après la V1 (décision du PO, 16/12) : le socle commun (#60), le séisme 🔵 (#74) et leur prévision (#78) au **Sprint 19** ; la pluie de météorites (#77) au **Sprint 21**, avec la forge ; la tornade (#75) et le tsunami (#76) restent au Backlog.

## 8.1 Règles communes (#60)
| Règle | Valeur | Statut |
|---|---|---|
| Déclenchement | Rare et aléatoire, ou selon la difficulté. Chaque événement a une zone, une intensité et une durée. | 🔵 |
| Fréquence | Réglage du menu : jamais, rare, normale, fréquente. | 🔵 |
| Prévision | Avec une sorcière ou un observatoire, toute vraie apocalypse est annoncée. Sans eux, seulement les signes naturels juste avant : animaux qui fuient, ciel qui change, sol qui tremble. | 🔵 |
| Alerte | Un toast ; un clic amène la caméra sur la zone. | 🔵 |
| Sonner l'alarme | Un bouton envoie tout le monde à l'abri ; un second clic renvoie au travail. | 🔵 |
| Se protéger | Chaque apocalypse a sa parade, comme les digues contre le tsunami. Une version simple de chaque parade existe dès le début : abri en bois, digue simple, fondations renforcées par un artisan. La bibliothèque les améliore (#85). | 🔵 |
| Matériau | Bois ou pierre change la résistance des bâtiments ([tableau](05-batiments.md#bois-ou-pierre)). | 🔵 |
| Dégâts aux bâtiments | Multipliés par le coefficient de destruction (entretien) et selon le matériau. | 🔵 |
| Dégâts aux personnages | Points de vie et santé. | 🔵 |
| Dégâts aux ressources | Arbres abattus, rochers fendus. | 🔵 |
| Effondrements | Un bâtiment détruit blesse les unités proches. | 🔵 |
| Opportunités | Chaque apocalypse laisse des ressources à récolter. | 🔵 |
| Traces | Cratères, débris, arbres couchés, qui s'effacent avec le temps. | 🔵 |
| Débogage | Une commande pour déclencher chaque apocalypse. | 🔵 |

## 8.2 Le catalogue
| | Séisme (#74) | Tornade (#75) | Tsunami (#76) | Pluie de météorites (#77) |
|---|---|---|---|---|
| **Ordre** | le premier 🔵 | | demande de l'eau (#73, Backlog) | |
| **Signes** | animaux qui fuient, oiseaux qui s'envolent, léger grondement | naît d'un orage ; ciel qui s'assombrit, vent très fort | la mer se retire, les animaux fuient vers l'intérieur | traînées de feu ; un cercle d'ombre au sol avant chaque impact |
| **Déroulé** | secousse de l'écran selon la magnitude (1 à 5) et la distance à l'épicentre ; répliques plus faibles dans les minutes qui suivent | un tourbillon traverse la carte sur une trajectoire sinueuse, à peu près à la vitesse d'un villageois : on peut lui échapper | une vague envahit la bande côtière, plus ou moins loin selon l'intensité ; l'eau se retire et laisse un sol détrempé qui ralentit | impacts à des points tirés au hasard dans une zone |
| **Bâtiments** | dégâts selon la distance, × coefficient de destruction ; les mal entretenus s'effondrent | lourds dégâts | endommagés | dégâts de zone |
| **Personnages** | perdent l'équilibre, immobilisés quelques secondes | projetés et blessés ; les plus lourds (chevalier) résistent mieux | emportés et gravement blessés | dégâts de zone |
| **Décor** | fissures, arbres qui tombent | arbres arrachés, débris | ressources submergées un moment | cratères ; arbres qui prennent feu autour |
| **Se protéger** | bon entretien ; le **bois** résiste mieux que la pierre ; fondations renforcées par un artisan ; éloigner les gens des bâtiments fragiles | **abri** ; bâtiments en **pierre** ; haies brise-vent | **digues** 🔵 ; construire loin du rivage ; pierre plutôt que bois ; évacuer | **abri** ; évacuer la zone annoncée par l'observatoire |
| **Opportunité** | **filons** d'or et de pierre le long des brèches 🔵 | **bois déjà coupé** dispersé, à ramasser 🔵 | bois flotté, poissons et coquillages, limon fertile 🔵 | **métal céleste** dans les cratères 🔵 |

Sauf mention 🔵, le contenu de ce tableau est 🔵 proposé.

## 8.3 Prévoir les apocalypses (#78)
🔵 Ni la sorcière ni l'observatoire ne ratent une vraie apocalypse (100 % de rappel). Les deux peuvent donner de fausses alertes.

| | Sorcière | Observatoire |
|---|---|---|
| Disponible | dès le début 🔵 | après la technique « Astronomie » (#85) 🔵 |
| Ce qu'elle annonce | le type et une zone approximative 🔵 | une zone précise 🔵 |
| Délai | environ une journée de jeu avant 🔵 | plusieurs journées avant 🔵 |
| Fausses alertes | 4 sur 10 au début, moins avec l'intelligence et l'expérience 🔵 | 1 sur 10 🔵 |

- Exemple de toast 🔵 : « La sorcière pressent un séisme au nord, d'ici demain ».
- Une fausse alerte se termine sans rien, suivie d'un toast « Fausse alerte » 🔵.
- Le joueur peut alors évacuer, sonner l'alarme, se mettre à l'abri ou entretenir ses bâtiments.

## 8.4 Autres idées, à ouvrir en tickets plus tard
Incendie de forêt qui se propage, inondation, sécheresse, blizzard, éruption volcanique, éclipse, épidémie (liée à la santé, #68), nuée de criquets (liée à la nourriture).
