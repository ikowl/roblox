--!strict
-- Ingrédients achetés au marché pour cuisiner (en plus du poisson).

export type Ingredient = { id: string, name: string, price: number, buyAmount: number }

local Ingredients: { Ingredient } = {
	{ id = "Rice", name = "Riz", price = 10, buyAmount = 5 }, -- 10 pièces les 5 portions
	{ id = "Seaweed", name = "Algue", price = 15, buyAmount = 5 },
}

return Ingredients
