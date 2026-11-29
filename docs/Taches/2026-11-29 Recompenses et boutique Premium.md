
## Suite : classes v2 (interface)

- `UI/AbilityGauge.luau` : jauge du talent (touche R) en bas de l'écran. Trois états : prêt (doré, pulsé), actif (temps ou usages restants), recharge (minuteur). Un clic fait comme la touche R. Lit `data.abilities` ; le serveur reste maître de la recharge.
- `UI/KitchenPanel.luau` : le prix des ingrédients affiche la remise de classe (Alchimiste -30 %) avec l'ancien prix, avec la même formule que `CookingService.buyIngredient`.
- Non testé dans Studio : à vérifier (position de la jauge sur mobile, texte du bouton remisé).

## Suite : crates v2 (interface)

- `Menus/CompanionsMenu.luau` (touche N, bouton « Compagnons ») : cartes des 6 compagnons, équiper ou retirer (`EquipCompanion`), un seul à la fois.
- `CratesMenu` : noms des compagnons et des cosmétiques dans les lots, étoile ★ sur les grosses récompenses, ligne de pitié (« garantie dans N ouvertures au plus »), crates d'événement visibles seulement quand le joueur en possède.
- Non testé dans Studio.

## Suite : passes d'avantage ET cosmétiques (décision d'Arthur : « les 2 »)

- Les passes d'avantage restent (pièces x2, chance +30 %, XP +50 %). Les crates Robux restent cosmétiques, chances affichées.
- Nouveau : passe « Collection de bouchons » (5 bouchons, `Pass.cosmetics`) et achats directs `Products.cosmeticPacks` (Bouchon des abysses, Bouchon étoilé), proposés en haut de l'onglet Collection. Donnés par `ProductService` (passe possédé ou reçu), sans doublon.
- Les ids Robux sont toujours à 0 : à créer sur le Creator Hub puis à coller dans `Data/Products.luau`.

## Corrections après le test Studio (PR 11 à 15)

- Looks ajoutés pour Dorade céleste, Méduse nébuleuse, Raie fantôme et Le Premier Poisson.
- `Kit.upper` : majuscules avec accents (« SECRÈTE »).
- Lueur des prises extrêmes plafonnée (`RarityFx` : luminosité 1,5, portée 10).
- Cadeau du lancement : attend la fin du tutoriel et la fermeture des fenêtres, au lieu d'un seul essai à 3 s.
- Prix remisé en cuisine : « +5 : 7 p, avant 10 ».
- Dompteur : 0,5 pièce/min par prise est le chiffre voulu (docs/Classes.md) ; 11 prises donnent donc environ 5 pièces/min. Très faible : chiffre à relever par le fil game design.
