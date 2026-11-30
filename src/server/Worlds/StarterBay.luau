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
	-- Côte irrégulière : quatre presqu'îles de sable (hors du côté est, où sont le ponton et les points de pêche)
	-- et deux criques creusées à l'ouest et au nord.
	local lobes = {
		{ 95, 47, 13 }, { 160, 44, 10 }, { 235, 47, 12 }, { 300, 46, 12 },
	}
	for _, lobe in lobes do
		local angle = math.rad(lobe[1])
		local x, z = math.cos(angle) * lobe[2], math.sin(angle) * lobe[2]
		terrain:FillCylinder(CFrame.new(x, -7.5, z), 12, lobe[3] + 8, sand)
		terrain:FillCylinder(CFrame.new(x, -6, z), 12, lobe[3], sand)
	end
	for _, cove in { { 200, 44, 7 }, { 275, 44, 7 } } do
		local angle = math.rad(cove[1])
		local x, z = math.cos(angle) * cove[2], math.sin(angle) * cove[2]
		terrain:FillCylinder(CFrame.new(x, 3, z), 20, cove[3], Enum.Material.Air)
		terrain:FillCylinder(CFrame.new(x, -11, z), 20, cove[3], Enum.Material.Water)
	end
	-- Pelouse du village et petite colline.
	-- Pelouses épaisses de 8 (même méthode que la grande île) : hauteur du sol fixe à 2.
	terrain:FillCylinder(CFrame.new(-8, -5, -8), 8, 26, grass)
	-- Colline herbeuse au nord-ouest (phare et cascade), entourée de rochers.
	terrain:FillBall(Vector3.new(-20, -2, -20), 11, grass)
	terrain:FillBall(Vector3.new(-26, 0, -24), 9, grass)
	terrain:FillBall(Vector3.new(-14, -1, -25), 7, grass)
	-- Pelouses de la grande île, loin du village.
	terrain:FillCylinder(CFrame.new(-30, -5, 30), 8, 15, grass)
	terrain:FillCylinder(CFrame.new(32, -5, -30), 8, 15, grass)
	terrain:FillCylinder(CFrame.new(-36, -5, -4), 8, 10, grass)
	-- Pointe rocheuse du phare.
	terrain:FillBall(Vector3.new(-29, -3, -19), 6, rock)
	terrain:FillBall(Vector3.new(-24, -3, -30), 6, rock)
	terrain:FillBall(Vector3.new(-10, -3, -28), 5, rock)
	terrain:FillBall(Vector3.new(-34, -5, -26), 4, rock)
	terrain:FillBall(Vector3.new(-14, 1, -14), 3.5, rock)
	terrain:FillBall(Vector3.new(-30, 2, -12), 4, rock)
	terrain:FillBall(Vector3.new(-6, 0, -22), 3.5, rock)
	terrain:FillBall(Vector3.new(-32, 3, -28), 4.5, rock)
	terrain:FillBall(Vector3.new(-22, 5, -12), 3, rock)

	-- Rochers sur le rivage (tirage fixe : le décor est le même à chaque lancement).
	local rng = Random.new(7)
	for i = 1, 36 do
		local angle = i / 36 * math.pi * 2 + rng:NextNumber(-0.1, 0.1)
		-- Pas de rochers là où partent les pontons (est, sud, ouest, nord).
		local toAxis = math.abs(((angle + math.pi / 4) % (math.pi / 2)) - math.pi / 4)
		if toAxis > 0.3 then
			local radius = rng:NextNumber(47, 55)
			terrain:FillBall(Vector3.new(math.cos(angle) * radius, rng:NextNumber(-3.5, -1.5), math.sin(angle) * radius), rng:NextNumber(2.5, 5), rock)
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
	if hit and hit.Position.Y > 1 then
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
		local steps = math.max(1, math.floor((b - a).Magnitude / 2))
		for k = 0, steps do
			local pos = a:Lerp(b, k / steps)
			local y = groundY(pos.X, pos.Z)
			local slab = Instance.new("Part")
			slab.Name = "Slab"
			slab.Anchored = true
			slab.Size = Vector3.new(width, 0.4, 4.4)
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

	-- Quatre palmiers qui encadrent l'entrée du ponton (position, hauteur, inclinaison).
	local palms = {
		{ Vector3.new(31, 0, -14), 9, Vector3.new(1.5, 0, -1) },
		{ Vector3.new(31, 0, 14), 8, Vector3.new(1.5, 0, 1) },
		{ Vector3.new(39, 0, -15), 7, Vector3.new(2, 0, -1) },
		{ Vector3.new(39, 0, 15), 7, Vector3.new(2, 0, 1) },
		{ Vector3.new(-39, 0, 6), 9, Vector3.new(-2, 0, 0.5) },
		{ Vector3.new(-36, 0, -8), 8, Vector3.new(-2, 0, -0.5) },
		{ Vector3.new(-30, 0, 30), 10, Vector3.new(-1, 0, 2) },
		{ Vector3.new(-12, 0, 40), 9, Vector3.new(-0.5, 0, 2) },
		{ Vector3.new(10, 0, 40), 8, Vector3.new(0.5, 0, 2) },
		{ Vector3.new(26, 0, 34), 9, Vector3.new(1.5, 0, 1.5) },
		{ Vector3.new(34, 0, -26), 8, Vector3.new(1.5, 0, -1.5) },
		{ Vector3.new(14, 0, -36), 9, Vector3.new(0.5, 0, -2) },
		{ Vector3.new(-2, 0, -38), 8, Vector3.new(0, 0, -2) },
	}
	for _, palm in palms do
		Props.palm(decor, Vector3.new(palm[1].X, groundY(palm[1].X, palm[1].Z), palm[1].Z), palm[2], palm[3])
	end

	-- Le village : deux cabanes tournées vers le centre, un feu de camp, un séchoir à poissons.
	local function facingCenter(pos: Vector3): CFrame
		return CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0))
	end
	local WOOD_ROOF = Color3.fromRGB(125, 82, 60)
	local WOOD_WALL = Color3.fromRGB(160, 112, 78)
	Props.hut(decor, facingCenter(Vector3.new(2, 0, 21)), WOOD_ROOF, WOOD_WALL)
	-- Barques : une au mouillage près du ponton, une tirée sur la plage.
	Props.rowboat(decor, CFrame.new(58, WATER_LEVEL + 0.1, -13) * CFrame.Angles(0, math.rad(92), 0))
	Props.rowboat(decor, CFrame.new(-38, 2.3, 20) * CFrame.Angles(0, math.rad(-35), 0))
	
	local treePos = Vector3.new(-4, 0, 8)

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

	-- Arbres : une couronne régulière autour du village (une essence tous les 15°, en alternance), avec une
	-- ouverture vers le ponton à l'est. Rien au milieu : le centre reste dégagé pour le tutoriel.
	local keepOut = {
		{ Vector3.new(-8, 0, -8), 7 }, { Vector3.new(-4, 0, 8), 11 }, { Vector3.new(0, 0, -18), 6 },
		{ Vector3.new(-25, 0, 10), 9 }, { Vector3.new(2, 0, 21), 9 }, { Vector3.new(-14, 0, 4), 6 },
		{ Vector3.new(20, 0, 2), 13 }, { Vector3.new(-12, 0, 15), 9 },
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
	-- Phare au sommet de la colline et cascade sur son flanc côté village (terrain lu une fois prêt).
	task.delay(2, function()
		local hc = Vector3.new(-20, 0, -20)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { Workspace.Terrain }
		local down = Workspace:Raycast(Vector3.new(hc.X, 60, hc.Z), Vector3.new(0, -120, 0), params)
		if not down then
			return
		end
		local top = down.Position.Y
		Props.lighthouse(decor, Vector3.new(hc.X, top - 1.2, hc.Z), Vector3.new(10, top, 10))
		local dir = Vector3.new(1, 0, 1).Unit
		local firstHit: Vector3? = nil
		local lastHit: Vector3? = nil
		local y = top - 2
		while y > 3.5 do
			local hit = Workspace:Raycast(Vector3.new(hc.X, y, hc.Z) + dir * 24, -dir * 24, params)
			if hit then
				if not firstHit then
					firstHit = hit.Position
				end
				lastHit = hit.Position
			end
			y -= 1
		end
		if firstHit and lastHit then
			local from, to = firstHit + Vector3.new(0, 0.5, 0), lastHit + Vector3.new(0, 0.5, 0)
			local length = (to - from).Magnitude
			local look = CFrame.lookAt((from + to) / 2, to)
			local fall = Props.part(decor, { Name = "Fall", Size = Vector3.new(4.5, 0.5, length + 1), CFrame = look, Color = Color3.fromRGB(110, 190, 240), Material = Enum.Material.Neon, Transparency = 0.4, CanCollide = false })
			fall.Name = "Fall"
			local foam = Props.part(decor, { Name = "FallFoam", Size = Vector3.new(2.4, 0.3, length * 0.9), CFrame = look * CFrame.new(0, 0.2, 0), Color = Color3.fromRGB(235, 248, 255), Material = Enum.Material.Neon, Transparency = 0.2, CanCollide = false })
			foam.Name = "FallFoam"
			local pool = Props.part(decor, { Name = "Pool", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 9, 9), CFrame = CFrame.new(to.X + dir.X * 3, 2.15, to.Z + dir.Z * 3) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(70, 190, 225), Material = Enum.Material.Glass, Transparency = 0.3, CanCollide = false })
			pool.Name = "Pool"
		end
	end)

	-- On attend que le terrain soit lisible avant de poser les arbres à la bonne hauteur.
	task.delay(1.5, function()
		local count = 0
		for step = 0, 23 do
			local degrees = step * 15
			-- Ouverture vers le ponton (est) et vers la plage de pêche au sud-est.
			if degrees > 20 and degrees < 340 and not (degrees > 35 and degrees < 80) then
				local angle = math.rad(degrees)
				local radius = if step % 2 == 0 then 33 else 37
				local x, z = math.cos(angle) * radius, math.sin(angle) * radius
				local top = terrainTop(x, z)
				local ok = top ~= nil and not nearRoute(x, z)
				for _, area in keepOut do
					if ok and (Vector2.new(x, z) - Vector2.new(area[1].X, area[1].Z)).Magnitude < area[2] then
						ok = false
					end
				end
				if ok then
					count += 1
					roundTree(decor, Vector3.new(x, (top or 2) - 0.3, z), 0.85, CANOPY_COLORS[count % #CANOPY_COLORS + 1])
				end
			end
		end
	end)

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

	-- Long ponton en bois vers l'est : poteaux, cordes et lanternes (ses 3 points de pêche servent au tutoriel).
	local lightWood = Color3.fromRGB(205, 170, 120)
	part(model, { Name = "Dock", Size = Vector3.new(44, 1, 8), Position = Vector3.new(52, 2.1, 0), Color = lightWood, Material = Enum.Material.WoodPlanks })
	local ropeColor = Color3.fromRGB(215, 190, 140)
	local postXs = { 32, 40, 50, 55, 60, 67, 74 }
	for i, x in postXs do
		for _, z in { -3.6, 3.6 } do
			part(model, { Name = "Post", Size = Vector3.new(0.9, 10.2, 0.9), Position = Vector3.new(x, -0.9, z), Color = darkWood, Material = Enum.Material.Wood })
			if i % 2 == 1 then
				Props.lantern(model, Vector3.new(x, 2.6, z * 1.12))
			end
		end
		local nextX = postXs[i + 1]
		if nextX then
			for _, z in { -3.6, 3.6 } do
				part(model, { Name = "Rope", Size = Vector3.new(nextX - x, 0.15, 0.15), Position = Vector3.new((x + nextX) / 2, 3.7, z), Color = ropeColor, Material = Enum.Material.Fabric, CanCollide = false })
			end
		end
	end

	-- Cage-filet à poissons à droite du bout du ponton : passerelle carrée, poteaux, filets sous l'eau.
	local cage = Vector3.new(68, 0, 15)
	local half = 8
	local netStyle = { Color = Color3.fromRGB(225, 235, 225), Material = Enum.Material.SmoothPlastic, Transparency = 0.6, CanCollide = false }
	for _, side in { -1, 1 } do
		part(model, { Name = "CageWalk", Size = Vector3.new(1.8, 0.4, half * 2 + 1.8), Position = Vector3.new(cage.X + side * half, 0.2, cage.Z), Color = lightWood, Material = Enum.Material.WoodPlanks })
		part(model, { Name = "CageWalk", Size = Vector3.new(half * 2 + 1.8, 0.4, 1.8), Position = Vector3.new(cage.X, 0.2, cage.Z + side * half), Color = lightWood, Material = Enum.Material.WoodPlanks })
		part(model, { Name = "CageNet", Size = Vector3.new(0.2, 8, half * 2), Position = Vector3.new(cage.X + side * half, -1.5, cage.Z), Color = netStyle.Color, Material = netStyle.Material, Transparency = 0.15, CanCollide = false })
		part(model, { Name = "CageNet", Size = Vector3.new(half * 2, 8, 0.2), Position = Vector3.new(cage.X, -1.5, cage.Z + side * half), Color = netStyle.Color, Material = netStyle.Material, Transparency = 0.15, CanCollide = false })
		for _, sideZ in { -1, 1 } do
			part(model, { Name = "CagePost", Size = Vector3.new(0.7, 3, 0.7), Position = Vector3.new(cage.X + side * half, 1.4, cage.Z + sideZ * half), Color = darkWood, Material = Enum.Material.Wood, CanCollide = false })
		end
	end
	-- Passerelle entre le ponton et la cage.
	part(model, { Name = "CageRamp", Size = Vector3.new(3, 0.4, 4.6), CFrame = CFrame.lookAt(Vector3.new(cage.X, 1.4, 5.4), Vector3.new(cage.X, 0.2, cage.Z - half - 0.5)), Color = lightWood, Material = Enum.Material.WoodPlanks })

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
			Transparency = 0.8,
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
	addSpot(Vector3.new(47, 2.7, -3), Vector3.new(47, 0, -15), "Quai")
	addSpot(Vector3.new(52.5, 2.7, 3), Vector3.new(52.5, 0, 15), "Quai")
	addSpot(Vector3.new(57.5, 2.7, -3), Vector3.new(71, 0, -3), "Quai")

	-- Deux spots de plage, au sud-ouest et au sud-est.
	for _, def in { Vector3.new(-31, 0, 31), Vector3.new(31, 0, 31) } do
		local out = Vector3.new(def.X, 0, def.Z).Unit
		local ground = groundY(def.X, def.Z)
		addSpot(Vector3.new(def.X, ground + 0.15, def.Z), def + out * 15, "Plage")
	end

	-- Stand du marchand sur l'île.
	local stall = Instance.new("Model")
	stall.Name = "Merchant"
	stall.Parent = model
	local counter = part(stall, { Name = "Counter", Size = Vector3.new(8, 3, 3), Position = Vector3.new(-12, 1.5, 14), Color = wood, Material = Enum.Material.WoodPlanks })
	Props.awning(stall, CFrame.new(-12, 7, 15), 10, 6, Color3.fromRGB(226, 214, 180), Color3.fromRGB(196, 170, 120))
	Props.crate(stall, Vector3.new(-17.5, 0, 12.5), 2, 0.3)
	Props.crate(stall, Vector3.new(-17.5, 2, 12.5), 1.5, 0.9)
	Props.barrel(stall, Vector3.new(-6.5, 0, 12.5))
	Props.lantern(stall, Vector3.new(-7.5, 0, 17.5))
	Props.lantern(stall, Vector3.new(-16.5, 0, 17.5))
	-- Enseigne SUSHI sous l'auvent, côté clients (face -Z).
	local sign = part(stall, { Name = "SushiSign", Size = Vector3.new(5, 1.4, 0.3), Position = Vector3.new(-12, 5.4, 12.4), Color = Color3.fromRGB(245, 240, 225), Material = Enum.Material.WoodPlanks })
	local signGui = Instance.new("SurfaceGui")
	signGui.Face = Enum.NormalId.Front
	signGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	signGui.PixelsPerStud = 50
	signGui.Parent = sign
	local signText = Instance.new("TextLabel")
	signText.Size = UDim2.fromScale(1, 1)
	signText.BackgroundTransparency = 1
	signText.Text = "SUSHI"
	signText.TextColor3 = Color3.fromRGB(70, 40, 25)
	signText.Font = Enum.Font.GothamBlack
	signText.TextScaled = true
	signText.Parent = signGui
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
