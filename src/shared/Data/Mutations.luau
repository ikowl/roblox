--!strict
-- Mutations possibles sur une prise. Tirées après la prise, indépendamment de la rareté.

export type Mutation = {
	id: string,
	name: string,
	chance: number, -- probabilité entre 0 et 1
	priceMultiplier: number,
}

local Mutations: { Mutation } = {
	{ id = "Golden", name = "Dorée", chance = 0.01, priceMultiplier = 5 },
	{ id = "Albino", name = "Albinos", chance = 0.02, priceMultiplier = 3 },
	{ id = "Giant", name = "Géante", chance = 0.03, priceMultiplier = 2 },
	{ id = "Spectral", name = "Spectrale", chance = 0.005, priceMultiplier = 8 },
}

return Mutations
