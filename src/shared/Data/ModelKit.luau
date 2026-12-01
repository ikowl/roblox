--!strict
-- GÉNÉRÉ par tools/meshgen/export.py : ne pas modifier à la main.
-- Pour chaque modèle du kit : ses pièces (une par couleur), leur centre/taille dans le repère du modèle (origine = pied, +Y haut, face -Z),
-- couleur et matériau par défaut, et `tint` ("base", "light", "dark" : la pièce suit la couleur choisie pour le feuillage, le rideau...).
export type Slot = { name: string, center: Vector3, size: Vector3, color: Color3, material: Enum.Material, tint: string?, triangles: number }
local Manifest: { [string]: { Slot } } = {
	TreeRound = {
		{ name = "trunk", center = Vector3.new(-0.006, 2.300, 0.012), size = Vector3.new(2.826, 4.600, 2.586), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 48 },
		{ name = "canopyDark", center = Vector3.new(-0.519, 5.425, 0.201), size = Vector3.new(7.593, 4.691, 7.254), color = Color3.fromRGB(58, 156, 66), material = Enum.Material.SmoothPlastic, tint = "dark", triangles = 160 },
		{ name = "canopy", center = Vector3.new(2.287, 5.804, 1.019), size = Vector3.new(4.626, 3.698, 4.533), color = Color3.fromRGB(84, 184, 70), material = Enum.Material.SmoothPlastic, tint = "base", triangles = 80 },
		{ name = "canopyLight", center = Vector3.new(0.336, 7.705, 0.173), size = Vector3.new(4.294, 3.457, 3.993), color = Color3.fromRGB(122, 206, 78), material = Enum.Material.SmoothPlastic, tint = "light", triangles = 80 },
	},
	TreePine = {
		{ name = "trunk", center = Vector3.new(0.000, 1.300, 0.000), size = Vector3.new(1.800, 2.600, 1.559), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 24 },
		{ name = "tier1", center = Vector3.new(0.178, 4.200, -0.088), size = Vector3.new(6.943, 4.000, 7.283), color = Color3.fromRGB(38, 118, 84), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 35 },
		{ name = "tier2", center = Vector3.new(0.064, 5.700, 0.028), size = Vector3.new(5.696, 3.400, 5.471), color = Color3.fromRGB(28, 96, 72), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 35 },
		{ name = "tier3", center = Vector3.new(0.151, 7.300, -0.003), size = Vector3.new(4.270, 2.800, 4.577), color = Color3.fromRGB(56, 146, 96), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 35 },
	},
	TreePalm = {
		{ name = "trunk", center = Vector3.new(1.002, 4.500, -0.006), size = Vector3.new(3.270, 9.000, 1.102), color = Color3.fromRGB(214, 160, 100), material = Enum.Material.Wood, tint = nil, triangles = 84 },
		{ name = "fronds", center = Vector3.new(2.968, 7.692, 0.475), size = Vector3.new(10.591, 4.645, 9.331), color = Color3.fromRGB(122, 206, 78), material = Enum.Material.SmoothPlastic, tint = "light", triangles = 64 },
		{ name = "fronds2", center = Vector3.new(1.260, 7.704, -0.453), size = Vector3.new(9.200, 4.624, 10.665), color = Color3.fromRGB(84, 184, 70), material = Enum.Material.SmoothPlastic, tint = "base", triangles = 48 },
		{ name = "crown", center = Vector3.new(2.232, 9.149, -0.026), size = Vector3.new(1.655, 1.561, 1.573), color = Color3.fromRGB(58, 156, 66), material = Enum.Material.SmoothPlastic, tint = "dark", triangles = 60 },
	},
	Rock1 = {
		{ name = "rock", center = Vector3.new(-0.103, 0.878, 0.107), size = Vector3.new(3.021, 1.357, 2.418), color = Color3.fromRGB(126, 112, 150), material = Enum.Material.Rock, tint = nil, triangles = 100 },
		{ name = "rockSide", center = Vector3.new(1.003, 0.473, 0.400), size = Vector3.new(1.016, 0.445, 1.211), color = Color3.fromRGB(108, 98, 134), material = Enum.Material.Rock, tint = nil, triangles = 20 },
		{ name = "rockTop", center = Vector3.new(-0.103, 0.768, -0.043), size = Vector3.new(1.204, 0.708, 1.112), color = Color3.fromRGB(160, 148, 182), material = Enum.Material.Rock, tint = nil, triangles = 20 },
	},
	Rock2 = {
		{ name = "rock", center = Vector3.new(-0.063, 0.916, 0.023), size = Vector3.new(2.384, 1.431, 1.988), color = Color3.fromRGB(126, 112, 150), material = Enum.Material.Rock, tint = nil, triangles = 100 },
		{ name = "rockSide", center = Vector3.new(0.910, 0.469, 0.452), size = Vector3.new(1.014, 0.437, 1.086), color = Color3.fromRGB(108, 98, 134), material = Enum.Material.Rock, tint = nil, triangles = 20 },
		{ name = "rockTop", center = Vector3.new(-0.099, 1.021, -0.003), size = Vector3.new(1.012, 0.753, 1.147), color = Color3.fromRGB(160, 148, 182), material = Enum.Material.Rock, tint = nil, triangles = 20 },
	},
	Rock3 = {
		{ name = "rock", center = Vector3.new(-0.008, 0.731, 0.145), size = Vector3.new(2.929, 1.062, 2.689), color = Color3.fromRGB(126, 112, 150), material = Enum.Material.Rock, tint = nil, triangles = 100 },
		{ name = "rockSide", center = Vector3.new(0.954, 0.469, 0.449), size = Vector3.new(1.059, 0.437, 1.092), color = Color3.fromRGB(108, 98, 134), material = Enum.Material.Rock, tint = nil, triangles = 20 },
		{ name = "rockTop", center = Vector3.new(-0.071, 0.580, -0.001), size = Vector3.new(1.039, 0.671, 0.962), color = Color3.fromRGB(160, 148, 182), material = Enum.Material.Rock, tint = nil, triangles = 20 },
	},
	Bush = {
		{ name = "leaves", center = Vector3.new(0.043, 1.236, 0.006), size = Vector3.new(2.756, 0.872, 2.487), color = Color3.fromRGB(84, 184, 70), material = Enum.Material.SmoothPlastic, tint = "base", triangles = 80 },
		{ name = "leaves2", center = Vector3.new(0.868, 0.880, 0.441), size = Vector3.new(1.473, 0.559, 1.426), color = Color3.fromRGB(58, 156, 66), material = Enum.Material.SmoothPlastic, tint = "dark", triangles = 20 },
		{ name = "flowers", center = Vector3.new(0.253, 1.410, 0.150), size = Vector3.new(1.842, 0.861, 1.268), color = Color3.fromRGB(255, 130, 190), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 60 },
	},
	Flowers = {
		{ name = "stems", center = Vector3.new(0.060, 0.582, -0.002), size = Vector3.new(1.224, 1.164, 1.924), color = Color3.fromRGB(58, 156, 66), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 60 },
		{ name = "headsA", center = Vector3.new(-0.393, 1.220, -0.598), size = Vector3.new(0.706, 0.343, 1.066), color = Color3.fromRGB(255, 130, 190), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 40 },
		{ name = "headsB", center = Vector3.new(0.307, 1.087, 0.284), size = Vector3.new(1.038, 0.556, 1.630), color = Color3.fromRGB(255, 220, 80), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 60 },
	},
	Lantern = {
		{ name = "post", center = Vector3.new(0.537, 2.100, -0.000), size = Vector3.new(1.527, 4.200, 0.533), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 32 },
		{ name = "cap", center = Vector3.new(0.700, 3.525, 0.000), size = Vector3.new(1.000, 0.350, 0.866), color = Color3.fromRGB(38, 62, 128), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 18 },
		{ name = "paper", center = Vector3.new(0.950, 2.925, 0.000), size = Vector3.new(1.000, 0.850, 0.866), color = Color3.fromRGB(255, 168, 80), material = Enum.Material.Neon, tint = nil, triangles = 36 },
	},
	Crystal = {
		{ name = "crystal", center = Vector3.new(-0.271, 1.983, 0.126), size = Vector3.new(2.331, 4.340, 2.531), color = Color3.fromRGB(90, 200, 250), material = Enum.Material.Neon, tint = nil, triangles = 75 },
		{ name = "crystal2", center = Vector3.new(0.034, 1.514, 0.118), size = Vector3.new(2.170, 3.304, 3.257), color = Color3.fromRGB(160, 120, 255), material = Enum.Material.Neon, tint = nil, triangles = 50 },
	},
	Coral1 = {
		{ name = "coral", center = Vector3.new(0.079, 1.348, 0.057), size = Vector3.new(1.835, 2.696, 1.871), color = Color3.fromRGB(255, 112, 130), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 250 },
		{ name = "base", center = Vector3.new(0.033, 0.094, -0.019), size = Vector3.new(1.575, 0.505, 1.655), color = Color3.fromRGB(126, 112, 150), material = Enum.Material.Rock, tint = nil, triangles = 20 },
	},
	Coral2 = {
		{ name = "coral", center = Vector3.new(-0.184, 1.375, 0.044), size = Vector3.new(1.963, 2.749, 2.020), color = Color3.fromRGB(255, 168, 70), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 200 },
		{ name = "base", center = Vector3.new(0.006, 0.103, 0.007), size = Vector3.new(1.572, 0.471, 1.617), color = Color3.fromRGB(126, 112, 150), material = Enum.Material.Rock, tint = nil, triangles = 20 },
	},
	Seaweed = {
		{ name = "weed", center = Vector3.new(-0.329, 2.270, 0.022), size = Vector3.new(1.332, 4.541, 1.328), color = Color3.fromRGB(36, 150, 88), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 160 },
	},
	LilyPad = {
		{ name = "pad", center = Vector3.new(-0.087, 0.100, -0.000), size = Vector3.new(1.706, 0.010, 1.970), color = Color3.fromRGB(70, 180, 100), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 7 },
		{ name = "flower", center = Vector3.new(0.200, 0.325, 0.100), size = Vector3.new(0.700, 0.450, 0.606), color = Color3.fromRGB(255, 130, 190), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 30 },
	},
	Cabin = {
		{ name = "foundation", center = Vector3.new(0.000, 0.500, 0.000), size = Vector3.new(12.800, 1.000, 9.800), color = Color3.fromRGB(172, 162, 152), material = Enum.Material.Cobblestone, tint = nil, triangles = 12 },
		{ name = "walls", center = Vector3.new(0.000, 3.600, 0.000), size = Vector3.new(12.000, 5.200, 9.000), color = Color3.fromRGB(176, 118, 68), material = Enum.Material.WoodPlanks, tint = nil, triangles = 12 },
		{ name = "planks", center = Vector3.new(0.000, 3.600, 0.000), size = Vector3.new(12.200, 4.624, 9.200), color = Color3.fromRGB(214, 160, 100), material = Enum.Material.WoodPlanks, tint = nil, triangles = 288 },
		{ name = "beams", center = Vector3.new(0.000, 3.600, 0.000), size = Vector3.new(12.800, 5.400, 9.800), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 48 },
		{ name = "roof", center = Vector3.new(0.000, 7.600, -1.200), size = Vector3.new(14.200, 4.800, 13.800), color = Color3.fromRGB(54, 88, 168), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 16 },
		{ name = "shingles", center = Vector3.new(0.000, 8.220, 0.000), size = Vector3.new(14.600, 4.173, 11.807), color = Color3.fromRGB(38, 62, 128), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 120 },
		{ name = "ridge", center = Vector3.new(0.000, 10.100, 0.000), size = Vector3.new(14.500, 0.400, 0.800), color = Color3.fromRGB(38, 62, 128), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 12 },
		{ name = "chimney", center = Vector3.new(3.600, 9.200, 1.600), size = Vector3.new(1.800, 6.000, 1.800), color = Color3.fromRGB(172, 162, 152), material = Enum.Material.Cobblestone, tint = nil, triangles = 12 },
		{ name = "chimneyCap", center = Vector3.new(3.600, 12.300, 1.600), size = Vector3.new(2.300, 0.400, 2.300), color = Color3.fromRGB(96, 90, 94), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 12 },
		{ name = "door", center = Vector3.new(0.000, 2.600, -6.575), size = Vector3.new(5.800, 5.200, 4.250), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.WoodPlanks, tint = nil, triangles = 48 },
		{ name = "porch", center = Vector3.new(0.000, 0.800, -6.300), size = Vector3.new(6.000, 0.400, 3.200), color = Color3.fromRGB(214, 160, 100), material = Enum.Material.WoodPlanks, tint = nil, triangles = 12 },
		{ name = "frames", center = Vector3.new(0.000, 3.900, -4.650), size = Vector3.new(10.000, 2.400, 0.200), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 24 },
		{ name = "glass", center = Vector3.new(0.000, 3.900, -4.800), size = Vector3.new(9.500, 1.900, 0.120), color = Color3.fromRGB(255, 204, 120), material = Enum.Material.Neon, tint = nil, triangles = 24 },
	},
	RestaurantShell = {
		{ name = "foundation", center = Vector3.new(0.000, 0.400, 0.000), size = Vector3.new(25.000, 0.800, 19.000), color = Color3.fromRGB(172, 162, 152), material = Enum.Material.Cobblestone, tint = nil, triangles = 12 },
		{ name = "walls", center = Vector3.new(0.000, 3.900, 0.000), size = Vector3.new(24.000, 6.200, 18.000), color = Color3.fromRGB(214, 160, 100), material = Enum.Material.WoodPlanks, tint = nil, triangles = 12 },
		{ name = "planks", center = Vector3.new(0.000, 3.900, 0.000), size = Vector3.new(24.200, 5.521, 18.200), color = Color3.fromRGB(176, 118, 68), material = Enum.Material.WoodPlanks, tint = nil, triangles = 336 },
		{ name = "beams", center = Vector3.new(0.000, 3.900, 0.000), size = Vector3.new(24.900, 6.400, 18.900), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 96 },
		{ name = "roof", center = Vector3.new(0.000, 7.950, -1.450), size = Vector3.new(27.000, 7.100, 24.100), color = Color3.fromRGB(120, 40, 40), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 16 },
		{ name = "shingles", center = Vector3.new(0.000, 9.370, 0.000), size = Vector3.new(27.400, 4.890, 21.728), color = Color3.fromRGB(176, 62, 52), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 144 },
		{ name = "ridge", center = Vector3.new(0.000, 11.600, 0.000), size = Vector3.new(27.400, 0.450, 0.900), color = Color3.fromRGB(120, 40, 40), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 12 },
		{ name = "chimney", center = Vector3.new(6.000, 10.200, 4.500), size = Vector3.new(1.800, 4.500, 1.800), color = Color3.fromRGB(172, 162, 152), material = Enum.Material.Cobblestone, tint = nil, triangles = 12 },
		{ name = "chimneyCap", center = Vector3.new(6.000, 12.600, 4.500), size = Vector3.new(2.300, 0.400, 2.300), color = Color3.fromRGB(96, 90, 94), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 12 },
		{ name = "door", center = Vector3.new(0.000, 2.550, -10.775), size = Vector3.new(19.600, 4.900, 3.650), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 60 },
		{ name = "doorLeaf", center = Vector3.new(0.000, 2.600, -9.200), size = Vector3.new(2.400, 3.600, 0.200), color = Color3.fromRGB(176, 118, 68), material = Enum.Material.WoodPlanks, tint = nil, triangles = 12 },
		{ name = "noren", center = Vector3.new(0.000, 4.300, -9.400), size = Vector3.new(3.000, 1.300, 0.120), color = Color3.fromRGB(54, 88, 168), material = Enum.Material.Fabric, tint = "base", triangles = 12 },
		{ name = "windowFrames", center = Vector3.new(0.000, 4.000, -9.100), size = Vector3.new(17.600, 2.800, 0.100), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 24 },
		{ name = "windowGlass", center = Vector3.new(0.000, 4.000, -3.875), size = Vector3.new(24.320, 2.200, 10.750), color = Color3.fromRGB(255, 204, 120), material = Enum.Material.Neon, tint = nil, triangles = 48 },
		{ name = "shrubs", center = Vector3.new(-0.013, 1.200, -9.892), size = Vector3.new(19.321, 1.216, 1.361), color = Color3.fromRGB(84, 184, 70), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 80 },
	},
}

return Manifest
