--!strict
-- Cosmétiques (aucun effet sur le gameplay). Seul le bouchon de ligne est équipable pour l'instant.
-- Ils sortent des crates premium ; les taux sont affichés dans la fenêtre des crates.

export type Cosmetic = {
	id: string,
	name: string,
	kind: "Bobber",
	rarity: string, -- id dans Rarities.luau
	color: Color3,
	neon: boolean?,
}

local Cosmetics: { Cosmetic } = {
	{ id = "BobberCoral", name = "Bouchon corail", kind = "Bobber", rarity = "Common", color = Color3.fromRGB(255, 110, 95) },
	{ id = "BobberMint", name = "Bouchon menthe", kind = "Bobber", rarity = "Common", color = Color3.fromRGB(110, 235, 190) },
	{ id = "BobberSun", name = "Bouchon soleil", kind = "Bobber", rarity = "Uncommon", color = Color3.fromRGB(255, 205, 60) },
	{ id = "BobberOcean", name = "Bouchon océan", kind = "Bobber", rarity = "Rare", color = Color3.fromRGB(60, 150, 255), neon = true },
	{ id = "BobberPearl", name = "Bouchon perle", kind = "Bobber", rarity = "Epic", color = Color3.fromRGB(245, 235, 255), neon = true },
	{ id = "BobberAbyss", name = "Bouchon des abysses", kind = "Bobber", rarity = "Legendary", color = Color3.fromRGB(150, 70, 255), neon = true },
	{ id = "BobberStar", name = "Bouchon étoilé", kind = "Bobber", rarity = "Mythic", color = Color3.fromRGB(255, 80, 150), neon = true },
}

return Cosmetics
