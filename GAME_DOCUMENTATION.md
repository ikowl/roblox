# Abysses : architecture du jeu

Carte courte du code. Détail des fonctions et remotes : `docs/Interfaces.md` (source de vérité, ne pas dupliquer ici). Conception et décisions : `docs/GDD.md`. Chiffres : `src/shared/Data`.

## Boucle de jeu

Pêche (ligne, mini-jeu) → aquarium → cuisine de sushis (mini-jeu de gestes) → vente au comptoir ou service au restaurant (clients PNJ, pourboires, réputation) → investissement (cannes, aquarium, restaurant, mondes). Autour : classes et talents, crates, compagnons, sirène et bénédictions, récompenses journalières, boutique et passes Robux, tutoriel, classements.

## Dossiers

| Dossier | Rôle | Agent |
| --- | --- | --- |
| `src/shared/Data` | Tous les chiffres et contenus (prises, raretés, mondes, cannes, appâts, classes, crates, recettes, clients, produits, `PlayerTemplate`) | `donnees` |
| `src/shared/Net/Remotes.luau` | Liste unique des échanges client ↔ serveur | `gameplay` |
| `src/shared/Util` | Fonctions pures : `WeightedRandom`, `Odds`, `Pricing`, `Aquarium`, `Streak`, `Daily`, `Reputation` | `gameplay` |
| `src/shared/Art` | Modèles voxel des prises et PNJ, animations, lueurs de rareté, sons | `monde` |
| `src/server/Services` | Logique serveur : un service par système | `gameplay` |
| `src/server/Worlds` | Construction du décor (îles, plots, restaurant, props, ambiance) | `monde` |
| `src/client/Controllers` | Logique client : pêche, cuisine, restaurant, sirène, effets | `gameplay` |
| `src/client/UI` | HUD, menus (`Menus/`), mini-jeux, tutoriel, `Kit` (composants communs) | `interface` |

Points d'entrée : `src/server/init.server.luau`, `src/client/init.client.luau`.

## Systèmes et fichiers clés

| Système | Serveur | Client | Données |
| --- | --- | --- | --- |
| Sauvegarde | `DataService` (ProfileStore, seul point d'écriture : `update`) | `DataController` | `PlayerTemplate` |
| Pêche | `FishingService` | `FishingController` (jauge de lancer), `UI/ReelMinigame`, `CombatGauge`, `Util/CastGauge` | `Catches`, `Rarities`, `Rods`, `Baits`, `FishingConfig`, `Worlds`, `Mutations` |
| Cuisine | `CookingService` | `KitchenController`, `UI/KitchenPanel`, `CookingMinigame` | `Recipes`, `Ingredients`, `CookingConfig` |
| Restaurant | `RestaurantService`, `PlotService` | `RestaurantController`, `UI/ServiceHud` | `RestaurantConfig`, `Customers`, `Plots` |
| Classes et talents | `AbilityService` | `AbilityController`, `UI/AbilityGauge` | `Classes` |
| Crates et compagnons | `CrateService`, `CompanionService` | `Menus/CratesMenu`, `CompanionsMenu` | `Crates`, `Companions`, `Cosmetics` |
| Boutique et Robux | `ShopService`, `ProductService` | `Menus/ShopMenu`, `PremiumMenu` | `ShopConfig`, `Products` |
| Sirène | `SirenService` | `SirenController`, `UI/SirenPanel`, `BlessingHud` | `SirenConfig`, `Blessings` |
| Journalier, séries | `DailyService` | `Menus/DailyMenu`, `UI/StreakBar` | `DailyRewards` |
| Paliers et boss | `BossService` (+ `FishingService.setBusy`) | `BossController`, `UI/BossDuel`, `UI/ReelMinigame` | `Worlds`, `Bosses`, `BossConfig`, `Rods` |
| Tutoriel, PNJ | `TutorialService`, `Worlds/Guides` | `UI/TutorialController`, `Dialog` | `Tutorial`, `Npcs` |
| Classements | `LeaderboardService`, `Worlds/Leaderboards` | `Hud` | n/a |
| Décor | `Worlds/Island`, `StarterBay`, `Plot`, `Props`, `Restaurant`, `Ambience`, `ArtGallery` | `EffectsController` | n/a |

## Règles d'interaction

- Le client demande via un remote, le serveur valide et décide ; l'état revient par `DataChanged`.
- Un dossier n'appelle le code d'un autre dossier que par une fonction listée dans `docs/Interfaces.md`.
- Tirages seulement via `Util/WeightedRandom`, côté serveur.
- Aucune clé de `PlayerTemplate` renommée sans migration.

## Limites connues

- Ids Robux à 0 dans `Data/Products.luau` (à créer sur le Creator Hub).
- Plusieurs ajouts restent « non testés dans Studio » : voir `docs/Taches/`.
- Les notes `docs/` forment un vault Obsidian ; le coffre personnel d'Arthur (« Rob ») est séparé et n'est pas dans ce dépôt.
