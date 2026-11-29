--!strict
-- Compagnons : petits bonus permanents (un seul équipé à la fois), gagnés dans les crates en pièces
-- et les crates d'événement. Jamais vendus en Robux : un bonus de jeu ne s'achète pas (règle vérifiée par Lookup).
-- Les bonus restent petits : ils s'ajoutent à la classe, aux cannes et aux bénédictions sans les écraser.

export type Companion = {
	id: string,
	name: string,
	description: string,
	rarity: string, -- id dans Rarities.luau
	color: Color3,
	perk: { luckMultiplier: number?, sellMultiplier: number?, xpMultiplier: number?, treasureMultiplier: number? },
}

local Companions: { Companion } = {
	{ id = "Gull", name = "Mouette curieuse", description = "+3 % d'XP.", rarity = "Common", color = Color3.fromRGB(240, 240, 245), perk = { xpMultiplier = 1.03 } },
	{ id = "Crabby", name = "Crabby", description = "+3 % de trésors.", rarity = "Uncommon", color = Color3.fromRGB(235, 110, 80), perk = { treasureMultiplier = 1.03 } },
	{ id = "Turtle", name = "Tortue sage", description = "+5 % d'XP.", rarity = "Rare", color = Color3.fromRGB(90, 190, 120), perk = { xpMultiplier = 1.05 } },
	{ id = "Otter", name = "Loutre marchande", description = "+4 % de prix de vente.", rarity = "Epic", color = Color3.fromRGB(170, 120, 80), perk = { sellMultiplier = 1.04 } },
	{ id = "Seahorse", name = "Hippocampe porte-bonheur", description = "+5 % de chance.", rarity = "Legendary", color = Color3.fromRGB(255, 190, 60), perk = { luckMultiplier = 1.05 } },
	{ id = "Mermaidling", name = "Petite sirène", description = "+6 % de chance, +3 % de prix de vente.", rarity = "Mythic", color = Color3.fromRGB(120, 235, 230), perk = { luckMultiplier = 1.06, sellMultiplier = 1.03 } },
}

return Companions
