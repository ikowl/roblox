--!strict
-- Toutes les prises du jeu, par monde. Ajouter une prise = ajouter une ligne ici.
-- Pour la description, l'art et le son d'une prise : voir docs/Poissons/.

export type CatchKind = "Fish" | "Junk" | "Treasure" | "Creature" | "Event"

export type Catch = {
	id: string,
	name: string,
	kind: CatchKind,
	world: string, -- id dans Worlds.luau
	rarity: string, -- id dans Rarities.luau
	basePrice: number, -- en pièces, avant multiplicateurs
	weightKg: { min: number, max: number },
}

local Catches: { Catch } = {
	-- Baie des débuts (prototype : 10 prises)
	{ id = "Sardine", name = "Sardine", kind = "Fish", world = "StarterBay", rarity = "Common", basePrice = 5, weightKg = { min = 0.05, max = 0.2 } },
	{ id = "Perch", name = "Perche", kind = "Fish", world = "StarterBay", rarity = "Common", basePrice = 8, weightKg = { min = 0.2, max = 1.5 } },
	{ id = "Crab", name = "Crabe", kind = "Creature", world = "StarterBay", rarity = "Common", basePrice = 10, weightKg = { min = 0.3, max = 2 } },
	{ id = "Mackerel", name = "Maquereau", kind = "Fish", world = "StarterBay", rarity = "Uncommon", basePrice = 14, weightKg = { min = 0.3, max = 1.2 } },
	{ id = "SeaBass", name = "Bar", kind = "Fish", world = "StarterBay", rarity = "Uncommon", basePrice = 18, weightKg = { min = 1, max = 6 } },
	{ id = "OldBoot", name = "Vieille botte", kind = "Junk", world = "StarterBay", rarity = "Common", basePrice = 1, weightKg = { min = 0.5, max = 1 } },
	{ id = "BottleMessage", name = "Bouteille à message", kind = "Treasure", world = "StarterBay", rarity = "Rare", basePrice = 40, weightKg = { min = 0.4, max = 0.6 } },
	{ id = "Octopus", name = "Pieuvre", kind = "Creature", world = "StarterBay", rarity = "Rare", basePrice = 45, weightKg = { min = 2, max = 10 } },
	{ id = "RustyChest", name = "Coffre rouillé", kind = "Treasure", world = "StarterBay", rarity = "Epic", basePrice = 120, weightKg = { min = 5, max = 15 } },
	-- Prises extrêmes (une par palier haut ; art provisoire : forme par défaut en attendant les modèles).
	{ id = "CelestialBream", name = "Dorade céleste", kind = "Fish", world = "StarterBay", rarity = "Divine", basePrice = 300, weightKg = { min = 4, max = 9 } },
	{ id = "NebulaJelly", name = "Méduse nébuleuse", kind = "Creature", world = "StarterBay", rarity = "Cosmic", basePrice = 300, weightKg = { min = 8, max = 20 } },
	{ id = "PhantomRay", name = "Raie fantôme", kind = "Creature", world = "StarterBay", rarity = "Secret", basePrice = 300, weightKg = { min = 40, max = 90 } },
	{ id = "FirstFish", name = "Le Premier Poisson", kind = "Fish", world = "StarterBay", rarity = "Abyssal", basePrice = 300, weightKg = { min = 100, max = 300 } },
	{ id = "OldPike", name = "Le Vieux Brochet", kind = "Fish", world = "StarterBay", rarity = "Legendary", basePrice = 400, weightKg = { min = 15, max = 30 } },
}

return Catches
