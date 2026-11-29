--!strict
-- Raretés des prises. Source de vérité pour les chances et les prix.
-- Les chiffres sont des valeurs de départ, à régler par l'agent d'équilibrage.

export type Rarity = {
	id: string,
	name: string,
	weight: number, -- poids de tirage de base (les poids n'ont pas besoin de faire 100)
	priceMultiplier: number,
	color: Color3,
	announce: boolean, -- annonce à tout le serveur
	order: number, -- 1 = la plus commune ; sert aux bonus de chance
}

local Rarities: { [string]: Rarity } = {
	Common = { id = "Common", name = "Commun", weight = 60, priceMultiplier = 1, color = Color3.fromRGB(200, 200, 200), announce = false, order = 1 },
	Uncommon = { id = "Uncommon", name = "Peu commun", weight = 25, priceMultiplier = 2, color = Color3.fromRGB(90, 200, 110), announce = false, order = 2 },
	Rare = { id = "Rare", name = "Rare", weight = 10, priceMultiplier = 5, color = Color3.fromRGB(70, 140, 255), announce = false, order = 3 },
	Epic = { id = "Epic", name = "Épique", weight = 4, priceMultiplier = 15, color = Color3.fromRGB(170, 80, 240), announce = false, order = 4 },
	Legendary = { id = "Legendary", name = "Légendaire", weight = 0.9, priceMultiplier = 50, color = Color3.fromRGB(255, 180, 40), announce = true, order = 5 },
	Mythic = { id = "Mythic", name = "Mythique", weight = 0.1, priceMultiplier = 200, color = Color3.fromRGB(255, 70, 120), announce = true, order = 6 },
	-- Paliers extrêmes (poids de tirage ; la chance affichée « 1/N » est calculée par Util/Odds).
	-- Divin ~ 1/1 M, Cosmique ~ 1/10 M, Secret ~ 1/100 M, Abyssal ~ 1/1 milliard (par lancer, sans bonus de chance).
	Divine = { id = "Divine", name = "Divin", weight = 0.0001, priceMultiplier = 1000, color = Color3.fromRGB(255, 240, 170), announce = true, order = 7 },
	Cosmic = { id = "Cosmic", name = "Cosmique", weight = 0.00001, priceMultiplier = 5000, color = Color3.fromRGB(120, 190, 255), announce = true, order = 8 },
	Secret = { id = "Secret", name = "Secrète", weight = 0.000001, priceMultiplier = 25000, color = Color3.fromRGB(255, 60, 200), announce = true, order = 9 },
	Abyssal = { id = "Abyssal", name = "Abyssal", weight = 0.0000001, priceMultiplier = 100000, color = Color3.fromRGB(0, 255, 220), announce = true, order = 10 },
}

return Rarities
