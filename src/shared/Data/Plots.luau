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
		seaSize = 2400, -- côté du bloc d'eau (assez grand pour que le bord ne se voie pas)
	},

	-- Place ronde au centre, colline avec cascade et phare au nord (-Z), 14 terrains en arc au sud.
	plaza = { radius = 50, ringRadius = 64 },
	-- La colline est derrière les terrains, dans le trou de l'arc : rayon au sol d'environ 29 studs.
	hill = { angleDeg = -90, dist = 150, radius = 30, rise = 22 },

	-- Les terrains forment un arc autour de la place, face à la mer ; le trou (48°) est au pied de la colline.
	ring = {
		radius = 118, -- distance du centre de l'île au centre d'un terrain
		firstAngleDeg = -66,
		stepDeg = 24,
	},

	-- Emplacements gardés libres pour plus tard : boutiques (bâtiment de 24 x 20) et PNJ (sur la place).
	reserved = {
		shops = {
			{ id = "ShopHill", angleDeg = -90, dist = 86 },
			{ id = "ShopPlazaWest", angleDeg = 180, dist = 34 },
			{ id = "ShopPlazaEast", angleDeg = 0, dist = 34 },
		},
		npcs = {
			{ id = "PlazaChef", angleDeg = 60, dist = 24 },
			{ id = "PlazaMerchant", angleDeg = 120, dist = 24 },
			{ id = "PlazaFisher", angleDeg = 240, dist = 24 },
			{ id = "PlazaSiren", angleDeg = -90, dist = 28 },
		},
	},

	size = { width = 44, depth = 60 } :: PlotSize,

	-- Positions locales (X, Z) des éléments d'un terrain.
	layout = {
		restaurant = { x = 0, z = 6, width = 28, depth = 22 },
		aquarium = { x = -15, z = -18, width = 10, depth = 6 },
		garden = { x = 0, z = 24, width = 36, depth = 10 }, -- espace de personnalisation
		-- Ferme à poissons en filets, dans l'eau à droite du ponton : grand enclos des gros poissons (creusé dans le fond) (la mer est à y local -3).
		fishFarm = { x = 28, startZ = -80, width = 36, length = 48, depth = 14 },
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
