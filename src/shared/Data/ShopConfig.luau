--!strict
-- Réglages de la boutique, des classes et des crates (côté menus).
-- Les prix des cannes et appâts restent dans Rods.luau et Baits.luau.

local ShopConfig = {
	-- Lots d'appâts proposés à l'achat (quantités).
	baitPacks = { 1, 10 },
	-- Quantité max d'un même appât dans le sac.
	maxBaitStack = 999,
	-- Niveau requis pour choisir une classe. Une classe absente de la liste est libre.
	classRequiredLevel = {
		Angler = 1,
		Merchant = 3,
		Chef = 3,
		Alchemist = 3,
		Tamer = 4,
		Explorer = 5,
		Pirate = 6,
		Lunar = 7,
		TreasureSeeker = 5,
		DeepHunter = 8,
	} :: { [string]: number },
	-- Délai entre deux changements de classe, en secondes.
	classChangeCooldown = 5,
	-- Une canne déjà possédée gagnée dans une crate est rendue en pièces : prix x ce taux.
	duplicateRodRefund = 0.5,
	-- Cosmétique déjà possédé gagné dans une crate : pièces rendues, selon sa rareté.
	duplicateCosmeticCoins = { Common = 100, Uncommon = 250, Rare = 800, Epic = 3000, Legendary = 12000, Mythic = 50000 } :: { [string]: number },
	-- Délai minimum entre deux ouvertures de crate (l'animation dure environ 5 s).
	crateCooldown = 1.5,
	-- Compagnon déjà possédé gagné dans une crate : pièces rendues, selon sa rareté.
	duplicateCompanionCoins = { Common = 300, Uncommon = 800, Rare = 2500, Epic = 8000, Legendary = 30000, Mythic = 120000 } :: { [string]: number },
}

return ShopConfig
