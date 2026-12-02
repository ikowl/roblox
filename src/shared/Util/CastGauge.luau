--!strict
-- Jauge du lancer : position et zone pour un temps de maintien donné.
-- Même calcul côté client (affichage) et côté serveur (le serveur décide du multiplicateur).

local FishingConfig = require(script.Parent.Parent.Data.FishingConfig)

local CastGauge = {}

export type RodTuning = { castWidth: number, castSpeed: number, castBonus: number }

-- Position de la jauge (0..1) après `held` secondes : va-et-vient régulier.
function CastGauge.position(held: number, rod: RodTuning): number
	local phase = (held * rod.castSpeed) % 2
	return 1 - math.abs(phase - 1)
end

-- "perfect" | "good" | "correct" pour une position donnée.
function CastGauge.zone(position: number, rod: RodTuning): string
	local cfg = FishingConfig.cast
	local distance = math.abs(position - cfg.center)
	if distance <= rod.castWidth / 2 then
		return "perfect"
	elseif distance <= rod.castWidth / 2 + cfg.goodExtra then
		return "good"
	end
	return "correct"
end

-- Multiplicateur de chance d'une zone, avec le bonus de la canne (1 + (base - 1) × castBonus).
function CastGauge.multiplier(zone: string, rod: RodTuning): number
	local base: number = (FishingConfig.cast.multipliers :: any)[zone] or 1
	return 1 + (base - 1) * rod.castBonus
end

return CastGauge
