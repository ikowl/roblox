--!strict
-- Récompenses journalières : un cycle de 7 jours, qui se répète en s'améliorant.
-- Le jour est compté en UTC (os.time() // 86400). Rater un jour remet la série au jour 1.

export type DailyReward = {
	label: string, -- court, affiché sous le jour
	coins: number?,
	baits: { [string]: number }?,
	crates: { [string]: number }?,
	big: boolean?, -- jour 7 : mis en avant
}

local DailyRewards = {
	-- Jours manqués tolérés entre deux récompenses avant de perdre la série (0 = aucun).
	graceDays = 0,
	-- Chaque cycle terminé augmente les pièces de ce pourcentage, jusqu'à maxCycleBonus cycles.
	cycleBonus = 0.2,
	maxCycleBonus = 5,

	days = {
		{ label = "Pièces", coins = 100 },
		{ label = "Appâts", baits = { Worm = 10 } },
		{ label = "Pièces", coins = 250 },
		{ label = "Crevettes", baits = { Shrimp = 8 } },
		{ label = "Pièces", coins = 600 },
		{ label = "Crate en bois", crates = { Wooden = 1 } },
		{ label = "Grand prix", coins = 1500, crates = { Captain = 1 }, big = true },
	} :: { DailyReward },
}

return DailyRewards
