# Interfaces entre agents

Chaque agent ne touche que ses dossiers. Il utilise le code des autres **seulement** à travers les fonctions listées ici. Toute nouvelle fonction publique doit être ajoutée à cette note dans la même PR.

## Remotes (`src/shared/Net/Remotes.luau`)

| Nom | Sens | Arguments |
| --- | --- | --- |
| `DataChanged` | serveur → client | `(key, value)` |
| `Announce` | serveur → tous | `(message, color?)` |
| `GetData` | client → serveur | `() -> PlayerData` |
| `FishingState` | serveur → client | `(state, payload?)` : `Waiting`, `Bite` (réglages du mini-jeu), `Result` (`{item, isNew, isRecord, xp}`), `Escaped`, `Message` (texte) |
| `ReelResult` | client → serveur | `(success: boolean)` ; refusé si moins de `minReelSeconds` ou après `reelTimeout` |

## DataService (serveur)

- `DataService.get(player) -> PlayerData?`
- `DataService.update(player, key, fn)` : la seule façon de modifier une donnée joueur.
- `DataService.playerReady` : signal `(player, data)`.

## FishingService (serveur)

- `FishingService.addXp(player, amount)` : ajoute de l'XP et gère les montées de niveau.
- `FishingService.sellAll(player) -> number` : vend tout le sac, renvoie les pièces gagnées.
- Lancer : prompt « Pêcher » d'une partie taguée `FishingSpot` (attributs `World`, `BobberPosition`).
- Vente : prompt d'une partie taguée `Merchant`.

## Mondes (`src/server/Worlds`)

- `StarterBay.start()` : construit le décor provisoire, sauf si un modèle `StarterBay` existe déjà dans Workspace.

## DataController (client)

- `DataController.get() -> PlayerData?` (lecture seule)
- `DataController.changed` : signal `(key, value)`.

## Données (`src/shared/Data`)

- `Lookup.Catches[id]`, `Lookup.Worlds[id]`, `Lookup.Rods[id]`, `Lookup.Baits[id]`, `Lookup.Classes[id]`, `Lookup.Crates[id]`.
- `Rarities[id]` (avec `order`), `Mutations` (liste), `FishingConfig` (réglages de pêche, `xpToNextLevel(level)`).
- `Util/Pricing.catchValue(item) -> number` : valeur d'une prise, sans bonus de classe.

## UI (client)

- `Hud.create()`, `Hud.setStats(data)`, `Hud.setInventory(items)`, `Hud.setStatus(text, duration?)`, `Hud.announce(text, color?)`, `Hud.showCatch(result)`.
- `ReelMinigame.run(gui, params) -> boolean`.
