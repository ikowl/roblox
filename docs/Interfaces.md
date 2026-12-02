# Interfaces entre agents

Chaque agent ne touche que ses dossiers. Il utilise le code des autres **seulement** à travers les fonctions listées ici. Toute nouvelle fonction publique doit être ajoutée à cette note dans la même PR.

## Remotes (`src/shared/Net/Remotes.luau`)

| Nom | Sens | Arguments |
| --- | --- | --- |
| `DataChanged` | serveur → client | `(key, value)` |
| `Announce` | serveur → tous | `(message, color?)` |
| `GetData` | client → serveur | `() -> PlayerData` |
| `FishingState` | serveur → client | `(state, payload?)` : `Waiting` (`{zone: "perfect"|"good"|"correct"}`), `Bite` (réglages du combat : `biteWindow`, `assisted`, `zoneSize`, `zoneSpeed`, `cursorRise`, `cursorFall`, `fillRate`, `drainRate`, `reelPerSecond`, `tensionRise`, `pullRise`, `calmDuration`…), `Result` (`{item, isNew, isRecord, xp}`), `Escaped`, `Message` (texte) |
| `NpcTalk` | serveur → client | `(npcId)` : le joueur a utilisé « Parler » sur un PNJ |
| `ShopBuy` | client → serveur | `(kind: "Rod" \| "Bait", id, amount?) -> (ok, message)` ; lots d'appâts : `ShopConfig.baitPacks` |
| `EquipRod` | client → serveur | `(rodId) -> (ok, message)` |
| `ChooseClass` | client → serveur | `(classId) -> (ok, message)` ; niveau requis : `ShopConfig.classRequiredLevel` |
| `OpenCrate` | client → serveur | `(crateId) -> (reward?, message)` ; `reward = {itemType, itemId, amount, refund?}` |
| `TutorialAdvance` | client → serveur | `(stepId) -> boolean` ; seulement les étapes `talk` et `ui` |
| `TutorialSkip` | client → serveur | `() -> boolean` |
| `OpenKitchen` | serveur → client | `()` : le joueur a utilisé le plan de travail |
| `BuyIngredient` | client → serveur | `(ingredientId) -> (ok, message)` |
| `StartCooking` | client → serveur | `(recipeId) -> (params?, erreur?)` ; réserve le meilleur poisson |
| `FinishCooking` | client → serveur | `(scores) -> (plat?, erreur?)` ; une note 0-1 par geste |
| `ServiceEvent` | serveur → client | `(kind, payload)` : `Started` (`endsAt`, `duration`, `level`), `Arrive` (`id`, `typeId`, `recipeId`, `seat`, `readyAt`, `patience`), `Leave` (`id`, `reason` = served / angry / closing), `Ended` (bilan) |
| `ToggleService` | client → serveur | `() -> (state, message)` ; ouvre ou ferme le service |
| `ServeCustomer` | client → serveur | `(customerId) -> (ok, message, {pay, tip}?)` |
| `StartBoss` | client → serveur | `(spot: BasePart) -> (ok, message, info?)` ; `info = {name, recommendedRodTier, rodTier, resumePhase, phases}` ; refusé si boss vaincu, canne sous le tier du palier, ligne à l'eau ou trop loin |
| `BossState` | serveur → client | `(state, payload)` : `Phase` (`boss, phase, count, attack, announce, hpFrom, hpTo, fails, ease, reel` = réglages de `ReelMinigame`), `Special` (`window, hpFrom, hpTo`), `PhaseDone` (`phase, hp, last`), `Failed` (`phase, fails, kind, ease, retryIn`), `Victory` (`name, coins, xp, nextWorld, nextWorldEnabled, nextRodTier`), `Ended` (message?) |
| `BossAction` | client → serveur | `("Reel", success: boolean)` fin du combat de phase ; `("Special")` appui du coup spécial ; `("Quit")` abandon. Refusé si trop rapide ou hors fenêtre |
| `ReelResult` | client → serveur | `(success: boolean)` ; refusé si moins de `minReelSeconds` après la touche ou après `biteWindow + reelTimeout` |
| `CastCharge` | client → serveur | `(spot: BasePart)` : début du maintien du lancer en jauge ; le serveur note l'heure |
| `CastRequest` | client → serveur | `(spot: BasePart)` : relâche du bouton « Lancer » ; le serveur calcule la zone (`Util/CastGauge`) d'après le temps de maintien et applique le multiplicateur de chance ; le serveur vérifie le tag `FishingSpot` et la distance (`castButtonDistance`) |

## DataService (serveur)

- `DataService.get(player) -> PlayerData?`
- `DataService.update(player, key, fn)` : la seule façon de modifier une donnée joueur.
- `DataService.playerReady` : signal `(player, data)`.
- `DataService.changed` : signal `(player, key, value)` après chaque `update`.

## FishingService (serveur)

- `FishingService.addXp(player, amount)` : ajoute de l'XP et gère les montées de niveau.
- `FishingService.sellAll(player) -> number` : vend tout le sac, renvoie les pièces gagnées.
- Lancer : prompt « Pêcher » d'une partie taguée `FishingSpot` (attributs `World`, `BobberPosition`). Pendant une session, le serveur pose l'attribut `Occupant` (UserId) sur le spot et grise son prompt (« Occupé ») : un seul pêcheur par spot.
- Vente : prompt d'une partie taguée `Merchant`.

## BossService (serveur) et paliers de profondeur

- `Data/Worlds` = les 10 paliers (`depth`, `requiredRodTier`, `bossId?`, `enabled`) ; l'id du palier 1 reste `StarterBay`. `Data/Rods.tier` : niveau de la canne. Pêcher dans un palier : `unlockedWorlds[id]` ET `rod.tier >= requiredRodTier` (vérifié par `FishingService`).
- `Data/Bosses` (phases, vie sur 100, récompenses), `Data/BossConfig` (durées, aide après échecs) ; `Lookup.Bosses[id]`. Nouvelle clé sauvegardée : `defeatedBosses`.
- `BossService.isActive(player) -> boolean`. Vaincre un boss : `defeatedBosses[id] = true`, palier suivant ajouté à `unlockedWorlds`, pièces et XP.
- `FishingService.setBusy(player, boolean)` bloque le lancer pendant un duel ; `FishingService.isFishing(player) -> boolean`.
- Client : `Controllers/BossController` (bouton « Défier » près d'un `FishingSpot` gardé, attribut joueur `InBossDuel`) et `UI/BossDuel`.

## ShopService, CrateService, TutorialService (serveur)

- `ShopService.buy(player, kind, id, amount?) -> (ok, message)`, `ShopService.equipRod(player, rodId)`, `ShopService.chooseClass(player, classId)`.
- `CrateService.open(player, crateId) -> (reward?, message)` : paie en pièces, tire avec `WeightedRandom`, donne la récompense.
- `TutorialService` : étape en cours dans `PlayerData.tutorialStep` (étapes dans `Data/Tutorial.luau`). Les étapes `catch`, `sell`, `buyBait` se valident toutes seules d'après les données du joueur.
## CookingService (serveur)

- `CookingService.sellDishes(player) -> number` : vend tous les plats prêts.
- `CookingService.upgradeAquarium(player) -> (ok, message)`.
- Tags avec ProximityPrompt : `Kitchen`, `SushiCounter`, `AquariumTank`.

## RestaurantService (serveur)

- Service du soir par joueur ; tag `RestaurantSign` (prompt « Ouvrir / fermer », touche F). Voir `docs/Restaurant.md`.

## Mondes (`src/server/Worlds`)

- `Guides.start()` : construit les PNJ de `Data/Npcs.luau` (appelé par `TutorialService`). Un modèle `Npc_<id>` posé dans Workspace, ou `ReplicatedStorage.Assets.Npcs.<id>`, remplace le PNJ généré. Tag `Npc`, attribut `NpcId`, prompt « Parler ».

- `StarterBay.start()` : reconstruit l'île du tutoriel depuis zéro (low-poly, lac central, falaises et cascade au nord, ponton dans le lac). Détruit d'abord tout `Workspace.StarterBay`, `Island` et `Baseplate` hérités du place, et vide le Terrain ; `Island.start()` reconstruit la grande île ensuite. Contrats conservés : tag `FishingSpot` (dossier `FishingSpots/Spot{i}`, attributs `World`, `BobberPosition`), ponton `Dock`, tag `Merchant` sur le comptoir, `SpawnLocation` (ancre `Spawn` des PNJ). Le bouchon des spots du ponton est à la surface du lac (y = 2,22) ; ceux de la plage restent à la mer (y = -1).
- `Restaurant.start()` : plan de travail, comptoir et aquarium (plateforme 15 x 13 en (19,5 ; 2,5), à l'est du village) et terrasse de 3 tables au nord, sauf si un modèle `Restaurant` existe déjà.

## DataController (client)

- `DataController.get() -> PlayerData?` (lecture seule)
- `DataController.changed` : signal `(key, value)`.

## Données (`src/shared/Data`)

- `Lookup.Catches[id]`, `Lookup.Worlds[id]`, `Lookup.Rods[id]`, `Lookup.Baits[id]`, `Lookup.Classes[id]`, `Lookup.Crates[id]`.
- `Rarities[id]` (avec `order`), `Mutations` (liste), `FishingConfig` (réglages de pêche, `xpToNextLevel(level)`).
- `Util/Pricing.catchValue(item) -> number` : valeur d'une prise, sans bonus de classe.
- `Util/Aquarium.capacity(level)`, `Util/Aquarium.upgradePrice(level)`.
- `RestaurantConfig`, `Customers` ; `Lookup.Customers[id]` ; `Util/Reputation.levelOf(points) -> (niveau, début, prochain?)`, `Util/Reputation.seatLimit(niveau)`.
- `Recipes`, `Ingredients`, `CookingConfig` ; `Lookup.Recipes[id]`, `Lookup.Ingredients[id]`.

## UI (client)

- `Hud.create()`, `Hud.setStats(data)`, `Hud.setInventory(items)`, `Hud.setStatus(text, duration?)`, `Hud.announce(text, color?)`, `Hud.showCatch(result)`.
- `ReelMinigame.run(gui, params, callbacks?) -> boolean` : touche (bouton « RAMENER ! ») puis combat maintenir / relâcher ; `callbacks` : `onHook`, `onWarn`, `onPull`, `onCalm`, `onTension`, `onEnd`.
- `RodPose.cast() / wait() / bite() / fight(tension) / retrieve() / stop()` : poses du bras droit pendant la pêche (client, pour soi seul).
- `CookingMinigame.run(gui, params) -> { number }`.
- `ServiceHud.create(gui)`, `showBar(duration)`, `updateBar(...)`, `hideBar()`, `makeBubble(head, customerName, recipeName) -> Bubble`, `showSummary(bilan)`.
- `CustomerArt.build(typeId) -> Model` (`src/shared/Art`) : silhouette voxel d'un client, provisoire.
- `KitchenPanel.create(gui, { onBuy, onCook })`, `show(data)`, `hide()`, `refresh(data)`, `isOpen()`.

## Art (`src/shared/Art`, client et serveur)

- `FishArt.build(catchId, length?) -> Model` : modèle 3D d'une prise, tête vers -Z, à la longueur voulue en studs. Un mesh placé dans `ReplicatedStorage.Assets.Catches.<Id>` remplace le modèle voxel.
- `FishArt.hasCustomModel(catchId) -> boolean`
- `Archetypes.<Forme>(look) -> Spec` : 15 formes de base (Fusiform, Tall, Flat, Eel, Round, Shark, Ray, Jelly, Crab, Octopus, Squid, Shell, Boot, Bottle, Chest).
- `Looks[catchId]` : forme + couleurs + motif de chaque prise ; `Looks.default[kind]` sinon.
- `RarityFx.apply(model, rarityId, mutationId?) -> stop()` : contour, aura, lumière, yeux lumineux, arc-en-ciel selon la rareté ; couleur ou matière selon la mutation. `RarityFx.sizeMultiplier(rarityId, mutationId?)`.
- `VoxelModel.build(name, boxes, scale?) -> Model`, `VoxelModel.mirror(boxes, box)`, `VoxelModel.silhouette(model, color, transparency)`, `VoxelModel.fade(model, alpha)`.
- `FishAnim.new(model, speed?) -> anim` puis `anim:pivotTo(cf, t, mode?)` à chaque image (client) : place le modèle et anime queue, nageoires, tentacules, mâchoire d'après le nom des pièces. Modes : `swim`, `struggle`, `idle`.
- `Sounds.play(name, at?)`, `Sounds.loop(name)`, `Sounds.stop(name)` : sons par nom, définis dans `Sounds.luau` (id vide = ignoré).

## Décor (`src/server/Worlds`, serveur)

- `Ambience.apply(worldId)` : lumière, nuages et eau d'un monde.
- `ArtGallery.start()` : vitrine de tous les modèles au large (x = 220), dans Studio seulement.
- `Props.palm`, `Props.lighthouse`, `Props.awning`, `Props.dome`, `Props.greatTree`, `Props.barrel`, `Props.crate`, `Props.lantern`, `Props.campfire`, `Props.dryingRack`, `Props.trophy` : éléments de décor voxel réutilisables (`Props.hut` et `Props.rowboat` supprimés : plus utilisés).
- `Art/LowPoly` (`ReplicatedStorage.Shared.Art.LowPoly`) : palette `LowPoly.Palette` et éléments low-poly colorés posés au sol (face avant vers -Z) : `part`, `disc`, `strip`, `rock`, `cliff` (montagne en paliers, renvoie sommet et replat), `cliffWall` (mur plein), `waterfall` (3 chutes, écume, bassin), `tree(kind "Round"|"Pine")`, `bush`, `flowers`, `pebbles`, `fence(a, b, spacing?)`, `bench`, `lantern`, `parasol`, `lilyPad`, `house`, `stall` (renvoie le comptoir à taguer), `noticeBoard`. Pour l'île principale.
- `Hud.getGui()`, `Hud.toast(text, kind?)`, `Hud.floatText(text, color)`, `Hud.setBadge(menuId, text?, color?)`, `Hud.setHighlight(menuId?)`, `Hud.addMenuButton(...)`, `Hud.getMenuButton(menuId)`.
- `Menus.open(id)`, `Menus.close()`, `Menus.toggle(id)`, `Menus.current()`, `Menus.opened` (signal). Ids : `Inventory` (affiché « Aquarium »), `Shop`, `Crates`, `Codex`, `Classes`. Pour ajouter une fenêtre : un fichier dans `UI/Menus/` qui renvoie `{ menu = {id, title, icon, accent, build, refresh} }`, puis une ligne dans `UiController.LAYOUT`.
- `Kit` : couleurs, polices, `Kit.button` (glossy), `Kit.panel`, `Kit.text`, `Kit.frame`, `Kit.bar`, `Kit.hover`, `Kit.shine`, `Kit.appear`, `Kit.number`, `Kit.percent`, `Kit.sound`. Boutons : onde au clic, reflet au survol.
- `ItemIcon.create(parent, itemType, itemId, size?)` (`UI/ItemIcon.luau`) : illustration propre à chaque objet. `itemType` : `Rod`, `Bait`, `Crate`, `Companion`, `Cosmetic`, `Coins`, `Catch` (modèle 3D via Thumb). Une nouvelle canne ou crate ajoute sa palette dans ce fichier.
- `Icons.create(parent, name, size?)` : nouvelles icônes `levelup`, `warning`, `info`, `bag`, `sushi`.
- `Hud.toast(text, kind?, icon?)` : notification illustrée (icône déduite du texte et du ton si absente).
- `CombatGauge.create(gui, fishName) -> { update(distance, tension, phase), destroy() }` (`UI/CombatGauge.luau`) : jauge verticale du combat, affichage seul. À brancher sur `callbacks.onFrame` de `ReelMinigame.run` une fois la PR 18 fusionnée.
- `Thumb.spinOnHover(thumb, target)` : la prise tourne quand on survole la carte.
- `Icons.create(parent, name, size?)` : icônes dessinées en code (coin, fish, rod, shop, crate, book, shield, worm, shrimp, star, lock, chef, gift). Le champ `icon` d'un menu est un nom d'icône.
- `Fx.coinBurst(from, to, count)`, `Fx.confetti(origin, colors, count)`, `Fx.flash(color, strength?)`, `Fx.rays(parent, color, size)`, `Hud.levelUp(level)`.
- `Dialog.say(npc, lines, options?)`, `Thumb.create(parent, catchId, discovered)`.
- `UiController.start()` : démarre le HUD, les menus et le tutoriel (appelé par `init.client.luau` après `FishingController`).

## Raretés extrêmes (1/N)

- `Rarities` : 4 paliers au-dessus de Mythique : Divin (ordre 7, ~1/1 M), Cosmique (8, ~1/10 M), Secret (9, ~1/100 M), Abyssal (10, ~1/1 milliard). La chance affichée d'une prise est calculée par `Util/Odds.oneIn`, jamais écrite à la main.
- `Odds.boost(order, luck) -> number` : bonus de chance sur le poids d'une rareté, plafonné par `FishingConfig.maxLuckBoost` (25). `FishingService.rollCatch` et `Odds` l'utilisent tous les deux.
- `FishingConfig.reveal.global` (10 M) : à partir de cette chance, annonce à tous les serveurs via MessagingService (sujet `AbyssesRareCatch`).
- 4 prises ajoutées à la Baie des débuts : Dorade céleste (Divin), Méduse nébuleuse (Cosmique), Raie fantôme (Secret), Le Premier Poisson (Abyssal). Art provisoire (forme par défaut).

## Talents de classe

- `Classes[...].activeAbility` : `{ id, name, description, cooldownSeconds, unit ("Time" | "Catches" | "Sale" | "Cook"), amount, effect }`. Nouveaux bonus passifs : `aquariumIncome`, `ingredientDiscount`.
- Donnée joueur `abilities` : `{ [abilityId] = { readyAt, expiresAt, charges } }`.
- Serveur : `AbilityService.multiplier(player, champ) -> number` (champs : `luckMultiplier`, `treasureMultiplier`, `sellMultiplier`, `cookQuality`, `skillWidth`, `xpMultiplier`) ; `AbilityService.consumeUnit(player, "Catches" | "Sale" | "Cook")`.
- Remote : `UseAbility() -> (ok, message)` ; client : touche R (`AbilityController`).

## Crates v2 et compagnons

- `Companions` (6) ; `Lookup.Companions[id]` ; bonus de `perk` : `luckMultiplier`, `sellMultiplier`, `xpMultiplier`, `treasureMultiplier`. Jamais dans une crate Robux (vérifié par `Lookup` au démarrage).
- Données joueur : `companions` (possédés), `equippedCompanion` (`""` = aucun), `crateMisses` (pitié par crate).
- `Crates[...].pity` : après N ouvertures sans récompense `top`, la suivante en donne une. `OpenCrate` renvoie aussi `pityLeft`. À afficher dans la fenêtre des crates (règle : chances et pitié visibles).
- Nouvelles crates : `Tide` (8 000 pièces, compagnons), `SirenChest` et `KrakenWreck` (événement, ouvertes depuis l'inventaire ; `CrateService.give(player, id, 1)` quand la sirène/le Kraken les donneront).
- Serveur : `CompanionService.multiplier(player, champ)` ; remote `EquipCompanion(id) -> (ok, message)`.
- Récompense de type `Companion` dans `OpenCrate` : `refund` = pièces rendues pour un doublon.

## Produits cosmétiques (Robux)

- `Products.cosmeticPacks` : cosmétiques en achat direct ; `Pass.cosmetics` : cosmétiques offerts par une passe. `ProductService` les ajoute à `data.cosmetics`. Style seulement, aucun bonus de jeu.

## Sirène et bénédictions

- `Data/Blessings` (5 bénédictions, `unit` Time / Catches / Service, `enabled`), `Data/SirenConfig` ; `Lookup.Blessings[id]`.
- Donnée joueur `blessings` : `{ [blessingId] = { expiresAt, charges } }`.
- Serveur : `SirenService.multiplier(player, champ) -> number` (champs : `luckMultiplier`, `goldenChanceMultiplier`, `tipMultiplier`, `skillWidth`, `diveOxygen`) ; `SirenService.consumeUnit(player, "Catches" | "Service")`.
- Remotes : `SirenEvent("Offer", { ids, timeout })` (serveur -> client), `ChooseBlessing(id) -> (ok, message)`.
- Décor : `Worlds/Siren.build() -> Model` (prompt « Offrir un plat »), montré par `SirenService` pendant ses visites.
- UI : `SirenPanel.create(gui, onChoose)`, `show(ids)`, `hide()`, `isOpen()` ; `BlessingHud.create(gui)` (bénédictions actives et temps restant, à gauche de l'écran).

## Grande île et terrains (refonte low-poly)

- `Data/Plots` : tout le plan de l'île (ovale `island.ellipse`, lac `lake` avec ses plateaux `layers`, anneau de terrains `ring`, hall `hall`, parvis `forecourt`, cascade `waterfall` et `stream`, classements `boards`, emplacements `reserved`, disposition d'un terrain `layout`). **8 terrains** (`Plots.slotCount = #ring.anglesDeg`) : S, SE, E, NE, N, NO, O, SO (slot 1 = sud, dans cet ordre). Le serveur doit donc être limité à **8 joueurs** (réglage du place, pas du code) : un 9e joueur n'a pas de terrain (`PlotService` avertit). `Plots.slotCFrame(slot) -> CFrame` (repère local du terrain : -Z vers le centre du lac, +X à droite en regardant le lac). `Plots.lakeBedTop(r) -> number` : hauteur du fond du lac à la distance r du centre. `Plots.spawnOnNewIsland` : true pour apparaître sur la grande île (et appliquer `Ambience.apply("Island")`).
- `Worlds/Island.start()` : détruit d'abord `Workspace.Island` et `Workspace.BoardingPoint` hérités, puis reconstruit (mer et hauts-fonds en Terrain, tout le reste en parts : disques, blocs, cales ; pas d'union ni de Ball). Contrats : modèle `Workspace.Island` > `Plots` > `Plot{N}` ; `Leaderboards` (3 panneaux, tag `LeaderboardBoard`, `BoardId`, `Row1`..`Row8`) ; `ReservedLots` (parts tagées `ShopLot` : `ShopHill` dans le hall, `ShopPlazaWest`, `ShopPlazaEast` ; `NpcLot` : `PlazaChef`, `PlazaMerchant`, `PlazaFisher`, `PlazaSiren`) ; `IslandSpawn` (SpawnLocation sur le parvis du hall, actif si `spawnOnNewIsland`) ; `Workspace.BoardingPoint` (tag `BoardingPoint`, prompt « Embarquer » sur la plage de la Baie, qui téléporte au parvis du hall). Affiche au démarrage `[Island] N pièces, ...` (budget environ 2000).
- Le lac est un trou rond dans le sol, avec de l'eau en disques transparents (surface `Plots.lake.surfaceY` = 1,8, pas le niveau de la mer à -1) et un sol invisible `LakeFloor` à 1 stud : on patauge dans le lac. Les bouchons (`BobberPosition`) sont donc à y = 1,85 ; `EffectsController.WATER_Y` (-1) ne convient plus pour les éclaboussures de la grande île (à régler côté client).
- `Worlds/Plot.build(parent, slot) -> Model` : pelouse, ponton de planches de 44 studs qui avance dans le lac avec 3 `FishingSpot` (`FishingSpots/Spot1..3`, monde StarterBay, attributs `World` et `BobberPosition`), restaurant low-poly en bois chaleureux (`Art/IslandArt.restaurant`, accent de couleur par terrain), aquarium vitré, jardin (`CustomizeZone`, attribut `Zone = "Garden"`), ferme à poissons flottante (`FishFarm/FarmZone`, `Zone = "FishFarm"`, 12 x 16 studs) et `NamePlate` (BillboardGui `NameGui`, TextLabel `Label`). Attributs `Slot` et `OwnerUserId`. Le restaurant n'a PAS les tags `RestaurantSeat/Door/Spawn/Sign` : ils restent dans `Worlds/Restaurant.luau` (un seul restaurant jouable, dans la Baie) en attendant le restaurant jouable par terrain. Le modèle importé `Assets.Models.Restaurant` n'est plus utilisé.
- `PlotService.get(player) -> Model?`, `PlotService.slot(player) -> number?` : terrain attribué à l'arrivée, libéré au départ (inchangé, lit `Plots.slotCount` et les noms `Plot{N}`, `NamePlate`, `NameGui`, `Label`, `OwnerUserId`).
- `Art/IslandArt` (partagé) : `restaurant(parent, cf, w, d, accent)`, `hall(parent, cf, label)`, `palm`, `tree` (« RoundLite » et « PineLite » légers, sinon `LowPoly.tree`), `bush`, `lantern` (sans lumière), `wreck`, `chest`/`coral`/`ruins` (échelle optionnelle), `seaweed`, `crystal`. `LowPoly.cliff` accepte un `capColor` (dessus en roche). `LowPoly.cliff` renvoie maintenant (dessus du sommet, dessus du replat 1, dessus du replat 2) pour y planter des arbres. Le hall est à `Plots.hall.x = 36` (décalé à l'est du terrain nord) : parvis, boutique du hall, PNJ de la place et classements suivent. Les repères `ReservedLots` (ShopLot, NpcLot) sont toujours invisibles (Transparency 1).
- `Ambience.apply("Island")` : journée lumineuse de la grande île (appliquée seulement si `spawnOnNewIsland`) ; `"Sunset"` reste disponible.

## Décor 3D importé (phase 2)
- `Props.palm` est maintenant un palmier low-poly (`IslandArt.palm`) ; `Props.lighthouse`, `Props.treeModel` et les modèles `Assets.Models.Palm_*`, `Tree_*`, `Lighthouse` ne servent plus à la grande île. `Props.lantern` n'a plus d'ombres.
- Modèles importés mais pas branchés : `Fountain`, `Rocks`, `Pier_Module`, `Pier_End`.

## Série de prises, classements, niveau (UI)

- Série : `Util/Streak.multiplier(count)`, réglages `FishingConfig.streak = { perCatch, cap }`. Le serveur compte la série par joueur (en mémoire), remet à zéro quand le combat échoue, et applique le multiplicateur à la **vente** du poisson (`FishingService.sellAll`). `FishingService.streak(player) -> number`. Événement `StreakChanged(count, multiplier, broke)` (serveur → client), affiché par `UI/StreakBar.luau`.
- Classements : `LeaderboardService.recordCatch(player, weightKg)` ; panneaux `Worlds/Leaderboards.build(parent, placements)` posés sur la place par `Island` (tag `LeaderboardBoard`, attribut `BoardId` : `Catches`, `Heaviest`, `Playtime`). Chiffres de la session du serveur, non sauvegardés. Le niveau s'affiche au-dessus des joueurs (`LevelTag`).
- `CombatGauge` est branchée sur `onFrame` dans `FishingController`.

- `Util/CastGauge` : `position(held, rod)`, `zone(position, rod)`, `multiplier(zone, rod)` ; chiffres dans `FishingConfig.cast` et `Rods` (`castWidth`, `castSpeed`, `castBonus`).
