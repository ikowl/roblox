--!strict
-- Grande île et terrains personnels : tailles et positions (art et disposition, pas du gameplay).
-- Un terrain = ponton + restaurant + aquarium + espace de personnalisation.
-- Repère local d'un terrain : origine au centre du sol, -Z vers la mer, +X à droite en regardant la mer.

export type PlotSize = { width: number, depth: number }

local Plots = {
	-- Le spawn général reste dans la Baie des débuts tant que le tutoriel y est ; mettre true pour spawner sur la grande île.
	spawnOnNewIsland = false,

	slotCount = 14, -- un terrain par joueur (serveurs de 12 à 14)

	island = {
		center = Vector3.new(1200, 0, 0), -- la grande île est à l'écart de la Baie des débuts (reste accessible)
		radius = 190, -- rayon de la plage (la pelouse s'arrête 14 studs avant)
		groundY = 2,
		waterLevel = -1,
		seaSize = 900, -- côté du bloc d'eau
	},

	-- Place ronde au centre, colline avec cascade et phare au nord (-Z), 14 terrains en arc au sud.
	plaza = { radius = 50, ringRadius = 64 },
	hill = { angleDeg = -90, dist = 112, radius = 44, rise = 20 },

	-- Les terrains forment un arc autour de la place, face à la mer ; le trou (48°) est au pied de la colline.
	ring = {
		radius = 118, -- distance du centre de l'île au centre d'un terrain
		firstAngleDeg = -66,
		stepDeg = 24,
	},

	-- Emplacements gardés libres pour plus tard : boutiques (bâtiment de 24 x 20) et PNJ (sur la place).
	reserved = {
		shops = {
			{ id = "ShopWestHill", angleDeg = -106, dist = 84 },
			{ id = "ShopEastHill", angleDeg = -74, dist = 84 },
			{ id = "ShopWestPlaza", angleDeg = 200, dist = 80 },
			{ id = "ShopEastPlaza", angleDeg = -20, dist = 80 },
		},
		npcs = {
			{ id = "PlazaChef", angleDeg = 90, dist = 28 },
			{ id = "PlazaMerchant", angleDeg = 150, dist = 30 },
			{ id = "PlazaFisher", angleDeg = 30, dist = 30 },
			{ id = "PlazaSiren", angleDeg = -90, dist = 36 },
		},
	},

	size = { width = 44, depth = 60 } :: PlotSize,

	-- Positions locales (X, Z) des éléments d'un terrain.
	layout = {
		restaurant = { x = 0, z = 6, width = 28, depth = 22 },
		aquarium = { x = -15, z = -18, width = 10, depth = 6 },
		garden = { x = 0, z = 24, width = 36, depth = 10 }, -- espace de personnalisation
		pier = { x = 0, startZ = -30, length = 56, width = 8 },
		sign = { x = -9, z = -28 },
	},

	pierDeckTop = 0.6, -- dessus du ponton au-dessus du sol (local)
}

-- CFrame du terrain `slot` (1 à slotCount) : centré sur le sol, face (-Z) tournée vers la mer.
function Plots.slotCFrame(slot: number): CFrame
	local angle = math.rad(Plots.ring.firstAngleDeg + (slot - 1) * Plots.ring.stepDeg)
	local position = Plots.island.center + Vector3.new(math.cos(angle) * Plots.ring.radius, Plots.island.groundY, math.sin(angle) * Plots.ring.radius)
	local outward = Vector3.new(math.cos(angle), 0, math.sin(angle))
	return CFrame.lookAt(position, position + outward)
end

return Plots
