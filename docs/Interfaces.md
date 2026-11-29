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

## Art (`src/shared/Art`, client et serveur)

- `FishArt.build(catchId, length?) -> Model` : modèle 3D d'une prise, tête vers -Z, à la longueur voulue en studs. Un mesh placé dans `ReplicatedStorage.Assets.Catches.<Id>` remplace le modèle voxel.
- `FishArt.hasCustomModel(catchId) -> boolean`
<<<<<<< HEAD
- `Archetypes.<Forme>(look) -> Spec` : 15 formes de base (Fusiform, Tall, Flat, Eel, Round, Shark, Ray, Jelly, Crab, Octopus, Squid, Shell, Boot, Bottle, Chest).
- `Looks[catchId]` : forme + couleurs + motif de chaque prise ; `Looks.default[kind]` sinon.
- `RarityFx.apply(model, rarityId, mutationId?) -> stop()` : contour, aura, lumière, yeux lumineux, arc-en-ciel selon la rareté ; couleur ou matière selon la mutation. `RarityFx.sizeMultiplier(rarityId, mutationId?)`.
=======
>>>>>>> 163945398ccdaa94dc51128aa89ee2dbf77792bf
- `VoxelModel.build(name, boxes, scale?) -> Model`, `VoxelModel.mirror(boxes, box)`, `VoxelModel.silhouette(model, color, transparency)`, `VoxelModel.fade(model, alpha)`.
- `Sounds.play(name, at?)`, `Sounds.loop(name)`, `Sounds.stop(name)` : sons par nom, définis dans `Sounds.luau` (id vide = ignoré).

## Décor (`src/server/Worlds`, serveur)

- `Ambience.apply(worldId)` : lumière, nuages et eau d'un monde.
<<<<<<< HEAD
- `ArtGallery.start()` : vitrine de tous les modèles au large (x = 220), dans Studio seulement.
=======
>>>>>>> 163945398ccdaa94dc51128aa89ee2dbf77792bf
- `Props.palm`, `Props.lighthouse`, `Props.hut`, `Props.barrel`, `Props.crate`, `Props.lantern`, `Props.rowboat`, `Props.campfire`, `Props.dryingRack`, `Props.trophy` : éléments de décor voxel réutilisables.
