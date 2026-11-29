--!strict
-- Crates. Les taux (weight) sont affichés aux joueurs, comme Roblox l'exige pour les objets aléatoires payants.
-- Les crates en Robux ne contiennent que des cosmétiques (décision à confirmer par Arthur).

export type CrateReward = {
	itemType: "Bait" | "Rod" | "Cosmetic" | "Coins" | "Companion",
	itemId: string,
	amount: number,
	weight: number,
	top: boolean?, -- grosse récompense : la remet à zéro le compteur de pitié
}

export type Crate = {
	id: string,
	name: string,
	currency: "Coins" | "Key" | "Robux" | "Event",
	price: number,
	pity: number?, -- après N ouvertures sans grosse récompense, la suivante en donne une (affiché aux joueurs)
	rewards: { CrateReward },
}

local Crates: { Crate } = {
	{
		id = "Wooden",
		name = "Crate en bois",
		currency = "Coins",
		price = 250,
		rewards = {
			{ itemType = "Bait", itemId = "Worm", amount = 10, weight = 60 },
			{ itemType = "Bait", itemId = "Shrimp", amount = 5, weight = 30 },
			{ itemType = "Coins", itemId = "Coins", amount = 500, weight = 9 },
			{ itemType = "Rod", itemId = "Fiberglass", amount = 1, weight = 1, top = true },
		},
		pity = 100,
	},
	{
		id = "Captain",
		name = "Crate de capitaine",
		currency = "Coins",
		price = 1500,
		rewards = {
			{ itemType = "Bait", itemId = "Shrimp", amount = 15, weight = 50 },
			{ itemType = "Coins", itemId = "Coins", amount = 1000, weight = 25 },
			{ itemType = "Rod", itemId = "Fiberglass", amount = 1, weight = 17 },
			{ itemType = "Coins", itemId = "Coins", amount = 4000, weight = 6 },
			{ itemType = "Rod", itemId = "Carbon", amount = 1, weight = 1.5, top = true },
			{ itemType = "Companion", itemId = "Gull", amount = 1, weight = 0.5, top = true },
		},
		pity = 50,
	},
	{
		id = "Tide",
		name = "Crate des marées",
		currency = "Coins",
		price = 8000,
		rewards = {
			{ itemType = "Coins", itemId = "Coins", amount = 6000, weight = 40 },
			{ itemType = "Bait", itemId = "Shrimp", amount = 30, weight = 28 },
			{ itemType = "Companion", itemId = "Crabby", amount = 1, weight = 14, top = true },
			{ itemType = "Companion", itemId = "Turtle", amount = 1, weight = 10, top = true },
			{ itemType = "Companion", itemId = "Otter", amount = 1, weight = 6, top = true },
			{ itemType = "Companion", itemId = "Seahorse", amount = 1, weight = 2, top = true },
		},
		pity = 25,
	},
	-- Crates d'événement : données par la sirène et le Kraken (pas encore reliées), ouvertes depuis l'inventaire.
	{
		id = "SirenChest",
		name = "Coffre de la sirène",
		currency = "Event",
		price = 0,
		rewards = {
			{ itemType = "Coins", itemId = "Coins", amount = 20000, weight = 50 },
			{ itemType = "Companion", itemId = "Seahorse", amount = 1, weight = 40, top = true },
			{ itemType = "Companion", itemId = "Mermaidling", amount = 1, weight = 10, top = true },
		},
		pity = 5,
	},
	{
		id = "KrakenWreck",
		name = "Épave du Kraken",
		currency = "Event",
		price = 0,
		rewards = {
			{ itemType = "Coins", itemId = "Coins", amount = 60000, weight = 55 },
			{ itemType = "Rod", itemId = "Carbon", amount = 1, weight = 25, top = true },
			{ itemType = "Companion", itemId = "Mermaidling", amount = 1, weight = 20, top = true },
		},
		pity = 5,
	},
	-- Crates premium : achetées en Robux (Products.cratePacks), seulement cosmétiques.
	{
		id = "Abyssal",
		name = "Crate abyssale",
		currency = "Robux",
		price = 99,
		rewards = {
			{ itemType = "Cosmetic", itemId = "BobberCoral", amount = 1, weight = 30 },
			{ itemType = "Cosmetic", itemId = "BobberMint", amount = 1, weight = 30 },
			{ itemType = "Cosmetic", itemId = "BobberSun", amount = 1, weight = 20 },
			{ itemType = "Cosmetic", itemId = "BobberOcean", amount = 1, weight = 12 },
			{ itemType = "Cosmetic", itemId = "BobberPearl", amount = 1, weight = 6 },
			{ itemType = "Cosmetic", itemId = "BobberAbyss", amount = 1, weight = 1.8 },
			{ itemType = "Cosmetic", itemId = "BobberStar", amount = 1, weight = 0.2 },
		},
	},
	{
		id = "Starlit",
		name = "Crate étoilée",
		currency = "Robux",
		price = 249,
		rewards = {
			{ itemType = "Cosmetic", itemId = "BobberOcean", amount = 1, weight = 50 },
			{ itemType = "Cosmetic", itemId = "BobberPearl", amount = 1, weight = 32 },
			{ itemType = "Cosmetic", itemId = "BobberAbyss", amount = 1, weight = 15 },
			{ itemType = "Cosmetic", itemId = "BobberStar", amount = 1, weight = 3 },
		},
	},
}

return Crates
