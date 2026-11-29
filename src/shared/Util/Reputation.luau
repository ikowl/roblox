--!strict
-- Niveau de réputation du restaurant à partir des points du joueur.

local RestaurantConfig = require(script.Parent.Parent.Data.RestaurantConfig)

local Reputation = {}

-- Renvoie le niveau (1 à 5), les points au début de ce niveau et au début du suivant (nil si max).
function Reputation.levelOf(points: number): (number, number, number?)
	local levels = RestaurantConfig.reputationLevels
	local level = 1
	for i, threshold in levels do
		if points >= threshold then
			level = i
		end
	end
	return level, levels[level], levels[level + 1]
end

-- Nombre de clients en même temps pour un niveau.
function Reputation.seatLimit(level: number): number
	return math.min(RestaurantConfig.baseSeats + level - 1, RestaurantConfig.maxSeats)
end

return Reputation
