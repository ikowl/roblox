# Abysses : règles pour Claude

Jeu de pêche et de sushis sur Roblox, en Luau, synchronisé dans Studio avec Rojo. Répondre en français.

## Démarrer une tâche

- Une tâche = une session neuve = une branche = une PR. Ne pas enchaîner plusieurs tâches dans la même conversation : on repart du résumé, pas de l'historique.
- Lire le dernier résumé dans `docs/Taches/`. Lire `docs/GDD.md` seulement pour une décision de conception.
- Ne pas lire de gros fichiers pour chercher : demander à l'agent `explorateur`.

## Agents (`.claude/agents/`)

La session principale planifie, découpe la tâche et délègue. Chaque agent part d'un contexte vide et ne rend qu'un rapport court.

| Besoin | Agent | Modèle |
| --- | --- | --- |
| Trouver un fichier, une fonction, une note | `explorateur` | Haiku |
| Logique serveur et client, remotes, sauvegarde | `gameplay` | Sonnet |
| Chiffres et contenu (`src/shared/Data`) | `donnees` | Sonnet |
| Écrans et menus (`src/client/UI`) | `interface` | Sonnet |
| Lieux, modèles, effets, sons (`Worlds`, `Art`) | `monde` | Sonnet |
| Vérifier avant de dire « fini » | `verificateur` | Sonnet |
| Résumé de fin de tâche, notes | `archiviste` | Haiku |

Pour une petite tâche (un seul fichier), on la fait directement, sans agent.
Des agents qui touchent des dossiers différents peuvent travailler en parallèle.

## Règles de code

- `--!strict` en tête de chaque fichier.
- Les chiffres du jeu vivent dans `src/shared/Data`, jamais en dur.
- Le serveur décide de tout ce qui a de la valeur. Le client demande et affiche.
- Données joueur : seulement via `DataService.update`. Pas de renommage de clé de `PlayerTemplate` sans migration.
- Tirages : `Util/WeightedRandom`, côté serveur.
- Code d'un autre dossier : seulement à travers `docs/Interfaces.md`, à mettre à jour dans la même PR.

## Finir une tâche

1. `verificateur` : relecture, playtest Studio, pires moments. On ne dit pas « c'est fait » sans ce passage.
2. `archiviste` : résumé dans `docs/Taches/`, technique réussie dans `docs/Savoir-faire/`.
