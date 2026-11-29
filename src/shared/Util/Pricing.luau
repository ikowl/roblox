--!strict
-- Prix d'une prise. Utilisé par le serveur pour vendre et par le client pour afficher.

local Data = script.Parent.Parent.Data
local Rarities = require(Data.Rarities)
local Mutations = require(Data.Mutations)
local Lookup = require(Data.Lookup)

local Pricing = {}

-- Valeur d'une prise de l'inventaire, sans bonus de classe.
-- Le poids compte de x0,75 (plus léger possible) à x1,25 (plus lourd possible).
function Pricing.catchValue(item: { catchId: string, weightKg: number, mutation: string? }): number
	local catch = Lookup.Catches[item.catchId]
	if not catch then
		return 0
	end
	local rarity = Rarities[catch.rarity]
	local range = catch.weightKg.max - catch.weightKg.min
	local t = if range > 0 then math.clamp((item.weightKg - catch.weightKg.min) / range, 0, 1) else 0.5
	local mutationMultiplier = 1
	if item.mutation then
		for _, mutation in Mutations do
			if mutation.id == item.mutation then
				mutationMultiplier = mutation.priceMultiplier
			end
		end
	end
	return math.floor(catch.basePrice * rarity.priceMultiplier * mutationMultiplier * (0.75 + 0.5 * t) + 0.5)
end

return Pricing
