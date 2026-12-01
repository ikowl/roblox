--!strict
-- GÉNÉRÉ par tools/meshgen/export.py : ne pas modifier à la main.
-- Pour chaque modèle du kit : ses pièces (une par couleur), leur centre/taille dans le repère du modèle (origine = pied, +Y haut, face -Z),
-- couleur et matériau par défaut, et `tint` ("base", "light", "dark" : la pièce suit la couleur choisie pour le feuillage, le rideau...).
export type Slot = { name: string, center: Vector3, size: Vector3, color: Color3, material: Enum.Material, tint: string?, triangles: number }
local Manifest: { [string]: { Slot } } = {
	TreeRound = {
		{ name = "trunk", center = Vector3.new(0.069, 2.900, 0.013), size = Vector3.new(4.062, 5.800, 2.854), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 108 },
		{ name = "canopyDark", center = Vector3.new(-0.006, 5.075, -0.541), size = Vector3.new(9.109, 4.026, 6.970), color = Color3.fromRGB(58, 156, 66), material = Enum.Material.SmoothPlastic, tint = "dark", triangles = 320 },
		{ name = "canopy", center = Vector3.new(0.078, 6.571, 0.913), size = Vector3.new(7.866, 4.045, 6.112), color = Color3.fromRGB(84, 184, 70), material = Enum.Material.SmoothPlastic, tint = "base", triangles = 320 },
		{ name = "canopyLight", center = Vector3.new(0.009, 8.299, 0.054), size = Vector3.new(5.721, 2.961, 4.436), color = Color3.fromRGB(122, 206, 78), material = Enum.Material.SmoothPlastic, tint = "light", triangles = 240 },
	},
	TreePine = {
		{ name = "trunk", center = Vector3.new(0.000, 1.500, 0.000), size = Vector3.new(2.000, 3.000, 1.732), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 24 },
		{ name = "tierA", center = Vector3.new(0.000, 5.725, 0.000), size = Vector3.new(7.800, 9.150, 7.800), color = Color3.fromRGB(38, 118, 84), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 64 },
		{ name = "tierB", center = Vector3.new(0.000, 5.875, 0.000), size = Vector3.new(6.305, 6.250, 6.305), color = Color3.fromRGB(28, 96, 72), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 64 },
		{ name = "tierC", center = Vector3.new(0.000, 5.975, -0.000), size = Vector3.new(4.457, 3.250, 4.457), color = Color3.fromRGB(56, 146, 96), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 32 },
	},
	TreePalm = {
		{ name = "trunk", center = Vector3.new(0.998, 4.750, -0.007), size = Vector3.new(3.425, 9.500, 1.244), color = Color3.fromRGB(214, 160, 100), material = Enum.Material.Wood, tint = nil, triangles = 96 },
		{ name = "trunkRings", center = Vector3.new(0.755, 4.860, 0.000), size = Vector3.new(2.908, 7.006, 1.292), color = Color3.fromRGB(176, 118, 68), material = Enum.Material.Wood, tint = nil, triangles = 144 },
		{ name = "fronds", center = Vector3.new(2.056, 8.460, 0.177), size = Vector3.new(11.346, 4.440, 10.980), color = Color3.fromRGB(122, 206, 78), material = Enum.Material.SmoothPlastic, tint = "light", triangles = 100 },
		{ name = "fronds2", center = Vector3.new(1.680, 8.330, -0.609), size = Vector3.new(9.827, 4.590, 10.935), color = Color3.fromRGB(84, 184, 70), material = Enum.Material.SmoothPlastic, tint = "base", triangles = 80 },
		{ name = "crown", center = Vector3.new(2.283, 9.812, -0.023), size = Vector3.new(1.509, 1.379, 1.701), color = Color3.fromRGB(58, 156, 66), material = Enum.Material.SmoothPlastic, tint = "dark", triangles = 20 },
		{ name = "coconuts", center = Vector3.new(2.366, 9.147, -0.047), size = Vector3.new(1.645, 0.795, 1.684), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 60 },
	},
	Rock1 = {
		{ name = "rock", center = Vector3.new(0.364, 1.288, 0.265), size = Vector3.new(4.326, 2.004, 2.476), color = Color3.fromRGB(150, 156, 170), material = Enum.Material.Rock, tint = nil, triangles = 60 },
		{ name = "rockSmall", center = Vector3.new(1.097, 0.515, 0.043), size = Vector3.new(3.296, 0.645, 4.314), color = Color3.fromRGB(120, 126, 142), material = Enum.Material.Rock, tint = nil, triangles = 60 },
	},
	Rock2 = {
		{ name = "rock", center = Vector3.new(-0.223, 1.111, 0.229), size = Vector3.new(3.315, 0.903, 3.183), color = Color3.fromRGB(150, 156, 170), material = Enum.Material.Rock, tint = nil, triangles = 20 },
		{ name = "rockSmall", center = Vector3.new(1.872, 0.421, 0.815), size = Vector3.new(0.822, 0.348, 0.834), color = Color3.fromRGB(120, 126, 142), material = Enum.Material.Rock, tint = nil, triangles = 20 },
	},
	Rock3 = {
		{ name = "rock", center = Vector3.new(0.244, 1.691, 0.131), size = Vector3.new(5.370, 2.392, 2.738), color = Color3.fromRGB(150, 156, 170), material = Enum.Material.Rock, tint = nil, triangles = 60 },
		{ name = "rockSmall", center = Vector3.new(0.253, 0.503, -1.907), size = Vector3.new(0.911, 0.456, 0.903), color = Color3.fromRGB(120, 126, 142), material = Enum.Material.Rock, tint = nil, triangles = 20 },
		{ name = "moss", center = Vector3.new(0.859, 1.945, 0.010), size = Vector3.new(3.327, 1.183, 2.302), color = Color3.fromRGB(110, 170, 60), material = Enum.Material.Grass, tint = nil, triangles = 40 },
	},
	Bush = {
		{ name = "leaves", center = Vector3.new(0.039, 1.454, 0.438), size = Vector3.new(2.866, 1.508, 3.481), color = Color3.fromRGB(84, 184, 70), material = Enum.Material.SmoothPlastic, tint = "base", triangles = 240 },
		{ name = "leaves2", center = Vector3.new(0.043, 1.157, 0.386), size = Vector3.new(4.966, 0.915, 2.247), color = Color3.fromRGB(58, 156, 66), material = Enum.Material.SmoothPlastic, tint = "dark", triangles = 160 },
	},
	Flowers = {
		{ name = "leaves", center = Vector3.new(0.064, 0.451, 0.000), size = Vector3.new(2.471, 1.097, 2.535), color = Color3.fromRGB(58, 156, 66), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 104 },
		{ name = "petals", center = Vector3.new(0.130, 0.841, -0.210), size = Vector3.new(2.779, 0.532, 2.515), color = Color3.fromRGB(236, 60, 80), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 400 },
		{ name = "centers", center = Vector3.new(0.050, 1.075, -0.200), size = Vector3.new(1.860, 0.850, 1.560), color = Color3.fromRGB(255, 220, 80), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 64 },
	},
	Crystal = {
		{ name = "crystal", center = Vector3.new(-0.581, 2.280, -0.380), size = Vector3.new(2.680, 4.255, 2.785), color = Color3.fromRGB(90, 200, 250), material = Enum.Material.Neon, tint = nil, triangles = 90 },
		{ name = "crystal2", center = Vector3.new(-0.475, 1.765, 0.428), size = Vector3.new(2.590, 3.140, 3.161), color = Color3.fromRGB(160, 120, 255), material = Enum.Material.Neon, tint = nil, triangles = 60 },
		{ name = "base", center = Vector3.new(0.399, 0.481, -0.199), size = Vector3.new(3.627, 0.563, 2.664), color = Color3.fromRGB(120, 126, 142), material = Enum.Material.Rock, tint = nil, triangles = 40 },
	},
	Coral1 = {
		{ name = "tubes", center = Vector3.new(-0.115, 1.309, 0.053), size = Vector3.new(1.362, 2.418, 1.712), color = Color3.fromRGB(255, 120, 190), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 210 },
		{ name = "brain", center = Vector3.new(1.425, 0.722, -0.124), size = Vector3.new(1.889, 0.545, 2.692), color = Color3.fromRGB(70, 170, 255), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 160 },
		{ name = "branch", center = Vector3.new(-1.268, 1.390, -1.144), size = Vector3.new(1.625, 2.780, 1.371), color = Color3.fromRGB(255, 168, 70), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 96 },
		{ name = "base", center = Vector3.new(0.003, 0.254, 0.038), size = Vector3.new(2.991, 0.308, 2.503), color = Color3.fromRGB(126, 112, 150), material = Enum.Material.Rock, tint = nil, triangles = 20 },
	},
	Coral2 = {
		{ name = "tubes", center = Vector3.new(-0.016, 1.320, -0.078), size = Vector3.new(1.687, 2.440, 1.682), color = Color3.fromRGB(255, 168, 70), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 210 },
		{ name = "brain", center = Vector3.new(-1.410, 0.742, -0.138), size = Vector3.new(1.924, 0.584, 2.575), color = Color3.fromRGB(255, 120, 190), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 160 },
		{ name = "branch", center = Vector3.new(-1.159, 1.234, -1.061), size = Vector3.new(1.204, 2.468, 1.132), color = Color3.fromRGB(70, 170, 255), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 96 },
		{ name = "base", center = Vector3.new(0.028, 0.240, -0.044), size = Vector3.new(2.952, 0.279, 2.543), color = Color3.fromRGB(126, 112, 150), material = Enum.Material.Rock, tint = nil, triangles = 20 },
	},
	Seaweed = {
		{ name = "weed", center = Vector3.new(-0.329, 2.270, 0.022), size = Vector3.new(1.332, 4.541, 1.328), color = Color3.fromRGB(36, 150, 88), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 160 },
	},
	LilyPad = {
		{ name = "pad", center = Vector3.new(-0.087, 0.100, -0.000), size = Vector3.new(1.706, 0.010, 1.970), color = Color3.fromRGB(70, 180, 100), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 7 },
		{ name = "flower", center = Vector3.new(0.200, 0.325, 0.100), size = Vector3.new(0.700, 0.450, 0.606), color = Color3.fromRGB(255, 130, 190), material = Enum.Material.SmoothPlastic, tint = nil, triangles = 30 },
	},
	Lantern = {
		{ name = "post", center = Vector3.new(0.950, 3.000, -0.009), size = Vector3.new(2.739, 6.000, 0.971), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 86 },
		{ name = "rope", center = Vector3.new(1.900, 5.960, 0.000), size = Vector3.new(0.600, 0.220, 0.520), color = Color3.fromRGB(196, 160, 98), material = Enum.Material.Fabric, tint = nil, triangles = 48 },
		{ name = "metal", center = Vector3.new(2.100, 5.265, 0.000), size = Vector3.new(1.650, 1.870, 1.650), color = Color3.fromRGB(70, 66, 78), material = Enum.Material.Metal, tint = nil, triangles = 104 },
		{ name = "glow", center = Vector3.new(2.100, 5.045, 0.000), size = Vector3.new(0.770, 0.880, 0.770), color = Color3.fromRGB(255, 196, 90), material = Enum.Material.Neon, tint = nil, triangles = 12 },
	},
	PaperLanterns = {
		{ name = "poles", center = Vector3.new(0.038, 2.600, -0.003), size = Vector3.new(9.588, 5.200, 0.615), color = Color3.fromRGB(108, 72, 44), material = Enum.Material.Wood, tint = nil, triangles = 40 },
		{ name = "rope", center = Vector3.new(0.018, 4.450, 0.000), size = Vector3.new(9.105, 1.100, 0.121), color = Color3.fromRGB(196, 160, 98), material = Enum.Material.Fabric, tint = nil, triangles = 102 },
		{ name = "lamp1", center = Vector3.new(-3.002, 3.559, -0.012), size = Vector3.new(1.275, 1.390, 1.262), color = Color3.fromRGB(190, 90, 255), material = Enum.Material.Neon, tint = nil, triangles = 80 },
		{ name = "lamp2", center = Vector3.new(-1.490, 3.133, -0.002), size = Vector3.new(1.239, 1.432, 1.209), color = Color3.fromRGB(60, 170, 255), material = Enum.Material.Neon, tint = nil, triangles = 80 },
		{ name = "lamp3", center = Vector3.new(-0.008, 2.989, -0.001), size = Vector3.new(1.251, 1.391, 1.284), color = Color3.fromRGB(255, 210, 60), material = Enum.Material.Neon, tint = nil, triangles = 80 },
		{ name = "lamp4", center = Vector3.new(1.494, 3.149, -0.011), size = Vector3.new(1.213, 1.395, 1.226), color = Color3.fromRGB(90, 220, 110), material = Enum.Material.Neon, tint = nil, triangles = 80 },
		{ name = "lamp5", center = Vector3.new(3.006, 3.549, -0.009), size = Vector3.new(1.254, 1.405, 1.249), color = Color3.fromRGB(255, 90, 70), material = Enum.Material.Neon, tint = nil, triangles = 80 },
	},
	CrystalPurple = {
		{ name = "crystal", center = Vector3.new(-0.194, 2.365, -0.198), size = Vector3.new(3.169, 4.269, 2.958), color = Color3.fromRGB(160, 90, 255), material = Enum.Material.Neon, tint = nil, triangles = 90 },
		{ name = "crystal2", center = Vector3.new(-0.037, 1.806, 0.154), size = Vector3.new(2.070, 3.067, 3.170), color = Color3.fromRGB(120, 70, 220), material = Enum.Material.Neon, tint = nil, triangles = 60 },
		{ name = "base", center = Vector3.new(0.394, 0.488, 0.058), size = Vector3.new(3.580, 0.576, 2.835), color = Color3.fromRGB(120, 126, 142), material = Enum.Material.Rock, tint = nil, triangles = 40 },
	},
	CrystalBlue = {
		{ name = "crystal", center = Vector3.new(-0.353, 2.198, -0.112), size = Vector3.new(2.798, 4.212, 3.321), color = Color3.fromRGB(80, 200, 255), material = Enum.Material.Neon, tint = nil, triangles = 90 },
		{ name = "crystal2", center = Vector3.new(-0.319, 1.785, 0.233), size = Vector3.new(2.419, 3.107, 2.669), color = Color3.fromRGB(60, 150, 235), material = Enum.Material.Neon, tint = nil, triangles = 60 },
		{ name = "base", center = Vector3.new(0.323, 0.428, 0.116), size = Vector3.new(3.850, 0.457, 2.868), color = Color3.fromRGB(120, 126, 142), material = Enum.Material.Rock, tint = nil, triangles = 40 },
	},
}

return Manifest
