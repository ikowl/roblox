--!strict
-- Appâts. Un appât est consommé à chaque lancer.

export type Bait = { id: string, name: string, price: number, luck: number, lureSpeed: number }

local Baits: { Bait } = {
	{ id = "Worm", name = "Ver de terre", price = 5, luck = 1, lureSpeed = 1.1 },
	{ id = "Shrimp", name = "Crevette", price = 20, luck = 1.15, lureSpeed = 1 },
}

return Baits
