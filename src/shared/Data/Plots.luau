--!strict
-- Grande île et terrains personnels : tailles et positions (art et disposition, pas du gameplay).
-- L'île est un ovale vu du dessus, avec un grand lac rond au centre. 8 terrains (un par joueur) sont répartis
-- à égale distance autour du lac : S, SE, E, NE, N, NO, O, SO. Un terrain = ponton + restaurant + aquarium + jardin + ferme.
-- Repère de l'île : origine au centre du lac, +X à l'est, -Z au nord (les montagnes), +Z au sud (les plages).
-- Repère local d'un terrain : origine au centre du sol, -Z vers le lac, +X à droite en regardant le lac.

export type PlotSize = { width: number, depth: number }
export type LakeLayer = { r: number, top: number }
export type Lot = { id: string, x: number, z: number, width: number?, depth: number? }

local Plots = {
	-- Le spawn général reste dans la Baie des débuts tant que le tutoriel y est ; mettre true pour spawner sur la grande île
	-- (et pour que l'ambiance lumineuse de la grande île soit appliquée).
	spawnOnNewIsland = false,

	slotCount = 8, -- un terrain par joueur : le serveur est limité à 8 joueurs (voir PlotService)

	island = {
		center = Vector3.new(1200, 0, 0), -- la grande île est à l'écart de la Baie des débuts (reste accessible)
		groundY = 2,
		waterLevel = -1, -- la mer (Terrain)
		seaSize = 1000, -- côté du bloc d'eau de la mer (plus grand que l'île et ses hauts-fonds)
		-- Ovale de l'île (décalé vers le nord pour laisser de la place aux montagnes), en studs depuis le centre du lac.
		ellipse = { x = 0, z = -16, rx = 224, rz = 220 },
	},

	-- Lac central : un trou rond dans le sol. Surface de l'eau (disques transparents) à surfaceY ; le fond est en gradins.
	-- layers : du bord vers le centre, rayon et hauteur du dessus de chaque plateau (de plus en plus profond).
	lake = {
		radius = 70,
		surfaceY = 1.8,
		walkY = 1.0, -- dessus du sol invisible qui empêche de tomber au fond : on patauge, on ne se noie pas
		layers = {
			{ r = 72, top = 0.3 },
			{ r = 56, top = -4.5 },
			{ r = 40, top = -9 },
			{ r = 24, top = -14 },
		} :: { LakeLayer },
	},

	-- Les terrains forment un anneau autour du lac, face au lac. Un angle par terrain (degrés, 0 = est, 90 = sud).
	ring = {
		radius = 100, -- distance du centre du lac au centre d'un terrain
		anglesDeg = { 90, 45, 0, -45, -90, -135, 180, 135 },
		pathRadius = 136, -- chemin de terre en anneau, juste derrière les terrains
	},

	-- Grand bâtiment central en bois, au pied des montagnes (futur lieu commun et boutiques).
	-- (décalé à l'est : le restaurant du terrain nord ne doit pas masquer le bas du hall vu du sud)
	hall = { x = 36, z = -162, width = 30, depth = 22 },
	forecourt = { x = 36, z = -140, radius = 8 }, -- parvis devant le hall : spawn et arrivée du prompt « Embarquer »

	-- Cascade au nord : tombe des montagnes, le ruisseau coule jusqu'au lac (points x, z dans le repère de l'île).
	waterfall = { x = -38, wallZ = -207, height = 38 },
	stream = { { -38, -200 }, { -36, -182 }, { -35, -160 }, { -34, -140 }, { -33, -118 }, { -31, -95 }, { -29, -70 } },

	-- Classements en bois (trois panneaux) à l'est du hall, face au sud.
	boards = { { id = "Catches", x = 70, z = -154 }, { id = "Heaviest", x = 87, z = -154 }, { id = "Playtime", x = 104, z = -154 } },

	-- Emplacements gardés libres pour plus tard : boutiques (bâtiment de 24 x 20 par défaut) et PNJ (4 x 4).
	reserved = {
		shops = {
			{ id = "ShopHill", x = 36, z = -162, width = 24, depth = 18 }, -- dans le hall
			{ id = "ShopPlazaWest", x = -72, z = -138, width = 24, depth = 20 },
			{ id = "ShopPlazaEast", x = 86, z = -134, width = 24, depth = 20 },
		} :: { Lot },
		npcs = {
			{ id = "PlazaChef", x = 22, z = -141 },
			{ id = "PlazaMerchant", x = 50, z = -141 },
			{ id = "PlazaFisher", x = -26, z = -146 },
			{ id = "PlazaSiren", x = -44, z = -146 },
		} :: { Lot },
	},

	size = { width = 44, depth = 60 } :: PlotSize,

	-- Positions locales (X, Z) des éléments d'un terrain.
	layout = {
		pad = { z = 6, depth = 48 }, -- pelouse du terrain (de z = -18 à 30)
		restaurant = { x = 0, z = 8, width = 24, depth = 18 },
		aquarium = { x = -15, z = -12, width = 10, depth = 6 },
		garden = { x = 0, z = 25, width = 40, depth = 9 }, -- espace de personnalisation
		-- Ferme à poissons : petit enclos flottant dans le lac, à droite du ponton (profondeur d'eau : depth).
		fishFarm = { x = 19, startZ = -37, width = 12, length = 16, depth = 9 },
		pier = { x = 0, startZ = -26, length = 44, width = 8 },
		sign = { x = -10, z = -22 },
	},

	pierDeckTop = 0.6, -- dessus du ponton au-dessus du sol (local)
}

-- CFrame du terrain `slot` (1 à slotCount) : centré sur le sol, face (-Z) tournée vers le centre du lac.
function Plots.slotCFrame(slot: number): CFrame
	local angle = math.rad(Plots.ring.anglesDeg[slot])
	local position = Plots.island.center + Vector3.new(math.cos(angle) * Plots.ring.radius, Plots.island.groundY, math.sin(angle) * Plots.ring.radius)
	return CFrame.lookAt(position, Vector3.new(Plots.island.center.X, position.Y, Plots.island.center.Z))
end

-- Hauteur du dessus du fond du lac à la distance `r` du centre (le plateau le plus profond dont le rayon couvre r).
function Plots.lakeBedTop(r: number): number
	local top = Plots.lake.layers[1].top
	for _, layer in Plots.lake.layers do
		if r <= layer.r then
			top = layer.top
		end
	end
	return top
end

return Plots
