--!strict
-- Classes jouables. Les talents seront branchés par l'agent gameplay ; ici seulement leurs données.

export type Class = {
	id: string,
	name: string,
	description: string,
	passive: { xpMultiplier: number?, luckMultiplier: number?, sellMultiplier: number?, treasureMultiplier: number?, baitDurability: number?, hookDifficulty: number? },
	activeAbility: { id: string, name: string, cooldownSeconds: number },
}

local Classes: { Class } = {
	{ id = "Angler", name = "Pêcheur", description = "Équilibré, idéal pour débuter.", passive = { xpMultiplier = 1.1 }, activeAbility = { id = "PerfectCast", name = "Lancer parfait", cooldownSeconds = 60 } },
	{ id = "DeepHunter", name = "Chasseur des abysses", description = "Prises rares et lourdes, ferrage plus dur.", passive = { luckMultiplier = 1.2, hookDifficulty = 1.2 }, activeAbility = { id = "Sonar", name = "Sonar", cooldownSeconds = 120 } },
	{ id = "Merchant", name = "Marchand", description = "Vend plus cher.", passive = { sellMultiplier = 1.2 }, activeAbility = { id = "Bargain", name = "Négoce", cooldownSeconds = 180 } },
	{ id = "TreasureSeeker", name = "Chercheur de trésors", description = "Plus de trésors et de clés.", passive = { treasureMultiplier = 1.5 }, activeAbility = { id = "Detector", name = "Détecteur", cooldownSeconds = 240 } },
	{ id = "Alchemist", name = "Alchimiste", description = "Appâts plus durables, recyclage des déchets.", passive = { baitDurability = 2 }, activeAbility = { id = "Brew", name = "Brassage", cooldownSeconds = 300 } },
}

return Classes
