--!strict
-- Cannes à pêche. luck augmente les chances des raretés hautes, control facilite le ferrage.

export type Rod = {
	id: string,
	name: string,
	price: number,
	luck: number, -- 1 = neutre
	lureSpeed: number, -- 1 = neutre, plus haut = touche plus rapide
	control: number, -- 1 = neutre, plus haut = zone de ferrage plus large
}

local Rods: { Rod } = {
	{ id = "Starter", name = "Canne de bambou", price = 0, luck = 1, lureSpeed = 1, control = 1 },
	{ id = "Fiberglass", name = "Canne en fibre", price = 500, luck = 1.1, lureSpeed = 1.15, control = 1.05 },
	{ id = "Carbon", name = "Canne carbone", price = 2500, luck = 1.25, lureSpeed = 1.2, control = 1.15 },
}

return Rods
