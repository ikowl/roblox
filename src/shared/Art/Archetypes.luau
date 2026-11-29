--!strict
-- Formes de base des prises en voxel. Chaque forme prend une « apparence » (couleurs + motif)
-- et renvoie un plan de blocs. Une espèce = une forme + une apparence (voir Looks.luau).
-- Convention : tête vers -Z, haut +Y, longueur réelle dans `length` (studs, échelle 1).

local VoxelModel = require(script.Parent.VoxelModel)
type Box = VoxelModel.Box

export type Look = {
	shape: string,
	back: Color3,
	side: Color3,
	belly: Color3,
	fin: Color3,
	accent: Color3?, -- couleur du motif
	pattern: ("Stripes" | "Spots" | "Line" | "None")?,
	glow: boolean?, -- yeux ou motif lumineux (créatures des profondeurs)
}

export type Spec = { boxes: { Box }, length: number }

local WHITE = Color3.fromRGB(250, 250, 250)
local BLACK = Color3.fromRGB(15, 15, 15)

local Archetypes: { [string]: (Look) -> Spec } = {}

local function eyes(boxes: { Box }, look: Look, x: number, y: number, z: number, size: number)
	VoxelModel.mirror(boxes, { name = "Eye", pos = Vector3.new(x, y, z), size = Vector3.new(0.06, size, size), color = if look.glow then (look.accent or WHITE) else WHITE, glow = look.glow })
	VoxelModel.mirror(boxes, { name = "Pupil", pos = Vector3.new(x + 0.04, y, z - size * 0.1), size = Vector3.new(0.05, size * 0.55, size * 0.55), color = BLACK })
end

-- Motif sur les flancs d'un corps de demi-largeur `hw`, entre zMin et zMax, hauteur `h`.
local function pattern(boxes: { Box }, look: Look, hw: number, h: number, zMin: number, zMax: number)
	local accent = look.accent or look.back
	local x = hw + 0.03
	if look.pattern == "Stripes" then
		local n = 3
		for i = 1, n do
			local z = zMin + (zMax - zMin) * i / (n + 1)
			VoxelModel.mirror(boxes, { name = "Stripe", pos = Vector3.new(x, 0.15 * h, z), size = Vector3.new(0.05, h * 0.65, (zMax - zMin) * 0.08), color = accent, glow = look.glow })
		end
	elseif look.pattern == "Spots" then
		for i = 0, 5 do
			local z = zMin + (zMax - zMin) * (0.12 + 0.16 * i)
			local y = (if i % 2 == 0 then 0.2 else -0.15) * h
			VoxelModel.mirror(boxes, { name = "Spot", pos = Vector3.new(x, y, z), size = Vector3.new(0.05, h * 0.16, h * 0.16), color = accent, glow = look.glow })
		end
	elseif look.pattern == "Line" then
		VoxelModel.mirror(boxes, { name = "Line", pos = Vector3.new(x, 0.05 * h, (zMin + zMax) / 2), size = Vector3.new(0.05, h * 0.1, (zMax - zMin) * 0.9), color = accent, glow = look.glow })
	end
end

-- Poisson classique en fuseau (sardine, bar, perche, truite...).
Archetypes.Fusiform = function(look)
	local boxes: { Box } = {
		{ name = "Body", pos = Vector3.zero, size = Vector3.new(1.4, 2.2, 3.6), color = look.side },
		{ name = "Back", pos = Vector3.new(0, 1.2, 0.1), size = Vector3.new(1.1, 0.4, 3.4), color = look.back },
		{ name = "Belly", pos = Vector3.new(0, -1.2, -0.1), size = Vector3.new(1.1, 0.3, 3.0), color = look.belly },
		{ name = "Head", pos = Vector3.new(0, 0, -2.2), size = Vector3.new(1.2, 1.6, 1.0), color = look.side },
		{ name = "Nose", pos = Vector3.new(0, -0.1, -2.85), size = Vector3.new(0.9, 0.9, 0.4), color = look.back },
		{ name = "Stalk", pos = Vector3.new(0, 0, 2.3), size = Vector3.new(0.7, 1.0, 1.2), color = look.side },
		{ name = "TailUpper", pos = Vector3.new(0, 0.6, 3.1), size = Vector3.new(0.2, 1.4, 0.8), color = look.fin, rot = Vector3.new(35, 0, 0) },
		{ name = "TailLower", pos = Vector3.new(0, -0.6, 3.1), size = Vector3.new(0.2, 1.4, 0.8), color = look.fin, rot = Vector3.new(-35, 0, 0) },
		{ name = "Dorsal", pos = Vector3.new(0, 1.7, 0), size = Vector3.new(0.18, 0.8, 1.6), color = look.fin, rot = Vector3.new(20, 0, 0) },
	}
	eyes(boxes, look, 0.62, 0.3, -2.3, 0.4)
	VoxelModel.mirror(boxes, { name = "Pectoral", pos = Vector3.new(0.8, -0.5, -1.2), size = Vector3.new(0.5, 0.12, 0.7), color = look.fin, rot = Vector3.new(0, 0, -25) })
	pattern(boxes, look, 0.7, 2.2, -1.6, 1.8)
	return { boxes = boxes, length = 7 }
end

-- Poisson haut et fin (poisson-ange, discus) aux longues nageoires.
Archetypes.Tall = function(look)
	local boxes: { Box } = {
		{ name = "Body", pos = Vector3.zero, size = Vector3.new(0.9, 3.6, 2.8), color = look.side },
		{ name = "Head", pos = Vector3.new(0, 0.2, -1.7), size = Vector3.new(0.8, 1.8, 0.8), color = look.side },
		{ name = "Mouth", pos = Vector3.new(0, 0, -2.25), size = Vector3.new(0.5, 0.5, 0.4), color = look.back },
		{ name = "Dorsal", pos = Vector3.new(0, 2.6, 0.9), size = Vector3.new(0.15, 2.4, 1.2), color = look.fin, rot = Vector3.new(40, 0, 0) },
		{ name = "Anal", pos = Vector3.new(0, -2.6, 0.9), size = Vector3.new(0.15, 2.4, 1.2), color = look.fin, rot = Vector3.new(-40, 0, 0) },
		{ name = "Tail", pos = Vector3.new(0, 0, 2.0), size = Vector3.new(0.15, 1.8, 1.0), color = look.fin },
	}
	eyes(boxes, look, 0.42, 0.5, -1.7, 0.4)
	pattern(boxes, look, 0.45, 3.6, -1.2, 1.2)
	return { boxes = boxes, length = 4.5 }
end

-- Poisson plat posé au fond (sole, turbot), les deux yeux sur le dessus.
Archetypes.Flat = function(look)
	local boxes: { Box } = {
		{ name = "Body", pos = Vector3.zero, size = Vector3.new(3.2, 0.5, 4.6), color = look.side },
		{ name = "Top", pos = Vector3.new(0, 0.28, 0), size = Vector3.new(2.6, 0.08, 4.0), color = look.back },
		{ name = "Belly", pos = Vector3.new(0, -0.28, 0), size = Vector3.new(2.8, 0.08, 4.2), color = look.belly },
		{ name = "Tail", pos = Vector3.new(0, 0, 2.9), size = Vector3.new(1.6, 0.2, 1.2), color = look.fin },
	}
	VoxelModel.mirror(boxes, { name = "Fringe", pos = Vector3.new(1.75, 0, 0), size = Vector3.new(0.4, 0.15, 4.2), color = look.fin })
	VoxelModel.mirror(boxes, { name = "Eye", pos = Vector3.new(0.35, 0.4, -1.6), size = Vector3.new(0.35, 0.3, 0.35), color = WHITE })
	VoxelModel.mirror(boxes, { name = "Pupil", pos = Vector3.new(0.35, 0.56, -1.65), size = Vector3.new(0.2, 0.05, 0.2), color = BLACK })
	if look.pattern == "Spots" then
		for i = 0, 5 do
			table.insert(boxes, { name = "Spot", pos = Vector3.new(((i % 3) - 1) * 0.8, 0.33, -0.8 + math.floor(i / 3) * 1.6), size = Vector3.new(0.4, 0.04, 0.4), color = look.accent or look.belly })
		end
	end
	return { boxes = boxes, length = 6 }
end

-- Anguille, murène : corps long en segments ondulés.
Archetypes.Eel = function(look)
	local boxes: { Box } = {
		{ name = "Head", pos = Vector3.new(0, 0, -4.4), size = Vector3.new(1.0, 1.2, 1.4), color = look.side },
		{ name = "Jaw", pos = Vector3.new(0, -0.45, -5.1), size = Vector3.new(0.8, 0.35, 0.8), color = look.belly },
	}
	for i = 0, 7 do
		local z = -3.4 + i * 1.0
		local x = math.sin(i * 0.9) * 0.35
		local s = 1 - i * 0.07
		table.insert(boxes, { name = "Segment", pos = Vector3.new(x, 0, z), size = Vector3.new(0.9 * s, 1.0 * s, 1.1), color = if i % 2 == 0 then look.side else look.back })
		table.insert(boxes, { name = "Ridge", pos = Vector3.new(x, 0.6 * s, z), size = Vector3.new(0.12, 0.3, 1.1), color = look.fin })
		if look.pattern == "Spots" and i % 2 == 1 then
			VoxelModel.mirror(boxes, { name = "Spot", pos = Vector3.new(0.47 * s + x, 0, z), size = Vector3.new(0.05, 0.3, 0.3), color = look.accent or look.belly, glow = look.glow })
		end
	end
	eyes(boxes, look, 0.52, 0.25, -4.6, 0.3)
	return { boxes = boxes, length = 10 }
end

-- Poisson-globe : une boule hérissée.
Archetypes.Round = function(look)
	local boxes: { Box } = {
		{ name = "Body", pos = Vector3.zero, size = Vector3.new(2.6, 2.6, 2.8), color = look.side },
		{ name = "Back", pos = Vector3.new(0, 1.35, 0), size = Vector3.new(2.2, 0.15, 2.4), color = look.back },
		{ name = "Belly", pos = Vector3.new(0, -1.35, 0), size = Vector3.new(2.2, 0.15, 2.4), color = look.belly },
		{ name = "Mouth", pos = Vector3.new(0, -0.3, -1.5), size = Vector3.new(0.6, 0.4, 0.3), color = look.fin },
		{ name = "Tail", pos = Vector3.new(0, 0, 1.8), size = Vector3.new(0.15, 1.0, 0.8), color = look.fin },
	}
	eyes(boxes, look, 1.31, 0.5, -0.8, 0.6)
	for i = 0, 11 do
		local a = i * math.pi / 6
		table.insert(boxes, { name = "Spike", pos = Vector3.new(math.cos(a) * 1.45, math.sin(a) * 1.45, ((i % 3) - 1) * 0.8), size = Vector3.new(0.18, 0.18, 0.18), color = look.accent or look.belly, rot = Vector3.new(0, 0, math.deg(a)) })
	end
	return { boxes = boxes, length = 3.6 }
end

-- Requin : long, aileron dorsal haut, queue en croissant.
Archetypes.Shark = function(look)
	local boxes: { Box } = {
		{ name = "Body", pos = Vector3.zero, size = Vector3.new(2.0, 2.2, 6.0), color = look.side },
		{ name = "Back", pos = Vector3.new(0, 1.15, 0), size = Vector3.new(1.7, 0.3, 6.2), color = look.back },
		{ name = "Belly", pos = Vector3.new(0, -1.1, -0.4), size = Vector3.new(1.7, 0.2, 5.2), color = look.belly },
		{ name = "Head", pos = Vector3.new(0, 0.1, -3.7), size = Vector3.new(1.6, 1.7, 1.6), color = look.side },
		{ name = "Snout", pos = Vector3.new(0, 0.3, -4.8), size = Vector3.new(1.1, 1.0, 0.8), color = look.back },
		{ name = "Mouth", pos = Vector3.new(0, -0.55, -4.2), size = Vector3.new(1.2, 0.2, 0.9), color = Color3.fromRGB(110, 40, 40) },
		{ name = "Stalk", pos = Vector3.new(0, 0.2, 3.7), size = Vector3.new(0.9, 1.0, 1.6), color = look.side },
		{ name = "TailUpper", pos = Vector3.new(0, 1.4, 4.7), size = Vector3.new(0.25, 3.0, 1.0), color = look.fin, rot = Vector3.new(40, 0, 0) },
		{ name = "TailLower", pos = Vector3.new(0, -0.6, 4.5), size = Vector3.new(0.25, 1.6, 0.8), color = look.fin, rot = Vector3.new(-40, 0, 0) },
		{ name = "Dorsal", pos = Vector3.new(0, 2.0, -0.3), size = Vector3.new(0.25, 2.0, 1.6), color = look.back, rot = Vector3.new(30, 0, 0) },
	}
	eyes(boxes, look, 0.82, 0.45, -3.9, 0.35)
	VoxelModel.mirror(boxes, { name = "Pectoral", pos = Vector3.new(1.6, -0.8, -1.8), size = Vector3.new(1.8, 0.2, 1.1), color = look.fin, rot = Vector3.new(0, -20, -20) })
	for i = 0, 2 do
		VoxelModel.mirror(boxes, { name = "Gill", pos = Vector3.new(1.02, 0, -2.6 + i * 0.35), size = Vector3.new(0.05, 1.0, 0.1), color = look.back })
	end
	pattern(boxes, look, 1.0, 2.2, -2.5, 2.5)
	return { boxes = boxes, length = 11 }
end

-- Raie : grandes ailes plates et longue queue fine.
Archetypes.Ray = function(look)
	local boxes: { Box } = {
		{ name = "Body", pos = Vector3.zero, size = Vector3.new(2.2, 0.7, 3.2), color = look.back },
		{ name = "Belly", pos = Vector3.new(0, -0.38, 0), size = Vector3.new(2.0, 0.08, 3.0), color = look.belly },
		{ name = "Tail", pos = Vector3.new(0, 0, 4.0), size = Vector3.new(0.2, 0.2, 5.0), color = look.fin },
	}
	VoxelModel.mirror(boxes, { name = "Wing", pos = Vector3.new(2.2, 0, 0.2), size = Vector3.new(2.6, 0.35, 2.4), color = look.side, rot = Vector3.new(0, -35, 6) })
	VoxelModel.mirror(boxes, { name = "WingTip", pos = Vector3.new(3.6, 0.1, 0.9), size = Vector3.new(1.4, 0.25, 1.2), color = look.side, rot = Vector3.new(0, -35, 12) })
	VoxelModel.mirror(boxes, { name = "Eye", pos = Vector3.new(0.6, 0.42, -1.0), size = Vector3.new(0.3, 0.2, 0.3), color = if look.glow then (look.accent or WHITE) else BLACK, glow = look.glow })
	if look.pattern == "Spots" then
		for i = 0, 3 do
			VoxelModel.mirror(boxes, { name = "Spot", pos = Vector3.new(1.4 + (i % 2) * 1.0, 0.2, -0.4 + math.floor(i / 2) * 1.0), size = Vector3.new(0.35, 0.3, 0.35), color = look.accent or look.belly, glow = look.glow })
		end
	end
	return { boxes = boxes, length = 9 }
end

-- Méduse : dôme translucide et filaments.
Archetypes.Jelly = function(look)
	local boxes: { Box } = {
		{ name = "Dome", pos = Vector3.zero, size = Vector3.new(3, 1.4, 3), color = look.side, material = Enum.Material.Glass, transparency = 0.35 },
		{ name = "Top", pos = Vector3.new(0, 0.9, 0), size = Vector3.new(2, 0.5, 2), color = look.back, material = Enum.Material.Glass, transparency = 0.35 },
		{ name = "Core", pos = Vector3.new(0, 0.2, 0), size = Vector3.new(1, 0.6, 1), color = look.accent or look.fin, glow = true },
	}
	for i = 0, 7 do
		local a = i * math.pi / 4
		local len = 2 + (i % 3) * 0.8
		table.insert(boxes, { name = "Tentacle", pos = Vector3.new(math.cos(a) * 1.1, -0.7 - len / 2, math.sin(a) * 1.1), size = Vector3.new(0.12, len, 0.12), color = look.fin, transparency = 0.2 })
	end
	return { boxes = boxes, length = 5 }
end

-- Crabe, homard : carapace, pinces, pattes.
Archetypes.Crab = function(look)
	local boxes: { Box } = {
		{ name = "Body", pos = Vector3.zero, size = Vector3.new(3, 1, 2.2), color = look.side },
		{ name = "Top", pos = Vector3.new(0, 0.6, 0.1), size = Vector3.new(2.4, 0.3, 1.8), color = look.back },
	}
	VoxelModel.mirror(boxes, { name = "Eye", pos = Vector3.new(0.5, 1.0, -1.0), size = Vector3.new(0.25, 0.6, 0.25), color = BLACK })
	VoxelModel.mirror(boxes, { name = "Arm", pos = Vector3.new(1.7, 0.1, -1.4), size = Vector3.new(0.35, 0.35, 1.2), color = look.side, rot = Vector3.new(0, -30, 0) })
	VoxelModel.mirror(boxes, { name = "Claw", pos = Vector3.new(2.1, 0.2, -2.2), size = Vector3.new(0.9, 0.6, 0.9), color = look.back })
	for i = -1, 1 do
		VoxelModel.mirror(boxes, { name = "Leg", pos = Vector3.new(1.8, -0.4, i * 0.6), size = Vector3.new(1.0, 0.2, 0.2), color = look.fin, rot = Vector3.new(0, 0, -30) })
	end
	return { boxes = boxes, length = 5 }
end

-- Pieuvre : tête ronde et huit bras en étoile.
Archetypes.Octopus = function(look)
	local boxes: { Box } = {
		{ name = "Head", pos = Vector3.new(0, 1.2, 0.3), size = Vector3.new(2.2, 2.4, 2.4), color = look.side },
		{ name = "Base", pos = Vector3.new(0, -0.2, 0), size = Vector3.new(2.4, 0.8, 2.4), color = look.back },
	}
	VoxelModel.mirror(boxes, { name = "Eye", pos = Vector3.new(0.6, 0.6, -1.21), size = Vector3.new(0.5, 0.5, 0.06), color = look.accent or Color3.fromRGB(255, 230, 120), glow = true })
	for i = 0, 7 do
		local a = i * math.pi / 4
		table.insert(boxes, { name = "Tentacle", pos = Vector3.new(math.cos(a) * 1.6, -0.7, math.sin(a) * 1.6), size = Vector3.new(0.4, 0.3, 1.8), color = look.fin, rot = Vector3.new(0, -math.deg(a) + 90, 0) })
	end
	if look.pattern == "Spots" then
		for i = 0, 3 do
			VoxelModel.mirror(boxes, { name = "Spot", pos = Vector3.new(1.11, 1.2 + (i % 2) * 0.7, -0.3 + math.floor(i / 2) * 1.0), size = Vector3.new(0.05, 0.35, 0.35), color = look.accent or look.belly, glow = look.glow })
		end
	end
	return { boxes = boxes, length = 4.5 }
end

-- Calmar : manteau allongé, nageoires en pointe, bras vers l'avant.
Archetypes.Squid = function(look)
	local boxes: { Box } = {
		{ name = "Mantle", pos = Vector3.new(0, 0, 1), size = Vector3.new(1.6, 1.6, 4.4), color = look.side },
		{ name = "Tip", pos = Vector3.new(0, 0, 3.6), size = Vector3.new(1.0, 1.0, 1.0), color = look.back },
		{ name = "Head", pos = Vector3.new(0, 0, -1.6), size = Vector3.new(1.3, 1.3, 1.0), color = look.side },
	}
	VoxelModel.mirror(boxes, { name = "Fin", pos = Vector3.new(1.1, 0, 3.0), size = Vector3.new(1.0, 0.15, 1.6), color = look.fin, rot = Vector3.new(0, 30, 0) })
	eyes(boxes, look, 0.67, 0.2, -1.6, 0.5)
	for i = 0, 7 do
		local a = i * math.pi / 4
		table.insert(boxes, { name = "Arm", pos = Vector3.new(math.cos(a) * 0.4, math.sin(a) * 0.4, -3.0), size = Vector3.new(0.18, 0.18, 2.0 + (i % 2) * 0.8), color = look.fin })
	end
	pattern(boxes, look, 0.8, 1.6, -1, 3)
	return { boxes = boxes, length = 8 }
end

-- Coquillage, huître : deux valves entrouvertes et une perle.
Archetypes.Shell = function(look)
	return {
		boxes = {
			{ name = "Bottom", pos = Vector3.zero, size = Vector3.new(2.6, 0.5, 2.4), color = look.side },
			{ name = "Lid", pos = Vector3.new(0, 0.7, 0.4), size = Vector3.new(2.6, 0.45, 2.4), color = look.back, rot = Vector3.new(-25, 0, 0) },
			{ name = "Inside", pos = Vector3.new(0, 0.28, 0), size = Vector3.new(2.2, 0.1, 2.0), color = look.belly },
			{ name = "Pearl", pos = Vector3.new(0, 0.55, -0.2), size = Vector3.new(0.6, 0.6, 0.6), color = look.accent or WHITE, shape = Enum.PartType.Ball, glow = look.glow },
		},
		length = 2.8,
	}
end

-- Objets repêchés.
Archetypes.Boot = function(look)
	return {
		boxes = {
			{ name = "Leg", pos = Vector3.new(0, 1, 0.5), size = Vector3.new(1.2, 2.4, 1.2), color = look.side, material = Enum.Material.Leather },
			{ name = "Foot", pos = Vector3.new(0, -0.2, -0.4), size = Vector3.new(1.2, 0.9, 2.6), color = look.side, material = Enum.Material.Leather },
			{ name = "Sole", pos = Vector3.new(0, -0.75, -0.4), size = Vector3.new(1.3, 0.2, 2.7), color = look.back },
			{ name = "Weed", pos = Vector3.new(0.4, 2.4, 0.6), size = Vector3.new(0.15, 1.0, 0.15), color = look.fin, rot = Vector3.new(0, 0, 20) },
		},
		length = 3,
	}
end

Archetypes.Bottle = function(look)
	return {
		boxes = {
			{ name = "Glass", pos = Vector3.zero, size = Vector3.new(1, 1, 2.4), color = look.side, material = Enum.Material.Glass, transparency = 0.35 },
			{ name = "Neck", pos = Vector3.new(0, 0, -1.6), size = Vector3.new(0.45, 0.45, 0.9), color = look.side, material = Enum.Material.Glass, transparency = 0.35 },
			{ name = "Cork", pos = Vector3.new(0, 0, -2.15), size = Vector3.new(0.4, 0.4, 0.3), color = look.back },
			{ name = "Letter", pos = Vector3.zero, size = Vector3.new(0.6, 0.6, 1.6), color = look.belly },
		},
		length = 3,
	}
end

Archetypes.Chest = function(look)
	local gold = look.accent or Color3.fromRGB(255, 200, 60)
	return {
		boxes = {
			{ name = "Box", pos = Vector3.zero, size = Vector3.new(3, 1.6, 2), color = look.side, material = Enum.Material.WoodPlanks },
			{ name = "Lid", pos = Vector3.new(0, 1.15, 0.2), size = Vector3.new(3, 0.7, 2), color = look.side, material = Enum.Material.WoodPlanks, rot = Vector3.new(-15, 0, 0) },
			{ name = "BandL", pos = Vector3.new(-1.1, 0.3, 0), size = Vector3.new(0.25, 2.3, 2.1), color = look.back, material = Enum.Material.CorrodedMetal },
			{ name = "BandR", pos = Vector3.new(1.1, 0.3, 0), size = Vector3.new(0.25, 2.3, 2.1), color = look.back, material = Enum.Material.CorrodedMetal },
			{ name = "Gold", pos = Vector3.new(0, 0.85, 0), size = Vector3.new(2.6, 0.3, 1.7), color = gold, glow = true },
			{ name = "Lock", pos = Vector3.new(0, 0.6, -1.05), size = Vector3.new(0.5, 0.6, 0.15), color = gold, material = Enum.Material.Metal },
		},
		length = 3.5,
	}
end

return Archetypes
