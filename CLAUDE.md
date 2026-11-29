# Abysses : règles pour les agents Claude

Jeu de pêche Roblox en Luau, synchronisé dans Studio avec Rojo. Répondre en français.

## Avant de commencer une tâche

1. Lire `docs/GDD.md`, `docs/Interfaces.md` et le dernier résumé dans `docs/Taches/`.
2. Lire seulement les notes utiles à la tâche (économiser le contexte).
3. Une tâche = un chat = une branche = une PR.

## Modèles

- Opus : planification, conception, décisions qui touchent plusieurs systèmes.
- Sonnet : écrire et relire le Luau au quotidien.
- Haiku (sous-agents) : collecter de l'information (docs, recherche dans le dépôt).

## Qui touche quoi

| Dossier | Agent |
| --- | --- |
| `src/shared/Data` | Game design et équilibrage |
| `src/server/Services`, `src/shared/Net` | Systèmes et données, gameplay pêche |
| `src/client/Controllers` | Gameplay pêche |
| `src/client/UI` | Interface |
| `src/server/Worlds`, `src/shared/Art` | Mondes, art et sons |
| `docs/` | Tous (chacun ses notes) |

Utiliser le code d'un autre agent seulement via `docs/Interfaces.md`. Une nouvelle fonction publique s'ajoute à cette note dans la même PR.

## Règles de code

- `--!strict` en tête de chaque fichier.
- Les chiffres du jeu vivent dans `src/shared/Data`, jamais en dur dans un script.
- Le serveur décide de tout ce qui a de la valeur (prise, pièces, crate). Le client demande et affiche.
- Toute modification de données joueur passe par `DataService.update`.
- Tirages aléatoires : `Util/WeightedRandom`, côté serveur uniquement.
- Ne jamais renommer une clé de `PlayerTemplate` sans migration.

## En fin de tâche

Écrire un résumé dans `docs/Taches/AAAA-MM-JJ Titre.md` (modèle : `_Modele.md`) : ce qui est fait, les décisions, la suite.
