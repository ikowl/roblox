--!strict
-- Boîte à outils low-poly coloré chaleureux : palette commune et éléments de décor faits de
-- blocs, cales (WedgePart) et cylindres. Pas de texture externe, pas de Ball ni d'union : léger pour le mobile.
-- Sert à l'île du tutoriel (Worlds/StarterBay) et pourra servir à l'île principale.
--
-- Conventions : les éléments se posent AU SOL (la base est à la hauteur donnée), face avant vers -Z du CFrame.
-- Ces chiffres sont des tailles d'art (pas de gameplay). Toutes les pièces sont ancrées.

local LowPoly = {}

LowPoly.Palette = {
	-- Roche violet-gris facettée
	rock = { Color3.fromRGB(126, 112, 150), Color3.fromRGB(146, 132, 170), Color3.fromRGB(108, 98, 134), Color3.fromRGB(160, 148, 182) },
	-- Herbe
	grass = Color3.fromRGB(104, 196, 58),
	grassLight = Color3.fromRGB(138, 216, 72),
	grassDark = Color3.fromRGB(66, 156, 58),
	-- Sable et terre
	sand = Color3.fromRGB(242, 214, 150),
	sandWarm = Color3.fromRGB(230, 192, 128),
	sandWet = Color3.fromRGB(214, 180, 122),
	dirt = Color3.fromRGB(208, 158, 100),
	seabed = Color3.fromRGB(236, 214, 160),
	-- Feuillages
	leaf = { Color3.fromRGB(84, 184, 70), Color3.fromRGB(58, 156, 66), Color3.fromRGB(122, 206, 78) },
	pine = { Color3.fromRGB(38, 118, 84), Color3.fromRGB(28, 96, 72) },
	pink = Color3.fromRGB(240, 118, 190),
	orange = Color3.fromRGB(246, 140, 38),
	red = Color3.fromRGB(226, 66, 48),
	-- Bois, pierre, tissus
	wood = Color3.fromRGB(176, 118, 68),
	woodLight = Color3.fromRGB(214, 160, 100),
	woodDark = Color3.fromRGB(108, 72, 44),
	stone = Color3.fromRGB(172, 162, 152),
	roofBlue = Color3.fromRGB(54, 88, 168),
	roofBlueDark = Color3.fromRGB(38, 62, 128),
	white = Color3.fromRGB(246, 246, 250),
	warmLight = Color3.fromRGB(255, 204, 120),
	-- Eau du lac : du bord (clair) au centre (foncé)
	water = {
		Color3.fromRGB(104, 232, 226),
		Color3.fromRGB(62, 202, 228),
		Color3.fromRGB(36, 162, 222),
		Color3.fromRGB(24, 120, 206),
		Color3.fromRGB(16, 84, 172),
	},
	waterFall = Color3.fromRGB(130, 214, 250),
	foam = Color3.fromRGB(236, 250, 255),
	flowers = { Color3.fromRGB(255, 130, 190), Color3.fromRGB(255, 245, 250), Color3.fromRGB(255, 220, 80), Color3.fromRGB(190, 140, 255) },
}

local P = LowPoly.Palette
local SMOOTH = Enum.Material.SmoothPlastic

function LowPoly.part(parent: Instance, props: { [string]: any }, className: string?): BasePart
	local p = Instance.new((className or "Part") :: any) :: BasePart
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = SMOOTH
	for key, value in props do
		(p :: any)[key] = value
	end
	p.Parent = parent
	return p
end

local function model(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

-- Bloc posé avec un CFrame (centre).
local function block(parent: Instance, name: string, cf: CFrame, size: Vector3, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	return LowPoly.part(parent, { Name = name, CFrame = cf, Size = size, Color = color, Material = material or SMOOTH, CanCollide = solid == true })
end

local function wedge(parent: Instance, name: string, cf: CFrame, size: Vector3, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	return LowPoly.part(parent, { Name = name, CFrame = cf, Size = size, Color = color, Material = material or SMOOTH, CanCollide = solid == true }, "WedgePart")
end

-- Disque plat (cylindre debout) dont le dessus est à topY. Sert au sol, au lac, aux feuilles de nénuphar.
function LowPoly.disc(parent: Instance, name: string, x: number, z: number, radius: number, topY: number, thickness: number, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	return LowPoly.part(parent, {
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(thickness, radius * 2, radius * 2),
		CFrame = CFrame.new(x, topY - thickness / 2, z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = material or SMOOTH,
		CanCollide = solid ~= false,
		CastShadow = false,
	})
end

-- Dalle fine entre deux points (chemin, ruisseau, planche) : largeur, dessus à topY.
function LowPoly.strip(parent: Instance, name: string, a: Vector3, b: Vector3, width: number, topY: number, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	local mid = Vector3.new((a.X + b.X) / 2, topY - 0.05, (a.Z + b.Z) / 2)
	local length = Vector2.new(b.X - a.X, b.Z - a.Z).Magnitude
	local look = CFrame.lookAt(mid, Vector3.new(b.X, mid.Y, b.Z))
	return LowPoly.part(parent, { Name = name, CFrame = look, Size = Vector3.new(width, 0.1, length), Color = color, Material = material or SMOOTH, CanCollide = solid == true, CastShadow = false })
end

-- Rocher facetté : trois blocs penchés et une cale. `base` = point au sol.
function LowPoly.rock(parent: Instance, base: Vector3, size: number, seed: number, solid: boolean?): Model
	local m = model(parent, "Rock")
	local rng = Random.new(seed)
	local function tilt(): CFrame
		return CFrame.Angles(rng:NextNumber(-0.25, 0.25), rng:NextNumber(0, math.pi), rng:NextNumber(-0.25, 0.25))
	end
	local c = P.rock
	local first = rng:NextInteger(1, #c)
	block(m, "Facet", CFrame.new(base + Vector3.new(0, size * 0.3, 0)) * tilt(), Vector3.new(size * 1.3, size * 0.9, size * 1.1), c[first], Enum.Material.Rock, solid)
	block(m, "Facet", CFrame.new(base + Vector3.new(size * 0.6, size * 0.15, size * 0.3)) * tilt(), Vector3.new(size * 0.8, size * 0.7, size * 0.8), c[first % #c + 1], Enum.Material.Rock, solid)
	wedge(m, "Facet", CFrame.new(base + Vector3.new(-size * 0.1, size * 0.8, 0)) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), Vector3.new(size * 0.7, size * 0.5, size * 0.7), c[(first + 1) % #c + 1], Enum.Material.Rock, solid)
	return m
end

-- Masse de falaise : un grand bloc, une dalle et une épaule penchées, un bonnet d'herbe sur le dessus.
-- `cf` = centre de la base (au sol ou plus bas), hauteur totale `height`. Renvoie le CFrame du dessus (pour y poser un arbre).
-- `capColor` : couleur du dessus en roche (montagnes hautes) à la place du bonnet d'herbe.
function LowPoly.cliff(parent: Instance, cf: CFrame, width: number, height: number, depth: number, seed: number, capColor: Color3?): CFrame
	local m = model(parent, "Cliff")
	local rng = Random.new(seed)
	local c = P.rock
	local k = rng:NextInteger(1, #c)
	block(m, "Cliff", cf * CFrame.new(0, (height - 0.5) / 2, 0), Vector3.new(width, height - 0.5, depth), c[k], Enum.Material.Rock, true)
	block(m, "Slab", cf * CFrame.new(rng:NextNumber(-2, 2), height * 0.3, -depth * 0.5) * CFrame.Angles(0, rng:NextNumber(-0.4, 0.4), rng:NextNumber(-0.18, 0.18)), Vector3.new(width * 0.6, height * 0.55, depth * 0.5), c[k % #c + 1], Enum.Material.Rock, true)
	block(m, "Shoulder", cf * CFrame.new(width * 0.38 * (if k % 2 == 0 then 1 else -1), height * 0.22, depth * 0.1) * CFrame.Angles(0, rng:NextNumber(-0.5, 0.5), 0), Vector3.new(width * 0.4, height * 0.45, depth * 0.8), c[(k + 1) % #c + 1], Enum.Material.Rock, true)
	if capColor then
		block(m, "Cap", cf * CFrame.new(0, height - 0.25, 0), Vector3.new(width - 0.9, 0.5, depth - 0.9), capColor, Enum.Material.Rock, true)
	else
		block(m, "Cap", cf * CFrame.new(0, height - 0.25, 0), Vector3.new(width - 0.9, 0.5, depth - 0.9), if k % 2 == 0 then P.grass else P.grassLight, Enum.Material.Grass, true)
	end
	return cf * CFrame.new(0, height, 0)
end

-- Arbre. kind : "Round" (feuillu en cubes penchés) ou "Pine" (sapin en trois étages).
-- `color` : couleur du feuillage des feuillus (vert, rose, orange, rouge...).
function LowPoly.tree(parent: Instance, base: Vector3, kind: string, scale: number, color: Color3?): Model
	local m = model(parent, "Tree")
	local s = scale
	local seed = math.floor(base.X * 31 + base.Z * 17)
	local rng = Random.new(seed)
	if kind == "Pine" then
		block(m, "Trunk", CFrame.new(base + Vector3.new(0, 1.2 * s, 0)), Vector3.new(0.9 * s, 2.4 * s, 0.9 * s), P.woodDark, Enum.Material.Wood, true)
		local tiers = { { 3.6, 2.6 }, { 2.8, 4.6 }, { 1.9, 6.4 } }
		for i, tier in tiers do
			LowPoly.part(m, {
				Name = "Tier",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(2.2 * s, tier[1] * 2 * s, tier[1] * 2 * s),
				CFrame = CFrame.new(base + Vector3.new(0, tier[2] * s, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Color = P.pine[i % 2 + 1],
				CanCollide = false,
			})
		end
		block(m, "Tip", CFrame.new(base + Vector3.new(0, 7.9 * s, 0)) * CFrame.Angles(0, rng:NextNumber(0, 1), 0), Vector3.new(0.9 * s, 1.6 * s, 0.9 * s), P.pine[1], nil, false)
		return m
	end
	local leaf = color or P.leaf[rng:NextInteger(1, #P.leaf)]
	local light = leaf:Lerp(Color3.new(1, 1, 1), 0.14)
	block(m, "Trunk", CFrame.new(base + Vector3.new(0, 2 * s, 0)), Vector3.new(1.1 * s, 4 * s, 1.1 * s), P.woodDark, Enum.Material.Wood, true)
	local function cube(offset: Vector3, size: number, c: Color3)
		block(m, "Canopy", CFrame.new(base + offset * s) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, math.pi), rng:NextNumber(-0.3, 0.3)), Vector3.one * size * s, c, nil, false)
	end
	cube(Vector3.new(0, 5.6, 0), 6, leaf)
	cube(Vector3.new(2.3, 4.8, 0.8), 4.4, leaf)
	cube(Vector3.new(-2.1, 4.9, -0.9), 4.6, leaf)
	cube(Vector3.new(0.3, 8.2, 0.2), 3.6, light)
	return m
end

-- Buisson fleuri : deux cubes verts et trois fleurs.
function LowPoly.bush(parent: Instance, base: Vector3, scale: number, seed: number): Model
	local m = model(parent, "Bush")
	local rng = Random.new(seed)
	local s = scale
	local green = P.leaf[rng:NextInteger(1, #P.leaf)]
	local function cube(offset: Vector3, size: number, c: Color3)
		local p = block(m, "Leaves", CFrame.new(base + offset * s) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, math.pi), rng:NextNumber(-0.3, 0.3)), Vector3.new(size, size * 0.8, size) * s, c, nil, false)
		p.CastShadow = false
	end
	cube(Vector3.new(0, 0.9, 0), 2.6, green)
	cube(Vector3.new(1.2, 0.6, 0.5), 1.8, green:Lerp(Color3.new(1, 1, 1), 0.12))
	local flower = P.flowers[rng:NextInteger(1, #P.flowers)]
	for _ = 1, 3 do
		local p = block(m, "Flower", CFrame.new(base + Vector3.new(rng:NextNumber(-1, 1.4), rng:NextNumber(1.4, 2.1), rng:NextNumber(-1, 1)) * s), Vector3.one * 0.5 * s, flower, nil, false)
		p.CastShadow = false
	end
	return m
end

-- Barrière entre deux points (poteaux tous les ~3 studs, deux lisses). Sans collision, pour ne pas gêner.
function LowPoly.fence(parent: Instance, a: Vector3, b: Vector3): Model
	local m = model(parent, "Fence")
	local length = (b - a).Magnitude
	local n = math.max(1, math.round(length / 3))
	for i = 0, n do
		local pos = a:Lerp(b, i / n)
		block(m, "Post", CFrame.new(pos + Vector3.new(0, 1.1, 0)), Vector3.new(0.5, 2.2, 0.5), P.woodDark, Enum.Material.Wood, false).CastShadow = false
	end
	for _, h in { 1.0, 1.7 } do
		local up = Vector3.new(0, h, 0)
		block(m, "Rail", CFrame.lookAt((a + b) / 2 + up, b + up), Vector3.new(0.25, 0.25, length), P.wood, Enum.Material.Wood, false).CastShadow = false
	end
	return m
end

-- Banc de bois, assise vers -Z.
function LowPoly.bench(parent: Instance, cf: CFrame): Model
	local m = model(parent, "Bench")
	block(m, "Seat", cf * CFrame.new(0, 1.3, 0), Vector3.new(4.2, 0.3, 1.4), P.woodLight, Enum.Material.WoodPlanks, true)
	block(m, "Back", cf * CFrame.new(0, 2.1, 0.6) * CFrame.Angles(math.rad(-8), 0, 0), Vector3.new(4.2, 1.1, 0.25), P.wood, Enum.Material.WoodPlanks, false)
	for _, x in { -1.8, 1.8 } do
		block(m, "Leg", cf * CFrame.new(x, 0.65, 0), Vector3.new(0.4, 1.3, 1.2), P.woodDark, Enum.Material.Wood, false)
	end
	return m
end

-- Lanterne sur poteau avec une vraie lumière chaude (sans ombres : léger).
function LowPoly.lantern(parent: Instance, base: Vector3): Model
	local m = model(parent, "Lantern")
	block(m, "Pole", CFrame.new(base + Vector3.new(0, 2.1, 0)), Vector3.new(0.4, 4.2, 0.4), P.woodDark, Enum.Material.Wood, false)
	local lamp = block(m, "Light", CFrame.new(base + Vector3.new(0, 4.7, 0)), Vector3.new(0.9, 0.9, 0.9), P.warmLight, Enum.Material.Neon, false)
	block(m, "Cap", CFrame.new(base + Vector3.new(0, 5.3, 0)), Vector3.new(1.3, 0.3, 1.3), Color3.fromRGB(52, 48, 60), nil, false)
	local light = Instance.new("PointLight")
	light.Color = P.warmLight
	light.Range = 14
	light.Brightness = 1.1
	light.Shadows = false
	light.Parent = lamp
	return m
end

-- Parasol rayé bleu et blanc avec une petite table et deux tabourets.
function LowPoly.parasol(parent: Instance, base: Vector3): Model
	local m = model(parent, "Parasol")
	local function disc(y: number, radius: number, thickness: number, color: Color3, name: string)
		LowPoly.part(m, { Name = name, Shape = Enum.PartType.Cylinder, Size = Vector3.new(thickness, radius * 2, radius * 2), CFrame = CFrame.new(base + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = color, CanCollide = false })
	end
	disc(3, 0.2, 6, P.woodLight, "Pole")
	disc(5.6, 3.6, 0.3, P.white, "CanopyWhite")
	disc(5.85, 2.6, 0.3, P.roofBlue, "CanopyBlue")
	disc(6.1, 1.4, 0.3, P.white, "CanopyTop")
	disc(1.4, 1.2, 0.3, P.woodLight, "Table")
	disc(0.7, 0.2, 1.4, P.woodDark, "TableLeg")
	for _, x in { -2.2, 2.2 } do
		block(m, "Stool", CFrame.new(base + Vector3.new(x, 0.8, 0.8)), Vector3.new(1.3, 1.6, 1.3), P.wood, Enum.Material.WoodPlanks, true)
	end
	return m
end

-- Feuille de nénuphar (renvoie la feuille : on peut la faire flotter). `flower` ajoute une fleur rose.
function LowPoly.lilyPad(parent: Instance, x: number, topY: number, z: number, radius: number, flower: boolean?): BasePart
	local pad = LowPoly.disc(parent, "LilyPad", x, z, radius, topY, 0.12, P.leaf[1]:Lerp(P.grassLight, 0.3), nil, false)
	if flower then
		block(parent, "LilyFlower", CFrame.new(x + radius * 0.2, topY + 0.2, z) * CFrame.Angles(0, 0.6, 0), Vector3.new(0.7, 0.4, 0.7), P.pink, nil, false)
	end
	return pad
end

-- Cabane en bois, toit bleu à deux pentes, cheminée qui fume, fenêtres allumées et petit porche.
-- `cf` = centre au sol, porte vers -Z. Empreinte : 12 x 9 (porche : 3 de plus devant).
function LowPoly.house(parent: Instance, cf: CFrame): Model
	local m = model(parent, "House")
	local w, d, h = 12, 9, 5.2
	block(m, "Foundation", cf * CFrame.new(0, 0.5, 0), Vector3.new(w + 0.8, 1, d + 0.8), P.stone, Enum.Material.Cobblestone, true)
	block(m, "Walls", cf * CFrame.new(0, 1 + h / 2, 0), Vector3.new(w, h, d), P.wood, Enum.Material.WoodPlanks, true)
	for _, x in { -w / 2, w / 2 } do
		for _, z in { -d / 2, d / 2 } do
			block(m, "Beam", cf * CFrame.new(x, 1 + h / 2, z), Vector3.new(0.7, h, 0.7), P.woodDark, Enum.Material.Wood, false)
		end
	end
	-- Toit (le côté haut d'un WedgePart est vers +Z : les deux cales se rejoignent au faîte).
	local rh, rd = 3.8, d / 2 + 1.2
	wedge(m, "Roof", cf * CFrame.new(0, 1 + h + rh / 2, -rd / 2), Vector3.new(w + 2.2, rh, rd), P.roofBlue, nil, false)
	wedge(m, "Roof", cf * CFrame.new(0, 1 + h + rh / 2, rd / 2) * CFrame.Angles(0, math.pi, 0), Vector3.new(w + 2.2, rh, rd), P.roofBlue, nil, false)
	block(m, "Ridge", cf * CFrame.new(0, 1 + h + rh + 0.1, 0), Vector3.new(w + 2.4, 0.4, 0.7), P.roofBlueDark, nil, false)
	-- Cheminée de pierre et sa fumée.
	block(m, "Chimney", cf * CFrame.new(3.6, 1 + h + 3, 1.6), Vector3.new(1.8, 6, 1.8), P.stone, Enum.Material.Cobblestone, false)
	local cap = block(m, "ChimneyCap", cf * CFrame.new(3.6, 1 + h + 6.1, 1.6), Vector3.new(2.3, 0.4, 2.3), Color3.fromRGB(110, 102, 98), nil, false)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Color = ColorSequence.new(Color3.fromRGB(235, 235, 240))
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 3.2) })
	smoke.Lifetime = NumberRange.new(3, 4.5)
	smoke.Speed = NumberRange.new(2, 3)
	smoke.Rate = 3
	smoke.SpreadAngle = Vector2.new(12, 12)
	smoke.Acceleration = Vector3.new(1, 0, 0)
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.Parent = cap
	-- Porte, porche et marche.
	block(m, "Door", cf * CFrame.new(0, 1 + 1.75, -d / 2 - 0.1), Vector3.new(2, 3.5, 0.3), P.woodDark, Enum.Material.WoodPlanks, false)
	block(m, "Porch", cf * CFrame.new(0, 0.8, -d / 2 - 1.8), Vector3.new(6, 0.4, 3.2), P.woodLight, Enum.Material.WoodPlanks, true)
	block(m, "Step", cf * CFrame.new(0, 0.4, -d / 2 - 3.7), Vector3.new(2.6, 0.8, 1), P.wood, Enum.Material.WoodPlanks, true)
	for _, x in { -2.7, 2.7 } do
		block(m, "PorchPost", cf * CFrame.new(x, 3, -d / 2 - 3.2), Vector3.new(0.4, 4.4, 0.4), P.woodDark, Enum.Material.Wood, false)
	end
	wedge(m, "PorchRoof", cf * CFrame.new(0, 5.6, -d / 2 - 1.8), Vector3.new(6.8, 1.3, 3.6), P.roofBlue, nil, false)
	-- Fenêtres chaudes : deux en façade, une sur le côté.
	local function window(offset: CFrame, size: Vector3)
		local frame = block(m, "WindowFrame", cf * offset, size + Vector3.new(0.5, 0.5, 0), P.woodDark, nil, false)
		frame.CFrame = frame.CFrame * CFrame.new(0, 0, 0.06)
		local glass = block(m, "Window", cf * offset * CFrame.new(0, 0, -0.06), size, P.warmLight, Enum.Material.Neon, false)
		local light = Instance.new("PointLight")
		light.Color = P.warmLight
		light.Range = 12
		light.Brightness = 0.7
		light.Shadows = false
		light.Parent = glass
	end
	window(CFrame.new(-3.8, 1 + 2.9, -d / 2 - 0.05), Vector3.new(1.9, 1.9, 0.15))
	window(CFrame.new(3.8, 1 + 2.9, -d / 2 - 0.05), Vector3.new(1.9, 1.9, 0.15))
	return m
end

-- Stand de marché rayé bleu et blanc, comptoir devant (clients côté -Z, marchand derrière, côté +Z).
-- `cf` = centre au sol. Renvoie le comptoir (pièce « Counter ») : c'est lui qu'on tague. Auvent assez haut pour
-- laisser passer les rayons qui posent le marchand (bord bas de l'auvent à plus de 7 studs du comptoir).
function LowPoly.stall(parent: Instance, cf: CFrame, signText: string?): BasePart
	local m = model(parent, "Stall")
	local counter = block(m, "Counter", cf * CFrame.new(0, 1.2, 0), Vector3.new(8, 2.4, 2.4), P.wood, Enum.Material.WoodPlanks, true)
	block(m, "CounterTop", cf * CFrame.new(0, 2.5, 0), Vector3.new(8.4, 0.25, 2.8), P.woodLight, Enum.Material.WoodPlanks, false)
	block(m, "BackWall", cf * CFrame.new(0, 2.5, 3.6), Vector3.new(9.4, 5, 0.4), P.woodDark, Enum.Material.WoodPlanks, false)
	for _, x in { -4.6, 4.6 } do
		for _, z in { -3, 3.6 } do
			block(m, "Pole", cf * CFrame.new(x, 3.7, z), Vector3.new(0.5, 7.4, 0.5), P.woodDark, Enum.Material.Wood, false)
		end
	end
	-- Auvent : dix bandes, bord avant plus bas, avec une frange alternée.
	local n = 10
	for i = 1, n do
		local x = -5.2 + (i - 0.5) * (10.4 / n)
		local color = if i % 2 == 0 then P.white else P.roofBlue
		block(m, "Stripe", cf * CFrame.new(x, 7.9, 0.3) * CFrame.Angles(-0.2, 0, 0), Vector3.new(10.4 / n, 0.3, 8), color, nil, false)
		block(m, "Fringe", cf * CFrame.new(x, 6.75, -3.75), Vector3.new(10.4 / n, 0.9, 0.15), color, nil, false)
	end
	if signText then
		local sign = block(m, "Sign", cf * CFrame.new(0, 5.6, -3.2), Vector3.new(5, 1.4, 0.3), Color3.fromRGB(248, 242, 226), Enum.Material.WoodPlanks, false)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 50
		gui.Parent = sign
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = signText
		label.TextColor3 = P.roofBlueDark
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.Parent = gui
	end
	for _, x in { -5.9, 5.9 } do
		LowPoly.lantern(m, (cf * CFrame.new(x, 0, -2.6)).Position)
	end
	return counter
end

-- Panneau d'affichage (poteaux, tableau, petit toit, quatre papiers colorés), face vers -Z.
function LowPoly.noticeBoard(parent: Instance, cf: CFrame): Model
	local m = model(parent, "NoticeBoard")
	for _, x in { -2.4, 2.4 } do
		block(m, "Post", cf * CFrame.new(x, 2.6, 0), Vector3.new(0.5, 5.2, 0.5), P.woodDark, Enum.Material.Wood, false)
	end
	block(m, "Panel", cf * CFrame.new(0, 3.9, -0.1), Vector3.new(5.6, 3.2, 0.3), P.woodLight, Enum.Material.WoodPlanks, true)
	wedge(m, "Roof", cf * CFrame.new(0, 5.9, -0.2), Vector3.new(6.6, 1, 1.8), P.roofBlue, nil, false)
	local paper = { P.white, P.flowers[1], P.flowers[3], Color3.fromRGB(150, 210, 255) }
	for i, c in paper do
		local x = -1.9 + (i - 1) * 1.25
		block(m, "Note", cf * CFrame.new(x, 3.9 + (i % 2) * 0.5 - 0.2, -0.3) * CFrame.Angles(0, 0, (i - 2.5) * 0.06), Vector3.new(0.95, 1.2, 0.08), c, nil, false)
	end
	return m
end

return LowPoly
