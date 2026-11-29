--!strict
-- Capacité de l'aquarium (qui remplace le sac) selon le niveau du joueur.

local CookingConfig = require(script.Parent.Parent.Data.CookingConfig)

local Aquarium = {}

function Aquarium.capacity(level: number): number
	local caps = CookingConfig.aquariumCapacity
	return caps[math.clamp(level, 1, #caps)]
end

-- Prix pour passer au niveau suivant, ou nil si niveau max.
function Aquarium.upgradePrice(level: number): number?
	return CookingConfig.aquariumUpgradePrice[level]
end

return Aquarium
