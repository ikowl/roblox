---
date: 2026-11-29
agent: Gameplay pêche
pr: Sirène (empilée sur la PR 8 restaurant)
---

# Sirène et bénédictions

## Fait

- La sirène apparaît près du ponton 5 minutes toutes les 20 minutes (`SirenConfig`), avec une annonce au serveur.
- Prompt « Offrir un plat » : le serveur tire 3 bénédictions parmi 4 actives, le joueur en choisit une, le plat (qualité ≥ 0,8) est consommé. Une bénédiction par joueur et par visite.
- Bénédictions (`Data/Blessings`) : Chant des marées (chance x1,5, 15 min), Écailles dorées (Dorée x5, 10 prises), Sérénade (pourboires +30 %, un service), Main sûre (zones x1,25, 15 min). Souffle des profondeurs existe mais reste désactivée jusqu'à la plongée.
- Effets branchés dans FishingService, CookingService et RestaurantService via `SirenService.multiplier`.
- Nouvelle clé joueur `blessings` (valeur par défaut `{}`, rien à migrer).

## Décisions prises

- Pas de cycle jour/nuit dans le jeu : la « nuit » est une fenêtre de temps serveur. À remplacer quand l'ambiance jour/nuit existera.
- Durées stockées en `os.time()` pour survivre à une déconnexion.
- Modèle de sirène voxel provisoire (le fil art le remplacera).

## Reste à faire / pour la tâche suivante

- Test dans Studio (la PR n'a pas été exécutée) : apparition, offrande, chaque bénédiction, expiration.
- Affichage des bénédictions actives dans le HUD (fil UI).
- Raretés 1/N : le Chant des marées devra rester plafonné par la règle de chance.
