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
		radius = 215, -- rayon de la grande île (l'ancien village reste au centre, rayon 46)
		groundY = 2,
		waterLevel = -1,
		seaSize = 900, -- côté du bloc d'eau
	},

	-- Les terrains forment un arc le long de la côte ; le trou restant (nord-ouest) est réservé
	-- à l'esplanade des événements.
	ring = {
		radius = 160, -- distance du centre de l'île au centre d'un terrain
		firstAngleDeg = 150,
		stepDeg = 22,
	},

	size = { width = 70, depth = 80 } :: PlotSize,

	-- Positions locales (X, Z) des éléments d'un terrain.
	layout = {
		restaurant = { x = -4, z = 12, width = 32, depth = 26 },
		aquarium = { x = -27, z = 14, width = 14, depth = 8 },
		garden = { x = -24, z = -14, width = 20, depth = 18 }, -- espace de personnalisation
		pier = { x = 20, startZ = -40, length = 46, width = 8 },
		sign = { x = 20, z = -36 },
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
