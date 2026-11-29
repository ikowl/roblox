# Recettes

Source de vérité : `src/shared/Data/Recipes.luau`. Prix du plat = valeur du poisson × multiplicateur × qualité (0,5 à 1,5 selon le mini-jeu).

| Recette | Poisson | Ingrédients | Multiplicateur | Gestes |
| --- | --- | --- | --- | --- |
| Nigiri de sardine | Sardine | Riz x1 | ×4 | Couper, Façonner |
| Maki au bar | Bar | Riz x1, Algue x1 | ×3,5 | Couper, Rouler, Trancher |
| Sashimi de pieuvre | Pieuvre | aucun | ×2,2 | Couper, Dresser |
| Plateau du Vieux Brochet | Le Vieux Brochet | Riz x3 | ×1,5 | Couper, Façonner, Trancher, Dresser |

Le marchand du port rachète le poisson cru à 60 % de sa valeur (`FishingConfig.rawSellMultiplier`). Un sushi de qualité moyenne rapporte donc 3 à 6 fois plus que le même poisson vendu cru ; plus le poisson est rare, plus le multiplicateur de la recette est bas.

Ingrédients au plan de travail : Riz (10 pièces les 5), Algue (15 pièces les 5). Départ : 5 riz, 2 algues.

À venir : une recette par espèce, recettes régionales par monde, recettes à débloquer.
