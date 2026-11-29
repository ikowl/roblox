--!strict
-- Le Vieux Brochet, boss de la Baie des débuts (voir docs/Poissons/Le Vieux Brochet.md).
-- Voxel : écailles vert-de-gris, taches pâles, cicatrices claires, mâchoire démesurée, yeux jaunes.
-- Longueur à l'échelle 1 : environ 15 studs. Tête vers -Z.

local VoxelModel = require(script.Parent.Parent.VoxelModel)
type Box = VoxelModel.Box

local BACK = Color3.fromRGB(52, 78, 62)
local SIDE = Color3.fromRGB(92, 126, 92)
local SIDE_LIGHT = Color3.fromRGB(122, 152, 104)
local BELLY = Color3.fromRGB(214, 210, 172)
local SPOT = Color3.fromRGB(184, 198, 128)
local SCAR = Color3.fromRGB(232, 222, 198)
local FIN = Color3.fromRGB(150, 96, 62)
local MOUTH = Color3.fromRGB(96, 34, 34)
local TOOTH = Color3.fromRGB(246, 242, 226)
local EYE = Color3.fromRGB(255, 214, 60)
local PUPIL = Color3.fromRGB(16, 16, 16)

local boxes: { Box } = {
	-- Corps (le premier bloc sert de pièce principale du modèle)
	{ name = "Body", pos = Vector3.new(0, 0, 0), size = Vector3.new(2.6, 2.8, 8), color = SIDE },
	{ name = "Back", pos = Vector3.new(0, 1.55, 0.4), size = Vector3.new(2.2, 0.5, 8.4), color = BACK },
	{ name = "Belly", pos = Vector3.new(0, -1.55, -0.3), size = Vector3.new(2.2, 0.4, 7.4), color = BELLY },
	{ name = "LateralLine", pos = Vector3.new(0, 0.25, 0.3), size = Vector3.new(2.7, 0.14, 7.6), color = SIDE_LIGHT },

	-- Tête et mâchoires en bec de canard, gueule entrouverte
	{ name = "Head", pos = Vector3.new(0, 0.1, -4.9), size = Vector3.new(2.3, 2.3, 2.0), color = SIDE },
	{ name = "HeadTop", pos = Vector3.new(0, 1.3, -4.7), size = Vector3.new(1.9, 0.35, 1.9), color = BACK },
	{ name = "UpperJaw", pos = Vector3.new(0, 0.55, -6.9), size = Vector3.new(1.7, 0.6, 2.6), color = BACK },
	{ name = "Snout", pos = Vector3.new(0, 0.5, -8.3), size = Vector3.new(1.3, 0.5, 0.6), color = BACK },
	{ name = "Mouth", pos = Vector3.new(0, -0.05, -6.6), size = Vector3.new(1.4, 0.5, 2.4), color = MOUTH },
	{ name = "LowerJaw", pos = Vector3.new(0, -0.75, -7.0), size = Vector3.new(1.6, 0.5, 3.0), color = BELLY, rot = Vector3.new(-10, 0, 0) },
	{ name = "Chin", pos = Vector3.new(0, -0.55, -8.6), size = Vector3.new(1.1, 0.5, 0.5), color = BELLY, rot = Vector3.new(-10, 0, 0) },

	-- Queue fourchue
	{ name = "TailStalk", pos = Vector3.new(0, 0, 5.2), size = Vector3.new(1.7, 1.9, 2.6), color = SIDE },
	{ name = "TailStalkTop", pos = Vector3.new(0, 1.0, 5.2), size = Vector3.new(1.4, 0.3, 2.6), color = BACK },
	{ name = "TailJoint", pos = Vector3.new(0, 0, 6.8), size = Vector3.new(0.4, 1.3, 1.0), color = FIN },
	{ name = "TailUpper", pos = Vector3.new(0, 1.3, 7.5), size = Vector3.new(0.35, 2.6, 1.5), color = FIN, rot = Vector3.new(35, 0, 0) },
	{ name = "TailLower", pos = Vector3.new(0, -1.3, 7.5), size = Vector3.new(0.35, 2.6, 1.5), color = FIN, rot = Vector3.new(-35, 0, 0) },

	-- Nageoires dorsale et anale, très en arrière comme chez le brochet
	{ name = "Dorsal", pos = Vector3.new(0, 2.2, 3.3), size = Vector3.new(0.3, 1.4, 2.2), color = FIN, rot = Vector3.new(25, 0, 0) },
	{ name = "Anal", pos = Vector3.new(0, -2.0, 3.5), size = Vector3.new(0.3, 1.1, 1.9), color = FIN, rot = Vector3.new(-25, 0, 0) },
}

-- Yeux jaunes lumineux, ouïes, nageoires paires
VoxelModel.mirror(boxes, { name = "Eye", pos = Vector3.new(1.17, 0.6, -5.3), size = Vector3.new(0.14, 0.65, 0.65), color = EYE, glow = true })
VoxelModel.mirror(boxes, { name = "Pupil", pos = Vector3.new(1.25, 0.6, -5.4), size = Vector3.new(0.08, 0.32, 0.28), color = PUPIL })
VoxelModel.mirror(boxes, { name = "Gill", pos = Vector3.new(1.17, 0, -3.95), size = Vector3.new(0.1, 2.0, 0.25), color = BACK })
VoxelModel.mirror(boxes, { name = "Pectoral", pos = Vector3.new(1.5, -0.9, -3.1), size = Vector3.new(0.9, 0.18, 1.3), color = FIN, rot = Vector3.new(0, 0, -25) })
VoxelModel.mirror(boxes, { name = "Pelvic", pos = Vector3.new(1.15, -1.75, 0.6), size = Vector3.new(0.7, 0.18, 1.0), color = FIN, rot = Vector3.new(0, 0, -20) })

-- Dents qui dépassent de la gueule
for i = 0, 4 do
	local z = -7.9 + i * 0.5
	VoxelModel.mirror(boxes, { name = "Tooth", pos = Vector3.new(0.62, 0.12, z), size = Vector3.new(0.18, 0.38, 0.16), color = TOOTH })
	VoxelModel.mirror(boxes, { name = "Tooth", pos = Vector3.new(0.55, -0.35, z - 0.25), size = Vector3.new(0.16, 0.3, 0.14), color = TOOTH })
end

-- Taches pâles en haricot sur les flancs
local spots = {
	Vector2.new(0.9, -2.8), Vector2.new(-0.4, -2.0), Vector2.new(0.7, -0.9), Vector2.new(-0.6, 0.2),
	Vector2.new(0.9, 1.0), Vector2.new(-0.3, 2.1), Vector2.new(0.6, 3.0), Vector2.new(-0.7, 3.6),
	Vector2.new(0.3, 5.0), Vector2.new(-0.4, 5.6),
}
for _, s in spots do
	local x = if s.Y > 4 then 0.86 else 1.31
	VoxelModel.mirror(boxes, { name = "Spot", pos = Vector3.new(x, s.X, s.Y), size = Vector3.new(0.08, 0.36, 0.7), color = SPOT })
end

-- Cicatrices : un seul côté, pour que le poisson ait une histoire
local scars = {
	{ pos = Vector3.new(1.33, 0.5, -1.4), rot = Vector3.new(32, 0, 0), len = 2.2 },
	{ pos = Vector3.new(1.33, -0.3, 1.6), rot = Vector3.new(-25, 0, 0), len = 1.6 },
	{ pos = Vector3.new(-1.33, 0.9, 0.6), rot = Vector3.new(40, 0, 0), len = 1.8 },
	{ pos = Vector3.new(1.2, 0.95, -5.0), rot = Vector3.new(-30, 0, 0), len = 1.0 },
}
for _, sc in scars do
	table.insert(boxes, { name = "Scar", pos = sc.pos, size = Vector3.new(0.08, 0.2, sc.len), color = SCAR, rot = sc.rot })
end

return {
	boxes = boxes,
	length = 17, -- longueur réelle à l'échelle 1, sert à caler la taille à l'écran
}
