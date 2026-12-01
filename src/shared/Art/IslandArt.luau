--!strict
-- Décor de la grande île en low-poly coloré, qui complète Art/LowPoly (même palette, mêmes conventions :
-- éléments posés AU SOL, face avant vers -Z du CFrame, pièces ancrées, pas de Ball ni d'union).
-- Contenu : restaurant de terrain, grand hall, palmier, arbres et buissons « légers » (peu de pièces),
-- lanterne sans lumière, et le décor du fond du lac (épave, coffre, algues, corail, cristal, ruines).
-- Ces chiffres sont des tailles d'art (pas de gameplay). Coût indiqué en pièces pour chaque élément.

local LowPoly = require(script.Parent.LowPoly)
local ModelKit = require(script.Parent.ModelKit)

local P = LowPoly.Palette
local SMOOTH = Enum.Material.SmoothPlastic

local IslandArt = {}

local ROOF = Color3.fromRGB(72, 52, 60) -- toits sombres
local ROOF_RIDGE = Color3.fromRGB(48, 34, 42)
local WALL = Color3.fromRGB(184, 126, 76) -- bois chaleureux
local CREAM = Color3.fromRGB(238, 218, 176)
local PAPER = Color3.fromRGB(255, 172, 78) -- lanternes de papier
local GOLD = Color3.fromRGB(255, 205, 70)

local function model(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

-- Bloc posé avec un CFrame (centre). `small` : ne projette pas d'ombre (décor fin).
local function block(parent: Instance, name: string, cf: CFrame, size: Vector3, color: Color3, material: Enum.Material?, solid: boolean?, small: boolean?): BasePart
	return LowPoly.part(parent, { Name = name, CFrame = cf, Size = size, Color = color, Material = material or SMOOTH, CanCollide = solid == true, CastShadow = small ~= true })
end

local function wedge(parent: Instance, name: string, cf: CFrame, size: Vector3, color: Color3, material: Enum.Material?): BasePart
	return LowPoly.part(parent, { Name = name, CFrame = cf, Size = size, Color = color, Material = material or SMOOTH, CanCollide = false }, "WedgePart")
end

-- Cylindre debout de centre `center`.
local function column(parent: Instance, name: string, center: Vector3, height: number, diameter: number, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	return LowPoly.part(parent, {
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(height, diameter, diameter),
		CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = material or SMOOTH,
		CanCollide = solid == true,
	})
end

-- Poutre entre deux points.
local function beam(parent: Instance, name: string, a: Vector3, b: Vector3, thickness: number, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	local length = (b - a).Magnitude
	return block(parent, name, CFrame.lookAt((a + b) / 2, b), Vector3.new(thickness, thickness, length), color, material, solid)
end

-- Panneau avec un texte sur sa face avant (-Z).
local function signText(sign: BasePart, text: string, color: Color3)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.Parent = sign
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Parent = gui
end

-- Les deux versants d'un toit à deux pentes dont le faîte court le long de X (voir LowPoly.house : le haut d'une cale est
-- vers +Z, les deux cales se rejoignent au faîte). `y` = centre de la hauteur du toit, `rd` = demi-profondeur couverte.
local function gableX(parent: Instance, cf: CFrame, y: number, width: number, rise: number, rd: number, color: Color3, ridgeColor: Color3)
	wedge(parent, "Roof", cf * CFrame.new(0, y, -rd / 2), Vector3.new(width, rise, rd), color)
	wedge(parent, "Roof", cf * CFrame.new(0, y, rd / 2) * CFrame.Angles(0, math.pi, 0), Vector3.new(width, rise, rd), color)
	block(parent, "Ridge", cf * CFrame.new(0, y + rise / 2 + 0.15, 0), Vector3.new(width + 0.2, 0.5, 0.9), ridgeColor, nil, false, true)
end

-- Même chose avec le faîte le long de Z (cales tournées d'un quart de tour).
local function gableZ(parent: Instance, cf: CFrame, y: number, span: number, rise: number, rd: number, color: Color3, ridgeColor: Color3)
	wedge(parent, "Roof", cf * CFrame.new(-rd / 2, y, 0) * CFrame.Angles(0, math.pi / 2, 0), Vector3.new(span, rise, rd), color)
	wedge(parent, "Roof", cf * CFrame.new(rd / 2, y, 0) * CFrame.Angles(0, -math.pi / 2, 0), Vector3.new(span, rise, rd), color)
	block(parent, "Ridge", cf * CFrame.new(0, y + rise / 2 + 0.15, 0), Vector3.new(0.9, 0.5, span + 0.2), ridgeColor, nil, false, true)
end

-- Lanterne sur poteau, lampe en néon SANS lumière (3 pièces) : l'île en compte beaucoup, les vraies lumières coûtent cher.
function IslandArt.lantern(parent: Instance, base: Vector3, color: Color3?): Model
	local kitLantern = ModelKit.spawn(parent, "Lantern", CFrame.new(base) * CFrame.Angles(0, math.floor(base.X * 7 + base.Z * 3) % 4 * math.pi / 2, 0), 0.9, { name = "Lantern", castShadow = false })
	if kitLantern then
		return kitLantern
	end
	local m = model(parent, "Lantern")
	block(m, "Pole", CFrame.new(base + Vector3.new(0, 2, 0)), Vector3.new(0.35, 4, 0.35), P.woodDark, Enum.Material.Wood, false, true)
	block(m, "Lamp", CFrame.new(base + Vector3.new(0, 4.5, 0)), Vector3.new(0.9, 1, 0.9), color or P.warmLight, Enum.Material.Neon, false, true)
	block(m, "Cap", CFrame.new(base + Vector3.new(0, 5.15, 0)), Vector3.new(1.3, 0.3, 1.3), Color3.fromRGB(52, 48, 60), nil, false, true)
	return m
end

-- Restaurant de terrain (29 pièces, 1 lumière) : socle de pierre, murs de bois chaleureux, toit sombre à deux pentes,
-- porche avec lanternes de papier, rideau d'entrée de la couleur `accent`, fenêtres allumées, enseigne « SUSHI ».
-- `cf` = centre au sol, porte vers -Z. Empreinte w x d, plus le porche et la terrasse (environ 9 de plus devant).
function IslandArt.restaurant(parent: Instance, cf: CFrame, w: number, d: number, accent: Color3): Model
	local m = model(parent, "Restaurant")
	local h = 6.2
	local wallTop = 0.8 + h
	-- Version modèle 3D (restaurant standard 24 x 18) : le visuel vient du kit, le rideau prend la couleur `accent` ;
	-- les collisions restent en code (blocs invisibles). Sinon : version en blocs ci-dessous.
	local useKit = w == 24 and d == 18 and ModelKit.has("RestaurantShell")
	if useKit then
		ModelKit.spawn(m, "RestaurantShell", cf, 1, { name = "Visual", tint = accent })
		local function solid(name: string, offset: CFrame, size: Vector3)
			local p = block(m, name, cf * offset, size, WALL, nil, true, true)
			p.Transparency = 1
			p.CanQuery = false
		end
		solid("Foundation", CFrame.new(0, 0.4, 0), Vector3.new(w + 1, 0.8, d + 1))
		solid("Walls", CFrame.new(0, 0.8 + h / 2, 0), Vector3.new(w, h, d))
	else
		block(m, "Foundation", cf * CFrame.new(0, 0.4, 0), Vector3.new(w + 1, 0.8, d + 1), P.stone, Enum.Material.Cobblestone, true)
		block(m, "Walls", cf * CFrame.new(0, 0.8 + h / 2, 0), Vector3.new(w, h, d), WALL, Enum.Material.WoodPlanks, true)
		for _, x in { -w / 2, w / 2 } do
			for _, z in { -d / 2, d / 2 } do
				block(m, "Beam", cf * CFrame.new(x, 0.8 + h / 2, z), Vector3.new(0.8, h, 0.8), P.woodDark, Enum.Material.Wood, false, true)
			end
		end
		-- Toit sombre qui déborde, cheminée de pierre.
		local rise, rd = 4.5, d / 2 + 1.6
		gableX(m, cf, wallTop + rise / 2, w + 3, rise, rd, ROOF, ROOF_RIDGE)
		block(m, "Chimney", cf * CFrame.new(w / 4, wallTop + 3.2, d / 4), Vector3.new(1.8, 4.5, 1.8), P.stone, Enum.Material.Cobblestone, false, true)
		block(m, "ChimneyCap", cf * CFrame.new(w / 4, wallTop + 5.6, d / 4), Vector3.new(2.3, 0.4, 2.3), Color3.fromRGB(96, 90, 94), nil, false, true)
		-- Porte, cadre et rideau d'entrée.
		block(m, "DoorFrame", cf * CFrame.new(0, 0.8 + 2.1, -d / 2 - 0.05), Vector3.new(3.4, 4.2, 0.2), P.woodDark, Enum.Material.Wood, false, true)
		block(m, "Door", cf * CFrame.new(0, 0.8 + 1.8, -d / 2 - 0.2), Vector3.new(2.4, 3.6, 0.2), P.wood, Enum.Material.WoodPlanks, false, true)
		block(m, "Noren", cf * CFrame.new(0, 0.8 + 3.5, -d / 2 - 0.4), Vector3.new(3, 1.3, 0.12), accent, Enum.Material.Fabric, false, true)
		-- Fenêtres allumées : deux en façade, une sur chaque côté.
		for _, x in { -7, 7 } do
			block(m, "WindowFrame", cf * CFrame.new(x, 0.8 + 3.2, -d / 2 - 0.05), Vector3.new(3.6, 2.8, 0.1), P.woodDark, nil, false, true)
			block(m, "Window", cf * CFrame.new(x, 0.8 + 3.2, -d / 2 - 0.12), Vector3.new(3, 2.2, 0.1), P.warmLight, Enum.Material.Neon, false, true)
		end
		for _, side in { -1, 1 } do
			block(m, "SideWindow", cf * CFrame.new(side * (w / 2 + 0.08), 0.8 + 3.2, 0), Vector3.new(0.12, 2.2, 3), P.warmLight, Enum.Material.Neon, false, true)
		end
	end
	-- Terrasse, marche et porche (deux poteaux, petit auvent, deux lanternes de papier).
	block(m, "Terrace", cf * CFrame.new(0, 0.25, -d / 2 - 4.5), Vector3.new(16, 0.5, 8), P.woodLight, Enum.Material.WoodPlanks, true)
	block(m, "Step", cf * CFrame.new(0, 0.15, -d / 2 - 9), Vector3.new(4, 0.3, 1.2), P.wood, Enum.Material.WoodPlanks, true)
	for _, x in { -5.5, 5.5 } do
		if not useKit then
			block(m, "PorchPost", cf * CFrame.new(x, 0.5 + 2.1, -d / 2 - 3.4), Vector3.new(0.4, 4.2, 0.4), P.woodDark, Enum.Material.Wood, false, true)
		end
		block(m, "PaperLantern", cf * CFrame.new(x * 0.62, 0.5 + 3.3, -d / 2 - 3.4), Vector3.new(0.9, 1.1, 0.9), PAPER, Enum.Material.Neon, false, true)
	end
	if not useKit then
		wedge(m, "PorchRoof", cf * CFrame.new(0, 5.05, -d / 2 - 2.2), Vector3.new(13, 1.3, 4.6), ROOF)
	end
	-- Enseigne sur le mur, au-dessus de l'auvent.
	local sign = block(m, "Sign", cf * CFrame.new(0, 0.8 + 5.6, -d / 2 - 0.2), Vector3.new(6.4, 1.2, 0.3), Color3.fromRGB(248, 242, 226), Enum.Material.WoodPlanks, false, true)
	signText(sign, "SUSHI", P.roofBlueDark)
	-- Une table et deux tabourets sur la terrasse (le décor de service viendra du système de restaurant).
	block(m, "Table", cf * CFrame.new(-5, 1.35, -d / 2 - 6), Vector3.new(2.2, 0.25, 2.2), CREAM, Enum.Material.Wood, false, true)
	block(m, "TableLeg", cf * CFrame.new(-5, 0.9, -d / 2 - 6), Vector3.new(0.4, 0.8, 0.4), P.woodDark, Enum.Material.Wood, false, true)
	for _, dx in { -1.7, 1.7 } do
		block(m, "Stool", cf * CFrame.new(-5 + dx, 0.85, -d / 2 - 6), Vector3.new(1, 0.7, 1), accent, Enum.Material.Wood, false, true)
	end
	-- Seule vraie lumière du terrain : un halo chaud devant la façade, sans ombres.
	local lamp = block(m, "InteriorLight", cf * CFrame.new(0, 4.5, -d / 2 - 2), Vector3.one, P.warmLight, nil, false, true)
	lamp.Transparency = 1
	lamp.CanQuery = false
	local glow = Instance.new("PointLight")
	glow.Color = P.warmLight
	glow.Range = 26
	glow.Brightness = 1.3
	glow.Shadows = false
	glow.Parent = lamp
	return m
end

-- Grand hall de bois (environ 50 pièces, 2 lumières, 1 émetteur de fumée) : deux étages, toits sombres croisés, porche à colonnes,
-- lanternes de papier, bannières. `cf` = centre au sol, porte vers -Z. Empreinte 30 x 22 (porche : 6 de plus devant).
function IslandArt.hall(parent: Instance, cf: CFrame, signLabel: string): Model
	local m = model(parent, "Hall")
	local w, d, h = 30, 22, 6.5
	local base = 1.2
	local top = base + h
	block(m, "Foundation", cf * CFrame.new(0, base / 2, 0), Vector3.new(w + 1.6, base, d + 1.6), P.stone, Enum.Material.Cobblestone, true)
	block(m, "Walls", cf * CFrame.new(0, base + h / 2, 0), Vector3.new(w, h, d), WALL, Enum.Material.WoodPlanks, true)
	for _, x in { -w / 2, w / 2 } do
		for _, z in { -d / 2, d / 2 } do
			block(m, "Beam", cf * CFrame.new(x, base + h / 2, z), Vector3.new(1, h, 1), P.woodDark, Enum.Material.Wood, false, true)
		end
	end
	-- Étage central (tour) avec son toit croisé, par-dessus le grand toit.
	local rise = 4
	gableX(m, cf, top + rise / 2, w + 3.4, rise, d / 2 + 1.8, ROOF, ROOF_RIDGE)
	local tw, td, th = 14, 12, 8
	block(m, "Tower", cf * CFrame.new(0, top + th / 2 - 0.3, 0), Vector3.new(tw, th, td), CREAM, Enum.Material.WoodPlanks, true)
	for _, x in { -tw / 2, tw / 2 } do
		for _, z in { -td / 2, td / 2 } do
			block(m, "TowerBeam", cf * CFrame.new(x, top + th / 2 - 0.3, z), Vector3.new(0.7, th, 0.7), P.woodDark, Enum.Material.Wood, false, true)
		end
	end
	local towerTop = top + th - 0.3
	gableZ(m, cf, towerTop + 1.8, td + 2.8, 3.6, tw / 2 + 1.2, ROOF, ROOF_RIDGE)
	-- Cheminée et fumée.
	block(m, "Chimney", cf * CFrame.new(-10, top + 3.6, 5), Vector3.new(2.2, 6, 2.2), P.stone, Enum.Material.Cobblestone, false, true)
	local cap = block(m, "ChimneyCap", cf * CFrame.new(-10, top + 6.7, 5), Vector3.new(2.8, 0.5, 2.8), Color3.fromRGB(96, 90, 94), nil, false, true)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Color = ColorSequence.new(Color3.fromRGB(235, 235, 240))
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 3.6) })
	smoke.Lifetime = NumberRange.new(3, 4.5)
	smoke.Speed = NumberRange.new(2, 3)
	smoke.Rate = 3
	smoke.SpreadAngle = Vector2.new(12, 12)
	smoke.Acceleration = Vector3.new(1, 0, 0)
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.Parent = cap
	-- Porche : plancher, deux marches, six colonnes, auvent en pente.
	block(m, "PorchDeck", cf * CFrame.new(0, base + 0.15, -d / 2 - 3.3), Vector3.new(w + 2, 0.3, 5.6), P.woodLight, Enum.Material.WoodPlanks, true)
	block(m, "Step", cf * CFrame.new(0, 0.3, -d / 2 - 6.5), Vector3.new(12, 0.6, 2), P.wood, Enum.Material.WoodPlanks, true)
	block(m, "Step", cf * CFrame.new(0, 0.9, -d / 2 - 5.1), Vector3.new(12, 1.2, 1.6), P.wood, Enum.Material.WoodPlanks, true)
	for i = 0, 5 do
		block(m, "Column", cf * CFrame.new(-12 + i * 4.8, base + 3.1, -d / 2 - 5.6), Vector3.new(0.9, 6.2, 0.9), P.woodDark, Enum.Material.Wood, true, true)
	end
	wedge(m, "PorchRoof", cf * CFrame.new(0, base + 6.9, -d / 2 - 2.9), Vector3.new(w + 3, 2.2, 6.4), ROOF)
	-- Grande porte à deux vantaux sous un linteau, et fenêtres allumées.
	block(m, "DoorFrame", cf * CFrame.new(0, base + 2.5, -d / 2 - 0.05), Vector3.new(6.2, 5, 0.2), P.woodDark, Enum.Material.Wood, false, true)
	block(m, "Door", cf * CFrame.new(0, base + 2.2, -d / 2 - 0.2), Vector3.new(5, 4.4, 0.2), P.wood, Enum.Material.WoodPlanks, false, true)
	block(m, "Lintel", cf * CFrame.new(0, base + 5.2, -d / 2 - 0.3), Vector3.new(7, 0.7, 0.4), P.woodDark, Enum.Material.Wood, false, true)
	for _, x in { -12.5, -8, 8, 12.5 } do
		block(m, "Window", cf * CFrame.new(x, base + 3.4, -d / 2 - 0.12), Vector3.new(2.6, 2.4, 0.12), P.warmLight, Enum.Material.Neon, false, true)
	end
	for _, x in { -3.2, 3.2 } do
		block(m, "TowerWindow", cf * CFrame.new(x, top + 3.2, -td / 2 - 0.08), Vector3.new(2.4, 2.6, 0.12), P.warmLight, Enum.Material.Neon, false, true)
	end
	-- Enseigne et bannières sur la façade de la tour.
	local sign = block(m, "Sign", cf * CFrame.new(0, top + 6.4, -td / 2 - 0.3), Vector3.new(9, 1.6, 0.4), Color3.fromRGB(248, 242, 226), Enum.Material.WoodPlanks, false, true)
	signText(sign, signLabel, P.roofBlueDark)
	for i, x in { -5.4, 5.4 } do
		block(m, "Banner", cf * CFrame.new(x, top + 3.4, -td / 2 - 0.35), Vector3.new(1.4, 4.4, 0.1), if i == 1 then P.roofBlue else Color3.fromRGB(214, 70, 60), Enum.Material.Fabric, false, true)
	end
	-- Lanternes de papier le long de l'auvent (deux avec une vraie lumière, sans ombres) et lampadaires aux marches.
	for i = 0, 5 do
		local lamp = block(m, "PaperLantern", cf * CFrame.new(-12 + i * 4.8, base + 5.2, -d / 2 - 5.6), Vector3.new(0.9, 1.1, 0.9), PAPER, Enum.Material.Neon, false, true)
		if i == 1 or i == 4 then
			local light = Instance.new("PointLight")
			light.Color = PAPER
			light.Range = 22
			light.Brightness = 1
			light.Shadows = false
			light.Parent = lamp
		end
	end
	for _, x in { -9, 9 } do
		IslandArt.lantern(m, (cf * CFrame.new(x, 0, -d / 2 - 8.2)).Position)
	end
	return m
end

-- Palmier (7 pièces) : tronc en deux segments penchés vers `yaw` (radians), cinq palmes qui retombent, une touffe au sommet.
function IslandArt.palm(parent: Instance, base: Vector3, height: number, yaw: number, seed: number): Model
	-- Modèle 3D : le palmier du kit penche vers +X et mesure 9 studs.
	local kitPalm = ModelKit.spawn(parent, "TreePalm", CFrame.new(base) * CFrame.Angles(0, -yaw, 0), height / 9, {
		name = "Palm",
		colliders = { { size = Vector3.new(1.1, height * 0.5, 1.1), y = height * 0.25 } },
	})
	if kitPalm then
		return kitPalm
	end
	local m = model(parent, "Palm")
	local rng = Random.new(seed)
	local lean = Vector3.new(math.cos(yaw), 0, math.sin(yaw)) * (height * 0.2)
	local mid = base + lean * 0.3 + Vector3.new(0, height * 0.5, 0)
	local tip = base + lean + Vector3.new(0, height, 0)
	beam(m, "Trunk", base - Vector3.new(0, 0.3, 0), mid, 1.1, P.woodLight, Enum.Material.Wood, true)
	beam(m, "Trunk", mid, tip, 0.8, P.wood, Enum.Material.Wood, false)
	for i = 0, 4 do
		local a = yaw + i * (math.pi * 2 / 5) + rng:NextNumber(-0.2, 0.2)
		local frond = CFrame.new(tip) * CFrame.Angles(0, a, 0) * CFrame.Angles(math.rad(rng:NextNumber(-34, -18)), 0, 0) * CFrame.new(0, 0, -3)
		block(m, "Frond", frond, Vector3.new(2, 0.25, 6.2), if i % 2 == 0 then P.leaf[3] else P.leaf[1], nil, false, true)
	end
	block(m, "Crown", CFrame.new(tip + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, yaw, 0), Vector3.new(1.6, 1.2, 1.6), P.leaf[2], nil, false, true)
	return m
end

-- Arbre : "Round" et "Pine" viennent de LowPoly.tree ; "RoundLite" (5 pièces : tronc, trois cubes décalés, une touffe claire au sommet)
-- et "PineLite" (4 pièces : tronc, trois étages) servent au gros de la forêt.
function IslandArt.tree(parent: Instance, base: Vector3, kind: string, scale: number, color: Color3?): Model
	if kind == "Round" or kind == "Pine" then
		return LowPoly.tree(parent, base, kind, scale, color)
	end
	local s = scale
	local rng = Random.new(math.floor(base.X * 29 + base.Z * 13))
	local kitTree = ModelKit.spawn(parent, if kind == "PineLite" then "TreePine" else "TreeRound", CFrame.new(base) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), s, {
		name = "Tree",
		tint = color or P.leaf[rng:NextInteger(1, #P.leaf)],
		colliders = { { size = Vector3.new(1 * s, 3.6 * s, 1 * s), y = 1.8 * s } },
	})
	if kitTree then
		return kitTree
	end
	local m = model(parent, "Tree")
	if kind == "PineLite" then
		block(m, "Trunk", CFrame.new(base + Vector3.new(0, 1.1 * s, 0)), Vector3.new(0.9 * s, 2.2 * s, 0.9 * s), P.woodDark, Enum.Material.Wood, true, true)
		column(m, "Tier", base + Vector3.new(0, 3 * s, 0), 2.4 * s, 7 * s, P.pine[1], nil, false)
		column(m, "Tier", base + Vector3.new(0, 5 * s, 0), 2.4 * s, 5 * s, P.pine[2], nil, false)
		column(m, "Tier", base + Vector3.new(0, 7 * s, 0), 2.2 * s, 2.8 * s, P.pine[3], nil, false)
		return m
	end
	local leaf = color or P.leaf[rng:NextInteger(1, #P.leaf)]
	block(m, "Trunk", CFrame.new(base + Vector3.new(0, 1.8 * s, 0)), Vector3.new(1 * s, 3.6 * s, 1 * s), P.woodDark, Enum.Material.Wood, true, true)
	local function tilt(): CFrame
		return CFrame.Angles(rng:NextNumber(-0.35, 0.35), rng:NextNumber(0, math.pi), rng:NextNumber(-0.35, 0.35))
	end
	block(m, "Canopy", CFrame.new(base + Vector3.new(0, 5.2 * s, 0)) * tilt(), Vector3.one * 5.2 * s, leaf:Lerp(Color3.new(0, 0, 0), 0.08), nil, false)
	block(m, "Canopy", CFrame.new(base + Vector3.new(1.9 * s, 6.6 * s, 0.7 * s)) * tilt(), Vector3.one * 3.8 * s, leaf, nil, false)
	block(m, "Canopy", CFrame.new(base + Vector3.new(-1.6 * s, 6.2 * s, -0.8 * s)) * tilt(), Vector3.one * 3.6 * s, leaf, nil, false)
	block(m, "Canopy", CFrame.new(base + Vector3.new(0.3 * s, 8.4 * s, 0.1 * s)) * tilt(), Vector3.one * 3 * s, leaf:Lerp(Color3.new(1, 1, 1), 0.16), nil, false)
	return m
end

-- Buisson léger (2 pièces) : une touffe et une fleur.
function IslandArt.bush(parent: Instance, base: Vector3, scale: number, seed: number): Model
	local rng = Random.new(seed)
	local s = scale
	local green = P.leaf[rng:NextInteger(1, #P.leaf)]
	local kitBush = ModelKit.spawn(parent, "Bush", CFrame.new(base) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), s * 1.1, { name = "Bush", tint = green, castShadow = false })
	if kitBush then
		return kitBush
	end
	local m = model(parent, "Bush")
	block(m, "Leaves", CFrame.new(base + Vector3.new(0, 0.9 * s, 0)) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, math.pi), rng:NextNumber(-0.3, 0.3)), Vector3.new(2.8, 2.2, 2.8) * s, green, nil, false, true)
	block(m, "Flower", CFrame.new(base + Vector3.new(rng:NextNumber(-0.6, 0.6) * s, 2.1 * s, rng:NextNumber(-0.6, 0.6) * s)), Vector3.one * 0.8 * s, P.flowers[rng:NextInteger(1, #P.flowers)], nil, false, true)
	return m
end

-- Décor du fond du lac. Pièces toutes opaques (Transparency 0), couleurs SATUREES et plus sombres que le sable du fond
-- (l'eau par-dessus les éclaircit et les rend laiteuses) : on lit un objet, pas un cube pâle. Pièces grosses.

-- Épave de bateau (8 pièces), proue vers -Z du CFrame. `scale` : 1 = environ 6 x 13 studs.
function IslandArt.wreck(parent: Instance, cf: CFrame, scale: number): Model
	local m = model(parent, "Wreck")
	local s = scale
	local dark = Color3.fromRGB(110, 44, 18)
	local plank = Color3.fromRGB(160, 76, 24)
	block(m, "Keel", cf * CFrame.new(0, 1.2 * s, 0), Vector3.new(5 * s, 2.4 * s, 11 * s), dark, Enum.Material.WoodPlanks, false, true)
	wedge(m, "Bow", cf * CFrame.new(0, 1.2 * s, -7 * s) * CFrame.Angles(0, math.pi, 0), Vector3.new(5 * s, 2.4 * s, 3.4 * s), dark)
	for _, side in { -1, 1 } do
		block(m, "Side", cf * CFrame.new(side * 2.7 * s, 2.3 * s, 0.5 * s) * CFrame.Angles(0, 0, side * -0.3), Vector3.new(0.5 * s, 2.4 * s, 9 * s), plank, Enum.Material.WoodPlanks, false, true)
	end
	block(m, "Mast", cf * CFrame.new(0.4 * s, 6 * s, -0.5 * s) * CFrame.Angles(0.12, 0, 0.3), Vector3.new(0.6 * s, 10 * s, 0.6 * s), Color3.fromRGB(80, 40, 20), Enum.Material.Wood, false, true)
	block(m, "Sail", cf * CFrame.new(1.4 * s, 7 * s, -0.4 * s) * CFrame.Angles(0.12, 0, 0.3), Vector3.new(0.12 * s, 4.4 * s, 3.8 * s), Color3.fromRGB(190, 40, 50), Enum.Material.Fabric, false, true)
	block(m, "Plank", cf * CFrame.new(-3 * s, 0.4 * s, 4.6 * s) * CFrame.Angles(0, 0.7, 0.1), Vector3.new(0.5 * s, 0.4 * s, 4 * s), plank, Enum.Material.WoodPlanks, false, true)
	return m
end

-- Coffre au trésor (3 pièces) : le fermoir en néon doré se voit de loin sous l'eau. `scale` : 1 = 2,6 studs de large.
function IslandArt.chest(parent: Instance, base: Vector3, yaw: number, scale: number?): Model
	local m = model(parent, "Chest")
	local s = scale or 1
	local cf = CFrame.new(base) * CFrame.Angles(0, yaw, 0)
	block(m, "Body", cf * CFrame.new(0, 0.75 * s, 0), Vector3.new(2.6, 1.5, 1.8) * s, Color3.fromRGB(150, 70, 14), Enum.Material.WoodPlanks, false, true)
	block(m, "Lid", cf * CFrame.new(0, 1.8 * s, 0), Vector3.new(2.6, 0.7, 1.8) * s, Color3.fromRGB(100, 40, 16), Enum.Material.WoodPlanks, false, true)
	block(m, "Lock", cf * CFrame.new(0, 1.35 * s, -0.95 * s), Vector3.new(0.6, 0.9, 0.2) * s, GOLD, Enum.Material.Neon, false, true)
	return m
end

-- Touffe d'algues (3 pièces), vert vif.
function IslandArt.seaweed(parent: Instance, base: Vector3, height: number, seed: number): Model
	local rng = Random.new(seed)
	local kitWeed = ModelKit.spawn(parent, "Seaweed", CFrame.new(base) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), height / 4, { name = "Seaweed", castShadow = false })
	if kitWeed then
		return kitWeed
	end
	local m = model(parent, "Seaweed")
	local colors = { Color3.fromRGB(10, 150, 60), Color3.fromRGB(0, 130, 110), Color3.fromRGB(90, 150, 10) }
	for i = 1, 3 do
		local hh = height * rng:NextNumber(0.7, 1.1)
		block(m, "Blade", CFrame.new(base + Vector3.new((i - 2) * 1.2, hh / 2, rng:NextNumber(-0.5, 0.5))) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), rng:NextNumber(0, math.pi), rng:NextNumber(-0.2, 0.2)), Vector3.new(1, hh, 0.45), colors[i], nil, false, true)
	end
	return m
end

-- Corail (4 pièces) : quatre branches penchées de la même famille de couleurs. `scale` : 1 = environ 3 studs de haut.
function IslandArt.coral(parent: Instance, base: Vector3, color: Color3, seed: number, scale: number?): Model
	local rng = Random.new(seed)
	local k = scale or 1
	local kitCoral = ModelKit.spawn(parent, "Coral" .. (seed % 2 + 1), CFrame.new(base) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), k * 1.2, { name = "Coral", castShadow = false })
	if kitCoral then
		return kitCoral
	end
	local m = model(parent, "Coral")
	for i = 1, 4 do
		local size = rng:NextNumber(1.2, 2.2) * k
		block(m, "Coral", CFrame.new(base + Vector3.new((i - 2.5) * 1.1 * k, size * 0.6, rng:NextNumber(-0.7, 0.7) * k)) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, math.pi), rng:NextNumber(-0.3, 0.3)), Vector3.new(size * 0.8, size * 1.5, size * 0.8), color:Lerp(Color3.new(0, 0, 0), (i - 1) * 0.06), nil, false, true)
	end
	return m
end

-- Cristal lumineux du fond (2 pièces, néon : se voit même tout au fond).
function IslandArt.crystal(parent: Instance, base: Vector3, scale: number): Model
	local kitCrystal = ModelKit.spawn(parent, "Crystal", CFrame.new(base), scale * 0.7, { name = "Crystal", castShadow = false })
	if kitCrystal then
		return kitCrystal
	end
	local m = model(parent, "Crystal")
	block(m, "Crystal", CFrame.new(base + Vector3.new(0, 1.6 * scale, 0)) * CFrame.Angles(0.15, 0.4, 0.1), Vector3.new(1.2, 3.2, 1.2) * scale, Color3.fromRGB(120, 230, 255), Enum.Material.Neon, false, true)
	block(m, "Crystal", CFrame.new(base + Vector3.new(1.1 * scale, 1 * scale, 0.3)) * CFrame.Angles(0, 0.9, -0.5), Vector3.new(0.9, 2, 0.9) * scale, Color3.fromRGB(176, 150, 255), Enum.Material.Neon, false, true)
	return m
end

-- Ruines englouties (4 pièces) : deux colonnes debout, une couchée, un bloc de pierre.
function IslandArt.ruins(parent: Instance, base: Vector3, yaw: number, scale: number?): Model
	local m = model(parent, "Ruins")
	local k = scale or 1
	local cf = CFrame.new(base) * CFrame.Angles(0, yaw, 0)
	local stone = Color3.fromRGB(96, 78, 160)
	column(m, "Column", (cf * CFrame.new(-2.2 * k, 2.4 * k, 0)).Position, 4.8 * k, 1.5 * k, stone, Enum.Material.Slate)
	column(m, "Column", (cf * CFrame.new(2.2 * k, 1.6 * k, 0)).Position, 3.2 * k, 1.5 * k, stone, Enum.Material.Slate)
	block(m, "FallenColumn", cf * CFrame.new(0, 0.75 * k, 3.4 * k) * CFrame.Angles(0, 0.4, math.rad(90)), Vector3.new(1.5, 4.5, 1.5) * k, stone, Enum.Material.Slate, false, true)
	block(m, "Block", cf * CFrame.new(-3.6 * k, 0.7 * k, 3 * k) * CFrame.Angles(0.1, 0.5, 0.15), Vector3.new(2, 1.4, 2) * k, stone:Lerp(Color3.new(0, 0, 0), 0.1), Enum.Material.Slate, false, true)
	return m
end

return IslandArt
