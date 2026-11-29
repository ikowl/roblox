--!strict
-- Mondes du jeu. Seule la Baie des débuts est jouable dans le prototype.

export type World = {
	id: string,
	name: string,
	requiredLevel: number,
	entryPrice: number,
	boss: string,
	enabled: boolean,
}

local Worlds: { World } = {
	{ id = "StarterBay", name = "Baie des débuts", requiredLevel = 1, entryPrice = 0, boss = "Le Vieux Brochet", enabled = true },
	{ id = "MistyMarsh", name = "Marais brumeux", requiredLevel = 10, entryPrice = 2500, boss = "La Reine des vases", enabled = false },
	{ id = "BorealGlacier", name = "Glacier boréal", requiredLevel = 20, entryPrice = 15000, boss = "Le Léviathan gelé", enabled = false },
	{ id = "VolcanicReef", name = "Récif volcanique", requiredLevel = 30, entryPrice = 60000, boss = "Le Titan de cendre", enabled = false },
	{ id = "SunkenRuins", name = "Ruines englouties", requiredLevel = 40, entryPrice = 200000, boss = "Le Gardien des ruines", enabled = false },
	{ id = "SkyTrench", name = "Fosse céleste", requiredLevel = 50, entryPrice = 750000, boss = "L'Abîme étoilé", enabled = false },
}

return Worlds
