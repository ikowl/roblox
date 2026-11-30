--!strict
-- Décor voxel de la Baie des débuts, construit au lancement du serveur.
-- Si un modèle « StarterBay » existe déjà dans Workspace (décor fait à la main dans Studio),
-- on ne construit rien et on utilise ses points de pêche (parties taguées « FishingSpot »).
--
-- Contrat avec FishingService :
--   - tag CollectionService « FishingSpot » + attribut World (id de monde) + ProximityPrompt « Pêcher »
--   - attribut BobberPosition (Vector3) : où tombe le bouchon
--   - tag « Merchant » + ProximityPrompt « Vendre »

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local Ambience = require(script.Parent.Ambience)
local Props = require(script.Parent.Props)

local StarterBay = {}

local WORLD_ID = "StarterBay"
local WATER_LEVEL = -1

local function part(parent: Instance, props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		(p :: any)[key] = value
	end
	p.Parent = parent
	return p
end

local function prompt(parent: Instance, action: string, object: string, distance: number?): ProximityPrompt
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText = action
	pp.ObjectText = object
	pp.HoldDuration = 0
	pp.MaxActivationDistance = distance or 10
	pp.RequiresLineOfSight = false
	pp.Parent = parent
	return pp
end

local function buildTerrain()
	local terrain = Workspace.Terrain
	local sand, grass, rock = Enum.Material.Sand, Enum.Material.Grass, Enum.Material.Rock
	-- Même palette que la grande île : herbe bien verte, sable chaud.
	terrain:SetMaterialColor(grass, Color3.fromRGB(118, 204, 52))
	terrain:SetMaterialColor(sand, Color3.fromRGB(240, 222, 168))
	-- Mer, fond de sable, puis l'île ronde par-dessus.
	terrain:FillBlock(CFrame.new(0, WATER_LEVEL - 10, 0), Vector3.new(512, 20, 512), Enum.Material.Water)
	terrain:FillBlock(CFrame.new(0, -24, 0), Vector3.new(512, 8, 512), sand)
	-- Haut-fond turquoise autour de l'île, puis la plage en pente douce.
	terrain:FillCylinder(CFrame.new(0, -12, 0), 14, 64, sand)
	terrain:FillCylinder(CFrame.new(0, -7.5, 0), 12, 54, sand)
	terrain:FillCylinder(CFrame.new(0, -6, 0), 12, 46, sand)
	-- Pelouse du village et petite colline.
	-- Pelouses épaisses de 8 (même méthode que la grande île) : hauteur du sol fixe à 2.
	terrain:FillCylinder(CFrame.new(-8, -5, -8), 8, 26, grass)
	terrain:FillBall(Vector3.new(-18, -4, -14), 9, grass)
	-- Pelouses de la grande île, loin du village.
	terrain:FillCylinder(CFrame.new(-30, -5, 30), 8, 15, grass)
	terrain:FillCylinder(CFrame.new(32, -5, -30), 8, 15, grass)
	terrain:FillCylinder(CFrame.new(-36, -5, -4), 8, 10, grass)
	-- Pointe rocheuse du phare.
	terrain:FillBall(Vector3.new(-24, -3, -24), 7, rock)
	terrain:FillBall(Vector3.new(-30, -5, -27), 4, rock)

	-- Rochers sur le rivage (tirage fixe : le décor est le même à chaque lancement).
	local rng = Random.new(7)
	for i = 1, 22 do
		local angle = i / 22 * math.pi * 2 + rng:NextNumber(-0.1, 0.1)
		-- Pas de rochers là où partent les pontons (est, sud, ouest, nord).
		local toAxis = math.abs(((angle + math.pi / 4) % (math.pi / 2)) - math.pi / 4)
		if toAxis > 0.3 then
			local radius = rng:NextNumber(47, 55)
			terrain:FillBall(Vector3.new(math.cos(angle) * radius, rng:NextNumber(-3.5, -1.5), math.sin(angle) * radius), rng:NextNumber(2, 3.8), rock)
		end
	end
end

-- Hauteur du sol (terrain) en (x, z), pour poser chemins et décor.
-- Si le rayon ne touche pas le terrain (pas encore chargé), on prend la hauteur mesurée en Studio.
local GROUND_Y = 2

-- Hauteur du terrain en (x, z), ou nil si le rayon ne touche rien de solide (eau, vide).
local function terrainTop(x: number, z: number): number?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain }
	local hit = Workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -120, 0), params)
	if hit and hit.Position.Y > 1 and hit.Material == Enum.Material.Grass then
		return hit.Position.Y
	end
	return nil
end

local function groundY(x: number, z: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain }
	local hit = Workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -120, 0), params)
	if hit and hit.Position.Y > 1 then
		return hit.Position.Y
	end
	return GROUND_Y
end

local PAVING = Color3.fromRGB(226, 220, 206)
local PAVING_EDGE = Color3.fromRGB(200, 194, 180)
local DIRT = Color3.fromRGB(222, 178, 122)
local DIRT_EDGE = Color3.fromRGB(205, 160, 105)
local CANOPY_COLORS = {
	Color3.fromRGB(255, 160, 195), -- cerisier
	Color3.fromRGB(255, 130, 175),
	Color3.fromRGB(245, 150, 55), -- orange
	Color3.fromRGB(240, 205, 70), -- jaune
	Color3.fromRGB(215, 70, 50), -- rouge
	Color3.fromRGB(110, 200, 70), -- vert
}
local CYAN = Color3.fromRGB(70, 230, 255)

-- Chemin de pavés clairs : suite de dalles qui suivent le sol entre des points.
local function paveRoute(parent: Instance, points: { Vector3 }, width: number)
	local folder = Instance.new("Folder")
	folder.Name = "Paving"
	folder.Parent = parent
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local steps = math.max(1, math.floor((b - a).Magnitude / 3))
		for k = 0, steps do
			local pos = a:Lerp(b, k / steps)
			local y = groundY(pos.X, pos.Z)
			local slab = Instance.new("Part")
			slab.Name = "Slab"
			slab.Anchored = true
			slab.Size = Vector3.new(width, 0.4, 3.4)
			local dir = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
			slab.CFrame = CFrame.lookAt(Vector3.new(pos.X, y + 0.05, pos.Z), Vector3.new(pos.X, y + 0.05, pos.Z) + dir)
			slab.Color = if (k + i) % 2 == 0 then DIRT else DIRT_EDGE
			slab.Material = Enum.Material.Ground
			slab.TopSurface = Enum.SurfaceType.Smooth
			slab.Parent = folder
		end
	end
end

-- Place ronde de pavés au centre du village, autour du grand arbre.
local function plaza(parent: Instance, center: Vector3, radius: number)
	local y = groundY(center.X, center.Z)
	local disc = Instance.new("Part")
	disc.Name = "Plaza"
	disc.Shape = Enum.PartType.Cylinder
	disc.Anchored = true
	disc.Size = Vector3.new(0.5, radius * 2, radius * 2)
	disc.CFrame = CFrame.new(center.X, y + 0.1, center.Z) * CFrame.Angles(0, 0, math.rad(90))
	disc.Color = PAVING
	disc.Material = Enum.Material.Cobblestone
	disc.Parent = parent
	local ring = disc:Clone()
	ring.Name = "PlazaRing"
	ring.Size = Vector3.new(0.4, radius * 2 + 2, radius * 2 + 2)
	ring.CFrame = disc.CFrame - Vector3.new(0, 0.05, 0)
	ring.Color = PAVING_EDGE
	ring.Parent = parent
end

local function roundTree(parent: Instance, base: Vector3, scale: number, color: Color3)
	if Props.treeModel(parent, base, scale) then
		return
	end
	local trunkHeight = 4.5 * scale
	local trunk = Props.part(parent, { Name = "Trunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(trunkHeight, scale, scale), CFrame = CFrame.new(base + Vector3.new(0, trunkHeight / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(110, 78, 52), Material = Enum.Material.Wood })
	trunk.Name = "Trunk"
	local top = base + Vector3.new(0, trunkHeight + 2.2 * scale, 0)
	local offsets = { Vector3.new(0, 0, 0), Vector3.new(1.8, -0.6, 0.6), Vector3.new(-1.6, -0.4, -0.9), Vector3.new(0.2, 1.4, -0.4) }
	local diameters = { 7.5, 5.2, 5.6, 4.6 }
	for i, offset in offsets do
		local ball = Props.part(parent, { Name = "Canopy", Shape = Enum.PartType.Ball, Size = Vector3.one * diameters[i] * scale, Position = top + offset * scale, Color = color:Lerp(Color3.new(1, 1, 1), if i == 4 then 0.15 else 0), Material = Enum.Material.Grass })
		ball.CanCollide = false
	end
end

local function buildDecor(model: Model)
	local decor = Instance.new("Folder")
	decor.Name = "Decor"
	decor.Parent = model

	-- Le phare éteint, sur sa pointe rocheuse, porte tournée vers le village.
	Props.lighthouse(decor, Vector3.new(-24, 3.8, -24), Vector3.new(0, 0, 0))

	-- Palmiers (position, hauteur, inclinaison).
	local palms = {
		{ Vector3.new(14, 0, -20), 9, Vector3.new(1.5, 0, -1) },
		{ Vector3.new(22, 0, -15), 7, Vector3.new(2, 0, 0) },
		{ Vector3.new(10, 0, 24), 10, Vector3.new(0.5, 0, 2) },
		{ Vector3.new(20, 0, 18), 8, Vector3.new(1.5, 0, 1) },
		{ Vector3.new(-26, 0, 4), 9, Vector3.new(-2, 0, 0) },
		{ Vector3.new(-20, 0, 22), 7, Vector3.new(-1, 0, 1.5) },
		{ Vector3.new(2, 0, -27), 8, Vector3.new(0, 0, -2) },
		{ Vector3.new(-12, 2, -16), 6, Vector3.new(-1, 0, -1) },
	}
	for _, palm in palms do
		Props.palm(decor, Vector3.new(palm[1].X, groundY(palm[1].X, palm[1].Z), palm[1].Z), palm[2], palm[3])
	end

	-- Le village : deux cabanes tournées vers le centre, un feu de camp, un séchoir à poissons.
	local function facingCenter(pos: Vector3): CFrame
		return CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0))
	end
	local WHITE_WALL = Color3.fromRGB(244, 242, 236)
	local TEAL_ROOF = Color3.fromRGB(60, 175, 170)
	Props.hut(decor, facingCenter(Vector3.new(-25, 0, 10)), TEAL_ROOF, WHITE_WALL)
	Props.hut(decor, facingCenter(Vector3.new(2, 0, 21)), Color3.fromRGB(110, 150, 215), WHITE_WALL)
	-- Dômes dorés sur les cabanes (repères visibles de loin).
	Props.dome(decor, Vector3.new(-25, 8.2, 10), 3)
	Props.dome(decor, Vector3.new(2, 8.2, 21), 3)
	Props.campfire(decor, Vector3.new(-14, 2, 4))
	Props.dryingRack(decor, facingCenter(Vector3.new(12, 0, 11)), { "Sardine", "Mackerel", "Sardine", "Perch" })

	-- Tonneaux et caisses autour du marchand et au départ du ponton.
	Props.barrel(decor, Vector3.new(-5.5, 0, 13))
	Props.barrel(decor, Vector3.new(-5, 0, 15.5))
	Props.crate(decor, Vector3.new(-19, 0, 12), 2, 0.3)
	Props.crate(decor, Vector3.new(-19, 2, 12), 1.5, 0.9)
	Props.crate(decor, Vector3.new(32, 1, 3), 1.6, 0.2)
	Props.barrel(decor, Vector3.new(32, 1, -3))

	-- Lanternes le long du ponton (juste à côté du bord, pour ne pas gêner les points de pêche).
	for i, x in { 34, 44, 54 } do
		Props.lantern(decor, Vector3.new(x, 1, if i % 2 == 0 then -4.3 else 4.3))
	end
	Props.lantern(decor, Vector3.new(-9, 0, 9))
	Props.lantern(decor, Vector3.new(26, 0, -6))

	-- Repère central : le grand arbre aux lanternes dorées, sur une place de pavés.
	-- Placé à l'ouest du restaurant (qui commence à x = 12) et loin du guide du tutoriel (1, 1).
	local treePos = Vector3.new(-4, 0, 8)
	plaza(decor, treePos, 7)
	Props.greatTree(decor, Vector3.new(treePos.X, groundY(treePos.X, treePos.Z) + 0.2, treePos.Z), 16)

	local routes: { { Vector3 } } = {}
	local function route(points: { Vector3 }, width: number)
		table.insert(routes, points)
		paveRoute(decor, points, width)
	end

	-- Chemins de terre : apparition -> place -> ponton, place -> marchand, place -> statue.
	route({ Vector3.new(-8, 0, -8), Vector3.new(-4, 0, 8) }, 4.5)
	-- Vers le ponton en contournant le restaurant (x 12 à 27, z -4 à 9).
	route({ Vector3.new(-4, 0, 8), Vector3.new(6, 0, -4), Vector3.new(8, 0, -9), Vector3.new(29, 0, -9), Vector3.new(31, 0, -1) }, 4.5)
	route({ Vector3.new(-4, 0, 8), Vector3.new(-8, 0, 12), Vector3.new(-12, 0, 11.5) }, 3.5)
	route({ Vector3.new(-8, 0, -8), Vector3.new(0, 0, -14) }, 3.5)

	-- Palmiers sur le pourtour de la grande île (tirage fixe), sauf devant les pontons.
	local ringRng = Random.new(11)
	for i = 1, 16 do
		local angle = i / 16 * math.pi * 2 + ringRng:NextNumber(-0.12, 0.12)
		local toAxis = math.abs(((angle + math.pi / 4) % (math.pi / 2)) - math.pi / 4)
		local radius = ringRng:NextNumber(37, 43)
		local x, z = math.cos(angle) * radius, math.sin(angle) * radius
		if toAxis > 0.3 and Vector2.new(x + 24, z + 24).Magnitude > 14 then
			Props.palm(decor, Vector3.new(x, groundY(x, z), z), ringRng:NextNumber(7, 11), Vector3.new(math.cos(angle) * 1.5, 0, math.sin(angle) * 1.5))
		end
	end
	-- Sentiers vers les pontons ouest et nord.
	route({ Vector3.new(-8, 0, -8), Vector3.new(-30, 0, -2), Vector3.new(-44, 0, 0) }, 3.5)
	route({ Vector3.new(0, 0, -14), Vector3.new(0, 0, -44) }, 3.5)

	-- Arbres ronds multicolores (comme sur la grande île) sur les pelouses, loin des bâtiments et des chemins.
	local keepOut = {
		{ Vector3.new(-8, 0, -8), 7 }, { Vector3.new(-4, 0, 8), 11 }, { Vector3.new(0, 0, -18), 6 },
		{ Vector3.new(-25, 0, 10), 9 }, { Vector3.new(2, 0, 21), 9 }, { Vector3.new(-14, 0, 4), 6 },
		{ Vector3.new(12, 0, 11), 6 }, { Vector3.new(20, 0, 2), 13 }, { Vector3.new(-12, 0, 15), 9 },
		{ Vector3.new(-24, 0, -24), 10 }, { Vector3.new(-1, 0, -3), 8 },
	}
	for _, palm in palms do
		table.insert(keepOut, { palm[1], 6 })
	end
	local function nearRoute(x: number, z: number): boolean
		for _, points in routes do
			for i = 1, #points - 1 do
				local a, b = points[i], points[i + 1]
				local ab = Vector2.new(b.X - a.X, b.Z - a.Z)
				local t = math.clamp((Vector2.new(x - a.X, z - a.Z)):Dot(ab) / ab:Dot(ab), 0, 1)
				if (Vector2.new(a.X, a.Z) + ab * t - Vector2.new(x, z)).Magnitude < 5 then
					return true
				end
			end
		end
		return false
	end
	local patches = { { -8, -8, 26 }, { -30, 30, 15 }, { 32, -30, 15 }, { -36, -4, 10 } }
	-- On attend que le terrain soit lisible avant de poser les arbres à la bonne hauteur.
	task.delay(1.5, function()
		local treeRng = Random.new(23)
		local placed = {}
		for _ = 1, 400 do
			if #placed >= 22 then
				break
			end
			local patch = patches[treeRng:NextInteger(1, #patches)]
			local angle, dist = treeRng:NextNumber(0, math.pi * 2), math.sqrt(treeRng:NextNumber()) * (patch[3] - 2)
			local x, z = patch[1] + math.cos(angle) * dist, patch[2] + math.sin(angle) * dist
			local top = terrainTop(x, z)
			local ok = top ~= nil and not nearRoute(x, z)
			for _, area in keepOut do
				if ok and (Vector2.new(x, z) - Vector2.new(area[1].X, area[1].Z)).Magnitude < area[2] then
					ok = false
				end
			end
			for _, other in placed do
				if ok and (other - Vector2.new(x, z)).Magnitude < 6 then
					ok = false
				end
			end
			if ok then
				table.insert(placed, Vector2.new(x, z))
				roundTree(decor, Vector3.new(x, (top or 2) - 0.3, z), treeRng:NextNumber(0.6, 0.95), CANOPY_COLORS[treeRng:NextInteger(1, #CANOPY_COLORS)])
			end
		end
	end)

	-- Barque amarrée le long du ponton.
	Props.rowboat(decor, CFrame.new(46, WATER_LEVEL + 0.1, 8.5) * CFrame.Angles(0, math.rad(92), 0))

	-- La statue du Vieux Brochet, bien en vue depuis le point d'apparition.
	Props.trophy(
		decor,
		CFrame.lookAt(Vector3.new(0, 2, -18), Vector3.new(-8, 2, -8)),
		"OldPike",
		13,
		"Le Vieux Brochet",
		"Il hante la baie depuis que le phare s'est éteint. Personne ne l'a jamais remonté deux fois."
	)
end

local function buildModel(): Model
	local model = Instance.new("Model")
	model.Name = "StarterBay"

	local wood = Color3.fromRGB(140, 100, 60)
	local darkWood = Color3.fromRGB(95, 65, 40)

	-- Ponton qui part de l'île vers l'est.
	local lightWood = Color3.fromRGB(205, 170, 120)
	part(model, { Name = "Dock", Size = Vector3.new(28, 1, 8), Position = Vector3.new(44, 0.5, 0), Color = lightWood, Material = Enum.Material.WoodPlanks })
	-- Liserés néon cyan sur les deux bords du ponton.
	for _, z in { -3.85, 3.85 } do
		part(model, { Name = "DockGlow", Size = Vector3.new(28, 0.12, 0.3), Position = Vector3.new(44, 1.03, z), Color = CYAN, Material = Enum.Material.Neon, CanCollide = false })
	end
	for _, x in { 34, 44, 56 } do
		for _, z in { -3.5, 3.5 } do
			part(model, { Name = "Post", Size = Vector3.new(1, 8, 1), Position = Vector3.new(x, -3, z), Color = darkWood, Material = Enum.Material.Wood })
		end
	end

	-- Points de pêche : 3 au bout du ponton est, 9 sur trois autres pontons, 2 sur la plage.
	-- Assez pour 10 joueurs sur le serveur sans se gêner.
	local spots = Instance.new("Folder")
	spots.Name = "FishingSpots"
	spots.Parent = model
	local spotCount = 0
	local function addSpot(pos: Vector3, bobber: Vector3, label: string)
		spotCount += 1
		local i = spotCount
		local spot = part(spots, {
			Name = `Spot{i}`,
			Size = Vector3.new(2, 0.2, 2),
			Position = pos,
			Color = Color3.fromRGB(80, 200, 255),
			Material = Enum.Material.Neon,
			Transparency = 0.4,
			CanCollide = false,
		})
		spot:SetAttribute("World", WORLD_ID)
		spot:SetAttribute("BobberPosition", Vector3.new(bobber.X, WATER_LEVEL, bobber.Z))
		-- Portée courte : un seul prompt « Pêcher » à la fois, celui du spot sous les pieds du joueur.
		prompt(spot, "Pêcher", "Point de pêche", 4.5)
		-- Panneau flottant au-dessus du spot (hauteur décalée pour ne pas se superposer).
		local sign = Instance.new("BillboardGui")
		sign.Size = UDim2.fromOffset(150, 34)
		sign.StudsOffset = Vector3.new(0, 3.5 + (i % 3) * 2.6, 0)
		sign.AlwaysOnTop = false
		sign.MaxDistance = 60
		sign.Parent = spot
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundColor3 = Color3.fromRGB(20, 40, 60)
		text.BackgroundTransparency = 0.25
		text.TextColor3 = CYAN
		text.Font = Enum.Font.GothamBold
		text.TextScaled = true
		text.Text = `{label} {i}`
		text.Parent = sign
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = text
		CollectionService:AddTag(spot, "FishingSpot")
	end

	-- Ponton est (existant) : trois spots au bout.
	-- Les spots sont à plus de 7 studs les uns des autres (portée du prompt : 4,5).
	addSpot(Vector3.new(47, 1.1, -3), Vector3.new(47, 0, -15), "Quai")
	addSpot(Vector3.new(52.5, 1.1, 3), Vector3.new(52.5, 0, 15), "Quai")
	addSpot(Vector3.new(57.5, 1.1, -3), Vector3.new(71, 0, -3), "Quai")

	-- Pontons ouest, nord et sud : même plan que le ponton est, plus long (34).
	local function buildPier(start: Vector3, dir: Vector3, length: number)
		local right = dir:Cross(Vector3.yAxis)
		local center = start + dir * (length / 2) + Vector3.new(0, 0.5, 0)
		local look = CFrame.lookAt(center, center + dir)
		part(model, { Name = "Pier", Size = Vector3.new(8, 1, length), CFrame = look, Color = lightWood, Material = Enum.Material.WoodPlanks })
		for _, side in { -1, 1 } do
			part(model, { Name = "PierGlow", Size = Vector3.new(0.3, 0.12, length), CFrame = look * CFrame.new(side * 3.85, 0.53, 0), Color = CYAN, Material = Enum.Material.Neon, CanCollide = false })
		end
		for d = 4, length - 2, 10 do
			for _, side in { -3.5, 3.5 } do
				part(model, { Name = "Post", Size = Vector3.new(1, 8, 1), Position = start + dir * d + right * side + Vector3.new(0, -3, 0), Color = darkWood, Material = Enum.Material.Wood })
			end
		end
		Props.lantern(model, start + dir * (length * 0.45) + right * 4.3 + Vector3.new(0, 1, 0))
		-- Trois spots en quinconce, à plus de 7 studs les uns des autres.
		local function at(along: number, across: number): Vector3
			return start + dir * along + right * across + Vector3.new(0, 1.1, 0)
		end
		addSpot(at(length - 9, -2.8), at(length - 9, -17), "Quai")
		addSpot(at(length - 4.5, 2.8), at(length - 4.5, 17), "Quai")
		addSpot(at(length - 1, -2.8), at(length + 12, -2.8), "Quai")
	end
	buildPier(Vector3.new(-44, 0, 0), Vector3.new(-1, 0, 0), 34)
	buildPier(Vector3.new(0, 0, -44), Vector3.new(0, 0, -1), 34)
	buildPier(Vector3.new(0, 0, 44), Vector3.new(0, 0, 1), 34)

	-- Deux spots de plage, au sud-ouest et au sud-est.
	for _, def in { Vector3.new(-31, 0, 31), Vector3.new(31, 0, 31) } do
		local out = Vector3.new(def.X, 0, def.Z).Unit
		local ground = groundY(def.X, def.Z)
		addSpot(Vector3.new(def.X, ground + 0.15, def.Z), def + out * 15, "Plage")
		Props.crate(model, Vector3.new(def.X, ground, def.Z) - out * 2.5 + Vector3.new(1, 0, 0), 1.6, 0.4)
	end

	-- Stand du marchand sur l'île.
	local stall = Instance.new("Model")
	stall.Name = "Merchant"
	stall.Parent = model
	local counter = part(stall, { Name = "Counter", Size = Vector3.new(8, 3, 3), Position = Vector3.new(-12, 1.5, 14), Color = wood, Material = Enum.Material.WoodPlanks })
	Props.awning(stall, CFrame.new(-12, 7, 15), 10, 6, Color3.fromRGB(250, 250, 245), Color3.fromRGB(60, 175, 170))
	for _, x in { -16.5, -7.5 } do
		part(stall, { Name = "Pole", Size = Vector3.new(0.5, 7, 0.5), Position = Vector3.new(x, 3.5, 17.5), Color = darkWood })
	end
	prompt(counter, "Vendre tout", "Marchand")
	CollectionService:AddTag(counter, "Merchant")

	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Position = Vector3.new(-8, 2.5, -8)
	spawn.Color = Color3.fromRGB(230, 210, 160)
	spawn.Material = Enum.Material.Sand
	spawn.Parent = model

	buildDecor(model)

	model.Parent = Workspace
	return model
end

function StarterBay.start()
	Ambience.apply(WORLD_ID)
	if Workspace:FindFirstChild("StarterBay") then
		return
	end
	-- La plaque grise du modèle « Baseplate » de Studio cacherait l'eau : on la retire en jeu seulement.
	local baseplate = Workspace:FindFirstChild("Baseplate")
	if baseplate then
		baseplate:Destroy()
	end
	buildTerrain()
	buildModel()
end

return StarterBay
