# Abysses

Jeu de pêche Roblox (nom provisoire) : plusieurs mondes, classes, crates et un grand codex de prises.

## Installation (une fois)

1. Installer [Rokit](https://github.com/rojo-rbx/rokit), puis dans ce dossier : `rokit install` (installe Rojo, Wally, StyLua, Selene).
2. `wally install` pour télécharger ProfileStore dans `ServerPackages/`.
3. Dans Roblox Studio, installer le plugin Rojo (`rojo plugin install`).
4. `rojo serve`, puis dans Studio : plugin Rojo, **Connect**.
5. Pour que Claude puisse piloter Studio (code en direct, playtests, logs) : activer le serveur MCP intégré à Studio. Le fichier `.mcp.json` de ce dépôt le déclare pour Claude Code (Windows : `%LOCALAPPDATA%\Roblox\mcp.bat`).

Sans l'étape 2, le jeu démarre quand même mais ne sauvegarde rien (un avertissement s'affiche dans la sortie).

## Organisation

| Dossier | Contenu |
| --- | --- |
| `src/shared/Data` | Toutes les données du jeu : prises, raretés, mondes, cannes, classes, crates |
| `src/shared/Net` | Liste des échanges client-serveur |
| `src/server/Services` | Logique serveur (sauvegarde, pêche, économie) |
| `src/client/Controllers` | Logique client |
| `src/client/UI` | Interfaces |
| `docs/` | Vault Obsidian : conception, notes par monde et par prise, résumés de tâches |

Ouvrir `docs/` comme vault dans Obsidian. Les règles pour les agents Claude sont dans `CLAUDE.md`.

Pour reprendre le travail : `CURRENT_TASK.md`, puis `GAME_DOCUMENTATION.md` (carte du code) et `CHANGELOG.md`.
