--!strict
-- Grande île d'Abysses, d'après l'image de référence d'Arthur (30/11) : place ronde avec fontaine au centre,
-- colline avec cascade et phare au nord, 14 terrains personnels en arc face à la mer, plages, rochers, palmiers.
-- Construite à l'écart de la Baie des débuts (Data/Plots : island.center) pour ne pas casser le tutoriel.
-- On y va par le prompt « Embarquer » posé sur le sable de la Baie, ou par le spawn si Plots.spawnOnNewIsland.
-- Si un modèle « Island » existe déjà dans Workspace, on ne construit rien.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Plots = require(ReplicatedStorage:WaitForChild("Shared").Data.Plots)
local Ambience = require(script.Parent.Ambience)
local Leaderboards = require(script.Parent.Leaderboards)
local Plot = require(script.Parent.Plot)
local Props = require(script.Parent.Props)

local Island = {}

local PAVING = Color3.fromRGB(214, 168, 140)
local PAVING_EDGE = Color3.fromRGB(184, 140, 116)
local PATH = Color3.fromRGB(222, 206, 184)
local DIRT = Color3.fromRGB(222, 178, 122)
-- Palette de la référence TikTok d'Arthur : herbe vert vif et arbres ronds roses, orange, jaunes, rouges.
local CANOPY_COLORS = {
	Color3.fromRGB(255, 160, 195), -- cerisier
	Color3.fromRGB(255, 130, 175),
	Color3.fromRGB(245, 150, 55), -- orange
	Color3.fromRGB(240, 205, 70), -- jaune
	Color3.fromRGB(215, 70, 50), -- rouge
	Color3.fromRGB(110, 200, 70), -- vert
}

local center = Plots.island.center
local groundY = Plots.island.groundY

-- Point de l'île à (angle en degrés, distance du centre), à la hauteur `y` (sol par défaut).
local function at(angleDeg: number, dist: number, y: number?): Vector3
	local a = math.rad(angleDeg)
	return center + Vector3.new(math.cos(a) * dist, y or groundY, math.sin(a) * dist)
end

local function terrainHeight(x: number, z: number, fallback: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain }
	local hit = Workspace:Raycast(Vector3.new(x, 120, z), Vector3.new(0, -240, 0), params)
	return if hit then hit.Position.Y else fallback
end

-- Vrai si l'angle (degrés) est dans l'axe d'un ponton : on n'y met ni rocher, ni dune, ni palmier.
local function nearPlotAxis(angle: number, margin: number): boolean
	for slot = 0, Plots.slotCount - 1 do
		local plotAngle = Plots.ring.firstAngleDeg + slot * Plots.ring.stepDeg
		if math.abs(((angle - plotAngle + 180) % 360) - 180) < margin then
			return true
		end
	end
	return false
end

-- Attend que le Terrain soit lisible par raycast (il ne l'est pas tout de suite après un Fill).
local function waitForTerrain(x: number, z: number)
	for _ = 1, 20 do
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { Workspace.Terrain }
		if Workspace:Raycast(Vector3.new(x, 120, z), Vector3.new(0, -240, 0), params) then
			return
		end
		task.wait(0.25)
	end
end

-- Le Terrain de Roblox aligne les surfaces sur des voxels de 4 studs, avec un décalage : mesuré sur
-- Studio, un cylindre de 8 studs d'épaisseur dont le sommet demandé est entre -3 et 0 donne une
-- surface à y = 2 (= groundY), et un sommet demandé à -4 donne une surface à y = -2 (sous l'eau).
-- On garde donc des cylindres de 8 studs : jamais d'épaisseur de 3 ou 12 (surface fausse, herbe absente).
local function buildTerrain(): (Vector3, number)
	local terrain = Workspace.Terrain
	terrain:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(118, 204, 52))
	terrain:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(240, 222, 168))
	local waterY = Plots.island.waterLevel
	local sea = Plots.island.seaSize
	local r = Plots.island.radius
	terrain:FillBlock(CFrame.new(center + Vector3.new(0, waterY - 10, 0)), Vector3.new(sea, 20, sea), Enum.Material.Water)
	terrain:FillBlock(CFrame.new(center + Vector3.new(0, -24, 0)), Vector3.new(sea, 8, sea), Enum.Material.Sand)
	-- Haut-fond (surface -2, sous l'eau), plage et pelouse (surface 2).
	terrain:FillCylinder(CFrame.new(center + Vector3.new(0, -8, 0)), 8, r + 24, Enum.Material.Sand)
	terrain:FillCylinder(CFrame.new(center + Vector3.new(0, -5, 0)), 8, r, Enum.Material.Sand)
	terrain:FillCylinder(CFrame.new(center + Vector3.new(0, -5, 0)), 8, r - 14, Enum.Material.Grass)

	-- Colline du nord : grosse butte d'herbe, flancs de roche, sommet pour le phare.
	local hill = Plots.hill
	local hc = at(hill.angleDeg, hill.dist, 0)
	terrain:FillBall(Vector3.new(hc.X, groundY + hill.rise - hill.radius, hc.Z), hill.radius, Enum.Material.Grass)
	local rng = Random.new(11)
	for i = 1, 14 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(hill.radius * 0.3, hill.radius * 0.6)
		local size = rng:NextNumber(5, 9)
		local y = groundY + rng:NextNumber(1, hill.rise - 8)
		terrain:FillBall(Vector3.new(hc.X + math.cos(a) * d, y, hc.Z + math.sin(a) * d), size, Enum.Material.Rock)
	end
	-- Rochers et dunes au rivage, et gros rochers dans l'eau (tirage fixe : décor identique à chaque lancement).
	for i = 1, 46 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(r - 4, r + 30)
		local y = if d > r + 8 then rng:NextNumber(-2, 1) else rng:NextNumber(-3, 0)
		if not nearPlotAxis(math.deg(a), 10) then
			terrain:FillBall(center + Vector3.new(math.cos(a) * d, y, math.sin(a) * d), rng:NextNumber(3, 7), if i % 3 == 0 then Enum.Material.Sand else Enum.Material.Rock)
		end
	end
	return hc, hill.radius
end

local function slab(parent: Instance, name: string, position: Vector3, size: Vector3, yawRad: number, color: Color3, material: Enum.Material): Part
	return Props.part(parent, { Name = name, Size = size, CFrame = CFrame.new(position) * CFrame.Angles(0, yawRad, 0), Color = color, Material = material }) :: Part
end

local function cylinderPart(parent: Instance, name: string, position: Vector3, thickness: number, diameter: number, color: Color3, material: Enum.Material, transparency: number?): Part
	return Props.part(parent, {
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(thickness, diameter, diameter),
		CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = material,
		Transparency = transparency or 0,
	}, "Part") :: Part
end

-- Petit chemin de terre sinueux entre deux points de l'île (angle, distance) : suite de dalles qui suivent une sinusoïde.
local function windingPath(parent: Instance, fromAngle: number, fromDist: number, toAngle: number, toDist: number, amplitude: number, width: number)
	local steps = math.max(8, math.floor(math.abs(toDist - fromDist) / 2.5))
	local points: { Vector3 } = {}
	for i = 0, steps do
		local t = i / steps
		local angle = fromAngle + (toAngle - fromAngle) * t
		local dist = fromDist + (toDist - fromDist) * t
		local radial = at(angle, dist, groundY + 0.25)
		local a = math.rad(angle)
		local side = Vector3.new(-math.sin(a), 0, math.cos(a))
		local sway = math.sin(t * math.pi * 2.2 + fromAngle) * amplitude * math.sin(t * math.pi) -- nul aux deux bouts
		table.insert(points, radial + side * sway)
	end
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local length = (b - a).Magnitude
		Props.part(parent, {
			Name = "DirtPath",
			Size = Vector3.new(width, 0.4, length + 1.6),
			CFrame = CFrame.lookAt((a + b) / 2, b),
			Color = DIRT,
			Material = Enum.Material.Ground,
		})
	end
end

local function buildPlaza(model: Model)
	local c = at(0, 0)
	local plaza = Instance.new("Model")
	plaza.Name = "Plaza"
	plaza.Parent = model
	local radius = Plots.plaza.radius
	-- Grande place pavée ronde, liseré plus sombre, anneau de promenade et allées vers chaque terrain.
	cylinderPart(plaza, "PlazaEdge", c + Vector3.new(0, 0.1, 0), 0.3, radius * 2 + 4, PAVING_EDGE, Enum.Material.Cobblestone)
	cylinderPart(plaza, "PlazaFloor", c + Vector3.new(0, 0.2, 0), 0.4, radius * 2, PAVING, Enum.Material.Cobblestone)
	local ring = Plots.plaza.ringRadius
	local segments = 40
	for i = 1, segments do
		local a = i / segments * math.pi * 2
		local p = c + Vector3.new(math.cos(a) * ring, 0.25, math.sin(a) * ring)
		slab(plaza, "RingPath", p, Vector3.new(5, 0.4, (2 * math.pi * ring / segments) + 0.6), -a, PATH, Enum.Material.Cobblestone)
	end
	-- Chemins de terre sinueux de la place vers chaque terrain, et vers la colline.
	for slot = 1, Plots.slotCount do
		local angle = Plots.ring.firstAngleDeg + (slot - 1) * Plots.ring.stepDeg
		windingPath(plaza, angle, Plots.plaza.ringRadius, angle, Plots.ring.radius - 34, 2.5, 4.5)
	end
	windingPath(plaza, Plots.hill.angleDeg, Plots.plaza.ringRadius, Plots.hill.angleDeg, Plots.hill.dist - 36, 4, 5)

	-- Fontaine à deux étages, avec jet d'eau.
	cylinderPart(plaza, "FountainBasin", c + Vector3.new(0, 1.4, 0), 2.4, 16, Color3.fromRGB(196, 190, 176), Enum.Material.Slate)
	cylinderPart(plaza, "FountainWater", c + Vector3.new(0, 2.7, 0), 0.4, 13.6, Color3.fromRGB(80, 200, 230), Enum.Material.Glass, 0.35).CanCollide = false
	cylinderPart(plaza, "FountainTier", c + Vector3.new(0, 4.6, 0), 1.4, 6, Color3.fromRGB(196, 190, 176), Enum.Material.Slate)
	local spire = Props.part(plaza, { Name = "FountainSpire", Size = Vector3.new(1.4, 5, 1.4), Position = c + Vector3.new(0, 6.5, 0), Color = Color3.fromRGB(200, 195, 182), Material = Enum.Material.Slate })
	local spray = Instance.new("ParticleEmitter")
	spray.Color = ColorSequence.new(Color3.fromRGB(190, 235, 255))
	spray.Size = NumberSequence.new(0.5, 0.1)
	spray.Lifetime = NumberRange.new(1.2, 1.8)
	spray.Speed = NumberRange.new(9, 12)
	spray.SpreadAngle = Vector2.new(25, 25)
	spray.Acceleration = Vector3.new(0, -22, 0)
	spray.Rate = 40
	spray.Parent = spire

	-- Bancs et lanternes autour de la place.
	for i = 1, 8 do
		local angle = i / 8 * 360 + 22
		local p = at(angle, radius - 8, groundY + 0.9)
		slab(plaza, "Bench", p, Vector3.new(5, 0.6, 1.6), -math.rad(angle) + math.pi / 2, Color3.fromRGB(150, 108, 66), Enum.Material.WoodPlanks)
	end
	for i = 1, 24 do
		local angle = i / 24 * 360
		Props.lantern(plaza, at(angle, ring + 4.5, groundY + 0.3))
	end

	-- Spawn (désactivé tant que Plots.spawnOnNewIsland est faux).
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "IslandSpawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Position = at(90, 20, groundY + 0.8)
	spawn.Color = PAVING
	spawn.Material = Enum.Material.Cobblestone
	spawn.Enabled = Plots.spawnOnNewIsland
	spawn.Parent = plaza
end

-- Colline du nord : cascade qui descend vers la place, bassin, phare au sommet.
local function buildHill(model: Model, hc: Vector3, hillRadius: number)
	local hill = Instance.new("Model")
	hill.Name = "Hill"
	hill.Parent = model
	-- Les hauteurs viennent du Terrain réel (surfaces alignées sur des voxels).
	local top = terrainHeight(hc.X, hc.Z, groundY + Plots.hill.rise)
	Props.lighthouse(hill, Vector3.new(hc.X, top, hc.Z), at(90, 0))

	-- Cascade : on suit le flanc sud de la colline (vers la place) par des rayons horizontaux.
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain }
	local lastHit: Vector3? = nil
	local y = top - 3
	while y > groundY + 2 do
		local hit = Workspace:Raycast(Vector3.new(hc.X, y, hc.Z + hillRadius + 12), Vector3.new(0, 0, -(hillRadius + 12)), params)
		if hit then
			local p = hit.Position + Vector3.new(0, 0, 0.5)
			slab(hill, "Fall", p, Vector3.new(7, 2.6, 1.4), 0, Color3.fromRGB(110, 190, 240), Enum.Material.Neon).Transparency = 0.45
			slab(hill, "FallFoam", p + Vector3.new(0, 0, 0.5), Vector3.new(4.5, 2.4, 0.6), 0, Color3.fromRGB(235, 248, 255), Enum.Material.Neon).Transparency = 0.2
			lastHit = p
		end
		y -= 1.5
	end
	if lastHit then
		local base = Vector3.new(lastHit.X, groundY + 0.15, lastHit.Z + 7)
		cylinderPart(hill, "Pool", base, 0.3, 22, Color3.fromRGB(70, 190, 225), Enum.Material.Glass, 0.3).CanCollide = false
		local mist = Instance.new("ParticleEmitter")
		mist.Color = ColorSequence.new(Color3.fromRGB(235, 248, 255))
		mist.Size = NumberSequence.new(3, 7)
		mist.Transparency = NumberSequence.new(0.6, 1)
		mist.Lifetime = NumberRange.new(1.5, 2.5)
		mist.Speed = NumberRange.new(2, 4)
		mist.Rate = 18
		local anchor = Props.part(hill, { Name = "Mist", Size = Vector3.new(6, 1, 2), Position = base + Vector3.new(0, 1.5, -5), Transparency = 1, CanCollide = false, CanQuery = false })
		mist.Parent = anchor
	end
end

-- Arbre rond et coloré (houppier en boules), façon référence TikTok : cerisier rose, orange, jaune, rouge.
local function roundTree(parent: Instance, base: Vector3, scale: number, color: Color3)
	if Props.treeModel(parent, base, scale) then
		return
	end
	local trunkHeight = 4.5 * scale
	local trunk = Props.part(parent, { Name = "Trunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(trunkHeight, 1 * scale, 1 * scale), CFrame = CFrame.new(base + Vector3.new(0, trunkHeight / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(110, 78, 52), Material = Enum.Material.Wood })
	trunk.Name = "Trunk"
	local top = base + Vector3.new(0, trunkHeight + 2.2 * scale, 0)
	local offsets = { Vector3.new(0, 0, 0), Vector3.new(1.8, -0.6, 0.6), Vector3.new(-1.6, -0.4, -0.9), Vector3.new(0.2, 1.4, -0.4) }
	local diameters = { 7.5, 5.2, 5.6, 4.6 }
	for i, offset in offsets do
		local ball = Props.part(parent, { Name = "Canopy", Shape = Enum.PartType.Ball, Size = Vector3.one * diameters[i] * scale, Position = top + offset * scale, Color = color:Lerp(Color3.new(1, 1, 1), if i == 4 then 0.15 else 0), Material = Enum.Material.Grass })
		ball.CanCollide = false
	end
end

local function buildColorTrees(model: Model, hc: Vector3)
	local folder = Instance.new("Model")
	folder.Name = "ColorTrees"
	folder.Parent = model
	local rng = Random.new(31)
	local step = Plots.ring.stepDeg
	local function blocked(position: Vector3): boolean
		local relative = position - center
		local dist = relative.Magnitude
		if dist < Plots.plaza.radius + 6 or dist > Plots.island.radius - 24 or math.abs(dist - Plots.plaza.ringRadius) < 9 then
			return true
		end
		if (position - hc).Magnitude < Plots.hill.radius + 6 then
			return true
		end
		local angle = math.deg(math.atan2(relative.Z, relative.X))
		for slot = 0, Plots.slotCount - 1 do
			local plotAngle = Plots.ring.firstAngleDeg + slot * step
			local diff = math.abs(((angle - plotAngle + 180) % 360) - 180)
			-- dans l'emprise du terrain (et son ponton), ou le long du chemin
			if dist > Plots.ring.radius - 36 and diff * math.pi / 180 * dist < 25 then
				return true
			end
			if dist < Plots.ring.radius - 34 and diff * math.pi / 180 * dist < 6 then
				return true
			end
		end
		local reserved = Plots.reserved
		for _, shop in reserved.shops do
			if (position - at(shop.angleDeg, shop.dist)).Magnitude < 20 then
				return true
			end
		end
		return false
	end
	local placed = 0
	for _ = 1, 2000 do
		if placed >= 120 then
			break
		end
		local angle = rng:NextNumber(0, 360)
		local dist = rng:NextNumber(Plots.plaza.radius + 8, Plots.island.radius - 26)
		local position = at(angle, dist, groundY - 0.3)
		if not blocked(position) then
			placed += 1
			roundTree(folder, position, rng:NextNumber(0.9, 1.5), CANOPY_COLORS[rng:NextInteger(1, #CANOPY_COLORS)])
		end
	end
end

local function buildVegetation(model: Model, hc: Vector3)
	local folder = Instance.new("Model")
	folder.Name = "Vegetation"
	folder.Parent = model
	local rng = Random.new(23)
	local r = Plots.island.radius
	local step = Plots.ring.stepDeg
	-- Palmiers sur les plages, jamais dans l'axe d'un ponton.
	for _ = 1, 90 do
		local angle = rng:NextNumber(0, 360)
		local dist = rng:NextNumber(r - 26, r - 10)
		local base = at(angle, dist, groundY - 0.4)
		if not nearPlotAxis(angle, 9) and (base - hc).Magnitude > Plots.hill.radius + 18 then
			Props.palm(folder, base, rng:NextNumber(11, 16), Vector3.new(math.cos(math.rad(angle)) * 2, 0, math.sin(math.rad(angle)) * 2))
		end
	end
	-- Palmiers entre les terrains, côté place.
	for slot = 0, Plots.slotCount do
		local angle = Plots.ring.firstAngleDeg + (slot - 0.5) * step
		for _, dist in { 78, 96 } do
			Props.palm(folder, at(angle, dist, groundY - 0.4), rng:NextNumber(12, 15), Vector3.new(rng:NextNumber(-2, 2), 0, rng:NextNumber(-2, 2)))
		end
	end
	-- Arbres sur la colline.
	for _ = 1, 5 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(Plots.hill.radius * 0.4, Plots.hill.radius * 0.7)
		local x, z = hc.X + math.cos(a) * d, hc.Z + math.sin(a) * d
		local y = terrainHeight(x, z, groundY)
		if y > groundY + 3 and y < terrainHeight(hc.X, hc.Z, groundY + 20) - 5 then
			roundTree(folder, Vector3.new(x, y - 0.4, z), rng:NextNumber(1, 1.4), CANOPY_COLORS[rng:NextInteger(1, #CANOPY_COLORS)])
		end
	end
end

-- Emplacements gardés libres (boutiques, PNJ) : repères invisibles hors Studio, pour la suite.
local function buildReserved(model: Model)
	local folder = Instance.new("Folder")
	folder.Name = "ReservedLots"
	folder.Parent = model
	local visible = RunService:IsStudio()
	local function marker(id: string, kind: string, angle: number, dist: number, size: Vector3)
		local p = Props.part(folder, {
			Name = id,
			Size = size,
			CFrame = CFrame.new(at(angle, dist, groundY + 0.3)) * CFrame.Angles(0, -math.rad(angle) + math.pi / 2, 0),
			Color = if kind == "Shop" then Color3.fromRGB(255, 190, 70) else Color3.fromRGB(90, 220, 140),
			Material = Enum.Material.Neon,
			Transparency = if visible then 0.7 else 1,
			CanCollide = false,
			CanQuery = false,
		})
		p:SetAttribute("Kind", kind)
		CollectionService:AddTag(p, if kind == "Shop" then "ShopLot" else "NpcLot")
	end
	for _, shop in Plots.reserved.shops do
		marker(shop.id, "Shop", shop.angleDeg, shop.dist, Vector3.new(24, 0.4, 20))
	end
	for _, npc in Plots.reserved.npcs do
		marker(npc.id, "Npc", npc.angleDeg, npc.dist, Vector3.new(4, 0.4, 4))
	end
end

-- Prompt « Embarquer » sur la plage de la Baie des débuts : transporte vers la place de la grande île.
local function buildTravelPoint()
	local anchor = Props.part(Workspace, {
		Name = "BoardingPoint",
		Size = Vector3.new(6, 1, 6),
		Position = Vector3.new(24, 2.6, 24), -- sur la plage sud-est de la Baie, dans l'ouverture de la couronne d'arbres
		Color = Color3.fromRGB(80, 200, 255),
		Material = Enum.Material.Neon,
		Transparency = 0.4,
		CanCollide = false,
	})
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Embarquer"
	prompt.ObjectText = "Grande île"
	prompt.HoldDuration = 0.5
	prompt.MaxActivationDistance = 8
	prompt.Parent = anchor
	local destination = at(90, 22, groundY + 4)
	prompt.Triggered:Connect(function(player)
		local character = player.Character
		if character then
			character:PivotTo(CFrame.new(destination))
		end
	end)
	CollectionService:AddTag(anchor, "BoardingPoint")
end

function Island.start()
	Ambience.apply("Sunset")
	if Workspace:FindFirstChild("Island") then
		return
	end
	local hillCenter, hillRadius = buildTerrain()
	local model = Instance.new("Model")
	model.Name = "Island"
	buildPlaza(model)
	-- Trois classements en bois sur la place, de part et d'autre de l'allée de la colline, face au centre.
	local boardPlacements = {}
	local middle = at(0, 0, groundY + 9.5)
	for _, spec in { { "Catches", -126 }, { "Heaviest", -106 }, { "Playtime", -74 } } do
		local position = at(spec[2] :: number, 42, groundY + 9.5)
		table.insert(boardPlacements, { id = spec[1] :: string, cframe = CFrame.lookAt(position, middle) })
	end
	Leaderboards.build(model, boardPlacements)
	buildReserved(model)
	local plots = Instance.new("Folder")
	plots.Name = "Plots"
	plots.Parent = model
	for slot = 1, Plots.slotCount do
		Plot.build(plots, slot)
	end
	-- Beaucoup de lanternes : seules les lumières sans ombre restent (coût sur mobile).
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("PointLight") then
			descendant.Shadows = false
		end
	end
	model.Parent = Workspace
	buildTravelPoint()
	-- Colline, cascade et arbres lisent le Terrain par raycast : on attend qu'il soit prêt.
	task.spawn(function()
		waitForTerrain(hillCenter.X, hillCenter.Z)
		buildHill(model, hillCenter, hillRadius)
		buildVegetation(model, hillCenter)
		buildColorTrees(model, hillCenter)
		for _, descendant in model:GetDescendants() do
			if descendant:IsA("PointLight") then
				descendant.Shadows = false
			end
		end
	end)
end

return Island
