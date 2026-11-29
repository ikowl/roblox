# Restaurant et service du soir

Chiffres : `src/shared/Data/RestaurantConfig.luau` et `Customers.luau`. Cette note explique l'intention.

## Déroulé

1. Cuisiner des plats (voir [[Recettes]]), puis aller à l'enseigne « SUSHI » de la terrasse et appuyer sur **F** : le service dure 2 minutes. Sans plat prêt, il ne s'ouvre pas.
2. Les clients arrivent par le ponton, s'assoient et commandent une recette. Leur bulle montre le plat, la patience et si on en a en stock.
3. Appuyer sur E sur le client pour le servir. Le serveur prend le meilleur plat de la bonne recette.
4. À la fin (ou en refermant avec l'enseigne), un bilan affiche clients servis, perdus, recettes, pourboires et réputation.

## Paiement

Prix du plat x 1,25 (le restaurant paye mieux que le comptoir) x type de client, plus un pourboire jusqu'à 30 % du prix si le client est servi vite.

## Clients

| Client | Niveau mini | Patience | Paye | Réputation |
| --- | --- | --- | --- | --- |
| Villageois | 1 | x1 | x1 | x1 |
| Marin | 1 | x1,3 | x1,15 | x1 |
| Gourmet | 2 | x0,8 | x2 | x1,5 |
| Critique | 3 | x0,7 | x1,5 | x3 (gain et perte) |

## Réputation

5 niveaux, atteints à 0, 100, 300, 700 et 1 500 points. Servir un client donne 10 points (+5 si le plat est de qualité 1,2 ou plus), un client qui part fâché en retire 8. Un niveau de plus donne un client de plus en même temps (2 au niveau 1, 6 au niveau 5), des arrivées plus rapides et de nouveaux types de clients.

## Technique

- Le serveur (`RestaurantService`) gère les clients et l'argent. Chaque joueur fait son propre service.
- Les clients sont dessinés côté client (`RestaurantController`) : seul le joueur concerné les voit.
- Le décor (`Worlds/Restaurant.luau`) fournit les repères : `RestaurantSign`, `RestaurantSeat` (6), `RestaurantDoor`, `RestaurantSpawn`.

## À venir

- Employé qui sert automatiquement, déco et améliorations du restaurant.
- Cycle jour et nuit : le service du soir au crépuscule.
- Vrais personnages et sons (la silhouette voxel des clients est provisoire).
