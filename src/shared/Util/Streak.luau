--!strict
-- Série de prises : multiplicateur de vente qui monte à chaque prise réussie (Data/FishingConfig.streak).
--   Streak.multiplier(count) -> number   1 + count * perCatch, plafonné à cap
--   Streak.maxCount() -> number          nombre de prises pour atteindre le plafond

local FishingConfig = require(script.Parent.Parent.Data.FishingConfig)

local Streak = {}

function Streak.multiplier(count: number): number
	local cfg = FishingConfig.streak
	return math.min(1 + math.max(count, 0) * cfg.perCatch, cfg.cap)
end

function Streak.maxCount(): number
	local cfg = FishingConfig.streak
	return math.ceil((cfg.cap - 1) / cfg.perCatch)
end

return Streak
