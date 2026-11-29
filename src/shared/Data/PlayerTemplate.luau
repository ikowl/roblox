--!strict
-- Données sauvegardées d'un joueur. Toute nouvelle clé ajoutée ici est remplie
-- automatiquement pour les anciens joueurs (Reconcile de ProfileStore).
-- Ne jamais renommer une clé existante sans migration.

export type InventoryCatch = {
	uid: string,
	catchId: string,
	weightKg: number,
	mutation: string?,
	caughtAt: number,
}

export type Dish = {
	uid: string,
	recipeId: string,
	quality: number, -- 0,5 à 1,5
	price: number, -- fixé à la cuisson
}

export type Blessing = {
	expiresAt: number, -- os.time() de fin (bénédictions à durée)
	charges: number, -- prises ou services restants (bénédictions à usages)
}

export type PlayerData = {
	coins: number,
	tutorialStep: string, -- id de l'étape en cours (Data/Tutorial), "Done" une fois fini
	level: number,
	xp: number,
	classId: string,
	classLevels: { [string]: number },
	equippedRodId: string,
	ownedRods: { [string]: boolean },
	baits: { [string]: number },
	inventory: { InventoryCatch },
	codex: { [string]: boolean }, -- prises déjà découvertes
	records: { [string]: number }, -- poids record par prise
	unlockedWorlds: { [string]: boolean },
	cosmetics: { [string]: boolean },
	aquariumLevel: number,
	ingredients: { [string]: number },
	dishes: { Dish },
	reputation: number, -- points de réputation du restaurant
	blessings: { [string]: Blessing }, -- bénédictions de la sirène en cours
}

local PlayerTemplate: PlayerData = {
	coins = 0,
	tutorialStep = "Meet",
	level = 1,
	xp = 0,
	classId = "Angler",
	classLevels = { Angler = 1 },
	equippedRodId = "Starter",
	ownedRods = { Starter = true },
	baits = { Worm = 10 },
	inventory = {},
	codex = {},
	records = {},
	unlockedWorlds = { StarterBay = true },
	cosmetics = {},
	aquariumLevel = 1,
	ingredients = { Rice = 5, Seaweed = 2 },
	dishes = {},
	reputation = 0,
	blessings = {},
}

return PlayerTemplate
