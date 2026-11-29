--!strict
-- Types de clients du restaurant. Ajouter un client = ajouter une ligne ici.

export type CustomerType = {
	id: string,
	name: string,
	weight: number, -- chance relative d'arriver
	minLevel: number, -- niveau de réputation minimum du restaurant
	patienceMultiplier: number,
	payMultiplier: number,
	reputationMultiplier: number, -- gain ET perte de réputation
	shirt: Color3,
	skin: Color3,
	hair: Color3,
}

local Customers: { CustomerType } = {
	{ id = "Villager", name = "Villageois", weight = 60, minLevel = 1, patienceMultiplier = 1, payMultiplier = 1, reputationMultiplier = 1, shirt = Color3.fromRGB(90, 160, 210), skin = Color3.fromRGB(235, 190, 150), hair = Color3.fromRGB(70, 45, 30) },
	{ id = "Sailor", name = "Marin", weight = 25, minLevel = 1, patienceMultiplier = 1.3, payMultiplier = 1.15, reputationMultiplier = 1, shirt = Color3.fromRGB(230, 230, 235), skin = Color3.fromRGB(205, 150, 115), hair = Color3.fromRGB(40, 40, 50) },
	{ id = "Gourmet", name = "Gourmet", weight = 10, minLevel = 2, patienceMultiplier = 0.8, payMultiplier = 2, reputationMultiplier = 1.5, shirt = Color3.fromRGB(150, 50, 90), skin = Color3.fromRGB(240, 200, 165), hair = Color3.fromRGB(190, 190, 195) },
	{ id = "Critic", name = "Critique", weight = 5, minLevel = 3, patienceMultiplier = 0.7, payMultiplier = 1.5, reputationMultiplier = 3, shirt = Color3.fromRGB(35, 35, 45), skin = Color3.fromRGB(225, 175, 140), hair = Color3.fromRGB(120, 60, 40) },
}

return Customers
