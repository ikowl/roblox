--!strict
-- Bénédictions de la sirène. Le joueur lui offre un plat réussi et en choisit une parmi trois tirées.
-- amount : secondes (unit "Time"), prises (unit "Catches") ou services du soir (unit "Service").
-- enabled = false : proposée plus tard, quand le système qu'elle touche existe (la plongée).

export type Effect = {
	luckMultiplier: number?, -- chance de rareté haute (pêche)
	goldenChanceMultiplier: number?, -- chance de mutation Dorée
	tipMultiplier: number?, -- pourboires du restaurant
	skillWidth: number?, -- zone verte du ferrage et cibles de cuisine
	diveOxygen: number?, -- oxygène de plongée (pas encore utilisé)
}

export type Blessing = {
	id: string,
	name: string,
	description: string,
	unit: "Time" | "Catches" | "Service",
	amount: number,
	weight: number,
	enabled: boolean,
	effect: Effect,
}

local Blessings: { Blessing } = {
	{ id = "TideSong", name = "Chant des marées", description = "Chance de raretés hautes x1,5 pendant 15 minutes.", unit = "Time", amount = 900, weight = 3, enabled = true, effect = { luckMultiplier = 1.5 } },
	{ id = "GoldenScales", name = "Écailles dorées", description = "Mutation Dorée x5 sur tes 10 prochaines prises.", unit = "Catches", amount = 10, weight = 2, enabled = true, effect = { goldenChanceMultiplier = 5 } },
	{ id = "DeepBreath", name = "Souffle des profondeurs", description = "Oxygène de plongée x2 pendant 20 minutes.", unit = "Time", amount = 1200, weight = 2, enabled = false, effect = { diveOxygen = 2 } },
	{ id = "Serenade", name = "Sérénade", description = "Pourboires du restaurant +30 % au prochain service du soir.", unit = "Service", amount = 1, weight = 3, enabled = true, effect = { tipMultiplier = 1.3 } },
	{ id = "SteadyHand", name = "Main sûre", description = "Zone verte du ferrage et cibles de cuisine plus larges (x1,25) pendant 15 minutes.", unit = "Time", amount = 900, weight = 3, enabled = true, effect = { skillWidth = 1.25 } },
}

return Blessings
