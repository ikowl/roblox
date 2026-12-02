--!strict
-- Cannes à pêche. luck augmente les chances des raretés hautes, control facilite le ferrage.

export type Rod = {
	id: string,
	name: string,
	tier: number, -- niveau de la canne : donne accès aux paliers de profondeur (Worlds.requiredRodTier)
	price: number,
	luck: number, -- 1 = neutre
	lureSpeed: number, -- 1 = neutre, plus haut = touche plus rapide
	control: number, -- 1 = neutre, plus haut = zone de ferrage plus large
	-- Lancer en jauge (voir FishingConfig.cast)
	castWidth: number, -- largeur de la zone parfaite (0..1 de la jauge)
	castSpeed: number, -- allers-retours de jauge par seconde (plus bas = plus facile)
	castBonus: number, -- 1 = bonus de base ; ×1,5 de base devient 1 + 0,5 × castBonus
}

local Rods: { Rod } = {
	{ id = "Starter", name = "Canne de bambou", tier = 1, price = 0, luck = 1, lureSpeed = 1, control = 1, castWidth = 0.1, castSpeed = 0.9, castBonus = 1 },
	{ id = "Fiberglass", name = "Canne en fibre", tier = 2, price = 500, luck = 1.1, lureSpeed = 1.15, control = 1.05, castWidth = 0.14, castSpeed = 0.8, castBonus = 1.2 },
	{ id = "Carbon", name = "Canne carbone", tier = 3, price = 2500, luck = 1.25, lureSpeed = 1.2, control = 1.15, castWidth = 0.18, castSpeed = 0.7, castBonus = 1.5 },
}

return Rods
