# Abysses : règles pour Claude

Jeu de pêche et de sushis sur Roblox, en Luau, synchronisé dans Studio avec Rojo. Répondre en français.

## Démarrer une tâche

- Une tâche = une session neuve = une branche = une PR. Ne pas enchaîner plusieurs tâches dans la même conversation : on repart du résumé, pas de l'historique.
- Lire d'abord `CURRENT_TASK.md`, puis le dernier résumé de `docs/Taches/`.
- `GAME_DOCUMENTATION.md` : carte du code (où est quoi). `docs/Interfaces.md` : fonctions et remotes publics. `docs/GDD.md` : seulement pour une décision de conception. `CHANGELOG.md` : historique des PR.
- Ne pas lire de gros fichiers pour chercher : demander à l'agent `explorateur`. Avec Grep, lire seulement la plage de lignes utile.
- Fichiers lourds : `Hud.luau` (800 lignes), `FishingService.luau`, `StarterBay.luau`, `Island.luau`, `docs/Interfaces.md` (17 Ko, lire par section).

## Économie de contexte

- Un fichier déjà lu et non modifié ne se relit pas. Modifications ciblées (Edit), pas de réécriture complète.
- Pas d'exploration globale ni de vérification en double. Réponses courtes, sans re-expliquer l'architecture.
- Avant de modifier un système : lister les scripts concernés et leurs appelants (Grep), ne pas toucher au reste. Ne jamais supprimer ou remplacer une fonctionnalité sans raison ni prévenir Arthur.
- Noms de tâches, sections et fichiers : décrire la fonctionnalité (« Série de prises »), pas la demande d'Arthur.
- Contexte long : proposer à Arthur de lancer `/compact` (ou une conversation neuve) entre deux étapes, jamais en pleine modification. Ces commandes ne peuvent être lancées que par lui.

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
2. `archiviste` : résumé dans `docs/Taches/`, technique réussie dans `docs/Savoir-faire/`, une ligne dans `CHANGELOG.md`, mise à jour de `CURRENT_TASK.md`.
3. Si un système ou un fichier clé change : corriger `GAME_DOCUMENTATION.md` (et `docs/Interfaces.md` pour les fonctions publiques).
