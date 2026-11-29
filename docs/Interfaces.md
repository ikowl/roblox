# Interfaces entre agents

Chaque agent ne touche que ses dossiers. Il utilise le code des autres **seulement** à travers les fonctions listées ici. Toute nouvelle fonction publique doit être ajoutée à cette note dans la même PR.

## Remotes (`src/shared/Net/Remotes.luau`)

| Nom | Sens | Arguments |
| --- | --- | --- |
| `DataChanged` | serveur → client | `(key, value)` |
| `Announce` | serveur → tous | `(message, color?)` |
| `GetData` | client → serveur | `() -> PlayerData` |

## DataService (serveur)

- `DataService.get(player) -> PlayerData?`
- `DataService.update(player, key, fn)` : la seule façon de modifier une donnée joueur.
- `DataService.playerReady` : signal `(player, data)`.

## DataController (client)

- `DataController.get() -> PlayerData?` (lecture seule)
- `DataController.changed` : signal `(key, value)`.

## Données (`src/shared/Data`)

- `Lookup.Catches[id]`, `Lookup.Worlds[id]`, `Lookup.Rods[id]`, `Lookup.Baits[id]`, `Lookup.Classes[id]`, `Lookup.Crates[id]`.
- `Rarities[id]`, `Mutations` (liste).
