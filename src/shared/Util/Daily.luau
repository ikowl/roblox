--!strict
-- Calcul de l'état des récompenses journalières, commun au serveur (qui décide) et au client (qui affiche).
-- Le jour est le numéro de jour UTC : os.time() // 86400.

local DailyRewards = require(script.Parent.Parent.Data.DailyRewards)

local Daily = {}

export type Status = {
	today: number, -- numéro du jour UTC
	canClaim: boolean,
	day: number, -- jour du cycle (1 à 7) de la prochaine récompense
	newStreak: number, -- série une fois la récompense réclamée
	streak: number, -- série actuelle (0 si elle est perdue)
	bonus: number, -- multiplicateur de pièces du cycle en cours
	secondsLeft: number, -- avant le prochain jour UTC
}

local DAY = 86400

function Daily.dayOf(now: number): number
	return math.floor(now / DAY)
end

-- `now` : os.time() côté serveur, workspace:GetServerTimeNow() côté client.
function Daily.status(data: { dailyStreak: number, lastDailyClaim: number }, now: number): Status
	local today = Daily.dayOf(now)
	local last = data.lastDailyClaim
	local streak = data.dailyStreak
	-- Série perdue si plus d'un jour (plus la tolérance) s'est écoulé depuis la dernière réclamation.
	if last == 0 or today - last > 1 + DailyRewards.graceDays then
		streak = 0
	end
	local cycleLength = #DailyRewards.days
	local cycles = math.floor(streak / cycleLength)
	return {
		today = today,
		canClaim = last < today,
		day = streak % cycleLength + 1,
		newStreak = streak + 1,
		streak = streak,
		bonus = 1 + DailyRewards.cycleBonus * math.min(cycles, DailyRewards.maxCycleBonus),
		secondsLeft = (today + 1) * DAY - now,
	}
end

return Daily
