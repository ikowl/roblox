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

export type AbilityState = {
	readyAt: number, -- os.time() où le talent est de nouveau disponible
	expiresAt: number, -- fin de l'effet (talents à durée)
	charges: number, -- usages restants (talents à usages)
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
	abilities: { [string]: AbilityState }, -- talents de classe (recharge et effet en cours)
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
	crates: { [string]: number }, -- crates gagnées ou achetées, pas encore ouvertes
	dailyStreak: number, -- jours de récompense journalière réclamés d'affilée
	lastDailyClaim: number, -- numéro du dernier jour (UTC) réclamé, 0 = jamais
	companions: { [string]: boolean }, -- compagnons possédés
	equippedCompanion: string, -- id, "" = aucun
	crateMisses: { [string]: number }, -- ouvertures sans grosse récompense, par crate (compteur de pitié)
	equippedBobber: string, -- id de cosmétique, "" = bouchon de base
	receipts: { [string]: boolean }, -- achats Robux déjà traités (ProcessReceipt)
	reputation: number, -- points de réputation du restaurant
	blessings: { [string]: Blessing }, -- bénédictions de la sirène en cours
	defeatedBosses: { [string]: boolean }, -- boss de palier déjà vaincus (Data/Bosses)
}

local PlayerTemplate: PlayerData = {
	coins = 0,
	tutorialStep = "Meet",
	level = 1,
	xp = 0,
	classId = "Angler",
	classLevels = { Angler = 1 },
	abilities = {},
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
	crates = {},
	dailyStreak = 0,
	lastDailyClaim = 0,
	companions = {},
	equippedCompanion = "",
	crateMisses = {},
	equippedBobber = "",
	receipts = {},
	reputation = 0,
	blessings = {},
	defeatedBosses = {},
}

return PlayerTemplate
