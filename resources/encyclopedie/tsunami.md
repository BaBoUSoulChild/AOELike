# Le tsunami

## Ce que c'est
Une vague géante qui sort de la mer et envahit la côte. C'est la quatrième des [apocalypses](apocalypses), après le [séisme](seisme), la [tornade](tornade) et la [pluie de météorites](meteorites). Elle ne frappe que si la carte a une mer (voir [la mer et les lacs](eau)) ; les lacs ne font pas de vague. Sa force va de {tsunami.magnitude_min} à {tsunami.magnitude_max}.

## Comment ça marche
- **Les signes** : la mer se retire de {tsunami.recul_min} à {tsunami.recul_max} m selon la force et laisse le sable à nu, les bêtes s'enfuient, les oiseaux s'envolent. Un toast dit où.
- **La vague** déferle sur une côte de {tsunami.largeur_min} m de large (force 1) à {tsunami.largeur_max} m (force {tsunami.magnitude_max}). Elle avance à {tsunami.vitesse} m/s, presque deux fois plus vite qu'un villageois ({tsunami.villageois} m/s) : quand elle arrive, il est trop tard pour courir. Elle entre dans les terres de {tsunami.portee_min} m (force 1) à {tsunami.portee_max} m (force {tsunami.magnitude_max}) face à son centre, moins loin vers les deux bouts.
- **L'eau reste** {tsunami.reste} s, puis se retire en {tsunami.retrait} s.
- **Les bâtiments** touchés perdent jusqu'à {tsunami.degats} % de leurs PV maximum par point de force, au bord de la mer, moins plus loin. Le bois encaisse tout ; la pierre n'en subit que {tsunami.pierre} %. Un bâtiment mal entretenu en subit jusqu'à trois fois plus (voir [l'entretien](entretien)). Un bâtiment qui n'y survit pas s'effondre.
- **Les personnages** pris par l'eau sont emportés vers l'intérieur des terres, de {tsunami.emporte} m plus {tsunami.emporte_par} m par point de force, et blessés de {tsunami.blessure} PV par point de force. Ceux qui sont à l'[abri](abri) ne risquent rien.
- **Les ports** ([de pêche](port-de-peche) ou [chantier naval](chantier-naval)) prennent la vague avant tous les autres bâtiments, avec {tsunami.rive} % de dégâts en plus. Aucune digue ne protège leur quai.
- **Les [bateaux](bateaux)** à moins de {tsunami.bateau_cote_metres} m de la rive perdent {tsunami.bateau_cote} % de leurs PV par point de force : ils se brisent dès la force 3, et leurs occupants sont rejetés sur la plage. À une force moindre, la vague les jette à terre ; leur équipage les [remet à l'eau](bateaux). À plus de {tsunami.bateau_large_metres} m, ils n'en perdent que {tsunami.bateau_large} %. Aux signes, ceux de la côte reposent sur le sable et ne peuvent plus partir.
- **Les bancs de poissons** de la côte fuient {tsunami.banc_vide} minutes, puis reviennent plus fournis (+{tsunami.banc_retour} %) pendant un mois (voir [la pêche](peche)).
- **L'eau éteint les feux** des arbres qu'elle recouvre (voir [la pluie de météorites](meteorites)).
- **La [digue](digue)** arrête l'eau. Chaque vague lui retire {tsunami.digue_choc} PV par point de force : une digue neuve tient jusqu'à la force {tsunami.digue_tient}. Si elle cède, l'eau passe la brèche, mais va {tsunami.digue_frein} % moins loin.
- **Après**, le sol reste détrempé {tsunami.detrempe} s : on y marche à {tsunami.detrempe_vitesse} % de sa vitesse. La boue sèche peu à peu.
- **Ce que la mer laisse** : du bois flotté, des poissons échoués et des coquillages sur la plage, en tas de {tsunami.bois_quantite} bois, {tsunami.poissons_quantite} nourriture pour les poissons et {tsunami.coquillages_quantite} pour les coquillages. Un villageois les ramasse comme du bois ou de la nourriture.
- **Le limon fertile** : une [ferme](ferme) que l'eau a atteinte et qui tient encore debout donne {tsunami.limon_bonus} % de nourriture en plus pendant {tsunami.limon_minutes} minutes, sans que son champ se vide plus vite.
- Quand l'eau se retire, un message fait le bilan : bâtiments touchés et détruits, habitants emportés, digues qui ont tenu ou cédé, fermes enrichies.
- Le fracas de la vague l'accompagne, plus fort quand la caméra est près.

![Un tas de coquillages](res://assets/shared/resources/debris_shells.png)

## Ce que ça change
La côte est le seul endroit menacé : à l'intérieur des terres, rien à craindre. Mais la mer est souvent du côté du village. Bâtir loin du rivage, ou derrière des digues, devient un vrai choix.

## Comment en tirer parti
- Dès que la mer se retire, sonnez l'[alarme](apocalypses) : à l'abri, personne ne risque rien. Ou éloignez vos habitants du rivage : ils ont {apocalypses.signes} secondes.
- Envoyez vos bateaux au large, à plus de {tsunami.bateau_large_metres} m, dès que la [sorcière](sorciere) annonce la vague : aux signes, c'est trop tard pour ceux qui sont à quai.
- Bâtissez une ligne de [digues](digue) entre la mer et ce qui compte. Pensez à la réparer après chaque vague.
- Préférez la pierre près de la côte, et gardez les bâtiments entretenus.
- Après la vague, envoyez des villageois ramasser le bois flotté, les poissons et les coquillages. Évitez la boue tant qu'elle n'a pas séché.
- Une ferme inondée mais debout vaut de l'or : réparez-la et moissonnez-la pendant que le limon l'enrichit.
- Voir aussi : [les apocalypses](apocalypses), [la digue](digue), [la mer et les lacs](eau), [l'abri](abri), [l'entretien](entretien).
