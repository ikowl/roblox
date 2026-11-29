--!strict
-- Classes jouables : un bonus passif permanent et un talent actif (touche R, temps de recharge).
-- Talent : un effet temporaire qui dure `amount` secondes (unit "Time") ou `amount` usages
-- ("Catches" = prises, "Sale" = ventes, "Cook" = plats). Les champs d'effet sont ceux de `passive`.
-- Les classes sont des variantes latérales : aucune n'est meilleure partout.

export type Passive = {
	xpMultiplier: number?,
	luckMultiplier: number?,
	sellMultiplier: number?,
	treasureMultiplier: number?,
	cookQuality: number?,
	hookDifficulty: number?,
	aquariumIncome: number?, -- pièces par minute et par prise dans l'aquarium
	ingredientDiscount: number?, -- multiplicateur du prix des ingrédients (0,7 = -30 %)
}

export type Effect = {
	luckMultiplier: number?,
	treasureMultiplier: number?,
	sellMultiplier: number?,
	cookQuality: number?,
	skillWidth: number?, -- zone verte du ferrage et cibles de cuisine
	xpMultiplier: number?,
}

export type Ability = {
	id: string,
	name: string,
	description: string,
	cooldownSeconds: number,
	unit: "Time" | "Catches" | "Sale" | "Cook",
	amount: number,
	effect: Effect,
}

export type Class = {
	id: string,
	name: string,
	description: string,
	passive: Passive,
	activeAbility: Ability,
}

local Classes: { Class } = {
	{
		id = "Angler", name = "Pêcheur", description = "Équilibré, idéal pour débuter.",
		passive = { xpMultiplier = 1.1 },
		activeAbility = { id = "PerfectCast", name = "Lancer parfait", description = "Prochaine prise : zone de ferrage x1,8.", cooldownSeconds = 60, unit = "Catches", amount = 1, effect = { skillWidth = 1.8 } },
	},
	{
		id = "DeepHunter", name = "Chasseur des abysses", description = "Prises rares et lourdes, ferrage plus dur.",
		passive = { luckMultiplier = 1.2, hookDifficulty = 1.2 },
		activeAbility = { id = "Sonar", name = "Sonar", description = "Prochaine prise : chance x2.", cooldownSeconds = 120, unit = "Catches", amount = 1, effect = { luckMultiplier = 2 } },
	},
	{
		id = "Merchant", name = "Négociant", description = "Vend plus cher.",
		passive = { sellMultiplier = 1.2 },
		activeAbility = { id = "Bargain", name = "Négoce", description = "Prochaine vente : prix x2.", cooldownSeconds = 180, unit = "Sale", amount = 1, effect = { sellMultiplier = 2 } },
	},
	{
		id = "TreasureSeeker", name = "Chercheur de trésors", description = "Plus de trésors et de clés.",
		passive = { treasureMultiplier = 1.5 },
		activeAbility = { id = "Detector", name = "Détecteur", description = "Prochaine prise : trésors x5.", cooldownSeconds = 240, unit = "Catches", amount = 1, effect = { treasureMultiplier = 5 } },
	},
	{
		id = "Chef", name = "Chef", description = "Cuisine mieux : meilleure qualité des sushis.",
		passive = { cookQuality = 1.15 },
		activeAbility = { id = "Rush", name = "Coup de feu", description = "Prochain plat : qualité x1,3.", cooldownSeconds = 300, unit = "Cook", amount = 1, effect = { cookQuality = 1.3 } },
	},
	{
		id = "Pirate", name = "Pirate", description = "Butin : trésors en abondance, mais un ferrage plus nerveux.",
		passive = { treasureMultiplier = 2, hookDifficulty = 1.1 },
		activeAbility = { id = "Plunder", name = "Pillage", description = "Prochaine vente : prix x1,6.", cooldownSeconds = 240, unit = "Sale", amount = 1, effect = { sellMultiplier = 1.6 } },
	},
	{
		id = "Lunar", name = "Lunaire", description = "Chance accrue, cuisine moins précise.",
		passive = { luckMultiplier = 1.1, cookQuality = 0.95 },
		activeAbility = { id = "FullMoon", name = "Pleine lune", description = "60 secondes : chance x3.", cooldownSeconds = 300, unit = "Time", amount = 60, effect = { luckMultiplier = 3 } },
	},
	{
		id = "Tamer", name = "Dompteur", description = "Son aquarium lui rapporte des pièces, même à l'arrêt.",
		passive = { aquariumIncome = 0.5, xpMultiplier = 1.05 },
		activeAbility = { id = "Feeding", name = "Nourrissage", description = "5 prochaines prises : XP x3.", cooldownSeconds = 180, unit = "Catches", amount = 5, effect = { xpMultiplier = 3 } },
	},
	{
		id = "Explorer", name = "Explorateur", description = "Apprend vite et sait lire les cartes.",
		passive = { xpMultiplier = 1.25 },
		activeAbility = { id = "TreasureMap", name = "Carte au trésor", description = "3 prochaines prises : trésors x4.", cooldownSeconds = 240, unit = "Catches", amount = 3, effect = { treasureMultiplier = 4 } },
	},
	{
		id = "Alchemist", name = "Alchimiste", description = "Ingrédients moins chers et plats un peu meilleurs.",
		passive = { ingredientDiscount = 0.7, cookQuality = 1.05 },
		activeAbility = { id = "Elixir", name = "Élixir", description = "Prochain plat : qualité x1,35.", cooldownSeconds = 240, unit = "Cook", amount = 1, effect = { cookQuality = 1.35 } },
	},
}

return Classes
