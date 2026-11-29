--!strict
-- Boutique Robux : passes de jeu, lots de pièces, lots de crates.
-- Les ids (passId, productId) valent 0 tant qu'ils ne sont pas créés sur le site Roblox (Creator Hub) :
-- l'achat est alors désactivé (« Bientôt »). Les prix en Robux sont indicatifs, Roblox affiche le prix réel.
-- Règle (décision en attente) : les crates payantes en Robux ne contiennent que des cosmétiques et des appâts.

export type Pass = {
	id: string,
	name: string,
	description: string,
	passId: number,
	robux: number,
	perks: { sellMultiplier: number?, luckMultiplier: number?, xpMultiplier: number? },
	icon: string, -- nom d'icône (UI/Icons.luau)
	cosmetics: { string }?, -- cosmétiques offerts à l'achat (ids de Cosmetics.luau), sans effet de jeu
}

export type CoinPack = { id: string, name: string, productId: number, robux: number, coins: number, icon: string }

-- Cosmétique acheté directement (sans hasard) : son id doit exister dans Cosmetics.luau.
export type CosmeticPack = { id: string, name: string, productId: number, robux: number, cosmetics: { string }, icon: string }

export type CratePack = { id: string, name: string, productId: number, robux: number, crates: { [string]: number }, icon: string }

local Products = {
	passes = {
		{ id = "DoubleCoins", name = "Pièces x2", description = "Tes ventes rapportent le double, pour toujours.", passId = 0, robux = 399, perks = { sellMultiplier = 2 }, icon = "coin" },
		{ id = "LuckyLine", name = "Ligne chanceuse", description = "+30 % de chance pour les raretés hautes.", passId = 0, robux = 249, perks = { luckMultiplier = 1.3 }, icon = "star" },
		{ id = "Vip", name = "VIP", description = "+50 % d'XP, étiquette dorée et crate gratuite chaque jour.", passId = 0, robux = 499, perks = { xpMultiplier = 1.5 }, icon = "crown" },
		{
			id = "BobberCollection",
			name = "Collection de bouchons",
			description = "Cinq bouchons de ligne colorés, pour toujours. Style seulement : aucun bonus de jeu.",
			passId = 0,
			robux = 299,
			perks = {},
			icon = "gift",
			cosmetics = { "BobberCoral", "BobberMint", "BobberSun", "BobberOcean", "BobberPearl" },
		},
	} :: { Pass },

	coinPacks = {
		{ id = "CoinsS", name = "Poignée de pièces", productId = 0, robux = 49, coins = 2500, icon = "coin" },
		{ id = "CoinsM", name = "Sac de pièces", productId = 0, robux = 149, coins = 9000, icon = "coin" },
		{ id = "CoinsL", name = "Coffre de pièces", productId = 0, robux = 399, coins = 28000, icon = "coin" },
	} :: { CoinPack },

	cratePacks = {
		{ id = "AbyssalX1", name = "Crate abyssale", productId = 0, robux = 99, crates = { Abyssal = 1 }, icon = "crate" },
		{ id = "AbyssalX5", name = "5 crates abyssales", productId = 0, robux = 399, crates = { Abyssal = 5 }, icon = "crate" },
		{ id = "StarlitX1", name = "Crate étoilée", productId = 0, robux = 249, crates = { Starlit = 1 }, icon = "crate" },
	} :: { CratePack },

	-- Cosmétiques en achat direct (sans hasard) : style seulement.
	cosmeticPacks = {
		{ id = "BobberAbyssPack", name = "Bouchon des abysses", productId = 0, robux = 149, cosmetics = { "BobberAbyss" }, icon = "star" },
		{ id = "BobberStarPack", name = "Bouchon étoilé", productId = 0, robux = 249, cosmetics = { "BobberStar" }, icon = "star" },
	} :: { CosmeticPack },

	-- Crate gratuite par jour offerte aux VIP.
	vipDailyCrate = "Wooden",
}

return Products
