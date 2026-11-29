--!strict
-- Probabilités affichées aux joueurs : « 1 chance sur N » d'une prise, mutation comprise.
-- Même formule que FishingService.rollCatch (poids de rareté partagé entre les prises de cette rareté,
-- favorisé par la chance). Si l'une change, l'autre doit suivre.

local Data = script.Parent.Parent.Data
local Catches = require(Data.Catches)
local Rarities = require(Data.Rarities)
local Mutations = require(Data.Mutations)

local FishingConfig = require(Data.FishingConfig)

local Odds = {}

-- Bonus de chance appliqué au poids d'une rareté (plafonné). Utilisé aussi par FishingService.rollCatch.
function Odds.boost(order: number, luck: number): number
	return math.min(luck ^ (order - 1), FishingConfig.maxLuckBoost)
end

-- Probabilité (0 à 1) de pêcher cette prise dans son monde, avec la chance et le bonus de trésors du lancer.
function Odds.catchChance(catchId: string, luck: number?, treasureMultiplier: number?): number
	local l = luck or 1
	local treasure = treasureMultiplier or 1
	local target: any = nil
	local perRarity: { [string]: number } = {}
	for _, catch in Catches do
		if target == nil and catch.id == catchId then
			target = catch
		end
	end
	if not target then
		return 0
	end
	for _, catch in Catches do
		if catch.world == target.world then
			perRarity[catch.rarity] = (perRarity[catch.rarity] or 0) + 1
		end
	end
	local total, mine = 0, 0
	for _, catch in Catches do
		if catch.world == target.world then
			local rarity = Rarities[catch.rarity]
			local w = rarity.weight * Odds.boost(rarity.order, l) / perRarity[catch.rarity]
			if catch.kind == "Treasure" then
				w *= treasure
			end
			total += w
			if catch.id == catchId then
				mine = w
			end
		end
	end
	return if total > 0 then mine / total else 0
end

-- Probabilité d'une mutation précise (les mutations sont testées dans l'ordre de la liste).
function Odds.mutationChance(mutationId: string): number
	local missed = 1
	for _, m in Mutations do
		if m.id == mutationId then
			return missed * m.chance
		end
		missed *= 1 - m.chance
	end
	return 0
end

-- N tel que la prise (avec sa mutation) arrive « 1 fois sur N ».
function Odds.oneIn(catchId: string, mutationId: string?, luck: number?, treasureMultiplier: number?): number
	local p = Odds.catchChance(catchId, luck, treasureMultiplier)
	if mutationId then
		p *= Odds.mutationChance(mutationId)
	end
	if p <= 0 then
		return 0
	end
	return math.max(1, math.floor(1 / p + 0.5))
end

return Odds
