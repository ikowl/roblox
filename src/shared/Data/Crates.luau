--!strict
-- Crates. Les taux (weight) sont affichés aux joueurs, comme Roblox l'exige pour les objets aléatoires payants.
-- Les crates en Robux ne contiennent que des cosmétiques (décision à confirmer par Arthur).

export type CrateReward = { itemType: "Bait" | "Rod" | "Cosmetic" | "Coins", itemId: string, amount: number, weight: number }

export type Crate = {
	id: string,
	name: string,
	currency: "Coins" | "Key" | "Robux" | "Event",
	price: number,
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
			{ itemType = "Rod", itemId = "Fiberglass", amount = 1, weight = 1 },
		},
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
			{ itemType = "Rod", itemId = "Carbon", amount = 1, weight = 2 },
		},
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
