--!strict
-- Crates. Les taux (weight) sont affichés aux joueurs, comme Roblox l'exige pour les objets aléatoires payants.
-- Décision en attente : les crates en Robux ne contiennent que des cosmétiques.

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
}

return Crates
