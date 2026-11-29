--!strict
-- Recettes de sushis. Ajouter une recette = ajouter une ligne ici.
-- Prix du plat = valeur du poisson (Pricing.catchValue) x valueMultiplier x qualité (0,5 à 1,5).
-- Plus le poisson est rare, plus le multiplicateur est bas : sa rareté fait déjà son prix (x5, x50...),
-- et un seul plat rare ne doit pas dépasser des dizaines de prises de départ.

export type Recipe = {
	id: string,
	name: string,
	fish: string, -- id dans Catches.luau
	ingredients: { [string]: number }, -- id dans Ingredients.luau -> quantité
	valueMultiplier: number,
	xp: number,
	gestures: { string }, -- étapes du mini-jeu de cuisine, dans l'ordre
}

local Recipes: { Recipe } = {
	{ id = "SardineNigiri", name = "Nigiri de sardine", fish = "Sardine", ingredients = { Rice = 1 }, valueMultiplier = 4, xp = 8, gestures = { "Couper", "Façonner" } },
	{ id = "SeaBassMaki", name = "Maki au bar", fish = "SeaBass", ingredients = { Rice = 1, Seaweed = 1 }, valueMultiplier = 3.5, xp = 15, gestures = { "Couper", "Rouler", "Trancher" } },
	{ id = "OctopusSashimi", name = "Sashimi de pieuvre", fish = "Octopus", ingredients = {}, valueMultiplier = 2.2, xp = 30, gestures = { "Couper", "Dresser" } },
	{ id = "OldPikePlatter", name = "Plateau du Vieux Brochet", fish = "OldPike", ingredients = { Rice = 3 }, valueMultiplier = 1.5, xp = 250, gestures = { "Couper", "Façonner", "Trancher", "Dresser" } },
}

return Recipes
